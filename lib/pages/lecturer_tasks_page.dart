import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lecturer_task.dart';
import '../services/lecturer_task_api_service.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';

class LecturerTasksPage extends StatefulWidget {
  const LecturerTasksPage({super.key, this.apiService});

  final LecturerTaskApiService? apiService;

  @override
  State<LecturerTasksPage> createState() => _LecturerTasksPageState();
}

class _LecturerTasksPageState extends State<LecturerTasksPage> {
  late final LecturerTaskApiService _apiService;
  late Future<List<LecturerTask>> _tasksFuture;
  final List<LecturerTask> _postedTasks = [];

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? LecturerTaskApiService();
    _tasksFuture = _apiService.fetchLecturerTasks();
  }

  void _reload() {
    setState(() {
      _tasksFuture = _apiService.fetchLecturerTasks();
    });
  }

  Future<void> _openCreatePostDialog() async {
    final titleCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool submitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              title: const Text('Kirim Tugas Baru (POST API)'),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Tugas untuk /todos',
                    hintText: 'Contoh: Presentasi Proyek Flutter',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Judul wajib diisi'
                      : null,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submitting
                      ? null
                      : () => Navigator.pop(dialogCtx),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => submitting = true);
                          try {
                            final created = await _apiService
                                .createLecturerTask(
                                  title: titleCtrl.text.trim(),
                                );
                            if (!mounted) return;
                            setState(() => _postedTasks.insert(0, created));
                            if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'POST berhasil! ID tugas: ${created.id ?? 201}',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                            setDialogState(() => submitting = false);
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kirim POST'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthState, String?>((a) => a.user?.uid);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas dari Dosen (API)'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<LecturerTask>>(
        future: _tasksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Mengambil daftar tugas dari JSONPlaceholder...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: EmptyStateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'Gagal Memuat Tugas Dosen',
                  subtitle: snapshot.error.toString(),
                  action: FilledButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                  ),
                ),
              ),
            );
          }

          final apiItems = snapshot.data ?? [];
          final combined = [..._postedTasks, ...apiItems];

          if (combined.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: EmptyStateCard(
                  icon: Icons.inbox_outlined,
                  title: 'Belum Ada Tugas dari Dosen',
                  subtitle: 'Server mengembalikan daftar kosong.',
                  action: FilledButton(
                    onPressed: _reload,
                    child: const Text('Muat Ulang'),
                  ),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: combined.length,
            itemBuilder: (context, index) {
              final item = combined[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: item.completed
                        ? NavyColors.emeraldDone.withValues(alpha: 0.16)
                        : NavyColors.deepNavy.withValues(alpha: 0.12),
                    child: Icon(
                      item.completed
                          ? Icons.check_rounded
                          : Icons.assignment_outlined,
                      color: item.completed
                          ? NavyColors.emeraldDone
                          : NavyColors.deepNavy,
                    ),
                  ),
                  title: Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'ID #${item.id ?? "-"} • ${item.completed ? "Selesai" : "Aktif"}',
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      await context.read<StudyState>().importLecturerTask(
                        item,
                        uid: uid,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Tugas berhasil diimpor ke Daftar Tugas lokal.',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Impor'),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePostDialog,
        icon: const Icon(Icons.send_rounded),
        label: const Text('POST Tugas'),
      ),
    );
  }
}
