import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../voice/ui/voice_command_sheet.dart';
import '../logic/events_controller.dart';
import 'event_editor_screen.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDay = ref.watch(selectedDayProvider);
    final eventsAsync = ref.watch(eventsForSelectedDayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EventEditorScreen(initialDay: selectedDay),
          ),
        ),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: TableCalendar(
              firstDay: DateTime.utc(2000, 1, 1),
              lastDay: DateTime.utc(2100, 12, 31),
              focusedDay: selectedDay,
              selectedDayPredicate: (day) =>
                  isSameDay(day, selectedDay),
              onDaySelected: (newSelectedDay, _) {
                ref.read(selectedDayProvider.notifier).state = DateTime(
                  newSelectedDay.year,
                  newSelectedDay.month,
                  newSelectedDay.day,
                );
              },
              calendarFormat: CalendarFormat.month,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableGestures: AvailableGestures.horizontalSwipe,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Events',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          eventsAsync.when(
            data: (events) {
              if (events.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('No events for this day.')),
                );
              }
              return Column(
                children: [
                  for (final event in events)
                    ListTile(
                      title: Text(event.title),
                      subtitle: Text(
                        '${TimeOfDay.fromDateTime(event.startAt).format(context)} - '
                        '${TimeOfDay.fromDateTime(event.endAt).format(context)}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ref
                            .read(eventsForSelectedDayProvider.notifier)
                            .delete(event.id),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EventEditorScreen(
                            initialDay: selectedDay,
                            existing: event,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
            error: (err, _) =>
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Failed to load events: $err')),
                ),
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

