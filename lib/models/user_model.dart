// User model representing authenticated user data
class UserModel {
  final String uid;
  String displayName;
  String email;
  String? photoUrl;
  DateTime createdAt;
  int streakCount;
  DateTime? lastActiveDate;
  UserSettings settings;

  UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    DateTime? createdAt,
    this.streakCount = 0,
    this.lastActiveDate,
    UserSettings? settings,
  })  : createdAt = createdAt ?? DateTime.now(),
        settings = settings ?? UserSettings();

  // Convert to map for Firestore/SQLite
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'streakCount': streakCount,
      'lastActiveDate': lastActiveDate?.toIso8601String(),
      'settings': settings.toMap(),
    };
  }

  // Create from map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'],
      displayName: map['displayName'] ?? 'User',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      streakCount: map['streakCount'] ?? 0,
      lastActiveDate: map['lastActiveDate'] != null
          ? DateTime.parse(map['lastActiveDate'])
          : null,
      settings: map['settings'] != null
          ? UserSettings.fromMap(Map<String, dynamic>.from(map['settings']))
          : UserSettings(),
    );
  }

  // Copy with updated fields
  UserModel copyWith({
    String? displayName,
    String? email,
    String? photoUrl,
    int? streakCount,
    DateTime? lastActiveDate,
    UserSettings? settings,
  }) {
    return UserModel(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      streakCount: streakCount ?? this.streakCount,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      settings: settings ?? this.settings,
    );
  }
}

// User settings/preferences
class UserSettings {
  bool notificationsEnabled;
  bool darkMode;
  bool smartReminders;
  String preferredWorkStartTime; // HH:mm format
  String preferredWorkEndTime;   // HH:mm format
  bool googleCalendarSync;
  String motivationalStyle; // 'gentle', 'energetic', 'balanced'

  UserSettings({
    this.notificationsEnabled = true,
    this.darkMode = false,
    this.smartReminders = true,
    this.preferredWorkStartTime = '09:00',
    this.preferredWorkEndTime = '17:00',
    this.googleCalendarSync = false,
    this.motivationalStyle = 'balanced',
  });

  Map<String, dynamic> toMap() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'darkMode': darkMode,
      'smartReminders': smartReminders,
      'preferredWorkStartTime': preferredWorkStartTime,
      'preferredWorkEndTime': preferredWorkEndTime,
      'googleCalendarSync': googleCalendarSync,
      'motivationalStyle': motivationalStyle,
    };
  }

  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      darkMode: map['darkMode'] ?? false,
      smartReminders: map['smartReminders'] ?? true,
      preferredWorkStartTime: map['preferredWorkStartTime'] ?? '09:00',
      preferredWorkEndTime: map['preferredWorkEndTime'] ?? '17:00',
      googleCalendarSync: map['googleCalendarSync'] ?? false,
      motivationalStyle: map['motivationalStyle'] ?? 'balanced',
    );
  }
}
