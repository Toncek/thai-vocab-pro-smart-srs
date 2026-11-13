# BUG_REGISTER.md — Thajčina Unified Defect Register

> **Document Version:** 2.0  
> **Status:** Active (Single Authoritative Defect Register)  
> **Owner:** QA & Engineering Leads  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`; eliminates V1 colliding `BUG-001..015` IDs)  
> **Related Docs:** [AUDIT_REPORT.md](AUDIT_REPORT.md) · [UI_UX_AUDIT.md](UI_UX_AUDIT.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## Priority & Status Legend

- **Priorities:** `P0` = Critical functionality/content/release blocker · `P1` = Major defect/persistence/accessibility issue · `P2` = Important quality/UX/consistency issue · `P3` = Minor polish/low impact
- **Statuses:** `OPEN` (verified present in code/assets) · `PARTIAL` (partially mitigated, remainder open) · `INVESTIGATE` (cannot verify without device release APK) · `FIXED` (verified resolved in current codebase)

---

## 1. Active & Needs-Verification Bugs (`13` Remaining)

### Defect Status Summary (`33` Total Tracked)

| Priority | Active (`OPEN` / `PARTIAL` / `INVESTIGATE`) | Closed (`FIXED`) | Total |
|---|---|---|---|
| **P0** | 2 (`1 OPEN`, `1 INVESTIGATE`) | 1 | 3 |
| **P1** | 2 (`1 OPEN`, `1 PARTIAL`) | 6 | 8 |
| **P2** | 7 (`4 OPEN`, `3 PARTIAL`) | 3 | 10 |
| **P3** | 2 (`1 OPEN`, `1 INVESTIGATE`) | 0 | 2 |
| **Baseline Closed (`BUG-024..033`)** | 0 | 10 | 10 |
| **Total** | **13** | **20** | **33** |

### Active / Needs-Verification Defect Table

| ID | Pri | Status | Title | Origin ID(s) | Linked Task |
|---|---|---|---|---|---|
| **BUG-001** | P0 | `OPEN` | 319 of 320 story scenes in `assets/story_curriculum.json` lack narrative content | Audit A `BUG-004` | `TASK-009` |
| **BUG-003** | P0 | `INVESTIGATE` | Release APK parity for Adventure Map & Alphabet Studio tabs unverified on device | Audit B `BUG-004` | `TASK-027` |
| **BUG-009** | P1 | `PARTIAL` | `SyllableLegoGame` steps only `syllables.first` (no `1/N` multi-syllable stepper) | Audit B `BUG-006` | `TASK-005` |
| **BUG-011** | P1 | `OPEN` | 33 Private-Use Area glyphs (`U+F706`, etc.) & upstream phonetic warning edge cases remain | Audit A `BUG-014`, Audit B `BUG-014` | `TASK-017` |
| **BUG-014** | P2 | `PARTIAL` | Remaining hardcoded strings in `AlphabetStudioTabWidget` (`Map`/`ToneStudio`/`Dialogue`/`About` migrated to `AppTexts`) | Audit A `BUG-011`, Audit B `BUG-010` | `TASK-015` |
| **BUG-015** | P2 | `OPEN` | Chapter 23 contains only 2 vocabulary words, weakening 4-node batching & distractors | Audit A `BUG-012` | `TASK-016` |
| **BUG-016** | P2 | `OPEN` | Seven chapters share identical generic sentence sets | Audit A `BUG-013` | `TASK-016` |
| **BUG-017** | P2 | `OPEN` | Biome background image paths referenced by story data do not exist on disk | Audit A `BUG-015` | `TASK-018` |
| **BUG-019** | P2 | `PARTIAL` | Duplicate `FlashcardWidget` import & parallel `lib/widgets/` tree (`PaywallScreen` route removed from `AboutScreen`) | Audit A `BUG-019`, Audit B `BUG-011` | `TASK-019`, `TASK-020` |
| **BUG-020** | P2 | `PARTIAL` | `CharacterTracingWidget` still uses heuristic start points instead of curated per-glyph paths | Audit B `BUG-009` | `TASK-001` |
| **BUG-021** | P2 | `OPEN` | Tracing modal button density & missing service/`SmartStudyViewModel` unit tests | Audit B `BUG-015` | `TASK-001`, `TASK-022`, `TASK-023` |
| **BUG-022** | P3 | `INVESTIGATE` | Confirm release APK builds suppress `DEBUG` ribbon | Audit A `BUG-020` | `TASK-027` |
| **BUG-023** | P3 | `OPEN` | `MatchPairsGame` leaves excessive unused vertical space on taller screens | Audit A `BUG-021` | `TASK-006` |

> *Note on Product Feature Gaps from Audit A:* Legacy Audit A `BUG-022` (no illustrated vocabulary reference) and `BUG-023` (speaking/pronunciation practice hidden from primary UX) are tracked as exploratory product roadmap tasks (`TASK-025`, `TASK-026`) rather than code defects.

---

### Detailed Active Defect Notes

#### BUG-001 — 319 of 320 Story Scenes Lack Narrative Content (`P0`, `OPEN`)
- **Evidence:** Python check on `assets/story_curriculum.json` confirms 320 scene shells exist, but only `ch01_node0_arrival_greeting` has dialogue (`2` lines, `1` question, `2` choices, `1` artifact).
- **Task:** `TASK-009`.

#### BUG-003 — Release APK Tab Parity Needs Device Verification (`P0`, `INVESTIGATE`)
- **Evidence:** Source navigation renders Adventure Map and Alphabet Studio cleanly in unit/static checks; Audit B reported blank/missing tabs in an older release build. Cannot confirm/refute without running `flutter build apk --release` on device.
- **Task:** `TASK-027`.

#### BUG-009 — `SyllableLegoGame` Missing Multi-Syllable `1/N` Stepper (`P1`, `PARTIAL`)
- **Evidence:** Spatial Compass (`_buildSpatialCompass` at `:210`) and tap-to-undo (`:366-377`) are implemented in `lib/ui/widgets/games/syllable_lego_game.dart`, but the game still operates only on `_syllables.first` and uses raw `Colors.grey`/`Colors.blue`/`Colors.orange`.
- **Task:** `TASK-005`.

#### BUG-011 — 33 Private-Use Area Glyphs & Phonetic Edge Warnings (`P1`, `OPEN`)
- **Evidence:** `docs/PUA_GLYPH_REPORT.json` records `33` PUA codepoints (including `U+F706` in `chapter_19.json`, `chapter_26.json`, `chapter_27.json`, `chapter_31.json`, `chapter_32.json`).
- **Task:** `TASK-017`.

#### BUG-014 — Hardcoded Slovak Copy Across Map, Tone Studio, Dialogue, About & Alphabet Sheets (`P2`, `PARTIAL`)
- **Evidence:** Hardcoded copy migrated to `AppTexts` in `lib/utils/language_helper.dart` across Adventure Map (`Denník`, `Kam skočíme dnes?`), Tone Studio (`Tónové štúdio`, tabs, score feedback), Dialogue Runner (`Kontext dialógu`, `Vyberte vhodnú odpoveď:`), and About Screen (`Otestovať thajský hlas`, `Hlas otestovaný!`). Status is `PARTIAL` because remaining copy in `AlphabetStudioTabWidget` still requires localization cleanup.
- **Task:** `TASK-015`.

#### BUG-015 — Chapter 23 Vocabulary Deficit (`P2`, `OPEN`)
- **Evidence:** `assets/chapters/chapter_23.json` contains only 2 words and 5 sentences, weakening 4-node batching and dynamic distractor pools.
- **Task:** `TASK-016`.

#### BUG-016 — Generic Sentence Duplication Across 7 Chapters (`P2`, `OPEN`)
- **Evidence:** Seven chapter JSONs share identical generic sentences (per Audit A content audit).
- **Task:** `TASK-016`.

#### BUG-017 — Missing Biome Background Assets (`P2`, `OPEN`)
- **Evidence:** Story biome image paths referenced in story metadata do not exist on disk in `assets/`.
- **Task:** `TASK-018`.

#### BUG-019 — Duplicate FlashcardWidget Import, Parallel lib/widgets/ Tree & Dormant Paywall Code (`P2`, `PARTIAL`)
- **Evidence:** Dormant `PaywallScreen` route and billing buttons removed from `lib/ui/screens/about_screen.dart:867-893` (`TASK-020` done). Status is `PARTIAL` because duplicate `FlashcardWidget` import (`lib/widgets/flashcard_widget.dart` vs `lib/ui/widgets/flashcard_widget.dart`) and parallel `lib/widgets/` consolidation (`TASK-019`) remain open.
- **Task:** `TASK-019` (`TASK-020` closed).

#### BUG-020 — CharacterTracingWidget Heuristic Stroke Guides (`P2`, `PARTIAL`)
- **Evidence:** Tracing canvas features scroll lock, `อ` carrier, and skip gating, but heuristic start points lack curated per-character waypoint arrays.
- **Task:** `TASK-001`.

#### BUG-021 — Tracing Modal Button Density & Missing Service/ViewModel Unit Tests (`P2`, `OPEN`)
- **Evidence:** Tracing modal button density requires consolidation; service unit tests (`AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`) and `SmartStudyViewModel` tests pending (`GameLessonViewModel` tests added in `test/view_models/game_lesson_view_model_test.dart`).
- **Task:** `TASK-001`, `TASK-022`, `TASK-023`.

#### BUG-022 — Release APK DEBUG Ribbon Verification (`P3`, `INVESTIGATE`)
- **Evidence:** Confirm release APK builds suppress `DEBUG` ribbon on physical device.
- **Task:** `TASK-027`.

#### BUG-023 — MatchPairsGame Vertical Balance (`P3`, `OPEN`)
- **Evidence:** `MatchPairsGame` leaves excessive unused vertical whitespace on taller phone viewports.
- **Task:** `TASK-006`.

---

## 2. Verified Fixed Bugs (Closed)

These findings have been verified fixed directly in source code (`2026-11-13`) and should not be re-filed unless a regression occurs:

| ID | Former ID(s) | Fixed Defect | Verified Code Evidence |
|---|---|---|---|
| **BUG-002** | Audit A `BUG-006` | Lesson screen renders blank `SizedBox.shrink()` fallback on unmapped/null branch | `lib/ui/screens/game_lesson_screen.dart:368-391` renders `AppTexts.unsupportedLessonStep` recoverable UI with continue button instead of blank `SizedBox.shrink()`; verified in `test/ui/lesson_recovery_theme_test.dart` |
| **BUG-004** | Audit A `BUG-005` | Incomplete `AppTheme.darkTheme` (`displayMedium` omitted) breaks tone-game readability | `lib/ui/theme/app_theme.dart:319-360` uses `ThemeData.dark().textTheme` and defines `displayMedium`, `displaySmall`, `headlineMedium`, `titleMedium`, `bodySmall`, etc.; verified in `test/ui/lesson_recovery_theme_test.dart` |
| **BUG-005** | Audit A `BUG-007` | Sentence SRS (`SentenceProgress`) does not govern `SentenceQuestion` selection | `lib/ui/view_models/game_lesson_view_model.dart` prioritizes due `SentenceProgress`, then new sentences, excluding hidden entries; verified in `test/view_models/game_lesson_view_model_test.dart` |
| **BUG-006** | Audit A `BUG-008` | `MultiTurnDialogueRunner` commits `storyService.completeNode()` directly | `lib/ui/widgets/games/multi_turn_dialogue_runner.dart:111` delegates completion via `onAnswer(true)`; node completion committed atomically in `GameLessonViewModel.submitAnswer`; verified in `test/story_encounter_ui_test.dart` |
| **BUG-007** | Audit A `BUG-017` | Swallowed errors & missing `validate()` in `StoryContentRepository` | `lib/data/repositories/story_content_repository.dart` tracks `loadError`/`validationErrors` and runs `validate()` in `_populate()`; verified in `test/story_domain_test.dart` |
| **BUG-008** | Audit A `BUG-018` | Silent catch blocks in `CloudBackupService` | `lib/services/cloud_backup_service.dart` returns `BackupRestoreReport` tracking `restoredCount`, `skippedCount`, and `warnings` across restore loops; verified in `test/services/cloud_backup_service_test.dart` |
| **BUG-010** | Audit B `BUG-013` | Hardcoded Low-Class amber (`2.70:1`) & light-surface collisions | `lib/ui/theme/app_theme.dart:47-195` adds `ThaiLinguisticColors` (`thaiLight`/`thaiDark` with WCAG-AA `#B45309`/`#FBBF24`, `correctBg`/`wrongBg`); migrated `word_intro_card.dart`, `syllable_xray_widget.dart`, `multi_turn_dialogue_runner.dart`, `game_lesson_screen.dart`; verified in `test/ui/lesson_recovery_theme_test.dart` |
| **BUG-012** | Audit A `BUG-009` | Adventure Map locked-node feedback uses global `ScaffoldMessenger.showSnackBar` | `lib/ui/screens/tabs/adventure_map_tab.dart` replaced global snackbars with scoped dismissible `_lockedNodeBannerMessage` banner; verified in `test/widget_test.dart` |
| **BUG-013** | Audit A `BUG-010` | `ToneStudioScreen` `TabBar` lacks `isScrollable: true` and clips on narrow screens | `lib/ui/screens/tone_studio_screen.dart` sets `isScrollable: true` and `tabAlignment: TabAlignment.start`; verified in `test/ui/tone_studio_localization_test.dart` |
| **BUG-018** | Audit A `BUG-016` | Raw exception strings (`Error: $err` / `err.toString()`) shown in lesson & study error UI | `lib/ui/screens/game_lesson_screen.dart` and `lib/ui/screens/smart_study_screen.dart` render localized `AppTexts.lessonLoadError` / `studyLoadError` with Retry/Back controls; verified in `test/ui/lesson_recovery_theme_test.dart` |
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
