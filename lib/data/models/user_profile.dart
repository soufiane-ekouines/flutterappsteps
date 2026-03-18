import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int age;

  @HiveField(2)
  double weight; // in kg

  @HiveField(3)
  bool isOnboarded;

  UserProfile({
    this.name = '',
    this.age = 25,
    this.weight = 70.0,
    this.isOnboarded = false,
  });
}
