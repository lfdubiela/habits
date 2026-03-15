import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/core/theme/app_theme.dart';
import 'package:habits/features/today/cubit/today_cubit.dart';
import 'package:habits/features/today/ui/widgets/habit_detail_sheet.dart';

const _emojiStyle = TextStyle(
  fontSize: 26,
  fontFamilyFallback: AppTheme.emojiFontFallback,
);

class HabitCard extends StatefulWidget {
  const HabitCard({
    required this.habit,
    required this.selectedDay,
    super.key,
  });

  final Habit habit;
  final DateTime selectedDay;

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> {
  double _dragOffset = 0;
  double _dragStartX = 0;
  double _dragStartY = 0;
  bool _isHorizontalDrag = false;
  static const _swipeThreshold = 60.0;
  static const _slowDragThreshold = 120.0;
  static const _directionThreshold = 10.0;

  void _onSwipeDone() {
    if (widget.habit.swipeAction == SwipeAction.logOne) {
      context.read<TodayCubit>().logValue(widget.habit.id, 1);
    } else {
      _showValueKeypad(context);
    }
  }

  void _onSlowDrag() {
    context.read<TodayCubit>().logValue(widget.habit.id, 1);
  }

  void _showValueKeypad(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ValueKeypad(
        habit: widget.habit,
        onConfirm: (value) {
          context.read<TodayCubit>().logValue(widget.habit.id, value);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.habit.progressForDay(widget.selectedDay);
    final isCompleted = widget.habit.isCompletedForDay(widget.selectedDay);
    final streakDays = _computeStreak();

    return GestureDetector(
      onLongPress: () => _showHabitDetail(context),
      onHorizontalDragStart: (details) {
        _dragStartX = details.localPosition.dx;
        _dragStartY = details.localPosition.dy;
        _isHorizontalDrag = false;
      },
      onHorizontalDragUpdate: (details) {
        if (!_isHorizontalDrag) {
          final dx = (details.localPosition.dx - _dragStartX).abs();
          final dy = (details.localPosition.dy - _dragStartY).abs();
          if (dx < _directionThreshold && dy < _directionThreshold) return;
          _isHorizontalDrag = dx > dy;
          if (!_isHorizontalDrag) return;
        }
        if (details.delta.dx > 0) {
          setState(() => _dragOffset += details.delta.dx);
        }
      },
      onHorizontalDragEnd: (details) {
        if (_isHorizontalDrag) {
          if (_dragOffset >= _slowDragThreshold &&
              details.velocity.pixelsPerSecond.dx < 500) {
            _onSlowDrag();
          } else if (_dragOffset >= _swipeThreshold) {
            _onSwipeDone();
          }
        }
        setState(() {
          _dragOffset = 0;
          _isHorizontalDrag = false;
        });
      },
      child: Transform.translate(
        offset: Offset(_dragOffset.clamp(0, 40), 0),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: widget.habit.color,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Text(widget.habit.emoji, style: _emojiStyle),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.habit.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.habit.description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.habit.description!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (streakDays > 0)
                    Text(
                      '🔥 ${streakDays}Day',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        fontFamilyFallback: AppTheme.emojiFontFallback,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    '${progress.toInt()}/${widget.habit.goalValue.toInt()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (isCompleted) ...[
                const SizedBox(width: 8),
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }

  int _computeStreak() {
    // Simple streak: count consecutive days with completion ending today
    final today = DateTime.now();
    var streak = 0;
    var day = DateTime(today.year, today.month, today.day);
    while (true) {
      if (!widget.habit.isScheduledFor(day)) break;
      if (!widget.habit.isCompletedForDay(day)) break;
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void _showHabitDetail(BuildContext context) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => BlocProvider.value(
          value: context.read<TodayCubit>(),
          child: HabitDetailSheet(
            habit: widget.habit,
            selectedDay: widget.selectedDay,
          ),
        ),
      ),
    );
  }
}

class _ValueKeypad extends StatefulWidget {
  const _ValueKeypad({required this.habit, required this.onConfirm});
  final Habit habit;
  final ValueChanged<double> onConfirm;

  @override
  State<_ValueKeypad> createState() => _ValueKeypadState();
}

class _ValueKeypadState extends State<_ValueKeypad> {
  String _input = '';

  void _tap(String digit) => setState(() => _input += digit);
  void _delete() {
    if (_input.isNotEmpty) setState(() => _input = _input.substring(0, _input.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.habit.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _input.isEmpty ? '0' : _input,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 48,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            widget.habit.goalUnitLabel,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          // Keypad grid
          for (final row in [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['.', '0', '⌫'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row
                  .map(
                    (k) => _KeypadButton(
                      label: k,
                      onTap: () {
                        if (k == '⌫') {
                          _delete();
                        } else {
                          _tap(k);
                        }
                      },
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 16),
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
              onPressed: () {
                final value = double.tryParse(_input) ?? 1;
                widget.onConfirm(value);
              },
              child: const Text(
                'Add',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 56,
        alignment: Alignment.center,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
