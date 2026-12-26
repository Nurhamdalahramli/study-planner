import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_item.dart';
import '../state/auth_state.dart';
import '../state/preferences_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';
import 'note_detail_page.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthState, String?>((a) => a.user?.uid);
    final study = context.watch<StudyState>();
    final courses = study.availableCourses;
    final notes = study.filteredNotes;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari judul atau isi catatan...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: study.setNoteSearchQuery,
            ),
          ),
          // Course Filter Chips (also saved to shared_preferences!)
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: courses.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final course = courses[index];
                final selected = study.selectedCourseFilter == course;
                return ChoiceChip(
                  selected: selected,
                  label: Text(
                    course,
                    style: TextStyle(
                      color: selected ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onSelected: (_) {
                    study.setCourseFilter(course);
                    context.read<PreferencesState>().setLastCourse(course);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: notes.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      EmptyStateCard(
                        icon: Icons.note_alt_outlined,
                        title: 'Belum Ada Catatan Kuliah',
                        subtitle:
                            'Catat poin penting perkuliahan dan kelompokkan per mata kuliah.',
                        action: FilledButton.icon(
                          onPressed: () => showNoteFormSheet(context, uid: uid),
                          icon: const Icon(Icons.add),
                          label: const Text('Tulis Catatan'),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => NoteDetailPage(note: note),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: NavyColors.deepNavy.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        note.course,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Tandai Penting',
                                      onPressed: () =>
                                          study.toggleNoteImportant(
                                            note,
                                            uid: uid,
                                          ),
                                      icon: Icon(
                                        note.isImportant
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        color: note.isImportant
                                            ? NavyColors.amberGold
                                            : NavyColors.slateBlue,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  note.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  note.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.72),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Diperbarui ${StudyDateHelper.formatDate(note.updatedAt)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.55),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-note',
        onPressed: () => showNoteFormSheet(context, uid: uid),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Catatan'),
      ),
    );
  }
}

Future<void> showNoteFormSheet(
  BuildContext context, {
  NoteItem? existing,
  String? uid,
}) async {
  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final courseCtrl = TextEditingController(
    text: existing?.course ?? 'Pemrograman Mobile',
  );
  final contentCtrl = TextEditingController(text: existing?.content ?? '');
  bool isImportant = existing?.isImportant ?? false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (sheetCtx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null
                          ? 'Tambah Catatan Kuliah'
                          : 'Ubah Catatan Kuliah',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul Catatan',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Judul wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: courseCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Mata Kuliah',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Mata kuliah wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: contentCtrl,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Isi Catatan',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Isi catatan wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tandai sebagai Catatan Penting'),
                      value: isImportant,
                      onChanged: (v) => setModalState(() => isImportant = v),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final note = NoteItem(
                          id:
                              existing?.id ??
                              'note-${DateTime.now().millisecondsSinceEpoch}',
                          title: titleCtrl.text.trim(),
                          course: courseCtrl.text.trim(),
                          content: contentCtrl.text.trim(),
                          isImportant: isImportant,
                          updatedAt: DateTime.now(),
                        );
                        await context.read<StudyState>().saveNote(
                          note,
                          uid: uid,
                        );
                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      },
                      child: const Text('Simpan Catatan'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
