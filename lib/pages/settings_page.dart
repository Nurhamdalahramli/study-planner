import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/fcm_service.dart';
import '../state/auth_state.dart';
import '../state/preferences_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final prefs = context.watch<PreferencesState>();
    final study = context.watch<StudyState>();
    final fcm = FcmService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan & Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Card
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: NavyColors.midnightNavy,
                child: Text(
                  (auth.user?.displayName.isNotEmpty == true
                          ? auth.user!.displayName[0]
                          : 'M')
                      .toUpperCase(),
                  style: const TextStyle(
                    color: NavyColors.amberGold,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: Text(
                auth.user?.displayName ?? 'Mahasiswa',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${auth.user?.email ?? "-"}\n${auth.user?.isOfflineGuest == true ? "Mode Lokal / Offline" : "Firebase Auth Aktif"}',
              ),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 14),

          // Theme & Preferences Card (shared_preferences)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Preferensi Aplikasi (shared_preferences)',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Terang'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Gelap'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('Sistem'),
                      ),
                    ],
                    selected: {prefs.themeMode},
                    onSelectionChanged: (set) {
                      prefs.setThemeMode(set.first);
                    },
                  ),
                  const Divider(height: 24),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.bookmark_outline_rounded),
                    title: const Text('Mata Kuliah Terakhir Dipilih'),
                    subtitle: Text(prefs.lastCourse),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Pengingat Tenggat Tugas'),
                    subtitle: const Text(
                      'Aktifkan notifikasi pengingat jadwal dan tugas',
                    ),
                    value: prefs.reminderEnabled,
                    onChanged: prefs.setReminderEnabled,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Offline-first Sync & FCM Status Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sinkronisasi & Notifikasi FCM',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.sync_rounded),
                    title: const Text('Status Sinkronisasi'),
                    subtitle: Text(
                      '${study.lastSyncMessage} (${study.unsyncedCount} item lokal belum sinkron)',
                    ),
                    trailing: FilledButton(
                      onPressed: study.isSyncing
                          ? null
                          : () async {
                              final msg = await study.syncNow(auth.user?.uid);
                              if (context.mounted) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text(msg)));
                              }
                            },
                      child: const Text('Sinkron'),
                    ),
                  ),
                  const Divider(height: 20),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Izin Notifikasi FCM'),
                    subtitle: Text(fcm.permissionStatus),
                  ),
                  if (fcm.currentToken != null)
                    SelectableText(
                      'Token FCM: ${fcm.currentToken}',
                      style: const TextStyle(fontSize: 11),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: NavyColors.coralAlert,
              side: const BorderSide(color: NavyColors.coralAlert),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              await auth.signOut();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Keluar dari Akun'),
          ),
        ],
      ),
    );
  }
}
