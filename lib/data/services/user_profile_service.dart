import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../../main.dart';

class UserProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final repo = ref.read(stepRepositoryProvider);
    return repo.userProfile;
  }

  Future<void> updateProfile(UserProfile profile) async {
    final repo = ref.read(stepRepositoryProvider);
    await repo.updateUserProfile(profile);
    state = profile;
  }
}

final userProfileProvider = NotifierProvider<UserProfileNotifier, UserProfile>(() => UserProfileNotifier());
