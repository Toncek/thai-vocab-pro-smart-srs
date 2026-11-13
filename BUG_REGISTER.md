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

## 1. Active & Needs-Verification Bugs (`BUG-001`..`BUG-023`)

| ID | Pri | Status | Title | Origin ID(s) | Linked Task |
|---|---|---|---|---|---|
| **BUG-001** | P0 | `OPEN` | 319 of 320 story scenes in `assets/story_curriculum.json` lack narrative content | Audit A `BUG-004` | `TASK-009` |
| **BUG-002** | P0 | `OPEN` | Lesson screen renders blank `SizedBox.shrink()` fallback on unmapped/null branch | Audit A `BUG-006` | `TASK-004` |
| **BUG-003** | P0 | `INVESTIGATE` | Release APK parity for Adventure Map & Alphabet Studio tabs unverified on device | Audit B `BUG-004` | `TASK-027` |
| **BUG-004** | P1 | `OPEN` | Incomplete `AppTheme.darkTheme` (`displayMedium` omitted) breaks tone-game readability | Audit A `BUG-005` | `TASK-013` |
| **BUG-005** | P1 | `OPEN` | Sentence SRS (`SentenceProgress`) does not govern `SentenceQuestion` selection | Audit A `BUG-007` | `TASK-010` |
| **BUG-006** | P1 | `OPEN` | `MultiTurnDialogueRunner` commits `storyService.completeNode()` directly | Audit A `BUG-008` | `TASK-007` |
| **BUG-007** | P1 | `OPEN` | `StoryContentRepository.load()` swallows errors and startup skips `validate()` | Audit A `BUG-017` | `TASK-008` |
| **BUG-008** | P1 | `OPEN` | `CloudBackupService` restore catches exceptions silently (`empty catch (_) {}`) | Audit A `BUG-018` | `TASK-002` |
| **BUG-009** | P1 | `PARTIAL` | `SyllableLegoGame` steps only `syllables.first` (no `1/N` multi-syllable stepper) | Audit B `BUG-006` | `TASK-005` |
| **BUG-010** | P1 | `OPEN` | Hardcoded `#F57C00` Low-Class amber (`2.70:1`) & light-only surface collisions (`Colors.white`, `green.shade50`) | Audit B `BUG-013` | `TASK-013` |
| **BUG-011** | P1 | `OPEN` | 33 Private-Use Area glyphs (`U+F706`, etc.) & upstream phonetic warning edge cases remain | Audit A `BUG-014`, Audit B `BUG-014` | `TASK-017` |
| **BUG-012** | P2 | `OPEN` | Adventure Map locked-node feedback uses global `ScaffoldMessenger.showSnackBar` | Audit A `BUG-009` | `TASK-014` |
| **BUG-013** | P2 | `OPEN` | `ToneStudioScreen` `TabBar` lacks `isScrollable: true` and clips on narrow screens | Audit A `BUG-010` | `TASK-015` |
| **BUG-014** | P2 | `OPEN` | Hardcoded Slovak copy bypasses `AppTexts` across Map, Tone Studio, Dialogue, About & Alphabet sheets | Audit A `BUG-011`, Audit B `BUG-010` | `TASK-015` |
| **BUG-015** | P2 | `OPEN` | Chapter 23 contains only 2 vocabulary words, weakening 4-node batching & distractors | Audit A `BUG-012` | `TASK-016` |
| **BUG-016** | P2 | `OPEN` | Seven chapters share identical generic sentence sets | Audit A `BUG-013` | `TASK-016` |
| **BUG-017** | P2 | `OPEN` | Biome background image paths referenced by story data do not exist on disk | Audit A `BUG-015` | `TASK-018` |
| **BUG-018** | P2 | `OPEN` | Raw exception strings (`Error: $err` / `err.toString()`) shown in lesson & study error UI | Audit A `BUG-016` | `TASK-004` |
| **BUG-019** | P2 | `OPEN` | Duplicate `FlashcardWidget` import, parallel `lib/widgets/` tree & dormant `PaywallScreen` route | Audit A `BUG-019`, Audit B `BUG-011` | `TASK-019`, `TASK-020` |
| **BUG-020** | P2 | `PARTIAL` | `CharacterTracingWidget` still uses heuristic start points instead of curated per-glyph paths | Audit B `BUG-009` | `TASK-001` |
| **BUG-021** | P2 | `OPEN` | Tracing modal button density & missing service/ViewModel unit tests | Audit B `BUG-015` | `TASK-001`, `TASK-022`, `TASK-023` |
| **BUG-022** | P3 | `INVESTIGATE` | Confirm release APK builds suppress `DEBUG` ribbon | Audit A `BUG-020` | `TASK-027` |
| **BUG-023** | P3 | `OPEN` | `MatchPairsGame` leaves excessive unused vertical space on taller screens | Audit A `BUG-021` | `TASK-006` |

> *Note on Product Feature Gaps from Audit A:* Legacy Audit A `BUG-022` (no illustrated vocabulary reference) and `BUG-023` (speaking/pronunciation practice hidden from primary UX) are tracked as exploratory product roadmap tasks (`TASK-025`, `TASK-026`) rather than code defects.

---

### Detailed Active Defect Notes

#### BUG-001 — 319 of 320 Story Scenes Lack Narrative Content (`P0`, `OPEN`)
- **Evidence:** Python check on `assets/story_curriculum.json` confirms 320 scene shells exist, but only `ch01_node0_arrival_greeting` has dialogue (`2` lines, `1` question, `2` choices, `1` artifact).
- **Task:** `TASK-009`.

#### BUG-002 — Lesson Screen Renders Blank `SizedBox.shrink()` Fallback (`P0`, `OPEN`)
- **Evidence:** `lib/ui/screens/game_lesson_screen.dart:326` returns `const SizedBox.shrink()` on fallback paths instead of a visible recoverable UI state.
- **Task:** `TASK-004`.

#### BUG-003 — Release APK Tab Parity Needs Device Verification (`P0`, `INVESTIGATE`)
- **Evidence:** Source navigation renders Adventure Map and Alphabet Studio cleanly in unit/static checks; Audit B reported blank/missing tabs in an older release build. Cannot confirm/refute without running `flutter build apk --release` on device.
- **Task:** `TASK-027`.

#### BUG-004 — Incomplete `AppTheme.darkTheme` TextTheme (`P1`, `OPEN`)
- **Evidence:** `lib/ui/theme/app_theme.dart:194-218` overrides only `displayLarge`, `headlineMedium`, `titleLarge`, `bodyLarge`, and `bodyMedium`. `lib/widgets/tone_discrimination_game_widget.dart:102` consumes `displayMedium`, causing dark-on-dark typography issues in Dark Mode.
- **Task:** `TASK-013`.

#### BUG-005 — Sentence Selection Ignores `SentenceProgress` SRS Schedule (`P1`, `OPEN`)
- **Evidence:** `lib/ui/view_models/game_lesson_view_model.dart:271-287` queues `SentenceQuestion` items in node 2 directly from chapter sentences without querying `due`/`new`/`reviewable` SRS schedules.
- **Task:** `TASK-010`.

#### BUG-006 — `MultiTurnDialogueRunner` Commits `completeNode()` Directly (`P1`, `OPEN`)
- **Evidence:** `lib/ui/widgets/games/multi_turn_dialogue_runner.dart:111-116` calls `storyServiceProvider.completeNode()` inside `_onQuestionResolved()`, splitting completion authority away from `GameLessonViewModel`.
- **Task:** `TASK-007`.

#### BUG-007 — Swallowed Errors & Missing `validate()` in `StoryContentRepository` (`P1`, `OPEN`)
- **Evidence:** `lib/data/repositories/story_content_repository.dart:43-45` catches load errors quietly, and `lib/main.dart` does not execute `validate()` after loading.
- **Task:** `TASK-008`.

#### BUG-008 — Silent Catch Blocks in `CloudBackupService` (`P1`, `OPEN`)
- **Evidence:** `lib/services/cloud_backup_service.dart` (`:151-216`, `:282`, `:324`, `:368`) contains empty `catch (_) {}` blocks that skip malformed restore records without warning counts.
- **Task:** `TASK-002`.

#### BUG-009 — `SyllableLegoGame` Missing Multi-Syllable `1/N` Stepper (`P1`, `PARTIAL`)
- **Evidence:** Spatial Compass (`_buildSpatialCompass` at `:210`) and tap-to-undo (`:366-377`) are implemented in `lib/ui/widgets/games/syllable_lego_game.dart`, but the game still operates only on `_syllables.first` and uses raw `Colors.grey`/`Colors.blue`/`Colors.orange`.
- **Task:** `TASK-005`.

#### BUG-010 — Hardcoded Low-Class Amber & Light-Surface Collisions (`P1`, `OPEN`)
- **Evidence:** `Color(0xFFF57C00)` in `word_intro_card.dart:183` & `syllable_xray_widget.dart:60-97`; `Colors.green.shade50`/`Colors.red.shade50` in `multi_turn_dialogue_runner.dart:395-396`; hardcoded `Colors.white`/`Colors.black54` on `adventure_map_tab.dart:855-865` & `word_intro_card` / `syllable_lego_game`.
- **Task:** `TASK-013`.

#### BUG-011 — 33 Private-Use Area Glyphs & Phonetic Edge Warnings (`P1`, `OPEN`)
- **Evidence:** `docs/PUA_GLYPH_REPORT.json` records `33` PUA codepoints (including `U+F706` in `chapter_19.json`, `chapter_26.json`, `chapter_27.json`, `chapter_31.json`, `chapter_32.json`).
- **Task:** `TASK-017`.

#### BUG-012 .. BUG-023 Summary Traceability
- **BUG-012 (`TASK-014`):** `adventure_map_tab.dart:468,485` calls `ScaffoldMessenger.of(context).showSnackBar`.
- **BUG-013 (`TASK-015`):** `tone_studio_screen.dart:69-78` uses non-scrollable `TabBar`.
- **BUG-014 (`TASK-015`):** Hardcoded Slovak strings in `adventure_map_tab.dart:176,217,259`, `multi_turn_dialogue_runner.dart:358,371`, `about_screen.dart:319,329`, `tone_studio_screen.dart`, and `alphabet_studio_tab.dart`.
- **BUG-015 (`TASK-016`):** `assets/chapters/chapter_23.json` contains `2` words and `5` sentences.
- **BUG-016 (`TASK-016`):** Seven chapter JSONs share identical generic sentences (per Audit A content audit).
- **BUG-017 (`TASK-018`):** Story biome image paths have no corresponding bundled image files.
- **BUG-018 (`TASK-004`):** `game_lesson_screen.dart:207` (`Text('Error: $err')`) and `smart_study_screen.dart:103` (`err.toString()`).
- **BUG-019 (`TASK-019`, `TASK-020`):** `SmartStudyScreen` imports `study_screen.dart` (`FlashcardWidget` duplication with `lib/ui/widgets/flashcard_widget.dart`), `10` widgets remain in `lib/widgets/`, and `about_screen.dart:876` navigates to `PaywallScreen` despite 100% free `ChapterAccessService`.
- **BUG-020 (`TASK-001`):** `CharacterTracingWidget` heuristic start points lack curated per-character waypoint arrays.
- **BUG-021 (`TASK-001`, `TASK-022`, `TASK-023`):** Streamline tracing modal actions and add tests for untested services (`AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`) & ViewModels (`GameLessonViewModel`, `SmartStudyViewModel`).
- **BUG-022 (`TASK-027`):** Verify no `DEBUG` ribbon appears in release APK builds.
- **BUG-023 (`TASK-006`):** `MatchPairsGame` (`lib/ui/widgets/games/match_pairs_game.dart`) leaves unnecessary vertical whitespace on tall viewports.

---

## 2. Verified Fixed Bugs (`BUG-024`..`BUG-033` — Closed)

These findings from earlier audits have been verified fixed directly in source code (`2026-11-13`) and should not be re-filed unless a regression occurs:

| ID | Former ID(s) | Fixed Defect | Verified Code Evidence |
|---|---|---|---|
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
