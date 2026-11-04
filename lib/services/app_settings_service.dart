import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_settings_service.g.dart';

class AppSettings {
  final bool autoPlayThaiOnReveal;
  final bool showPhoneticsInGames;
  final bool reverseCardDirection;
  final bool soundEffectsEnabled;
  final bool hapticsEnabled;

  final List<String> completedAdventureNodes;

  AppSettings({
    required this.autoPlayThaiOnReveal,
    required this.reverseCardDirection,
    required this.showPhoneticsInGames,
    required this.completedAdventureNodes,
    this.soundEffectsEnabled = true,
    this.hapticsEnabled = true,
  });

  AppSettings copyWith({
    bool? autoPlayThaiOnReveal,
    bool? reverseCardDirection,
    bool? showPhoneticsInGames,
    List<String>? completedAdventureNodes,
    bool? soundEffectsEnabled,
    bool? hapticsEnabled,
  }) {
    return AppSettings(
      autoPlayThaiOnReveal: autoPlayThaiOnReveal ?? this.autoPlayThaiOnReveal,
      reverseCardDirection: reverseCardDirection ?? this.reverseCardDirection,
      showPhoneticsInGames: showPhoneticsInGames ?? this.showPhoneticsInGames,
      completedAdventureNodes: completedAdventureNodes ?? this.completedAdventureNodes,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}

@Riverpod(keepAlive: true)
class AppSettingsState extends _$AppSettingsState {
  static const _autoPlayKey = 'auto_play_thai_on_reveal';
  static const _reverseCardDirectionKey = 'reverse_card_direction';
  static const _showPhoneticsKey = 'show_phonetics_in_games';
  static const _completedNodesKey = 'completed_adventure_nodes';
  static const _soundEffectsKey = 'sound_effects_enabled';
  static const _hapticsKey = 'haptics_enabled';

  @override
  FutureOr<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final autoPlay = prefs.getBool(_autoPlayKey) ?? true;
    final reverseCardDir = prefs.getBool(_reverseCardDirectionKey) ?? false;
    final showPhonetics = prefs.getBool(_showPhoneticsKey) ?? true;
    final completedNodes = prefs.getStringList(_completedNodesKey) ?? [];
    final soundEffects = prefs.getBool(_soundEffectsKey) ?? true;
    final haptics = prefs.getBool(_hapticsKey) ?? true;
    return AppSettings(
      autoPlayThaiOnReveal: autoPlay,
      reverseCardDirection: reverseCardDir,
      showPhoneticsInGames: showPhonetics,
      completedAdventureNodes: completedNodes,
      soundEffectsEnabled: soundEffects,
      hapticsEnabled: haptics,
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

  Future<void> setSoundEffectsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEffectsKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(soundEffectsEnabled: value));
    }
  }

  Future<void> setHapticsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(hapticsEnabled: value));
    }
  }

  Future<void> markAdventureNodeCompleted(int chapterId, int nodeIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final keyStr = 'chapter_${chapterId}_node_$nodeIndex';

    final currentState = state.value;
    if (currentState != null) {
      final updatedList = List<String>.from(currentState.completedAdventureNodes);
      if (!updatedList.contains(keyStr)) {
        updatedList.add(keyStr);
        await prefs.setStringList(_completedNodesKey, updatedList);
        state = AsyncData(currentState.copyWith(completedAdventureNodes: updatedList));
      }
    }
  }
}
