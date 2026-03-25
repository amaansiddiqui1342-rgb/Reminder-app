import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';
import '../../services/notification_service.dart';

/// Settings and profile screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        title: const Text('👤 Profile & Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          children: [
            // Profile header
            _ProfileHeader(
              displayName: user?.displayName ?? 'User',
              email: user?.email ?? '',
              photoUrl: user?.photoUrl,
              streakCount: authProvider.streakCount,
            ),

            const SizedBox(height: 16),

            // Productivity summary
            if (user != null) _ProductivitySummaryCard(user: user),

            const SizedBox(height: 16),

            // Notification settings
            _SettingsSection(
              title: '🔔 Notifications',
              items: [
                _SettingsItem(
                  title: 'Push Notifications',
                  subtitle: 'Receive task and routine reminders',
                  trailing: Switch(
                    value: user?.settings.notificationsEnabled ?? true,
                    onChanged: (value) {
                      _updateSettings(
                        context,
                        notificationsEnabled: value,
                      );
                    },
                    activeColor: AppTheme.primaryBlue,
                  ),
                ),
                _SettingsItem(
                  title: 'Smart Reminders',
                  subtitle: 'AI-based behavior-aware reminders',
                  trailing: Switch(
                    value: user?.settings.smartReminders ?? true,
                    onChanged: (value) {
                      _updateSettings(context, smartReminders: value);
                    },
                    activeColor: AppTheme.primaryBlue,
                  ),
                ),
                _SettingsItem(
                  title: 'Morning Motivation',
                  subtitle: 'Daily motivational message at 8:00 AM',
                  trailing: const Icon(Icons.chevron_right,
                      color: AppTheme.textHint),
                  onTap: () async {
                    await NotificationService()
                        .scheduleMorningMotivation(hour: 8, minute: 0);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🌅 Morning motivation scheduled!'),
                          backgroundColor: AppTheme.accentGreen,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            // App preferences
            _SettingsSection(
              title: '⚙️ Preferences',
              items: [
                _SettingsItem(
                  title: 'Dark Mode',
                  subtitle: 'Switch to dark theme',
                  trailing: Switch(
                    value: user?.settings.darkMode ?? false,
                    onChanged: (value) {
                      _updateSettings(context, darkMode: value);
                    },
                    activeColor: AppTheme.primaryBlue,
                  ),
                ),
                _SettingsItem(
                  title: 'Work Hours',
                  subtitle:
                      '${user?.settings.preferredWorkStartTime ?? '09:00'} – ${user?.settings.preferredWorkEndTime ?? '17:00'}',
                  trailing: const Icon(Icons.chevron_right,
                      color: AppTheme.textHint),
                  onTap: () => _showWorkHoursDialog(context, user),
                ),
                _SettingsItem(
                  title: 'Motivational Style',
                  subtitle: _capitalizeFirst(
                      user?.settings.motivationalStyle ?? 'balanced'),
                  trailing: const Icon(Icons.chevron_right,
                      color: AppTheme.textHint),
                  onTap: () =>
                      _showMotivationalStylePicker(context, user),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Account section
            _SettingsSection(
              title: '👤 Account',
              items: [
                _SettingsItem(
                  title: 'Edit Profile',
                  subtitle: 'Update your name and photo',
                  trailing: const Icon(Icons.chevron_right,
                      color: AppTheme.textHint),
                  onTap: () => _showEditProfileSheet(context),
                ),
                _SettingsItem(
                  title: 'Sign Out',
                  subtitle: 'Sign out from your account',
                  trailing: const Icon(Icons.logout, color: AppTheme.accentRed),
                  titleColor: AppTheme.accentRed,
                  onTap: () => _confirmSignOut(context),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // App info
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('⚡ FocusMate',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Your Smart Productivity Assistant 🚀',
                    style: TextStyle(
                        color: Colors.grey.shade400, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateSettings(
    BuildContext context, {
    bool? notificationsEnabled,
    bool? darkMode,
    bool? smartReminders,
    String? preferredWorkStartTime,
    String? preferredWorkEndTime,
    String? motivationalStyle,
  }) {
    final authProvider = context.read<AuthProvider>();
    final currentSettings =
        authProvider.user?.settings ?? UserSettings();

    authProvider.updateProfile(
      settings: UserSettings(
        notificationsEnabled:
            notificationsEnabled ?? currentSettings.notificationsEnabled,
        darkMode: darkMode ?? currentSettings.darkMode,
        smartReminders: smartReminders ?? currentSettings.smartReminders,
        preferredWorkStartTime: preferredWorkStartTime ??
            currentSettings.preferredWorkStartTime,
        preferredWorkEndTime:
            preferredWorkEndTime ?? currentSettings.preferredWorkEndTime,
        motivationalStyle:
            motivationalStyle ?? currentSettings.motivationalStyle,
      ),
    );
  }

  void _showWorkHoursDialog(BuildContext context, UserModel? user) {
    showDialog(
      context: context,
      builder: (context) => _WorkHoursDialog(
        startTime: user?.settings.preferredWorkStartTime ?? '09:00',
        endTime: user?.settings.preferredWorkEndTime ?? '17:00',
        onSave: (start, end) {
          _updateSettings(
            context,
            preferredWorkStartTime: start,
            preferredWorkEndTime: end,
          );
        },
      ),
    );
  }

  void _showMotivationalStylePicker(
      BuildContext context, UserModel? user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Motivational Style'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['gentle', 'balanced', 'energetic'].map((style) {
            final emojis = {'gentle': '🌸', 'balanced': '⚖️', 'energetic': '🔥'};
            return RadioListTile<String>(
              value: style,
              groupValue: user?.settings.motivationalStyle ?? 'balanced',
              onChanged: (v) {
                if (v != null) {
                  _updateSettings(context, motivationalStyle: v);
                  Navigator.pop(context);
                }
              },
              title: Text('${emojis[style]} ${_capitalizeFirst(style)}'),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _EditProfileSheet(),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            style: TextButton.styleFrom(
                foregroundColor: AppTheme.accentRed),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  String _capitalizeFirst(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// Profile header widget
class _ProfileHeader extends StatelessWidget {
  final String displayName;
  final String email;
  final String? photoUrl;
  final int streakCount;

  const _ProfileHeader({
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.streakCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                displayName.isNotEmpty
                    ? displayName[0].toUpperCase()
                    : '👤',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🔥',
                              style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 4),
                          Text(
                            '$streakCount day streak',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Productivity summary card
class _ProductivitySummaryCard extends StatelessWidget {
  final UserModel user;

  const _ProductivitySummaryCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 Your Stats',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                emoji: '🔥',
                value: '${user.streakCount}',
                label: 'Day Streak',
              ),
              _StatItem(
                emoji: '📅',
                value: _daysSinceJoined(user.createdAt).toString(),
                label: 'Days Active',
              ),
              _StatItem(
                emoji: '⭐',
                value: _getMemberLevel(user.streakCount),
                label: 'Level',
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _daysSinceJoined(DateTime createdAt) {
    return DateTime.now().difference(createdAt).inDays + 1;
  }

  String _getMemberLevel(int streak) {
    if (streak >= 30) return 'Gold 🏅';
    if (streak >= 14) return 'Silver';
    if (streak >= 7) return 'Bronze';
    return 'Starter';
  }
}

// Single stat display
class _StatItem extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;

  const _StatItem({
    required this.emoji,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

// Settings section with title
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<_SettingsItem> items;

  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  if (index > 0) const Divider(height: 1, indent: 16),
                  item,
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// Individual settings item
class _SettingsItem extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _SettingsItem({
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          color: titleColor ?? AppTheme.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary),
            )
          : null,
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

// Work hours dialog
class _WorkHoursDialog extends StatefulWidget {
  final String startTime;
  final String endTime;
  final Function(String, String) onSave;

  const _WorkHoursDialog({
    required this.startTime,
    required this.endTime,
    required this.onSave,
  });

  @override
  State<_WorkHoursDialog> createState() => _WorkHoursDialogState();
}

class _WorkHoursDialogState extends State<_WorkHoursDialog> {
  late String _start;
  late String _end;

  @override
  void initState() {
    super.initState();
    _start = widget.startTime;
    _end = widget.endTime;
  }

  Future<void> _pickTime({required bool isStart}) async {
    final parts = (isStart ? _start : _end).split(':');
    final initial = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final time = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (time != null) {
      final formatted =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isStart) {
          _start = formatted;
        } else {
          _end = formatted;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Work Hours'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Start Time'),
            trailing: Text(
              _start,
              style: const TextStyle(
                  color: AppTheme.primaryBlue, fontWeight: FontWeight.w600),
            ),
            onTap: () => _pickTime(isStart: true),
          ),
          ListTile(
            title: const Text('End Time'),
            trailing: Text(
              _end,
              style: const TextStyle(
                  color: AppTheme.primaryBlue, fontWeight: FontWeight.w600),
            ),
            onTap: () => _pickTime(isStart: false),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(_start, _end);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// Edit profile bottom sheet
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.displayName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '✏️ Edit Profile',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Display Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final name = _nameController.text.trim();
                    if (name.isNotEmpty) {
                      context
                          .read<AuthProvider>()
                          .updateProfile(displayName: name);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
