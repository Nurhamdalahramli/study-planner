import 'package:flutter/foundation.dart';

import '../models/lecturer_task.dart';
import '../models/note_item.dart';
import '../models/schedule_item.dart';
import '../models/task_item.dart';
import '../services/study_repository.dart';

enum TaskFilter { all, pending, approaching, completed }

class StudyState extends ChangeNotifier {
  StudyState({required this.repository});

  final StudyRepository repository;

  List<NoteItem> _notes = [];
  List<ScheduleItem> _schedules = [];
  List<TaskItem> _tasks = [];

  List<NoteItem> get notes => List.unmodifiable(_notes);
  List<ScheduleItem> get schedules => List.unmodifiable(_schedules);
  List<TaskItem> get tasks => List.unmodifiable(_tasks);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  String _lastSyncMessage = 'Belum disinkronkan';
  String get lastSyncMessage => _lastSyncMessage;

  String _selectedCourseFilter = 'Semua';
  String get selectedCourseFilter => _selectedCourseFilter;

  String _noteSearchQuery = '';
  String get noteSearchQuery => _noteSearchQuery;

  TaskFilter _taskFilter = TaskFilter.all;
  TaskFilter get taskFilter => _taskFilter;

  String _selectedDay = 'Senin';
  String get selectedDay => _selectedDay;

  List<String> get availableCourses {
    final set = <String>{
      'Pemrograman Mobile',
      'Rekayasa Perangkat Lunak',
      'Basis Data Lanjut',
      'Jaringan Komputer',
    };
    for (final n in _notes) {
      if (n.course.trim().isNotEmpty) set.add(n.course.trim());
    }
    for (final s in _schedules) {
      if (s.course.trim().isNotEmpty) set.add(s.course.trim());
    }
    for (final t in _tasks) {
      if (t.course.trim().isNotEmpty) set.add(t.course.trim());
    }
    final sorted = set.toList()..sort();
    return ['Semua', ...sorted];
  }

  List<NoteItem> get filteredNotes {
    return _notes.where((note) {
      final matchesCourse =
          _selectedCourseFilter == 'Semua' ||
          note.course.toLowerCase() == _selectedCourseFilter.toLowerCase();
      final q = _noteSearchQuery.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          note.title.toLowerCase().contains(q) ||
          note.content.toLowerCase().contains(q) ||
          note.course.toLowerCase().contains(q);
      return matchesCourse && matchesQuery;
    }).toList();
  }

  List<TaskItem> get approachingTasks {
    final now = DateTime.now();
    return _tasks
        .where((t) => !t.isCompleted && (t.isOverdue(now) || t.isApproachingDeadline(now)))
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  List<TaskItem> get filteredTasks {
    final now = DateTime.now();
    return _tasks.where((task) {
      return switch (_taskFilter) {
        TaskFilter.all => true,
        TaskFilter.pending => !task.isCompleted,
        TaskFilter.approaching =>
          !task.isCompleted &&
              (task.isOverdue(now) || task.isApproachingDeadline(now)),
        TaskFilter.completed => task.isCompleted,
      };
    }).toList();
  }

  List<ScheduleItem> schedulesForDay(String day) {
    return _schedules
        .where((s) => s.day.toLowerCase() == day.toLowerCase())
        .toList()
      ..sort((a, b) => a.timeSlot.compareTo(b.timeSlot));
  }

  double get taskCompletionRate {
    if (_tasks.isEmpty) return 0;
    final done = _tasks.where((t) => t.isCompleted).length;
    return done / _tasks.length;
  }

  int get completedTaskCount => _tasks.where((t) => t.isCompleted).length;

  int get unsyncedCount {
    final n = _notes.where((e) => !e.isSynced).length;
    final s = _schedules.where((e) => !e.isSynced).length;
    final t = _tasks.where((e) => !e.isSynced).length;
    return n + s + t;
  }

  void setCourseFilter(String course) {
    _selectedCourseFilter = course;
    notifyListeners();
  }

  void setNoteSearchQuery(String query) {
    _noteSearchQuery = query;
    notifyListeners();
  }

  void setTaskFilter(TaskFilter filter) {
    _taskFilter = filter;
    notifyListeners();
  }

  void setSelectedDay(String day) {
    _selectedDay = day;
    notifyListeners();
  }

  Future<void> loadInitialData({bool seedIfEmpty = true}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _notes = await repository.getLocalNotes();
      _schedules = await repository.getLocalSchedules();
      _tasks = await repository.getLocalTasks();

      if (seedIfEmpty &&
          _notes.isEmpty &&
          _schedules.isEmpty &&
          _tasks.isEmpty) {
        await _seedDemoData();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _seedDemoData() async {
    final now = DateTime.now();
    final demoNotes = [
      NoteItem(
        id: 'note-1',
        title: 'Ringkasan Provider & Selector',
        content:
            'Gunakan context.read untuk aksi satu kali (onPressed), context.watch untuk membangun ulang widget, dan Selector agar hanya bagian tertentu yang ter-rebuild.',
        course: 'Pemrograman Mobile',
        isImportant: true,
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      NoteItem(
        id: 'note-2',
        title: 'Normalisasi 3NF & Indeks SQLite',
        content:
            'Selalu gunakan parameterized query (whereArgs) untuk mencegah SQL injection dan tambahkan indeks pada kolom yang sering difilter.',
        course: 'Basis Data Lanjut',
        isImportant: false,
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    final demoSchedules = [
      const ScheduleItem(
        id: 'sch-1',
        course: 'Pemrograman Mobile',
        day: 'Senin',
        timeSlot: '08:00 - 10:30',
        room: 'Lab SE 301',
        lecturer: 'Dr. Rina Kusuma',
      ),
      const ScheduleItem(
        id: 'sch-2',
        course: 'Rekayasa Perangkat Lunak',
        day: 'Selasa',
        timeSlot: '10:30 - 12:10',
        room: 'Ruang R.204',
        lecturer: 'Budi Santoso, M.Kom',
      ),
      const ScheduleItem(
        id: 'sch-3',
        course: 'Basis Data Lanjut',
        day: 'Rabu',
        timeSlot: '13:00 - 15:30',
        room: 'Lab Basis Data',
        lecturer: 'Siti Aminah, M.T',
      ),
      const ScheduleItem(
        id: 'sch-4',
        course: 'Jaringan Komputer',
        day: 'Kamis',
        timeSlot: '09:00 - 11:30',
        room: 'Lab Jaringan 2',
        lecturer: 'Hendra Wijaya, M.Cs',
      ),
    ];

    final demoTasks = [
      TaskItem(
        id: 'task-1',
        title: 'Implementasi Offline-First SQLite + Sync',
        course: 'Pemrograman Mobile',
        description:
            'Pastikan jadwal dan tugas tetap muncul saat mode pesawat serta tersinkron ke Firestore.',
        deadline: now.add(const Duration(days: 1, hours: 6)),
        isCompleted: false,
      ),
      TaskItem(
        id: 'task-2',
        title: 'Review Dokumen SRS & Use Case',
        course: 'Rekayasa Perangkat Lunak',
        description: 'Periksa konsistensi user story dan diagram arsitektur.',
        deadline: now.add(const Duration(days: 2, hours: 12)),
        isCompleted: false,
      ),
      TaskItem(
        id: 'task-3',
        title: 'Latihan Query Join & Parameterized SQL',
        course: 'Basis Data Lanjut',
        description: 'Selesaikan 5 soal praktikum modul 9.',
        deadline: now.add(const Duration(days: 5)),
        isCompleted: true,
      ),
    ];

    for (final n in demoNotes) {
      await repository.saveNote(n);
    }
    for (final s in demoSchedules) {
      await repository.saveSchedule(s);
    }
    for (final t in demoTasks) {
      await repository.saveTask(t);
    }

    _notes = await repository.getLocalNotes();
    _schedules = await repository.getLocalSchedules();
    _tasks = await repository.getLocalTasks();
  }

  // --- NOTES ACTIONS ---
  Future<void> saveNote(NoteItem note, {String? uid}) async {
    await repository.saveNote(note, uid: uid);
    _notes = await repository.getLocalNotes();
    notifyListeners();
  }

  Future<void> toggleNoteImportant(NoteItem note, {String? uid}) async {
    await saveNote(
      note.copyWith(isImportant: !note.isImportant, updatedAt: DateTime.now()),
      uid: uid,
    );
  }

  Future<void> deleteNote(String id, {String? uid}) async {
    await repository.deleteNote(id, uid: uid);
    _notes = await repository.getLocalNotes();
    notifyListeners();
  }

  // --- SCHEDULES ACTIONS ---
  Future<void> saveSchedule(ScheduleItem schedule, {String? uid}) async {
    await repository.saveSchedule(schedule, uid: uid);
    _schedules = await repository.getLocalSchedules();
    notifyListeners();
  }

  Future<void> deleteSchedule(String id, {String? uid}) async {
    await repository.deleteSchedule(id, uid: uid);
    _schedules = await repository.getLocalSchedules();
    notifyListeners();
  }

  // --- TASKS ACTIONS ---
  Future<void> saveTask(TaskItem task, {String? uid}) async {
    await repository.saveTask(task, uid: uid);
    _tasks = await repository.getLocalTasks();
    notifyListeners();
  }

  Future<void> toggleTaskCompleted(TaskItem task, {String? uid}) async {
    await saveTask(task.copyWith(isCompleted: !task.isCompleted), uid: uid);
  }

  Future<void> deleteTask(String id, {String? uid}) async {
    await repository.deleteTask(id, uid: uid);
    _tasks = await repository.getLocalTasks();
    notifyListeners();
  }

  Future<void> importLecturerTask(LecturerTask source, {String? uid}) async {
    final newTask = TaskItem(
      id: 'api-${source.id ?? DateTime.now().millisecondsSinceEpoch}',
      title: source.title,
      course: 'Tugas Dosen (API)',
      description: 'Diimpor dari REST API JSONPlaceholder (/todos).',
      deadline: DateTime.now().add(const Duration(days: 3)),
      isCompleted: source.completed,
    );
    await saveTask(newTask, uid: uid);
  }

  // --- SYNC ---
  Future<String> syncNow(String? uid) async {
    _isSyncing = true;
    notifyListeners();
    try {
      final result = await repository.syncAll(uid);
      _notes = await repository.getLocalNotes();
      _schedules = await repository.getLocalSchedules();
      _tasks = await repository.getLocalTasks();
      _lastSyncMessage = result.message;
      return result.message;
    } catch (e) {
      _lastSyncMessage = 'Sinkronisasi gagal: $e';
      return _lastSyncMessage;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
