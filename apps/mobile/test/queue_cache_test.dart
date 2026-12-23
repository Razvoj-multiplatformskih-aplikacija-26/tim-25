import 'dart:io';

import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/queue_cache_database.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  test(
    'Odbijanje sa servera odmah čuva važeći status i razlog posle restarta',
    () async {
      final folder = await Directory.systemTemp.createTemp(
        'frizeraj_conflict_test',
      );
      final file = File('${folder.path}/queue.sqlite');
      var database = QueueCacheDatabase(NativeDatabase(file));
      addTearDown(() async {
        await database.close();
        await file.delete();
        await folder.delete();
      });
      const entryId = QueueEntryId('active-0');
      final seed = demoSeed();
      final waiting = seed.entries.singleWhere((entry) => entry.id == entryId);
      final called = waiting.transitioned(
        QueueStatus.called,
        assignedBarber: const BarberId('color-b0'),
      );
      final cache = database.forUser('server', demoClient.id);
      final lastRefresh = DateTime.utc(2026, 12, 20, 12);
      await cache.save(CachedQueueSnapshot(seed, lastRefresh));
      await cache.enqueueCancellation(demoClient, entryId, waiting.revision);
      final operation = (await cache.dueCancellations(DateTime.now())).single;

      await cache.rejectCancellation(operation, CancellationTooLate(called));
      await database.close();

      database = QueueCacheDatabase(NativeDatabase(file));
      final restored = database.forUser('server', demoClient.id);
      final rejection =
          (await restored.watchCancellations().first).single.rejection;
      expect(rejection, isA<CancellationTooLate>());
      expect(await restored.dueCancellations(DateTime.now()), isEmpty);
      final cached = (await restored.watch().first)!;
      final entry = cached.snapshot.entries.singleWhere(
        (item) => item.id == entryId,
      );
      expect(entry.status, QueueStatus.called);
      expect(entry.barberId, const BarberId('color-b0'));
      expect(cached.refreshedAt.toUtc(), lastRefresh);

      final inProgress = called.transitioned(QueueStatus.inProgress);
      await restored.save(
        CachedQueueSnapshot(seed.copyWith(entries: [inProgress]), lastRefresh),
      );
      await restored.rejectCancellation(operation, CancellationTooLate(called));
      final recent = (await restored.watch().first)!.snapshot.entries.single;
      expect(recent.status, QueueStatus.inProgress);
    },
  );
  test('Migracija baze sa KT3 kešom dodaje trajni red', () async {
    final database = QueueCacheDatabase(
      NativeDatabase.memory(
        setup: (db) {
          db.execute('''
        CREATE TABLE cached_queues (
          namespace TEXT NOT NULL, user_id TEXT NOT NULL, payload TEXT NOT NULL,
          refreshed_at INTEGER NOT NULL, PRIMARY KEY (namespace, user_id)
        );
        PRAGMA user_version = 1;
      ''');
        },
      ),
    );
    addTearDown(database.close);
    final cache = database.forUser('server', demoClient.id);
    await cache.save(CachedQueueSnapshot(demoSeed(), DateTime.now()));
    expect(await cache.watch().first, isNotNull);
    expect(await cache.watchCancellations().first, isEmpty);
  });

  test(
    'Red preživi restart i odjavu, zadržava isti ključ i odvaja naloge',
    () async {
      final folder = await Directory.systemTemp.createTemp(
        'frizeraj_outbox_test',
      );
      final file = File('${folder.path}/queue.sqlite');
      var database = QueueCacheDatabase(NativeDatabase(file));
      addTearDown(() async {
        await database.close();
        await file.delete();
        await folder.delete();
      });
      const namespace = 'server';
      const entryId = QueueEntryId('active-0');
      final saved = CachedQueueSnapshot(demoSeed(), DateTime.now());
      final original = database.forUser(namespace, demoClient.id);
      await original.save(saved);
      expect(
        await original.enqueueCancellation(demoClient, entryId, 0),
        isA<Success<QueueSnapshot>>(),
      );
      final key = (await original.watchCancellations().first).single.key;
      await original.enqueueCancellation(demoClient, entryId, 0);
      expect((await original.watchCancellations().first).single.key, key);
      await database.clearSession(namespace);
      await database.close();

      database = QueueCacheDatabase(NativeDatabase(file));
      final differentUser = database.forUser(
        namespace,
        const ClientId('other-0'),
      );
      expect(await differentUser.watchCancellations().first, isEmpty);
      final restored = database.forUser(namespace, demoClient.id);
      final operation = (await restored.dueCancellations(DateTime.now()))
          .single;
      expect(operation.key, key);
      await restored.deferCancellation(
        operation,
        DateTime.now().add(const Duration(minutes: 1)),
      );
      expect(await restored.dueCancellations(DateTime.now()), isEmpty);
      expect((await restored.watchCancellations().first).single.attempts, 1);
      await restored.saveAfterSync(saved, [operation]);
      expect(await restored.watchCancellations().first, isEmpty);
      expect(await restored.watch().first, isNotNull);
    },
  );
  test('SQLite čuva poslednji red posle restarta i odvaja naloge', () async {
    final folder = await Directory.systemTemp.createTemp('frizeraj_cache_test');
    final file = File('${folder.path}/queue.sqlite');
    var database = QueueCacheDatabase(NativeDatabase(file));
    addTearDown(() async {
      await database.close();
      if (await file.exists()) await file.delete();
      await folder.delete();
    });

    const namespace = 'client_http://localhost:8080';
    final originalSnapshot = demoSeed();
    final refreshTime = DateTime.utc(2026, 12, 20, 12);
    final originalCache = database.forUser(namespace, demoClient.id);
    expect(await originalCache.watch().first, isNull);
    await originalCache.save(
      CachedQueueSnapshot(originalSnapshot, refreshTime),
    );
    await database.close();

    database = QueueCacheDatabase(NativeDatabase(file));
    final restored = database.forUser(namespace, demoClient.id);
    final cached = (await restored.watch().first)!;
    final ownEntries = originalSnapshot.entries.where(
      (e) => e.clientId == demoClient.id,
    );
    expect(
      cached.snapshot.entries.map((e) => e.id),
      ownEntries.map((e) => e.id),
    );
    expect(cached.refreshedAt.toUtc(), refreshTime);
    expect(
      await database.forUser(namespace, const ClientId('other')).watch().first,
      isNull,
    );
    expect(
      await database.forUser('other-server', demoClient.id).watch().first,
      isNull,
    );
  });

  test(
    'Odjava briše prikaz i odbacuje kasan odgovor prethodne sesije',
    () async {
      final database = QueueCacheDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      const namespace = 'client_http://localhost:8080';
      final formerSession = database.forUser(namespace, demoClient.id);
      final reply = CachedQueueSnapshot(demoSeed(), DateTime.now());
      await formerSession.save(reply);
      expect(await formerSession.watch().first, isNotNull);

      await database.clearSession(namespace);
      await formerSession.save(reply);
      final nextSession = database.forUser(namespace, demoClient.id);
      expect(await nextSession.watch().first, isNull);
    },
  );
}
