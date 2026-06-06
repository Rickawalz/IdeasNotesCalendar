import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../calendar/ui/event_editor_screen.dart';
import '../../notes/ui/note_editor_screen.dart';
import '../../voice/ui/voice_command_sheet.dart';
import '../logic/upcoming_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingAsync = ref.watch(upcomingEventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic),
            tooltip: 'Voice command',
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const VoiceCommandSheet(),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Quick actions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
                ),
                icon: const Icon(Icons.note_add),
                label: const Text('New note'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EventEditorScreen(initialDay: DateTime.now()),
                  ),
                ),
                icon: const Icon(Icons.event),
                label: const Text('New event'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Upcoming (7 days)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          upcomingAsync.when(
            data: (events) {
              if (events.isEmpty) return const Text('No upcoming events.');
              return Card(
                child: Column(
                  children: [
                    for (final event in events)
                      ListTile(
                        title: Text(event.title),
                        subtitle: Text(
                          '${event.startAt.toLocal()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              );
            },
            error: (err, _) => Text('Failed to load upcoming events: $err'),
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
    );
  }
}

