import 'dart:io';
import 'package:path/path.dart' as p;

import '../models/note.dart';

class NotesService {
  const NotesService();

  /// Lists all .md files recursively under [vaultPath].
  Future<List<Note>> listNotes(String vaultPath) async {
    final dir = Directory(vaultPath);
    if (!await dir.exists()) return [];

    final notes = <Note>[];
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File && entity.path.endsWith('.md')) {
        final note = await _readFile(entity, vaultPath);
        if (note != null) notes.add(note);
      }
    }
    return notes;
  }

  /// Returns a sorted list of top-level folder names under [vaultPath].
  Future<List<String>> listFolders(String vaultPath) async {
    final dir = Directory(vaultPath);
    if (!await dir.exists()) return [];

    final folders = <String>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is Directory) {
        final name = p.basename(entity.path);
        // Skip hidden dirs (e.g. .obsidian)
        if (!name.startsWith('.')) folders.add(name);
      }
    }
    folders.sort();
    return folders;
  }

  Future<Note?> _readFile(File file, String vaultPath) async {
    try {
      final content = await file.readAsString();
      final stat = await file.stat();
      final relativePath = p.relative(file.path, from: vaultPath);
      final parts = p.split(relativePath);
      final folder = parts.length > 1 ? parts.first : '';
      final fileName = p.basenameWithoutExtension(file.path);
      final title = _extractTitle(content, fileName);
      return Note(
        path: file.path,
        title: title,
        content: content,
        folder: folder,
        modified: stat.modified,
      );
    } catch (_) {
      return null;
    }
  }

  String _extractTitle(String content, String fallback) {
    for (final line in content.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('# ')) {
        return trimmed.substring(2).trim();
      }
    }
    return fallback;
  }

  Future<Note?> readNote(String path, String vaultPath) async {
    final file = File(path);
    return _readFile(file, vaultPath);
  }

  Future<void> writeNote(String path, String content) async {
    await File(path).writeAsString(content);
  }

  Future<void> deleteNote(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
