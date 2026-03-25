import 'dart:ui' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/task_model.dart';

/// Service for managing local push notifications and reminders
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Initialize notifications plugin
  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
  }

  // Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    // Navigation can be handled via a global navigator key
  }

  // Notification channel details for Android
  AndroidNotificationDetails get _androidDetails =>
      const AndroidNotificationDetails(
        'reminder_app_channel',
        'Reminders',
        channelDescription: 'Task and routine reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        color: Color(0xFF2196F3), // Primary blue color
      );

  DarwinNotificationDetails get _iosDetails =>
      const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

  NotificationDetails get _notificationDetails => NotificationDetails(
        android: _androidDetails,
        iOS: _iosDetails,
      );

  /// Show an immediate notification
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();
    await _notifications.show(
      id,
      title,
      body,
      _notificationDetails,
      payload: payload,
    );
  }

  /// Schedule a notification for a task deadline
  Future<void> scheduleTaskReminder({
    required Task task,
    required Duration before, // How long before deadline to remind
  }) async {
    if (task.deadline == null) return;
    await initialize();

    final reminderTime = task.deadline!.subtract(before);
    if (reminderTime.isBefore(DateTime.now())) return;

    final scheduledDate = tz.TZDateTime.from(reminderTime, tz.local);
    final id = task.id.hashCode;

    final beforeText = before.inHours > 0
        ? '${before.inHours}h before'
        : '${before.inMinutes}min before';

    await _notifications.zonedSchedule(
      id,
      '⏰ Task Reminder: ${task.title}',
      '${task.priority.emoji} Due $beforeText | ${task.category.emoji} ${task.category.displayName}',
      scheduledDate,
      _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'task:${task.id}',
    );
  }

  /// Schedule a morning motivational notification
  Future<void> scheduleMorningMotivation({
    required int hour,
    required int minute,
  }) async {
    await initialize();

    final messages = [
      '🌅 Good morning! Ready to crush your goals today?',
      '☀️ Rise and shine! Your tasks are waiting for you!',
      '🚀 A new day, a new opportunity to be productive!',
      '💪 You\'ve got this! Let\'s make today amazing!',
    ];

    final message = messages[DateTime.now().day % messages.length];

    // Schedule for tomorrow at specified time
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    final tzScheduled = tz.TZDateTime.from(scheduledTime, tz.local);

    await _notifications.zonedSchedule(
      999, // Fixed ID for morning motivation
      '🌟 Daily Motivation',
      message,
      tzScheduled,
      _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
    );
  }

  /// Schedule routine block reminder
  Future<void> scheduleRoutineReminder({
    required String routineId,
    required String routineTitle,
    required DateTime startTime,
  }) async {
    await initialize();

    final reminderTime = startTime.subtract(const Duration(minutes: 5));
    if (reminderTime.isBefore(DateTime.now())) return;

    final tzScheduled = tz.TZDateTime.from(reminderTime, tz.local);

    await _notifications.zonedSchedule(
      routineId.hashCode,
      '📋 Routine Starting Soon',
      '$routineTitle starts in 5 minutes!',
      tzScheduled,
      _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'routine:$routineId',
    );
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all scheduled notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Show a productivity tip notification
  Future<void> showProductivityTip() async {
    final tips = [
      '🍅 Try the Pomodoro Technique: 25 min work, 5 min break!',
      '📝 Write down your top 3 priorities every morning.',
      '🧘 Take short breaks to maintain focus and energy.',
      '📵 Turn off notifications during deep work sessions.',
      '🎯 Focus on one task at a time for better results.',
      '💧 Stay hydrated – it boosts brain performance!',
      '🌿 A 10-min walk can boost your creativity by 60%!',
    ];

    final tip = tips[DateTime.now().minute % tips.length];

    await showNotification(
      id: 998,
      title: '💡 Productivity Tip',
      body: tip,
    );
  }
}

