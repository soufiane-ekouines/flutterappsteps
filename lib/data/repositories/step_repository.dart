import 'package:hive_flutter/hive_flutter.dart';
import '../models/daily_step_data.dart';
import '../models/user_profile.dart';
import '../models/achievement.dart';

class StepRepository {
  static const String _boxName = 'daily_steps';
  static const String _settingsBoxName = 'settings';
  static const String _profileBoxName = 'profile';
  
  late Box<DailyStepData> _stepsBox;
  late Box _settingsBox;
  late Box<UserProfile> _profileBox;
  late Box<Achievement> _achievementsBox;

  static const String _achievementsBoxName = 'achievements';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(DailyStepDataAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    Hive.registerAdapter(AchievementAdapter());
    
    _stepsBox = await Hive.openBox<DailyStepData>(_boxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
    _profileBox = await Hive.openBox<UserProfile>(_profileBoxName);
    
    // Set default goal if it doesn't exist
    if (_settingsBox.get('daily_goal') == null) {
      await _settingsBox.put('daily_goal', 10000);
    }

    // Initialize profile if it doesn't exist
    if (_profileBox.get('user') == null) {
      await _profileBox.put('user', UserProfile());
    }

    _achievementsBox = await Hive.openBox<Achievement>(_achievementsBoxName);
    await _initAchievements();
  }

  UserProfile get userProfile => _profileBox.get('user') ?? UserProfile();

  Future<void> updateUserProfile(UserProfile profile) async {
    await _profileBox.put('user', profile);
  }

  int get dailyGoal => _settingsBox.get('daily_goal', defaultValue: 10000);

  Future<void> setDailyGoal(int newGoal) async {
    await _settingsBox.put('daily_goal', newGoal);
  }

  // Get today's data or create if it doesn't exist
  DailyStepData getTodaySteps() {
    final today = DateTime.now();
    final id = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    
    var todayData = _stepsBox.get(id);
    
    if (todayData == null) {
      todayData = DailyStepData(
        date: today,
        goal: dailyGoal,
      );
      _stepsBox.put(id, todayData);
    }
    
    return todayData;
  }

  Future<void> updateTodaySteps(int steps) async {
    final todayData = getTodaySteps();
    todayData.stepCount = steps;
    todayData.goal = dailyGoal; // Ensure goal is always synced with settings
    
    if (todayData.stepCount >= todayData.goal) {
      todayData.goalReached = true;
    } else {
      todayData.goalReached = false;
    }
    
    await todayData.save();
  }

  // Get a list of the last [days] days
  List<DailyStepData> getHistory(int days) {
    final history = <DailyStepData>[];
    final today = DateTime.now();
    
    for (int i = 0; i < days; i++) {
      final targetDate = today.subtract(Duration(days: i));
      final id = "${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}";
      
      final data = _stepsBox.get(id);
      if (data != null) {
        history.add(data);
      } else {
        // Option to add empty data for graph
        history.add(DailyStepData(date: targetDate, goal: dailyGoal));
      }
    }
    
    return history;
  }

  int calculateCurrentStreak() {
    int streak = 0;
    final today = DateTime.now();
    
    for (int i = 0; i < 365; i++) {
      final targetDate = today.subtract(Duration(days: i));
      final id = "${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}";
      
      final data = _stepsBox.get(id);
      
      // If today is missed but not over yet, we just check yesterday
      if (i == 0 && (data == null || !data.goalReached)) {
        continue;
      }
      
      if (data != null && data.goalReached) {
        streak++;
      } else {
        break;
      }
    }
    
    // Update highest streak if current is greater
    int highestStreak = _settingsBox.get('highest_streak', defaultValue: 0);
    if (streak > highestStreak) {
      _settingsBox.put('highest_streak', streak);
    }
    
    return streak;
  }
  
  int get highestStreak => _settingsBox.get('highest_streak', defaultValue: 0);

  String get themeMode => _settingsBox.get('theme_mode', defaultValue: 'system');

  Future<void> setThemeMode(String mode) async {
    await _settingsBox.put('theme_mode', mode);
  }

  String get language => _settingsBox.get('language', defaultValue: 'en');

  Future<void> setLanguage(String lang) async {
    await _settingsBox.put('language', lang);
  }

  // --- Achievements ---

  List<Achievement> get achievements => _achievementsBox.values.toList();

  Future<void> _initAchievements() async {
    if (_achievementsBox.isEmpty) {
      final initialAchievements = [
        Achievement(id: 'first_steps', title: 'First Steps', description: 'Begin your journey with your first steps.', iconName: 'directions_walk'),
        Achievement(id: 'goal_getter', title: 'Goal Getter', description: 'Reach your daily goal for the first time.', iconName: 'emoji_events'),
        Achievement(id: 'hat_trick', title: 'Hat Trick', description: 'Maintain a 3-day goal streak.', iconName: 'local_fire_department'),
        Achievement(id: 'week_warrior', title: 'Week Warrior', description: 'Complete a 7-day goal streak.', iconName: 'military_tech'),
        Achievement(id: 'marathon', title: 'Marathoner', description: 'Walk over 42,195 steps in total.', iconName: 'timer'),
        Achievement(id: 'early_bird', title: 'Early Bird', description: 'Reach 1,000 steps before 8:00 AM.', iconName: 'wb_twilight'),
        Achievement(id: 'night_owl', title: 'Night Owl', description: 'Reach 2,000 steps after 10:00 PM.', iconName: 'dark_mode'),
      ];
      for (var a in initialAchievements) {
        await _achievementsBox.put(a.id, a);
      }
    }
  }

  Future<void> checkAchievements(int currentSteps, int todayGoal) async {
    final streak = calculateCurrentStreak();
    final totalSteps = _stepsBox.values.fold<int>(0, (sum, data) => sum + data.stepCount);
    final now = DateTime.now();

    // First Steps
    if (currentSteps > 0) await _unlock('first_steps');
    
    // Goal Getter
    if (currentSteps >= todayGoal) await _unlock('goal_getter');
    
    // Streaks
    if (streak >= 3) await _unlock('hat_trick');
    if (streak >= 7) await _unlock('week_warrior');
    
    // Total steps (Marathon)
    if (totalSteps >= 42195) await _unlock('marathon');
    
    // Hourly checks
    if (now.hour < 8 && currentSteps >= 1000) await _unlock('early_bird');
  }

  Future<void> _unlock(String id) async {
    final achievement = _achievementsBox.get(id);
    if (achievement != null && !achievement.isUnlocked) {
      achievement.isUnlocked = true;
      achievement.unlockDate = DateTime.now();
      await achievement.save();
    }
  }
}
