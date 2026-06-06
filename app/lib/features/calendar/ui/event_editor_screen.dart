import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/calendar_event.dart';
import '../../dashboard/logic/upcoming_controller.dart';
import '../logic/events_controller.dart';

class EventEditorScreen extends ConsumerStatefulWidget {
  const EventEditorScreen({super.key, required this.initialDay, this.existing});

  final DateTime initialDay;
  final CalendarEvent? existing;

  @override
  ConsumerState<EventEditorScreen> createState() => _EventEditorScreenState();
}

class _EventEditorScreenState extends ConsumerState<EventEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _detailsController;
  late DateTime _startAt;
  late DateTime _endAt;
  DateTime? _remindAt;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _detailsController = TextEditingController(text: existing?.details ?? '');
    final base = widget.initialDay;
    _startAt = existing?.startAt ?? DateTime(base.year, base.month, base.day, 9);
    _endAt = existing?.endAt ?? DateTime(base.year, base.month, base.day, 10);
    _remindAt = existing?.remindAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({
    required DateTime current,
    required ValueChanged<DateTime> onChanged,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (picked == null) return;
    onChanged(
      DateTime(
        current.year,
        current.month,
        current.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(eventsRepositoryProvider);
    final existing = widget.existing;

    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'New Event' : 'Edit Event'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () async {
              await repo.saveEvent(
                id: existing?.id,
                createdAt: existing?.createdAt,
                title: _titleController.text,
                details: _detailsController.text.trim().isEmpty
                    ? null
                    : _detailsController.text.trim(),
                startAt: _startAt,
                endAt: _endAt,
                remindAt: _remindAt,
              );
              ref.read(selectedDayProvider.notifier).state = DateTime(
                _startAt.year,
                _startAt.month,
                _startAt.day,
              );
              ref.invalidate(eventsForSelectedDayProvider);
              ref.invalidate(upcomingEventsProvider);
              if (!mounted) return;
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _detailsController,
              decoration: const InputDecoration(labelText: 'Details'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Starts'),
              subtitle: Text(TimeOfDay.fromDateTime(_startAt).format(context)),
              trailing: const Icon(Icons.schedule),
              onTap: () => _pickTime(
                current: _startAt,
                onChanged: (dt) => setState(() => _startAt = dt),
              ),
            ),
            ListTile(
              title: const Text('Ends'),
              subtitle: Text(TimeOfDay.fromDateTime(_endAt).format(context)),
              trailing: const Icon(Icons.schedule),
              onTap: () => _pickTime(
                current: _endAt,
                onChanged: (dt) => setState(() => _endAt = dt),
              ),
            ),
            SwitchListTile(
              title: const Text('Reminder'),
              subtitle: Text(
                _remindAt == null
                    ? 'Off'
                    : TimeOfDay.fromDateTime(_remindAt!).format(context),
              ),
              value: _remindAt != null,
              onChanged: (enabled) async {
                if (!enabled) {
                  setState(() => _remindAt = null);
                  return;
                }
                await _pickTime(
                  current: _startAt.subtract(const Duration(minutes: 15)),
                  onChanged: (dt) => setState(() => _remindAt = dt),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
