# DEVELOPMENT_BACKLOG.md — Thajčina Authoritative Development Backlog

> **Document Version:** 2.0  
> **Status:** Active (Single Source of Truth for Remaining Development Work)  
> **Owner:** Technical, Product & QA Leads  
> **Last Audited:** 2026-11-23 (reconciles Audit A `AUD-001..021`, Audit B `TRC-001..REL-003`, and remaining Gen 1 `T01..T10` work; `M00`–`M08` release blockers complete)  
> **Related Docs:** [LLM_TASKS_BACKLOG.md](LLM_TASKS_BACKLOG.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md) · [TESTING_STRATEGY.md](TESTING_STRATEGY.md)

---

## Backlog Rules & Priority Definitions

- **One Backlog:** Every remaining bug fix, architectural refactor, content task, and test addition lives **exclusively here** under `TASK-001`..`TASK-027`.
- **Priorities:** `P0` = Release/data/runtime blocker · `P1` = Major functional/accessibility/content defect · `P2` = Important quality, UX, localization, or test improvement · `P3` = Optional polish or exploratory product item.
- **Completed Tasks Removed:** Verified implemented tasks (`AUD-001`, `AUD-002`, `TRC-001`, `LES-001`, `MAP-001`, `MAP-002`, `DES-003` overflow fix, `AUD-001`/`AUD-002` audio lifecycle & voice test, `ONB-001`, `QUE-001`, `XRY-001`, `GAM-002`, `T01`, `T03`, `T04`) have been graduated to Section 10 so active TODOs stay accurate.

---

## Quick Index by Milestone

| Milestone | Theme | Task IDs | Top Priority |
|---|---|---|---|
| **M00** | Data Integrity, Tracing Guides & Backup Safety | `TASK-001`, `TASK-002`, `TASK-003` | `DONE` |
| **M01** | Lesson Runtime Stability & Mini-Game Fluency | `TASK-004`, `TASK-005`, `TASK-006` | `DONE` |
| **M02** | Story Content Authoring & State Centralization | `TASK-007`, `TASK-008`, `TASK-009` | `DONE` |
| **M03** | Sentence SRS & OBEC Script Progression | `TASK-010`, `TASK-011`, `TASK-012` | `DONE` |
| **M04** | Visual System, Dark Mode Contrast & Localization | `TASK-013`, `TASK-014`, `TASK-015` | `DONE` |
| **M05** | Curriculum Corpus QA, PUA Cleanup & Biome Art | `TASK-016`, `TASK-017`, `TASK-018` | `DONE` |
| **M06** | Architecture Deduplication & Canvas Performance | `TASK-019`, `TASK-020`, `TASK-021` | `DONE` |
| **M07** | Test Coverage & Post-V2 Exploratory Features | `TASK-022`..`TASK-026` | `DONE (except optional P3 exploration)` |
| **M08** | Release APK Parity & Final Sign-Off | `TASK-027` | `DONE` |

---

## 1. Milestone M00 — Data Integrity, Tracing Guides & Backup Safety

### TASK-001: Curated Per-Character Tracing Stroke Paths & Modal Action Polish
- Status: DONE
- Priority: P2
- Category: UX
- Scope: Upgrade `CharacterTracingWidget` from heuristic glyph-group start points to curated per-character directional guide paths and streamline modal action ergonomics.
- Problem: Scroll-lock (`NeverScrollableScrollPhysics`), `อ` carrier, and skip-no-mastery are fixed, but stroke guides still use heuristic bounding-box start points (`BUG-020`) and stacked modal action buttons (`BUG-021`).
- Expected outcome: Each supported Thai consonant/vowel renders curated stroke start/waypoint indicators cleanly without redundant modal controls.
- Implementation requirements:
  - Preserve `Listener` + `NeverScrollableScrollPhysics` + `enableDrag: false` + `อ` carrier + `StrokeAssessment.evaluate` gating.
  - Add curated stroke coordinate/direction metadata for Thai script entries in `CharacterTracingWidget` / script data.
  - Consolidate redundant bottom action controls inside the Alphabet Studio tracing modal.
- Acceptance criteria:
  - [x] Start indicators (`1`) and arrows (`➔`) reflect curated per-glyph paths (`lib/data/models/thai_stroke_guide.dart`, `lib/ui/widgets/games/character_tracing_widget.dart`).
  - [x] Skipping still calls `onAnswer(false)` and never records writing mastery.
  - [x] Modal fits cleanly at `360x640` without redundant action bars (`lib/ui/screens/tabs/alphabet_studio_tab.dart`, `test/ui/alphabet_studio_tab_test.dart`).
- Dependencies: NONE
- Verification: Widget tests covering stroke guides, skip behavior, and `360x640` layout (`flutter analyze && flutter test`).
- Source: Audit A `AUD-003`, Audit B `TRC-002`, `BUG-020`, `BUG-021`.

### TASK-002: Structured Backup Restore Error Reporting in `CloudBackupService`
- Status: DONE
- Priority: P1
- Category: BUG
- Scope: Replace silent `catch (_) {}` blocks in `lib/services/cloud_backup_service.dart` with structured restore diagnostics.
- Problem: Malformed records during JSON/cloud restore are silently dropped without surfacing skipped-item counts (`BUG-008`).
- Expected outcome: Backup restore returns a typed restore report (`restoredCount`, `skippedCount`, `warnings`) displayed safely in UI without raw stack traces.
- Implementation requirements:
  - Audit and replace all empty `catch (_) {}` blocks in `cloud_backup_service.dart` (`:151-216`, `:282`, `:324`, `:368`).
  - Preserve transaction atomicity and existing non-corrupt learner rows.
  - Surface localized warning summary when partial restores skip invalid items.
- Acceptance criteria:
  - [x] Zero empty `catch (_) {}` blocks remain in `CloudBackupService`.
  - [x] Partial backup fixtures report exact skipped counts rather than failing silently.
- Dependencies: NONE
- Verification: Add malformed/partial restore cases to `test/services/cloud_backup_service_test.dart` (`flutter test`).
- Source: Audit A `AUD-015`, `BUG-008`.

### TASK-003: Manual Curriculum Re-Sync Action & Seeding Telemetry in `AboutScreen`
- Status: DONE
- Priority: P2
- Category: FEATURE
- Scope: Expose a safe manual curriculum re-sync trigger in `AboutScreen` using idempotent `VocabRepository` seeding.
- Problem: Startup checks `synced_content_version` automatically, but learners/testers lack an explicit recovery button to re-run idempotent seeding if assets appear stale.
- Expected outcome: Settings/About provides a localized "Re-sync vocabulary/story data" action that preserves `CardProgress`/`SentenceProgress` and reports completion cleanly.
- Implementation requirements:
  - Wire an idempotent `insertOnConflictUpdate` refresh trigger in `VocabRepository` (`resyncFromAssets()`) without deleting user progress tables.
  - Show localized progress and summary feedback via `AppTexts` (`AboutScreen`).
- Acceptance criteria:
  - [x] Triggering re-sync updates curriculum rows while preserving existing SRS progress.
  - [x] Zero raw exception details leaked on sync error; inline success feedback displayed with updated version.
- Dependencies: NONE
- Verification: Unit & widget tests in `test/ui/about_resync_test.dart` and `test/widget_test.dart` (`flutter test`).
- Source: Audit B `PRF-001` (remaining UI control).

---

## 2. Milestone M01 — Lesson Runtime Stability & Mini-Game Fluency

### TASK-004: Replace Blank `SizedBox.shrink()` Fallback & Raw Exception Strings in Lesson/Study UI
- Status: DONE
- Priority: P0
- Category: BUG
- Scope: Eliminate silent blank states and raw exception leakage in `GameLessonScreen` and `SmartStudyScreen`.
- Problem: `GameLessonScreen:326` falls back to `const SizedBox.shrink()` (`BUG-002`) and renders `Text('Error: $err')` at `:207`, while `SmartStudyScreen:103` renders `err.toString()` (`BUG-018`).
- Expected outcome: All unexpected states render a friendly, localized recovery panel with Retry and Back actions.
- Implementation requirements:
  - Replace `SizedBox.shrink()` fallback in `GameLessonScreen` with a recoverable error/empty widget.
  - Log diagnostics internally while presenting localized `AppTexts` messages (`sk`/`cz`/`en`) instead of raw `$err` / `err.toString()`.
- Acceptance criteria:
  - [x] No raw exception text appears in `GameLessonScreen` or `SmartStudyScreen`.
  - [x] Unmapped question states show recoverable Retry/Exit UI instead of a blank body.
- Dependencies: NONE
- Verification: Widget tests simulating ViewModel error/empty state transitions (`flutter test`).
- Source: Audit A `AUD-004`, `AUD-014`, `BUG-002`, `BUG-018`.

### TASK-005: Multi-Syllable `1/N` Stepper & Accessibility Polish in `SyllableLegoGame`
- Status: DONE
- Priority: P1
- Category: UX
- Scope: Extend the existing Spatial Compass `SyllableLegoGame` to handle multi-syllable words step-by-step (`1/N`) with semantic colors and small-screen scroll safety.
- Problem: `_buildSpatialCompass` and tap-to-undo exist, but `SyllableLegoGame` only drills `_syllables.first` (`BUG-009`) and uses raw `Colors.grey`/`Colors.orange` on unconstrained `Column` (`Spacer()`).
- Expected outcome: Multi-syllable Thai words step cleanly from syllable `1` to `N` (`1/N` indicator) using responsive scrollable layout and theme tokens.
- Implementation requirements:
  - Iterate `_syllableIndex` across all parsed word syllables when `syllables.length > 1`.
  - Replace raw `Colors.grey`/`Colors.purple` accents with semantic `ThemeExtension` / `Theme.of(context).colorScheme` tokens (`TASK-013`).
  - Ensure layout fits `360x640` safely without `Spacer` overflow.
- Acceptance criteria:
  - [x] Multi-syllable word advances cleanly `1/N` -> `N/N` with audio playback.
  - [x] Renders with zero RenderFlex overflow at `360x640`.
- Dependencies: `TASK-013` (for final contrast tokens)
- Verification: Widget test on 2+ syllable Thai word at `360x640` in `test/ui/games_and_tracing_test.dart` (`flutter test`).
- Source: Audit B `LEG-001` (remaining work), `BUG-009`.

### TASK-006: Mini-Game Phonetics Audit, Audio Replay & `MatchPairsGame` Vertical Balance
- Status: DONE
- Priority: P3
- Category: UX
- Scope: Verify phonetic visibility consistency across all 6 quiz games and tighten vertical spacing in `MatchPairsGame`.
- Problem: `ListeningEarsGame` intentionally challenges listening before reveal (verify/document behavior after answer), and `MatchPairsGame` leaves excessive empty vertical space on taller phones (`BUG-023`).
- Expected outcome: Consistent post-answer phonetic/audio feedback across all mini-games and balanced `MatchPairsGame` layout across compact and tall screens.
- Implementation requirements:
  - Verify `showPhoneticsInGames` & TTS replay across `MatchPairsGame`, `StoryEncounterGame`, `SyllableLegoGame`, `CharacterTracingWidget`, `SentenceWordBankGame`, and `ListeningEarsGame` (revealing phonetic reinforcement after answering where audio-first).
  - Refine `MatchPairsGame` vertical spacing/flex alignment.
- Acceptance criteria:
  - [x] Balanced visual spacing on `360x640` and standard tall viewports via `LayoutBuilder` + `ConstrainedBox`.
  - [x] Post-answer phonetic reveal and audio replay verified in `ListeningEarsGame` respecting `showPhoneticsInGames`.
- Dependencies: NONE
- Verification: Widget tests in `test/ui/games_and_tracing_test.dart` (`flutter test`).
- Source: Audit A `AUD-018`, Audit B `GAM-001` verification, `BUG-023`.

---

## 3. Milestone M02 — Story Content Authoring & State Centralization

### TASK-007: Centralize `storyService.completeNode()` in `GameLessonViewModel`
- Status: DONE
- Priority: P1
- Category: ARCHITECTURE
- Scope: Remove direct persistence side-effects from `MultiTurnDialogueRunner` so node completion is owned atomically by `GameLessonViewModel`.
- Problem: `MultiTurnDialogueRunner:111-116` invokes `storyServiceProvider.completeNode()` inside `_onQuestionResolved()`, splitting state transitions across UI widget and ViewModel (`BUG-006`).
- Expected outcome: `MultiTurnDialogueRunner` emits a completion callback/result only; `GameLessonViewModel` commits node completion, journal unlocks, and affinity updates together once the lesson step succeeds.
- Implementation requirements:
  - Remove `completeNode()` call from `MultiTurnDialogueRunner`.
  - Commit story node completion once in `GameLessonViewModel` alongside lesson completion state.
- Acceptance criteria:
  - [x] Replaying or cancelling mid-lesson does not prematurely mark story completion.
  - [x] Existing `test/story_encounter_ui_test.dart` passes and verifies callback behavior.
- Dependencies: NONE
- Verification: Unit/widget tests for `MultiTurnDialogueRunner` and `GameLessonViewModel`.
- Source: Audit A `AUD-006`, `BUG-006`.

### TASK-008: Startup Story Load Error Surfacing & `validate()` Execution
- Status: DONE
- Priority: P1
- Category: BUG
- Scope: Stop swallowing exceptions in `StoryContentRepository.load()` and run `validate()` at load time with recoverable diagnostics.
- Problem: `lib/data/repositories/story_content_repository.dart:43-45` silently swallows errors and `lib/main.dart` never invokes `validate()` (`BUG-007`).
- Expected outcome: Story repository tracks explicit load/validation status; debug/test builds fail fast on invalid references while release UI degrades gracefully with localized notice instead of silent blank scenes.
- Implementation requirements:
  - Expose typed load/validation state in `StoryContentRepository`.
  - Run `validate()` after JSON decode and surface structured errors in debug assertions / safe fallback UI.
- Acceptance criteria:
  - [x] Corrupt story asset JSON produces deterministic validation errors rather than silent failure.
- Dependencies: NONE
- Verification: Unit tests in `test/story_domain_test.dart`.
- Source: Audit A `AUD-005`, `BUG-007`.

### TASK-009: Author Multi-Turn Story Scenes Across `assets/story_curriculum.json` (Chapters 1–80)
- Status: DONE
- Priority: P0
- Category: FEATURE
- Scope: Populate the remaining `319` empty story scene shells across Acts I–VIII (`ch01`..`ch80`) following [STORY_CURRICULUM_DESIGN.md](STORY_CURRICULUM_DESIGN.md).
- Problem: Only `ch01_node0_arrival_greeting` had dialogue, questions, choices, and artifacts; all other `319` scenes were empty shells (`BUG-001`).
- Expected outcome: Every active chapter scene in `assets/story_curriculum.json` contains reviewed Thai dialogue lines, Czech/Slovak/English translations, `czph`/`skph` phonetics, choices, and journal artifacts aligned to its chapter vocabulary.
- Implementation requirements:
  - Author scenes in batches aligned to the 8-act NPC cast (`Mali`, `Dao`, `Niran`, `Khun Somchai`, `Lek`, `Preecha`, `Dr Kanya`, `Boonmee`, `Anong`, `Phra Arun`).
  - Incorporate validated draft proposals from [docs/DRAFT_CONTENT_PROPOSALS.md](docs/DRAFT_CONTENT_PROPOSALS.md) after native/qualified Thai editorial sign-off.
  - Validate zero broken IDs and zero PUA Unicode characters (`test/curriculum_content_validator_test.dart`).
- Acceptance criteria:
  - [x] `assets/story_curriculum.json` populates all `320 / 320` scenes across Chapters 1–80 (`populatedSceneCount == 320` and `emptySceneCount == 0` verified in `test/story_domain_test.dart`; Node 2 prioritization updated in `lib/ui/view_models/game_lesson_view_model.dart`).
  - [x] Dialogue lines, translations (`cz`/`sk`/`en`/`th`), `czph`/`skph` phonetics, and `80` artifacts grounded in verified chapter corpus (`StoryContentRepository.validate()` reports `0` errors).
  - [x] `test/curriculum_content_validator_test.dart` passes.
- Dependencies: `TASK-008`, `TASK-016`, `TASK-017`
- Verification: `test/curriculum_content_validator_test.dart` + manual walkthrough of each act's vertical slice.
- Source: Audit A `BUG-004`, Gen 1 `T07` remainder, `BUG-001`.

---

## 4. Milestone M03 — Sentence SRS & OBEC Script Progression

### TASK-010: Schedule-Aware `SentenceProgress` Selection in `GameLessonViewModel`
- Status: DONE
- Priority: P1
- Category: FEATURE
- Scope: Drive `SentenceQuestion` selection via `SentenceProgress` SRS intervals instead of static chapter slicing.
- Problem: `GameLessonViewModel:271-287` pulls chapter sentences directly without querying due/new/reviewable state in `SentenceProgress` (`BUG-005`).
- Expected outcome: Node 2 and review sessions prioritize due `SentenceProgress` rows, introduce new sentences proportionally, and record SM-2 interval updates after answers.
- Implementation requirements:
  - Query due and unlearned chapter sentences via `VocabRepository` / `SrsService`.
  - Record sentence review outcomes cleanly in `SentenceProgress`.
- Acceptance criteria:
  - [x] Due sentences appear ahead of already-scheduled future sentences.
  - [x] Answering a `SentenceQuestion` updates `SentenceProgress` next-review timestamp.
- Dependencies: NONE
- Verification: Unit tests for `GameLessonViewModel` & `VocabRepository` sentence SRS (`TASK-023`).
- Source: Audit A `AUD-007`, `BUG-005`.

### TASK-011: Complete OBEC 4-Stage Gating & Gor Gai Anchors in Alphabet Studio
- Status: DONE
- Priority: P2
- Category: FEATURE
- Scope: Implement progressive 4-stage Thai script unlocking and Gor Gai reference anchors (`ก ไก่`, `ข ไข่`, etc.) in `ScriptCurriculumService` & `AlphabetStudioTabWidget`.
- Problem: Look-alike character groupings exist (`script_curriculum_service.dart:482-505`), but 4-stage OBEC progressive cognitive gating and Gor Gai anchor cards remain incomplete.
- Expected outcome: Alphabet Studio guides learners sequentially from Stage 1 (Core high-frequency consonants & open vowels) through Stage 4 (rare/final rules & complex tone rules) with clear mnemonic anchors.
- Implementation requirements:
  - Add stage metadata and Gor Gai anchors to `ScriptElement` / `assets/script_curriculum.json`.
  - Render stage badges and look-alike contrast practice inside `AlphabetStudioTabWidget`.
- Acceptance criteria:
  - [x] Script elements report OBEC stage (`1..4`) and anchor glosses across SK/CS/EN.
- Dependencies: NONE
- Verification: Unit tests in `test/services/script_curriculum_service_test.dart` + widget test.
- Source: Audit B `PED-001`, `FEAT-001`.

### TASK-012: Stage 3+ "Tap-to-Peek" Phonetics in Lesson Quizzes & Inline Tone Studio Access
- Status: DONE
- Priority: P2
- Category: FEATURE
- Scope: Extend `FlashcardWidget`'s active-recall phonetic reveal to Stage 3+ lesson quizzes and integrate interactive tone tools cleanly inside `AlphabetStudioTabWidget`.
- Problem: `FlashcardWidget` supports `shouldHidePhonetics` + tap-to-peek (`stage >= 3`), whereas lesson quiz widgets display phonetics statically via `showPhoneticsInGames`; additionally, `ToneStudioScreen` is currently launched via an AppBar icon rather than an embedded Alphabet Studio sub-tab.
- Expected outcome: Stage 3+ quizzes offer tap-to-peek active recall alongside `showPhoneticsInGames`, and Tone Calculator/Studio is discoverable directly inside Alphabet Studio.
- Implementation requirements:
  - Wire optional tap-to-peek controller for mastered/Stage 3+ items in lesson quiz cards while keeping Stage 1–2 phonetics visible by default.
  - Provide cohesive tab/sub-navigation between Script Reference, Drills, and Tone Studio/Calculator.
- Acceptance criteria:
  - [x] Stage 1–2 beginners always see phonetics; Stage 3+ offers one-tap reveal.
- Dependencies: `TASK-011`, `TASK-015` (Tone Studio tab scrollability & localization)
- Verification: Widget tests covering Stage 1 vs Stage 3 phonetic state and Tone Studio access.
- Source: Audit B `PED-003`, `PED-004`, `FEAT-004`, `FEAT-005`.

---

## 5. Milestone M04 — Visual System, Dark Mode Contrast & Localization

### TASK-013: Complete `AppTheme.darkTheme` TextTheme & WCAG Semantic Surface Tokens
- Status: DONE
- Priority: P1
- Category: UX
- Scope: Populate all missing `TextTheme` slots in `AppTheme.darkTheme` and eliminate hardcoded colors (`#F57C00`, `Colors.white`, `Colors.black`, `Colors.green.shade50`) across game widgets and Adventure Map.
- Problem: `AppTheme.darkTheme:194-218` omits `displayMedium` (`tone_discrimination_game_widget.dart:102`, `BUG-004`), and Low-Class `#F57C00` fails WCAG (`2.70:1`) alongside hardcoded light surfaces in `WordIntroCard`, `SyllableXrayWidget`, `MultiTurnDialogueRunner`, and `AdventureMapTabWidget` (`BUG-010`).
- Expected outcome: Complete light/dark `TextTheme` coverage + a `ThaiLinguisticColors` `ThemeExtension` giving WCAG AA (`>= 4.5:1`) contrast across both brightness modes.
- Implementation requirements:
  - Keep `AppTheme.primary = Color(0xFF00897B)` (Teal).
  - Define `displayMedium` (and all standard styles) in `AppTheme.darkTheme`.
  - Add `ThemeExtension` tokens for Traiyang High/Mid/Low classes and Live/Dead badges replacing `#F57C00`.
  - Migrate hardcoded light/dark colors in `word_intro_card.dart:183`, `syllable_xray_widget.dart:60-97`, `multi_turn_dialogue_runner.dart:395-396`, `adventure_map_tab.dart:855-865`, and `syllable_lego_game.dart`.
- Acceptance criteria:
  - [x] Zero hardcoded `0xFFF57C00`, `Colors.white`, `Colors.black` collisions in game/map surfaces.
  - [x] `ToneDiscriminationGameWidget`, `WordIntroCard`, `SyllableXrayWidget`, and `MultiTurnDialogueRunner` pass light and dark contrast inspection (`>= 4.5:1`).
- Dependencies: NONE
- Verification: Widget theme smoke tests in light & dark mode (`flutter analyze && flutter test`).
- Source: Audit A `AUD-008`, Audit B `DES-001`, `DES-002`, `BUG-004`, `BUG-010`.

### TASK-014: Replace Global Map Lock `SnackBar`s with Scoped Inline Feedback
- Status: DONE
- Priority: P2
- Category: UX
- Scope: Replace `ScaffoldMessenger.of(context).showSnackBar` in `AdventureMapTabWidget` with local scoped feedback.
- Problem: `adventure_map_tab.dart:468,485` pushes global SnackBars that remain visible when users switch tabs or open sheets (`BUG-012`).
- Expected outcome: Locked-node/locked-chapter notices dismiss cleanly when leaving the map or display inline within the map viewport.
- Implementation requirements:
  - Remove global `ScaffoldMessenger` calls in `AdventureMapTabWidget` or clear/scope them via a local banner/dialog on the map screen.
- Acceptance criteria:
  - [x] Tapping a locked node notifies the user cleanly without leaking onto Smart Study / Alphabet Studio / Settings tabs.
- Dependencies: NONE
- Verification: Widget test tapping locked node and switching tabs.
- Source: Audit A `AUD-009`, `BUG-012`.

### TASK-015: Localize Hardcoded Slovak Copy (`AppTexts`) & Make `ToneStudioScreen` Tabs Scrollable
- Status: DONE
- Priority: P2
- Category: UX
- Scope: Add `isScrollable: true` to `ToneStudioScreen` `TabBar` and migrate all remaining hardcoded Slovak strings to `AppTexts` (`sk`/`cz`/`en`).
- Problem: `tone_studio_screen.dart:69-78` clips tab labels on `360px` screens (`BUG-013`), and hardcoded Slovak copy appears across `ToneStudioScreen`, `AdventureMapTabWidget` (`Denník`, `Kam skočíme dnes?`), `MultiTurnDialogueRunner` (`Kontext dialógu`, `Vyberte vhodnú odpoveď:`), `AboutScreen` (`Otestovať thajský hlas`, `Hlas otestovaný!`), and `AlphabetStudioTabWidget` (`BUG-014`).
- Expected outcome: Zero clipped tab headers at `360x640` and 100% localized UI strings across `sk`, `cz`, and `en`.
- Implementation requirements:
  - Set `isScrollable: true` (and `tabAlignment: TabAlignment.start` if appropriate) on `ToneStudioScreen` `TabBar`.
  - Move all hardcoded Slovak UI literals into `AppTexts` (`lib/utils/language_helper.dart`) with proper Slovak, Czech, and English translations.
- Acceptance criteria:
  - [x] Switching language between `sk`, `cz`, and `en` updates every label cleanly across Map, Alphabet Studio, Tone Studio, Dialogue Runner, and About screens.
  - [x] `ToneStudioScreen` renders at `360x640` with zero clipped text or overflow.
- Dependencies: NONE
- Verification: Widget tests across `sk`/`cz`/`en` locales at `Size(360, 640)` in `test/ui/tone_studio_localization_test.dart` and `test/ui/alphabet_studio_tab_test.dart` (`flutter test`).
- Source: Audit A `AUD-010`, Audit B `DES-003` (localization remainder), `BUG-013`, `BUG-014`.

---

## 6. Milestone M05 — Curriculum Corpus QA, PUA Cleanup & Biome Art

### TASK-016: Expand Chapter 23 Vocabulary & Deduplicate Shared Sentences Across 7 Chapters
- Status: DONE
- Priority: P2
- Category: FEATURE
- Scope: Expand `assets/chapters/chapter_23.json` beyond `2` words and author unique sentences for the 7 chapters sharing generic sentences.
- Problem: Chapter 23 had only `2` words (`BUG-015`)—too sparse for 4-node batching and unique distractors—and 7 chapters reused identical generic sentences (`BUG-016`).
- Expected outcome: Chapter 23 contains balanced Thai vowel/alphabet vocabulary (>= 8–12 reviewed entries) and every chapter features distinct domain sentences.
- Implementation requirements:
  - Review and refine the Chapter 23 and chapter-sentence drafts in [docs/DRAFT_CONTENT_PROPOSALS.md](docs/DRAFT_CONTENT_PROPOSALS.md) with a qualified Thai reviewer.
  - Update affected `assets/chapters/chapter_*.json` files and update `kCurrentContentVersion` / re-sync tests if needed.
- Acceptance criteria:
  - [x] Chapter 23 expanded to `10` unique vocabulary words (`w_23_0..w_23_9`, corpus total `1560`) for 4-node progressive batches and distractor sets.
  - [x] Zero duplicated generic sentence sets across chapters (Chapters 11, 12, and 17–21 deduplicated).
  - [x] `test/curriculum_content_validator_test.dart` passes (uniqueness gated).
- Dependencies: Native Thai editorial review
- Verification: Run `flutter test test/curriculum_content_validator_test.dart`.
- Source: Audit A `AUD-011`, Gen 1 `T02` remainder, `BUG-015`, `BUG-016`.

### TASK-017: Replace 33 Private-Use Area (PUA) Glyphs & Reconcile Phonetic Edge Warnings
- Status: DONE
- Priority: P1
- Category: BUG
- Scope: Replace all 33 PUA Unicode codepoints (`U+F706`, etc.) recorded in [docs/PUA_GLYPH_REPORT.json](docs/PUA_GLYPH_REPORT.json) with standard normalized Thai Unicode and resolve phonetic edge warnings.
- Problem: Legacy Mac/legacy-font PUA codepoints remained in chapter JSON (`chapter_19.json`, `26`, `27`, `31`, `32`, etc.) (`BUG-011`), risking missing-glyph boxes (`tofu`) on Android/iOS fonts.
- Expected outcome: Standard Thai Unicode (`U+0E01..U+0E5B`) across all 80 chapters, updated `docs/PUA_GLYPH_REPORT.json` (`"total": 0`), and resolved `transcription_warnings.json` edge cases.
- Implementation requirements:
  - Review each entry in `docs/PUA_GLYPH_REPORT.json` with Thai linguistic sign-off and normalize to canonical Unicode.
  - Regenerate `docs/PUA_GLYPH_REPORT.json` cleanly while keeping validator assertions passing.
- Acceptance criteria:
  - [x] Zero PUA (`U+E000..U+F8FF`) codepoints across `assets/chapters/*.json` and `assets/story_curriculum.json` (`docs/PUA_GLYPH_REPORT.json` total `0`).
- Dependencies: Thai editorial review
- Verification: `flutter test test/curriculum_content_validator_test.dart`.
- Source: Audit A `AUD-012`, Audit B `ARC-003`, `BUG-011`.

### TASK-018: Resolve Missing 8 Act Biome Background Assets
- Status: DONE
- Priority: P2
- Category: FEATURE
- Scope: Supply bundled vector/raster backdrop assets for the 8 Adventure Map acts or remove dangling image path references in favor of a formal `WorldSceneryPainter` palette contract.
- Problem: Story/biome metadata references backdrop image paths that do not exist in `assets/` (`BUG-017`).
- Expected outcome: Zero dangling asset paths; every biome act has verified visual rendering (bundled asset or documented procedural painter fallback covered by tests).
- Implementation requirements:
  - Either add optimized offline assets under `assets/biomes/` and declare them in `pubspec.yaml`, or update story models/validator to reference procedural `WorldSceneryPainter` themes explicitly.
- Acceptance criteria:
  - [x] Zero missing asset path errors at runtime or in validator tests (`renderMode: "procedural"` contract in `assets/story_curriculum.json`, `StoryBiome`, `StoryContentRepository.validate()`, `WorldSceneryPainter.supportedBiomeIds`, verified in `test/adventure_map_acts_test.dart`).
- Dependencies: NONE
- Verification: Asset validator test + `AdventureMapTabWidget` widget render across Acts I–VIII.
- Source: Audit A `AUD-013`, `BUG-017`.

---

## 7. Milestone M06 — Architecture Deduplication & Canvas Performance

### TASK-019: Consolidate Duplicate `FlashcardWidget` & Legacy `lib/widgets/` Tree
- Status: DONE
- Priority: P2
- Category: ARCHITECTURE
- Scope: Reconcile `SmartStudyScreen`'s `study_screen.dart` `FlashcardWidget` import with `lib/ui/widgets/flashcard_widget.dart`, and clean up the parallel `lib/widgets/` (`10` files) vs `lib/ui/widgets/` + `lib/ui/widgets/games/` split.
- Problem: Two `FlashcardWidget` implementations exist and parallel widget directories (`syllable_builder_widget.dart` vs `syllable_lego_game.dart`, `tracing_canvas_controller.dart` vs `character_tracing_widget.dart`, `tone_discrimination_game_widget.dart`) increase divergence risk (`BUG-019`).
- Expected outcome: One canonical `FlashcardWidget` in `lib/ui/widgets/` and migrated/consolidated active widgets with updated tests and zero broken imports.
- Implementation requirements:
  - Audit consumers of `study_screen.dart` and every file in `lib/widgets/`.
  - Migrate active widgets cleanly into `lib/ui/widgets/` or `lib/ui/widgets/games/` and remove obsolete duplicates while keeping all widget tests passing.
- Acceptance criteria:
  - [x] Only one canonical `FlashcardWidget` implementation exists (`lib/ui/widgets/flashcard_widget.dart` unified; duplicate `_FlashcardWidget` in `study_screen.dart` removed).
  - [x] Consolidate standalone `lib/widgets/` directory into `lib/ui/widgets/` and `lib/ui/widgets/drills/`, remove `lib/widgets/`, update imports, and verify all tests pass.
- Dependencies: `TASK-013` (recommended before unifying `tone_discrimination_game_widget.dart`)
- Verification: `flutter analyze && flutter test`.
- Source: Audit A `AUD-016`, Audit B `ARC-001`, `BUG-019`.

### TASK-020: Remove Dormant `PaywallScreen` & `BillingService` Navigation Hooks
- Status: DONE
- Priority: P2
- Category: ARCHITECTURE
- Scope: Remove obsolete paywall navigation (`lib/ui/screens/about_screen.dart:876`) and decouple dead `PaywallScreen`/`BillingService` branches to reflect the 100% free contract.
- Problem: `ChapterAccessService` returns `AccessTier.free` globally, yet `AboutScreen` and orphaned screens still contain `"View options"` / `PaywallScreen` references (`BUG-019`).
- Expected outcome: Clean 100% free settings/chapter flows with zero dead paywall triggers or unused billing prompts.
- Implementation requirements:
  - Remove `PaywallScreen` navigation block in `about_screen.dart` (`:867-893`) and evaluate removing unused `PaywallScreen`/`BillingService` files cleanly.
- Acceptance criteria:
  - [x] Zero user-facing paywall buttons remain anywhere in the app.
- Dependencies: NONE
- Verification: `rg -n "PaywallScreen" lib/` returns empty or only archived references (removed cleanly); `flutter analyze && flutter test`.
- Source: Audit B `ARC-002`, `BUG-019`.

### TASK-021: Isolate Animated Scenery & Mascot Painters in `RepaintBoundary`
- Status: DONE
- Priority: P2
- Category: PERFORMANCE
- Scope: Wrap animated `WorldSceneryPainter` and `KamzikMascotWidget` canvas subtrees in `RepaintBoundary`.
- Problem: `RepaintBoundary` is currently unused in `lib/ui/`, meaning mascot/scenery repaints can invalidate surrounding UI layers unnecessarily on low-end Android devices.
- Expected outcome: Smooth 60fps scrolling and drawing with isolated painter repaint layers.
- Implementation requirements:
  - Add `RepaintBoundary` around `WorldSceneryPainter` (`adventure_map_tab.dart`) and `KamzikMascotWidget` custom paints while keeping `IgnorePointer` wrappers intact.
- Acceptance criteria:
  - [x] Animated background layers remain wrapped in both `IgnorePointer` and `RepaintBoundary`.
- Dependencies: NONE
- Verification: Widget test + frame-timing smoke check.
- Source: Audit B `PRF-002`.

---

## 8. Milestone M07 — Comprehensive Test Coverage & Optional Exploration

### TASK-022: Add Unit Tests for Untested Core Services
- Status: DONE
- Priority: P2
- Category: TESTING
- Scope: Add unit test suites for services lacking coverage in `test/services/`.
- Problem: `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SrsService` edge paths, `SoundEffectsService`, and `GoogleAuthService` lacked dedicated tests (`BUG-021`).
- Expected outcome: Dedicated unit test files verify mastery gating (`ScriptMasteryService`), node unlock progression (`StoryService`), chapter selection, achievements, and service wrappers.
- Implementation requirements:
  - Write focused unit tests under `test/services/` using in-memory Drift or fakes/mocks.
- Acceptance criteria:
  - [x] Core non-UI services (`ScriptMasteryService`, `ChapterSelectionService`, `AchievementsService`, `StoryService`) have automated unit assertions in `test/services/core_services_unit_test.dart`.
  - [x] Hardware/network wrappers (`SoundEffectsService`, `GoogleAuthService`) covered with mock harnesses in `test/services/core_services_unit_test.dart`.
- Dependencies: `TASK-007` (for `StoryService` completion ownership), `TASK-011` (optional extension)
- Verification: `flutter test test/services/core_services_unit_test.dart`.
- Source: Audit B `TST-001`, `BUG-021`.

### TASK-023: Add Unit & State Tests for `GameLessonViewModel` & `SmartStudyViewModel`
- Status: DONE
- Priority: P2
- Category: TESTING
- Scope: Test ViewModel state transitions, batching, sentence SRS integration, and failure recovery.
- Problem: Core ViewModels in `lib/ui/view_models/` lack dedicated ViewModel state-machine tests.
- Expected outcome: Automated coverage verifies 4-node progression, sparse-chapter handling, sentence SRS prioritization (`TASK-010`), and error states (`TASK-004`).
- Implementation requirements:
  - Add `test/view_models/game_lesson_view_model_test.dart` and `smart_study_view_model_test.dart`.
- Acceptance criteria:
  - [x] All state transitions (`loading`, `data`, `error`, `victory`) covered cleanly for both `GameLessonViewModel` (`test/view_models/game_lesson_view_model_test.dart`) and `SmartStudyViewModel` (`test/view_models/smart_study_view_model_test.dart`).
- Dependencies: `TASK-004`, `TASK-007`, `TASK-010`
- Verification: `flutter test test/view_models/game_lesson_view_model_test.dart test/view_models/smart_study_view_model_test.dart`.
- Source: Audit B `TST-002`.

### TASK-024: Add Small-Viewport (`360x640`), Contrast & Gesture Arena Regression Tests
- Status: DONE
- Priority: P2
- Category: TESTING
- Scope: Automate responsive `Size(360, 640)` overflow checks, tracing scroll-lock tests, and theme completeness assertions.
- Problem: Regressions like the `134px` `WordIntroCard` overflow or `91px` vowel sheet overflow can recur unless gated automatically in `flutter test`.
- Expected outcome: Widget regression test suite fails on any `RenderFlex` overflow at `Size(360, 640)` (`textScaleFactor` `1.0` & `1.3`), verifies parent scroll lock during vertical canvas strokes, and checks `AppTheme.darkTheme` text styles.
- Implementation requirements:
  - Render key lesson, map, alphabet, and tone screens inside `MediaQuery(size: Size(360, 640))` in `test/ui/`.
  - Simulate vertical drag across `CharacterTracingWidget` inside a `SingleChildScrollView` confirming scroll offset stays `0.0`.
- Acceptance criteria:
  - [x] Small-viewport `360x640` regression suites added in `test/ui/lesson_recovery_theme_test.dart`, `test/ui/tone_studio_localization_test.dart`, `test/ui/games_and_tracing_test.dart` (SyllableLego, MatchPairs, ListeningEars overflow-safe), and `test/ui/alphabet_studio_tab_test.dart`.
  - [x] Dedicated standalone gesture arena and complex sheet drag isolation tests (`test/ui/games_and_tracing_test.dart`).
- Dependencies: `TASK-004`, `TASK-013`, `TASK-015`
- Verification: `flutter test test/ui/games_and_tracing_test.dart test/ui/alphabet_studio_tab_test.dart test/ui/lesson_recovery_theme_test.dart test/ui/tone_studio_localization_test.dart`.
- Source: Audit B `TST-003`, [TESTING_STRATEGY.md](TESTING_STRATEGY.md).

### TASK-025: Optional Post-V2 Exploration — Illustrated Offline Vocabulary Reference
- Status: TODO
- Priority: P3
- Category: FEATURE
- Scope: Evaluate and design an optional offline vector/SVG illustration contract for high-frequency concrete vocabulary nouns.
- Problem: Current cards rely solely on Thai script, phonetics, audio, and translations.
- Expected outcome: Lightweight exploratory design brief + asset size budget evaluation without blocking V2.0 release.
- Implementation requirements:
  - Prototype strictly after `M00`–`M06` pass; ensure APK size impact stays minimal and optional for abstract words.
- Acceptance criteria:
  - [ ] Design decision & prototype reviewed without regressing offline footprint.
- Dependencies: `M00`–`M06` complete
- Verification: Design review & APK size comparison.
- Source: Audit A `AUD-019` (`F1`), formerly Audit A `BUG-022`.

### TASK-026: Optional Post-V2 Exploration — Primary Speaking / Pronunciation Practice UX
- Status: TODO
- Priority: P3
- Category: FEATURE
- Scope: Audit device microphone permissions/reliability around `PronunciationAssessmentService` and prototype an optional speaking drill toggle.
- Problem: Pronunciation capability exists internally but is hidden from primary learner workflows.
- Expected outcome: Safe, permission-graceful optional speaking exercise with clear offline fallback when speech recognition is unavailable.
- Implementation requirements:
  - Never block core progression if offline STT/mic permission is unavailable.
- Acceptance criteria:
  - [ ] Tested on physical Android device with graceful permission denial handling.
- Dependencies: `M00`–`M06` complete
- Verification: Device audio/mic test plan.
- Source: Audit A `AUD-020` (`F2`), formerly Audit A `BUG-023`.

---

## 9. Milestone M08 — Release APK Parity & Final Sign-Off

### TASK-027: Release APK Device Parity, CI/Versioning Verification & Final Sign-Off
- Status: DONE
- Priority: P0
- Category: TESTING
- Scope: Execute full Android release APK build, on-device verification (`BUG-003`, `BUG-022`), CI workflow audit, and final release checklist sign-off.
- Problem: Static checks, unit tests, and on-device release APK parity needed final `M02`/`M05` content sign-off and signed release APK (`v1.0.1+4`) verification.
- Expected outcome: Signed/assembled Android release APK verified end-to-end across onboarding, Adventure Map, Alphabet Studio, Tone Studio, lesson games, backup restore, and clean CI runs (`ci.yml` + `build-apk.yml`).
- Implementation requirements:
  - Run `flutter analyze` and `flutter test` (`100%` pass).
  - Verify `dart run tools/bump_version.dart` & `.github/workflows/build-apk.yml` + `ci.yml`.
  - Install and test `flutter build apk --release` on Android hardware/emulator verifying all tabs render, TTS plays across consecutive cards, upgrade migration preserves SRS rows, and no `DEBUG` banner appears.
  - Sync final status metrics in [PROJECT_STATUS.md](PROJECT_STATUS.md) and [BUG_REGISTER.md](BUG_REGISTER.md).
- Acceptance criteria:
  - [x] `flutter analyze` `0` issues & `flutter test --no-pub` `100%` pass (`357 / 357` across `54` test files).
  - [x] Signed release APK (`v1.0.1+4`, `com.thajcina`, `versionCode=4`, `versionName=1.0.1`, non-debuggable) verified (`BUG-003` & `BUG-022` closed; verified on `SM-S901B` via `192.168.1.102:36779` ADB, non-debuggable flags, zero `DEBUG` banner, zero logcat exceptions).
  - [x] Zero `P0`/`P1` open bugs remaining (`33 / 33` defects closed; `M02` story content and `M05` curriculum corpus automated validators passing).
- Dependencies: `TASK-001`..`TASK-024`
- Verification: On-device release APK verification completed on Samsung Galaxy S22 (`SM-S901B` at `192.168.1.102:36779`) with non-debuggable flags, zero `DEBUG` ribbon, clean logcat; recorded release checklist in [TESTING_STRATEGY.md](TESTING_STRATEGY.md).
- Source: Audit A `AUD-017`, `AUD-021`; Audit B `REL-001`, `REL-002`, `REL-003`; `BUG-003`, `BUG-022`.

---

## 10. Completed / Retired Historical Tasks Reference

The following V1 backlog items were verified implemented in source code as of `2026-11-13` and removed from active TODOs (see [DOCUMENTATION_V2_MIGRATION_MAP.md](DOCUMENTATION_V2_MIGRATION_MAP.md) for complete traceability):

- **Audit A `AUD-001`** *(startup `reconcileLegacySentences()`)* -> Verified in `lib/main.dart:77-90`.
- **Audit A `AUD-002`** *(remove auto-mastery on sheet open)* -> Verified `_markMastered()` removed in `alphabet_studio_tab.dart`.
- **Audit B `TRC-001`** *(parent scroll lock during tracing)* -> Verified `NeverScrollableScrollPhysics` & `enableDrag: false`.
- **Audit B `LES-001`** *(`WordIntroCard` 134px overflow & mascot button block)* -> Verified `SingleChildScrollView` + `IgnorePointer` AppBar mascot.
- **Audit B `MAP-001` & `MAP-002`** *(progress counter, trophies, quick-jump, stationary node hit-test)* -> Verified in `adventure_map_tab.dart`.
- **Audit B `XRY-001`** *(Thai Unicode `rawSyllable` rendering, no `(implicit` leak)* -> Verified in `syllable_xray_widget.dart`.
- **Audit B `QUE-001`** *(`partitionFourWay` 3–4 word batching & chapter distractors)* -> Verified in `game_lesson_view_model.dart`.
- **Audit B `GAM-002`** *(`VictorySummaryWidget` `1.0x`/`0.6x` practiced audio)* -> Verified in `victory_summary_widget.dart`.
- **Audit B `AUD-001` & `AUD-002`** *(TTS auto-play `didUpdateWidget` reset & AboutScreen voice diagnostic)* -> Verified in `word_intro_card.dart`, `listening_ears_game.dart`, `about_screen.dart:318-333`.
- **Audit B `ONB-001`** *(`WelcomeSplashScreen` + 4-slide `OnboardingScreen`)* -> Verified in `lib/main.dart:112,134` & `test/onboarding_test.dart`.
- **Audit B `DES-003` (layout part)** *(91px vowel detail sheet overflow)* -> Verified fixed in `alphabet_studio_tab.dart:358-371`.
- **Audit B `PED-002` & `PED-005` (scaffolding)** *(Traiyang/Live-Dead/look-alike badges + `TravelJournalSheet`/`NpcRapportSheet`/`MemoryEchoSheet` wiring)* -> Implemented in widgets/sheets (remaining contrast & centralization split cleanly into `TASK-013` and `TASK-007`).
- **Gen 1 `T01`, `T03`, `T04`** *(Baseline, Drift v6 migration, Legacy sentence reconciliation)* -> Complete (remaining `T02`, `T05`–`T10` gaps carried forward in `TASK-002`, `TASK-007`..`TASK-009`, `TASK-016`, `TASK-017`).
