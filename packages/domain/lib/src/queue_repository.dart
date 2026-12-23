import 'identifiers.dart';
import 'models.dart';
import 'result.dart';

final class CachedQueueSnapshot {
  const CachedQueueSnapshot(this.snapshot, this.refreshedAt);

  final QueueSnapshot snapshot;
  final DateTime refreshedAt;
}

abstract interface class QueueSnapshotCache {
  Stream<CachedQueueSnapshot?> watch();
  Future<void> save(CachedQueueSnapshot value);
}

final class QueuedCancellation {
  const QueuedCancellation({
    required this.key,
    required this.entryId,
    required this.expectedRevision,
    required this.attempts,
    this.rejection,
  });

  final String key;
  final QueueEntryId entryId;
  final int expectedRevision;
  final int attempts;
  final DomainError? rejection;
}

abstract interface class OfflineQueueStore implements QueueSnapshotCache {
  bool get isActive;
  Stream<List<QueuedCancellation>> watchCancellations();
  Future<List<QueuedCancellation>> dueCancellations(DateTime now);
  Future<Result<QueueSnapshot>> enqueueCancellation(
    User actor,
    QueueEntryId entryId,
    int expectedRevision,
  );
  Future<void> deferCancellation(
    QueuedCancellation operation,
    DateTime retryAt,
  );
  Future<void> rejectCancellation(
    QueuedCancellation operation,
    DomainError error,
  );
  Future<void> saveAfterSync(
    CachedQueueSnapshot value,
    List<QueuedCancellation> delivered,
  );
}

abstract interface class CancellationSender implements QueueRepository {
  Future<Result<void>> sendCancellation(QueuedCancellation operation);
}

abstract interface class QueueRepository {
  Future<Result<QueueSnapshot>> load();
  Future<Result<QueueSnapshot>> join({
    required User actor,
    required SalonId salonId,
    required ServiceId serviceId,
    required String note,
  });
  Future<Result<QueueSnapshot>> transition({
    required User actor,
    required QueueEntryId entryId,
    required int expectedRevision,
    required QueueStatus target,
  });
  Future<Result<QueueSnapshot>> setAvailability({
    required User actor,
    required BarberId barberId,
    required BarberAvailability availability,
  });
}
