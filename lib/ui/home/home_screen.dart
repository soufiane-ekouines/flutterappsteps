import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/step_tracker_service.dart';
import '../../data/services/user_profile_service.dart';
import '../../main.dart';
import 'widgets/progress_ring.dart';
import '../../data/services/translation_service.dart';
import '../../data/services/language_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _getGreeting(String? name, String lang) {
    final hour = DateTime.now().hour;
    String key;
    if (hour < 12) {
      key = 'good_morning';
    } else if (hour < 17) {
      key = 'good_afternoon';
    } else {
      key = 'good_evening';
    }
    
    final greeting = AppTranslations.translate(key, lang);
    return name != null && name.isNotEmpty ? '$greeting, $name' : greeting;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSteps = ref.watch(trackerProvider);
    final repo = ref.read(stepRepositoryProvider);
    final adviceRepo = ref.read(adviceRepositoryProvider);
    final userProfile = ref.watch(userProfileProvider);
    final dailyGoal = ref.watch(dailyGoalProvider);
    final lang = ref.watch(languageProvider);

    final progress = (currentSteps / dailyGoal).clamp(0.0, 1.0);
    final remainingSteps = (dailyGoal - currentSteps) > 0 ? (dailyGoal - currentSteps) : 0;
    final streak = repo.calculateCurrentStreak();
    final advice = adviceRepo.getDailyAdvice();
    final isGoalReached = currentSteps >= dailyGoal;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header & Greeting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getGreeting(userProfile.name, lang),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                        Text(
                          isGoalReached 
                              ? AppTranslations.translate('goal_reached', lang) 
                              : AppTranslations.translate('keep_moving', lang),
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isGoalReached ? Colors.green : null,
                              ),
                        ),
                      ],
                    ),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: isGoalReached ? Colors.green : Colors.blueAccent,
                      child: Text(
                        userProfile.name.isNotEmpty ? userProfile.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 40),

                // Progress Ring and Main Counter
                Center(
                  child: SizedBox(
                    width: 280,
                    height: 280,
                    child: ProgressRing(
                      progress: progress,
                      activeColor: isGoalReached ? Colors.green : Colors.blueAccent,
                      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                      strokeWidth: 24,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isGoalReached ? Icons.stars_rounded : Icons.directions_walk_rounded,
                            size: 48,
                            color: isGoalReached ? Colors.green : Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentSteps.toString(),
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 64,
                                ),
                          ),
                          Text(
                            '/ ${dailyGoal} steps',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.grey,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Bottom Stats Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatCard(
                      context: context,
                      icon: Icons.flag_rounded,
                      title: AppTranslations.translate('remaining', lang),
                      value: '$remainingSteps',
                    ),
                    _StatCard(
                      context: context,
                      icon: Icons.local_fire_department_rounded,
                      title: AppTranslations.translate('streak', lang),
                      value: '$streak ${AppTranslations.translate('days', lang)}',
                      activeColor: Colors.deepOrangeAccent,
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Daily Advice Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blueAccent.withOpacity(0.1),
                        Colors.blueAccent.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.blueAccent.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.lightbulb_outline_rounded, color: Colors.blueAccent),
                          const SizedBox(width: 8),
                          Text(
                            AppTranslations.translate('daily_insight', lang),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Colors.blueAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        advice.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        advice.message,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.context,
    required this.icon,
    required this.title,
    required this.value,
    this.activeColor,
  });

  final BuildContext context;
  final IconData icon;
  final String title;
  final String value;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: activeColor ?? Theme.of(context).colorScheme.primary,
            size: 28,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }
}
