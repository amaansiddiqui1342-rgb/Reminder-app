/// Smart scheduling service that suggests optimal task timings
/// and auto-adjusts routines based on free time slots
class SmartSchedulerService {
  // Get free time slots in a day given existing routine blocks
  static List<TimeSlot> getFreeSlots({
    required List<Map<String, DateTime>> occupiedSlots,
    required DateTime dayStart,
    required DateTime dayEnd,
  }) {
    final freeSlots = <TimeSlot>[];

    // Sort occupied slots by start time
    occupiedSlots.sort((a, b) => a['start']!.compareTo(b['start']!));

    DateTime currentTime = dayStart;

    for (final slot in occupiedSlots) {
      final slotStart = slot['start']!;
      final slotEnd = slot['end']!;

      if (currentTime.isBefore(slotStart)) {
        final duration = slotStart.difference(currentTime).inMinutes;
        if (duration >= 15) {
          freeSlots.add(TimeSlot(
            start: currentTime,
            end: slotStart,
            durationMinutes: duration,
          ));
        }
      }

      if (slotEnd.isAfter(currentTime)) {
        currentTime = slotEnd;
      }
    }

    // Check for free time after last slot
    if (currentTime.isBefore(dayEnd)) {
      final duration = dayEnd.difference(currentTime).inMinutes;
      if (duration >= 15) {
        freeSlots.add(TimeSlot(
          start: currentTime,
          end: dayEnd,
          durationMinutes: duration,
        ));
      }
    }

    return freeSlots;
  }

  // Suggest optimal time for a task based on priority and free slots
  static TimeSlot? suggestOptimalTime({
    required List<TimeSlot> freeSlots,
    required int requiredMinutes,
    required int priority, // 0=low, 3=urgent
  }) {
    if (freeSlots.isEmpty) return null;

    // For high/urgent priority, suggest earliest available slot
    if (priority >= 2) {
      for (final slot in freeSlots) {
        if (slot.durationMinutes >= requiredMinutes) {
          return TimeSlot(
            start: slot.start,
            end: slot.start.add(Duration(minutes: requiredMinutes)),
            durationMinutes: requiredMinutes,
          );
        }
      }
    }

    // For medium priority, prefer mid-morning (9-12) or afternoon (14-17) slots
    for (final slot in freeSlots) {
      if (slot.durationMinutes >= requiredMinutes) {
        final hour = slot.start.hour;
        if ((hour >= 9 && hour < 12) || (hour >= 14 && hour < 17)) {
          return TimeSlot(
            start: slot.start,
            end: slot.start.add(Duration(minutes: requiredMinutes)),
            durationMinutes: requiredMinutes,
          );
        }
      }
    }

    // For low priority, use any available slot
    for (final slot in freeSlots) {
      if (slot.durationMinutes >= requiredMinutes) {
        return TimeSlot(
          start: slot.start,
          end: slot.start.add(Duration(minutes: requiredMinutes)),
          durationMinutes: requiredMinutes,
        );
      }
    }

    return null;
  }

  // Generate a suggested daily routine template
  static List<Map<String, dynamic>> generateDailyRoutineTemplate({
    required String workStartTime, // HH:mm
    required String workEndTime,   // HH:mm
  }) {
    final now = DateTime.now();
    final workStart = _parseTime(workStartTime, now);
    final workEnd = _parseTime(workEndTime, now);

    return [
      {
        'title': 'Morning Routine 🌅',
        'startHour': 6,
        'startMinute': 30,
        'durationMinutes': 60,
        'category': 'morning',
        'description': 'Wake up, freshen up, and prepare for the day',
      },
      {
        'title': 'Breakfast 🍳',
        'startHour': 7,
        'startMinute': 30,
        'durationMinutes': 30,
        'category': 'meals',
        'description': 'Healthy breakfast for energy',
      },
      {
        'title': 'Deep Work Session 💼',
        'startHour': workStart.hour,
        'startMinute': workStart.minute,
        'durationMinutes': 120,
        'category': 'work',
        'description': 'Focus on your most important tasks',
      },
      {
        'title': 'Lunch Break 🍽️',
        'startHour': 13,
        'startMinute': 0,
        'durationMinutes': 60,
        'category': 'meals',
        'description': 'Lunch and rest',
      },
      {
        'title': 'Afternoon Focus 📋',
        'startHour': 14,
        'startMinute': 0,
        'durationMinutes': 90,
        'category': 'work',
        'description': 'Continue with pending tasks',
      },
      {
        'title': 'Exercise 💪',
        'startHour': workEnd.hour,
        'startMinute': workEnd.minute,
        'durationMinutes': 45,
        'category': 'exercise',
        'description': 'Physical activity for energy and health',
      },
      {
        'title': 'Learning Time 📚',
        'startHour': 19,
        'startMinute': 0,
        'durationMinutes': 60,
        'category': 'learning',
        'description': 'Read or learn something new',
      },
      {
        'title': 'Evening Wind Down 🌙',
        'startHour': 21,
        'startMinute': 0,
        'durationMinutes': 60,
        'category': 'evening',
        'description': 'Relax and prepare for tomorrow',
      },
    ];
  }

  // Calculate productivity score (0-100) for a given day
  static int calculateProductivityScore({
    required int totalTasks,
    required int completedTasks,
    required int totalRoutineBlocks,
    required int completedRoutineBlocks,
  }) {
    if (totalTasks == 0 && totalRoutineBlocks == 0) return 0;

    double taskScore = totalTasks > 0 ? (completedTasks / totalTasks) * 60 : 0;
    double routineScore = totalRoutineBlocks > 0
        ? (completedRoutineBlocks / totalRoutineBlocks) * 40
        : 0;

    return (taskScore + routineScore).round().clamp(0, 100);
  }

  // Get motivational message based on productivity score
  static String getMotivationalMessage(int productivityScore) {
    if (productivityScore >= 90) {
      return '🏆 Outstanding! You\'re on fire today!';
    } else if (productivityScore >= 70) {
      return '⭐ Great job! You\'re crushing your goals!';
    } else if (productivityScore >= 50) {
      return '👍 Good progress! Keep pushing forward!';
    } else if (productivityScore >= 30) {
      return '💪 You\'ve started – that\'s what matters!';
    } else {
      return '🌱 Every journey begins with a single step. You\'ve got this!';
    }
  }

  // Get productivity tips based on behavior patterns
  static List<String> getProductivityTips({
    required int avgCompletionRate,
    required bool hasConsistentMorningRoutine,
    required int streakCount,
  }) {
    final tips = <String>[];

    if (avgCompletionRate < 50) {
      tips.add('📊 Break large tasks into smaller, manageable steps');
      tips.add('🎯 Set realistic goals – aim for 3-5 key tasks per day');
    }

    if (!hasConsistentMorningRoutine) {
      tips.add('🌅 A consistent morning routine sets the tone for the day');
    }

    if (streakCount < 3) {
      tips.add('🔥 Build your streak! Consistency is key to productivity');
    } else if (streakCount >= 7) {
      tips.add('🏅 7+ day streak! You\'re building excellent habits!');
    }

    if (tips.isEmpty) {
      tips.add('💡 Try the 2-minute rule: if it takes < 2 min, do it now!');
      tips.add('🍅 Use time-blocking to schedule focused work sessions');
    }

    return tips;
  }

  static DateTime _parseTime(String time, DateTime date) {
    final parts = time.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}

// Represents a free time slot in the day
class TimeSlot {
  final DateTime start;
  final DateTime end;
  final int durationMinutes;

  TimeSlot({
    required this.start,
    required this.end,
    required this.durationMinutes,
  });
}
