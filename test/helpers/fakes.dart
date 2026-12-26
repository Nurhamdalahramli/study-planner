import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:study_planner_navy/models/note_item.dart';
import 'package:study_planner_navy/models/schedule_item.dart';
import 'package:study_planner_navy/models/task_item.dart';
import 'package:study_planner_navy/services/firestore_service.dart';
import 'package:study_planner_navy/storage/local_database.dart';
import 'package:study_planner_navy/storage/prefs_storage.dart';

class FakePreferencesStorage implements PreferencesStorage {
  ThemeMode themeMode = ThemeMode.light;
  String lastCourse = 'Semua';
  bool reminderEnabled = true;

  @override
  Future<ThemeMode> getThemeMode() async => themeMode;

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
  }

  @override
  Future<String> getLastCourse() async => lastCourse;

  @override
  Future<void> setLastCourse(String course) async {
    lastCourse = course;
  }

  @override
  Future<bool> getReminderEnabled() async => reminderEnabled;

  @override
  Future<void> setReminderEnabled(bool enabled) async {
    reminderEnabled = enabled;
  }
}

class FakeLocalStorage implements StudyLocalStorage {
  final Map<String, NoteItem> _notes = {};
  final Map<String, ScheduleItem> _schedules = {};
  final Map<String, TaskItem> _tasks = {};

  @override
  Future<List<NoteItem>> getNotes() async {
    final list = _notes.values.toList()
      ..sort((a, b) {
        if (a.isImportant != b.isImportant) {
          return a.isImportant ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return list;
  }

  @override
  Future<void> upsertNote(NoteItem note) async {
    _notes[note.id] = note;
  }

  @override
  Future<void> deleteNote(String id) async {
    _notes.remove(id);
  }

  @override
  Future<List<ScheduleItem>> getSchedules() async {
    final list = _schedules.values.toList()
      ..sort((a, b) => a.timeSlot.compareTo(b.timeSlot));
    return list;
  }

  @override
  Future<void> upsertSchedule(ScheduleItem schedule) async {
    _schedules[schedule.id] = schedule;
  }

  @override
  Future<void> deleteSchedule(String id) async {
    _schedules.remove(id);
  }

  @override
  Future<List<TaskItem>> getTasks() async {
    final list = _tasks.values.toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return a.deadline.compareTo(b.deadline);
      });
    return list;
  }

  @override
  Future<void> upsertTask(TaskItem task) async {
    _tasks[task.id] = task;
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.remove(id);
  }
}

class FakeRemoteService implements StudyRemoteService {
  FakeRemoteService({this.available = true});

  bool available;
  final Map<String, NoteItem> remoteNotes = {};
  final Map<String, ScheduleItem> remoteSchedules = {};
  final Map<String, TaskItem> remoteTasks = {};

  @override
  bool get isAvailable => available;

  @override
  Stream<List<NoteItem>> watchNotes(String uid) =>
      Stream.value(remoteNotes.values.toList());

  @override
  Stream<List<ScheduleItem>> watchSchedules(String uid) =>
      Stream.value(remoteSchedules.values.toList());

  @override
  Stream<List<TaskItem>> watchTasks(String uid) =>
      Stream.value(remoteTasks.values.toList());

  @override
  Future<void> saveNote(String uid, NoteItem note) async {
    remoteNotes[note.id] = note.copyWith(isSynced: true);
  }

  @override
  Future<void> deleteNote(String uid, String id) async {
    remoteNotes.remove(id);
  }

  @override
  Future<void> saveSchedule(String uid, ScheduleItem schedule) async {
    remoteSchedules[schedule.id] = schedule.copyWith(isSynced: true);
  }

  @override
  Future<void> deleteSchedule(String uid, String id) async {
    remoteSchedules.remove(id);
  }

  @override
  Future<void> saveTask(String uid, TaskItem task) async {
    remoteTasks[task.id] = task.copyWith(isSynced: true);
  }

  @override
  Future<void> deleteTask(String uid, String id) async {
    remoteTasks.remove(id);
  }

  @override
  Future<List<NoteItem>> fetchNotes(String uid) async =>
      remoteNotes.values.toList();

  @override
  Future<List<ScheduleItem>> fetchSchedules(String uid) async =>
      remoteSchedules.values.toList();

  @override
  Future<List<TaskItem>> fetchTasks(String uid) async =>
      remoteTasks.values.toList();
}

class FakeHttpClient extends http.BaseClient {
  FakeHttpClient(this._handler);

  final Future<http.Response> Function(http.BaseRequest request) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}
