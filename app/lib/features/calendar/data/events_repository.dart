import 'package:uuid/uuid.dart';

import '../../../core/models/calendar_event.dart';
import '../../../core/storage/local_database.dart';

class EventsRepository {
  EventsRepository(this._db);

  final LocalDatabase _db;
  final _uuid = const Uuid();

  Future<List<CalendarEvent>> listForDay(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return _db.listEventsBetween(start, end);
  }

  Future<List<CalendarEvent>> listUpcoming({int days = 7}) {
    final start = DateTime.now();
    final end = start.add(Duration(days: days));
    return _db.listEventsBetween(start, end);
  }

  Future<void> saveEvent({
    String? id,
    DateTime? createdAt,
    required String title,
    required DateTime startAt,
    required DateTime endAt,
    String? details,
    DateTime? remindAt,
  }) async {
    final now = DateTime.now();
    final event = CalendarEvent(
      id: id ?? _uuid.v4(),
      title: title.trim().isEmpty ? 'Untitled event' : title.trim(),
      details: details,
      startAt: startAt,
      endAt: endAt.isBefore(startAt) ? startAt : endAt,
      remindAt: remindAt,
      createdAt: createdAt ?? now,
      updatedAt: now,
    );
    await _db.upsertEvent(event);
  }

  Future<void> deleteEvent(String id) => _db.deleteEvent(id);
}
