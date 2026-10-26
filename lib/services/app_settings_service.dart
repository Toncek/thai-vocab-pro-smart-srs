import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_settings_service.g.dart';

class AppSettings {
  final bool autoPlayThaiOnReveal;
  final bool showPhoneticsInGames;
  final bool reverseCardDirection;

  AppSettings({
    required this.autoPlayThaiOnReveal,
    required this.reverseCardDirection,
    required this.showPhoneticsInGames,
  });

  AppSettings copyWith({
    bool? autoPlayThaiOnReveal,
    bool? reverseCardDirection,
    bool? showPhoneticsInGames,
  }) {
    return AppSettings(
      autoPlayThaiOnReveal: autoPlayThaiOnReveal ?? this.autoPlayThaiOnReveal,
      reverseCardDirection: reverseCardDirection ?? this.reverseCardDirection,
      showPhoneticsInGames: showPhoneticsInGames ?? this.showPhoneticsInGames,
    );
  }
}

@Riverpod(keepAlive: true)
class AppSettingsState extends _$AppSettingsState {
  static const _autoPlayKey = 'auto_play_thai_on_reveal';
  static const _reverseCardDirectionKey = 'reverse_card_direction';
  static const _showPhoneticsKey = 'show_phonetics_in_games';

  @override
  FutureOr<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final autoPlay = prefs.getBool(_autoPlayKey) ?? false;
    final reverseCardDir = prefs.getBool(_reverseCardDirectionKey) ?? false;
    final showPhonetics = prefs.getBool(_showPhoneticsKey) ?? true;
    return AppSettings(
      autoPlayThaiOnReveal: autoPlay,
      reverseCardDirection: reverseCardDir,
      showPhoneticsInGames: showPhonetics,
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

  Future<void> setShowPhoneticsInGames(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showPhoneticsKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(showPhoneticsInGames: value));
    }
  }
}
