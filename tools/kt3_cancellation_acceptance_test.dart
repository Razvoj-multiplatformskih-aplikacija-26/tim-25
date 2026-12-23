import 'dart:convert';
import 'dart:io';

import 'package:api_client/api_client.dart';
import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/data/caching_queue_repository.dart';
import 'package:mobile/data/queue_cache_database.dart';

final class _TokenStore implements SessionStorage {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String token) async {}
  @override
  Future<void> clear() async {}
}

Future<({RemoteTransport transport, User user})> _login(
  Uri address,
  String name, {
  Role role = Role.client,
}) async {
  final transport = RemoteTransport(address);
  addTearDown(transport.close);
  final auth = RemoteAuthRepository(transport, role, storage: _TokenStore());
  final password =
      Platform.environment['FRIZERAJ_TEST_PASSWORD'] ?? 'FrizerajDemo26';
  final result = await auth.login(name, password);
  expect(result, isA<Success<AuthSession>>());
  return (
    transport: transport,
    user: (result as Success<AuthSession>).value.user,
  );
}

Future<EntryDto> _readEntry(RemoteTransport transport, String path) async =>
    EntryDto.fromJson(
      (await transport.request('GET', path) as Success<Json>).value,
    );

void main() {
  final address = Platform.environment['FRIZERAJ_TEST_URL'];

  test(
    'Paralelna otkazivanja istim ključem upisuju tačno jednu reviziju',
    () async {
      final root = Uri.parse(address!);
      final first = (await _login(root, 'boris')).transport;
      final second = (await _login(root, 'boris')).transport;
      final other = (await _login(root, 'filip')).transport;
      const path = '$entriesPath/active-0';
      const key = 'kt3-test-operation';
      final before = await _readEntry(first, path);
      expect(before.status, QueueStatus.waiting.name);
      final body = {
        'status': QueueStatus.cancelled.name,
        'revision': before.revision,
      };

      final replies = await Future.wait([
        first.request('PATCH', path, body: body, idempotencyKey: key),
        second.request('PATCH', path, body: body, idempotencyKey: key),
      ]);
      expect(replies, everyElement(isA<Success<Json>>()));
      expect(
        (replies.first as Success<Json>).value,
        (replies.last as Success<Json>).value,
      );

      final changedBody = {...body, 'revision': before.revision + 1};
      expect(
        await second.request(
          'PATCH',
          path,
          body: changedBody,
          idempotencyKey: key,
        ),
        isA<Failure<Json>>().having(
          (failure) => failure.error,
          'error',
          isA<IdempotencyConflict>(),
        ),
      );
      expect(
        await second.request(
          'PATCH',
          '$entriesPath/missing',
          body: body,
          idempotencyKey: key,
        ),
        isA<Failure<Json>>().having(
          (failure) => failure.error,
          'error',
          isA<IdempotencyConflict>(),
        ),
      );
      expect(
        await other.request('PATCH', path, body: body, idempotencyKey: key),
        isA<Failure<Json>>().having(
          (failure) => failure.error,
          'error',
          isA<Forbidden>(),
        ),
      );
      expect(
        await second.request(
          'PATCH',
          path,
          body: body,
          idempotencyKey: 'same-intent',
        ),
        isA<Success<Json>>(),
      );
      final after = await _readEntry(first, path);
      expect(after.status, QueueStatus.cancelled.name);
      expect(after.revision, before.revision + 1);
    },
    skip: address == null,
  );

  test(
    'Server odbija otkazivanje posle poziva i pamti razlog za isti zahtev',
    () async {
      final root = Uri.parse(address!);
      final client = await _login(root, 'boris');
      final staff = await _login(root, 'osoblje', role: Role.staff);
      const salonId = SalonId('s3');
      final joined = await RemoteQueueRepository(client.transport).join(
        actor: client.user,
        salonId: salonId,
        serviceId: const ServiceId('color3'),
        note: '',
      );
      expect(joined, isA<Success<QueueSnapshot>>());
      final waiting = (joined as Success<QueueSnapshot>).value.entries
          .singleWhere(
            (entry) =>
                entry.clientId == client.user.id &&
                entry.salonId == salonId &&
                entry.status == QueueStatus.waiting,
          );
      final path = '$entriesPath/${waiting.id.value}';
      final headers = {
        'authorization': 'Bearer ${client.transport.token!}',
        'content-type': 'application/json',
        idempotencyHeader: 'kt3-conflicting-cancellation',
      };
      final body = jsonEncode(
        TransitionDto(
          status: QueueStatus.cancelled.name,
          revision: waiting.revision,
        ).toJson(),
      );
      Future<http.Response> cancel() =>
          http.patch(root.resolve(path), headers: headers, body: body);

      expect(
        await staff.transport.request(
          'PATCH',
          '$barbersPath/color-b3',
          body: AvailabilityDto(availability: BarberAvailability.working.name)
              .toJson(),
        ),
        isA<Success<Json>>(),
      );
      final called = await _readEntry(staff.transport, path);
      expect(called.status, QueueStatus.called.name);
      expect(called.revision, waiting.revision + 1);

      final rejected = await cancel();
      expect(rejected.statusCode, 409);
      final rejectionBody = jsonDecode(utf8.decode(rejected.bodyBytes));
      final error = errorFromDto(ErrorDto.fromJson(jsonObject(rejectionBody)));
      expect(
        error,
        isA<CancellationTooLate>().having(
          (failure) => entryToDto(failure.entry).toJson(),
          'stanje sa servera',
          called.toJson(),
        ),
      );
      expect(
        (await _readEntry(client.transport, path)).toJson(),
        called.toJson(),
      );

      expect(
        await staff.transport.request(
          'PATCH',
          path,
          body: TransitionDto(
            status: QueueStatus.inProgress.name,
            revision: called.revision,
          ).toJson(),
        ),
        isA<Success<Json>>(),
      );
      final replay = await cancel();
      expect(replay.statusCode, 409);
      expect(jsonDecode(utf8.decode(replay.bodyBytes)), rejectionBody);
      final latest = await _readEntry(client.transport, path);
      expect(latest.status, QueueStatus.inProgress.name);
      expect(latest.revision, called.revision + 1);
      expect(
        (await _readEntry(staff.transport, path)).toJson(),
        latest.toJson(),
      );
    },
    skip: address == null,
  );

  test('Prekid odgovora nakon upisa čuva zahtev kroz restart i ne ponavlja promenu', () async {
    final root = Uri.parse(address!);
    final client = await _login(root, 'filip');
    const entryId = QueueEntryId('other-0');
    const path = '$entriesPath/other-0';
    final before = await _readEntry(client.transport, path);
    expect(before.status, QueueStatus.waiting.name);

    final upstream = http.Client();
    addTearDown(upstream.close);
    final relay = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => relay.close(force: true));
    final sends = <({String? key, String body, int status})>[];
    relay.listen((request) async {
      final out = http.Request(request.method, root.resolveUri(request.uri));
      for (final name in ['authorization', 'content-type', idempotencyHeader]) {
        if (request.headers.value(name) case final value?) {
          out.headers[name] = value;
        }
      }
      out.bodyBytes = await request.fold(
        <int>[],
        (body, bytes) => body..addAll(bytes),
      );
      final reply = await http.Response.fromStream(await upstream.send(out));
      if (request.method == 'PATCH' && request.uri.path == path) {
        sends.add((
          key: request.headers.value(idempotencyHeader),
          body: out.body,
          status: reply.statusCode,
        ));
        if (sends.length == 1 && reply.statusCode == 200) {
          // The server has committed, but the client receives a truncated HTTP body.
          final socket = await request.response.detachSocket(
            writeHeaders: false,
          );
          socket.write(
            'HTTP/1.1 200 OK\r\n'
            'Content-Length: ${reply.bodyBytes.length}\r\n'
            'Content-Type: application/json\r\n'
            'Connection: close\r\n\r\n',
          );
          socket.add(reply.bodyBytes.take(1).toList());
          await socket.flush();
          await socket.close();
          return;
        }
      }
      request.response
        ..statusCode = reply.statusCode
        ..headers.contentType = ContentType.json
        ..add(reply.bodyBytes);
      await request.response.close();
    });

    final relayUrl = Uri.http('127.0.0.1:${relay.port}');
    final transport = RemoteTransport(relayUrl)..token = client.transport.token;
    addTearDown(transport.close);
    final directory = await Directory.systemTemp.createTemp('frizeraj-kt3-');
    final file = File('${directory.path}${Platform.pathSeparator}queue.sqlite');
    addTearDown(() async {
      if (await file.exists()) await file.delete();
      await directory.delete();
    });
    final database = QueueCacheDatabase(NativeDatabase(file));
    late final QueuedCancellation queued;
    try {
      final cache = database.forUser(root.origin, client.user.id);
      final repository = CachingQueueRepository(
        RemoteQueueRepository(transport),
        cache,
      );
      expect(await repository.load(), isA<Success<QueueSnapshot>>());
      expect(
        await repository.transition(
          actor: client.user,
          entryId: entryId,
          expectedRevision: before.revision,
          target: QueueStatus.cancelled,
        ),
        isA<Success<QueueSnapshot>>(),
      );
      queued = (await cache.watchCancellations().first).single;
      final result = await repository.load();
      expect(
        result,
        isA<Failure<QueueSnapshot>>().having(
          (failure) => failure.error,
          'greška veze',
          isA<RepositoryUnavailable>(),
        ),
      );
      expect(sends.single.key, queued.key);
      expect(sends.single.status, 200);
      final cached = (await cache.watch().first)!.snapshot.entries.singleWhere(
        (entry) => entry.id == entryId,
      );
      expect(cached.status, QueueStatus.waiting);
    } finally {
      await database.close();
    }

    final applied = await _readEntry(client.transport, path);
    expect(applied.status, QueueStatus.cancelled.name);
    expect(applied.revision, before.revision + 1);

    final reopened = QueueCacheDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final restored = reopened.forUser(root.origin, client.user.id);
    final pending = (await restored.watchCancellations().first).single;
    expect(pending.key, queued.key);
    expect(pending.attempts, 1);
    expect(pending.rejection, isNull);
    // Retry uses the production backoff stored in SQLite.
    await Future<void>.delayed(const Duration(seconds: 3));
    final resumedTransport = RemoteTransport(relayUrl)
      ..token = client.transport.token;
    addTearDown(resumedTransport.close);
    final resumed = CachingQueueRepository(
      RemoteQueueRepository(resumedTransport),
      restored,
    );
    expect(await resumed.load(), isA<Success<QueueSnapshot>>());
    expect(sends, [sends.first, sends.first]);
    expect(await restored.watchCancellations().first, isEmpty);
    final confirmed = (await restored.watch().first)!.snapshot.entries
        .singleWhere((entry) => entry.id == entryId);
    expect(entryToDto(confirmed).toJson(), applied.toJson());
    expect(
      (await _readEntry(client.transport, path)).toJson(),
      applied.toJson(),
    );
  }, skip: address == null);
}
