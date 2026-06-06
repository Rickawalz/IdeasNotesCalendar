import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/models/calendar_event.dart';
import '../data/events_repository.dart';

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepository(ref.watch(localDatabaseProvider));
});

final eventsForSelectedDayProvider =
    AsyncNotifierProvider<EventsForSelectedDayController, List<CalendarEvent>>(
  EventsForSelectedDayController.new,
);

final selectedDayProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

class EventsForSelectedDayController extends AsyncNotifier<List<CalendarEvent>> {
  @override
  Future<List<CalendarEvent>> build() async {
    final day = ref.watch(selectedDayProvider);
    final repo = ref.read(eventsRepositoryProvider);
    return repo.listForDay(day);
  }

  Future<void> delete(String id) async {
    final repo = ref.read(eventsRepositoryProvider);
    await repo.deleteEvent(id);
    state = await AsyncValue.guard(build);
  }
}
