import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/models/note.dart';
import '../data/notes_repository.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository(ref.watch(localDatabaseProvider));
});

final notesListControllerProvider =
    AsyncNotifierProvider<NotesListController, List<Note>>(
  NotesListController.new,
);

class NotesListController extends AsyncNotifier<List<Note>> {
  String _query = '';

  @override
  Future<List<Note>> build() async {
    final repo = ref.read(notesRepositoryProvider);
    return repo.listNotes(query: _query);
  }

  Future<void> setQuery(String query) async {
    _query = query;
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> delete(String id) async {
    final repo = ref.read(notesRepositoryProvider);
    await repo.deleteNote(id);
    state = await AsyncValue.guard(build);
  }
}
