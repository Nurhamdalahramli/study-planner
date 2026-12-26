import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'services/fcm_service.dart';
import 'services/firestore_service.dart';
import 'services/study_repository.dart';
import 'state/auth_state.dart';
import 'state/preferences_state.dart';
import 'state/study_state.dart';
import 'storage/local_database.dart';
import 'storage/prefs_storage.dart';
import 'theme/navy_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await FcmService.instance.initialize();
  } catch (e) {
    debugPrint(
      '[StudyPlanner] Firebase belum dikonfigurasi, berjalan di mode offline-first: $e',
    );
  }

  final prefsState = PreferencesState(storage: SharedPrefsStorage());
  await prefsState.loadPreferences();

  final repository = StudyRepository(
    local: LocalDatabase.instance,
    remote: FirestoreService(),
  );

  runApp(
    StudyPlannerApp(
      preferencesState: prefsState,
      studyRepository: repository,
    ),
  );
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({
    super.key,
    required this.preferencesState,
    required this.studyRepository,
    this.authState,
  });

  final PreferencesState preferencesState;
  final StudyRepository studyRepository;
  final AuthState? authState;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>(
          create: (_) => authState ?? AuthState(),
        ),
        ChangeNotifierProvider<PreferencesState>.value(
          value: preferencesState,
        ),
        ChangeNotifierProvider<StudyState>(
          create: (_) => StudyState(repository: studyRepository),
        ),
      ],
      child: Selector<PreferencesState, ThemeMode>(
        selector: (_, prefs) => prefs.themeMode,
        builder: (context, themeMode, _) {
          return MaterialApp(
            title: 'StudyPlanner',
            debugShowCheckedModeBanner: false,
            theme: NavyTheme.lightTheme,
            darkTheme: NavyTheme.darkTheme,
            themeMode: themeMode,
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
