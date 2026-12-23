import 'package:domain/domain.dart';
import 'package:blocs/blocs.dart';
import 'package:use_cases/use_cases.dart';

import 'data/caching_queue_repository.dart';
import 'data/fake_queue_repository.dart';

final class MobileDependencies {
  MobileDependencies({
    QueueRepository? repository,
    User? actor,
    QueueSnapshotCache? queueCache,
  }) {
    final remote = repository ?? FakeQueueRepository();
    this.repository = queueCache == null
        ? remote
        : CachingQueueRepository(remote, queueCache);
    queueBloc = QueueBloc(
      repository: this.repository,
      actor: actor ?? demoClient,
    )..add(const LoadQueue());
  }
  late final QueueRepository repository;
  late final QueueBloc queueBloc;
  Future<void> dispose() => queueBloc.close();
}
