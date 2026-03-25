// Routine model representing a scheduled time block in the daily planner
class RoutineBlock {
  final String id;
  String title;
  String? description;
  DateTime startTime;
  DateTime endTime;
  RoutineCategory category;
  bool isCompleted;
  bool isRecurring;
  List<int> recurringDays; // 1=Monday, 7=Sunday (DateTime weekday format)
  String? taskId; // Optional link to a Task

  RoutineBlock({
    required this.id,
    required this.title,
    this.description,
    required this.startTime,
    required this.endTime,
    this.category = RoutineCategory.general,
    this.isCompleted = false,
    this.isRecurring = false,
    List<int>? recurringDays,
    this.taskId,
  }) : recurringDays = recurringDays ?? [];

  // Duration in minutes
  int get durationMinutes => endTime.difference(startTime).inMinutes;

  // Convert to map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'category': category.index,
      'isCompleted': isCompleted ? 1 : 0,
      'isRecurring': isRecurring ? 1 : 0,
      'recurringDays': recurringDays.join(','),
      'taskId': taskId,
    };
  }

  // Create from SQLite map
  factory RoutineBlock.fromMap(Map<String, dynamic> map) {
    return RoutineBlock(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      category: RoutineCategory.values[map['category'] ?? 0],
      isCompleted: map['isCompleted'] == 1,
      isRecurring: map['isRecurring'] == 1,
      recurringDays: map['recurringDays'] != null && map['recurringDays'].isNotEmpty
          ? (map['recurringDays'] as String).split(',').map(int.parse).toList()
          : [],
      taskId: map['taskId'],
    );
  }

  // Create a copy with updated fields
  RoutineBlock copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    RoutineCategory? category,
    bool? isCompleted,
    bool? isRecurring,
    List<int>? recurringDays,
    String? taskId,
  }) {
    return RoutineBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringDays: recurringDays ?? this.recurringDays,
      taskId: taskId ?? this.taskId,
    );
  }
}

// Categories for routine blocks
enum RoutineCategory {
  general,
  morning,
  work,
  exercise,
  meals,
  learning,
  social,
  rest,
  evening,
}

// Extension for display properties
extension RoutineCategoryExtension on RoutineCategory {
  String get displayName {
    switch (this) {
      case RoutineCategory.general:
        return 'General';
      case RoutineCategory.morning:
        return 'Morning';
      case RoutineCategory.work:
        return 'Work';
      case RoutineCategory.exercise:
        return 'Exercise';
      case RoutineCategory.meals:
        return 'Meals';
      case RoutineCategory.learning:
        return 'Learning';
      case RoutineCategory.social:
        return 'Social';
      case RoutineCategory.rest:
        return 'Rest';
      case RoutineCategory.evening:
        return 'Evening';
    }
  }

  String get emoji {
    switch (this) {
      case RoutineCategory.general:
        return '📋';
      case RoutineCategory.morning:
        return '🌅';
      case RoutineCategory.work:
        return '💼';
      case RoutineCategory.exercise:
        return '💪';
      case RoutineCategory.meals:
        return '🍽️';
      case RoutineCategory.learning:
        return '📚';
      case RoutineCategory.social:
        return '👥';
      case RoutineCategory.rest:
        return '😴';
      case RoutineCategory.evening:
        return '🌙';
    }
  }
}
