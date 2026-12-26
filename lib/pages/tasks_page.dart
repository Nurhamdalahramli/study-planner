import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';
import 'task_detail_page.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthState, String?>((a) => a.user?.uid);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Consumer<StudyState>(
        builder: (context, study, _) {
          final tasks = study.filteredTasks;
          return Column(
            children: [
              // Filter bar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    _FilterPill(
                      label: 'Semua',
                      selected: study.taskFilter == TaskFilter.all,
                      onTap: () => study.setTaskFilter(TaskFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Belum Selesai',
                      selected: study.taskFilter == TaskFilter.pending,
                      onTap: () => study.setTaskFilter(TaskFilter.pending),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Mendekati Tenggat',
                      selected: study.taskFilter == TaskFilter.approaching,
                      onTap: () => study.setTaskFilter(TaskFilter.approaching),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Selesai',
                      selected: study.taskFilter == TaskFilter.completed,
                      onTap: () => study.setTaskFilter(TaskFilter.completed),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: tasks.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          EmptyStateCard(
                            icon: Icons.assignment_turned_in_outlined,
                            title: 'Daftar Tugas Kosong',
                            subtitle:
                                'Tambahkan tugas kuliah atau impor dari menu Tugas Dosen API.',
                            action: FilledButton.icon(
                              onPressed: () =>
                                  showTaskFormSheet(context, uid: uid),
                              icon: const Icon(Icons.add),
                              label: const Text('Buat Tugas'),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          final overdue = task.isOverdue();
                          final approaching = task.isApproachingDeadline();
                          final badgeColor = task.isCompleted
                              ? NavyColors.emeraldDone
                              : overdue
                              ? NavyColors.coralAlert
                              : approaching
                              ? NavyColors.amberGold
                              : NavyColors.slateBlue;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              leading: Checkbox(
                                value: task.isCompleted,
                                activeColor: NavyColors.emeraldDone,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                onChanged: (_) => study.toggleTaskCompleted(
                                  task,
                                  uid: uid,
                                ),
                              ),
                              title: Text(
                                task.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      task.course,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: badgeColor.withValues(
                                          alpha: 0.16,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        StudyDateHelper.deadlineBadge(
                                          task.deadline,
                                          task.isCompleted,
                                        ),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: badgeColor ==
                                                  NavyColors.amberGold
                                              ? NavyColors.midnightNavy
                                              : badgeColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => TaskDetailPage(task: task),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-task',
        onPressed: () => showTaskFormSheet(context, uid: uid),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Tugas'),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

Future<void> showTaskFormSheet(
  BuildContext context, {
  TaskItem? existing,
  String? uid,
}) async {
  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final courseCtrl = TextEditingController(
    text: existing?.course ?? 'Pemrograman Mobile',
  );
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  DateTime selectedDate =
      existing?.deadline ?? DateTime.now().add(const Duration(days: 2));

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
                      existing == null ? 'Tambah Tugas Baru' : 'Ubah Tugas',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul Tugas',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Judul tugas wajib diisi'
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
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi / Catatan Tugas',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_rounded),
                      title: const Text('Tenggat Waktu'),
                      subtitle: Text(StudyDateHelper.formatDate(selectedDate)),
                      trailing: TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: sheetCtx,
                            initialDate: selectedDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => selectedDate = picked);
                          }
                        },
                        child: const Text('Pilih Tanggal'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final item = TaskItem(
                          id:
                              existing?.id ??
                              'task-${DateTime.now().millisecondsSinceEpoch}',
                          title: titleCtrl.text.trim(),
                          course: courseCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          deadline: selectedDate,
                          isCompleted: existing?.isCompleted ?? false,
                        );
                        await context.read<StudyState>().saveTask(
                          item,
                          uid: uid,
                        );
                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      },
                      child: const Text('Simpan Tugas'),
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
