import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/theme/app_theme.dart';
import 'package:habits/features/today/cubit/today_cubit.dart';
import 'package:habits/features/today/cubit/today_state.dart';
import 'package:habits/features/today/ui/widgets/habit_card.dart';
import 'package:habits/features/today/ui/widgets/week_strip.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, TodayState>(
      builder: (context, state) {
        final cubit = context.read<TodayCubit>();
        final hasActiveFilter = state.selectedGroup != null ||
            state.statusFilter != TodayStatusFilter.all;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            leadingWidth: 110,
            leading: GestureDetector(
              onTap: () => _showFilterPanel(context, cubit),
              child: Center(
                child: Container(
                  margin: const EdgeInsets.only(left: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: hasActiveFilter
                        ? AppColors.teal
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tune,
                        size: 14,
                        color: hasActiveFilter
                            ? Colors.black
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _filterLabel(state),
                        style: TextStyle(
                          color: hasActiveFilter
                              ? Colors.black
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: hasActiveFilter
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            title: const Text('Today'),
            actions: [
              const Padding(
                padding: EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.surfaceVariant,
                  child: Text('😊', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: WeekStrip(
                  selectedDay: state.selectedDay,
                  onDaySelected: cubit.selectDay,
                ),
              ),
              if (state.availableGroups.isNotEmpty)
                Padding(
                  padding:
                      const EdgeInsets.only(left: 16, right: 16, bottom: 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _Chip(
                          label: 'All',
                          active: state.selectedGroup == null,
                          onTap: () => cubit.selectGroup(null),
                        ),
                        ...state.availableGroups.map(
                          (g) => _Chip(
                            label: g,
                            active: state.selectedGroup == g,
                            onTap: () => cubit.selectGroup(
                              state.selectedGroup == g ? null : g,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: state.filteredHabits.isEmpty
                    ? const Center(
                        child: Text(
                          'No habits for this day.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: state.filteredHabits.length,
                        itemBuilder: (_, i) => HabitCard(
                          habit: state.filteredHabits[i],
                          selectedDay: state.selectedDay,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _filterLabel(TodayState state) {
    final parts = <String>[];
    if (state.selectedGroup != null) parts.add(state.selectedGroup!);
    if (state.statusFilter == TodayStatusFilter.met) parts.add('Met');
    if (state.statusFilter == TodayStatusFilter.unmet) parts.add('Unmet');
    if (parts.isEmpty) return 'Filter';
    return parts.join(' · ');
  }

  void _showFilterPanel(BuildContext context, TodayCubit cubit) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<TodayCubit, TodayState>(
          builder: (ctx, s) => _FilterPanel(state: s, cubit: cubit),
        ),
      ),
    ));
  }
}

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({required this.state, required this.cubit});

  final TodayState state;
  final TodayCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Groups',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _Chip(
                  label: 'All',
                  active: state.selectedGroup == null,
                  onTap: () => cubit.selectGroup(null),
                ),
                ...state.availableGroups.map(
                  (g) => _Chip(
                    label: g,
                    active: state.selectedGroup == g,
                    onTap: () => cubit.selectGroup(
                      state.selectedGroup == g ? null : g,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Status',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Chip(
                label: 'Met',
                active: state.statusFilter == TodayStatusFilter.met,
                onTap: () => cubit.setStatusFilter(
                  state.statusFilter == TodayStatusFilter.met
                      ? TodayStatusFilter.all
                      : TodayStatusFilter.met,
                ),
              ),
              _Chip(
                label: 'Unmet',
                active: state.statusFilter == TodayStatusFilter.unmet,
                onTap: () => cubit.setStatusFilter(
                  state.statusFilter == TodayStatusFilter.unmet
                      ? TodayStatusFilter.all
                      : TodayStatusFilter.unmet,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 7),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.teal : AppColors.chipInactive,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.black : AppColors.textSecondary,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
