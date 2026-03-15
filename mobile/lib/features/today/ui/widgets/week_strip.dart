import 'package:flutter/material.dart';
import 'package:habits/core/theme/app_theme.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    required this.selectedDay,
    required this.onDaySelected,
    super.key,
  });

  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    // Week starting Sunday
    final startOfWeek =
        selectedDay.subtract(Duration(days: (selectedDay.weekday % 7)));
    final days = List.generate(7, (i) => startOfWeek.add(Duration(days: i)));
    const labels = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (i) {
        final day = days[i];
        final isToday =
            day.day == today.day &&
            day.month == today.month &&
            day.year == today.year;
        final isSelected =
            day.day == selectedDay.day &&
            day.month == selectedDay.month &&
            day.year == selectedDay.year;

        return GestureDetector(
          onTap: () => onDaySelected(day),
          child: Column(
            children: [
              Text(
                labels[i],
                style: TextStyle(
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              _DayCircle(
                day: day.day,
                isToday: isToday,
                isSelected: isSelected,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _DayCircle extends StatelessWidget {
  const _DayCircle({
    required this.day,
    required this.isToday,
    required this.isSelected,
  });

  final int day;
  final bool isToday;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: isToday
                ? Border.all(color: AppColors.teal, width: 2)
                : Border.all(color: AppColors.surfaceVariant, width: 1),
            color: isSelected && !isToday
                ? AppColors.surfaceVariant
                : Colors.transparent,
          ),
          alignment: Alignment.center,
          child: Text(
            '$day',
            style: TextStyle(
              color: isSelected || isToday
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontSize: 14,
              fontWeight:
                  isToday ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        if (isToday)
          Positioned(
            top: -8,
            child: const Text(
              '👑',
              style: TextStyle(
                fontSize: 10,
                fontFamilyFallback: AppTheme.emojiFontFallback,
              ),
            ),
          ),
      ],
    );
  }
}
