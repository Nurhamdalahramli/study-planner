import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:study_planner_navy/models/lecturer_task.dart';
import 'package:study_planner_navy/models/note_item.dart';
import 'package:study_planner_navy/models/schedule_item.dart';
import 'package:study_planner_navy/models/task_item.dart';
import 'package:study_planner_navy/services/lecturer_task_api_service.dart';
import 'package:study_planner_navy/services/study_repository.dart';
import 'package:study_planner_navy/state/preferences_state.dart';
import 'package:study_planner_navy/state/study_state.dart';

import '../helpers/fakes.dart';

void main() {
  group('Model Serialization & Logic', () {
    test('NoteItem toMap and fromMap round-trip preserves all fields', () {
      final now = DateTime(2026, 12, 21, 10, 30);
      final note = NoteItem(
        id: 'n-1',
        title: 'Arsitektur Provider',
        content: 'Pisahkan UI dan state dengan ChangeNotifier.',
        course: 'Pemrograman Mobile',
        isImportant: true,
        updatedAt: now,
        isSynced: true,
      );

      final restored = NoteItem.fromMap(note.toMap());
      expect(restored.id, 'n-1');
      expect(restored.title, 'Arsitektur Provider');
      expect(restored.course, 'Pemrograman Mobile');
      expect(restored.isImportant, isTrue);
      expect(restored.isSynced, isTrue);
      expect(restored.updatedAt, now);
    });

    test('ScheduleItem toFirestore and fromFirestore round-trip', () {
      const schedule = ScheduleItem(
        id: 's-1',
        course: 'Basis Data Lanjut',
        day: 'Rabu',
        timeSlot: '13:00 - 15:00',
        room: 'Lab BD',
        lecturer: 'Ibu Siti',
      );

      final restored = ScheduleItem.fromFirestore(
        schedule.id,
        schedule.toFirestore(),
      );
      expect(restored.course, 'Basis Data Lanjut');
      expect(restored.day, 'Rabu');
      expect(restored.room, 'Lab BD');
      expect(restored.isSynced, isTrue);
    });

    test('TaskItem detects approaching deadline and overdue accurately', () {
      final ref = DateTime(2026, 12, 21, 12, 0);
      final approaching = TaskItem(
        id: 't-1',
        title: 'Tugas H-2',
        course: 'RPL',
        deadline: ref.add(const Duration(days: 2)),
      );
      final overdue = TaskItem(
        id: 't-2',
        title: 'Tugas Lewat',
        course: 'RPL',
        deadline: ref.subtract(const Duration(hours: 5)),
      );
      final completed = approaching.copyWith(isCompleted: true);

      expect(approaching.isApproachingDeadline(ref), isTrue);
      expect(approaching.isOverdue(ref), isFalse);
      expect(overdue.isOverdue(ref), isTrue);
      expect(completed.isApproachingDeadline(ref), isFalse);
    });

    test('LecturerTask fromJson and toJson handle API payload', () {
      final json = {
        'id': 7,
        'userId': 2,
        'title': 'Susun laporan proyek akhir',
        'completed': false,
      };
      final parsed = LecturerTask.fromJson(json);
      expect(parsed.id, 7);
      expect(parsed.userId, 2);
      expect(parsed.title, 'Susun laporan proyek akhir');
      expect(parsed.toJson()['title'], 'Susun laporan proyek akhir');
    });
  });

  group('LecturerTaskApiService (REST API)', () {
    test('fetchLecturerTasks parses GET /todos response', () async {
      final client = FakeHttpClient((req) async {
        expect(req.method, 'GET');
        return http.Response(
          jsonEncode([
            {'id': 1, 'userId': 1, 'title': 'Tugas 1', 'completed': false},
            {'id': 2, 'userId': 1, 'title': 'Tugas 2', 'completed': true},
          ]),
          200,
        );
      });

      final service = LecturerTaskApiService(client: client);
      final result = await service.fetchLecturerTasks(limit: 2);
      expect(result.length, 2);
      expect(result.first.title, 'Tugas 1');
    });

    test('createLecturerTask sends POST /todos and returns created task', () async {
      final client = FakeHttpClient((req) async {
        expect(req.method, 'POST');
        return http.Response(
          jsonEncode({
            'id': 201,
            'userId': 1,
            'title': 'Presentasi Demo',
            'completed': false,
          }),
          201,
        );
      });

      final service = LecturerTaskApiService(client: client);
      final created = await service.createLecturerTask(
        title: 'Presentasi Demo',
      );
      expect(created.id, 201);
      expect(created.title, 'Presentasi Demo');
    });

    test('fetchLecturerTasks throws ApiException on non-200 status', () async {
      final client = FakeHttpClient(
        (_) async => http.Response('Server error', 500),
      );
      final service = LecturerTaskApiService(client: client);
      expect(
        () => service.fetchLecturerTasks(),
        throwsA(isA<ApiException>()),
      );
    });

    test('fetchLecturerTasks throws ApiException on timeout', () async {
      final client = FakeHttpClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('[]', 200);
      });
      final service = LecturerTaskApiService(
        client: client,
        timeout: const Duration(milliseconds: 30),
      );
      expect(
        () => service.fetchLecturerTasks(),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('PreferencesState & StudyState (Offline-First)', () {
    test('PreferencesState loads and persists themeMode and lastCourse', () async {
      final storage = FakePreferencesStorage();
      final state = PreferencesState(storage: storage);

      await state.loadPreferences();
      expect(state.themeMode, ThemeMode.light);
      expect(state.lastCourse, 'Semua');

      await state.setThemeMode(ThemeMode.dark);
      await state.setLastCourse('Pemrograman Mobile');
      expect(storage.themeMode, ThemeMode.dark);
      expect(storage.lastCourse, 'Pemrograman Mobile');
    });

    test('StudyState filters notes by course and toggles task status', () async {
      final local = FakeLocalStorage();
      final remote = FakeRemoteService(available: false);
      final repo = StudyRepository(local: local, remote: remote);
      final state = StudyState(repository: repo);

      await state.loadInitialData(seedIfEmpty: true);
      expect(state.notes.length, greaterThanOrEqualTo(2));

      state.setCourseFilter('Pemrograman Mobile');
      expect(
        state.filteredNotes.every((n) => n.course == 'Pemrograman Mobile'),
        isTrue,
      );

      final firstTask = state.tasks.first;
      final before = firstTask.isCompleted;
      await state.toggleTaskCompleted(firstTask);
      final updated = state.tasks.firstWhere((t) => t.id == firstTask.id);
      expect(updated.isCompleted, !before);
    });

    test('StudyRepository syncAll pushes unsynced local items to remote', () async {
      final local = FakeLocalStorage();
      final remote = FakeRemoteService(available: false);
      final repo = StudyRepository(local: local, remote: remote);

      final offlineTask = TaskItem(
        id: 'offline-1',
        title: 'Tugas Dibuat Saat Offline',
        course: 'Mobile',
        deadline: DateTime.now().add(const Duration(days: 2)),
      );
      await repo.saveTask(offlineTask, uid: 'uid-123');
      expect((await local.getTasks()).first.isSynced, isFalse);

      // Simulasi kembali online
      remote.available = true;
      final summary = await repo.syncAll('uid-123');
      expect(summary.pushedCount, 1);
      expect(remote.remoteTasks.containsKey('offline-1'), isTrue);
      expect((await local.getTasks()).first.isSynced, isTrue);
    });
  });
}
