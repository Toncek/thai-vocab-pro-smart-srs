import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists selected chapter IDs in SharedPreferences.
class ChapterSelectionService {
  static const _key = 'selected_chapter_ids';

  /// Returns the saved list of selected chapter IDs.
  Future<List<int>> getSelectedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key) ?? [];
    return stored.map((s) => int.tryParse(s)).whereType<int>().toList();
  }

  /// Saves the list of selected chapter IDs.
  Future<void> saveSelectedIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.map((id) => id.toString()).toList());
  }
}

/// Reactive state notifier for chapter selection, backed by SharedPreferences.
class SelectedChaptersNotifier extends StateNotifier<List<int>> {
  SelectedChaptersNotifier(this._service) : super([]);

  final ChapterSelectionService _service;

  /// Loads persisted selection.
  Future<void> load() async {
    state = await _service.getSelectedIds();
  }

  /// Toggles a chapter's selection state.
  Future<void> toggle(int chapterId) async {
    if (state.contains(chapterId)) {
      state = state.where((id) => id != chapterId).toList();
    } else {
      state = [...state, chapterId];
    }
    await _service.saveSelectedIds(state);
  }

  /// Selects all given chapter IDs.
  Future<void> selectAll(List<int> allIds) async {
    state = List.from(allIds);
    await _service.saveSelectedIds(state);
  }

  /// Deselects all chapters.
  Future<void> deselectAll() async {
    state = [];
    await _service.saveSelectedIds(state);
  }

  /// Whether a chapter is currently selected.
  bool isSelected(int chapterId) => state.contains(chapterId);
}

/// Provides the ChapterSelectionService singleton.
final chapterSelectionServiceProvider = Provider<ChapterSelectionService>((ref) {
  return ChapterSelectionService();
});

/// Provides reactive chapter selection state.
final selectedChapterIdsProvider =
    StateNotifierProvider<SelectedChaptersNotifier, List<int>>((ref) {
  final service = ref.watch(chapterSelectionServiceProvider);
  final notifier = SelectedChaptersNotifier(service);
  // Load persisted state on creation
  notifier.load();
  return notifier;
});
