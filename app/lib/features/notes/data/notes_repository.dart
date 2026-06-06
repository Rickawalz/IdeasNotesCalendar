import 'package:uuid/uuid.dart';

import '../../../core/models/note.dart';
import '../../../core/storage/local_database.dart';

class NotesRepository {
  NotesRepository(this._db);

  final LocalDatabase _db;
  final _uuid = const Uuid();

  Future<List<Note>> listNotes({String? query}) => _db.listNotes(query: query);

  Future<void> saveNote({
    String? id,
    DateTime? createdAt,
    required String title,
    required String content,
    required List<String> tags,
  }) async {
    final now = DateTime.now();
    final note = Note(
      id: id ?? _uuid.v4(),
      title: title.trim().isEmpty ? 'Untitled' : title.trim(),
      content: content,
      tags: tags,
      createdAt: createdAt ?? now,
      updatedAt: now,
    );
    await _db.upsertNote(note);
  }

  Future<void> deleteNote(String id) => _db.deleteNote(id);
}
