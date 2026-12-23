import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frizeraj_ui/frizeraj_ui.dart';
import 'package:blocs/blocs.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:use_cases/use_cases.dart';

import 'cached_queue_view.dart';
import 'mobile_navigation.dart';

class MobileScaffold extends StatelessWidget {
  const MobileScaffold({
    super.key,
    required this.title,
    this.contentBuilder,
    this.bodyBuilder,
    this.backPath,
    this.selectedIndex = 0,
    this.showActionError = true,
    this.showAppBar = true,
    this.showDemoBadge = true,
    this.useCachedQueue = false,
  }) : assert((contentBuilder == null) != (bodyBuilder == null));
  final String title;
  final String? backPath;
  final int selectedIndex;
  final bool showActionError;
  final bool showAppBar;
  final bool showDemoBadge;
  final bool useCachedQueue;
  final WidgetBuilder? bodyBuilder;
  final Widget Function(
    BuildContext context,
    QueueState state,
    QueueSnapshot snapshot,
  )?
  contentBuilder;
  @override
  Widget build(BuildContext context) => BlocBuilder<QueueBloc, QueueState>(
    builder: (context, state) {
      final bloc = context.read<QueueBloc>();
      final demo = SessionActions.of(context) == null;
      final queueView = CachedQueueView.of(context);
      final cache = useCachedQueue ? queueView : null;
      final rejected = queueView?.cancellations.reversed
          .where((operation) => operation.rejection != null)
          .firstOrNull
          ?.rejection;
      final snapshot = cache != null
          ? cache.value?.snapshot
          : state.phase == LoadPhase.data
          ? state.snapshot
          : null;
      final unavailable = state.error is RepositoryUnavailable;
      void refresh() => bloc.add(const LoadQueue());
      Widget body;
      if (bodyBuilder case final buildBody?) {
        body = buildBody(context);
      } else if (snapshot != null) {
        body = contentBuilder!(context, state, snapshot);
      } else if (state.phase == LoadPhase.failure ||
          (cache?.readFailed ?? false)) {
        body = ErrorView(
          error: state.error ?? const RepositoryUnavailable(),
          onRetry: refresh,
        );
      } else if (state.phase == LoadPhase.loading || state.busy) {
        body = const Center(child: CircularProgressIndicator());
      } else {
        body = ErrorView(
          error: const RepositoryUnavailable(),
          onRetry: refresh,
        );
      }
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          appBar: !showAppBar
              ? null
              : AppBar(
                  leading: backPath == null
                      ? const Padding(
                          padding: EdgeInsets.all(9),
                          child: BrandMark(),
                        )
                      : IconButton(
                          tooltip: 'Nazad',
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => context.go(backPath!),
                        ),
                  title: Row(
                    children: [
                      if (backPath != null) ...[
                        const BrandMark(size: 30),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      onPressed: state.busy ? null : refresh,
                      tooltip: 'Osveži',
                      icon: const Icon(Icons.refresh),
                    ),
                    if (demo)
                      PopupMenuButton<String>(
                        tooltip: 'Demo kontrole',
                        onSelected: (value) {
                          final repo = context.read<QueueRepository>();
                          if (repo is MemoryQueueStore) {
                            if (value == 'error') repo.failNextRequest = true;
                            if (value == 'empty') repo.emptyNextLoad = true;
                            refresh();
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'error',
                            child: Text('Simuliraj grešku'),
                          ),
                          PopupMenuItem(
                            value: 'empty',
                            child: Text('Prazan odgovor'),
                          ),
                        ],
                      ),
                  ],
                ),
          body: SafeArea(
            top: !showAppBar,
            bottom: false,
            child: Column(
              children: [
                if (showDemoBadge && demo) const DemoBadge(),
                if (rejected != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      'Otkazivanje je odbijeno. ${errorMessage(rejected)}',
                    ),
                  ),
                if (cache != null)
                  _QueueConnectionStatus(
                    refreshing: state.busy,
                    unavailable: unavailable,
                    refreshedAt: cache.value?.refreshedAt,
                    onRetry: refresh,
                  ),
                if (state.busy &&
                    (state.phase != LoadPhase.loading || snapshot != null))
                  const LinearProgressIndicator(),
                if (state.error != null &&
                    (snapshot != null || bodyBuilder != null) &&
                    (cache == null || !unavailable) &&
                    showActionError)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(child: Text(errorMessage(state.error!))),
                        TextButton(
                          onPressed: refresh,
                          child: Text(
                            unavailable ? 'Pokušaj ponovo' : 'Osveži',
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: body,
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: MobileNavigation(selectedIndex: selectedIndex),
        ),
      );
    },
  );
}

class _QueueConnectionStatus extends StatelessWidget {
  const _QueueConnectionStatus({
    required this.refreshing,
    required this.unavailable,
    required this.refreshedAt,
    required this.onRetry,
  });

  final bool refreshing;
  final bool unavailable;
  final DateTime? refreshedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final time = refreshedAt;
    final status = switch ((refreshing, unavailable, time)) {
      (true, _, _) => 'Provera veze sa serverom…',
      (_, true, _) => 'Nema veze sa serverom.',
      (_, _, null) => 'Veza sa serverom još nije proverena.',
      _ => 'Veza sa serverom je dostupna.',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$status\n${time == null ? 'Još nema uspešnog osvežavanja.' : 'Poslednje osvežavanje: ${dateLabel(time)}'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (unavailable && time != null)
            TextButton(onPressed: onRetry, child: const Text('Pokušaj ponovo')),
        ],
      ),
    );
  }
}
