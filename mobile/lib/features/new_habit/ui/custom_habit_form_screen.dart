import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/data/habit_repository.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/core/theme/app_theme.dart';
import 'package:habits/features/new_habit/cubit/new_habit_cubit.dart';
import 'package:habits/features/new_habit/cubit/new_habit_state.dart';
import 'package:habits/features/today/cubit/today_cubit.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

const _emojiStyle26 = TextStyle(
  fontSize: 26,
  fontFamilyFallback: AppTheme.emojiFontFallback,
);

const _predefinedColors = [
  Color(0xFF3ECFB2),
  Color(0xFFE53935),
  Color(0xFF1E88E5),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFFFFB300),
  Color(0xFF00ACC1),
];

class CustomHabitFormScreen extends StatelessWidget {
  const CustomHabitFormScreen({
    required this.repo,
    super.key,
    this.initialEmoji,
    this.initialName,
    this.editingHabit,
  });

  final HabitRepository repo;
  final String? initialEmoji;
  final String? initialName;
  final Habit? editingHabit;

  @override
  Widget build(BuildContext context) {
    final editing = editingHabit;
    return BlocProvider(
      create: (_) {
        if (editing != null) {
          return NewHabitCubit(
            repo,
            initialDraft: NewHabitDraft.fromHabit(editing),
          );
        }
        final cubit = NewHabitCubit(
          repo,
          initialEmoji: initialEmoji,
          initialName: initialName,
        );
        unawaited(cubit.init());
        return cubit;
      },
      child: _CustomHabitForm(editingHabit: editingHabit),
    );
  }
}

class _CustomHabitForm extends StatefulWidget {
  const _CustomHabitForm({this.editingHabit});

  final Habit? editingHabit;

  @override
  State<_CustomHabitForm> createState() => _CustomHabitFormState();
}

class _CustomHabitFormState extends State<_CustomHabitForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  bool _nameError = false;

  @override
  void initState() {
    super.initState();
    final h = widget.editingHabit;
    _nameController = TextEditingController(text: h?.name ?? '');
    _descController = TextEditingController(text: h?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewHabitCubit, NewHabitDraft>(
      builder: (context, draft) {
        final cubit = context.read<NewHabitCubit>();
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            leading: const BackButton(color: AppColors.textPrimary),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  draft.emoji,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.normal,
                    fontFamilyFallback: AppTheme.emojiFontFallback,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Custom Habit'),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              // Basic info card
              _SectionCard(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _pickEmoji(context, cubit),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.teal,
                              style: BorderStyle.solid,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(draft.emoji, style: _emojiStyle26),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _nameController,
                              onChanged: (v) {
                                cubit.setName(v);
                                if (_nameError) {
                                  setState(
                                    () => _nameError = v.length < 2,
                                  );
                                }
                              },
                              onEditingComplete: () => setState(
                                () => _nameError = draft.name.length < 2,
                              ),
                              style: const TextStyle(
                                  color: AppColors.textPrimary),
                              decoration: InputDecoration(
                                hintText: 'Habit name',
                                hintStyle: const TextStyle(
                                    color: AppColors.textSecondary),
                                errorText: _nameError
                                    ? 'Min 2 characters'
                                    : null,
                                border: InputBorder.none,
                              ),
                            ),
                            TextField(
                              controller: _descController,
                              onChanged: cubit.setDescription,
                              style: const TextStyle(
                                  color: AppColors.textSecondary),
                              decoration: const InputDecoration(
                                hintText: 'Description (Optional)',
                                hintStyle: TextStyle(
                                    color: AppColors.textSecondary),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.surfaceVariant),
                  _RowTile(
                    label: 'Color',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 32,
                          height: 16,
                          decoration: BoxDecoration(
                            color: draft.color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right,
                            color: AppColors.textSecondary),
                      ],
                    ),
                    onTap: () => _pickColor(context, cubit, draft.color),
                  ),
                  const Divider(color: AppColors.surfaceVariant),
                  _RowTile(
                    label: 'Group',
                    trailing: Text(
                      draft.groups.isEmpty
                          ? '(Optional)'
                          : draft.groups.join(', '),
                      style:
                          const TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: () => _pickGroup(context, cubit, draft.groups),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Habit type
              _SectionCard(
                children: [
                  Row(
                    children: [
                      const Text('Habit Type',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      _HelpIcon(
                        tooltip:
                            'Build: complete goal to finish.\nQuit: exceeding goal = failure.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SegmentedToggle(
                    options: const ['Build', 'Quit'],
                    selected:
                        draft.type == HabitType.build ? 0 : 1,
                    onChanged: (i) => cubit.setType(
                      i == 0 ? HabitType.build : HabitType.quit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Goal section
              _SectionCard(
                children: [
                  _RowTile(
                    label: 'Goal Period',
                    labelHelper: true,
                    trailing: Text(
                      _goalPeriodLabel(draft.goalPeriod),
                      style:
                          const TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: () => _pickGoalPeriod(context, cubit, draft),
                  ),
                  const Divider(color: AppColors.surfaceVariant),
                  _GoalValueRow(draft: draft, cubit: cubit),
                  const Divider(color: AppColors.surfaceVariant),
                  _RowTile(
                    label: 'Task Days',
                    trailing: Text(
                      draft.taskDays.length == 7
                          ? 'Every Day'
                          : '${draft.taskDays.length} days',
                      style:
                          const TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: () => _pickTaskDays(context, cubit, draft),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      draft.goalSummary,
                      style: const TextStyle(
                        color: Color(0xFFFF6B35),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Time range
              _SectionCard(
                children: [
                  const Text(
                    'Time Range',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TimeRange.values.map((tr) {
                      final isSelected = draft.timeRange == tr;
                      final label = tr.name[0].toUpperCase() +
                          tr.name.substring(1);
                      return GestureDetector(
                        onTap: () => cubit.setTimeRange(tr),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.teal
                                : AppColors.chipInactive,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.black
                                  : AppColors.textSecondary,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Reminders
              _SectionCard(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Reminders',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600)),
                      Switch(
                        value: draft.remindersEnabled,
                        activeColor: AppColors.teal,
                        onChanged: (v) => cubit.setRemindersEnabled(enabled: v),
                      ),
                    ],
                  ),
                  if (draft.remindersEnabled) ...[
                    ...draft.reminders.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.alarm,
                                color: AppColors.textSecondary, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              '${r.time.hour.toString().padLeft(2, '0')}:${r.time.minute.toString().padLeft(2, '0')}  —  ${r.description}',
                              style: const TextStyle(
                                  color: AppColors.textPrimary, fontSize: 13),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => cubit.removeReminder(r.id),
                              child: const Icon(Icons.close,
                                  color: AppColors.textSecondary, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _addReminder(context, cubit),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(Icons.add_circle_outline,
                                color: AppColors.teal, size: 18),
                            SizedBox(width: 6),
                            Text('Add Reminder',
                                style: TextStyle(
                                    color: AppColors.teal, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),

              // Show memo
              _SectionCard(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Show memo after completion',
                          style: TextStyle(color: AppColors.textPrimary)),
                      Switch(
                        value: draft.showMemoAfterCompletion,
                        activeColor: AppColors.teal,
                        onChanged: (v) => cubit.setShowMemo(show: v),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.surfaceVariant),
                  _RowTile(
                    label: 'HabitBar Gesture',
                    labelHelper: true,
                    trailing: Text(
                      draft.swipeAction == SwipeAction.logOne
                          ? 'Log 1 directly'
                          : 'Open keypad',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: () => _pickGesture(context, cubit, draft.swipeAction),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Habit term
              _SectionCard(
                children: [
                  const Text(
                    'Habit Term',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Start Date',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () => _pickDate(
                                context,
                                initial: draft.startDate ?? DateTime.now(),
                                onPicked: cubit.setStartDate,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.teal,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  DateFormat('yyyy-MM-dd').format(
                                    draft.startDate ?? DateTime.now(),
                                  ),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('End Date',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12)),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: draft.endDate ??
                                      DateTime.now()
                                          .add(const Duration(days: 30)),
                                  firstDate: draft.startDate ?? DateTime.now(),
                                  lastDate: DateTime(2100),
                                  builder: (ctx, child) => Theme(
                                    data: ThemeData.dark().copyWith(
                                      colorScheme: const ColorScheme.dark(
                                        primary: AppColors.teal,
                                      ),
                                    ),
                                    child: child!,
                                  ),
                                );
                                if (picked != null && context.mounted) {
                                  cubit.setEndDate(picked);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.teal,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  draft.endDate == null
                                      ? 'No End'
                                      : DateFormat('yyyy-MM-dd')
                                          .format(draft.endDate!),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: draft.isNameValid
                      ? () {
                          if (widget.editingHabit != null) {
                            final updated =
                                cubit.buildEdited(widget.editingHabit!.id);
                            context.read<TodayCubit>().updateHabit(updated);
                            Navigator.of(context).pop();
                          } else {
                            final habit = cubit.build();
                            Navigator.of(context).popUntil(
                              (route) => route.isFirst,
                            );
                            context.read<TodayCubit>().addHabit(habit);
                          }
                        }
                      : null,
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  void _pickEmoji(BuildContext context, NewHabitCubit cubit) {
    const quickEmojis = [
      '⭐','🔥','💧','🏃','🧘','💊','🥗','🚴','💪','🛏️',
      '📚','🌿','🎯','🏆','🎵','🧹','✍️','🌞','🌙','❤️',
      '🍎','🥦','🧠','🦷','💤','🧴','🏋️','🤸','🧗','🚶',
      '🎨','🎸','📝','💼','🛁','🌊','🍵','☕','🥤','🧘',
    ];
    final emojiController = TextEditingController();

    unawaited(showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Emoji',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            // Native emoji keyboard input
            TextField(
              controller: emojiController,
              autofocus: true,
              keyboardType: TextInputType.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 40,
                fontFamilyFallback: AppTheme.emojiFontFallback,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surfaceVariant,
                hintText: 'Type emoji here',
                hintStyle: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                ),
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              maxLength: 8,
              onChanged: (value) {
                if (value.isNotEmpty) {
                  cubit.setEmoji(value.characters.first);
                  Navigator.pop(sheetCtx);
                }
              },
            ),
            const SizedBox(height: 4),
            const Text(
              'Switch to emoji keyboard via 🌐 or 😊 on your keyboard',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            const SizedBox(height: 16),
            const Text(
              'Quick pick',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: quickEmojis.map((e) => GestureDetector(
                onTap: () {
                  cubit.setEmoji(e);
                  Navigator.pop(sheetCtx);
                },
                child: Text(
                  e,
                  style: const TextStyle(
                    fontSize: 32,
                    fontFamilyFallback: AppTheme.emojiFontFallback,
                  ),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    ));
  }

  void _pickColor(
    BuildContext context,
    NewHabitCubit cubit,
    Color current,
  ) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: _predefinedColors
              .map(
                (c) => GestureDetector(
                  onTap: () {
                    cubit.setColor(c);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: c == current
                          ? Border.all(
                              color: Colors.white, width: 3)
                          : null,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    ));
  }

  Future<void> _addReminder(BuildContext context, NewHabitCubit cubit) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppColors.teal),
        ),
        child: child!,
      ),
    );
    if (time == null || !context.mounted) return;

    final descController = TextEditingController(text: 'You can do it!');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Reminder',
            style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: descController,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Message (max 30 chars)',
            hintStyle: TextStyle(color: AppColors.textSecondary),
          ),
          maxLength: 30,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Add',
                style: TextStyle(color: AppColors.teal)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      cubit.addReminder(Reminder(
        id: const Uuid().v4(),
        time: time,
        description: descController.text.isEmpty
            ? 'You can do it!'
            : descController.text,
      ));
    }
  }

  void _pickGesture(
    BuildContext context,
    NewHabitCubit cubit,
    SwipeAction current,
  ) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Open keypad',
                style: TextStyle(color: AppColors.textPrimary)),
            subtitle: const Text('Enter a custom value',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            trailing: current == SwipeAction.keypad
                ? const Icon(Icons.check, color: AppColors.teal)
                : null,
            onTap: () {
              cubit.setSwipeAction(SwipeAction.keypad);
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text('Log 1 directly',
                style: TextStyle(color: AppColors.textPrimary)),
            subtitle: const Text('Instantly logs +1',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            trailing: current == SwipeAction.logOne
                ? const Icon(Icons.check, color: AppColors.teal)
                : null,
            onTap: () {
              cubit.setSwipeAction(SwipeAction.logOne);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    ));
  }

  void _pickGroup(
    BuildContext context,
    NewHabitCubit cubit,
    List<String> currentGroups,
  ) {
    final existingGroups = context
        .read<TodayCubit>()
        .state
        .habits
        .expand((h) => h.groups)
        .toSet()
        .toList();
    final newGroupController = TextEditingController();

    final selected = List<String>.from(currentGroups);
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.surface,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Groups',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (existingGroups.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: existingGroups.map((g) {
                        final isOn = selected.contains(g);
                        return GestureDetector(
                          onTap: () => setSheetState(() {
                            if (isOn) {
                              selected.remove(g);
                            } else {
                              selected.add(g);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isOn
                                  ? AppColors.teal
                                  : AppColors.chipInactive,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              g,
                              style: TextStyle(
                                color: isOn
                                    ? Colors.black
                                    : AppColors.textSecondary,
                                fontWeight: isOn
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: newGroupController,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: const InputDecoration(
                            hintText: 'New group name',
                            hintStyle:
                                TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final name = newGroupController.text.trim();
                          if (name.isNotEmpty && !selected.contains(name)) {
                            setSheetState(() {
                              selected.add(name);
                              newGroupController.clear();
                            });
                          }
                        },
                        child: const Text(
                          'Add',
                          style: TextStyle(color: AppColors.teal),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        cubit.setGroups(List<String>.from(selected));
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        'Done',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _pickGoalPeriod(
    BuildContext context,
    NewHabitCubit cubit,
    NewHabitDraft draft,
  ) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: GoalPeriod.values
            .map(
              (p) => ListTile(
                title: Text(_goalPeriodLabel(p),
                    style:
                        const TextStyle(color: AppColors.textPrimary)),
                trailing: draft.goalPeriod == p
                    ? const Icon(Icons.check, color: AppColors.teal)
                    : null,
                onTap: () {
                  cubit.setGoalPeriod(p);
                  Navigator.pop(context);
                },
              ),
            )
            .toList(),
      ),
    ));
  }

  void _pickTaskDays(
    BuildContext context,
    NewHabitCubit cubit,
    NewHabitDraft draft,
  ) {
    const labels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    var selected = List<DayOfWeek>.from(draft.taskDays);
    unawaited(showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Task Days',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(7, (i) {
                  final day = DayOfWeek.values[i];
                  final on = selected.contains(day);
                  return GestureDetector(
                    onTap: () => setModalState(() {
                      if (on) {
                        selected.remove(day);
                      } else {
                        selected.add(day);
                      }
                    }),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            on ? AppColors.teal : AppColors.chipInactive,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          color: on ? Colors.black : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  cubit.setTaskDays(selected);
                  Navigator.pop(context);
                },
                child: const Text('Done',
                    style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  Future<void> _pickDate(
    BuildContext context, {
    required DateTime initial,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme:
              const ColorScheme.dark(primary: AppColors.teal),
        ),
        child: child!,
      ),
    );
    if (picked != null) onPicked(picked);
  }

  String _goalPeriodLabel(GoalPeriod p) => switch (p) {
        GoalPeriod.dayLong => 'Day-Long',
        GoalPeriod.weekLong => 'Week-Long',
        GoalPeriod.monthLong => 'Month-Long',
      };
}

class _GoalValueRow extends StatelessWidget {
  const _GoalValueRow({required this.draft, required this.cubit});
  final NewHabitDraft draft;
  final NewHabitCubit cubit;

  @override
  Widget build(BuildContext context) {
    final periodLabel = switch (draft.goalPeriod) {
      GoalPeriod.dayLong => 'Day',
      GoalPeriod.weekLong => 'Week',
      GoalPeriod.monthLong => 'Month',
    };

    return Row(
      children: [
        const Text('Goal Value',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        const Spacer(),
        GestureDetector(
          onTap: () => _pickGoalValue(context),
          child: Container(
            width: 56,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.teal.withAlpha(40),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.teal, width: 1),
            ),
            alignment: Alignment.center,
            child: Text(
              draft.goalValue % 1 == 0
                  ? draft.goalValue.toInt().toString()
                  : draft.goalValue.toString(),
              style: const TextStyle(
                  color: AppColors.teal, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _pickUnit(context),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.chipInactive,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              draft.goalUnit.name,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '/ $periodLabel',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  void _pickGoalValue(BuildContext context) {
    final controller = TextEditingController(
      text: draft.goalValue % 1 == 0
          ? draft.goalValue.toInt().toString()
          : draft.goalValue.toString(),
    );
    unawaited(showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Goal Value',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            suffixText: draft.goalUnit.name,
            suffixStyle: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final v = double.tryParse(controller.text);
              if (v != null && v > 0) cubit.setGoalValue(v);
              Navigator.pop(context);
            },
            child: const Text('OK', style: TextStyle(color: AppColors.teal)),
          ),
        ],
      ),
    ));
  }

  void _pickUnit(BuildContext context) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: GoalUnit.values
            .map(
              (u) => ListTile(
                title: Text(u.name,
                    style: const TextStyle(color: AppColors.textPrimary)),
                trailing: draft.goalUnit == u
                    ? const Icon(Icons.check, color: AppColors.teal)
                    : null,
                onTap: () {
                  cubit.setGoalUnit(u);
                  Navigator.pop(context);
                },
              ),
            )
            .toList(),
      ),
    ));
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  const _RowTile({
    required this.label,
    required this.trailing,
    required this.onTap,
    this.labelHelper = false,
  });

  final String label;
  final Widget trailing;
  final VoidCallback onTap;
  final bool labelHelper;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (labelHelper) ...[
                  const SizedBox(width: 4),
                  const _HelpIcon(),
                ],
              ],
            ),
            Row(
              children: [
                trailing,
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpIcon extends StatelessWidget {
  const _HelpIcon({this.tooltip});
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Container(
        width: 18,
        height: 18,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceVariant,
        ),
        alignment: Alignment.center,
        child: const Text('?',
            style: TextStyle(
                color: AppColors.textSecondary, fontSize: 11)),
      ),
    );
  }
}

class _SegmentedToggle extends StatelessWidget {
  const _SegmentedToggle({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.chipInactive,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final isActive = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                decoration: BoxDecoration(
                  color: isActive ? AppColors.teal : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  options[i],
                  style: TextStyle(
                    color: isActive ? Colors.black : AppColors.textSecondary,
                    fontWeight: isActive
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
