import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/settings_provider.dart';
import '../models/note.dart';
import '../services/notes_service.dart';

enum SortOrder { titleAsc, titleDesc, dateNewest, dateOldest }

class NotesState {
  final List<Note> allNotes;
  final List<String> folders;
  final String? selectedFolder;
  final String searchQuery;
  final SortOrder sortOrder;
  final bool isLoading;
  final String? error;

  const NotesState({
    this.allNotes = const [],
    this.folders = const [],
    this.selectedFolder,
    this.searchQuery = '',
    this.sortOrder = SortOrder.dateNewest,
    this.isLoading = false,
    this.error,
  });

  List<Note> get filteredNotes {
    var notes = allNotes;

    if (selectedFolder != null && selectedFolder!.isNotEmpty) {
      notes = notes.where((n) => n.folder == selectedFolder).toList();
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      notes = notes
          .where(
            (n) =>
                n.title.toLowerCase().contains(query) ||
                n.content.toLowerCase().contains(query),
          )
          .toList();
    }

    notes = List.of(notes);
    switch (sortOrder) {
      case SortOrder.titleAsc:
        notes.sort((a, b) => a.title.compareTo(b.title));
      case SortOrder.titleDesc:
        notes.sort((a, b) => b.title.compareTo(a.title));
      case SortOrder.dateNewest:
        notes.sort((a, b) => b.modified.compareTo(a.modified));
      case SortOrder.dateOldest:
        notes.sort((a, b) => a.modified.compareTo(b.modified));
    }

    return notes;
  }

  NotesState copyWith({
    List<Note>? allNotes,
    List<String>? folders,
    Object? selectedFolder = _sentinel,
    String? searchQuery,
    SortOrder? sortOrder,
    bool? isLoading,
    Object? error = _sentinel,
  }) {
    return NotesState(
      allNotes: allNotes ?? this.allNotes,
      folders: folders ?? this.folders,
      selectedFolder: selectedFolder == _sentinel
          ? this.selectedFolder
          : selectedFolder as String?,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOrder: sortOrder ?? this.sortOrder,
      isLoading: isLoading ?? this.isLoading,
      error: error == _sentinel ? this.error : error as String?,
    );
  }
}

const _sentinel = Object();

class NotesNotifier extends StateNotifier<NotesState> {
  final Ref _ref;
  final NotesService _service;

  NotesNotifier(this._ref, this._service) : super(const NotesState());

  Future<void> loadNotes() async {
    final settings = _ref.read(settingsProvider).valueOrNull;
    if (settings?.vaultPath == null) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final notes = await _service.listNotes(settings!.vaultPath!);
      final folders = await _service.listFolders(settings.vaultPath!);
      state = state.copyWith(
        allNotes: notes,
        folders: folders,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setFolder(String? folder) {
    state = state.copyWith(selectedFolder: folder);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSortOrder(SortOrder order) {
    state = state.copyWith(sortOrder: order);
  }

  Future<void> deleteNote(String path) async {
    await _service.deleteNote(path);
    final updated = state.allNotes.where((n) => n.path != path).toList();
    state = state.copyWith(allNotes: updated);
  }

  Future<void> saveNote(String path, String content) async {
    final settings = _ref.read(settingsProvider).valueOrNull;
    if (settings?.vaultPath == null) return;
    await _service.writeNote(path, content);
    final updated = await _service.readNote(path, settings!.vaultPath!);
    if (updated != null) {
      final notes = [
        for (final n in state.allNotes)
          if (n.path == path) updated else n,
      ];
      state = state.copyWith(allNotes: notes);
    }
  }
}

final notesServiceProvider = Provider<NotesService>(
  (_) => const NotesService(),
);

final notesProvider = StateNotifierProvider<NotesNotifier, NotesState>((ref) {
  final service = ref.watch(notesServiceProvider);
  return NotesNotifier(ref, service);
});
