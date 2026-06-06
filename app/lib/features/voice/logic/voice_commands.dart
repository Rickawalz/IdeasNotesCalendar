sealed class VoiceCommand {
  const VoiceCommand();
}

class CreateNoteCommand extends VoiceCommand {
  const CreateNoteCommand({required this.title});
  final String title;
}

class AddEventCommand extends VoiceCommand {
  const AddEventCommand({
    required this.title,
    required this.startAt,
    required this.endAt,
  });

  final String title;
  final DateTime startAt;
  final DateTime endAt;
}

class AddReminderCommand extends VoiceCommand {
  const AddReminderCommand({
    required this.text,
    required this.remindAt,
  });

  final String text;
  final DateTime remindAt;
}

