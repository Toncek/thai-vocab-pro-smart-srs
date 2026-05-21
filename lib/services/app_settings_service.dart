import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_settings_service.g.dart';

class AppSettings {
  final bool autoPlayThaiOnReveal;

  AppSettings({required this.autoPlayThaiOnReveal});

  AppSettings copyWith({bool? autoPlayThaiOnReveal}) {
    return AppSettings(
      autoPlayThaiOnReveal: autoPlayThaiOnReveal ?? this.autoPlayThaiOnReveal,
    );
  }
}

@Riverpod(keepAlive: true)
class AppSettingsState extends _$AppSettingsState {
  static const _autoPlayKey = 'auto_play_thai_on_reveal';

  @override
  FutureOr<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final autoPlay = prefs.getBool(_autoPlayKey) ?? false;
    return AppSettings(autoPlayThaiOnReveal: autoPlay);
  }

  Future<void> setAutoPlayThaiOnReveal(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoPlayKey, value);
    state = AsyncData(AppSettings(autoPlayThaiOnReveal: value));
  }
}
