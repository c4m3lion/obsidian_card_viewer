import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/notes_provider.dart';

class NoteDetailScreen extends ConsumerWidget {
  final String encodedPath;

  const NoteDetailScreen({super.key, required this.encodedPath});

  String get _path => utf8.decode(base64Url.decode(encodedPath));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesState = ref.watch(notesProvider);
    final note = notesState.allNotes.where((n) => n.path == _path).firstOrNull;
    final colorScheme = Theme.of(context).colorScheme;

    if (note == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Note not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          note.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () => context.go('/note/$encodedPath/edit'),
          ),
          PopupMenuButton<_Action>(
            icon: const Icon(Icons.more_vert),
            onSelected: (action) =>
                _handleAction(context, ref, action, note.path, note.content),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _Action.share,
                child: Row(
                  children: [
                    Icon(Icons.share_outlined),
                    SizedBox(width: 12),
                    Text('Share'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: _Action.delete,
                child: Row(
                  children: [
                    Icon(Icons.delete_outlined, color: colorScheme.error),
                    const SizedBox(width: 12),
                    Text('Delete', style: TextStyle(color: colorScheme.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Meta info bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                if (note.folder.isNotEmpty) ...[
                  Icon(
                    Icons.folder_outlined,
                    size: 14,
                    color: colorScheme.primary.withValues(alpha: 0.8),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    note.folder,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.primary.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Icon(
                  Icons.access_time_outlined,
                  size: 14,
                  color: colorScheme.onSurface.withValues(alpha: 0.45),
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM d, y · HH:mm').format(note.modified),
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Markdown body
          Expanded(
            child: Markdown(
              data: note.content,
              selectable: true,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                  .copyWith(
                    p: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(height: 1.6),
                    h1: Theme.of(context).textTheme.headlineSmall,
                    h2: Theme.of(context).textTheme.titleLarge,
                    h3: Theme.of(context).textTheme.titleMedium,
                  ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/note/$encodedPath/edit'),
        tooltip: 'Edit',
        child: const Icon(Icons.edit),
      ),
    );
  }

  void _handleAction(
    BuildContext context,
    WidgetRef ref,
    _Action action,
    String path,
    String content,
  ) async {
    switch (action) {
      case _Action.share:
        await Share.share(content);
      case _Action.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete note?'),
            content: const Text(
              'This will permanently delete the file from your vault.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          await ref.read(notesProvider.notifier).deleteNote(path);
          if (context.mounted) context.go('/');
        }
    }
  }
}

enum _Action { share, delete }
