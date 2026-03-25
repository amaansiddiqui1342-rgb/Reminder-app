import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../services/smart_scheduler_service.dart';
import '../utils/app_theme.dart';

/// Motivational assistant widget with emoji avatar and smart messages
class MotivationalAssistant extends StatefulWidget {
  const MotivationalAssistant({super.key});

  @override
  State<MotivationalAssistant> createState() => _MotivationalAssistantState();
}

class _MotivationalAssistantState extends State<MotivationalAssistant>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  int _tipIndex = 0;

  // Motivational messages and tips pool
  static const List<Map<String, String>> _messages = [
    {
      'emoji': '🚀',
      'message': 'Ready to crush it today? Let\'s go!',
    },
    {
      'emoji': '💪',
      'message': 'Every task you complete is a win!',
    },
    {
      'emoji': '🎯',
      'message': 'Focus on progress, not perfection.',
    },
    {
      'emoji': '⭐',
      'message': 'You\'re building great habits!',
    },
    {
      'emoji': '🌟',
      'message': 'Small steps lead to big achievements.',
    },
    {
      'emoji': '🔥',
      'message': 'Keep your streak alive – you\'ve got this!',
    },
    {
      'emoji': '🧠',
      'message': 'Tip: Break big tasks into smaller steps!',
    },
    {
      'emoji': '🍅',
      'message': 'Try a 25-min Pomodoro session!',
    },
    {
      'emoji': '💡',
      'message': 'Plan tomorrow tonight for a better day!',
    },
    {
      'emoji': '🎉',
      'message': 'Celebrate small wins – they add up!',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tipIndex = DateTime.now().minute % _messages.length;

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _nextMessage() {
    setState(() {
      _tipIndex = (_tipIndex + 1) % _messages.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final score = SmartSchedulerService.calculateProductivityScore(
      totalTasks: taskProvider.allTasks.length,
      completedTasks: taskProvider.completedTasks.length,
      totalRoutineBlocks: 0,
      completedRoutineBlocks: 0,
    );

    final message = score > 60
        ? SmartSchedulerService.getMotivationalMessage(score)
        : _messages[_tipIndex]['message']!;

    final emoji = score > 60 ? '🏆' : _messages[_tipIndex]['emoji']!;

    return GestureDetector(
      onTap: _nextMessage,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.primaryBlueLight),
        ),
        child: Row(
          children: [
            // Animated emoji avatar
            AnimatedBuilder(
              animation: _bounceAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _bounceAnimation.value),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryBlue.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(width: 14),

            // Message
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FocusMate says:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            // Tap hint
            const Icon(
              Icons.refresh_rounded,
              size: 18,
              color: AppTheme.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }
}
