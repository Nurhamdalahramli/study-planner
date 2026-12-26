import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../services/firestore_service.dart';
import '../state/auth_state.dart';
import '../theme/navy_theme.dart';
import '../widgets/navy_widgets.dart';

class CloudRealtimePage extends StatelessWidget {
  const CloudRealtimePage({super.key, this.firestoreService});

  final StudyRemoteService? firestoreService;

  @override
  Widget build(BuildContext context) {
    final service = firestoreService ?? FirestoreService();
    final user = context.watch<AuthState>().user;

    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Realtime (Firestore)')),
      body: (!service.isAvailable || user == null || user.isOfflineGuest)
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: EmptyStateCard(
                  icon: Icons.cloud_queue_rounded,
                  title: 'Mode Offline / Firebase Belum Aktif',
                  subtitle:
                      'Masuk dengan akun Firebase Authentication setelah menjalankan flutterfire configure untuk melihat pembaruan Firestore secara realtime (StreamBuilder).',
                ),
              ),
            )
          : StreamBuilder<List<TaskItem>>(
              stream: service.watchTasks(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: EmptyStateCard(
                        icon: Icons.lock_outline_rounded,
                        title: 'Gagal Membaca Stream Firestore',
                        subtitle:
                            'Pastikan Security Rules mengizinkan akses untuk uid Anda.\n${snapshot.error}',
                      ),
                    ),
                  );
                }

                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: EmptyStateCard(
                        icon: Icons.cloud_done_outlined,
                        title: 'Belum Ada Tugas di Cloud',
                        subtitle:
                            'Tambahkan tugas baru atau tekan Sinkronkan pada Beranda untuk mengunggah data ke Firestore.',
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final task = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: Icon(
                          task.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.cloud_sync_rounded,
                          color: task.isCompleted
                              ? NavyColors.emeraldDone
                              : NavyColors.deepNavy,
                        ),
                        title: Text(
                          task.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${task.course} • Tenggat ${StudyDateHelper.formatDate(task.deadline)}',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
