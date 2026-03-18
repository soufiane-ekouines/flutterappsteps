import 'dart:math';

class DailyAdvice {
  final String title;
  final String message;

  DailyAdvice({required this.title, required this.message});
}

class AdviceRepository {
  final List<DailyAdvice> _advices = [
    DailyAdvice(
      title: 'Small Steps, Big Results',
      message: 'Walking just 30 minutes a day can significantly improve your cardiovascular health.',
    ),
    DailyAdvice(
      title: 'Stay Hydrated',
      message: 'Remember to drink water before, during, and after your walks to stay energized.',
    ),
    DailyAdvice(
      title: 'Posture Matters',
      message: 'Keep your head up and shoulders relaxed for a more efficient and comfortable walk.',
    ),
    DailyAdvice(
      title: 'Explore New Paths',
      message: 'Taking different routes can keep your walking routine exciting and mentally stimulating.',
    ),
    DailyAdvice(
      title: 'Power of Consistency',
      message: 'Even a short walk is better than no walk. Keep the streak alive!',
    ),
    DailyAdvice(
      title: 'Mindful Walking',
      message: 'Try to focus on your breath and the sensation of your feet hitting the ground.',
    ),
    DailyAdvice(
      title: 'Rest is Key',
      message: 'Listen to your body. Recovery is just as important as the activity itself.',
    ),
  ];

  DailyAdvice getDailyAdvice() {
    // Return an advice based on the day of the year or random
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return _advices[dayOfYear % _advices.length];
  }
}
