import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

/// Provider for managing tasks state across the app
class TaskProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final NotificationService _notifications = NotificationService();
  final _uuid = const Uuid();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String _filterCategory = 'all';
  String _sortBy = 'deadline'; // 'deadline', 'priority', 'created'

  // Getters
  bool get isLoading => _isLoading;
  String get filterCategory => _filterCategory;
  String get sortBy => _sortBy;

  List<Task> get allTasks => _tasks;

  List<Task> get pendingTasks =>
      _filteredTasks.where((t) => !t.isCompleted).toList();

  List<Task> get completedTasks =>
      _filteredTasks.where((t) => t.isCompleted).toList();

  List<Task> get todayTasks {
    final today = DateTime.now();
    return _tasks.where((t) {
      if (t.deadline == null) return false;
      return t.deadline!.year == today.year &&
          t.deadline!.month == today.month &&
          t.deadline!.day == today.day;
    }).toList();
  }

  List<Task> get urgentTasks =>
      _tasks.where((t) => t.priority == TaskPriority.urgent && !t.isCompleted).toList();

  int get completionRate {
    if (_tasks.isEmpty) return 0;
    final completed = _tasks.where((t) => t.isCompleted).length;
    return (completed / _tasks.length * 100).round();
  }

  List<Task> get _filteredTasks {
    var tasks = List<Task>.from(_tasks);

    // Apply category filter
    if (_filterCategory != 'all') {
      final category = TaskCategory.values.firstWhere(
        (c) => c.name == _filterCategory,
        orElse: () => TaskCategory.personal,
      );
      tasks = tasks.where((t) => t.category == category).toList();
    }

    // Apply sorting
    switch (_sortBy) {
      case 'deadline':
        tasks.sort((a, b) {
          if (a.deadline == null && b.deadline == null) return 0;
          if (a.deadline == null) return 1;
          if (b.deadline == null) return -1;
          return a.deadline!.compareTo(b.deadline!);
        });
        break;
      case 'priority':
        tasks.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case 'created':
        tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return tasks;
  }

  // Load tasks from database
  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await _db.getAllTasks();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add a new task
  Future<void> addTask({
    required String title,
    String? description,
    DateTime? deadline,
    TaskPriority priority = TaskPriority.medium,
    TaskCategory category = TaskCategory.personal,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      deadline: deadline,
      priority: priority,
      category: category,
    );

    await _db.insertTask(task);
    _tasks.insert(0, task);

    // Schedule notification if deadline is set
    if (deadline != null) {
      await _notifications.scheduleTaskReminder(
        task: task,
        before: const Duration(hours: 1),
      );
      // Also schedule 1-day before reminder for tasks more than a day away
      if (deadline.difference(DateTime.now()).inHours > 24) {
        await _notifications.scheduleTaskReminder(
          task: task,
          before: const Duration(days: 1),
        );
      }
    }

    notifyListeners();
  }

  // Update an existing task
  Future<void> updateTask(Task task) async {
    await _db.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  // Toggle task completion status
  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);

    await _db.updateTask(updatedTask);
    _tasks[index] = updatedTask;
    notifyListeners();
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    await _db.deleteTask(taskId);
    _tasks.removeWhere((t) => t.id == taskId);
    await _notifications.cancelNotification(taskId.hashCode);
    notifyListeners();
  }

  // Set filter category
  void setFilterCategory(String category) {
    _filterCategory = category;
    notifyListeners();
  }

  // Set sort order
  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    notifyListeners();
  }
}
