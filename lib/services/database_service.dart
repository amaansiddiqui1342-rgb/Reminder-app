import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task_model.dart';
import '../models/routine_model.dart';

/// Local SQLite database service for offline data persistence
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  static const String _tasksTable = 'tasks';
  static const String _routinesTable = 'routines';

  // Get database instance (creates if not exists)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize the SQLite database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'reminder_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  // Create all database tables
  Future<void> _createTables(Database db, int version) async {
    // Tasks table
    await db.execute('''
      CREATE TABLE $_tasksTable (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        deadline TEXT,
        priority INTEGER DEFAULT 1,
        category INTEGER DEFAULT 0,
        isCompleted INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');

    // Routine blocks table
    await db.execute('''
      CREATE TABLE $_routinesTable (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        category INTEGER DEFAULT 0,
        isCompleted INTEGER DEFAULT 0,
        isRecurring INTEGER DEFAULT 0,
        recurringDays TEXT DEFAULT '',
        taskId TEXT
      )
    ''');
  }

  // ==================== TASK OPERATIONS ====================

  /// Insert a new task
  Future<void> insertTask(Task task) async {
    final db = await database;
    await db.insert(
      _tasksTable,
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all tasks
  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tasksTable,
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  /// Get tasks by completion status
  Future<List<Task>> getTasksByStatus({required bool isCompleted}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tasksTable,
      where: 'isCompleted = ?',
      whereArgs: [isCompleted ? 1 : 0],
      orderBy: 'deadline ASC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  /// Get tasks by category
  Future<List<Task>> getTasksByCategory(TaskCategory category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tasksTable,
      where: 'category = ?',
      whereArgs: [category.index],
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  /// Update an existing task
  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update(
      _tasksTable,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  /// Delete a task by ID
  Future<void> deleteTask(String taskId) async {
    final db = await database;
    await db.delete(
      _tasksTable,
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  /// Get tasks due today
  Future<List<Task>> getTasksDueToday() async {
    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      _tasksTable,
      where: 'deadline >= ? AND deadline < ? AND isCompleted = 0',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // ==================== ROUTINE OPERATIONS ====================

  /// Insert a new routine block
  Future<void> insertRoutineBlock(RoutineBlock block) async {
    final db = await database;
    await db.insert(
      _routinesTable,
      block.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all routine blocks for a specific date
  Future<List<RoutineBlock>> getRoutineBlocksForDate(DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      _routinesTable,
      where: 'startTime >= ? AND startTime < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: 'startTime ASC',
    );

    // Also include recurring blocks for this weekday
    final weekday = date.weekday;
    final allRoutines = await db.query(_routinesTable, where: 'isRecurring = 1');
    final recurringBlocks = allRoutines
        .where((map) {
          final days = (map['recurringDays'] as String).split(',');
          return days.contains(weekday.toString());
        })
        .map((map) => RoutineBlock.fromMap(map))
        .toList();

    final dateBlocks = maps.map((map) => RoutineBlock.fromMap(map)).toList();

    // Merge and deduplicate
    final allIds = dateBlocks.map((b) => b.id).toSet();
    for (final block in recurringBlocks) {
      if (!allIds.contains(block.id)) {
        dateBlocks.add(block);
      }
    }

    dateBlocks.sort((a, b) => a.startTime.compareTo(b.startTime));
    return dateBlocks;
  }

  /// Update an existing routine block
  Future<void> updateRoutineBlock(RoutineBlock block) async {
    final db = await database;
    await db.update(
      _routinesTable,
      block.toMap(),
      where: 'id = ?',
      whereArgs: [block.id],
    );
  }

  /// Delete a routine block by ID
  Future<void> deleteRoutineBlock(String blockId) async {
    final db = await database;
    await db.delete(
      _routinesTable,
      where: 'id = ?',
      whereArgs: [blockId],
    );
  }

  /// Get productivity stats for a date range
  Future<Map<String, dynamic>> getProductivityStats(
      DateTime start, DateTime end) async {
    final db = await database;

    final totalTasks = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM $_tasksTable WHERE createdAt >= ? AND createdAt < ?',
      [start.toIso8601String(), end.toIso8601String()],
    ));

    final completedTasks = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM $_tasksTable WHERE createdAt >= ? AND createdAt < ? AND isCompleted = 1',
      [start.toIso8601String(), end.toIso8601String()],
    ));

    return {
      'totalTasks': totalTasks ?? 0,
      'completedTasks': completedTasks ?? 0,
      'completionRate': totalTasks != null && totalTasks > 0
          ? ((completedTasks ?? 0) / totalTasks * 100).round()
          : 0,
    };
  }

  /// Close the database
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
