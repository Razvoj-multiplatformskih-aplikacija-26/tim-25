import 'dart:async';

import 'package:flutter/material.dart';
import 'package:domain/domain.dart';
import 'package:blocs/blocs.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frizeraj_ui/frizeraj_ui.dart';

import 'dependencies.dart';
import 'router.dart';
import 'widgets/cached_queue_view.dart';

class FrizerajMobile extends StatefulWidget {
  const FrizerajMobile({
    super.key,
    this.repository,
    this.queueCache,
    this.actor,
    this.salonLocation = const UnsupportedSalonLocation(),
    this.onSessionExpired,
    this.initialLocation,
    this.minimumSplashDuration = StartupGate.defaultMinimumDisplayDuration,
  });
  final QueueRepository? repository;
  final QueueSnapshotCache? queueCache;
  final User? actor;
  final SalonLocation salonLocation;
  final VoidCallback? onSessionExpired;
  final String? initialLocation;
  final Duration minimumSplashDuration;
  @override
  State<FrizerajMobile> createState() => _FrizerajMobileState();
}

class _FrizerajMobileState extends State<FrizerajMobile>
    with WidgetsBindingObserver {
  late final dependencies = MobileDependencies(
    repository: widget.repository,
    actor: widget.actor,
    queueCache: widget.queueCache,
  );
  late final router = createMobileRouter(
    initialLocation: widget.initialLocation,
    salonLocation: widget.salonLocation,
  );
  late final _cachedQueue = widget.queueCache?.watch();
  late final _outbox = switch (widget.queueCache) {
    final OfflineQueueStore cache
        when widget.repository is CancellationSender =>
      cache,
    _ => null,
  };
  late final _cancellations = _outbox?.watchCancellations();
  Timer? _refreshTimer;
  DateTime _lastRefresh = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.queueCache == null) return;
    WidgetsBinding.instance.addObserver(this);
    _startRefreshTimer();
  }

  void _refresh() {
    final bloc = dependencies.queueBloc;
    if (!bloc.isClosed && !bloc.state.busy) {
      _lastRefresh = DateTime.now();
      bloc.add(const LoadQueue());
    }
  }

  void _startRefreshTimer() {
    _refreshTimer ??= Timer.periodic(
      Duration(seconds: _outbox == null ? 30 : 3),
      (_) => _refreshIfDue(),
    );
  }

  Future<void> _refreshIfDue() async {
    final now = DateTime.now();
    if (now.difference(_lastRefresh) >= const Duration(seconds: 30)) {
      _refresh();
      return;
    }
    final outbox = _outbox;
    if (outbox == null || dependencies.queueBloc.state.busy) return;
    try {
      final due = await outbox.dueCancellations(now);
      if (mounted && _refreshTimer != null && due.isNotEmpty) _refresh();
    } catch (_) {
      if (mounted && _refreshTimer != null) _refresh();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
      _startRefreshTimer();
    } else {
      _refreshTimer?.cancel();
      _refreshTimer = null;
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    if (widget.queueCache != null) WidgetsBinding.instance.removeObserver(this);
    router.dispose();
    dependencies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepositoryProvider<QueueRepository>.value(
        value: dependencies.repository,
        child: BlocProvider.value(
          value: dependencies.queueBloc,
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Frizeraj',
            theme: frizerajTheme(),
            routerConfig: router,
            builder: (context, child) => BlocConsumer<QueueBloc, QueueState>(
              listenWhen: (_, state) => state.error is SessionExpired,
              listener: (_, _) => widget.onSessionExpired?.call(),
              builder: (context, state) {
                final content = child ?? const SizedBox.shrink();
                if (_cachedQueue == null) return _startup(state, content);
                return StreamBuilder<CachedQueueSnapshot?>(
                  stream: _cachedQueue,
                  builder: (context, cache) =>
                      StreamBuilder<List<QueuedCancellation>>(
                        stream: _cancellations,
                        builder: (context, operations) => _startup(
                          state,
                          CachedQueueView(
                            value: cache.data,
                            readFailed: cache.hasError || operations.hasError,
                            offlineCancellationEnabled: _outbox != null,
                            cancellations: operations.data ?? const [],
                            child: content,
                          ),
                          cachedDataAvailable: cache.hasData,
                        ),
                      ),
                );
              },
            ),
          ),
        ),
      );

  Widget _startup(
    QueueState state,
    Widget child, {
    bool cachedDataAvailable = false,
  }) {
    final ready =
        state.phase == LoadPhase.data ||
        cachedDataAvailable ||
        (_cachedQueue != null &&
            state.phase == LoadPhase.failure &&
            state.error is! SessionExpired);
    return StartupGate(
      minimumDisplayDuration: widget.minimumSplashDuration,
      ready: ready,
      error: !ready && state.phase == LoadPhase.failure ? state.error : null,
      onRetry: _refresh,
      child: child,
    );
  }
}
