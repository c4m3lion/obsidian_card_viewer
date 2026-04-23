import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/notes_provider.dart';

class NoteEditScreen extends ConsumerStatefulWidget {
  final String encodedPath;

  const NoteEditScreen({super.key, required this.encodedPath});

  @override
  ConsumerState<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends ConsumerState<NoteEditScreen> {
  late final TextEditingController _controller;
  bool _isDirty = false;
  bool _isSaving = false;

  String get _path => utf8.decode(base64Url.decode(widget.encodedPath));

  @override
  void initState() {
    super.initState();
    final note = ref
        .read(notesProvider)
        .allNotes
        .where((n) => n.path == _path)
        .firstOrNull;
    _controller = TextEditingController(text: note?.content ?? '');
    _controller.addListener(() {
      if (!_isDirty) setState(() => _isDirty = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await ref.read(notesProvider.notifier).saveNote(_path, _controller.text);
      if (mounted) {
        setState(() {
          _isDirty = false;
          _isSaving = false;
        });
        context.go('/note/${widget.encodedPath}');
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
      }
    }
  }

  Future<bool> _onPop() async {
    if (!_isDirty) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final notesState = ref.watch(notesProvider);
    final note = notesState.allNotes.where((n) => n.path == _path).firstOrNull;

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final canLeave = await _onPop();
          if (canLeave && context.mounted)
            context.go('/note/${widget.encodedPath}');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            note?.title ?? 'Edit Note',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          leading: BackButton(
            onPressed: () async {
              final canLeave = await _onPop();
              if (canLeave && context.mounted) {
                context.go('/note/${widget.encodedPath}');
              }
            },
          ),
          actions: [
            if (_isDirty)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Save'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
          ],
        ),
        body: TextField(
          controller: _controller,
          maxLines: null,
          expands: true,
          keyboardType: TextInputType.multiline,
          textAlignVertical: TextAlignVertical.top,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            height: 1.6,
          ),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.fromLTRB(16, 16, 16, 32),
            border: InputBorder.none,
            fillColor: Colors.transparent,
            filled: true,
            hintText: 'Start writing in Markdown…',
          ),
        ),
      ),
    );
  }
}
