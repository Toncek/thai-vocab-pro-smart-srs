import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_settings_service.g.dart';

class AppSettings {
  final bool autoPlayThaiOnReveal;
  final bool reverseCardDirection;

  AppSettings({
    required this.autoPlayThaiOnReveal,
    required this.reverseCardDirection,
  });

  AppSettings copyWith({
    bool? autoPlayThaiOnReveal,
    bool? reverseCardDirection,
  }) {
    return AppSettings(
      autoPlayThaiOnReveal: autoPlayThaiOnReveal ?? this.autoPlayThaiOnReveal,
      reverseCardDirection: reverseCardDirection ?? this.reverseCardDirection,
    );
  }
}

@Riverpod(keepAlive: true)
class AppSettingsState extends _$AppSettingsState {
  static const _autoPlayKey = 'auto_play_thai_on_reveal';
  static const _reverseCardDirectionKey = 'reverse_card_direction';

  @override
  FutureOr<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final autoPlay = prefs.getBool(_autoPlayKey) ?? false;
    final reverseCardDir = prefs.getBool(_reverseCardDirectionKey) ?? false;
    return AppSettings(
      autoPlayThaiOnReveal: autoPlay,
      reverseCardDirection: reverseCardDir,
    );
  }

  Future<void> setAutoPlayThaiOnReveal(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoPlayKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(autoPlayThaiOnReveal: value));
    }
  }

  Future<void> setReverseCardDirection(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reverseCardDirectionKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(reverseCardDirection: value));
    }
  }
}
