import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/calendar_event.dart';
import '../../calendar/logic/events_controller.dart';

final upcomingEventsProvider =
    AsyncNotifierProvider<UpcomingEventsController, List<CalendarEvent>>(
  UpcomingEventsController.new,
);

class UpcomingEventsController extends AsyncNotifier<List<CalendarEvent>> {
  @override
  Future<List<CalendarEvent>> build() async {
    final repo = ref.read(eventsRepositoryProvider);
    return repo.listUpcoming(days: 7);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }
}
