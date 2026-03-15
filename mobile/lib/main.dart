import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/core/data/habit_repository.dart';
import 'package:habits/core/theme/app_theme.dart';
import 'package:habits/features/new_habit/ui/new_habit_picker_screen.dart';
import 'package:habits/features/overall/cubit/overall_cubit.dart';
import 'package:habits/features/overall/ui/overall_screen.dart';
import 'package:habits/features/today/cubit/today_cubit.dart';
import 'package:habits/features/today/ui/today_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = HabitRepository();
  final todayCubit = TodayCubit(repo);
  await todayCubit.init();
  runApp(HabitsApp(repo: repo, todayCubit: todayCubit));
}

class HabitsApp extends StatelessWidget {
  const HabitsApp({
    required this.repo,
    required this.todayCubit,
    super.key,
  });

  final HabitRepository repo;
  final TodayCubit todayCubit;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repo,
      child: BlocProvider.value(
        value: todayCubit,
        child: MaterialApp(
          title: 'Habits',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: _RootShell(repo: repo),
        ),
      ),
    );
  }
}

class _RootShell extends StatefulWidget {
  const _RootShell({required this.repo});

  final HabitRepository repo;

  @override
  State<_RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<_RootShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodayCubit, dynamic>(
      builder: (context, todayState) {
        final habits = context.read<TodayCubit>().state.habits;
        return BlocProvider(
          create: (_) => OverallCubit(habits: habits),
          child: Builder(
            builder: (context) {
              context.read<OverallCubit>().updateHabits(
                    context.read<TodayCubit>().state.habits,
                  );

              return Scaffold(
                body: IndexedStack(
                  index: _currentIndex,
                  children: const [
                    TodayScreen(),
                    OverallScreen(),
                  ],
                ),
                bottomNavigationBar: _BottomNav(
                  currentIndex: _currentIndex,
                  onTap: (i) => setState(() => _currentIndex = i),
                  onAddTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: context.read<TodayCubit>(),
                        child: NewHabitPickerScreen(repo: widget.repo),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.onAddTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.surfaceVariant, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.add, color: Colors.black, size: 24),
            ),
          ),
          _NavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            active: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavItem(
            icon: Icons.people_outline,
            activeIcon: Icons.people,
            active: false,
            onTap: () {},
          ),
          _NavItem(
            icon: Icons.assignment_outlined,
            activeIcon: Icons.assignment,
            active: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          _NavItem(
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
            active: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        active ? activeIcon : icon,
        color: active ? AppColors.textPrimary : AppColors.textSecondary,
        size: 26,
      ),
    );
  }
}
