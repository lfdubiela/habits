import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/models/habit.dart';
import 'package:habits/features/overall/cubit/overall_state.dart';

class OverallCubit extends Cubit<OverallState> {
  OverallCubit({required List<Habit> habits})
      : super(
          OverallState(
            habits: habits,
            focusMonth: DateTime(DateTime.now().year, DateTime.now().month),
          ),
        );

  void updateHabits(List<Habit> habits) =>
      emit(state.copyWith(habits: habits));

  void previousMonth() => emit(
        state.copyWith(
          focusMonth:
              DateTime(state.focusMonth.year, state.focusMonth.month - 1),
        ),
      );

  void nextMonth() => emit(
        state.copyWith(
          focusMonth:
              DateTime(state.focusMonth.year, state.focusMonth.month + 1),
        ),
      );

  void setHabitFilter(String? habitId) =>
      emit(state.copyWith(selectedHabitFilter: () => habitId));
}
