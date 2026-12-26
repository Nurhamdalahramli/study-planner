import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/note_item.dart';
import '../models/schedule_item.dart';
import '../models/task_item.dart';

abstract class StudyLocalStorage {
  Future<List<NoteItem>> getNotes();
  Future<void> upsertNote(NoteItem note);
  Future<void> deleteNote(String id);

  Future<List<ScheduleItem>> getSchedules();
  Future<void> upsertSchedule(ScheduleItem schedule);
  Future<void> deleteSchedule(String id);

  Future<List<TaskItem>> getTasks();
  Future<void> upsertTask(TaskItem task);
  Future<void> deleteTask(String id);
}

class LocalDatabase implements StudyLocalStorage {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  static const _dbName = 'study_planner_navy.db';
  static const _dbVersion = 1;

  static const tableNotes = 'notes';
  static const tableSchedules = 'schedules';
  static const tableTasks = 'tasks';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    _database = await openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableNotes (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            course TEXT NOT NULL,
            is_important INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableSchedules (
            id TEXT PRIMARY KEY,
            course TEXT NOT NULL,
            day TEXT NOT NULL,
            time_slot TEXT NOT NULL,
            room TEXT NOT NULL,
            lecturer TEXT NOT NULL DEFAULT '',
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableTasks (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            course TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            deadline TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    return _database!;
  }

  // --- NOTES CRUD (Parameterized Queries) ---
  @override
  Future<List<NoteItem>> getNotes() async {
    final db = await database;
    final rows = await db.query(
      tableNotes,
      orderBy: 'is_important DESC, updated_at DESC',
    );
    return rows.map(NoteItem.fromMap).toList();
  }

  @override
  Future<void> upsertNote(NoteItem note) async {
    final db = await database;
    await db.insert(
      tableNotes,
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete(tableNotes, where: 'id = ?', whereArgs: [id]);
  }

  // --- SCHEDULES CRUD (Parameterized Queries) ---
  @override
  Future<List<ScheduleItem>> getSchedules() async {
    final db = await database;
    final rows = await db.query(tableSchedules, orderBy: 'time_slot ASC');
    return rows.map(ScheduleItem.fromMap).toList();
  }

  @override
  Future<void> upsertSchedule(ScheduleItem schedule) async {
    final db = await database;
    await db.insert(
      tableSchedules,
      schedule.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteSchedule(String id) async {
    final db = await database;
    await db.delete(tableSchedules, where: 'id = ?', whereArgs: [id]);
  }

  // --- TASKS CRUD (Parameterized Queries) ---
  @override
  Future<List<TaskItem>> getTasks() async {
    final db = await database;
    final rows = await db.query(
      tableTasks,
      orderBy: 'is_completed ASC, deadline ASC',
    );
    return rows.map(TaskItem.fromMap).toList();
  }

  @override
  Future<void> upsertTask(TaskItem task) async {
    final db = await database;
    await db.insert(
      tableTasks,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteTask(String id) async {
    final db = await database;
    await db.delete(tableTasks, where: 'id = ?', whereArgs: [id]);
  }
}
