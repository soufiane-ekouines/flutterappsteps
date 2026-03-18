import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../main.dart';
import '../../data/services/translation_service.dart';
import '../../data/services/language_service.dart';
import '../../data/services/step_tracker_service.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(stepRepositoryProvider);
    // Get last 7 days of history, reversed so oldest is first for chart
    final history = repo.getHistory(7).reversed.toList();

    final totalSteps = history.fold<int>(0, (sum, data) => sum + data.stepCount);
    final maxSteps = history.fold<int>(0, (max, d) => d.stepCount > max ? d.stepCount : max);
    final averageSteps = history.isEmpty ? 0 : (totalSteps / history.length).round();
    final goalsMet = history.where((data) => data.goalReached).length;
    final currentSteps = ref.watch(trackerProvider); // Watch to trigger rebuilds
    
    final lang = ref.watch(languageProvider);
    final chartMaxY = (maxSteps > repo.dailyGoal ? maxSteps : repo.dailyGoal) * 1.2;


    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('insights', lang)),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Weekly Summary Cards
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: AppTranslations.translate('avg_steps', lang),
                    value: averageSteps.toString(),
                    icon: Icons.analytics_outlined,
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SummaryCard(
                    title: AppTranslations.translate('goals_met', lang),
                    value: '$goalsMet/7',
                    icon: Icons.check_circle_outline_rounded,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            Text(
              AppTranslations.translate('activity_trends', lang),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              AppTranslations.translate('last_7_days', lang),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            
            const SizedBox(height: 24),
            
            // Chart Container
            Container(
              height: 250,
              padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(24),
              ),
              child: totalSteps == 0 
                ? Center(
                    child: Text(
                      AppTranslations.translate('keep_moving', lang),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                : BarChart(
                    BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: chartMaxY.toDouble(), 
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipPadding: const EdgeInsets.all(8),
                      tooltipMargin: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                         return BarTooltipItem(
                          '${rod.toY.round()}',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final intIndex = value.toInt();
                          if (intIndex < 0 || intIndex >= history.length) {
                            return const SizedBox.shrink();
                          }
                          final date = history[intIndex].date;
                          final isToday = DateFormat('yyyy-MM-dd').format(date) == 
                                         DateFormat('yyyy-MM-dd').format(DateTime.now());

                          return Padding(
                            padding: const EdgeInsets.only(top: 12.0),
                            child: Text(
                              isToday ? AppTranslations.translate('today', lang) : DateFormat('E', lang).format(date),
                              style: TextStyle(
                                color: isToday ? Colors.blueAccent : Colors.grey,
                                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                fontSize: 11,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: history.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;
                    final isMet = data.goalReached;

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: data.stepCount.toDouble(),
                          color: isMet ? Colors.green : Colors.blueAccent,
                          width: 14,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: data.goal.toDouble(),
                            color: Theme.of(context).colorScheme.surfaceVariant,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            
            const SizedBox(height: 32),

            // Streak Section
            _InsightItem(
              icon: Icons.star_rounded,
              iconColor: Colors.orangeAccent,
              title: AppTranslations.translate('best_streak', lang),
              value: '${repo.highestStreak} ${AppTranslations.translate('days', lang)}',
              subtitle: 'Keep it going to break your record!',
            ),
            
            const SizedBox(height: 16),
            
            _InsightItem(
              icon: Icons.directions_run_rounded,
              iconColor: Colors.purpleAccent,
              title: AppTranslations.translate('total_steps', lang),
              value: NumberFormat('#,###', lang).format(totalSteps),
              subtitle: 'That\'s about ${(totalSteps * 0.0008).toStringAsFixed(1)} km walked!',
            ),
             const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
        ],
      ),
    );
  }
}

class _InsightItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;

  const _InsightItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
