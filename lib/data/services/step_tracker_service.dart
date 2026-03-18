import 'dart:async';
import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedometer/pedometer.dart';
import '../repositories/step_repository.dart';
import '../../main.dart';

class StepTracker extends Notifier<int> {
  StreamSubscription<StepCount>? _subscription;
  int _dailyBaseSteps = 0;
  bool _initialized = false;

  @override
  int build() {
    final repo = ref.read(stepRepositoryProvider);
    final todayData = repo.getTodaySteps();
    
    // Initialize the stream subscription
    _initPedometer();
    
    // Set up auto-cleanup
    ref.onDispose(() => _subscription?.cancel());
    
    return todayData.stepCount;
  }

  void _initPedometer() {
    try {
      _subscription = Pedometer.stepCountStream.listen(
        _onStepCount,
        onError: (error) => log('Pedometer Error: $error'),
        cancelOnError: false,
      );
    } catch (e) {
      log('Pedometer not available on this platform: $e');
    }
  }

  void _onStepCount(StepCount event) {
    if (!_initialized) {
      _dailyBaseSteps = event.steps - state;
      _initialized = true;
      log("Pedometer Baseline: $_dailyBaseSteps");
    }

    final newCount = event.steps - _dailyBaseSteps;

    if (newCount >= 0) {
      state = newCount;
      final repo = ref.read(stepRepositoryProvider);
      repo.updateTodaySteps(state);
      repo.checkAchievements(state, repo.dailyGoal);
    } else {
      _dailyBaseSteps = event.steps;
      _initialized = true;
    }
  }

  void updateState(int newCount) {
    state = newCount;
    final repo = ref.read(stepRepositoryProvider);
    repo.updateTodaySteps(state);
    repo.checkAchievements(state, repo.dailyGoal);
  }
}

final trackerProvider = NotifierProvider<StepTracker, int>(() => StepTracker());
