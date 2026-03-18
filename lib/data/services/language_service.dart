import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../main.dart';

class LanguageNotifier extends Notifier<String> {
  @override
  String build() {
    final repo = ref.read(stepRepositoryProvider);
    return repo.language;
  }

  Future<void> setLanguage(String lang) async {
    final repo = ref.read(stepRepositoryProvider);
    await repo.setLanguage(lang);
    state = lang;
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, String>(() {
  return LanguageNotifier();
});
