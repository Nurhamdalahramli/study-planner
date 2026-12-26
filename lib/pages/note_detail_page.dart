import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_item.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';
import 'notes_page.dart';

class NoteDetailPage extends StatelessWidget {
  const NoteDetailPage({super.key, required this.note});

  final NoteItem note;

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthState, String?>((a) => a.user?.uid);
    final currentNote = context.select<StudyState, NoteItem>(
      (s) => s.notes.firstWhere(
        (n) => n.id == note.id,
        orElse: () => note,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Catatan'),
        actions: [
          IconButton(
            tooltip: 'Tandai Penting',
            onPressed: () => context.read<StudyState>().toggleNoteImportant(
              currentNote,
              uid: uid,
            ),
            icon: Icon(
              currentNote.isImportant
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              color: currentNote.isImportant
                  ? NavyColors.amberGold
                  : Colors.white,
            ),
          ),
          IconButton(
            tooltip: 'Ubah Catatan',
            onPressed: () =>
                showNoteFormSheet(context, existing: currentNote, uid: uid),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus Catatan',
            onPressed: () async {
              await context.read<StudyState>().deleteNote(
                currentNote.id,
                uid: uid,
              );
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: NavyColors.midnightNavy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  backgroundColor: NavyColors.amberGold,
                  side: BorderSide.none,
                  label: Text(
                    currentNote.course,
                    style: const TextStyle(
                      color: NavyColors.midnightNavy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  currentNote.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Diperbarui ${StudyDateHelper.formatDate(currentNote.updatedAt)}',
                  style: const TextStyle(
                    color: Color(0xFFB4C8E2),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                currentNote.content,
                style: const TextStyle(fontSize: 15, height: 1.65),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
