import 'package:flutter/material.dart';
import 'package:habits/core/data/habit_repository.dart';
import 'package:habits/core/theme/app_theme.dart';
import 'package:habits/features/new_habit/ui/custom_habit_form_screen.dart';

const _emojiTextStyle = TextStyle(
  fontFamilyFallback: AppTheme.emojiFontFallback,
);

class _HabitTemplate {
  const _HabitTemplate({
    required this.emoji,
    required this.name,
  });
  final String emoji;
  final String name;
}

enum _Category { popular, health, fitness, home, time, none }

const Map<_Category, List<_HabitTemplate>> _templates = {
  _Category.popular: [
    _HabitTemplate(emoji: '🚶', name: 'Walk'),
    _HabitTemplate(emoji: '🛏️', name: 'Sleep'),
    _HabitTemplate(emoji: '💧', name: 'Drink water'),
    _HabitTemplate(emoji: '🧘', name: 'Meditation'),
    _HabitTemplate(emoji: '🏃', name: 'Run'),
    _HabitTemplate(emoji: '🧍', name: 'Stand'),
    _HabitTemplate(emoji: '🚴', name: 'Cycling'),
    _HabitTemplate(emoji: '💪', name: 'Workout'),
    _HabitTemplate(emoji: '🔥', name: 'Active Calories'),
    _HabitTemplate(emoji: '🔥', name: 'Burn Calories'),
  ],
  _Category.health: [
    _HabitTemplate(emoji: '💊', name: 'Take medicine'),
    _HabitTemplate(emoji: '🥗', name: 'Eat healthy'),
    _HabitTemplate(emoji: '😴', name: 'Sleep 8h'),
    _HabitTemplate(emoji: '🧘', name: 'Yoga'),
  ],
  _Category.fitness: [
    _HabitTemplate(emoji: '🏋️', name: 'Gym'),
    _HabitTemplate(emoji: '🏊', name: 'Swimming'),
    _HabitTemplate(emoji: '🚴', name: 'Bike'),
    _HabitTemplate(emoji: '🏃', name: 'Running'),
  ],
  _Category.home: [
    _HabitTemplate(emoji: '🧹', name: 'Clean'),
    _HabitTemplate(emoji: '📚', name: 'Read'),
    _HabitTemplate(emoji: '🌿', name: 'Water plants'),
  ],
  _Category.time: [
    _HabitTemplate(emoji: '⏰', name: 'Wake up early'),
    _HabitTemplate(emoji: '🌙', name: 'Sleep on time'),
    _HabitTemplate(emoji: '📵', name: 'No screen time'),
  ],
  _Category.none: [],
};

class NewHabitPickerScreen extends StatefulWidget {
  const NewHabitPickerScreen({required this.repo, super.key});

  final HabitRepository repo;

  @override
  State<NewHabitPickerScreen> createState() => _NewHabitPickerScreenState();
}

class _NewHabitPickerScreenState extends State<NewHabitPickerScreen> {
  _Category _selected = _Category.popular;

  static const _icons = {
    _Category.popular: ('🔥', 'Popular', 'Most popular habits'),
    _Category.health: ('❤️', 'Health', 'Health habits'),
    _Category.fitness: ('🏃', 'Fitness', 'Fitness habits'),
    _Category.home: ('🏠', 'Home', 'Home habits'),
    _Category.time: ('🕐', 'Time', 'Time habits'),
    _Category.none: ('🚫', 'Other', 'Other habits'),
  };

  @override
  Widget build(BuildContext context) {
    final templates = _templates[_selected] ?? <_HabitTemplate>[];
    final (_, title, subtitle) = _icons[_selected]!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('New Habit'),
        leading: const BackButton(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.save_outlined, color: AppColors.teal),
            onPressed: () => _openCustomForm(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category selector
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _Category.values.map((cat) {
                final (icon, _, __) = _icons[cat]!;
                final isSelected = _selected == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selected = cat),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.teal
                          : AppColors.surfaceVariant,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      icon,
                      style: _emojiTextStyle.copyWith(fontSize: 22),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          // Habit list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: templates.length,
              itemBuilder: (_, i) {
                final t = templates[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: Text(
                      t.emoji,
                      style: _emojiTextStyle.copyWith(fontSize: 24),
                    ),
                    title: Text(
                      t.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '❤️',
                          style: _emojiTextStyle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _openCustomForm(
                            context,
                            emoji: t.emoji,
                            name: t.name,
                          ),
                          child: const Icon(Icons.add,
                              color: AppColors.textSecondary),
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
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.black,
          onPressed: () => _openCustomForm(context),
          label: const Text(
            'Custom Habit',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _openCustomForm(
    BuildContext context, {
    String? emoji,
    String? name,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomHabitFormScreen(
          repo: widget.repo,
          initialEmoji: emoji,
          initialName: name,
        ),
      ),
    );
  }
}
