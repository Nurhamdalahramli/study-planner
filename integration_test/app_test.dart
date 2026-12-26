import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:study_planner_navy/main.dart';
import 'package:study_planner_navy/services/study_repository.dart';
import 'package:study_planner_navy/state/auth_state.dart';
import 'package:study_planner_navy/state/preferences_state.dart';

import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('End-to-end StudyPlanner Navy flow', (tester) async {
    final prefsState = PreferencesState(storage: FakePreferencesStorage());
    await prefsState.loadPreferences();

    final repo = StudyRepository(
      local: FakeLocalStorage(),
      remote: FakeRemoteService(available: false),
    );

    await tester.pumpWidget(
      StudyPlannerApp(
        preferencesState: prefsState,
        studyRepository: repo,
        authState: AuthState(listenFirebase: false),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Masuk Mode Offline
    await tester.tap(find.text('Lanjut Mode Offline (Demo)'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas Mendekati Tenggat'), findsOneWidget);

    // 2. Buka Tab Jadwal
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Jadwal'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pemrograman Mobile'), findsWidgets);

    // 3. Buka Tab Tugas lalu buka Detail Tugas
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tugas'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Implementasi Offline-First SQLite + Sync'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Tugas'), findsOneWidget);

    // 4. Tandai Selesai
    await tester.tap(find.text('Tandai Tugas Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Tandai Belum Selesai'), findsOneWidget);
  });
}
