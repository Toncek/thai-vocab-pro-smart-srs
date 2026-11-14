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
  final bool writingGamesEnabled;

  final List<String> completedAdventureNodes;

  AppSettings({
    required this.autoPlayThaiOnReveal,
    required this.reverseCardDirection,
    required this.showPhoneticsInGames,
    required this.completedAdventureNodes,
    this.soundEffectsEnabled = true,
    this.hapticsEnabled = true,
    this.writingGamesEnabled = true,
  });

  AppSettings copyWith({
    bool? autoPlayThaiOnReveal,
    bool? reverseCardDirection,
    bool? showPhoneticsInGames,
    List<String>? completedAdventureNodes,
    bool? soundEffectsEnabled,
    bool? hapticsEnabled,
    bool? writingGamesEnabled,
  }) {
    return AppSettings(
      autoPlayThaiOnReveal: autoPlayThaiOnReveal ?? this.autoPlayThaiOnReveal,
      reverseCardDirection: reverseCardDirection ?? this.reverseCardDirection,
      showPhoneticsInGames: showPhoneticsInGames ?? this.showPhoneticsInGames,
      completedAdventureNodes:
          completedAdventureNodes ?? this.completedAdventureNodes,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      writingGamesEnabled: writingGamesEnabled ?? this.writingGamesEnabled,
    );
  }
}

@Riverpod(keepAlive: true)
class AppSettingsState extends _$AppSettingsState {
  static const String autoPlayKey = 'auto_play_thai_on_reveal';
  static const String reverseCardDirectionKey = 'reverse_card_direction';
  static const String showPhoneticsKey = 'show_phonetics_in_games';
  static const String completedNodesKey = 'completed_adventure_nodes';
  static const String soundEffectsKey = 'sound_effects_enabled';
  static const String hapticsKey = 'haptics_enabled';
  static const String writingGamesKey = 'writing_games_enabled';

  @override
  FutureOr<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final autoPlay = prefs.getBool(autoPlayKey) ?? true;
    final reverseCardDir = prefs.getBool(reverseCardDirectionKey) ?? false;
    final showPhonetics = prefs.getBool(showPhoneticsKey) ?? true;
    final completedNodes = prefs.getStringList(completedNodesKey) ?? [];
    final soundEffects = prefs.getBool(soundEffectsKey) ?? true;
    final haptics = prefs.getBool(hapticsKey) ?? true;
    final writingGames = prefs.getBool(writingGamesKey) ?? true;
    return AppSettings(
      autoPlayThaiOnReveal: autoPlay,
      reverseCardDirection: reverseCardDir,
      showPhoneticsInGames: showPhonetics,
      completedAdventureNodes: completedNodes,
      soundEffectsEnabled: soundEffects,
      hapticsEnabled: haptics,
      writingGamesEnabled: writingGames,
    );
  }

  Future<void> setAutoPlayThaiOnReveal(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(autoPlayKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(autoPlayThaiOnReveal: value));
    }
  }

  Future<void> setReverseCardDirection(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(reverseCardDirectionKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(reverseCardDirection: value));
    }
  }

  Future<void> setShowPhoneticsInGames(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(showPhoneticsKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(showPhoneticsInGames: value));
    }
  }

  Future<void> setSoundEffectsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(soundEffectsKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(soundEffectsEnabled: value));
    }
  }

  Future<void> setHapticsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(hapticsKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(hapticsEnabled: value));
    }
  }

  Future<void> setWritingGamesEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(writingGamesKey, value);
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(currentState.copyWith(writingGamesEnabled: value));
    }
  }

  Future<void> markAdventureNodeCompleted(int chapterId, int nodeIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final keyStr = 'chapter_${chapterId}_node_$nodeIndex';

    final currentState = state.value;
    if (currentState != null) {
      final updatedList =
          List<String>.from(currentState.completedAdventureNodes);
      if (!updatedList.contains(keyStr)) {
        updatedList.add(keyStr);
        await prefs.setStringList(completedNodesKey, updatedList);
        state = AsyncData(
            currentState.copyWith(completedAdventureNodes: updatedList));
      }
    }
  }
}
