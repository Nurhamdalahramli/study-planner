import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/note_item.dart';
import '../models/task_item.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';
import 'lecturer_tasks_page.dart';
import 'note_detail_page.dart';
import 'task_detail_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final userName = context.select<AuthState, String>(
      (auth) => auth.user?.displayName ?? 'Mahasiswa',
    );
    final uid = context.select<AuthState, String?>((auth) => auth.user?.uid);
    final isSyncing = context.select<StudyState, bool>((s) => s.isSyncing);
    final unsyncedCount = context.select<StudyState, int>(
      (s) => s.unsyncedCount,
    );

    return RefreshIndicator(
      onRefresh: () => context.read<StudyState>().syncNow(uid),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          // Navy Command-Center Hero Card
          Selector<StudyState, ({int total, int done, double rate})>(
            selector: (_, s) => (
              total: s.tasks.length,
              done: s.completedTaskCount,
              rate: s.taskCompletionRate,
            ),
            builder: (context, stats, _) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NavyColors.midnightNavy,
                      NavyColors.deepNavy,
                      NavyColors.royalNavy,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: NavyColors.midnightNavy.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: NavyColors.amberGold.withValues(
                                    alpha: 0.18,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'SEMESTER AKTIF',
                                  style: TextStyle(
                                    color: NavyColors.amberGold,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Halo, $userName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${stats.done} dari ${stats.total} tugas telah selesai',
                                style: const TextStyle(
                                  color: Color(0xFFB8CCE6),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 68,
                          height: 68,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: stats.rate,
                                strokeWidth: 7,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.16,
                                ),
                                valueColor: const AlwaysStoppedAnimation(
                                  NavyColors.amberGold,
                                ),
                              ),
                              Text(
                                '${(stats.rate * 100).round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ActionChip(
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                          avatar: isSyncing
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: NavyColors.midnightNavy,
                                  ),
                                )
                              : const Icon(
                                  Icons.sync_rounded,
                                  size: 16,
                                  color: NavyColors.midnightNavy,
                                ),
                          label: Text(
                            unsyncedCount > 0
                                ? 'Sinkronkan ($unsyncedCount lokal)'
                                : 'Data Tersinkron',
                            style: const TextStyle(
                              color: NavyColors.midnightNavy,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          onPressed: isSyncing
                              ? null
                              : () async {
                                  final msg = await context
                                      .read<StudyState>()
                                      .syncNow(uid);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(msg)),
                                    );
                                  }
                                },
                        ),
                        ActionChip(
                          backgroundColor: NavyColors.amberGold,
                          side: BorderSide.none,
                          avatar: const Icon(
                            Icons.cloud_download_outlined,
                            size: 16,
                            color: NavyColors.midnightNavy,
                          ),
                          label: const Text(
                            'Tugas Dosen API',
                            style: TextStyle(
                              color: NavyColors.midnightNavy,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const LecturerTasksPage(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Quick Metrics Strip
          Consumer<StudyState>(
            builder: (context, study, _) {
              return Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      label: 'Mendesak',
                      value: '${study.approachingTasks.length}',
                      icon: Icons.alarm_on_rounded,
                      accent: NavyColors.coralAlert,
                      onTap: () => onNavigateTab(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      label: 'Jadwal',
                      value: '${study.schedules.length}',
                      icon: Icons.calendar_month_rounded,
                      accent: NavyColors.royalNavy,
                      onTap: () => onNavigateTab(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      label: 'Catatan',
                      value: '${study.notes.length}',
                      icon: Icons.menu_book_rounded,
                      accent: NavyColors.amberGold,
                      onTap: () => onNavigateTab(3),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),

          // Approaching Deadlines Section
          SectionHeader(
            title: 'Tugas Mendekati Tenggat',
            trailingLabel: 'Lihat Semua',
            onTrailingTap: () => onNavigateTab(2),
          ),
          const SizedBox(height: 8),
          Selector<StudyState, List<TaskItem>>(
            selector: (_, s) => s.approachingTasks,
            builder: (context, urgentTasks, _) {
              if (urgentTasks.isEmpty) {
                return const EmptyStateCard(
                  icon: Icons.verified_rounded,
                  title: 'Tidak Ada Tenggat Mendesak',
                  subtitle:
                      'Semua tugas dalam 3 hari ke depan sudah aman terkendali.',
                );
              }
              return Column(
                children: urgentTasks.take(3).map((task) {
                  final overdue = task.isOverdue();
                  final badgeColor = overdue
                      ? NavyColors.coralAlert
                      : NavyColors.amberGold;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          overdue
                              ? Icons.warning_amber_rounded
                              : Icons.schedule_rounded,
                          color: badgeColor,
                        ),
                      ),
                      title: Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${task.course} • ${StudyDateHelper.formatDate(task.deadline)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          StudyDateHelper.deadlineBadge(
                            task.deadline,
                            task.isCompleted,
                          ),
                          style: TextStyle(
                            color: overdue
                                ? NavyColors.coralAlert
                                : NavyColors.midnightNavy,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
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
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 18),

          // Pinned / Important Notes Section
          SectionHeader(
            title: 'Catatan Penting',
            trailingLabel: 'Buka Catatan',
            onTrailingTap: () => onNavigateTab(3),
          ),
          const SizedBox(height: 8),
          Selector<StudyState, List<NoteItem>>(
            selector: (_, s) => s.notes.where((n) => n.isImportant).toList(),
            builder: (context, pinned, _) {
              if (pinned.isEmpty) {
                return const EmptyStateCard(
                  icon: Icons.star_border_rounded,
                  title: 'Belum Ada Catatan Penting',
                  subtitle:
                      'Tandai bintang pada catatan kuliah agar muncul di beranda.',
                );
              }
              return Column(
                children: pinned.take(2).map((note) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const Icon(
                        Icons.star_rounded,
                        color: NavyColors.amberGold,
                      ),
                      title: Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${note.course} — ${note.content}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => NoteDetailPage(note: note),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: accent, size: 22),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
