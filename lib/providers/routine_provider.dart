import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/routine_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/smart_scheduler_service.dart';

/// Provider for managing daily routine planner state
class RoutineProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final NotificationService _notifications = NotificationService();
  final _uuid = const Uuid();

  List<RoutineBlock> _routineBlocks = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  // Getters
  bool get isLoading => _isLoading;
  DateTime get selectedDate => _selectedDate;
  List<RoutineBlock> get routineBlocks => _routineBlocks;

  List<RoutineBlock> get completedBlocks =>
      _routineBlocks.where((b) => b.isCompleted).toList();

  List<RoutineBlock> get pendingBlocks =>
      _routineBlocks.where((b) => !b.isCompleted).toList();

  // Get free time slots for the selected date
  List<TimeSlot> get freeSlots {
    final dayStart = DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day, 6, 0);
    final dayEnd = DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day, 22, 0);

    final occupiedSlots = _routineBlocks
        .map((b) => {'start': b.startTime, 'end': b.endTime})
        .toList();

    return SmartSchedulerService.getFreeSlots(
      occupiedSlots: occupiedSlots,
      dayStart: dayStart,
      dayEnd: dayEnd,
    );
  }

  // Load routine blocks for the selected date
  Future<void> loadRoutineBlocks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _routineBlocks = await _db.getRoutineBlocksForDate(_selectedDate);
    } catch (e) {
      debugPrint('Error loading routine blocks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Set selected date and reload
  Future<void> setSelectedDate(DateTime date) async {
    _selectedDate = date;
    await loadRoutineBlocks();
  }

  // Add a new routine block
  Future<void> addRoutineBlock({
    required String title,
    String? description,
    required DateTime startTime,
    required DateTime endTime,
    RoutineCategory category = RoutineCategory.general,
    bool isRecurring = false,
    List<int>? recurringDays,
    String? taskId,
  }) async {
    // Check for time conflicts
    if (_hasTimeConflict(startTime, endTime)) {
      throw Exception('Time conflict with existing routine block');
    }

    final block = RoutineBlock(
      id: _uuid.v4(),
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
      category: category,
      isRecurring: isRecurring,
      recurringDays: recurringDays,
      taskId: taskId,
    );

    await _db.insertRoutineBlock(block);

    // Only add to current list if it matches the selected date
    final blockDate = DateTime(block.startTime.year, block.startTime.month,
        block.startTime.day);
    final selectedDateOnly = DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day);

    if (blockDate == selectedDateOnly || isRecurring) {
      _routineBlocks.add(block);
      _routineBlocks.sort((a, b) => a.startTime.compareTo(b.startTime));
    }

    // Schedule notification 5 minutes before
    await _notifications.scheduleRoutineReminder(
      routineId: block.id,
      routineTitle: block.title,
      startTime: block.startTime,
    );

    notifyListeners();
  }

  // Update a routine block
  Future<void> updateRoutineBlock(RoutineBlock block) async {
    // Check for time conflicts (excluding current block)
    if (_hasTimeConflict(block.startTime, block.endTime, excludeId: block.id)) {
      throw Exception('Time conflict with existing routine block');
    }

    await _db.updateRoutineBlock(block);
    final index = _routineBlocks.indexWhere((b) => b.id == block.id);
    if (index != -1) {
      _routineBlocks[index] = block;
      _routineBlocks.sort((a, b) => a.startTime.compareTo(b.startTime));
      notifyListeners();
    }
  }

  // Toggle routine block completion
  Future<void> toggleBlockCompletion(String blockId) async {
    final index = _routineBlocks.indexWhere((b) => b.id == blockId);
    if (index == -1) return;

    final block = _routineBlocks[index];
    final updatedBlock = block.copyWith(isCompleted: !block.isCompleted);

    await _db.updateRoutineBlock(updatedBlock);
    _routineBlocks[index] = updatedBlock;
    notifyListeners();
  }

  // Delete a routine block
  Future<void> deleteRoutineBlock(String blockId) async {
    await _db.deleteRoutineBlock(blockId);
    _routineBlocks.removeWhere((b) => b.id == blockId);
    await _notifications.cancelNotification(blockId.hashCode);
    notifyListeners();
  }

  // Reschedule a block (drag and drop support)
  Future<void> rescheduleBlock({
    required String blockId,
    required DateTime newStartTime,
  }) async {
    final index = _routineBlocks.indexWhere((b) => b.id == blockId);
    if (index == -1) return;

    final block = _routineBlocks[index];
    final duration = block.endTime.difference(block.startTime);
    final newEndTime = newStartTime.add(duration);

    if (_hasTimeConflict(newStartTime, newEndTime, excludeId: blockId)) {
      throw Exception('Time conflict at new position');
    }

    final updatedBlock = block.copyWith(
      startTime: newStartTime,
      endTime: newEndTime,
    );

    await updateRoutineBlock(updatedBlock);
  }

  // Check if a time range conflicts with existing blocks
  bool _hasTimeConflict(DateTime start, DateTime end,
      {String? excludeId}) {
    for (final block in _routineBlocks) {
      if (excludeId != null && block.id == excludeId) continue;
      if (start.isBefore(block.endTime) && end.isAfter(block.startTime)) {
        return true;
      }
    }
    return false;
  }

  // Auto-generate a routine template
  Future<void> generateRoutineTemplate({
    required String workStartTime,
    required String workEndTime,
  }) async {
    final template = SmartSchedulerService.generateDailyRoutineTemplate(
      workStartTime: workStartTime,
      workEndTime: workEndTime,
    );

    for (final item in template) {
      final startTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        item['startHour'] as int,
        item['startMinute'] as int,
      );
      final endTime =
          startTime.add(Duration(minutes: item['durationMinutes'] as int));

      if (!_hasTimeConflict(startTime, endTime)) {
        await addRoutineBlock(
          title: item['title'] as String,
          description: item['description'] as String?,
          startTime: startTime,
          endTime: endTime,
          isRecurring: false,
        );
      }
    }
  }
}
