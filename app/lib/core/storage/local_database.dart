import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/calendar_event.dart';
import '../models/note.dart';

class LocalDatabase {
  LocalDatabase() : _dbFuture = _open();

  final Future<Database> _dbFuture;

  Future<Database> get database => _dbFuture;

  static Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'ideas_notes_calendar.db');

    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes(
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            tags_json TEXT NOT NULL,
            created_at_ms INTEGER NOT NULL,
            updated_at_ms INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE events(
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            details TEXT,
            start_at_ms INTEGER NOT NULL,
            end_at_ms INTEGER NOT NULL,
            remind_at_ms INTEGER,
            created_at_ms INTEGER NOT NULL,
            updated_at_ms INTEGER NOT NULL
          )
        ''');

        await db.execute('CREATE INDEX idx_notes_updated ON notes(updated_at_ms)');
        await db.execute('CREATE INDEX idx_events_start ON events(start_at_ms)');
      },
    );
  }

  Future<List<Note>> listNotes({String? query}) async {
    final db = await database;
    final where = (query == null || query.trim().isEmpty)
        ? null
        : '(title LIKE ? OR content LIKE ? OR tags_json LIKE ?)';
    final args = (where == null)
        ? null
        : <Object?>[
            '%$query%',
            '%$query%',
            '%$query%',
          ];

    final rows = await db.query(
      'notes',
      where: where,
      whereArgs: args,
      orderBy: 'updated_at_ms DESC',
    );

    return rows.map(_noteFromRow).toList(growable: false);
  }

  Future<Note?> getNote(String id) async {
    final db = await database;
    final rows = await db.query('notes', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return _noteFromRow(rows.first);
  }

  Future<void> upsertNote(Note note) async {
    final db = await database;
    await db.insert(
      'notes',
      _noteToRow(note),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CalendarEvent>> listEventsBetween(
    DateTime startInclusive,
    DateTime endExclusive,
  ) async {
    final db = await database;
    final rows = await db.query(
      'events',
      where: 'start_at_ms >= ? AND start_at_ms < ?',
      whereArgs: [
        startInclusive.millisecondsSinceEpoch,
        endExclusive.millisecondsSinceEpoch,
      ],
      orderBy: 'start_at_ms ASC',
    );

    return rows.map(_eventFromRow).toList(growable: false);
  }

  Future<void> upsertEvent(CalendarEvent event) async {
    final db = await database;
    await db.insert(
      'events',
      _eventToRow(event),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteEvent(String id) async {
    final db = await database;
    await db.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  static Map<String, Object?> _noteToRow(Note note) {
    return {
      'id': note.id,
      'title': note.title,
      'content': note.content,
      'tags_json': jsonEncode(note.tags),
      'created_at_ms': note.createdAt.millisecondsSinceEpoch,
      'updated_at_ms': note.updatedAt.millisecondsSinceEpoch,
    };
  }

  static Note _noteFromRow(Map<String, Object?> row) {
    return Note(
      id: row['id'] as String,
      title: row['title'] as String,
      content: row['content'] as String,
      tags: List<String>.from(
        (jsonDecode(row['tags_json'] as String) as List).cast<String>(),
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at_ms'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at_ms'] as int),
    );
  }

  static Map<String, Object?> _eventToRow(CalendarEvent event) {
    return {
      'id': event.id,
      'title': event.title,
      'details': event.details,
      'start_at_ms': event.startAt.millisecondsSinceEpoch,
      'end_at_ms': event.endAt.millisecondsSinceEpoch,
      'remind_at_ms': event.remindAt?.millisecondsSinceEpoch,
      'created_at_ms': event.createdAt.millisecondsSinceEpoch,
      'updated_at_ms': event.updatedAt.millisecondsSinceEpoch,
    };
  }

  static CalendarEvent _eventFromRow(Map<String, Object?> row) {
    return CalendarEvent(
      id: row['id'] as String,
      title: row['title'] as String,
      details: row['details'] as String?,
      startAt: DateTime.fromMillisecondsSinceEpoch(row['start_at_ms'] as int),
      endAt: DateTime.fromMillisecondsSinceEpoch(row['end_at_ms'] as int),
      remindAt: row['remind_at_ms'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row['remind_at_ms'] as int),
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at_ms'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at_ms'] as int),
    );
  }
}

