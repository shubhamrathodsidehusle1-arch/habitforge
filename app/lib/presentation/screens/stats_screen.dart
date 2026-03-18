import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../providers/habit_providers.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);
    final achievementsAsync = ref.watch(achievementsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Stats
            Text('Overview', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            statsAsync.when(
              data: (stats) => Row(
                children: [
                  _buildStatCard('Total Habits', '${stats.totalHabits}', '📋', AppColors.primary),
                  _buildStatCard('Current Streak', '${stats.currentStreak}', '🔥', AppColors.warning),
                  _buildStatCard('Completion', '${(stats.completionRate * 100).toInt()}%', '✅', AppColors.success),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Error'),
            ),
            const SizedBox(height: 24),

            // Weekly Chart
            Text('This Week', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 10,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => const Text('M,T,W,T,F,S,S', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _makeBarGroup(0, 7),
                    _makeBarGroup(1, 5),
                    _makeBarGroup(2, 8),
                    _makeBarGroup(3, 4),
                    _makeBarGroup(4, 6),
                    _makeBarGroup(5, 3),
                    _makeBarGroup(6, 6),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Achievements
            Text('Achievements', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            achievementsAsync.when(
              data: (achievements) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: AchievementBadges.badges.map((badge) {
                  final earned = achievements.any((a) => a.badgeId == badge['id']);
                  return _buildAchievementBadge(badge['icon'], badge['name'], badge['description'], earned);
                }).toList(),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (_, __) => const Text('Error'),
            ),
            const SizedBox(height: 24),

            // Category Breakdown
            Text('By Category', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            ...HabitCategories.categories.take(4).map((cat) => _buildCategoryProgress(cat, 0.7)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String emoji, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppColors.primary,
          width: 20,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }

  Widget _buildAchievementBadge(String icon, String name, String description, bool earned) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: earned ? AppColors.surface : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: earned ? Border.all(color: AppColors.gold, width: 2) : null,
      ),
      child: Column(
        children: [
          Text(icon, style: TextStyle(fontSize: 32, opacity: earned ? 1 : 0.4)),
          const SizedBox(height: 4),
          Text(name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: earned ? AppColors.textPrimary : AppColors.textMuted), textAlign: TextAlign.center, maxLines: 2),
        ],
      ),
    );
  }

  Widget _buildCategoryProgress(String category, double progress) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progress, backgroundColor: AppColors.surfaceLight, color: AppColors.primary),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text('${(progress * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
        ],
      ),
    );
  }
}
