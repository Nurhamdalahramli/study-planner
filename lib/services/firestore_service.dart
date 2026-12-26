import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/note_item.dart';
import '../models/schedule_item.dart';
import '../models/task_item.dart';

abstract class StudyRemoteService {
  bool get isAvailable;

  Stream<List<TaskItem>> watchTasks(String uid);
  Stream<List<NoteItem>> watchNotes(String uid);
  Stream<List<ScheduleItem>> watchSchedules(String uid);

  Future<void> saveNote(String uid, NoteItem note);
  Future<void> deleteNote(String uid, String id);

  Future<void> saveSchedule(String uid, ScheduleItem schedule);
  Future<void> deleteSchedule(String uid, String id);

  Future<void> saveTask(String uid, TaskItem task);
  Future<void> deleteTask(String uid, String id);

  Future<List<NoteItem>> fetchNotes(String uid);
  Future<List<ScheduleItem>> fetchSchedules(String uid);
  Future<List<TaskItem>> fetchTasks(String uid);
}

class FirestoreService implements StudyRemoteService {
  FirestoreService({this.firestore});

  final FirebaseFirestore? firestore;

  @override
  bool get isAvailable => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _notesCol(String uid) =>
      _db.collection('users').doc(uid).collection('notes');

  CollectionReference<Map<String, dynamic>> _schedulesCol(String uid) =>
      _db.collection('users').doc(uid).collection('schedules');

  CollectionReference<Map<String, dynamic>> _tasksCol(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  @override
  Stream<List<TaskItem>> watchTasks(String uid) {
    if (!isAvailable) return const Stream.empty();
    return _tasksCol(uid).orderBy('deadline').snapshots().map(
          (snap) => snap.docs
              .map((doc) => TaskItem.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<NoteItem>> watchNotes(String uid) {
    if (!isAvailable) return const Stream.empty();
    return _notesCol(uid).orderBy('updatedAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((doc) => NoteItem.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<ScheduleItem>> watchSchedules(String uid) {
    if (!isAvailable) return const Stream.empty();
    return _schedulesCol(uid).snapshots().map(
          (snap) => snap.docs
              .map((doc) => ScheduleItem.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> saveNote(String uid, NoteItem note) async {
    if (!isAvailable) return;
    await _notesCol(uid).doc(note.id).set(note.toFirestore());
  }

  @override
  Future<void> deleteNote(String uid, String id) async {
    if (!isAvailable) return;
    await _notesCol(uid).doc(id).delete();
  }

  @override
  Future<void> saveSchedule(String uid, ScheduleItem schedule) async {
    if (!isAvailable) return;
    await _schedulesCol(uid).doc(schedule.id).set(schedule.toFirestore());
  }

  @override
  Future<void> deleteSchedule(String uid, String id) async {
    if (!isAvailable) return;
    await _schedulesCol(uid).doc(id).delete();
  }

  @override
  Future<void> saveTask(String uid, TaskItem task) async {
    if (!isAvailable) return;
    await _tasksCol(uid).doc(task.id).set(task.toFirestore());
  }

  @override
  Future<void> deleteTask(String uid, String id) async {
    if (!isAvailable) return;
    await _tasksCol(uid).doc(id).delete();
  }

  @override
  Future<List<NoteItem>> fetchNotes(String uid) async {
    if (!isAvailable) return [];
    final snap = await _notesCol(uid).get();
    return snap.docs
        .map((doc) => NoteItem.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<List<ScheduleItem>> fetchSchedules(String uid) async {
    if (!isAvailable) return [];
    final snap = await _schedulesCol(uid).get();
    return snap.docs
        .map((doc) => ScheduleItem.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<List<TaskItem>> fetchTasks(String uid) async {
    if (!isAvailable) return [];
    final snap = await _tasksCol(uid).get();
    return snap.docs
        .map((doc) => TaskItem.fromFirestore(doc.id, doc.data()))
        .toList();
  }
}
