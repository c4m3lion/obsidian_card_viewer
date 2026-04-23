class Note {
  final String path;
  final String title;
  final String content;
  final String folder;
  final DateTime modified;

  const Note({
    required this.path,
    required this.title,
    required this.content,
    required this.folder,
    required this.modified,
  });

  /// First non-empty, non-heading line as a short preview.
  String get preview {
    final lines = content.split('\n');
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty &&
          !trimmed.startsWith('#') &&
          !trimmed.startsWith('---')) {
        return trimmed.length > 160 ? '${trimmed.substring(0, 160)}…' : trimmed;
      }
    }
    return '';
  }

  Note copyWith({
    String? path,
    String? title,
    String? content,
    String? folder,
    DateTime? modified,
  }) {
    return Note(
      path: path ?? this.path,
      title: title ?? this.title,
      content: content ?? this.content,
      folder: folder ?? this.folder,
      modified: modified ?? this.modified,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Note && other.path == path;

  @override
  int get hashCode => path.hashCode;
}
