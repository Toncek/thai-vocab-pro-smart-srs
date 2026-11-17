import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists selected chapter IDs in SharedPreferences.
class ChapterSelectionService {
  static const _key = 'selected_chapter_ids';
  static const List<int> defaultSelectedIds = [1, 2];

  /// Returns the saved list of selected chapter IDs.
  Future<List<int>> getSelectedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key);
    if (stored == null) {
      return List<int>.from(defaultSelectedIds);
    }
    return stored.map((s) => int.tryParse(s)).whereType<int>().toList();
  }

  /// Saves the list of selected chapter IDs.
  Future<void> saveSelectedIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.map((id) => id.toString()).toList());
  }
}

/// Reactive state notifier for chapter selection, backed by SharedPreferences.
class SelectedChaptersNotifier extends Notifier<List<int>> {
  @override
  List<int> build() {
    Future.microtask(() => load());
    return List<int>.from(ChapterSelectionService.defaultSelectedIds);
  }

  /// Loads persisted selection.
  Future<void> load() async {
    final service = ref.read(chapterSelectionServiceProvider);
    state = await service.getSelectedIds();
  }

  /// Toggles a chapter's selection state.
  Future<void> toggle(int chapterId) async {
    if (state.contains(chapterId)) {
      state = state.where((id) => id != chapterId).toList();
    } else {
      state = [...state, chapterId];
    }
    await ref.read(chapterSelectionServiceProvider).saveSelectedIds(state);
  }

  /// Selects all given chapter IDs.
  Future<void> selectAll(List<int> allIds) async {
    state = List.from(allIds);
    await ref.read(chapterSelectionServiceProvider).saveSelectedIds(state);
  }

  /// Deselects all chapters.
  Future<void> deselectAll() async {
    state = [];
    await ref.read(chapterSelectionServiceProvider).saveSelectedIds(state);
  }

  /// Whether a chapter is currently selected.
  bool isSelected(int chapterId) => state.contains(chapterId);
}

/// Provides the ChapterSelectionService singleton.
final chapterSelectionServiceProvider =
    Provider<ChapterSelectionService>((ref) {
  return ChapterSelectionService();
});

/// Provides reactive chapter selection state.
final selectedChapterIdsProvider =
    NotifierProvider<SelectedChaptersNotifier, List<int>>(
        SelectedChaptersNotifier.new);
