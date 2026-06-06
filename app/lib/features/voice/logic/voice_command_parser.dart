import '../../../core/utils/natural_language_date.dart';
import 'voice_commands.dart';

class VoiceCommandParser {
  VoiceCommandParser({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  VoiceCommand? parse(String raw) {
    final input = raw.trim();
    if (input.isEmpty) return null;

    final createNote = RegExp(
      r'^create (?:a )?note(?: called)? (.+)$',
      caseSensitive: false,
    ).firstMatch(input);
    if (createNote != null) {
      final title = createNote.group(1)!.trim();
      return CreateNoteCommand(title: title);
    }

    final remind = RegExp(
      r'^remind me (.+?) at (.+?) to (.+)$',
      caseSensitive: false,
    ).firstMatch(input);
    if (remind != null) {
      final dateToken = remind.group(1)!.trim();
      final timeToken = remind.group(2)!.trim();
      final text = remind.group(3)!.trim();

      final date = NaturalLanguageDate.tryParseDateToken(_now(), dateToken);
      final time = NaturalLanguageDate.tryParseTimeToken(timeToken);
      if (date == null || time == null) return null;

      final remindAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      return AddReminderCommand(text: text, remindAt: remindAt);
    }

    final addEvent = RegExp(
      r'^(?:add|schedule) (.+?) (?:on )?(today|tomorrow|monday|tuesday|wednesday|thursday|friday|saturday|sunday|\d{4}-\d{2}-\d{2}) at (.+)$',
      caseSensitive: false,
    ).firstMatch(input);
    if (addEvent != null) {
      final title = addEvent.group(1)!.trim();
      final dateToken = addEvent.group(2)!.trim();
      final timeToken = addEvent.group(3)!.trim();

      final date = NaturalLanguageDate.tryParseDateToken(_now(), dateToken);
      final time = NaturalLanguageDate.tryParseTimeToken(timeToken);
      if (date == null || time == null) return null;

      final startAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      final endAt = startAt.add(const Duration(hours: 1));
      return AddEventCommand(title: title, startAt: startAt, endAt: endAt);
    }

    return null;
  }
}
