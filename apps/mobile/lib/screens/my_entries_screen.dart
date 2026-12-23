import 'package:flutter/material.dart';
import 'package:frizeraj_ui/frizeraj_ui.dart';
import 'package:blocs/blocs.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../widgets/cached_queue_view.dart';
import '../widgets/mobile_scaffold.dart';

class MyEntriesScreen extends StatelessWidget {
  const MyEntriesScreen({super.key});

  @override
  Widget build(BuildContext context) => MobileScaffold(
    title: 'Moje prijave',
    selectedIndex: 1,
    useCachedQueue: true,
    contentBuilder: (context, state, snapshot) {
      final actor = context.read<QueueBloc>().actor;
      final cached = CachedQueueView.of(context);
      final entries =
          snapshot.entries.where((e) => e.clientId == actor.id).toList()
            ..sort((a, b) => b.joinedAt.compareTo(a.joinedAt));
      if (entries.isEmpty) {
        return EmptyView(
          onRefresh: () => context.read<QueueBloc>().add(const LoadQueue()),
        );
      }
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeading('Tvoje posete', caption: '${entries.length} prijava'),
          for (final entry in entries) ...[
            QueueEntryCard(
              entry: entry,
              snapshot: snapshot,
              onTap: () => context.go('/entries/${entry.id.value}'),
            ),
            if (cached?.cancellationFor(entry.id) case final cancellation?
                when cancellation.rejection == null)
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 2, 12, 8),
                child: Text('Otkazivanje čeka slanje'),
              ),
          ],
        ],
      );
    },
  );
}
