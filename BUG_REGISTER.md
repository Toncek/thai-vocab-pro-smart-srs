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
