import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';
import 'tasks_page.dart';

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({super.key, required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthState, String?>((a) => a.user?.uid);
    final currentTask = context.select<StudyState, TaskItem>(
      (s) => s.tasks.firstWhere(
        (t) => t.id == task.id,
        orElse: () => task,
      ),
    );

    final badgeText = StudyDateHelper.deadlineBadge(
      currentTask.deadline,
      currentTask.isCompleted,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          IconButton(
            tooltip: 'Ubah Tugas',
            onPressed: () =>
                showTaskFormSheet(context, existing: currentTask, uid: uid),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus Tugas',
            onPressed: () async {
              await context.read<StudyState>().deleteTask(
                currentTask.id,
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
              gradient: const LinearGradient(
                colors: [NavyColors.midnightNavy, NavyColors.royalNavy],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      backgroundColor: NavyColors.amberGold,
                      side: BorderSide.none,
                      label: Text(
                        currentTask.course,
                        style: const TextStyle(
                          color: NavyColors.midnightNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Chip(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      side: BorderSide.none,
                      label: Text(
                        badgeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  currentTask.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: Color(0xFFB9CDE6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tenggat: ${StudyDateHelper.formatDate(currentTask.deadline)}',
                      style: const TextStyle(
                        color: Color(0xFFB9CDE6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Deskripsi Tugas',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentTask.description.isEmpty
                        ? 'Tidak ada deskripsi tambahan untuk tugas ini.'
                        : currentTask.description,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      Icon(
                        currentTask.isSynced
                            ? Icons.cloud_done_outlined
                            : Icons.storage_rounded,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          currentTask.isSynced
                              ? 'Tersimpan di SQLite & tersinkron ke Firestore'
                              : 'Tersimpan di SQLite lokal (menunggu sinkronisasi)',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: currentTask.isCompleted
                  ? NavyColors.slateBlue
                  : NavyColors.emeraldDone,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              context.read<StudyState>().toggleTaskCompleted(
                currentTask,
                uid: uid,
              );
            },
            icon: Icon(
              currentTask.isCompleted
                  ? Icons.undo_rounded
                  : Icons.check_circle_outline_rounded,
            ),
            label: Text(
              currentTask.isCompleted
                  ? 'Tandai Belum Selesai'
                  : 'Tandai Tugas Selesai',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
