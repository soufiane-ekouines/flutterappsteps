import 'package:hive/hive.dart';

part 'daily_step_data.g.dart';

@HiveType(typeId: 0)
class DailyStepData extends HiveObject {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  int stepCount;

  @HiveField(2)
  int goal;

  @HiveField(3)
  bool goalReached;

  DailyStepData({
    required this.date,
    this.stepCount = 0,
    required this.goal,
    this.goalReached = false,
  });

  // Helper method to get an ID based on date (e.g., "2023-10-24")
  String get id => "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
}
