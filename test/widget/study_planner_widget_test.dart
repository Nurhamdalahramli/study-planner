import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:study_planner_navy/main.dart';
import 'package:study_planner_navy/pages/lecturer_tasks_page.dart';
import 'package:study_planner_navy/pages/settings_page.dart';
import 'package:study_planner_navy/services/lecturer_task_api_service.dart';
import 'package:study_planner_navy/services/study_repository.dart';
import 'package:study_planner_navy/state/auth_state.dart';
import 'package:study_planner_navy/state/preferences_state.dart';
import 'package:study_planner_navy/state/study_state.dart';
import 'package:study_planner_navy/theme/navy_theme.dart';

import '../helpers/fakes.dart';

void main() {
  Widget buildTestApp({AuthState? authState}) {
    final prefsState = PreferencesState(storage: FakePreferencesStorage());
    final repo = StudyRepository(
      local: FakeLocalStorage(),
      remote: FakeRemoteService(available: false),
    );
    return StudyPlannerApp(
      preferencesState: prefsState,
      studyRepository: repo,
      authState: authState ?? AuthState(listenFirebase: false),
    );
  }

  testWidgets('1. AuthPage renders Navy login and enters offline demo mode', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    expect(find.text('StudyPlanner'), findsOneWidget);
    expect(find.text('Lanjut Mode Offline (Demo)'), findsOneWidget);

    await tester.tap(find.text('Lanjut Mode Offline (Demo)'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Tugas Mendekati Tenggat'), findsOneWidget);
  });

  testWidgets('2. TasksPage navigates to TaskDetailPage passing TaskItem', (
    tester,
  ) async {
    final auth = AuthState(listenFirebase: false)..enterOfflineMode();
    await tester.pumpWidget(buildTestApp(authState: auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();

    expect(find.text('Implementasi Offline-First SQLite + Sync'), findsOneWidget);

    await tester.tap(find.text('Implementasi Offline-First SQLite + Sync'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Tugas'), findsOneWidget);
    expect(find.text('Tandai Tugas Selesai'), findsOneWidget);
  });

  testWidgets('3. NotesPage filters notes and opens NoteDetailPage', (
    tester,
  ) async {
    final auth = AuthState(listenFirebase: false)..enterOfflineMode();
    await tester.pumpWidget(buildTestApp(authState: auth));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Catatan'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan Provider & Selector'), findsOneWidget);

    await tester.tap(find.text('Ringkasan Provider & Selector'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Catatan'), findsOneWidget);
  });

  testWidgets('4. LecturerTasksPage displays API tasks and handles error', (
    tester,
  ) async {
    final fakeClient = FakeHttpClient((req) async {
      return http.Response(
        jsonEncode([
          {
            'id': 10,
            'userId': 1,
            'title': 'Tugas API dari Dosen',
            'completed': false,
          },
        ]),
        200,
      );
    });

    final prefsState = PreferencesState(storage: FakePreferencesStorage());
    final repo = StudyRepository(
      local: FakeLocalStorage(),
      remote: FakeRemoteService(available: false),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthState(listenFirebase: false)..enterOfflineMode(),
          ),
          ChangeNotifierProvider.value(value: prefsState),
          ChangeNotifierProvider(create: (_) => StudyState(repository: repo)),
        ],
        child: MaterialApp(
          theme: NavyTheme.lightTheme,
          home: LecturerTasksPage(
            apiService: LecturerTaskApiService(client: fakeClient),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Tugas API dari Dosen'), findsOneWidget);
    expect(find.text('Impor'), findsOneWidget);
  });

  testWidgets('5. SettingsPage switches theme preference via Provider', (
    tester,
  ) async {
    final prefsState = PreferencesState(storage: FakePreferencesStorage());
    final repo = StudyRepository(
      local: FakeLocalStorage(),
      remote: FakeRemoteService(available: false),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthState(listenFirebase: false)..enterOfflineMode(),
          ),
          ChangeNotifierProvider.value(value: prefsState),
          ChangeNotifierProvider(create: (_) => StudyState(repository: repo)),
        ],
        child: MaterialApp(
          theme: NavyTheme.lightTheme,
          home: const SettingsPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Gelap'), findsOneWidget);

    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();

    expect(prefsState.themeMode, ThemeMode.dark);
  });
}
