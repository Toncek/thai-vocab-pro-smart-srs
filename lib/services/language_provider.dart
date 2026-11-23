import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'language_provider.g.dart';

@riverpod
class LanguageNotifier extends _$LanguageNotifier {
  static const _langPrefKey = 'language_preference';

  @override
  String build() {
    _loadLanguage();
    return 'sk'; // Default value before loading
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted) return;
    var lang = prefs.getString(_langPrefKey);
    if (lang == 'cz') lang = 'cs';
    if (lang != null &&
        (lang == 'sk' ||
            lang == 'cs' ||
            lang == 'en' ||
            lang == 'enph' ||
            lang == 'th')) {
      state = lang;
    }
  }

  Future<void> setLanguage(String lang) async {
    if (lang == 'cz') lang = 'cs';
    if (lang != 'sk' &&
        lang != 'cs' &&
        lang != 'en' &&
        lang != 'enph' &&
        lang != 'th') {
      return;
    }
    state = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langPrefKey, lang);
  }
}
