import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../providers/habit_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final statsAsync = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.primary, AppColors.accent]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('🔥', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            const Text('HabitForge'),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome & Streak Card
            _buildStreakCard(context, statsAsync),
            const SizedBox(height: 20),
            
            // Today's Progress
            Text('Today\'s Progress', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            _buildTodayProgress(context, habitsAsync),
            const SizedBox(height: 20),
            
            // Quick Actions
            Text('Quick Actions', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            _buildQuickActions(context),
            const SizedBox(height: 20),
            
            // Today's Habits
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Today\'s Habits', style: Theme.of(context).textTheme.headlineMedium),
                TextButton(onPressed: () {}, child: const Text('See All')),
              ],
            ),
            const SizedBox(height: 8),
            _buildHabitsList(context, habitsAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, AsyncValue<HabitStats> statsAsync) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: statsAsync.when(
        data: (stats) => Row(
          children: [
            CircularPercentIndicator(
              radius: 50,
              lineWidth: 8,
              percent: stats.completionRate.clamp(0.0, 1.0),
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${(stats.completionRate * 100).toInt()}%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Text('Today', style: TextStyle(fontSize: 12, color: Colors.white70)),
                ],
              ),
              progressColor: AppColors.accent,
              backgroundColor: Colors.white24,
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 8),
                      Text('${stats.currentStreak} Day Streak!', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${stats.totalCompletions} completions this week', style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (_, __) => const Text('Error loading stats', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildTodayProgress(BuildContext context, AsyncValue<List<Habit>> habitsAsync) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: habitsAsync.when(
        data: (habits) {
          final today = habits.where((h) => h.isCompletedToday).length;
          final total = habits.length;
          return Row(
            children: [
              _buildProgressStat('$today', 'Completed', AppColors.success),
              _buildProgressStat('$total', 'Total', AppColors.primary),
              _buildProgressStat('${total - today}', 'Remaining', AppColors.warning),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Text('Error'),
      ),
    );
  }

  Widget _buildProgressStat(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildActionCard('🤖', 'AI Generate', () {})),
        const SizedBox(width: 12),
        Expanded(child: _buildActionCard('🎯', 'Challenges', () {})),
        const SizedBox(width: 12),
        Expanded(child: _buildActionCard('👥', 'Social', () {})),
      ],
    );
  }

  Widget _buildActionCard(String emoji, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitsList(BuildContext context, AsyncValue<List<Habit>> habitsAsync) {
    return habitsAsync.when(
      data: (habits) {
        if (habits.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const Text('🌱', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text('No habits yet', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text('Create your first habit to get started!', style: TextStyle(color: AppColors.textMuted)),
              ],
            ),
          );
        }
        return Column(
          children: habits.take(5).map((habit) => _buildHabitItem(context, habit)).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Text('Error loading habits'),
    );
  }

  Widget _buildHabitItem(BuildContext context, Habit habit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: habit.isCompletedToday ? AppColors.success : Colors.transparent,
                border: Border.all(color: habit.isCompletedToday ? AppColors.success : AppColors.textMuted, width: 2),
              ),
              child: habit.isCompletedToday ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(habit.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(habit.tinyStep, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text('${habit.streakCount}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
