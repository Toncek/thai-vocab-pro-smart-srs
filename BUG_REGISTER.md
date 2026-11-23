# BUG_REGISTER.md — Thajčina Unified Defect Register

> **Document Version:** 2.0  
> **Status:** Active (Single Authoritative Defect Register)  
> **Owner:** QA & Engineering Leads  
> **Last Audited:** 2026-11-23 (all `33 / 33` tracked defects verified fixed; verified against live `flutter analyze` and `flutter test --no-pub`)  
> **Related Docs:** [AUDIT_REPORT.md](AUDIT_REPORT.md) · [UI_UX_AUDIT.md](UI_UX_AUDIT.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## Priority & Status Legend

- **Priorities:** `P0` = Critical functionality/content/release blocker · `P1` = Major defect/persistence/accessibility issue · `P2` = Important quality/UX/consistency issue · `P3` = Minor polish/low impact
- **Statuses:** `OPEN` (verified present in code/assets) · `PARTIAL` (partially mitigated, remainder open) · `INVESTIGATE` (cannot verify without device release APK) · `FIXED` (verified resolved in current codebase)

---

## 1. Active Bugs (`0` Remaining)

### Defect Status Summary (`33` Total Tracked)

| Priority | Active (`OPEN` / `PARTIAL`) | Closed (`FIXED`) | Total |
|---|---|---|---|
| **P0** | 0 | 3 | 3 |
| **P1** | 0 | 8 | 8 |
| **P2** | 0 | 10 | 10 |
| **P3** | 0 | 2 | 2 |
| **Baseline Closed (`BUG-024..033`)** | 0 | 10 | 10 |
| **Total** | **0** | **33** | **33** |

### Active Defect Table

*None — all `33 / 33` tracked defects are verified `FIXED` as of `2026-11-23`.*

> *Note on Product Feature Gaps from Audit A:* Legacy Audit A `BUG-022` (no illustrated vocabulary reference) and `BUG-023` (speaking/pronunciation practice hidden from primary UX) are tracked as exploratory product roadmap tasks (`TASK-025`, `TASK-026`) rather than code defects.

---

## 2. Verified Fixed Bugs (Closed)

These findings have been verified fixed directly in source code (`2026-11-23`) and on-device via ADB (`SM-S901B`), and should not be re-filed unless a regression occurs:

| ID | Former ID(s) | Fixed Defect | Verified Code Evidence |
|---|---|---|---|
| **BUG-001** | Audit A `BUG-004` | 319 of 320 story scenes in `assets/story_curriculum.json` lack narrative content | All `320 / 320` scenes (`80 chapters × 4 nodes`) populated with chapter-grounded Thai dialogue, translations, phonetics, choices, and `80` artifacts in `assets/story_curriculum.json`; `populatedSceneCount == 320` / `emptySceneCount == 0` verified in `test/story_domain_test.dart` and Node 2 prioritization in `lib/ui/view_models/game_lesson_view_model.dart` (`TASK-009`) |
| **BUG-002** | Audit A `BUG-006` | Lesson screen renders blank `SizedBox.shrink()` fallback on unmapped/null branch | `lib/ui/screens/game_lesson_screen.dart:368-391` renders `AppTexts.unsupportedLessonStep` recoverable UI with continue button instead of blank `SizedBox.shrink()`; verified in `test/ui/lesson_recovery_theme_test.dart` |
| **BUG-003** | Audit B `BUG-004` | Release APK parity for Adventure Map & Alphabet Studio tabs unverified on device | Verified on physical device Samsung Galaxy S22 (`SM-S901B` at `192.168.1.102:36779`) via ADB using `flutter build apk --release`; verified non-debuggable `flags`, clean rendering across all tabs, and zero logcat exceptions (`TASK-027`) |
| **BUG-004** | Audit A `BUG-005` | Incomplete `AppTheme.darkTheme` (`displayMedium` omitted) breaks tone-game readability | `lib/ui/theme/app_theme.dart:319-360` uses `ThemeData.dark().textTheme` and defines `displayMedium`, `displaySmall`, `headlineMedium`, `titleMedium`, `bodySmall`, etc.; verified in `test/ui/lesson_recovery_theme_test.dart` |
| **BUG-005** | Audit A `BUG-007` | Sentence SRS (`SentenceProgress`) does not govern `SentenceQuestion` selection | `lib/ui/view_models/game_lesson_view_model.dart` prioritizes due `SentenceProgress`, then new sentences, excluding hidden entries; verified in `test/view_models/game_lesson_view_model_test.dart` |
| **BUG-006** | Audit A `BUG-008` | `MultiTurnDialogueRunner` commits `storyService.completeNode()` directly | `lib/ui/widgets/games/multi_turn_dialogue_runner.dart:111` delegates completion via `onAnswer(true)`; node completion committed atomically in `GameLessonViewModel.submitAnswer`; verified in `test/story_encounter_ui_test.dart` |
| **BUG-007** | Audit A `BUG-017` | Swallowed errors & missing `validate()` in `StoryContentRepository` | `lib/data/repositories/story_content_repository.dart` tracks `loadError`/`validationErrors` and runs `validate()` in `_populate()`; verified in `test/story_domain_test.dart` |
| **BUG-008** | Audit A `BUG-018` | Silent catch blocks in `CloudBackupService` | `lib/services/cloud_backup_service.dart` returns `BackupRestoreReport` tracking `restoredCount`, `skippedCount`, and `warnings` across restore loops; verified in `test/services/cloud_backup_service_test.dart` |
| **BUG-009** | Audit B `BUG-006` | `SyllableLegoGame` steps only `syllables.first` (no `1/N` multi-syllable stepper) | `lib/ui/widgets/games/syllable_lego_game.dart` adds `_currentSyllableIndex` stepper advancing `1/N` -> `N/N`, semantic theme tokens, and scroll-safe layout; verified in `test/ui/games_and_tracing_test.dart` |
| **BUG-010** | Audit B `BUG-013` | Hardcoded Low-Class amber (`2.70:1`) & light-surface collisions | `lib/ui/theme/app_theme.dart:47-195` adds `ThaiLinguisticColors` (`thaiLight`/`thaiDark` with WCAG-AA `#B45309`/`#FBBF24`, `correctBg`/`wrongBg`); migrated `word_intro_card.dart`, `syllable_xray_widget.dart`, `multi_turn_dialogue_runner.dart`, `game_lesson_screen.dart`; verified in `test/ui/lesson_recovery_theme_test.dart` |
| **BUG-011** | Audit A `BUG-014`, Audit B `BUG-014` | 33 Private-Use Area glyphs (`U+F706`, etc.) & upstream phonetic warning edge cases | Normalized to `0` PUA glyphs across all 80 chapter files and `assets/story_curriculum.json`; `docs/PUA_GLYPH_REPORT.json` records `total: 0`; gated in `test/curriculum_content_validator_test.dart` (`TASK-017`) |
| **BUG-012** | Audit A `BUG-009` | Adventure Map locked-node feedback uses global `ScaffoldMessenger.showSnackBar` | `lib/ui/screens/tabs/adventure_map_tab.dart` replaced global snackbars with scoped dismissible `_lockedNodeBannerMessage` banner; verified in `test/widget_test.dart` |
| **BUG-013** | Audit A `BUG-010` | `ToneStudioScreen` `TabBar` lacks `isScrollable: true` and clips on narrow screens | `lib/ui/screens/tone_studio_screen.dart` sets `isScrollable: true` and `tabAlignment: TabAlignment.start`; verified in `test/ui/tone_studio_localization_test.dart` |
| **BUG-014** | Audit A `BUG-011`, Audit B `BUG-010` | Remaining hardcoded strings across Map, Tone Studio, Dialogue, About & Alphabet Studio | Migrated all remaining hardcoded Slovak strings in `lib/ui/screens/tabs/alphabet_studio_tab.dart` (chips, examples, sheets) and `lib/utils/language_helper.dart` to `AppTexts` (`sk`/`cz`/`en`); verified in `test/ui/alphabet_studio_tab_test.dart` and `test/ui/tone_studio_localization_test.dart` |
| **BUG-015** | Audit A `BUG-012` | Chapter 23 contains only 2 vocabulary words, weakening 4-node batching & distractors | `assets/chapters/chapter_23.json` expanded to `10` vocabulary words (`w_23_0..w_23_9`), bringing total corpus vocabulary to `1560`; verified in `test/curriculum_content_validator_test.dart` (`TASK-016`) |
| **BUG-016** | Audit A `BUG-013` | Seven chapters share identical generic sentence sets | Chapters 11, 12, and 17–21 sentences deduplicated with domain-specific Thai sentences; sentence-set uniqueness gated in `test/curriculum_content_validator_test.dart` (`TASK-016`) |
| **BUG-017** | Audit A `BUG-015` | Story biome metadata references missing backdrop image paths | `assets/story_curriculum.json` biomes specify `renderMode: "procedural"` with empty `backgroundAsset`, validated against `WorldSceneryPainter.supportedBiomeIds` in `lib/data/repositories/story_content_repository.dart`; verified in `test/adventure_map_acts_test.dart` |
| **BUG-018** | Audit A `BUG-016` | Raw exception strings (`Error: $err` / `err.toString()`) shown in lesson & study error UI | `lib/ui/screens/game_lesson_screen.dart` and `lib/ui/screens/smart_study_screen.dart` render localized `AppTexts.lessonLoadError` / `studyLoadError` with Retry/Back controls; verified in `test/ui/lesson_recovery_theme_test.dart` |
| **BUG-019** | Audit A `BUG-019`, Audit B `BUG-011` | Duplicate `FlashcardWidget` & parallel `lib/widgets/` tree | Unified `FlashcardWidget` in `lib/ui/widgets/flashcard_widget.dart`, consolidated all remaining `lib/widgets/` files into `lib/ui/widgets/` and `lib/ui/widgets/drills/`, removed `lib/widgets/`, and removed dormant `PaywallScreen` hooks (`TASK-019`, `TASK-020`) |
| **BUG-020** | Audit B `BUG-009` | `CharacterTracingWidget` heuristic start points & missing per-glyph stroke paths | `lib/data/models/thai_stroke_guide.dart` (`ThaiStrokeGuides`) provides curated waypoint paths for all 44 consonants, vowels, diacritics, and tone marks; `lib/ui/widgets/games/character_tracing_widget.dart` renders numbered starts, dashed paths, arrows, and Alphabet Studio modal consolidates header/actions (`lib/ui/screens/tabs/alphabet_studio_tab.dart`); verified in `test/ui/games_and_tracing_test.dart` & `test/ui/alphabet_studio_tab_test.dart` |
| **BUG-021** | Audit B `BUG-015` | Remaining service unit wrappers (`SoundEffectsService`, `GoogleAuthService`) & gesture-lock regression | Added `SoundEffectsService` and `GoogleAuthService` unit tests in `test/services/core_services_unit_test.dart` alongside core services, plus standalone gesture-lock regression test in `test/ui/games_and_tracing_test.dart` (`TASK-022`, `TASK-024`) |
| **BUG-022** | Audit A `BUG-020` | Confirm release APK builds suppress `DEBUG` ribbon | Verified on physical device Samsung Galaxy S22 (`SM-S901B` at `192.168.1.102:36779`) via ADB using `flutter build apk --release`; verified non-debuggable `flags`, zero `DEBUG` banner on screen, zero logcat exceptions (`TASK-027`) |
| **BUG-023** | Audit A `BUG-021` | `MatchPairsGame` leaves excessive unused vertical space on taller screens | `lib/ui/widgets/games/match_pairs_game.dart` centers content via `LayoutBuilder` + `ConstrainedBox(minHeight)` + `SingleChildScrollView` without overflow at `360x640`; verified in `test/ui/games_and_tracing_test.dart` |
| **BUG-024** | Audit A `BUG-001` | Legacy sentence reconciliation skipped at startup | `lib/main.dart:77-90` (`legacy_sentences_reconciled_v6` + `reconcileLegacySentences()`) |
| **BUG-025** | Audit A `BUG-002` | Opening reference sheets granted reading mastery | `_markMastered()` removed in `alphabet_studio_tab.dart`; `_ReadingRecallQuiz` added |
| **BUG-026** | Audit A `BUG-003`, Audit B `BUG-001`, `BUG-009` | Tracing scroll interference, skip mastery leak, missing `อ` carrier | `Listener` + `NeverScrollableScrollPhysics()`, `enableDrag: false`, skip `onAnswer(false)`, `isDependentVowel` `อ` carrier, `StrokeAssessment.evaluate` in `character_tracing_widget.dart` |
| **BUG-027** | Audit B `BUG-002` | `WordIntroCard` 134px bottom overflow & mascot blocking Continue | `SingleChildScrollView` in `word_intro_card.dart:51` + `IgnorePointer` AppBar mascot in `game_lesson_screen.dart:128` |
| **BUG-028** | Audit B `BUG-003` | Adventure Map counter stuck `0/30` & trophy count missing | `learnedCount + learningCount` (`:588`), `${completedNodes.length}` (`:184`), `Scrollable.ensureVisible` (`:52`), `IgnorePointer` scenery (`:523`) in `adventure_map_tab.dart` |
| **BUG-029** | Audit B `BUG-005` | Scrambled Thai order (`มไ`) & raw `(implicit` leak | `SyllableXrayWidget` renders `s.rawSyllable` via `RichText` (`:76-80`) and clean `vowelExplanation` |
| **BUG-030** | Audit B `BUG-008` | Map stepping-stone taps dropped during pulse animation | Stationary `GestureDetector(behavior: HitTestBehavior.opaque)` at `adventure_map_tab.dart:795` |
| **BUG-031** | Audit B `BUG-007` | TTS auto-play fired only on first word card | `didUpdateWidget` resets `_audioPlayed = false` in `word_intro_card.dart:30-36` & `listening_ears_game.dart:35-41`; `ValueKey` per step in `game_lesson_screen.dart:253` |
| **BUG-032** | Audit B `BUG-010` | Vowel detail sheet `91px` right RenderFlex overflow | `Column(crossAxisAlignment: CrossAxisAlignment.stretch)` in `alphabet_studio_tab.dart:358-371` |
| **BUG-033** | Audit B `BUG-012` | `.take(5)` queue repetition & static distractors | `partitionFourWay` & dynamic chapter distractors in `game_lesson_view_model.dart` |
