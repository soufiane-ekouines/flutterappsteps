import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/repositories/step_repository.dart';
import 'data/repositories/advice_repository.dart';
import 'data/models/user_profile.dart';
import 'ui/main_navigation/main_navigation_screen.dart';
import 'ui/permissions/permission_screen.dart';
import 'ui/onboarding/onboarding_screen.dart';
import 'data/services/user_profile_service.dart';
import 'data/services/language_service.dart';
import 'package:intl/date_symbol_data_local.dart';

// Access to our global repositories
final stepRepositoryProvider = Provider<StepRepository>((ref) {
  throw UnimplementedError();
});

final adviceRepositoryProvider = Provider<AdviceRepository>((ref) {
  return AdviceRepository();
});

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final repo = ref.read(stepRepositoryProvider);
    final mode = repo.themeMode;
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    final repo = ref.read(stepRepositoryProvider);
    String modeString;
    switch (mode) {
      case ThemeMode.light:
        modeString = 'light';
        break;
      case ThemeMode.dark:
        modeString = 'dark';
        break;
      default:
        modeString = 'system';
    }
    await repo.setThemeMode(modeString);
    state = mode;
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() => ThemeNotifier());

class GoalNotifier extends Notifier<int> {
  @override
  int build() {
    final repo = ref.read(stepRepositoryProvider);
    return repo.dailyGoal;
  }

  Future<void> setGoal(int newGoal) async {
    final repo = ref.read(stepRepositoryProvider);
    await repo.setDailyGoal(newGoal);
    state = newGoal;
  }
}

final dailyGoalProvider = NotifierProvider<GoalNotifier, int>(() => GoalNotifier());

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await initializeDateFormatting('en', null);
  await initializeDateFormatting('fr', null);
  await initializeDateFormatting('ar', null);
  await initializeDateFormatting('es', null);

  // Initialize our local storage repository
  final stepRepository = StepRepository();
  await stepRepository.init();

  runApp(
    ProviderScope(
      overrides: [
        stepRepositoryProvider.overrideWithValue(stepRepository),
      ],
      child: const StepCounterApp(),
    ),
  );
}

class StepCounterApp extends ConsumerWidget {
  const StepCounterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final language = ref.watch(languageProvider);
    final isRTL = language == 'ar';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Minimalist Step Counter',
      locale: Locale(language),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: themeMode,
      builder: (context, child) {
        return Directionality(
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: Consumer(
        builder: (context, ref, child) {
          final userProfile = ref.watch(userProfileProvider);
          
          return PermissionScreen(
            child: userProfile.isOnboarded 
                ? const MainNavigationScreen() 
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
