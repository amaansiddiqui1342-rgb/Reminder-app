import 'package:flutter_test/flutter_test.dart';
import 'package:reminder_app/models/task_model.dart';
import 'package:reminder_app/models/routine_model.dart';
import 'package:reminder_app/models/user_model.dart';
import 'package:reminder_app/services/smart_scheduler_service.dart';

void main() {
  group('Task Model Tests', () {
    test('Task serialization to/from map', () {
      final task = Task(
        id: 'test-id',
        title: 'Test Task',
        description: 'A test description',
        priority: TaskPriority.high,
        category: TaskCategory.work,
        isCompleted: false,
      );

      final map = task.toMap();
      expect(map['id'], 'test-id');
      expect(map['title'], 'Test Task');
      expect(map['priority'], TaskPriority.high.index);
      expect(map['category'], TaskCategory.work.index);
      expect(map['isCompleted'], 0);

      final restored = Task.fromMap(map);
      expect(restored.id, task.id);
      expect(restored.title, task.title);
      expect(restored.priority, task.priority);
      expect(restored.category, task.category);
      expect(restored.isCompleted, task.isCompleted);
    });

    test('Task copyWith works correctly', () {
      final task = Task(id: '1', title: 'Original');
      final updated = task.copyWith(title: 'Updated', isCompleted: true);

      expect(updated.id, '1');
      expect(updated.title, 'Updated');
      expect(updated.isCompleted, true);
      expect(task.title, 'Original'); // Original unchanged
    });

    test('TaskPriority display names', () {
      expect(TaskPriority.low.displayName, 'Low');
      expect(TaskPriority.medium.displayName, 'Medium');
      expect(TaskPriority.high.displayName, 'High');
      expect(TaskPriority.urgent.displayName, 'Urgent');
    });

    test('TaskCategory emojis', () {
      expect(TaskCategory.work.emoji, '💼');
      expect(TaskCategory.health.emoji, '🏃');
      expect(TaskCategory.learning.emoji, '📚');
    });
  });

  group('Routine Model Tests', () {
    test('RoutineBlock serialization to/from map', () {
      final now = DateTime.now();
      final block = RoutineBlock(
        id: 'block-1',
        title: 'Morning Workout',
        startTime: now,
        endTime: now.add(const Duration(hours: 1)),
        category: RoutineCategory.exercise,
        isRecurring: true,
        recurringDays: [1, 3, 5], // Mon, Wed, Fri
      );

      final map = block.toMap();
      expect(map['id'], 'block-1');
      expect(map['title'], 'Morning Workout');
      expect(map['isRecurring'], 1);
      expect(map['recurringDays'], '1,3,5');

      final restored = RoutineBlock.fromMap(map);
      expect(restored.id, block.id);
      expect(restored.isRecurring, true);
      expect(restored.recurringDays, [1, 3, 5]);
    });

    test('RoutineBlock duration calculation', () {
      final start = DateTime(2024, 1, 1, 9, 0);
      final end = DateTime(2024, 1, 1, 10, 30);
      final block = RoutineBlock(
        id: 'b1',
        title: 'Test',
        startTime: start,
        endTime: end,
      );

      expect(block.durationMinutes, 90);
    });
  });

  group('User Model Tests', () {
    test('UserSettings default values', () {
      final settings = UserSettings();
      expect(settings.notificationsEnabled, true);
      expect(settings.darkMode, false);
      expect(settings.smartReminders, true);
      expect(settings.motivationalStyle, 'balanced');
    });

    test('UserSettings serialization', () {
      final settings = UserSettings(
        darkMode: true,
        motivationalStyle: 'energetic',
      );

      final map = settings.toMap();
      expect(map['darkMode'], true);
      expect(map['motivationalStyle'], 'energetic');

      final restored = UserSettings.fromMap(map);
      expect(restored.darkMode, true);
      expect(restored.motivationalStyle, 'energetic');
    });
  });

  group('Smart Scheduler Service Tests', () {
    test('getFreeSlots returns correct free time', () {
      final dayStart = DateTime(2024, 1, 1, 8, 0);
      final dayEnd = DateTime(2024, 1, 1, 20, 0);

      final occupied = [
        {
          'start': DateTime(2024, 1, 1, 9, 0),
          'end': DateTime(2024, 1, 1, 11, 0)
        },
        {
          'start': DateTime(2024, 1, 1, 14, 0),
          'end': DateTime(2024, 1, 1, 16, 0)
        },
      ];

      final freeSlots = SmartSchedulerService.getFreeSlots(
        occupiedSlots: occupied,
        dayStart: dayStart,
        dayEnd: dayEnd,
      );

      // Should have 3 free slots: 8-9, 11-14, 16-20
      expect(freeSlots.length, 3);
      expect(freeSlots[0].durationMinutes, 60);  // 8:00-9:00
      expect(freeSlots[1].durationMinutes, 180); // 11:00-14:00
      expect(freeSlots[2].durationMinutes, 240); // 16:00-20:00
    });

    test('calculateProductivityScore is correct', () {
      expect(
        SmartSchedulerService.calculateProductivityScore(
          totalTasks: 10,
          completedTasks: 10,
          totalRoutineBlocks: 5,
          completedRoutineBlocks: 5,
        ),
        100,
      );

      expect(
        SmartSchedulerService.calculateProductivityScore(
          totalTasks: 10,
          completedTasks: 0,
          totalRoutineBlocks: 0,
          completedRoutineBlocks: 0,
        ),
        0,
      );

      expect(
        SmartSchedulerService.calculateProductivityScore(
          totalTasks: 10,
          completedTasks: 5,
          totalRoutineBlocks: 0,
          completedRoutineBlocks: 0,
        ),
        30, // 50% of task score (60 * 0.5 = 30)
      );
    });

    test('getMotivationalMessage returns correct messages', () {
      expect(
        SmartSchedulerService.getMotivationalMessage(95),
        contains('Outstanding'),
      );
      expect(
        SmartSchedulerService.getMotivationalMessage(75),
        contains('Great'),
      );
      expect(
        SmartSchedulerService.getMotivationalMessage(10),
        contains('journey'),
      );
    });

    test('suggestOptimalTime suggests correct slot', () {
      final freeSlots = [
        TimeSlot(
          start: DateTime(2024, 1, 1, 9, 0),
          end: DateTime(2024, 1, 1, 11, 0),
          durationMinutes: 120,
        ),
      ];

      final suggested = SmartSchedulerService.suggestOptimalTime(
        freeSlots: freeSlots,
        requiredMinutes: 60,
        priority: 2, // High priority
      );

      expect(suggested, isNotNull);
      expect(suggested!.durationMinutes, 60);
    });
  });
}
