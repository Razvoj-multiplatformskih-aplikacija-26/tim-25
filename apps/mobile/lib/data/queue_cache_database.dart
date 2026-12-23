import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';

part 'queue_cache_database.g.dart';

class CachedQueues extends Table {
  TextColumn get namespace => text()();
  TextColumn get userId => text()();
  TextColumn get payload => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {namespace, userId};
}

class PendingCancellations extends Table {
  TextColumn get namespace => text()();
  TextColumn get userId => text()();
  TextColumn get entryId => text()();
  TextColumn get operationKey => text()();
  IntColumn get expectedRevision => integer()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get queuedAt => dateTime()();
  DateTimeColumn get retryAt => dateTime()();
  TextColumn get rejection => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {namespace, userId, entryId};
}

@DriftDatabase(tables: [CachedQueues, PendingCancellations])
class QueueCacheDatabase extends _$QueueCacheDatabase {
  QueueCacheDatabase(super.executor);

  final _active = <String, _DriftQueueCache>{};

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(pendingCancellations);
    },
  );

  OfflineQueueStore forUser(String namespace, ClientId userId) {
    final existing = _active[namespace];
    if (existing != null && existing.userId == userId) return existing;

    final cache = _DriftQueueCache(this, namespace, userId);
    _active[namespace] = cache;
    return cache;
  }

  Future<void> clearSession(String namespace) async {
    _active.remove(namespace);
    await transaction(() async {
      await (delete(
        cachedQueues,
      )..where((row) => row.namespace.equals(namespace))).go();
      await (delete(pendingCancellations)..where(
            (row) =>
                row.namespace.equals(namespace) & row.rejection.isNotNull(),
          ))
          .go();
    });
  }
}

final class _DriftQueueCache implements OfflineQueueStore {
  _DriftQueueCache(this.database, this.namespace, this.userId);

  final QueueCacheDatabase database;
  final String namespace;
  final ClientId userId;

  @override
  bool get isActive => identical(database._active[namespace], this);

  Expression<bool> _owns(PendingCancellations row) =>
      row.namespace.equals(namespace) & row.userId.equals(userId.value);

  SimpleSelectStatement<$CachedQueuesTable, CachedQueue> _snapshotQuery() =>
      database.select(database.cachedQueues)..where(
        (row) =>
            row.namespace.equals(namespace) & row.userId.equals(userId.value),
      );

  CachedQueueSnapshot? _fromRow(CachedQueue? row) {
    if (row == null) return null;
    final dto = QueueDto.fromJson(jsonObject(jsonDecode(row.payload)));
    return CachedQueueSnapshot(queueFromDto(dto), row.refreshedAt);
  }

  @override
  Stream<CachedQueueSnapshot?> watch() =>
      _snapshotQuery().watchSingleOrNull().map(_fromRow);

  QueuedCancellation _toOperation(PendingCancellation row) {
    final error = row.rejection;
    return QueuedCancellation(
      key: row.operationKey,
      entryId: QueueEntryId(row.entryId),
      expectedRevision: row.expectedRevision,
      attempts: row.attempts,
      rejection: error == null
          ? null
          : errorFromDto(ErrorDto.fromJson(jsonObject(jsonDecode(error)))),
    );
  }

  @override
  Stream<List<QueuedCancellation>> watchCancellations() =>
      (database.select(database.pendingCancellations)
            ..where(_owns)
            ..orderBy([(row) => OrderingTerm.asc(row.queuedAt)]))
          .watch()
          .map((rows) => rows.map(_toOperation).toList());

  @override
  Future<List<QueuedCancellation>> dueCancellations(DateTime now) async {
    if (!isActive) return const [];
    final rows =
        await (database.select(database.pendingCancellations)
              ..where(
                (row) =>
                    _owns(row) &
                    row.rejection.isNull() &
                    row.retryAt.isSmallerOrEqualValue(now),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.queuedAt)]))
            .get();
    return rows.map(_toOperation).toList();
  }

  @override
  Future<Result<QueueSnapshot>> enqueueCancellation(
    User actor,
    QueueEntryId entryId,
    int expectedRevision,
  ) => database.transaction(() async {
    if (!isActive) return const Failure(SessionExpired());
    if (actor.role != Role.client || actor.id != userId) {
      return const Failure(Forbidden());
    }
    final cached = _fromRow(await _snapshotQuery().getSingleOrNull());
    if (cached == null) return const Failure(RepositoryUnavailable());
    final entry = cached.snapshot.entries
        .where((entry) => entry.id == entryId)
        .firstOrNull;
    if (entry == null) return const Failure(NotFound());
    final validation = validateTransition(entry, QueueStatus.cancelled, actor);
    if (validation case Failure(:final error)) return Failure(error);
    if (entry.revision != expectedRevision) return const Failure(Conflict());

    final existing =
        await (database.select(database.pendingCancellations)
              ..where((row) => _owns(row) & row.entryId.equals(entryId.value)))
            .getSingleOrNull();
    if (existing != null && existing.rejection == null) {
      return Success(cached.snapshot);
    }

    final now = DateTime.now().toUtc();
    final random = Random.secure();
    final key = base64Url.encode(List.generate(18, (_) => random.nextInt(256)));
    await database
        .into(database.pendingCancellations)
        .insertOnConflictUpdate(
          PendingCancellation(
            namespace: namespace,
            userId: userId.value,
            entryId: entryId.value,
            operationKey: key,
            expectedRevision: expectedRevision,
            attempts: 0,
            queuedAt: now,
            retryAt: now,
          ),
        );
    return Success(cached.snapshot);
  });

  @override
  Future<void> deferCancellation(
    QueuedCancellation operation,
    DateTime retryAt,
  ) => _updateCancellation(
    operation,
    PendingCancellationsCompanion(
      attempts: Value(operation.attempts + 1),
      retryAt: Value(retryAt),
    ),
  );

  @override
  Future<void> rejectCancellation(
    QueuedCancellation operation,
    DomainError error,
  ) => database.transaction(() async {
    final changed = await _updateCancellation(
      operation,
      PendingCancellationsCompanion(
        rejection: Value(jsonEncode(errorToDto(error).toJson())),
      ),
    );
    if (changed == 0 || error is! CancellationTooLate) return;

    final entry = error.entry;
    if (entry.id != operation.entryId || entry.clientId != userId) return;
    final cached = _fromRow(await _snapshotQuery().getSingleOrNull());
    if (cached == null) return;
    final snapshot = cached.snapshot;
    final localEntry = snapshot.entries
        .where((item) => item.id == entry.id)
        .firstOrNull;
    if (localEntry == null || localEntry.revision >= entry.revision) return;
    final positions = snapshot.positions;

    await _writeSnapshot(
      CachedQueueSnapshot(
        QueueSnapshot(
          salons: snapshot.salons,
          services: snapshot.services,
          barbers: snapshot.barbers,
          entries: snapshot.entries.map(
            (item) => item.id == entry.id ? entry : item,
          ),
          positions: positions == null
              ? null
              : {
                  for (final position in positions.entries)
                    if (position.key != entry.id) position.key: position.value,
                },
          waitingCounts: snapshot.waitingCounts,
          businessTime: snapshot.businessTime,
        ),
        cached.refreshedAt,
      ),
    );
  });

  Future<int> _updateCancellation(
    QueuedCancellation operation,
    PendingCancellationsCompanion values,
  ) async {
    if (!isActive) return 0;
    return (database.update(database.pendingCancellations)
          ..where((row) => _owns(row) & row.operationKey.equals(operation.key)))
        .write(values);
  }

  @override
  Future<void> save(CachedQueueSnapshot value) =>
      saveAfterSync(value, const []);

  @override
  Future<void> saveAfterSync(
    CachedQueueSnapshot value,
    List<QueuedCancellation> delivered,
  ) => database.transaction(() async {
    if (!isActive) return;
    await _writeSnapshot(value);
    if (delivered.isNotEmpty) {
      await (database.delete(database.pendingCancellations)..where(
            (row) =>
                _owns(row) &
                row.operationKey.isIn(delivered.map((op) => op.key)),
          ))
          .go();
    }
  });

  Future<void> _writeSnapshot(CachedQueueSnapshot value) async {
    final snapshot = value.snapshot;
    final ownEntries = snapshot.entries
        .where((entry) => entry.clientId == userId)
        .toList();
    final ownIds = ownEntries.map((entry) => entry.id).toSet();
    final ownPositions = snapshot.positions?.entries.where(
      (position) => ownIds.contains(position.key),
    );
    final clientSnapshot = QueueSnapshot(
      salons: snapshot.salons,
      services: snapshot.services,
      barbers: snapshot.barbers,
      entries: ownEntries,
      positions: ownPositions == null ? null : Map.fromEntries(ownPositions),
      waitingCounts: snapshot.waitingCounts,
      businessTime: snapshot.businessTime,
    );
    await database
        .into(database.cachedQueues)
        .insertOnConflictUpdate(
          CachedQueue(
            namespace: namespace,
            userId: userId.value,
            payload: jsonEncode(queueToDto(clientSnapshot).toJson()),
            refreshedAt: value.refreshedAt.toUtc(),
          ),
        );
  }
}
