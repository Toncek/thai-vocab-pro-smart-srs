# Testing Strategy and Release Verification

**Project:** Thajčina / Thai Vocab Pro  
**Framework:** Flutter/Dart + Riverpod + Drift/SQLite  
**Purpose:** Define repeatable quality gates for audit remediation and future feature work.

---

## 1. Test philosophy

The application stores learner progress and teaches a language. A visually correct widget is not enough: tests must verify that data changes only when a real learning event occurs, that migrations preserve existing state, that all lesson question types are renderable, and that offline workflows remain available.

The test suite should be layered. Use small fast tests for domain rules, database fixtures for persistence, widget tests for user-visible state, and device-level flows for audio, navigation, permissions, and release behavior.

The existing tests in the snapshot are a useful starting point. The historical `docs/STORY_UPGRADE_BASELINE.md` records 161/161 tests passing in an earlier environment, but that result is not a test run of the supplied v6 snapshot. Flutter/Dart were not installed in the audit execution environment; no new build or test result is claimed here.

---

## 2. Unit tests

### 2.1 Content and scene validators

Cover:
- Every chapter JSON parses.
- Chapter IDs are unique and remain 1–80.
- Content IDs are stable/unique.
- All words and sentences have expected locale fields.
- Every sentence playable in a word-bank game has reviewed `segments`.
- No Thai segmentation is inferred by splitting on spaces.
- Story act chapter assignment has no duplicate/missing chapter IDs.
- Scene line/question/choice/NPC/act/artifact references all resolve.
- Playable scene has required narrative content; practice-only is explicit.
- Every referenced required asset exists.
- PUA occurrences are inventoried and undocumented additions fail validation.

### 2.2 SRS and selection

Test `SrsService` and repository selection for:
- New word, due word, future word, hidden word.
- New sentence, due sentence, future sentence, hidden/unreviewable sentence.
- Correct and incorrect ratings.
- Repeated review / lapse handling.
- Sentence review updates only `SentenceProgress`.
- Word review updates only `CardProgress`.
- Time boundary and local date behavior.

### 2.3 Script mastery

Required cases:
- Missing `ScriptProgress` never implies mastery.
- Reading-only mastery does not satisfy full mastery.
- Writing-only mastery does not satisfy full mastery.
- Opening alphabet detail has no progress side effect.
- Audio replay has no progress side effect.
- Skip/Continue without a writing submission has no writing mastery side effect.
- Incorrect assessment does not increment mastery.
- A validated success changes only the assessed character/channel.
- Phonetic support levels are predictable from the documented threshold and preference override.

### 2.4 Lesson partition and state machine

Test partition lengths:
`0, 1, 2, 3, 4, 5, 7, 16, 17, 20, 25, 30`.

Verify:
- Every vocabulary record appears in exactly one planned partition where the four-node contract requires coverage.
- Empty chapters show an explicit empty state.
- Small chapters do not silently repeat the same records without a product decision.
- Each `LessonQuestion` subtype dispatches to a widget.
- Retry clones mark `passedOnFirstTry` false and preserve domain identity.
- A correct answer advances once; an incorrect answer follows the configured retry path.
- The current index cannot exceed queue bounds.

### 2.5 Tone calculation

Test all supported combinations of:
- consonant class,
- live/dead syllable,
- short/long vowel,
- tone mark.

Explicitly test unusual/unsupported combinations and ensure they are not silently mapped to a misleading result. Tone correctness should be reviewed by a qualified Thai-language expert.

---

## 3. Database and migration tests

### Required fixtures

1. Fresh empty DB -> create all tables.
2. Historical v5 DB -> v6 schema.
3. v5 DB containing normal words and CardProgress.
4. v5 DB containing sentence pseudo-words and CardProgress.
5. Duplicate Thai strings / ambiguous sentence match.
6. Unmatched legacy sentence-like row.
7. Partially migrated DB.
8. Run migration twice.

### Assertions

- Chapter and word IDs remain unchanged.
- Word progress rows are byte/field-equivalent for unaffected words.
- Matched sentence progress retains `easeFactor`, `interval`, `repetitions`, `nextReviewDate`, `lastRating`, `lastReviewedAt`, `lapseCount`, and `isHidden`.
- No orphan `CardProgress` or invalid foreign key is created.
- Ambiguous rows are preserved and reported.
- Migration marker/version is only set after successful completion.
- Transaction rollback restores all affected data after injected failure.

---

## 4. Integration tests

### 4.1 App initialization

- Clean install imports chapter and script content.
- Story content load is awaited/validated before the map offers story actions.
- Missing/corrupt story data returns a safe, recoverable state.
- Database migration runs before learner-facing repository reads.
- Initialization is not run twice due to provider recreation.

### 4.2 Lesson flow

- Start a chapter node from map.
- Complete each game type.
- Check that word/sentence SRS updates go to correct table.
- Check node completion occurs only after entire node queue finishes.
- Check affinity/journal/rewards are applied once.
- Exit mid-dialogue; resume at stored turn.
- Test missing scene content and verify explicit fallback/error state.
- Assert no blank lesson body.

### 4.3 Backup/restore

- Create v2 backup with all progress types and preferences.
- Restore v1 backup using documented compatibility.
- Restore valid v2 backup.
- Restore partially corrupted backup and verify partial-restore report.
- Verify completed node list uses a string list and canonical settings keys.
- Verify a restore does not mark itself fully successful if important records were skipped.

### 4.4 Offline behavior

- Airplane mode after first install.
- Study vocabulary and sentences.
- Navigate alphabet, tone rules, and story content.
- Audio/TTS unavailable state.
- Cloud backup unavailable state.
- No core lesson should require a network image or network-only content.

---

## 5. Widget tests

### Theme coverage
For each screen/component changed:
- Light theme.
- Dark theme.
- Theme switch during use if supported.

### Locale coverage
At minimum:
- Czech `cz`.
- Slovak `sk`.
- English `en`.

Assert there is no unintended mixed-language UI in Tone Studio, dashboard summaries, dialogs, or feedback.

### Required widgets
- `AlphabetStudioTabWidget`: opening character detail does not grant reading mastery.
- `CharacterTracingWidget`: skip does not grant writing mastery; Clear resets; accepted validation records progress.
- `ToneRuleMatrixWidget`: dropdown selected and menu text readable in dark theme.
- `ToneDiscriminationGameWidget`: prompt and feedback contrast and locale.
- `MatchPairsGame`: long translations, progress, mismatch, completion.
- `GameLessonScreen`: each question type and unexpected state.
- `MultiTurnDialogueRunner`: line/question state, retries, no early node completion.
- `SmartStudyScreen`: loading, empty, error, flip, answer rating, exit dialog.
- Adventure map: lock feedback and route changes.
- Backup settings: loading/success/partial failure.

### Accessibility widget checks
- Semantics labels for icon-only buttons.
- Minimum touch target dimensions.
- Selected state and progress exposed semantically.
- Text scaling 1.0×, 1.5×, 2.0×.
- No clipped or offscreen critical action.

---

## 6. End-to-end/manual scenarios

| Scenario | Steps | Expected result |
|---|---|---|
| First launch | Install clean app, complete onboarding, open map | No unresolved asset/story crash; loading ends in valid screen |
| Existing-user upgrade | Install v5 fixture, launch v6 build | Word and sentence progress preserved; no legacy pseudo-word leak |
| Node lock | Tap node whose prerequisite is incomplete, navigate to another tab | Clear prerequisite explanation; no stale overlay covers next screen |
| Chapter lesson | Start each node, answer correct/incorrect, exit/resume | Correct queue, progress and state; no blank screen |
| Sentence lesson | Start sentence practice twice | Due/new logic controls selection; no every-time repetition |
| Alphabet reading | Open detail, play audio, leave; then perform reading quiz | Browsing does not grant mastery; assessed response updates reading SRS |
| Handwriting | Open tracing, skip; repeat with actual drawing | Skip does not grant mastery; validated attempt follows assessment policy |
| Tone Studio | Open all tabs in dark mode, narrow screen, each supported locale | Full contrast, full labels, consistent language |
| Smart Study | Flip, replay audio, rate cards, hide card, save/exit | Stable card, correct SRS state, actions visible |
| Backup | Create backup, restore, inject malformed row | User receives complete/partial result; no silent false success |
| Release artifact | Install release APK | No DEBUG ribbon, no dev-only controls, core offline path works |

---

## 7. Device and viewport matrix

At minimum test:

| Target | Configuration |
|---|---|
| Compact portrait | 360 × 640 dp |
| Reference portrait | 582 × 1280 capture-equivalent; actual device dp must be recorded |
| Common portrait | 412 × 915 dp |
| Landscape phone | Small width and short height |
| Tablet | At least one medium Android tablet |
| Text scale | 1.0×, 1.5×, 2.0× |
| Theme | Light and dark |
| Accessibility | TalkBack, reduced motion, large display/text where available |
| Connectivity | Online, slow network, offline |
| Audio | Normal volume, silent, TTS unavailable, audio cache miss |

The recording has 582×1280 encoded pixels; do not treat that as density-independent dp. Record actual device model, OS, density, and dp viewport during manual verification.

---

## 8. Performance and stability checks

Capture rather than guess:
- Cold start duration and startup CPU work.
- Chapter import time and UI responsiveness.
- Memory after navigating all three home tabs.
- Frame timings for pointer tracing, card flip, map scroll, and matching animation.
- Audio cache hit/miss and offline behavior.
- Database query duration for large chapter/sentence selection.
- Release APK size before/after new image assets.

Acceptance targets should be set after a baseline on a representative low- to mid-range Android device. Do not create arbitrary numerical thresholds without measuring.

---

## 9. Build and command checklist

Run in the repository root with the supported toolchain:

```bash
flutter --version
dart --version
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

For Drift schema edits:

```bash
dart run build_runner build --delete-conflicting-outputs
```

For Android release verification:

```bash
flutter build apk --release
```

For any command that fails:
- preserve full command and exit code,
- classify environment failure separately from source failure,
- do not claim tests passed,
- do not “fix” the result by weakening or removing tests.

---

## 10. Release readiness criteria

A release may be marked **Ready** only when:
- All P1 issues are closed or explicitly accepted with owner and mitigation.
- P2 issues are closed or have an approved deferral and visible limitation.
- v5→v6 migration and backup/restore data-preservation tests pass.
- Script mastery cannot be earned by browsing or skipping.
- Story content is complete for all nodes sold/promised as story, or the UI/spec explicitly distinguishes practice-only nodes.
- No blank lesson state is possible.
- Dark theme and key screens pass contrast/layout checks.
- Supported UI locales are consistent.
- Clean-install and upgrade release APKs are manually verified.
- No unresolved required asset path remains.
- Thai content/stroke/tone changes have editorial sign-off.
- Actual test/build commands and artifact version are recorded.

Final status must be one of:
- **Ready** — all mandatory criteria pass.
- **Conditionally ready** — accepted, documented risks remain.
- **Not ready** — any critical data, mastery, blank-screen, or release gate remains open.

---

## 11. Merged Regression Checks (360×640 Viewport, Tracing & Mini-Games)

- **Constrained Mobile Viewport (`360x640` @ `1.0x` DPR):** Widget tests for `GameLessonScreen`, `WordIntroCard`, `SyllableLegoGame`, `CharacterTracingWidget`, `AlphabetStudioTabWidget` (including character detail modal), and `AdventureMapTabWidget` must execute with `tester.view.physicalSize = const Size(360, 640); tester.view.devicePixelRatio = 1.0;` in both `sk`/`cs` locales and Light/Dark themes with zero `RenderFlex` overflow exceptions.
- **Tracing Scroll-Lock & Waypoints:** Mount `CharacterTracingWidget` inside a `SingleChildScrollView`, execute `tester.drag(find.byType(CharacterTracingWidget), const Offset(0, 120))`, assert `scrollController.offset == 0.0` with recorded stroke points > 1, and verify distinct waypoints (`ก`, `จ`, `ข`) plus carrier `อ` on dependent vowels (`ั` → `อั`).
- **Syllable X-Ray, Forge & Multi-Card TTS:** Assert `SyllableBreakdown` strips `"(implicit 'a')"` and computes `isLiveSyllable` / `vowelSpatialZone`; assert `SyllableXrayWidget` renders `ไม่เป็นไร` in valid Unicode sequence; assert 2-part syllables (`ขอ`) show 2 slots in `SyllableLegoGame` with tap-to-undo; and assert `TtsService.speak()` fires on every consecutive `WordIntroCard` step.
- **Remaining Unit & ViewModel Coverage Targets:** `test/services/achievements_service_test.dart`, `test/services/chapter_selection_service_test.dart`, `test/ui/view_models/game_lesson_view_model_test.dart`, and `test/ui/view_models/smart_study_view_model_test.dart`.
