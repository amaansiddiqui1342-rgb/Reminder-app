# FocusMate – Smart Productivity Assistant 🚀

A cross-platform mobile application (Android & iOS) built with **Flutter** that acts as a smart productivity assistant, helping users manage daily tasks, build routines, stay organized, and improve productivity.

## ✨ Features

### 1. Task Management
- ➕ Add, edit, and delete tasks
- 🎯 Set priorities (Low, Medium, High, Urgent)
- 📂 Categorize tasks (Personal, Work, Health, Learning, Shopping, Finance)
- 📅 Set deadlines with date and time picker
- ✅ Mark tasks as completed with swipe gestures

### 2. Daily Routine Planner
- 🗓️ Create a full-day schedule with time blocks
- 📊 Visual timeline view with hourly breakdown
- 🔄 Recurring routine blocks (weekly repeat by day)
- 📈 Daily progress tracking with completion percentage

### 3. Smart Scheduling (AI-like logic)
- 🤖 Auto-generate daily routine templates based on work hours
- ⏰ Find free time slots in your day
- 🎯 Suggest optimal task timings based on priority
- 📊 Calculate productivity scores (0-100)

### 4. Calendar Integration
- 📆 Monthly and weekly calendar view
- 📌 Visual event markers for tasks with deadlines
- 🗓️ Navigate days and see tasks per day

### 5. Reminders & Notifications
- 🔔 Push notifications for task deadlines
- ⏰ Routine block reminders (5 min before)
- 🌅 Daily morning motivational message
- 💡 Productivity tips notifications

### 6. Motivational Assistant
- 😊 Animated emoji-based assistant interface
- 💬 Smart motivational messages based on productivity
- 📖 Productivity tips and reminders
- 🔄 Tap to refresh tips

### 7. Authentication
- 📧 Email/Password login and registration
- 🔐 Secure local credential storage
- 👤 Google Sign-In support (stub for Firebase integration)

### 8. Data Storage
- 💾 SQLite local database (sqflite)
- 📱 SharedPreferences for user settings and auth
- ☁️ Firebase-ready architecture for cloud sync

## 🏗️ Architecture

```
lib/
├── main.dart                  # App entry point, MultiProvider setup
├── models/
│   ├── task_model.dart        # Task data model + enums
│   ├── routine_model.dart     # Routine block model + enums
│   └── user_model.dart        # User & settings models
├── providers/
│   ├── auth_provider.dart     # Authentication state
│   ├── task_provider.dart     # Task CRUD & state
│   └── routine_provider.dart  # Routine CRUD & state
├── screens/
│   ├── splash_screen.dart     # Animated splash screen
│   ├── auth/
│   │   ├── login_screen.dart    # Login with email/Google
│   │   └── register_screen.dart # Registration screen
│   ├── home/
│   │   └── home_screen.dart    # Dashboard + bottom navigation
│   ├── tasks/
│   │   └── task_manager_screen.dart  # Full task management
│   ├── planner/
│   │   └── daily_planner_screen.dart # Timeline planner
│   ├── calendar/
│   │   └── calendar_screen.dart      # Calendar view
│   └── settings/
│       └── settings_screen.dart      # Profile & settings
├── services/
│   ├── database_service.dart         # SQLite operations
│   ├── notification_service.dart     # Push notifications
│   └── smart_scheduler_service.dart  # AI scheduling logic
├── utils/
│   └── app_theme.dart               # Theme, colors, styles
└── widgets/
    ├── task_card.dart               # Reusable task card
    └── motivational_assistant.dart  # Animated emoji assistant
```

## 🎨 Design

- **Theme**: White + Blue primary colors
- **Font**: System default (Poppins-ready)
- **Style**: Clean, minimal, modern Material You
- **Animations**: Smooth transitions and bounce effects
- **Colors**: White background, #2196F3 blue primary, black text

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- Android Studio or VS Code with Flutter extension

### Installation

```bash
# Clone the repo
git clone https://github.com/amaansiddiqui1342-rgb/Reminder-app.git
cd Reminder-app

# Get dependencies
flutter pub get

# Run the app
flutter run
```

### Firebase Setup (Optional, for cloud sync)
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add your Android and iOS apps
3. Download and add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Enable Authentication (Email/Password + Google Sign-In) and Firestore

## 📦 Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| provider | ^6.1.1 | State management |
| sqflite | ^2.3.0 | Local SQLite database |
| flutter_local_notifications | ^16.3.0 | Push notifications |
| table_calendar | ^3.1.0 | Calendar UI |
| firebase_core | ^2.27.0 | Firebase integration |
| google_sign_in | ^6.2.1 | Google authentication |
| shared_preferences | ^2.2.2 | Local key-value storage |
| intl | ^0.19.0 | Date formatting |
| uuid | ^4.3.3 | Unique IDs |
| fl_chart | ^0.67.0 | Charts/graphs |

## 📱 Screens

| Screen | Description |
|--------|-------------|
| Splash Screen | Animated logo with progress bar |
| Login Screen | Email/Google sign-in |
| Register Screen | New account creation |
| Home Dashboard | Stats, today's tasks, motivational widget |
| Task Manager | Full task list with filters and sorting |
| Daily Planner | Visual timeline with time blocks |
| Calendar View | Monthly view with task markers |
| Settings/Profile | User settings, notifications, theme |

## 🧪 Testing

```bash
flutter test
```

Unit tests cover:
- Task model serialization/deserialization
- Routine model serialization/deserialization
- UserSettings defaults and serialization
- Smart scheduler free slot calculation
- Productivity score calculation
- Motivational message selection

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first.
