import 'package:domain/domain.dart';
import 'package:flutter/widgets.dart';

class CachedQueueView extends InheritedWidget {
  const CachedQueueView({
    super.key,
    required this.value,
    required this.readFailed,
    required this.offlineCancellationEnabled,
    required this.cancellations,
    required super.child,
  });

  final CachedQueueSnapshot? value;
  final bool readFailed;
  final bool offlineCancellationEnabled;
  final List<QueuedCancellation> cancellations;

  QueuedCancellation? cancellationFor(QueueEntryId id) =>
      cancellations.where((operation) => operation.entryId == id).firstOrNull;

  static CachedQueueView? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CachedQueueView>();

  @override
  bool updateShouldNotify(CachedQueueView oldWidget) =>
      value != oldWidget.value ||
      readFailed != oldWidget.readFailed ||
      offlineCancellationEnabled != oldWidget.offlineCancellationEnabled ||
      cancellations != oldWidget.cancellations;
}
