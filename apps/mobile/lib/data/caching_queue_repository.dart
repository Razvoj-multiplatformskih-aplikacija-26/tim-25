import 'package:domain/domain.dart';

final class CachingQueueRepository implements QueueRepository {
  CachingQueueRepository(this.remote, this.cache);

  final QueueRepository remote;
  final QueueSnapshotCache cache;
  static const _retryDelays = [3, 10, 30, 60];

  Future<Result<QueueSnapshot>> _saveResponse(
    Future<Result<QueueSnapshot>> response,
  ) async {
    final result = await response;
    if (result case Success(:final value)) {
      await cache.save(CachedQueueSnapshot(value, DateTime.now()));
    }
    return result;
  }

  @override
  Future<Result<QueueSnapshot>> load() async {
    final outbox = cache;
    final sender = remote;
    if (outbox is! OfflineQueueStore || sender is! CancellationSender) {
      return _saveResponse(remote.load());
    }

    final delivered = <QueuedCancellation>[];
    for (final operation in await outbox.dueCancellations(DateTime.now())) {
      if (!outbox.isActive) return const Failure(SessionExpired());
      switch (await sender.sendCancellation(operation)) {
        case Success():
          delivered.add(operation);
        case Failure(error: SessionExpired()):
          return const Failure(SessionExpired());
        case Failure(error: RepositoryUnavailable()):
          final delay =
              _retryDelays[operation.attempts.clamp(
                0,
                _retryDelays.length - 1,
              )];
          await outbox.deferCancellation(
            operation,
            DateTime.now().add(Duration(seconds: delay)),
          );
          return const Failure(RepositoryUnavailable());
        case Failure(:final error):
          await outbox.rejectCancellation(operation, error);
      }
    }

    if (!outbox.isActive) return const Failure(SessionExpired());
    final result = await remote.load();
    if (result case Success(:final value)) {
      await outbox.saveAfterSync(
        CachedQueueSnapshot(value, DateTime.now()),
        delivered,
      );
    }
    return result;
  }

  @override
  Future<Result<QueueSnapshot>> join({
    required User actor,
    required SalonId salonId,
    required ServiceId serviceId,
    required String note,
  }) => _saveResponse(
    remote.join(
      actor: actor,
      salonId: salonId,
      serviceId: serviceId,
      note: note,
    ),
  );

  @override
  Future<Result<QueueSnapshot>> transition({
    required User actor,
    required QueueEntryId entryId,
    required int expectedRevision,
    required QueueStatus target,
  }) {
    final outbox = cache;
    if (outbox is OfflineQueueStore &&
        remote is CancellationSender &&
        actor.role == Role.client &&
        target == QueueStatus.cancelled) {
      return outbox.enqueueCancellation(actor, entryId, expectedRevision);
    }
    return _saveResponse(
      remote.transition(
        actor: actor,
        entryId: entryId,
        expectedRevision: expectedRevision,
        target: target,
      ),
    );
  }

  @override
  Future<Result<QueueSnapshot>> setAvailability({
    required User actor,
    required BarberId barberId,
    required BarberAvailability availability,
  }) => _saveResponse(
    remote.setAvailability(
      actor: actor,
      barberId: barberId,
      availability: availability,
    ),
  );
}
