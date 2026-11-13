# Full Application Audit Report

**Project:** Thajčina / Thai Vocab Pro  
**Audited snapshot:** `thai-vocab-pro-smart-srs-main` supplied 12 November 2026  
**Usage evidence:** `1000118072.mp4` (6:01, 30 FPS, 582 × 1280 portrait recording)  
**Audit type:** Static source inspection + video observation; no application execution in this audit session  
**Scope:** Product behavior, UX/UI, learning correctness, architecture, data, reliability, accessibility, security, tests, and delivery

---

## 1. Executive summary

The supplied project is a real Flutter/Dart language-learning application with a meaningful foundation: Riverpod state management, Drift/SQLite persistence, offline vocabulary content, SRS services, audio/TTS, an 80-chapter curriculum, alphabet practice, a story-content model, backup support, and an established test suite.

The most important conclusion is that **the application is further along technically than the historical baseline documents imply, but several learning-integrity and content-completeness problems remain**. The current source has Drift schema v6, separate `Sentences` and `SentenceProgress` tables, a multi-turn dialogue runner, story persistence, and script-mastery services. However, the existence of these components does not mean the full experience is complete or that progression is trustworthy.

### Highest-risk findings

1. **Legacy sentence migration is not wired into startup.** A reconciliation method exists and has a unit test, but the only production code declaration is in `VocabRepository`; no application call site invokes it. Existing v5 installations can therefore retain old sentence pseudo-words in `Words` and `CardProgress` after the new sentence tables are created.
2. **Reading mastery is granted by opening an alphabet detail sheet.** Both consonant and vowel sheet handlers call `_markMastered`, which writes a successful reading-practice result before the learner answers any assessment.
3. **Writing mastery is granted without checking the drawing.** The tracing Continue action marks success and records writing practice even when there are no points, and there is no geometry/stroke-order evaluator.
4. **The story curriculum is mostly metadata.** It declares 320 chapter-node scenes, but only one scene contains dialogue lines and a question. The other 319 have empty dialogue/question lists, so `StoryEncounterGame` falls back to the older vocabulary-choice quiz.
5. **Dark-theme text roles are incomplete.** The dark theme configures only a subset of the Material text styles. Tone-rule controls use inherited/default text styles, and the recording shows very dark selected dropdown values against a dark surface.
6. **The video contains a blank lesson body** from approximately 02:20 to 02:50 while the lesson toolbar remains visible. The cause is not proven from the recording; it needs a deterministic reproduction.
7. **The lock notification obstructs multiple later screens in the recording.** Its text maps to a two-second SnackBar in the adventure-map lock handler. The duration and route-persistence behavior need reproduction; it should not obscure unrelated workflows.

There are also medium-priority issues involving sentence SRS selection, story-node completion ownership, localization, missing biome art assets, chapter content repetition, restoration error reporting, and raw exception messages shown to users.

### Overall assessment

- **Core app foundation:** Established; no framework rewrite is justified.
- **Learning correctness:** Not release-ready until reading/writing mastery and legacy sentence migration are corrected.
- **Story experience:** Not complete as represented by the declared 320-scene structure.
- **Visual consistency:** Brand direction is coherent (dark slate + teal with status colors), but dark-theme text styling and several screen-specific layouts need correction.
- **Reliability/testing:** Tests exist, but this audit session could not rerun them because Flutter and Dart executables are not installed in the available execution environment.
- **Release readiness:** Not established. Treat this snapshot as requiring P1 remediation and a new device-based regression pass.

---

## 2. Project overview

### 2.1 Technology and architecture observed

| Area | Current supplied snapshot |
|---|---|
| Framework | Flutter / Dart |
| Package | `thajcina`, app title `Thai Vocab Pro` |
| State management | `flutter_riverpod` 3.x with `Notifier`, `AsyncValue`, and generated providers |
| Persistence | Drift + SQLite |
| Database schema | `AppDatabase.schemaVersion == 6` |
| Core data | `Chapters`, `Words`, `CardProgress`, `ScriptProgress`, `Sentences`, `SentenceProgress`, `StoryProgress`, `NpcAffinity`, `StoryJournalEntries` |
| SRS | `SrsService` is the live scheduler for word and sentence progress |
| UI structure | `lib/ui/screens`, `lib/ui/widgets`, plus older/shared `lib/widgets` |
| Audio | `flutter_tts`, `just_audio`, audio cache/playback services, sound effects |
| Content | 80 chapter JSON files, script curriculum JSON, story curriculum JSON |
| Backup | Google Drive integration; `CloudBackupService` creates schema version 2 backup data |
| Platforms scaffolded | Android, iOS, web, Linux, macOS, Windows |

The source is organized around screens, view models, services, repositories, Drift data models, and declarative JSON content. Preserve this architecture.

### 2.2 Important source-of-truth documents

| Document | Role / audit treatment |
|---|---|
| `MASTER_APP_SPECIFICATION.md` | Canonical product and architecture specification. Its snapshot facts need reconciliation; the audit addendum at the top of that file supersedes stale implementation-status claims. |
| `IMPLEMENTATION.md` | Story-upgrade implementation strategy and target architecture. Retain as the detailed feature plan, but update statuses as work is completed. |
| `AGENTS.md` | Shared implementation constraints and safety rules for coding agents. Continue following it. |
| `LLM_TASKS_BACKLOG.md` | Existing T01–T10 story-upgrade execution backlog. Retain its task scope; the new `docs/DEVELOPMENT_BACKLOG.md` covers audit remediation and links to overlapping work. |
| `STORY_CURRICULUM_DESIGN.md` | Story bible / narrative design reference. Use for authoring missing scenes; Thai content still requires editorial review. |
| `docs/STORY_UPGRADE_BASELINE.md` | Historical T01 baseline. It describes an earlier v5 code snapshot and is not an accurate status report for the supplied v6 source. |
| `docs/DRAFT_CONTENT_PROPOSALS.md` | Draft content proposals. They are not editorial sign-off and must not be treated as approved Thai copy. |

### 2.3 Current implementation map

| Feature | Main source |
|---|---|
| App bootstrap | `lib/main.dart` |
| Theme | `lib/ui/theme/app_theme.dart`, `lib/ui/theme/theme_provider.dart` |
| Main tabs | `lib/ui/screens/home_screen.dart` |
| Adventure map / node lock | `lib/ui/screens/tabs/adventure_map_tab.dart` |
| Lesson orchestration | `lib/ui/view_models/game_lesson_view_model.dart`, `lib/ui/screens/game_lesson_screen.dart` |
| Vocabulary import / SRS persistence | `lib/data/repositories/vocab_repository.dart` |
| Database | `lib/data/database/app_database.dart` |
| Story content | `lib/data/repositories/story_content_repository.dart`, `assets/story_curriculum.json` |
| Story state | `lib/services/story_service.dart`, `lib/data/models/story_models.dart` |
| Dialogue runner | `lib/ui/widgets/games/multi_turn_dialogue_runner.dart` |
| Alphabet | `lib/ui/screens/tabs/alphabet_studio_tab.dart` |
| Handwriting | `lib/ui/widgets/games/character_tracing_widget.dart` |
| Tone tools | `lib/ui/screens/tone_studio_screen.dart`, `lib/widgets/tone_rule_matrix_widget.dart`, `lib/widgets/tone_discrimination_game_widget.dart` |
| Smart Study | `lib/ui/screens/smart_study_screen.dart`, `lib/services/smart_queue_service.dart` |
| Backup | `lib/services/cloud_backup_service.dart` |
| Toast / notification overlay | `lib/ui/widgets/toast_notification.dart` |

---

## 3. Video analysis

The recording is direct evidence of a portrait Android interaction. It covers the dashboard, settings, matching, alphabet/handwriting, tone tools, Smart Study, and vocabulary category selection. Timestamps below are seconds from the supplied video.

| Time | Screen / interaction | Observation | Assessment |
|---|---|---|---|
| 00:00–00:20 | Dashboard | Dark navy dashboard with chapter/progress card, mascot, and primary navigation. The overall theme is recognizable and fairly consistent. | Good foundation; hierarchy and information density can be refined. |
| 00:20–01:10 | Settings | Settings are grouped into language, appearance, data, learning, notification, and about areas. A Google account/backup area briefly shows a loading indicator. | Verify cloud sign-in loading, empty, success, and error states on-device. |
| 01:20–02:10 | “Spoj dvojice!” matching | Two-column matching tiles are large enough to tap and provide green success feedback. Most content sits in the upper half of the screen, leaving a substantial unused lower region. | Functional interaction is understandable; improve vertical distribution and maintain a predictable feedback area. |
| 02:20–02:50 | Lesson screen | Lesson toolbar remains visible, but the main content area appears blank for an extended period. The user leaves the screen shortly afterward. | **Confirmed video symptom; root cause unverified.** Highest-priority reproduction task. |
| 03:10–04:10 | Alphabet / handwriting | Character detail sheet shows character, pronunciation, explanatory text, generic stroke guide, large canvas, and Clear/Continue actions. The sheet is vertically dense and requires scrolling to reach lower content. | The feature is useful, but instruction specificity, assessment integrity, and sticky actions need work. |
| 04:20–04:50 | Tone tools | Three tabs are visible. In the rule-matrix view, selected dropdown values are very dark on the dark background; tab labels are truncated. In the tone quiz, the prompt is also difficult to read. | Confirmed visual problems; source points to incomplete dark TextTheme roles and non-scrollable tabs. |
| 05:00–05:10 | Alphabet / vowel list | Dense character grid; selected states are visible. | Keep large glyphs and clear selected state; preserve scroll position across tabs. |
| 05:10–05:30 | Smart Study | Flashcard initially appears strongly foreshortened, then settles into its normal face. | Likely a flip-animation frame, not a proven layout defect. Verify animation timing and reduced-motion handling before changing it. |
| 05:30–05:50 | New word / matching | Thai word card includes transcription, translation, audio and syllable breakdown. | Useful learning content; ensure phonetics and Thai typography remain readable at larger text scales. |
| 05:50–06:00 | Category selection | Category list and pinned Start Learning action are visible. The lock notice remains at the bottom of the screen in the recording. | Confirmed obstruction symptom; tie lock feedback to the action and screen that caused it. |
| Throughout | Global chrome | Red diagonal DEBUG ribbon is visible. | Likely a debug-build indicator. Do not hide it in development; verify it is absent from release APK. |
| ~03:20–06:00 | Bottom lock notice | “Dokončite uzol 1 pre odomknutie tohto cvičenia.” appears over several later screens. | The text maps to a SnackBar shown when a locked map node is tapped. Reproduce route behavior and prevent cross-screen obstruction. |

### 3.1 Video limitations

- The video does not show every interaction, error path, or app lifecycle transition.
- The capture is one portrait device/resolution. It does not establish tablet, landscape, smallest-device, or large-font behavior.
- The apparent blank lesson body is a visible symptom only; it does not prove whether the cause is a null question payload, an empty dialogue state, asynchronous loading, or another condition.
- No source-level conclusion should be attached to the Smart Study card foreshortening without checking the animation frame sequence on-device.

---

## 4. Confirmed functional and learning-integrity findings

### 4.1 Legacy sentence reconciliation is not part of startup

`AppDatabase` v6 creates the new sentence/story tables and additional progress columns in `onUpgrade`. `VocabRepository.reconcileLegacySentences()` contains a careful reconciliation path that matches old sentence pseudo-words, copies `CardProgress` into `SentenceProgress`, and only then deletes the old word/progress records.

However, repository-wide reference inspection found no production caller for `reconcileLegacySentences()`; only its declaration and a test reference exist. `main.dart` imports assets and loads the story curriculum but does not call the reconciliation method. This means that a user upgrading from the older importer can retain sentence records in `Words`, where word-only queries and Smart Study can continue to treat them as vocabulary.

**Required disposition:** Add an idempotent, versioned startup migration step. Use stable legacy ID/content mapping where possible, preserve ambiguous rows, and verify that progress is preserved before deleting anything.

### 4.2 Alphabet selection grants reading mastery

`AlphabetStudioTabWidget._showConsonantBottomSheet()` and `_showVowelBottomSheet()` call `_markMastered()` before showing the detail sheet. `_markMastered()` immediately records `isCorrect: true` reading practice and adds the character to the `mastered_characters` preference.

There is no recall question or reading assessment between opening the sheet and recording success. This makes browsing equivalent to passing the assessment.

**Required disposition:** Opening a character sheet may play audio and show explanation, but must not grant mastery. Only an explicit learner answer/assessment event may update reading SRS state.

### 4.3 Handwriting grants mastery without evaluating the drawing

`CharacterTracingWidget` accepts pointer input into `_points`, but the Continue handler marks `_isSuccess`, plays TTS, calls `recordScriptWritingPractice(..., isCorrect: true)`, and returns a successful answer without evaluating the path. The button is enabled even when no drawing was made. `points.length > 10` changes the button color, but does not gate or assess the result.

The current `_TracingPainter` paints a faint reference glyph, a start point and a generic dashed path selected from a few character groups. It does not compare the learner's drawing to a canonical stroke path.

**Required disposition:** Keep the project instruction that Continue remains reachable. A skip/continue action must not create writing-mastery evidence. Record success only after an actual, validated drawing or explicit assessment. Provide a clear non-mastery skip path.

### 4.4 Story curriculum coverage is mostly empty

The supplied `assets/story_curriculum.json` declares:

- 8 acts
- 9 NPCs
- 8 biomes
- 320 chapter-node scenes
- 2 dialogue-line records
- 1 question
- 2 choice records
- 1 journal artifact

A content inspection found that only the first scene (`ch01_node0_arrival_greeting`) contains opening dialogue lines and a question. The remaining 319 scene entries have empty `openingLineIds` and `questionIds`, and no journal artifact. `StoryEncounterGame` intentionally falls back to its vocabulary-choice quiz when a scene has no narrative content. Consequently, the story framework exists, but the declared 320-node story experience is not authored.

`StoryContentRepository.validate()` checks broken references but does not require a scene to contain meaningful content. `load()` does not invoke `validate()` and catches loading errors without propagating a failure state.

**Required disposition:** Add completeness validation and explicit per-node content states (authored, draft, reviewed, playable). Author scene data in act-sized batches, and do not present empty scenes as complete narrative encounters.

### 4.5 Dark theme does not define all text styles

`AppTheme.darkTheme` starts from `GoogleFonts.interTextTheme()` and overrides only selected roles (`displayLarge`, `headlineMedium`, `titleLarge`, `bodyLarge`, `bodyMedium`). Other styles such as `displayMedium` and `titleMedium` are not explicitly assigned dark-mode colors.

`ToneRuleMatrixWidget` uses `DropdownButton` without an explicit `style`, and the tone discrimination screen uses `context.textTheme.displayMedium` for its prompt. The video shows those values/prompts as very dark against dark surfaces.

**Required disposition:** Define the complete text theme for both brightness modes and use semantic `onSurface` / `onSurfaceVariant` colors for dropdowns, labels, prompts, and table text.

### 4.6 Blank lesson body in the video

At 02:20–02:50, the lesson toolbar remains visible while the body appears blank. `GameLessonScreen` includes a fallback `SizedBox.shrink()` for an unhandled question shape; `MultiTurnDialogueRunner` also has a minimal `"..."` fallback when it cannot resolve a current line/question. These are possible investigation points, not a proven root cause.

**Required disposition:** Reproduce with the same chapter/node and capture the active question type, queue index, `GameLessonState`, scene IDs, and widget branch. Add a user-visible loading/error/recovery state rather than allowing a blank body.

---

## 5. Additional functional and technical findings

### 5.1 Sentence SRS is stored but not used to select sentence reviews

`SentenceProgress` and `SrsService.reviewSentence()` exist. However, no `getDueSentences` or `getNewSentences` selector exists in the repository. Node 2 in `GameLessonViewModel` retrieves every chapter sentence and queues each one with non-empty segments. The current queue does not filter `reviewable`, hidden, new, due, or future-review sentences.

**Impact:** Sentence schedule fields do not currently govern when a sentence appears. Re-entering the node can present all sentence exercises again.

### 5.2 Story node completion is triggered inside the dialogue runner

`MultiTurnDialogueRunner._onQuestionResolved()` calls `StoryService.completeNode()` before notifying the parent lesson. The lesson view model also calls `completeNode()` after the full queue finishes. In node 0, the lesson queue can contain multiple `StoryEncounterGame` questions, so the story record and journal unlock can be committed before the entire node queue is complete.

**Impact:** Story progress and journal state can get ahead of the lesson's actual completion. Make the lesson coordinator the single owner of node completion; dialogue resolution should return an outcome rather than commit the whole node.

### 5.3 Lock notification leaks into unrelated screens

The visible notice is produced by `_AdventureChapterNode._onNodeTap()` using `ScaffoldMessenger.of(context).showSnackBar()`. Its code duration is two seconds, but the video shows the same message over multiple later routes. Reproduce this with route changes and rapid taps. Prefer a short local inline locked explanation or a message scoped to the map, and avoid leaving a global SnackBar covering unrelated controls.

### 5.4 Content quality still needs editorial work

Source-data checks on the supplied snapshot found:

- Chapter 23 still contains only two vocabulary records. With `partitionFourWay()` returning empty partitions for later nodes and the view model falling back to `words.take(4)`, the same two records are reused in the later nodes.
- Chapters 11, 12, and 17–21 each contain the same five generic Thai sentences: 35 sentence rows across seven chapters, with repeated instructional context rather than chapter-specific usage.
- PUA characters remain: 27 occurrences across 3 distinct private-use code points (`U+F706`, `U+F708`, `U+F709`). Their semantics must be reviewed before replacement.
- Earlier English title fixes (Chapters 15, 16, 18, 21, 70, 77) and the Chapter 30 Thai spelling correction are present in the supplied JSON snapshot. Do not re-add those as open bugs.

All 450 sentence records currently have segment data and both Slovak/Czech text fields in the JSON inspected. This is a positive improvement compared with the historical baseline.

### 5.5 Story biome art is referenced but absent

All eight biome `backgroundAsset` paths in `assets/story_curriculum.json` resolve to missing files under `assets/story/biomes/`. The `pubspec.yaml` does not bundle an `assets/story/` directory. The existing `WorldSceneryPainter` may still render procedural scenery, but the referenced asset-backed biome art is not present in this snapshot.

### 5.6 Locale coverage is inconsistent

`HomeScreen` displays a fixed Slovak summary string. `ToneStudioScreen` uses fixed Slovak tab/title labels and English quiz feedback, while the tone matrix handles Slovak and English but not a distinct Czech translation. The application has locale-aware helper infrastructure; these screens should use it consistently.

### 5.7 Raw exceptions are displayed to users

`SmartStudyScreen` renders `err.toString()` in its error state. `GameLessonScreen` renders `Error: $err`. This conflicts with the project rule in `AGENTS.md` not to expose raw exception strings. Log diagnostic details internally and show a localized, actionable message.

### 5.8 Content load failure is silent

`StoryContentRepository.load()` catches parse/asset exceptions and only calls `debugPrint`. It does not propagate failure to the initializer, and it does not run its validator. The application can therefore continue with a repository that is not loaded or contains invalid references without a clear story-content error state.

### 5.9 Backup restore can silently skip data

`CloudBackupService.restoreFromBackupModel()` wraps many record deserializations/inserts in empty `catch` blocks. This makes restoration tolerant, but the caller is not given a count or report of skipped records. A user can finish a restore without knowing that part of their data was discarded.

---

## 6. UI/UX and visual-design findings

### Strengths

- The dark navy/slate visual direction is recognizable.
- Teal serves as a clear brand/action color.
- Main navigation is consistent across the dashboard, alphabet, and flashcard areas.
- Matching cards have large hit areas and visible selected/correct feedback.
- Thai glyphs receive prominent display space.
- The word-intro card includes more than a bare word: pronunciation, translation, audio and syllable breakdown are available.
- Success, due, new-card and learned states already have separate theme-extension colors.

### Problems requiring work

- Incomplete dark text styles produce low-contrast text in tone screens.
- Tone Studio's three icon-plus-label tabs truncate on the narrow portrait width.
- Matching content is top-heavy, leaving a large unused lower area.
- The handwriting sheet is dense; the canvas and actions require scrolling.
- The lock SnackBar obscures unrelated later workflows in the recording.
- The DEBUG ribbon is visible in the supplied recording. Verify release-build separation.
- Tone Studio mixes Slovak labels with English prompts/feedback and does not consistently honor the selected locale.
- Some screens use hardcoded colors rather than semantic theme tokens, making cross-theme states harder to maintain.

See `UI_UX_AUDIT.md` for screen-level recommendations and `DESIGN_SYSTEM.md` for reusable tokens and rules.

---

## 7. Performance, resource use, and security

### Performance

No evidence in the supplied video proves a performance regression. The following should be profiled rather than reported as current defects:

- Cold startup time while importing 80 chapter JSON files, seeding script progress, and loading story content.
- Repeated full-chapter sentence and word queries when entering a lesson.
- Large `IndexedStack` retention of all three home tabs.
- Rebuild frequency during handwriting pointer movement and flashcard animations.
- Audio cache/network behavior on slow or offline connections.
- Memory use for story/content models and image assets once biome art is added.

Do not optimize by intuition. Capture startup trace, frame timings, memory, and audio/network traces on a representative low- to mid-range Android device.

### Security and data handling

No confirmed security vulnerability was established from the inspected source. The areas worth verifying are:

- Google Drive OAuth and token lifecycle, including logout/revocation and error handling.
- Backup validation before applying imported records.
- Whether logs or raw exception messages can contain paths, identifiers, or provider details.
- Whether the release build excludes debug-only tooling and debug banners.
- Whether any analytics events include vocabulary answers or personally identifying data.

The current findings are reliability/data-integrity concerns, not a claim of exploitable vulnerabilities.

---

## 8. Testing findings

The repository contains dedicated tests for database migration, vocabulary repository, lesson queue partitioning, story domain, story encounter UI, script mastery, tone widgets, alphabet UI, and Smart Study-related services. This is a positive base.

The historical `docs/STORY_UPGRADE_BASELINE.md` records a prior environment run of 161/161 tests passing with a custom `LD_LIBRARY_PATH`, plus an earlier analyzer deprecation. That report refers to an older v5 snapshot; it is **not** a verification of the current supplied v6 snapshot.

For this audit session:
- `flutter` was not found in the execution environment.
- `dart` was not found in the execution environment.
- No application build or runtime test was executed.
- No test result is claimed for this audit.

The next test pass should focus on the P1 findings first, then add tests for scene-content completeness, sentence due-selection, story completion timing, dark theme contrast, narrow layout, all supported locales, and restore reports.

---

## 9. Product opportunities

### Essential

- Make script reading/writing mastery evidence trustworthy.
- Guarantee safe v5-to-v6 migration for sentence progress.
- Populate the story layer before advertising a 320-node narrative experience.
- Make sentence practice schedule-aware.
- Provide visible, recoverable states for lesson/content loading failures.

### Recommended

- Add a compact “why is this locked?” explanation that points to the prerequisite node.
- Add a visual vocabulary reference layer for concrete nouns/actions, using offline image assets with licensing/size limits.
- Provide a stable, consistent handwriting workspace with per-character reviewed stroke paths.
- Provide more contextual example sentences and a way to revisit them outside the fixed lesson node.
- Offer a short optional pronunciation/speaking practice mode, reusing existing audio/pronunciation services only after validating offline behavior and permissions.

### Future / optional

- More advanced listening modes with slow/normal playback and minimal text cues.
- A learner-facing progress history for words, sentences, and script characters.
- An optional exportable learning report, keeping private content local by default.

See `FEATURE_ROADMAP.md` for value, dependencies, complexity, risks, and acceptance criteria.

---

## 10. Recommended implementation sequence

1. **M00 — Protect learner data and mastery integrity:** wire legacy sentence reconciliation; stop false reading/writing mastery.
2. **M01 — Repair broken runtime states:** reproduce the blank lesson screen; ensure no empty widget branch is presented as a valid screen.
3. **M02 — Complete story readiness:** validate scene completeness, author content in act-sized batches, and centralize node completion.
4. **M03 — Restore sentence SRS behavior:** due/new selection and hidden/reviewable filtering.
5. **M04 — Theme, layout, and localization:** complete dark TextTheme roles; fix Tone Studio tabs and locale handling; scope locked feedback.
6. **M05 — Content QA and asset readiness:** Chapter 23, repeated sentences, PUA review, and biome art.
7. **M06 — Reliability and release verification:** user-safe errors, backup restore report, regression tests, and release APK smoke test.

Tasks with different data ownership can be done in separate branches/worktrees. Do not parallelize database migration, the sentence importer, and backup model changes in the same working tree.

---

## 11. Files created and updated

Created in `docs/`:

- `AUDIT_REPORT.md`
- `UI_UX_AUDIT.md`
- `BUG_REGISTER.md`
- `FEATURE_ROADMAP.md`
- `DEVELOPMENT_BACKLOG.md`
- `IMPLEMENTATION_RULES.md`
- `TESTING_STRATEGY.md`
- `DESIGN_SYSTEM.md`
- `PROJECT_STATUS.md`
- `AUDIT_INDEX.md`

Updated:

- `MASTER_APP_SPECIFICATION.md` — current-snapshot audit addendum at the top; older design decisions remain intact.
- `README.md` — links to the documentation index.

No Dart source, generated files, database schema, dependency versions, build workflows, or JSON content were modified.

---

## 12. Important approvals / editorial decisions

1. Confirm that the intended product promise still includes a fully authored story across all 320 chapter-node scenes. If yes, approve act-by-act authoring as a release requirement.
2. Approve the policy that opening a character detail sheet never grants mastery; explicit assessment is required.
3. Approve keeping handwriting Continue accessible while separating “skip” from successful writing evidence.
4. Approve a reviewed PUA inventory rather than automatic replacement.
5. Approve a visual vocabulary asset pipeline only after storage budget and image licensing are agreed.

---

## 13. Audit limitations

- This was a source-and-video audit, not a runtime audit. No APK was built, installed, profiled, or interacted with by the auditor.
- The source archive has no `.git` directory; there was no original commit history or working-tree diff to inspect.
- The video is a single portrait recording. Other device sizes, orientations, accessibility settings, and network states remain unverified.
- The blank lesson symptom and cross-route SnackBar behavior require manual reproduction.
- Thai language content, tone-rule correctness, and handwriting stroke paths require review by a qualified Thai-language/editorial reviewer. The report does not certify linguistic correctness.
- Security review was source-level only; no dynamic analysis, dependency audit, or penetration test was run.
- Existing baseline test results are historical documentation, not a current test run.

**Audit disposition:** The project has a sound foundation and can be improved incrementally. Do not rewrite the framework. Fix learning-integrity/data issues first, establish story-content completeness, and then polish visual consistency and product completeness.
