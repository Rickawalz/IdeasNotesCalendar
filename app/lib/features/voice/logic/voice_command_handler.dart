import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../calendar/logic/events_controller.dart';
import '../../dashboard/logic/upcoming_controller.dart';
import '../../notes/logic/notes_list_controller.dart';
import 'voice_commands.dart';

class VoiceCommandHandler {
  VoiceCommandHandler(this.ref);

  final Ref ref;

  Future<String> apply(VoiceCommand command) async {
    if (command is CreateNoteCommand) {
      await ref.read(notesRepositoryProvider).saveNote(
            title: command.title,
            content: '',
            tags: const [],
          );
      ref.invalidate(notesListControllerProvider);
      return 'Created note "${command.title}".';
    }

    if (command is AddEventCommand) {
      await ref.read(eventsRepositoryProvider).saveEvent(
            title: command.title,
            startAt: command.startAt,
            endAt: command.endAt,
          );
      ref.read(selectedDayProvider.notifier).state = DateTime(
        command.startAt.year,
        command.startAt.month,
        command.startAt.day,
      );
      ref.invalidate(eventsForSelectedDayProvider);
      ref.invalidate(upcomingEventsProvider);
      return 'Added event "${command.title}".';
    }

    if (command is AddReminderCommand) {
      final startAt = command.remindAt;
      await ref.read(eventsRepositoryProvider).saveEvent(
            title: command.text,
            startAt: startAt,
            endAt: startAt.add(const Duration(minutes: 30)),
            remindAt: command.remindAt,
          );
      ref.read(selectedDayProvider.notifier).state = DateTime(
        startAt.year,
        startAt.month,
        startAt.day,
      );
      ref.invalidate(eventsForSelectedDayProvider);
      ref.invalidate(upcomingEventsProvider);
      return 'Added reminder "${command.text}".';
    }

    return 'Unsupported command.';
  }
}
