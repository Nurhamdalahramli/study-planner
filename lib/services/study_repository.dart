import '../models/note_item.dart';
import '../models/schedule_item.dart';
import '../models/task_item.dart';
import '../storage/local_database.dart';
import 'firestore_service.dart';

class SyncSummary {
  const SyncSummary({
    required this.pushedCount,
    required this.pulledCount,
    required this.message,
  });

  final int pushedCount;
  final int pulledCount;
  final String message;
}

class StudyRepository {
  StudyRepository({
    required this.local,
    required this.remote,
  });

  final StudyLocalStorage local;
  final StudyRemoteService remote;

  // --- READ LOCAL (Offline-first) ---
  Future<List<NoteItem>> getLocalNotes() => local.getNotes();
  Future<List<ScheduleItem>> getLocalSchedules() => local.getSchedules();
  Future<List<TaskItem>> getLocalTasks() => local.getTasks();

  // --- SAVE (Offline-first: save SQLite first, then best-effort sync to Firestore) ---
  Future<NoteItem> saveNote(NoteItem note, {String? uid}) async {
    var current = note.copyWith(isSynced: false);
    await local.upsertNote(current);
    if (uid != null && remote.isAvailable) {
      try {
        await remote.saveNote(uid, current);
        current = current.copyWith(isSynced: true);
        await local.upsertNote(current);
      } catch (_) {
        // Tetap tersimpan secara lokal dengan isSynced = false
      }
    }
    return current;
  }

  Future<void> deleteNote(String id, {String? uid}) async {
    await local.deleteNote(id);
    if (uid != null && remote.isAvailable) {
      try {
        await remote.deleteNote(uid, id);
      } catch (_) {}
    }
  }

  Future<ScheduleItem> saveSchedule(ScheduleItem schedule, {String? uid}) async {
    var current = schedule.copyWith(isSynced: false);
    await local.upsertSchedule(current);
    if (uid != null && remote.isAvailable) {
      try {
        await remote.saveSchedule(uid, current);
        current = current.copyWith(isSynced: true);
        await local.upsertSchedule(current);
      } catch (_) {}
    }
    return current;
  }

  Future<void> deleteSchedule(String id, {String? uid}) async {
    await local.deleteSchedule(id);
    if (uid != null && remote.isAvailable) {
      try {
        await remote.deleteSchedule(uid, id);
      } catch (_) {}
    }
  }

  Future<TaskItem> saveTask(TaskItem task, {String? uid}) async {
    var current = task.copyWith(isSynced: false);
    await local.upsertTask(current);
    if (uid != null && remote.isAvailable) {
      try {
        await remote.saveTask(uid, current);
        current = current.copyWith(isSynced: true);
        await local.upsertTask(current);
      } catch (_) {}
    }
    return current;
  }

  Future<void> deleteTask(String id, {String? uid}) async {
    await local.deleteTask(id);
    if (uid != null && remote.isAvailable) {
      try {
        await remote.deleteTask(uid, id);
      } catch (_) {}
    }
  }

  /// Sinkronisasi dua arah: unggah item lokal yang belum tersinkron,
  /// lalu tarik data terbaru dari Firestore ke SQLite.
  Future<SyncSummary> syncAll(String? uid) async {
    if (uid == null || !remote.isAvailable) {
      return const SyncSummary(
        pushedCount: 0,
        pulledCount: 0,
        message: 'Mode offline aktif. Data tersimpan aman di SQLite lokal.',
      );
    }

    int pushed = 0;
    int pulled = 0;

    final localNotes = await local.getNotes();
    for (final note in localNotes.where((n) => !n.isSynced)) {
      await remote.saveNote(uid, note);
      await local.upsertNote(note.copyWith(isSynced: true));
      pushed++;
    }

    final localSchedules = await local.getSchedules();
    for (final schedule in localSchedules.where((s) => !s.isSynced)) {
      await remote.saveSchedule(uid, schedule);
      await local.upsertSchedule(schedule.copyWith(isSynced: true));
      pushed++;
    }

    final localTasks = await local.getTasks();
    for (final task in localTasks.where((t) => !t.isSynced)) {
      await remote.saveTask(uid, task);
      await local.upsertTask(task.copyWith(isSynced: true));
      pushed++;
    }

    final remoteNotes = await remote.fetchNotes(uid);
    for (final note in remoteNotes) {
      await local.upsertNote(note.copyWith(isSynced: true));
      pulled++;
    }

    final remoteSchedules = await remote.fetchSchedules(uid);
    for (final schedule in remoteSchedules) {
      await local.upsertSchedule(schedule.copyWith(isSynced: true));
      pulled++;
    }

    final remoteTasks = await remote.fetchTasks(uid);
    for (final task in remoteTasks) {
      await local.upsertTask(task.copyWith(isSynced: true));
      pulled++;
    }

    return SyncSummary(
      pushedCount: pushed,
      pulledCount: pulled,
      message: 'Sinkronisasi selesai ($pushed diunggah, $pulled diselaraskan).',
    );
  }
}
