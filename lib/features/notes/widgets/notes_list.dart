import 'package:flutter/material.dart';
import '../models/note.dart';
import 'note_card.dart';

class NotesList extends StatelessWidget {
  final List<Note> notes;

  const NotesList({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: notes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) =>
          NoteCard(note: notes[index], colorIndex: index),
    );
  }
}
