# Bug Register

**Snapshot:** 12 November 2026  
**Evidence convention:** `CONFIRMED` = directly observed in video or source; `HIGH CONFIDENCE` = strong source/video evidence but no runtime reproduction; `SUSPECTED` = requires investigation; `RECOMMENDATION` = improvement, not a defect.

Priority: P0 critical · P1 high · P2 medium · P3 low · P4 optional.

---

## P1 — High

### BUG-001 — Legacy sentence rows are not reconciled during startup

- **Category:** Data integrity / migration
- **Priority / confidence:** P1 · CONFIRMED
- **Evidence:** `lib/data/database/app_database.dart:176-184` creates the v6 sentence tables but does not move legacy rows. `lib/data/repositories/vocab_repository.dart:874-925` contains `reconcileLegacySentences()`. Repository-wide reference search found only the method declaration and a test reference; no production invocation. `lib/main.dart:71-78` imports assets and loads story content but does not call the reconciliation method.
- **Affected areas:** Existing installations upgraded from the prior importer; vocabulary lists, word counts, Smart Study, sentence progress.
- **Root cause:** The migration routine exists but is disconnected from the startup/versioned migration path.
- **Reproduction:** Create a v5 fixture using the previous importer (word rows include sentence pseudo-words plus `CardProgress`), upgrade to this v6 snapshot, run the normal app initialization, and inspect `Words`, `CardProgress`, `Sentences`, and `SentenceProgress`.
- **Recommended fix:** Add an idempotent, versioned migration step. Use stable legacy mapping first and conservative content matching only as fallback. Copy progress into `SentenceProgress`, verify insert, then delete legacy `CardProgress`/`Words` rows. Preserve ambiguous rows for manual recovery.
- **Files:** `lib/main.dart`, `lib/data/database/app_database.dart`, `lib/data/repositories/vocab_repository.dart`, `test/database_v6_migration_test.dart`, `test/vocab_repository_test.dart`.
- **Dependencies:** None; coordinate with any pending schema/content migration.
- **Verification:** Upgrade test from a realistic v5 database; assert word count does not include sentences; assert all old sentence progress fields survive; run the migration twice and assert idempotency.

### BUG-002 — Opening a character detail sheet grants reading mastery

- **Category:** Learning correctness / progress integrity
- **Priority / confidence:** P1 · CONFIRMED
- **Evidence:** `lib/ui/screens/tabs/alphabet_studio_tab.dart:76-79` and `228-230` call `_markMastered()` as soon as consonant/vowel detail is opened. `_markMastered()` at `:58-68` records `recordScriptReadingPractice(char, isCorrect: true)` and persists the character as mastered.
- **Affected areas:** Alphabet Studio, `ScriptProgress`, phonetic support decisions.
- **Root cause:** Viewing/reference navigation is coupled to a successful assessment event.
- **Reproduction:** Open any character detail sheet and close it without answering a question. Inspect reading repetitions/interval and `mastered_characters`.
- **Recommended fix:** Remove mastery writes from sheet-open handlers. Create an explicit reading quiz/assessment action and record the learner's result only after an answer.
- **Files:** `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/data/repositories/vocab_repository.dart`, `lib/services/script_mastery_service.dart`, alphabet tests.
- **Dependencies:** None.
- **Verification:** Opening, closing, replaying audio, or reading explanation leaves progress unchanged. Only correct assessment events update reading progress.

### BUG-003 — Handwriting Continue grants writing mastery without an evaluated drawing

- **Category:** Learning correctness / assessment integrity
- **Priority / confidence:** P1 · CONFIRMED
- **Evidence:** `lib/ui/widgets/games/character_tracing_widget.dart:252-275` records writing practice with `isCorrect: true` and calls `onAnswer(true)` without checking `_points`. The button remains enabled even when no drawing exists. The `>10` point condition at `:280` changes button color only; it does not validate the answer. `_TracingPainter` at `:303-485` paints a reference glyph and approximate guide but does not evaluate user stroke geometry/order.
- **Affected areas:** Alphabet handwriting, script mastery, phonetic support.
- **Root cause:** Continuing the exercise is treated as proof of successful writing.
- **Reproduction:** Open a character tracing sheet and tap Continue without drawing. Inspect `ScriptProgress.writingRepetitions` and writing interval.
- **Recommended fix:** Keep Continue available as required by `AGENTS.md`, but separate Skip from successful assessment. Record writing success only after a validated drawing. Do not infer mastery from any non-empty pointer event.
- **Files:** `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/data/repositories/vocab_repository.dart`, `lib/services/script_mastery_service.dart`, `test/ui/games_and_tracing_test.dart`, `test/memory_echoes_script_mastery_test.dart`.
- **Dependencies:** Define reviewed stroke data/validation approach; keep skip behavior accessible.
- **Verification:** Empty canvas + Continue does not change writing progress. An accepted stroke updates exactly the intended character. Incorrect drawing does not grant mastery.

### BUG-004 — 319 of 320 story scenes have no narrative content

- **Category:** Product completeness / content integrity
- **Priority / confidence:** P1 · CONFIRMED
- **Evidence:** Parsed `assets/story_curriculum.json`: 320 scenes but only 2 dialogue lines, 1 question, 2 choices and 1 artifact. Only `ch01_node0_arrival_greeting` has non-empty `openingLineIds` and `questionIds`; the other 319 scenes have both empty. `lib/ui/widgets/games/story_encounter_game.dart:116-131` uses `MultiTurnDialogueRunner` only when a scene has opening lines or questions; otherwise it falls back to its vocabulary-choice exercise.
- **Affected areas:** Adventure map, story encounter, acts/NPCs/journal product promise.
- **Root cause:** Story schema and scene metadata are present, but authoring coverage is not complete.
- **Reproduction:** Inspect scenes and launch a node other than chapter 1 node 0. It uses the non-dialogue fallback.
- **Recommended fix:** Add a completeness gate and author real content in act-sized batches. Mark nodes as draft/reviewed/playable. Do not claim that 320 narrative scenes are complete while the content is empty.
- **Files:** `assets/story_curriculum.json`, `lib/data/repositories/story_content_repository.dart`, `lib/ui/widgets/games/story_encounter_game.dart`, `STORY_CURRICULUM_DESIGN.md`, story tests.
- **Dependencies:** Thai editorial review and acceptance of story scope.
- **Verification:** Content validator asserts required lines/question/choices for every scene classified as playable. Coverage report identifies all draft/empty scenes. All 320 scene IDs resolve and route to intended content.

### BUG-005 — Dark-theme text styles produce unreadable tone-screen controls

- **Category:** Visual design / accessibility
- **Priority / confidence:** P1 · HIGH CONFIDENCE
- **Evidence:** Video around 04:30–04:45 shows selected tone-matrix dropdown values and tone quiz prompt text too dark on dark surfaces. `lib/ui/theme/app_theme.dart:182-218` overrides only a subset of dark text styles. `lib/widgets/tone_rule_matrix_widget.dart` builds dropdowns without an explicit text style; `lib/widgets/tone_discrimination_game_widget.dart:99-103` uses `displayMedium`, which is not explicitly styled in the dark theme.
- **Affected areas:** Tone Studio and any widget using unconfigured TextTheme roles.
- **Root cause:** Dark theme relies on inherited/default style colors for roles that are not explicitly assigned.
- **Reproduction:** Run Tone Studio in dark mode and inspect matrix dropdown selected values, menu items, and tone quiz prompt.
- **Recommended fix:** Define a full light/dark TextTheme; use `colorScheme.onSurface`/`onSurfaceVariant` and explicit style in dropdowns/tables.
- **Files:** `lib/ui/theme/app_theme.dart`, `lib/widgets/tone_rule_matrix_widget.dart`, `lib/widgets/tone_discrimination_game_widget.dart`, relevant tests.
- **Dependencies:** Design-system token update.
- **Verification:** Automated contrast checks and dark-theme widget/golden tests for every affected role.

### BUG-006 — Lesson body appears blank during the recorded lesson flow

- **Category:** Functional UX / runtime state
- **Priority / confidence:** P1 · CONFIRMED VIDEO SYMPTOM; ROOT CAUSE SUSPECTED
- **Evidence:** Video approximately 02:20–02:50: lesson toolbar remains, but the content body is empty. `lib/ui/screens/game_lesson_screen.dart:252-324` dispatches question variants and uses `SizedBox.shrink()` for an unhandled question branch. `lib/ui/widgets/games/multi_turn_dialogue_runner.dart:159-171` falls back to `"..."` if the current line/question cannot be resolved.
- **Affected areas:** Lesson progression and story encounters.
- **Root cause:** Not established. Potential sources include invalid question data, empty content, queue-index state, async transition, or widget dispatch.
- **Reproduction:** Repeat the same chapter/node flow from the video; capture current `LessonQuestion` runtime type, `currentIndex`, queue length, scene ID, and rendered branch.
- **Recommended fix:** Add explicit loading/empty/error states and assertions for all question variants. Do not render an empty body for unsupported data.
- **Files:** `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/view_models/game_lesson_view_model.dart`, `lib/ui/widgets/games/multi_turn_dialogue_runner.dart`, tests.
- **Dependencies:** Manual reproduction.
- **Verification:** Integration test reproduces the same transition; no blank screen; failure state has Retry and Exit actions.

---

## P2 — Medium

### BUG-007 — Sentence SRS does not control sentence selection

- **Category:** Functional correctness / learning flow
- **Priority / confidence:** P2 · CONFIRMED
- **Evidence:** `SentenceProgress` and `SrsService.reviewSentence()` exist, but no `getDueSentences` or `getNewSentences` selector exists in `VocabRepository`. `GameLessonViewModel` node 2 queues every sentence in the chapter with segments and does not inspect progress/hidden/reviewable state.
- **Affected areas:** Sentence practice and revisit behavior.
- **Root cause:** Storage/update path exists without a due/new selection path.
- **Recommended fix:** Add sentence due/new selectors and use the same canonical SRS policy; respect `reviewable`, hidden state, and segment validity.
- **Files:** `lib/data/repositories/vocab_repository.dart`, `lib/ui/view_models/game_lesson_view_model.dart`, `lib/services/srs_service.dart`, lesson queue tests.
- **Verification:** Test new/due/future/hidden/unreviewable sentence selection and ensure no sentence is forced on every revisit.

### BUG-008 — Story node completion is committed from inside the dialogue runner

- **Category:** State management / progression
- **Priority / confidence:** P2 · HIGH CONFIDENCE
- **Evidence:** `lib/ui/widgets/games/multi_turn_dialogue_runner.dart:111-116` calls `StoryService.completeNode()` before returning `onAnswer(true)`. `lib/ui/view_models/game_lesson_view_model.dart:404-410` calls `completeNode()` again after the lesson queue has fully finished. Node 0 can contain multiple story questions in the same queue.
- **Affected areas:** StoryProgress status and journal unlock timing.
- **Root cause:** Dialogue-level completion and lesson-node completion share one commit operation.
- **Recommended fix:** Return a dialogue outcome from the runner; let `GameLessonViewModel` own the single final node-completion transaction after all questions finish.
- **Files:** `multi_turn_dialogue_runner.dart`, `game_lesson_view_model.dart`, `story_service.dart`, story/lesson tests.
- **Verification:** Before the final queue item, StoryProgress remains in progress and journal artifacts remain locked. Completion and reward happen once at the true end of the node.

### BUG-009 — Locked-node SnackBar obscures unrelated screens

- **Category:** UX / navigation feedback
- **Priority / confidence:** P2 · VIDEO SYMPTOM CONFIRMED; DURATION/ROUTE CAUSE REQUIRES REPRODUCTION
- **Evidence:** The video shows the “Dokončite uzol 1…” notice over later screens. The source string is in `lib/ui/screens/tabs/adventure_map_tab.dart:453-467`; it uses root `ScaffoldMessenger` with a two-second SnackBar.
- **Affected areas:** Navigation, Alphabet Studio, Smart Study, category selection.
- **Root cause:** Transient lock feedback is delivered through a messenger that can remain visible during route changes; repeated taps or timer behavior may explain the observed length.
- **Recommended fix:** Use a local inline locked explanation or ensure the messenger is cleared/scoped on route changes.
- **Files:** `adventure_map_tab.dart`, `home_screen.dart`, relevant navigation tests.
- **Verification:** Tap locked node, immediately navigate through all tabs/routes, and confirm no old message covers controls.

### BUG-010 — Tone Studio tab labels clip on narrow portrait devices

- **Category:** Layout / responsive UI
- **Priority / confidence:** P2 · CONFIRMED VIDEO
- **Evidence:** Video around 04:20–04:45 truncates “Matica pravidiel” and “Cvičenie tónov”. `lib/ui/screens/tone_studio_screen.dart:70-78` uses three icon+text tabs in the default non-scrollable TabBar.
- **Affected areas:** Tone Studio navigation.
- **Recommended fix:** Make the tab bar scrollable or use compact labels/segmented navigation. Do not reduce text below a readable size.
- **Files:** `tone_studio_screen.dart`, tone studio widget tests.
- **Verification:** All labels fully readable at 360 dp width and increased text scale.

### BUG-011 — Tone Studio and dashboard copy are not consistently localized

- **Category:** Localization
- **Priority / confidence:** P2 · CONFIRMED SOURCE
- **Evidence:** `lib/ui/screens/tone_studio_screen.dart:69-78` contains Slovak literals; tone quiz feedback in `tone_discrimination_game_widget.dart:89-103,157-170` is English; `lib/ui/screens/home_screen.dart:151-157` has a fixed Slovak dashboard summary.
- **Affected areas:** Czech, Slovak, English learner experience.
- **Recommended fix:** Move all user-facing strings to locale helpers/ARB or the existing `AppTexts` pattern, with explicit fallback behavior.
- **Files:** `tone_studio_screen.dart`, `tone_discrimination_game_widget.dart`, `home_screen.dart`, `utils/language_helper.dart`, tests.
- **Verification:** Widget tests render the same screens in `cz`, `sk`, and `en` and assert no unintended language mixing.

### BUG-012 — Chapter 23 is too small for the four-node content distribution

- **Category:** Content / progression
- **Priority / confidence:** P2 · CONFIRMED
- **Evidence:** `assets/chapters/chapter_23.json` has 2 vocabulary records. `GameLessonViewModel.partitionFourWay()` distributes items across four nodes and falls back to `words.take(4)` when a partition is empty (`:158-199`), causing the same two words to be reused in later nodes.
- **Affected areas:** Chapter 23 learner experience.
- **Recommended fix:** Approve a purpose-built vowel mini-curriculum and populate enough reviewed examples for each node; do not pad with unrelated words.
- **Files:** `assets/chapters/chapter_23.json`, `docs/DRAFT_CONTENT_PROPOSALS.md`, content validator, queue tests.
- **Verification:** Chapter 23 has a documented learning objective and distinct, reviewed node content; no accidental fallback repetition.

### BUG-013 — Seven chapters share the same five generic sentences

- **Category:** Content quality / pedagogy
- **Priority / confidence:** P2 · CONFIRMED
- **Evidence:** Exact Thai sentence lists are identical in chapters 11, 12, 17, 18, 19, 20, and 21 (35 sentence rows total).
- **Affected areas:** Sentence practice, chapter contextual relevance.
- **Recommended fix:** Use `docs/DRAFT_CONTENT_PROPOSALS.md` as draft material only. Replace with chapter-specific examples after Thai editorial review and stable-ID/version handling.
- **Files:** `assets/chapters/chapter_11.json`, `chapter_12.json`, `chapter_17.json`–`chapter_21.json`, `docs/DRAFT_CONTENT_PROPOSALS.md`.
- **Verification:** Each replacement uses the chapter objective/target vocabulary, is reviewed, has valid segments and both Czech/Slovak translations.

### BUG-014 — Private-use Unicode glyphs remain in content

- **Category:** Content rendering / typography
- **Priority / confidence:** P2 · HIGH CONFIDENCE
- **Evidence:** Scan of vocabulary and sentence text/segment fields found 27 PUA occurrences across `U+F706`, `U+F708`, and `U+F709`.
- **Affected areas:** Thai transcription/syllable display in affected chapter records.
- **Root cause:** These may be font-specific glyph encodings; their intended display is not established by source inspection alone.
- **Recommended fix:** Create a field-level inventory with chapter/record/field context; review rendering with the actual font and a Thai editor. Replace only after the intended phonetic/visual meaning is confirmed.
- **Files:** affected `assets/chapters/chapter_*.json`, content QA tools/tests.
- **Verification:** All remaining PUA occurrences are documented and intentionally supported, or safely replaced with tested Unicode.

### BUG-015 — Biome background assets referenced by story data do not exist

- **Category:** Missing assets / product completeness
- **Priority / confidence:** P2 · CONFIRMED
- **Evidence:** `assets/story_curriculum.json` references eight `assets/story/biomes/*.webp` paths; none exists in the supplied archive. `pubspec.yaml` does not bundle `assets/story/`.
- **Affected areas:** Story/map art if/when these references are consumed.
- **Recommended fix:** Either provide licensed assets and bundle them, or update the schema/painter to use an explicit procedural fallback and remove misleading unresolved paths.
- **Files:** `assets/story_curriculum.json`, `assets/story/`, `pubspec.yaml`, `lib/widgets/world_scenery_painter.dart`.
- **Verification:** Asset validator confirms every referenced asset exists and is bundled, or each reference has a valid fallback.

### BUG-016 — Raw exception text is shown in user-facing error states

- **Category:** Error handling / information disclosure
- **Priority / confidence:** P2 · CONFIRMED SOURCE
- **Evidence:** `lib/ui/screens/smart_study_screen.dart:94-105` renders `err.toString()`. `lib/ui/screens/game_lesson_screen.dart:203-205` renders `Error: $err`.
- **Affected areas:** Smart Study and lesson flow.
- **Recommended fix:** Show localized safe error text and a Retry/Exit action. Preserve exception + stack in controlled diagnostics only.
- **Files:** `smart_study_screen.dart`, `game_lesson_screen.dart`, language helpers, tests.
- **Verification:** Inject known exceptions and assert raw detail is absent from UI while diagnostics record the cause.

### BUG-017 — Story curriculum load errors are swallowed and validation is not run

- **Category:** Reliability / content contract
- **Priority / confidence:** P2 · CONFIRMED SOURCE
- **Evidence:** `lib/data/repositories/story_content_repository.dart:35-45` catches load errors and only logs. `validate()` is defined at `:114+` but is not invoked from `load()`.
- **Affected areas:** Startup and story scene rendering.
- **Recommended fix:** Return a typed load result or propagate failure. Run structural and completeness validation before marking the repository loaded.
- **Files:** `story_content_repository.dart`, `main.dart`, story tests.
- **Verification:** Missing/invalid asset produces a user-safe startup/content error with Retry; invalid scene references are reported before the map displays them.

### BUG-018 — Backup restore silently skips malformed records

- **Category:** Data reliability
- **Priority / confidence:** P2 · CONFIRMED SOURCE
- **Evidence:** `lib/services/cloud_backup_service.dart` wraps several record restore loops in empty `catch (_) {}` blocks.
- **Affected areas:** Backup restore, progress continuity.
- **Recommended fix:** Count skipped records by entity type and surface a partial-restore report. Preserve atomicity for critical groups and do not update `lastBackupKey` as if all records were restored without reporting the partial result.
- **Files:** `cloud_backup_service.dart`, `cloud_backup_model.dart`, backup tests.
- **Verification:** Inject malformed rows and assert a clear partial-restore result, with valid rows preserved and no silent false-success.

---

## P3 — Low

### BUG-019 — Flashcard implementations are duplicated across two paths

- **Category:** Architecture / UI consistency
- **Priority / confidence:** P3 · CONFIRMED
- **Evidence:** `lib/ui/widgets/flashcard_widget.dart` defines a `FlashcardWidget`; `SmartStudyScreen` imports a `FlashcardWidget` from `study_screen.dart` (`lib/ui/screens/smart_study_screen.dart:8`). Widget directories also split between `lib/ui/widgets/` and `lib/widgets/`.
- **Impact:** Visual/behavior changes can drift between independent implementations.
- **Recommended fix:** Identify the canonical reusable card after behavior tests; extract shared display logic in a focused change. Do not mass-move files.
- **Verification:** One canonical component or explicitly documented variants; both study modes have equivalent behavior and tests.

### BUG-020 — DEBUG ribbon appears in the supplied recording

- **Category:** Build/release presentation
- **Priority / confidence:** P3 · CONFIRMED VIDEO; RELEASE IMPACT UNVERIFIED
- **Evidence:** Red DEBUG ribbon visible at top-right throughout video. `MaterialApp` in `lib/main.dart:30-37` does not override `debugShowCheckedModeBanner`.
- **Impact:** This is expected in a debug build, but unacceptable if present in the released APK.
- **Recommended fix:** Verify actual release build with `flutter build apk --release`; do not disable the debug banner globally just to hide it during development.
- **Verification:** Install release APK and confirm no banner; preserve debug indicator in debug runs.

### BUG-021 — Matching screen leaves excessive unused vertical area

- **Category:** Layout polish
- **Priority / confidence:** P3 · CONFIRMED VIDEO
- **Evidence:** Matching tiles occupy the upper region at 01:20–02:10 with a large blank area below.
- **Recommended fix:** Use available height more intentionally and show progress; do not shrink touch targets.
- **Verification:** Screenshot test at 360 × 640 and 412 × 915; longer labels still fit.

---

## P4 — Optional product opportunities

### BUG-022 — Vocabulary entries do not have a visual reference/illustration contract

- **Category:** Product enhancement
- **Priority / confidence:** P4 · RECOMMENDATION
- **Evidence:** Current `Words` model and chapter JSON have text/transcription/syllable/audio fields but no image reference field. Main word intro is text/audio-led.
- **Value:** Visual memory cues and an illustrated offline glossary for concrete vocabulary.
- **Recommended approach:** Add optional, content-reviewed local asset references. Core learning must never block when an image is absent.
- **Verification:** Asset coverage and licensing report; fallback layout tested with no image.

### BUG-023 — Speaking/pronunciation assessment is not visible as a primary learner workflow

- **Category:** Product enhancement
- **Priority / confidence:** P4 · RECOMMENDATION
- **Evidence:** A `PronunciationAssessmentService` exists, but the video does not show a user-facing speaking practice workflow.
- **Value:** Give learners a structured way to practice producing Thai, not only recognizing it.
- **Recommended approach:** First audit platform permission/offline behavior and the existing service; add a clearly optional speaking exercise only if the assessment is reliable.
- **Verification:** Permission denied/offline/noisy-input tests; never penalize a learner for unavailable microphone or uncertain assessment.



# BUG_REGISTER.md — Consolidated & Prioritized Defect Register

## Severity Legend
- **P0 — Critical**: Application or core workflow unusable, data loss, or release build broken.
- **P1 — High**: Major feature broken, severe pedagogical corruption, or major UX barrier.
- **P2 — Medium**: Noticeable visual, localization, contrast, or architectural defect.
- **P3 — Low**: Minor UI redundancy, test gap, or tooling cleanup.

---

### BUG-001 — Vertical Finger Strokes on Character Tracing Canvas Scroll the Screen Instead of Drawing
- **Category**: UI / Gesture Arena
- **Priority**: P0 — Critical
- **Confidence**: CONFIRMED (Device testing & Screenshot 2/4)
- **Affected Files**: `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/widgets/tracing_canvas_controller.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/screens/script_study_screen.dart`
- **Reproduction Steps**:
  1. Open Tab 2 (`Abeceda & Písanie`) or launch a Stone 1 lesson in `GameLessonScreen`.
  2. Open any character tracing view (`CharacterTracingWidget`).
  3. Drag a finger vertically (up or down) across the canvas to trace a consonant stem.
  4. Observe that the entire modal sheet or screen scrolls vertically and the ink stroke breaks.
- **Root Cause**: `CharacterTracingWidget` is placed inside a `SingleChildScrollView` / `ModalBottomSheet`. When a vertical drag occurs, the parent `Scrollable` wins the gesture arena over the canvas `GestureDetector`.
- **Recommended Solution**: Wrap the canvas in a `Listener` (`onPointerDown`, `onPointerUp`, `onPointerCancel`) that notifies the parent scroll container to switch its `ScrollPhysics` to `const NeverScrollableScrollPhysics()` (and `enableDrag: false` on modal sheets) while a finger is touching the canvas, or register a custom eager `PanGestureRecognizer` inside `RawGestureDetector`.
- **Verification Method**: Widget gesture test (`tester.dragFrom`) inside a `SingleChildScrollView` confirming scroll offset remains `0.0` while canvas stroke points increase.

---

### BUG-002 — `WordIntroCard` Overflows Bottom by 134px & `KamzikMascotWidget` Blocks the "Pokračovať" Button
- **Category**: Layout / Touch Interception
- **Priority**: P0 — Critical
- **Confidence**: CONFIRMED (Device Screenshot 3)
- **Affected Files**: `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/kamzik_mascot_widget.dart`
- **Reproduction Steps**:
  1. Start any lesson on `AdventureMapTabWidget` that begins with a `"Nové slovo!"` (`WordIntroCard`) step.
  2. Observe the `BOTTOM OVERFLOWED BY 134 PIXELS` yellow/black warning cutting off the `🔊` and `🐢` buttons below `"Rozklad slova"`.
  3. Tap the blue `"Pokračovať"` button at the bottom; observe that taps on the left/center are swallowed by the overlapping `KamzikMascotWidget` bounding box.
- **Root Cause**: `WordIntroCard` uses an unscrollable `Column` with large vertical spacers, and `GameLessonScreen` positions `KamzikMascotWidget` in a `Stack` at the bottom-left without `IgnorePointer`.
- **Recommended Solution**: Wrap decorative `KamzikMascotWidget` instances in `IgnorePointer(ignoring: true)` and relocate the mascot to the top header bar. Make `WordIntroCard`'s body scrollable (`Expanded` + `SingleChildScrollView`) while pinning the `"Pokračovať"` button in a fixed bottom `SafeArea`.
- **Verification Method**: Widget test pumping `GameLessonScreen` at `Size(360, 640)` verifying zero `FlutterError` overflow exceptions and confirming `tester.tap(find.text('Pokračovať'))` advances `currentIndex`.

---

### BUG-003 — Adventure Map Progress (`0/30 precvičené`), Trophies (`🏆 0`), and `"Pokračovať v ceste"` Button Fail to Update/Navigate
- **Category**: State Management / Persistence
- **Priority**: P0 — Critical
- **Confidence**: CONFIRMED (Device Screenshot 1 & user report)
- **Affected Files**: `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/view_models/game_lesson_view_model.dart`, `lib/services/app_settings_service.dart`, `lib/data/models/chapter_stats.dart`
- **Reproduction Steps**:
  1. Complete a stepping-stone lesson in Chapter 1 (`GameLessonScreen`) and tap `"Pokračovať na mape"`.
  2. Observe Chapter 1 still displays `"0/30 precvičené"` and `🏆 0`.
  3. Tap the floating `"▶ Pokračovať v ceste"` button at the bottom-right; nothing happens.
- **Root Cause**: (1) `AdventureMapTabWidget` displays `item.learnedCount` (`interval >= 7` days) instead of total practiced words (`item.learnedCount + item.learningCount` where `lastRating != null`). (2) `GameLessonViewModel` either fails to persist `"chapter_${chapterId}_node_${nodeIndex}"` into `completedAdventureNodes` or `AdventureMapTabWidget` does not invalidate `homeChaptersProvider` upon route return. (3) The quick-jump button's callback fails to resolve the active node route.
- **Recommended Solution**: Persist completed node keys in `AppSettingsService`, record word reviews in `SrsService`, invalidate `homeChaptersProvider` and `streakProvider` when popping `GameLessonScreen`, display `learnedCount + learningCount` for `"X/30 precvičené"`, and wire `"▶ Pokračovať v ceste"` to scroll to or launch the first uncompleted node.
- **Verification Method**: Integration test completing a node in `GameLessonViewModel` and asserting `AdventureMapTabWidget` displays updated crown count and practiced word count.

---

### BUG-004 — Release Build Missing / Blank Adventure Map and Alphabet Studio Tabs
- **Category**: Build / Asset Bundling / Error Handling
- **Priority**: P0 — Critical
- **Confidence**: CONFIRMED (Device Release APK testing)
- **Affected Files**: `lib/ui/screens/home_screen.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/services/script_curriculum_service.dart`, `pubspec.yaml`, `.github/workflows/build-mobile.yml`
- **Reproduction Steps**:
  1. Build and install the Release APK (`flutter build apk --release`).
  2. Launch the app and inspect the bottom tabs (`Dobrodružstvo` and `Abeceda & Písanie`).
- **Root Cause**: Silent `AsyncValue.error` / `FutureBuilder` fallbacks returning `SizedBox.shrink()` when asset loading or tree-shaking fails in release mode, compounded by CI workflows building from an unmerged branch.
- **Recommended Solution**: Provide a self-contained fallback in `ScriptCurriculumService` if JSON loading fails, replace silent `SizedBox.shrink()` error states with visible retry UI, ensure all asset paths are declared in `pubspec.yaml`, and verify `.github/workflows/build-mobile.yml` builds the active branch with `--build-number=${{ github.run_number }}`.
- **Verification Method**: Execute `flutter build apk --release` and verify asset bundle integrity in `curriculum_content_validator_test.dart`.

---

### BUG-005 — Scrambled Thai Unicode Order (`มไ`, `ป็เน`, `รไ`) and Raw `ค(implicit` Leakage in `SyllableXrayWidget`
- **Category**: Linguistic Rendering / Data Parsing
- **Priority**: P1 — High
- **Confidence**: CONFIRMED (Device Screenshots)
- **Affected Files**: `lib/ui/widgets/syllable_xray_widget.dart`, `lib/ui/widgets/word_bottom_sheet.dart`, `lib/ui/widgets/flashcard_widget.dart`, `lib/data/models/syllable_breakdown.dart`
- **Root Cause**: `SyllableXrayWidget` builds the Thai syllable header by concatenating `initialConsonant + vowelPattern + finalConsonant + toneMark` rather than rendering `syllable.rawSyllable` in valid Thai Unicode sequence, and `SyllableBreakdown` fails to strip `"(implicit 'a')"` before extracting the glyph.
- **Recommended Solution**: Always render `syllable.rawSyllable` (e.g., `ไม่`, `เป็น`, `ไร`) at the top of each X-Ray card using `RichText` character-role coloring, and map `"implicit 'a'"` / `"implicit 'o'"` to clean localized explanations (`"skryté krátke 'a'"` / `"skryté krátke 'o'"`).
- **Verification Method**: Unit test in `test/models/syllable_breakdown_test.dart` and widget test checking that `ไม่เป็นไร` renders `ไม่`, `เป็น`, `ไร` and never `มไ`, `ป็เน`, or `(implicit`.

---

### BUG-006 — Rigid 4-Slot Mismatch, Blind Tile Placement, and Missing Undo in `SyllableLegoGame`
- **Category**: Mini-Game Logic & UX
- **Priority**: P1 — High
- **Confidence**: CONFIRMED (Device Screenshots)
- **Affected Files**: `lib/ui/widgets/games/syllable_lego_game.dart`, `lib/ui/view_models/game_lesson_view_model.dart`
- **Root Cause**: `SyllableLegoGame` hardcodes 4 slots (`Začiatočná`, `Samohláska`, `Koncová`, `Tón`) even when `finalConsonant` or `toneMark` is empty, inserts tapped bank tiles sequentially into slots `0..3` regardless of grammatical role, lacks tap-to-remove on filled slots, and does not indicate which syllable of a multi-syllable phrase is active.
- **Recommended Solution**: Upgrade `SyllableLegoGame` to dynamically render only the active spatial slots for the target `SyllableBreakdown`, enforce role-matched slot placement, add tap-to-remove undo and a reset button, keep the completed word visible during the `"Správne!"` banner, and highlight the active syllable index (`1/3: "maj"`).
- **Verification Method**: Widget test in `test/ui/games_and_tracing_test.dart` verifying 2-part syllables render 2 slots, tapping a placed slot returns the tile to the bank, and multi-syllable prompts display the active syllable index.

---

### BUG-007 — Thai TTS Auto-Play Triggers Only on the First Word Card in a Lesson
- **Category**: Audio / Widget Lifecycle
- **Priority**: P1 — High
- **Confidence**: CONFIRMED (Device testing)
- **Affected Files**: `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/games/story_encounter_game.dart`, `lib/ui/widgets/games/listening_ears_game.dart`
- **Root Cause**: `GameLessonScreen` does not assign a unique `ValueKey` per step (`state.currentIndex`), so Flutter reuses the existing `State` instance across consecutive `WordIntroCard` steps where `ttsServiceProvider.speak()` is only called in `initState()`.
- **Recommended Solution**: Add `key: ValueKey('step_${state.currentIndex}_${currentQuestion.word.id}_${currentQuestion.type.name}')` to the active step widget in `GameLessonScreen`, and trigger auto-play in both `initState()` and `didUpdateWidget()` when `autoPlayThaiOnReveal` is `true`.
- **Verification Method**: Widget test with a mocked `TtsService` advancing through 3 consecutive `WordIntroCard` steps and verifying `tts.speak()` is called 3 times.

---

### BUG-008 — Adventure Map Node Taps Fail During Pulse Animations
- **Category**: UI / Hit-Testing
- **Priority**: P1 — High
- **Confidence**: CONFIRMED (Device testing)
- **Affected Files**: `lib/ui/screens/tabs/adventure_map_tab.dart`
- **Root Cause**: `GestureDetector` is placed inside an animated `Transform` without `HitTestBehavior.opaque`, and background `CustomPaint` scenery layers are not wrapped in `IgnorePointer`.
- **Recommended Solution**: Move `GestureDetector(behavior: HitTestBehavior.opaque)` outside the animation transform with a minimum `88x88 dp` hit target, and wrap all decorative `CustomPaint` layers in `IgnorePointer`.
- **Verification Method**: Widget test tapping node edges and labels in `test/ui/adventure_map_tab_test.dart`.

---

### BUG-009 — Static Top-Right Stroke Arrow (`1 →`) & Detached Dependent Vowels in `CharacterTracingWidget`
- **Category**: Pedagogical UI / CustomPainter
- **Priority**: P1 — High
- **Confidence**: CONFIRMED (Device Screenshots 2 & 4)
- **Affected Files**: `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/services/script_curriculum_service.dart`
- **Root Cause**: `CharacterTracingWidget` draws the red start indicator (`1 →`) at a single hardcoded top-right offset for all characters instead of using per-glyph loop coordinates, and renders combining vowels (`ั`, `ิ`, `ี`, `ุ`, `ู`) without a carrier `อ`.
- **Recommended Solution**: Add normalized stroke waypoints (`List<Offset>`) per character group (bottom-left loop for `จ/ด/บ/ป`, beak-first for `ก/ธ/ภ`, top-left loop for `ข/ค/ง/ร`) in `ScriptCurriculumService`, draw curved guide arrows directly along the glyph stroke, and prepend carrier `อ` (`อั`) for dependent vowels.
- **Verification Method**: Unit and widget tests in `test/ui/games_and_tracing_test.dart` verifying waypoint coordinates and carrier `อ` rendering.

---

### BUG-010 — `RIGHT OVERFLOWED BY 91 PIXELS` & Untranslated Czech/English Text in Alphabet Detail Sheet
- **Category**: Layout / Localization
- **Priority**: P1 — High
- **Confidence**: CONFIRMED (Device Screenshot 4)
- **Affected Files**: `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/services/script_curriculum_service.dart`, `assets/script_curriculum.json`, `lib/utils/language_helper.dart`
- **Root Cause**: Unconstrained `Row` around the `Vysvetlenie` pill in `alphabet_studio_tab.dart` and bilingual raw strings (`"Krátké A uprostřed slabiky / Short A..."`) in the script curriculum data.
- **Recommended Solution**: Wrap the `Vysvetlenie` container in `Expanded` (or use a vertical `Column`), strip all English suffixes, and provide localized Slovak (`sk`) and Czech (`cs`) descriptions.
- **Verification Method**: Widget test rendering the Alphabet detail modal on a `360px`-wide viewport in both `sk` and `cs` locales with zero overflow or English substrings.

---

### BUG-011 — Duplicate Widget Directories (`lib/ui/widgets/` vs. `lib/widgets/`) & Dormant Paywall Code
- **Category**: Architecture / Code Hygiene
- **Priority**: P2 — Medium
- **Confidence**: CONFIRMED (Source archive inspection)
- **Affected Files**: `lib/widgets/*`, `lib/ui/widgets/*`, `lib/ui/screens/paywall_screen.dart`, `lib/services/billing_service.dart`
- **Root Cause**: Iterative agent runs created new widgets in `lib/ui/widgets/` while leaving older or parallel widgets in `lib/widgets/` and legacy paywall files in `lib/ui/screens/`.
- **Recommended Solution**: Consolidate active widgets under `lib/ui/widgets/`, remove redundant `lib/widgets/syllable_builder_widget.dart` after updating imports in `script_study_screen.dart` and `test/widgets/`, and decouple/remove `PaywallScreen`.
- **Verification Method**: `flutter analyze` and `flutter test` with zero unused files or duplicate classes.

---

### BUG-012 — Lesson Queue `.take(5)` Word Repetition & Distractor Selection Edge Cases
- **Category**: SRS / Game Queue Logic
- **Priority**: P2 — Medium
- **Confidence**: CONFIRMED (Code correlation)
- **Affected Files**: `lib/ui/view_models/game_lesson_view_model.dart`, `lib/services/smart_queue_service.dart`
- **Root Cause**: Naive slicing of chapter word lists repeats the first 5 words instead of partitioning all 22 chapter words progressively across nodes in 3–4 word cognitive batches.
- **Recommended Solution**: Partition chapter words by `nodeIndex` and unlearned status (`lastRating == null`) in batches of 3–4 words, always prepending `GameType.wordIntro` before quiz steps and pulling distractors dynamically from the chapter pool.
- **Verification Method**: Unit test in `test/lesson_queue_partition_test.dart` verifying all 22 words of a chapter are covered across nodes without repeating only indices `0..4`.

---

### BUG-013 — Dark Mode Hardcoded Surface Collisions (`1.0:1`) & Low-Class Amber WCAG Failure (`2.70:1`)
- **Category**: Visual Design / Accessibility
- **Priority**: P2 — Medium
- **Confidence**: CONFIRMED (Contrast audit)
- **Affected Files**: `lib/ui/theme/app_theme.dart`, `lib/ui/widgets/games/*.dart`, `lib/widgets/traiyang_consonant_card.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`
- **Root Cause**: Hardcoded `Colors.white`/`Colors.black` in game cards and `#F57C00` Amber on white (`2.70:1` contrast ratio).
- **Recommended Solution**: Replace all hardcoded colors with `ThemeContextX` tokens (`context.themeSurface`, `context.themeTextPrimary`) and adopt the WCAG AA compliant *Traiyang* and X-Ray tokens defined in `DESIGN_SYSTEM.md` (`#C2410C` in Light Mode at `5.18:1`; `#FB923C` on `#1E293B` in Dark Mode at `6.46:1`).
- **Verification Method**: Theme contrast unit test and dark-mode widget pump test.

---

### BUG-014 — Residual Phonetic Warnings (`transcription_warnings.json`) & PUA Glyph Edge Cases
- **Category**: Content Data Quality
- **Priority**: P2 — Medium
- **Confidence**: HIGH CONFIDENCE (Archive inspection: `assets/transcription_warnings.json`, `docs/PUA_GLYPH_REPORT.json`)
- **Affected Files**: `assets/transcription_warnings.json`, `assets/chapters/chapter_*.json`, `docs/PUA_GLYPH_REPORT.json`
- **Root Cause**: Edge-case words or Private Use Area (PUA) codepoints from upstream font/corpus conversion logged during chapter generation.
- **Recommended Solution**: Audit all entries in `assets/transcription_warnings.json` and `docs/PUA_GLYPH_REPORT.json`, normalize any PUA codepoints to standard Unicode Thai (`U+0E00–U+0E7F`), and validate in `test/curriculum_content_validator_test.dart`.
- **Verification Method**: Run `flutter test test/curriculum_content_validator_test.dart` asserting zero PUA characters and valid transcriptions across all 80 chapters.

---

### BUG-015 — Redundant Stacked Action Buttons in Tracing Modal & Missing Service Unit Tests
- **Category**: UI Polish / QA Coverage
- **Priority**: P3 — Low
- **Confidence**: CONFIRMED (Device Screenshot 4 & `test/` inventory)
- **Affected Files**: `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/widgets/games/character_tracing_widget.dart`, `test/services/`
- **Root Cause**: Both `CharacterTracingWidget` (`Pokračovať / Ďalej`) and the modal wrapper (`Hotovo`) render bottom action buttons simultaneously; 9 services in `lib/services/` lack unit test files.
- **Recommended Solution**: Suppress the outer modal's duplicate `Hotovo` button when `CharacterTracingWidget` renders its own action row (`Zmazať` + `Pokračovať`), and add unit tests for untested services in `test/services/`.
- **Verification Method**: Widget test confirming a single primary completion button in the tracing modal, plus `flutter test test/services/`.
