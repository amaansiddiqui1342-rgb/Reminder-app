import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/routine_model.dart';
import '../../providers/routine_provider.dart';
import '../../utils/app_theme.dart';
import 'package:intl/intl.dart';

/// Daily planner screen with visual timeline and routine management
class DailyPlannerScreen extends StatefulWidget {
  const DailyPlannerScreen({super.key});

  @override
  State<DailyPlannerScreen> createState() => _DailyPlannerScreenState();
}

class _DailyPlannerScreenState extends State<DailyPlannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RoutineProvider>().loadRoutineBlocks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final routineProvider = context.watch<RoutineProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        title: const Text('📅 Daily Planner'),
        actions: [
          // Generate routine template button
          TextButton.icon(
            onPressed: () => _showGenerateTemplateDialog(context),
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: const Text('Generate'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Date selector
          _DateSelector(
            selectedDate: routineProvider.selectedDate,
            onDateChanged: (date) =>
                routineProvider.setSelectedDate(date),
          ),

          // Progress summary
          if (routineProvider.routineBlocks.isNotEmpty)
            _ProgressSummary(
              completed: routineProvider.completedBlocks.length,
              total: routineProvider.routineBlocks.length,
            ),

          // Timeline
          Expanded(
            child: routineProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : routineProvider.routineBlocks.isEmpty
                    ? _EmptyPlannerWidget(
                        onAddBlock: () => _showAddBlockSheet(context),
                        onGenerate: () =>
                            _showGenerateTemplateDialog(context),
                      )
                    : _TimelineView(
                        blocks: routineProvider.routineBlocks,
                        onToggle: (id) =>
                            routineProvider.toggleBlockCompletion(id),
                        onDelete: (id) =>
                            routineProvider.deleteRoutineBlock(id),
                        onEdit: (block) =>
                            _showAddBlockSheet(context, block: block),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBlockSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddBlockSheet(BuildContext context, {RoutineBlock? block}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddEditBlockSheet(block: block),
    );
  }

  void _showGenerateTemplateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🤖 Generate Routine'),
        content: const Text(
          'This will create a suggested daily routine template based on your work hours. '
          'You can modify or delete any blocks afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<RoutineProvider>().generateRoutineTemplate(
                    workStartTime: '09:00',
                    workEndTime: '17:00',
                  );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Routine template generated!'),
                  backgroundColor: AppTheme.accentGreen,
                ),
              );
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }
}

// Horizontal date selector
class _DateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateChanged;

  const _DateSelector({
    required this.selectedDate,
    required this.onDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () => onDateChanged(today),
                  child: const Text('Today'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 72,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: 14, // Show 14 days
              itemBuilder: (context, index) {
                final date = today.add(Duration(days: index - 3));
                final isSelected = date.day == selectedDate.day &&
                    date.month == selectedDate.month &&
                    date.year == selectedDate.year;
                final isToday = date.day == today.day &&
                    date.month == today.month &&
                    date.year == today.year;

                return GestureDetector(
                  onTap: () => onDateChanged(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEE').format(date),
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected
                                ? Colors.white.withOpacity(0.8)
                                : AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? AppTheme.primaryBlue
                                    : AppTheme.textPrimary,
                          ),
                        ),
                        if (isToday && !isSelected)
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Progress summary bar
class _ProgressSummary extends StatelessWidget {
  final int completed;
  final int total;

  const _ProgressSummary({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed/$total blocks completed',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryBlue),
            ),
          ),
        ],
      ),
    );
  }
}

// Visual timeline view of routine blocks
class _TimelineView extends StatelessWidget {
  final List<RoutineBlock> blocks;
  final Function(String) onToggle;
  final Function(String) onDelete;
  final Function(RoutineBlock) onEdit;

  const _TimelineView({
    required this.blocks,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      itemCount: blocks.length,
      itemBuilder: (context, index) {
        final block = blocks[index];
        final isLast = index == blocks.length - 1;
        final color = AppTheme.routineCategoryColors[
            block.category.index.clamp(
                0, AppTheme.routineCategoryColors.length - 1)];

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Time column
              SizedBox(
                width: 56,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      DateFormat('h:mm').format(block.startTime),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      DateFormat('a').format(block.startTime),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textHint,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Timeline line and dot
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: block.isCompleted ? AppTheme.accentGreen : color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: (block.isCompleted
                                  ? AppTheme.accentGreen
                                  : color)
                              .withOpacity(0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: Colors.grey.shade300,
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 12),

              // Block card
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: Key(block.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.accentRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete_outline,
                          color: AppTheme.accentRed),
                    ),
                    onDismissed: (_) => onDelete(block.id),
                    child: GestureDetector(
                      onTap: () => onEdit(block),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: block.isCompleted
                              ? Colors.grey.shade50
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: block.isCompleted
                                ? Colors.grey.shade200
                                : color.withOpacity(0.3),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Category icon
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                block.category.emoji,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),

                            const SizedBox(width: 10),

                            // Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    block.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: block.isCompleted
                                          ? AppTheme.textHint
                                          : AppTheme.textPrimary,
                                      decoration: block.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  Text(
                                    '${DateFormat('h:mm a').format(block.startTime)} – ${DateFormat('h:mm a').format(block.endTime)} · ${block.durationMinutes} min',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Complete button
                            GestureDetector(
                              onTap: () => onToggle(block.id),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: block.isCompleted
                                      ? AppTheme.accentGreen
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: block.isCompleted
                                        ? AppTheme.accentGreen
                                        : Colors.grey.shade400,
                                    width: 2,
                                  ),
                                ),
                                child: block.isCompleted
                                    ? const Icon(Icons.check,
                                        size: 16, color: Colors.white)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Empty planner widget
class _EmptyPlannerWidget extends StatelessWidget {
  final VoidCallback onAddBlock;
  final VoidCallback onGenerate;

  const _EmptyPlannerWidget({
    required this.onAddBlock,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🗓️', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            const Text(
              'No routine blocks yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Plan your day by adding time blocks\nor generate a smart routine!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: onAddBlock,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Block'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: onGenerate,
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('Auto-Generate'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for adding/editing a routine block
class _AddEditBlockSheet extends StatefulWidget {
  final RoutineBlock? block;

  const _AddEditBlockSheet({this.block});

  @override
  State<_AddEditBlockSheet> createState() => _AddEditBlockSheetState();
}

class _AddEditBlockSheetState extends State<_AddEditBlockSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late RoutineCategory _category;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  bool _isRecurring = false;
  final Set<int> _selectedDays = {};

  bool get isEditing => widget.block != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.block?.title ?? '');
    _descController =
        TextEditingController(text: widget.block?.description ?? '');
    _category = widget.block?.category ?? RoutineCategory.general;

    final now = DateTime.now();
    final start = widget.block?.startTime ?? now;
    final end =
        widget.block?.endTime ?? now.add(const Duration(hours: 1));

    _startTime = TimeOfDay.fromDateTime(start);
    _endTime = TimeOfDay.fromDateTime(end);
    _isRecurring = widget.block?.isRecurring ?? false;
    _selectedDays.addAll(widget.block?.recurringDays ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (time != null) {
      setState(() {
        if (isStart) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final routineProvider = context.read<RoutineProvider>();
    final selectedDate = routineProvider.selectedDate;

    final startTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      _startTime.hour,
      _startTime.minute,
    );

    final endTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      _endTime.hour,
      _endTime.minute,
    );

    if (endTime.isBefore(startTime) || endTime.isAtSameMomentAs(startTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time'),
          backgroundColor: AppTheme.accentRed,
        ),
      );
      return;
    }

    try {
      if (isEditing) {
        await routineProvider.updateRoutineBlock(
          widget.block!.copyWith(
            title: _titleController.text.trim(),
            description: _descController.text.trim().isEmpty
                ? null
                : _descController.text.trim(),
            startTime: startTime,
            endTime: endTime,
            category: _category,
            isRecurring: _isRecurring,
            recurringDays: _selectedDays.toList(),
          ),
        );
      } else {
        await routineProvider.addRoutineBlock(
          title: _titleController.text.trim(),
          description: _descController.text.trim().isEmpty
              ? null
              : _descController.text.trim(),
          startTime: startTime,
          endTime: endTime,
          category: _category,
          isRecurring: _isRecurring,
          recurringDays: _selectedDays.toList(),
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing ? '✅ Block updated!' : '✅ Block added!'),
            backgroundColor: AppTheme.accentGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: AppTheme.accentOrange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayNames = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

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
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              const SizedBox(height: 16),

              Text(
                isEditing ? '✏️ Edit Block' : '➕ Add Time Block',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Block Title *',
                  prefixIcon: Icon(Icons.access_time_outlined),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Please enter a title' : null,
              ),

              const SizedBox(height: 12),

              // Description
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),

              const SizedBox(height: 16),

              // Time range
              Row(
                children: [
                  Expanded(
                    child: _TimeButton(
                      label: 'Start',
                      time: _startTime,
                      onTap: () => _pickTime(isStart: true),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward,
                        color: AppTheme.textHint),
                  ),
                  Expanded(
                    child: _TimeButton(
                      label: 'End',
                      time: _endTime,
                      onTap: () => _pickTime(isStart: false),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Category
              const Text('Category',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: RoutineCategory.values.map((c) {
                  final isSelected = _category == c;
                  final color = AppTheme.routineCategoryColors[
                      c.index.clamp(
                          0, AppTheme.routineCategoryColors.length - 1)];
                  return GestureDetector(
                    onTap: () => setState(() => _category = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color
                            : color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: isSelected
                                ? color
                                : color.withOpacity(0.3)),
                      ),
                      child: Text(
                        '${c.emoji} ${c.displayName}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Recurring toggle
              Row(
                children: [
                  const Text('Repeat Weekly',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  Switch(
                    value: _isRecurring,
                    onChanged: (v) =>
                        setState(() => _isRecurring = v),
                    activeColor: AppTheme.primaryBlue,
                  ),
                ],
              ),

              // Day selector (if recurring)
              if (_isRecurring) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(7, (index) {
                    final day = index + 1; // 1=Monday, 7=Sunday
                    final isSelected = _selectedDays.contains(day);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedDays.remove(day);
                          } else {
                            _selectedDays.add(day);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            dayNames[index],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],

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
                      onPressed: _save,
                      child: Text(isEditing ? 'Update' : 'Add Block'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Time picker button
class _TimeButton extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  const _TimeButton({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 2),
            Text(
              time.format(context),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
