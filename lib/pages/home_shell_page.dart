import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/fcm_service.dart';
import '../state/auth_state.dart';
import '../state/preferences_state.dart';
import '../state/study_state.dart';
import '../theme/navy_theme.dart';
import 'cloud_realtime_page.dart';
import 'dashboard_page.dart';
import 'lecturer_tasks_page.dart';
import 'notes_page.dart';
import 'schedule_page.dart';
import 'settings_page.dart';
import 'tasks_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _selectedIndex = 0;
  StreamSubscription<FcmNotificationLog>? _fcmSub;

  static const _titles = [
    'StudyPlanner',
    'Jadwal Kuliah',
    'Daftar Tugas',
    'Catatan Kuliah',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prefs = context.read<PreferencesState>();
      final study = context.read<StudyState>();
      final uid = context.read<AuthState>().user?.uid;

      study.setCourseFilter(prefs.lastCourse);
      study.loadInitialData();

      if (uid != null) {
        FcmService.instance.saveTokenForUser(uid);
      }
    });

    _fcmSub = FcmService.instance.onNotification.listen((notif) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: NavyColors.midnightNavy,
          content: Text('[${notif.source}] ${notif.title}: ${notif.body}'),
        ),
      );
    });
  }

  @override
  void dispose() {
    _fcmSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthState>().user;

    final pages = [
      DashboardPage(
        onNavigateTab: (index) => setState(() => _selectedIndex = index),
      ),
      const SchedulePage(),
      const TasksPage(),
      const NotesPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
              );
            },
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [NavyColors.midnightNavy, NavyColors.royalNavy],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const CircleAvatar(
                    backgroundColor: NavyColors.amberGold,
                    child: Icon(
                      Icons.school_rounded,
                      color: NavyColors.midnightNavy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.displayName ?? 'Mahasiswa',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    user?.email ?? 'StudyPlanner Navy',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFB5CAE4),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.cloud_download_outlined),
              title: const Text('Tugas dari Dosen (REST API)'),
              subtitle: const Text('JSONPlaceholder GET & POST'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const LecturerTasksPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.stream_rounded),
              title: const Text('Cloud Realtime (Firestore)'),
              subtitle: const Text('StreamBuilder per pengguna'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CloudRealtimePage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Pengaturan & FCM'),
              subtitle: const Text('Tema, preferensi, sinkronisasi'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.logout_rounded,
                color: NavyColors.coralAlert,
              ),
              title: const Text(
                'Keluar',
                style: TextStyle(color: NavyColors.coralAlert),
              ),
              onTap: () async {
                Navigator.pop(context);
                await context.read<AuthState>().signOut();
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.task_alt_rounded),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Catatan',
          ),
        ],
      ),
    );
  }
}
