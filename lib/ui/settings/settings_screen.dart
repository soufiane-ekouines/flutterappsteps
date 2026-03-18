import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/user_profile_service.dart';
import '../../main.dart';
import '../../data/services/translation_service.dart';
import '../../data/services/language_service.dart';
import '../../data/services/step_tracker_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(stepRepositoryProvider);
    final currentGoal = ref.watch(dailyGoalProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('settings', lang)),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // Profile Section
          Text(
            AppTranslations.translate('profile', lang),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _ProfileTile(ref: ref),
          
          const Divider(height: 48),

          Text(
            AppTranslations.translate('daily_goal', lang),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _GoalCard(
            goal: 4000,
            currentGoal: currentGoal,
            onTap: () => ref.read(dailyGoalProvider.notifier).setGoal(4000),
            subtitle: 'Light Activity',
          ),
          const SizedBox(height: 12),
          _GoalCard(
            goal: 6000,
            currentGoal: currentGoal,
            onTap: () => ref.read(dailyGoalProvider.notifier).setGoal(6000),
            subtitle: 'Moderate Activity',
          ),
          const SizedBox(height: 12),
          _GoalCard(
            goal: 8000,
            currentGoal: currentGoal,
            onTap: () => ref.read(dailyGoalProvider.notifier).setGoal(8000),
            subtitle: 'Active',
          ),
          const SizedBox(height: 12),
          _GoalCard(
            goal: 10000,
            currentGoal: currentGoal,
            onTap: () => ref.read(dailyGoalProvider.notifier).setGoal(10000),
            subtitle: 'Highly Active',
          ),
          const SizedBox(height: 12),
          _GoalCard(
            goal: 12000,
            currentGoal: currentGoal,
            onTap: () => ref.read(dailyGoalProvider.notifier).setGoal(12000),
            subtitle: 'Athlete',
          ),
          const SizedBox(height: 12),
          _CustomGoalCard(
            currentGoal: currentGoal,
            lang: lang,
            ref: ref,
          ),

          const Divider(height: 48),

          Text(
            AppTranslations.translate('app_appearance', lang),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _ThemeTile(
            title: AppTranslations.translate('system', lang),
            icon: Icons.brightness_auto_rounded,
            isSelected: repo.themeMode == 'system',
            onTap: () {
              ref.read(themeProvider.notifier).setTheme(ThemeMode.system);
            },
          ),
          const SizedBox(height: 12),
          _ThemeTile(
            title: AppTranslations.translate('light', lang),
            icon: Icons.light_mode_rounded,
            isSelected: repo.themeMode == 'light',
            onTap: () {
              ref.read(themeProvider.notifier).setTheme(ThemeMode.light);
            },
          ),
          const SizedBox(height: 12),
          _ThemeTile(
            title: AppTranslations.translate('dark', lang),
            icon: Icons.dark_mode_rounded,
            isSelected: repo.themeMode == 'dark',
            onTap: () {
              ref.read(themeProvider.notifier).setTheme(ThemeMode.dark);
            },
          ),

          const Divider(height: 48),

          Text(
            'Developer Options',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
          ),
          const SizedBox(height: 16),
          _ThemeTile(
            title: 'Simulate +1000 Steps',
            icon: Icons.add_circle_outline_rounded,
            isSelected: false,
            onTap: () {
              final current = ref.read(trackerProvider);
              final tracker = ref.read(trackerProvider.notifier);
              // Since trackerProvider is a Notifier, we can manually update its state
              // We need to bypass the pedometer for simulation
              tracker.updateState(current + 1000);
            },
          ),

          const Divider(height: 48),

          Text(
            AppTranslations.translate('language', lang),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _LanguagePicker(ref: ref, currentLang: lang),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _CustomGoalCard extends StatelessWidget {
  const _CustomGoalCard({
    required this.currentGoal,
    required this.lang,
    required this.ref,
  });

  final int currentGoal;
  final String lang;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    // Check if current goal is NOT one of the standard ones
    final isCustom = ![4000, 6000, 8000, 10000, 12000].contains(currentGoal);

    return InkWell(
      onTap: () => _showCustomGoalDialog(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: isCustom
              ? Colors.blueAccent.withOpacity(0.1)
              : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCustom ? Colors.blueAccent : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            if (isCustom)
              const Icon(Icons.check_circle_rounded, color: Colors.blueAccent)
            else
              Icon(Icons.edit_outlined, color: Colors.grey.shade400),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCustom ? '$currentGoal steps' : AppTranslations.translate('custom_goal', lang),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isCustom ? Colors.blueAccent : null,
                      ),
                ),
                Text(
                  AppTranslations.translate('enter_goal', lang),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomGoalDialog(BuildContext context) {
    final controller = TextEditingController(text: currentGoal.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('custom_goal', lang)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'e.g. 5000',
            suffixText: 'steps',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppTranslations.translate('cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value != null && value > 0) {
                ref.read(dailyGoalProvider.notifier).setGoal(value);
              }
              Navigator.pop(context);
            },
            child: Text(AppTranslations.translate('save', lang)),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.currentGoal,
    required this.subtitle,
    required this.onTap,
  });

  final int goal;
  final int currentGoal;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = goal == currentGoal;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.blueAccent.withOpacity(0.1)
              : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.blueAccent : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: Colors.blueAccent)
            else
              Icon(Icons.circle_outlined, color: Colors.grey.shade400),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$goal steps',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.blueAccent : null,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  final WidgetRef ref;
  final String currentLang;

  const _LanguagePicker({required this.ref, required this.currentLang});

  @override
  Widget build(BuildContext context) {
    final languages = [
      {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
      {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
      {'code': 'ar', 'name': 'العربية', 'flag': '🇸🇦'},
      {'code': 'es', 'name': 'Español', 'flag': '🇪🇸'},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: languages.map((lang) {
        final isSelected = currentLang == lang['code'];
        return InkWell(
          onTap: () => ref.read(languageProvider.notifier).setLanguage(lang['code']!),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected 
                  ? Colors.blueAccent.withOpacity(0.1) 
                  : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.blueAccent : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(lang['flag']!, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  lang['name']!,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.blueAccent : null,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final WidgetRef ref;
  const _ProfileTile({required this.ref});

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProfileProvider);
    final lang = ref.watch(languageProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.blueAccent,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name.isNotEmpty ? user.name : 'Anonymous User',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '${user.age} ${AppTranslations.translate('years', lang)} • ${user.weight} kg',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, color: Colors.blueAccent),
            onPressed: () => _showEditDialog(context, ref, user, lang),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, dynamic user, String lang) {
    final nameController = TextEditingController(text: user.name);
    final ageController = TextEditingController(text: user.age.toString());
    final weightController = TextEditingController(text: user.weight.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('edit_profile', lang)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: AppTranslations.translate('name', lang)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ageController,
                decoration: InputDecoration(labelText: AppTranslations.translate('age', lang)),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: weightController,
                decoration: InputDecoration(labelText: AppTranslations.translate('weight', lang)),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppTranslations.translate('cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () {
              final newProfile = user;
              newProfile.name = nameController.text.trim();
              newProfile.age = int.tryParse(ageController.text) ?? user.age;
              newProfile.weight = double.tryParse(weightController.text) ?? user.weight;
              
              ref.read(userProfileProvider.notifier).updateProfile(newProfile);
              Navigator.pop(context);
            },
            child: Text(AppTranslations.translate('save', lang)),
          ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.blueAccent.withOpacity(0.1)
              : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blueAccent : Colors.grey,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.blueAccent : null,
                  ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: Colors.blueAccent),
          ],
        ),
      ),
    );
  }
}
