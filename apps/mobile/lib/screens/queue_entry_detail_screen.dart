import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:frizeraj_ui/frizeraj_ui.dart';
import 'package:blocs/blocs.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/cached_queue_view.dart';
import '../widgets/mobile_scaffold.dart';

class QueueEntryDetailScreen extends StatelessWidget {
  const QueueEntryDetailScreen({super.key, required this.entryId});
  final QueueEntryId entryId;
  @override
  Widget build(BuildContext context) => MobileScaffold(
    title: 'Detalj prijave',
    backPath: '/entries',
    selectedIndex: 1,
    useCachedQueue: true,
    contentBuilder: (context, state, snapshot) {
      final bloc = context.read<QueueBloc>();
      final actor = bloc.actor;
      final cached = CachedQueueView.of(context);
      final cancellation = cached?.cancellationFor(entryId);
      final pending = cancellation != null && cancellation.rejection == null;
      final offlineEnabled = cached?.offlineCancellationEnabled ?? false;
      final entry = snapshot.entries
          .where((e) => e.id == entryId && canReadEntry(actor, e))
          .firstOrNull;
      if (entry == null) {
        return const Center(child: Text('Prijava nije pronađena.'));
      }
      return Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (pending) ...[
                          const Text('Otkazivanje čeka slanje'),
                          const SizedBox(height: 12),
                        ],
                        EntryInfo(entry: entry, snapshot: snapshot),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!pending &&
              validateTransition(entry, QueueStatus.cancelled, actor)
                  is Success<void>)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed:
                      state.busy ||
                          (!offlineEnabled &&
                              state.error is RepositoryUnavailable)
                      ? null
                      : () async {
                          if (await confirmAction(context, 'Otkaži prijavu?') &&
                              context.mounted) {
                            bloc.add(ChangeEntry(entry, QueueStatus.cancelled));
                            if (offlineEnabled) bloc.add(const LoadQueue());
                          }
                        },
                  child: const Text('Otkaži prijavu'),
                ),
              ),
            ),
        ],
      );
    },
  );
}
