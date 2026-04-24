# AGENTS.md

## Project Overview
* **Name**: Thajcina (Application ID: `com.thajcina`)
* **Author**: Anton Škapik (anton.skapik@gmail.com)
* **Goal**: An offline-first, mobile-first Flutter app for Czech/Slovak -> Thai vocabulary learning with spaced-repetition (SRS). Designed for expats and long-term travelers in Thailand.
* **Core Philosophy**: Practical chapter-based learning, mixed study mode, phonetic transcription (czph) is the primary answer element, Thai script is secondary. Unlimited study sessions per day.

## Core Rules & Best Practices
* Do not rewrite the project from scratch unless explicitly asked.
* Prefer small PRs and keep files modular.
* Run `flutter analyze` and tests (`flutter test`) before finishing. Note: In development environments, standard Flutter commands might timeout or report false-positive undefined symbols.
* Ensure Android buildability is preserved.
* Standard execution commands:
  * `flutter pub get` for dependencies
  * `dart run build_runner build --delete-conflicting-outputs` for Riverpod and Drift code generation
  * `flutter analyze` for static analysis/linting
  * `flutter test` to run test suites.

## Architecture & Stack
* **State Management**: Riverpod.
* **Local Database**: Drift (SQLite).
* **Storage**: `shared_preferences` for simple user settings (e.g., UI theme mode, language).
* **Localization**: Dynamically localized in Slovak ('sk') and Czech ('cs') using `AppTexts` (`lib/utils/language_helper.dart`), managed globally via `languageNotifierProvider` (Riverpod) and persisted in `SharedPreferences`. Flashcards prioritize `word.sk` (fallback `word.cz`) for Slovak, and `word.cz` for Czech.
* **Fonts**: `google_fonts` package. 'Inter' for the general theme, 'Sarabun' for Thai script components.
* **Text-to-Speech (TTS)**: `flutter_tts` package, globally accessible via `ttsServiceProvider`. Configured for Thai (`th-TH`) pronunciation with a slower rate (e.g., 0.4). `TtsService` supports dependency injection of `FlutterTts` for testing.

## UI & Layout Guidelines
* **Design Language**: 'Calm, adult' style that subtly integrates Thai cultural elements. Avoid overly childish aesthetics.
* **Mobile Ergonomics**: Heavily designed around fast, one-handed mobile use. Action buttons on study screens should be compacted (e.g., 2x2 grids) to avoid thumb-stretching.
* **RenderFlex Overflow Prevention**:
  * Prefer `Wrap` with `spacing` and `runSpacing` over `Row` with fixed `SizedBox` separators for multiple elements (chips, tags).
  * Wrap text in `Expanded` or `Flexible` inside `Row` widgets to prevent overflow on narrow screens.
  * For full-screen layouts with `Column` and `Spacer()`, wrap content in a `CustomScrollView` with `SliverFillRemaining(hasScrollBody: false)` to maintain centering while enabling scrolling.
* **Thai Script Rendering**: When rendering Thai text (especially with Sarabun), set `TextStyle` `height` to at least `1.8` to prevent upper vowels and tone marks from being clipped.
* **Theming**: Use the custom `ThemeExtension` named `AppStatusColors` (e.g., `context.statusColors.learned`) and core theme colors dynamically via `ThemeContextX` (`context.themePrimary`). Avoid hardcoded colors.
* **Magic Numbers**: Layout constants (like `EdgeInsets`) should be extracted into named constants (e.g., `_cardPadding` in `FlashcardWidget`).
* **Navigation Flows**: End-of-session flows (e.g., summary views) should use `Navigator.pushReplacement` for full-screen views rather than overlaid dialogs with multiple pop stack operations. To ensure real-time updates after async navigation, use `PopScope` to return a boolean flag and explicitly invalidate Riverpod providers (`homeChaptersProvider`, `selectedChaptersStatsProvider`).
* **Components**: `WordBottomSheet` (`lib/ui/widgets/word_bottom_sheet.dart`) is used as a reusable flashcard-like modal for individual words.

## Database & Spaced Repetition (SRS)
* **Drift Operations**:
  * When using Drift's `like` operator on text columns (e.g., `w.cz.like(...)`), fully import `package:drift/drift.dart` (often `import 'package:drift/drift.dart' hide Column;`) to prevent conflicts with Flutter's UI `Column`.
  * Use Drift's `batch` API for multiple database updates/upserts or bulk join queries to avoid N+1 bottlenecks.
  * `_loadChapterStats` in `VocabRepository` uses a single bulk fetch with a `leftOuterJoin` between `words` and `cardProgress` to calculate stats in-memory.
* **CardProgress**: Primary key is `wordId`.
* **Data Reload**: Vocabulary data auto-reload on app updates is managed by `kDataVersion` (`lib/main.dart`) vs `data_version` in `SharedPreferences`. Database upserts must use `insertOnConflictUpdate` to explicitly protect and preserve `CardProgress` history.
* **SRS Logic**:
  * Uses an SM-2 style algorithm. Discrete quality ratings: 0 to 4. UI labels: Znovu (0), Náročné (2), OK (3), and Ľahké (4).
  * 'New' cards are strictly identified by `lastRating == null` (not `repetitions == 0`).
  * Same-day reviews (e.g., lapsed cards/Znovu) set `newInterval = 0` and increment `nextReviewDate` by minutes (not days) for the short-term queue.

## JSON & Data Parsing
* **Asset Loading**: Main dictionary data loaded from `assets/chapters/*.json` using `AssetManifest.loadFromAssetBundle(rootBundle)` from `package:flutter/services.dart` (not directly as a string).
* **Parsing Safety**: Custom chapter imports use explicit type checks (e.g., `is Map<String, dynamic>`) and `try-catch` before casting. `isolateJsonDecode` uses `compute` for performance. Auto-generates word IDs if missing. Supports legacy (`id`, `name`) and updated formats (`chapter_id`, `title_sk`/`title_cz`). Skips malformed items.
* **Security Test Suite**: `test/security_json_test.dart` ensures robustness against malformed input.

## Security Coding Standards
* Never expose raw exception details (`e.toString()`) to the UI. Use generic, localized error messages.
* Use explicit type checks before casting data parsing results.
* Avoid logging stack traces via `debugPrint` in production to prevent information leakage.
