# Development Backlog — Audit Remediation

**Project:** Thajčina / Thai Vocab Pro  
**Based on:** `AUDIT_REPORT.md`, `BUG_REGISTER.md`, `UI_UX_AUDIT.md`, and the supplied source snapshot  
**Execution owner:** One coding agent per task; Codex/Gemini may review each other only after a handoff  
**Mode:** Implementation-ready; no implementation has been performed by this audit

> This backlog is for audit remediation and release readiness. It does not replace `LLM_TASKS_BACKLOG.md` (existing story-upgrade T01–T10 sequence), `IMPLEMENTATION.md`, or `MASTER_APP_SPECIFICATION.md`. Where tasks overlap, complete the existing T01–T10 prerequisite in order and mark the corresponding audit task as satisfied rather than duplicating implementation.

---

## 0. Global execution contract

Before any task:

1. Read `AGENTS.md`, `MASTER_APP_SPECIFICATION.md`, `IMPLEMENTATION.md`, `STORY_CURRICULUM_DESIGN.md`, and the relevant sections of this backlog.
2. Read the relevant finding in `BUG_REGISTER.md` and the screen/task section in `UI_UX_AUDIT.md`.
3. Inspect the actual current working tree and `git status`. The archive snapshot audited here may not be the same as the agent's active branch.
4. Preserve unrelated user work. Never use destructive Git reset/clean/restore commands.
5. Do not edit generated Drift files by hand. Run the generator after schema changes.
6. Keep Flutter/Dart, Riverpod, Drift, `VocabRepository`, `SrsService`, chapter IDs, offline behavior, audio, access rules, and backup compatibility.
7. Do not delete or rewrite learner progress without a verified migration and backup/rollback plan.
8. Do not mark a content scene “reviewed” merely because an LLM has generated it. Thai editorial approval is required.
9. Stop after the assigned task. Do not automatically execute the next task.

### Required completion report

At task end, report:
- Objective and behavior changed.
- Files changed and why.
- What was intentionally not changed.
- Tests/commands actually run and exact result.
- Baseline failures/tooling blockers.
- Data migration implications, if any.
- Open questions and whether the next task is unblocked.

---

## 1. Priorities and task inventory

| Task | Title | Priority | Evidence / issue IDs | Depends on |
|---|---|---:|---|---|
| AUD-001 | Wire safe legacy sentence reconciliation into upgrade flow | P1 | BUG-001 | None |
| AUD-002 | Separate reference browsing from reading mastery | P1 | BUG-002 | None |
| AUD-003 | Separate handwriting skip from validated writing mastery | P1 | BUG-003 | Assessment contract |
| AUD-004 | Reproduce and eliminate blank lesson body | P1 | BUG-006 | Device reproduction |
| AUD-005 | Add story-scene completeness gate and load validation | P1 | BUG-004, BUG-017 | None |
| AUD-006 | Centralize story-node completion in lesson coordinator | P1 | BUG-008 | AUD-005 |
| AUD-007 | Make sentence review selection schedule-aware | P2 | BUG-007 | AUD-001 |
| AUD-008 | Complete semantic dark-theme text styles | P1 | BUG-005 | None |
| AUD-009 | Scope locked-node feedback to Adventure Map | P2 | BUG-009 | None |
| AUD-010 | Repair Tone Studio tabs and locale consistency | P2 | BUG-010, BUG-011 | None |
| AUD-011 | Repair Chapter 23 and repeated chapter sentences | P2 | BUG-012, BUG-013 | Thai editorial review |
| AUD-012 | Inventory and review private-use glyphs | P2 | BUG-014 | Thai/font editorial review |
| AUD-013 | Resolve missing story biome assets or formal fallback | P2 | BUG-015 | Asset direction |
| AUD-014 | Replace raw exceptions with safe error states | P2 | BUG-016 | Localization |
| AUD-015 | Report partial backup restore accurately | P2 | BUG-018 | Backup schema review |
| AUD-016 | Establish one canonical flashcard presentation | P3 | BUG-019 | Behavior characterization |
| AUD-017 | Verify release build has no DEBUG ribbon | P3 | BUG-020 | Release toolchain |
| AUD-018 | Improve matching-game vertical balance | P3 | BUG-021 | Small-device visual tests |
| AUD-019 | Add an illustrated offline vocabulary reference | P4 | BUG-022 | Asset/licensing approval |
| AUD-020 | Audit and prototype optional speaking practice | P4 | BUG-023 | Privacy/platform review |
| AUD-021 | Build full regression and release sign-off | P1 gate | All P1/P2 work | AUD-001–AUD-015 |

**Task counts:** AUD-001–AUD-020 are 20 remediation tasks; AUD-021 is the release gate. By priority, the full table contains **P1 = 8** (AUD-001–006, AUD-008, AUD-021), **P2 = 8** (AUD-007, AUD-009–015), **P3 = 3** (AUD-016–018), and **P4 = 2** (AUD-019–020): **21 tasks total**.

---

## 2. Detailed implementation tasks

### AUD-001 — Wire safe legacy sentence reconciliation into upgrade flow

**Priority:** P1  
**Evidence:** BUG-001  
**Objective:** Ensure existing installations upgraded from the prior combined word/sentence importer do not continue treating sentence pseudo-words as vocabulary.

**Problem**
`reconcileLegacySentences()` exists in `VocabRepository` but has no production call site. The schema v6 tables can exist while legacy pseudo-word records and their `CardProgress` remain in `Words`.

**Implementation**
1. Inspect `AppDatabase` schema history, the pre-v6 importer behavior, `VocabRepository.reconcileLegacySentences()`, and the current content-version mechanism in `main.dart`.
2. Determine the safest one-time migration trigger. Prefer a database migration version/marker or a dedicated persisted migration marker rather than rerunning content import as the migration signal.
3. Build a realistic v5 database fixture with:
   - ordinary word rows,
   - legacy sentence pseudo-word rows,
   - `CardProgress` rows for both types,
   - at least one unmatched ambiguous row,
   - already migrated state.
4. Extend the migration to prefer a deterministic legacy-ID/content mapping where available. The current `th`-text matching map must not silently choose the wrong sentence where duplicate Thai strings exist.
5. In one transaction per migration batch:
   - identify a confident sentence match,
   - copy the complete SRS state (`easeFactor`, `interval`, `repetitions`, `nextReviewDate`, `lastRating`, `lastReviewedAt`, `lapseCount`, `isHidden`) into `SentenceProgress`,
   - read back/verify the inserted record,
   - only then delete the old `CardProgress` and pseudo-word row.
6. Preserve unmatched rows and produce a migration report rather than deleting them.
7. Invoke the migration at the appropriate startup point after DB open and before learner-facing word queries. Do not run a second copy concurrently through multiple providers.
8. Make it idempotent; a repeated run must not duplicate or overwrite more recent sentence progress with stale legacy progress.
9. Update the historical baseline documentation only by adding a note that the original v5 state was superseded by the v6 migration.

**Likely files**
`lib/main.dart`; `lib/data/database/app_database.dart`; `lib/data/repositories/vocab_repository.dart`; `test/database_v6_migration_test.dart`; `test/vocab_repository_test.dart`.

**Acceptance criteria**
- A v5 fixture upgrades without foreign-key errors.
- Ordinary word rows and all legitimate word progress remain unchanged.
- Matched sentence progress preserves every legacy schedule/status field.
- Ambiguous/unmatched rows remain available and are reported.
- Running the migration twice produces no data loss or stale overwrites.
- The normal startup path invokes the migration exactly once before learner queries.
- Tests verify both fresh install and upgrade paths.

**Definition of done**
Code, migration marker/version, upgrade fixture, idempotency test, report output, and documentation are updated. No destructive database change is made without a passing preservation test.

---

### AUD-002 — Separate reference browsing from reading mastery

**Priority:** P1  
**Evidence:** BUG-002  
**Objective:** Viewing an alphabet reference must never count as successful reading practice.

**Problem**
Opening either a consonant or vowel detail sheet calls `_markMastered()`, which records a correct reading event and persists the character as mastered before the learner has been tested.

**Implementation**
1. Remove `recordScriptReadingPractice(... isCorrect: true)` from both detail-sheet open handlers.
2. Keep informational behavior intact: show the glyph, name, explanation, examples, and audio.
3. Introduce/identify a deliberate reading assessment action. It must present a target character or sound and require the learner to make a choice/recall response.
4. Record one reading attempt only after a real answer is resolved.
5. Ensure incorrect answers are recorded as incorrect if the SRS semantics support it; do not create repeated successful attempts from sheet reopen.
6. Treat legacy `mastered_characters` as a display/cache concern only until reconciled with database evidence. Do not allow it to override unverified SRS data.
7. Revisit `ScriptMasteryService.isCharacterMastered()` thresholds only after tests prove that its source progress is trustworthy.

**Likely files**
`lib/ui/screens/tabs/alphabet_studio_tab.dart`; `lib/data/repositories/vocab_repository.dart`; `lib/services/script_mastery_service.dart`; `test/ui/alphabet_studio_tab_test.dart`; `test/memory_echoes_script_mastery_test.dart`.

**Acceptance criteria**
- Opening, closing, replaying audio, or scrolling a detail sheet does not change reading progress.
- A correct reading assessment increments the intended character’s reading channel exactly once.
- An incorrect response does not increase mastery.
- Vowel and consonant behavior is consistent.
- A legacy mastered-preference entry cannot falsely satisfy the mastery threshold.

---

### AUD-003 — Separate handwriting skip from validated writing mastery

**Priority:** P1  
**Evidence:** BUG-003  
**Objective:** Preserve easy continuation while preventing an unevaluated drawing from granting writing mastery.

**Problem**
Continue is intentionally always enabled, but it records `isCorrect: true` even when the learner has not drawn. The current visual guide is heuristic and does not validate the learner's path.

**Implementation**
1. Preserve an always-available Continue action per `AGENTS.md`; do not disable it as the only fix.
2. Distinguish at least two explicit outcomes:
   - **Skip / Continue without mastery:** proceed without writing SRS success.
   - **Submit attempt:** evaluate the attempt using a defined assessment policy.
3. Do not count pointer activity or point count alone as proof of correct writing.
4. Define a versioned, reviewed stroke-data contract per character: start point, direction, path(s), sequence, permitted tolerance, and glyph coordinate space.
5. Begin with a small verified character subset rather than inventing stroke geometry for all Thai glyphs.
6. If automatic geometry scoring is not ready, make the user-facing action “I practised / continue” but do not record mastery until a trustworthy assessment exists.
7. Record progress for the actual character being assessed. Do not silently record only the first UTF-16 index of a multi-character word.
8. Update the stroke guide copy so it reflects the current character/stroke rather than always giving the same loop instruction.

**Likely files**
`lib/ui/widgets/games/character_tracing_widget.dart`; `lib/data/repositories/vocab_repository.dart`; `lib/services/script_mastery_service.dart`; tracing tests.

**Acceptance criteria**
- Empty canvas + Continue does not change writing SRS.
- Skip does not count as pass.
- A submitted drawing can only grant mastery if the configured assessment returns pass.
- Stroke instructions and overlay correspond to the current character/stroke.
- Clear resets the current attempt.
- The learner can always leave or continue without being blocked.
- Writing progress is recorded for the correct script element(s).

---

### AUD-004 — Reproduce and eliminate the blank lesson body

**Priority:** P1  
**Evidence:** BUG-006  
**Objective:** No valid lesson transition should leave a blank main area.

**Implementation**
1. Use the recording to reproduce the same navigation sequence and identify the chapter/node active at ~02:20.
2. Add temporary structured diagnostics (remove noisy temporary logging after resolution) for:
   - chapter ID and node index,
   - `LessonQuestion.runtimeType`,
   - question type,
   - queue length and current index,
   - scene ID/question ID,
   - dialogue line resolution result,
   - selected widget branch.
3. Inspect all sealed `LessonQuestion` types and the dispatch in `GameLessonScreen`.
4. Inspect the parent `onAnswer` sequence, state update timing, provider invalidation, and route transitions.
5. Replace the `SizedBox.shrink()` fallback and unresolved `"..."` state with explicit loading/error/empty UI.
6. Ensure asynchronous errors are shown as a localized recovery state with Retry and Exit.
7. Add a deterministic widget/integration test for the exact transition, not just a test that the screen builds.

**Likely files**
`lib/ui/screens/game_lesson_screen.dart`; `lib/ui/view_models/game_lesson_view_model.dart`; `lib/ui/widgets/games/multi_turn_dialogue_runner.dart`; lesson tests.

**Acceptance criteria**
- The video scenario is reproduced and the root cause is recorded.
- Every `LessonQuestion` subtype has a deliberate dispatch/render path.
- Missing content never produces a blank body.
- A recoverable error exposes Retry and Exit.
- The exact sequence has an automated regression test.

---

### AUD-005 — Add story-scene completeness gate and load validation

**Priority:** P1  
**Evidence:** BUG-004, BUG-017  
**Objective:** The app must distinguish authored playable narrative from placeholder scene metadata.

**Problem**
The story curriculum declares 320 scenes but only one contains dialogue and a question. Loading catches errors silently and does not run the validator.

**Implementation**
1. Extend the story content schema/model with an explicit content status or node type. Suggested states: `draft`, `editorialReview`, `reviewed`, `playable`, and explicit `practiceOnly`.
2. Keep schema evolution backward-compatible and version the JSON schema.
3. Add validation rules:
   - every playable story scene has one or more valid opening lines,
   - every playable encounter has valid question(s) and choices,
   - correct choice belongs to the question choice list,
   - every referenced NPC/act/biome/artifact exists,
   - locale requirements are met,
   - IDs are unique,
   - target content IDs exist in the chapter corpus.
4. Make `load()` return a typed result or propagate validation errors; do not mark the repository as loaded after invalid content.
5. Invoke validation in startup/CI and generate an act-by-act coverage report.
6. Define a deterministic fallback only for nodes explicitly marked `practiceOnly`; do not silently fallback from a scene marked `playable`.
7. Mark the current 319 empty narrative nodes honestly as draft/practice until content is reviewed.

**Likely files**
`lib/data/models/story_models.dart`; `lib/data/repositories/story_content_repository.dart`; `lib/main.dart`; `assets/story_curriculum.json`; story validator tests.

**Acceptance criteria**
- The current content report identifies 1 populated narrative scene and 319 incomplete scenes.
- No empty scene is classified as playable.
- Invalid references and missing locales fail validation.
- Startup exposes a safe content-load failure state.
- CI/test can run the same validator deterministically.

---

### AUD-006 — Centralize story-node completion in the lesson coordinator

**Priority:** P1  
**Evidence:** BUG-008  
**Objective:** A node, reward, and journal unlock must commit exactly once after the whole lesson queue is complete.

**Implementation**
1. Remove the direct `completeNode()` call from `MultiTurnDialogueRunner`.
2. Have the runner return a dialogue completion result (and any choice/flag/affinity outcome) without completing the overall lesson node.
3. Keep the lesson coordinator (`GameLessonViewModel`) as the single owner of node completion.
4. Make `StoryService.completeNode()` idempotent and ensure rewards/artifacts are only created once.
5. Define what happens on app exit mid-node and on resume.
6. Ensure a retry/replay does not award duplicate XP/affinity/journal unlocks.

**Likely files**
`lib/ui/widgets/games/multi_turn_dialogue_runner.dart`; `lib/ui/view_models/game_lesson_view_model.dart`; `lib/services/story_service.dart`; story/lesson tests.

**Acceptance criteria**
- Before final queue completion, node status remains `inProgress`.
- Dialogue success does not itself mark a multi-question node complete.
- StoryProgress, XP, affinity, and artifacts commit once after full completion.
- Exiting mid-node preserves a resumable state.
- Tests cover repeat completion, restart, and replay.

---

### AUD-007 — Make sentence review selection schedule-aware

**Priority:** P2  
**Evidence:** BUG-007  
**Objective:** Sentence progress must affect which sentence exercises appear.

**Implementation**
1. Add repository selectors for due/new sentences, aligned with word repository semantics.
2. Filter `reviewable == false`, hidden rows, future review dates, and sentences without valid reviewed segments.
3. Keep sentence and word selection independent; never convert a sentence into a `Word`.
4. Decide whether sentence queue selection is chapter-scoped, global, or both; document the rule.
5. Use `SrsService.reviewSentence()` as the single scheduler.
6. Provide deterministic selection in tests via injected clock/random source where applicable.

**Likely files**
`lib/data/repositories/vocab_repository.dart`; `lib/ui/view_models/game_lesson_view_model.dart`; `lib/services/srs_service.dart`; sentence and queue tests.

**Acceptance criteria**
- New/due/future/hidden/unreviewable cases are covered.
- A sentence reviewed today is not reselected as due before its next date.
- Sentence review never creates `CardProgress`.
- Existing word SRS behavior remains unchanged.

---

### AUD-008 — Complete semantic dark-theme text styles

**Priority:** P1  
**Evidence:** BUG-005  
**Objective:** All typography remains readable in light and dark themes.

**Implementation**
1. Inventory every `TextTheme` role used by the app and tests; include display, headline, title, body, label, and any Material 3 roles in use.
2. Explicitly construct a complete light and dark text theme rather than overriding only five roles.
3. Ensure `colorScheme.onSurface` and `onSurfaceVariant` align with the semantic foreground palette.
4. Update Tone Rule Matrix dropdowns, menu items, table content, and tone quiz prompt to use semantic colors explicitly.
5. Avoid low-opacity brand color for essential text.
6. Add contrast calculation tests for the main text/background pairs and widget tests in dark mode.
7. Test both themes at increased font scale before broad rollout.

**Likely files**
`lib/ui/theme/app_theme.dart`; `lib/widgets/tone_rule_matrix_widget.dart`; `lib/widgets/tone_discrimination_game_widget.dart`; theme/tone tests.

**Acceptance criteria**
- Dropdown value, dropdown menu, tab labels, quiz prompt, table labels, helper text, and disabled controls are readable in dark mode.
- Normal text contrast >= 4.5:1; large text >= 3:1; essential control boundaries/icons >= 3:1.
- Existing brand palette remains recognizable.
- No regression in light theme.

---

### AUD-009 — Scope locked-node feedback to Adventure Map

**Priority:** P2  
**Evidence:** BUG-009  
**Objective:** A lock message must not cover unrelated screens after navigation.

**Implementation**
1. Reproduce the notice on the exact video route sequence and observe whether it is a retained SnackBar, re-triggered by taps, or another overlay.
2. Prefer inline locked-state explanation on the selected map node or a local map-scoped message.
3. If SnackBar remains, clear it when leaving the map and avoid queuing duplicate lock messages.
4. Correct the text so it names the actual prerequisite node and uses localized copy.
5. Keep the Start/Continue primary action clear.

**Likely files**
`lib/ui/screens/tabs/adventure_map_tab.dart`; `lib/ui/screens/home_screen.dart`; navigation/UI tests.

**Acceptance criteria**
- Lock feedback is only visible in the context that caused it.
- Navigating to another tab/route leaves all controls unobscured.
- Message identifies the prerequisite and provides a useful route back to it.
- Locked nodes cannot launch.

---

### AUD-010 — Repair Tone Studio tabs and locale consistency

**Priority:** P2  
**Evidence:** BUG-010, BUG-011  
**Objective:** Tone Studio fits narrow portrait screens and uses one selected UI language consistently.

**Implementation**
1. Use `isScrollable: true` or a compact segmented navigation that preserves full readable labels.
2. Ensure keyboard/screen-reader semantics and visible selected state.
3. Move hardcoded labels/prompts/feedback into `AppTexts` or the project's established localization mechanism.
4. Cover title, tabs, empty state, question count, score, correct/incorrect feedback, and end-of-quiz action.
5. Use the selected language provider consistently; confirm supported locales are `cz`, `sk`, and `en` in this UI. Do not assume `th` is a UI locale unless confirmed by product spec.
6. Verify tone-rule edge combinations separately with a Thai-language reviewer; do not fold linguistic rule changes into a visual task.

**Likely files**
`lib/ui/screens/tone_studio_screen.dart`; `lib/widgets/tone_discrimination_game_widget.dart`; `lib/utils/language_helper.dart`; tests.

**Acceptance criteria**
- No tab label is clipped at 360 dp.
- No unintended mix of Slovak/English/Czech remains.
- Empty, score, and feedback states are localized.
- Tone logic tests remain independent of copy/layout.

---

### AUD-011 — Repair Chapter 23 and repeated chapter sentences

**Priority:** P2  
**Evidence:** BUG-012, BUG-013  
**Objective:** Chapter content reflects each learning objective and supports four-node progression without accidental repetition.

**Implementation**
1. Read `docs/DRAFT_CONTENT_PROPOSALS.md` and the canonical content rules before editing.
2. Agree the actual pedagogical objective of Chapter 23. Do not pad it with arbitrary words to reach a target count.
3. Author a small reviewed set of vowel demonstrators sufficient for the four-node contract or explicitly revise the node plan for this chapter with product approval.
4. Replace the repeated five generic Thai sentences in Chapters 11, 12, 17–21 with context-specific examples only after bilingual and Thai review.
5. Preserve IDs when the logical content remains the same; otherwise version IDs and migrate references safely.
6. For every sentence, provide accurate Czech/Slovak translations, transcription using project convention, explicit `segments`, tags, and reviewability.
7. Update content QA report and avoid overwriting editorial drafts as approved copy.

**Likely files**
`assets/chapters/chapter_23.json`; `chapter_11.json`; `chapter_12.json`; `chapter_17.json`–`chapter_21.json`; `docs/DRAFT_CONTENT_PROPOSALS.md`; validators/tests.

**Acceptance criteria**
- Chapter 23 has an approved objective and no repeated fallback caused by fewer than four words.
- Seven chapters no longer share the same generic five-sentence list unless an editor documents a deliberate pedagogical reason.
- Every changed Thai sentence and segment list is editorially reviewed.
- Content IDs/progress remain stable or have a tested migration.

---

### AUD-012 — Inventory and review private-use glyphs

**Priority:** P2  
**Evidence:** BUG-014  
**Objective:** Eliminate undocumented font-specific PUA glyphs without destroying learner-facing transcription data.

**Implementation**
1. Add a content QA tool that lists every PUA occurrence with file, chapter, record ID, field, code point, and surrounding text.
2. Generate an explicit inventory for `U+F706`, `U+F708`, `U+F709`.
3. Inspect rendering with the actual fonts used by the app and a fallback font.
4. Ask a Thai-language/editorial reviewer to map each glyph to its intended phonetic or formatting meaning.
5. Replace each occurrence with standard Unicode only when confirmed.
6. Add a validator policy that fails on new undocumented PUA additions.

**Likely files**
`tools/`, `assets/chapters/`, content QA tests and documentation.

**Acceptance criteria**
- All current occurrences are listed in a machine-readable report.
- Every occurrence is resolved or has a documented supported-font exception.
- No blind bulk substitution.
- Validator prevents accidental regression.

---

### AUD-013 — Resolve missing biome assets or formal fallback

**Priority:** P2  
**Evidence:** BUG-015  
**Objective:** Every biome asset reference must resolve or use an explicitly supported procedural fallback.

**Implementation**
1. Confirm whether biome art is part of the current release scope.
2. If yes, produce licensed assets matching the app art direction and declared resolution/format limits.
3. If no, remove misleading asset paths or represent them as optional absent values with a documented procedural fallback.
4. Add `assets/story/` to `pubspec.yaml` only when actual files are included.
5. Add asset existence/bundle validation for all JSON references.

**Likely files**
`assets/story_curriculum.json`; `assets/story/biomes/`; `pubspec.yaml`; `lib/widgets/world_scenery_painter.dart`.

**Acceptance criteria**
- No unresolved required asset path remains.
- Clean-install build loads each act without exception.
- Procedural fallback is deterministic when image assets are absent.
- Image licensing and size report is available.

---

### AUD-014 — Replace raw exceptions with safe error states

**Priority:** P2  
**Evidence:** BUG-016  
**Objective:** The learner receives a useful, localized recovery path without internal exception details.

**Implementation**
1. Replace raw `err.toString()` UI in Smart Study and `Error: $err` in Game Lesson.
2. Keep raw exception and stack only in controlled diagnostic logging.
3. Provide localized error summary plus Retry/Exit actions.
4. Make startup/story load errors use the same typed failure contract.
5. Do not hide permanent content errors behind an infinite retry spinner.

**Likely files**
`lib/ui/screens/smart_study_screen.dart`; `lib/ui/screens/game_lesson_screen.dart`; `lib/main.dart`; `lib/data/repositories/story_content_repository.dart`; language helpers.

**Acceptance criteria**
- Injected exception strings do not appear in the UI.
- Retry reruns the failed operation.
- Exit is always available.
- Diagnostic logs still contain enough detail to debug.

---

### AUD-015 — Report partial backup restore accurately

**Priority:** P2  
**Evidence:** BUG-018  
**Objective:** A restore that skips malformed records must not be reported as a full success.

**Implementation**
1. Introduce a typed `BackupRestoreResult` with restored/skipped counts per entity type and failure details safe for display.
2. Preserve transaction boundaries and foreign-key validation.
3. Replace empty catch blocks with bounded handling that records entity/index/reason in diagnostics.
4. Do not store a last-success marker until required restore stages complete. If partial restore is accepted, persist/report that status clearly.
5. Ensure schema v1 backward compatibility and schema v2 restore behavior remain intact.
6. Add corrupt, incomplete, duplicate, missing-ID, and unknown-field fixtures.

**Likely files**
`lib/services/cloud_backup_service.dart`; `lib/models/cloud_backup_model.dart`; backup tests; settings UI.

**Acceptance criteria**
- Successful restore reports all expected records restored.
- Partial restore reports counts and does not claim complete success.
- Bad rows do not corrupt valid rows.
- Existing v1 and current v2 backups remain supported.
- Restore remains safe to repeat.

---

### AUD-016 — Establish one canonical flashcard presentation

**Priority:** P3  
**Evidence:** BUG-019  
**Objective:** Prevent study modes from drifting visually while preserving their different session behaviors.

**Implementation**
1. Compare `lib/ui/widgets/flashcard_widget.dart` with the `FlashcardWidget` in `lib/ui/screens/study_screen.dart`.
2. Record behavior differences: orientation, reverse setting, audio autoplay, phonetic hint, syllable X-Ray, callbacks, animation and stage support.
3. Add characterization tests before moving code.
4. Extract shared visual face(s) or select a canonical widget in a focused refactor.
5. Keep session/SRS state in the calling view model, not the reusable presentation widget.
6. Do not move every widget directory during this task.

**Acceptance criteria**
- No learning behavior is removed.
- Both standard Study and Smart Study behave as before.
- Shared display styling is genuinely shared.
- Tests cover front/back, reverse direction, audio, and hint behavior.

---

### AUD-017 — Verify release build has no DEBUG ribbon

**Priority:** P3  
**Evidence:** BUG-020  
**Objective:** Confirm the debug banner is absent from release artifacts without hiding development diagnostics.

**Implementation**
1. Check debug and release build variants using the project's actual build pipeline.
2. Build a release APK once Flutter/Android toolchain is available.
3. Install and inspect the release APK.
4. Only set `debugShowCheckedModeBanner: false` globally if project policy prefers explicit control and the debug environment still provides other clear diagnostics.
5. Ensure no debug menu or mock data is exposed in release.

**Acceptance criteria**
- Release APK has no DEBUG ribbon.
- Debug builds remain diagnosable.
- Build variant and command are recorded.

---

### AUD-018 — Improve matching-game vertical balance

**Priority:** P3  
**Evidence:** BUG-021  
**Objective:** Make the matching exercise use portrait space more deliberately without reducing readability or target size.

**Implementation**
1. Measure tile and available content sizes at 360 × 640 dp, 582 × 1280 capture-equivalent, and 412 × 915 dp.
2. Use responsive constraints/spacing to center or distribute the card columns vertically when there is spare space.
3. Add a simple matched-pair count/step indicator if it materially clarifies progress.
4. Keep scroll fallback for long translations and large text scale.
5. Respect reduced-motion settings for mismatch shake.

**Acceptance criteria**
- No tile text overflow.
- Minimum 48 dp interaction targets retained.
- Empty space is reduced on tall portrait screens without forcing awkward scrolling on short screens.
- Screen-reader users can identify match progress.

---

### AUD-019 — Add an illustrated offline vocabulary reference

**Priority:** P4, optional  
**Evidence:** BUG-022  
**Objective:** Explore visual memory cues without making image coverage a dependency of core study.

**Implementation**
1. Do not implement until the user approves art direction, licensing, and an asset-size budget.
2. Add optional `imageAsset`/asset reference metadata to content only through an agreed schema version.
3. Use local, licensed, compressed assets; never require a network image to complete a lesson.
4. Present an image in word detail and an optional illustrated glossary.
5. Provide alt text and a clean no-image fallback.
6. Prioritize concrete nouns/actions; avoid illustrations for abstract function words where the result adds no pedagogical value.

**Acceptance criteria**
- Core lesson works with zero image assets.
- Assets have licensing/source metadata and bounded size.
- Image failure never blocks SRS or lesson progression.
- All images have meaningful accessibility descriptions.

---

### AUD-020 — Audit and prototype optional speaking practice

**Priority:** P4, optional  
**Evidence:** BUG-023  
**Objective:** Determine whether the existing pronunciation service can support a safe, useful speaking workflow.

**Implementation**
1. Audit `PronunciationAssessmentService` and all platform dependencies before exposing a feature.
2. Document microphone permission, offline behavior, network use, data retention, and supported platforms.
3. Design an explicit opt-in recording flow with clear start/stop state.
4. Do not automatically record; do not penalize SRS when recording is denied or assessment is uncertain.
5. Prototype with a small reviewed word set and compare feedback against human judgment.
6. Release only after privacy and accuracy review.

**Acceptance criteria**
- Microphone is never activated without explicit learner action.
- Denied permission/offline/noisy input has safe fallback.
- Uncertain assessment does not reduce SRS mastery or story progression.
- Privacy and supported-platform limitations are explained.

---

### AUD-021 — Full regression and release sign-off

**Priority:** P1 release gate  
**Evidence:** All P1/P2 tasks  
**Objective:** Establish release readiness from an actual clean build and device verification.

**Implementation**
1. Run the complete commands in `TESTING_STRATEGY.md` in the supported Flutter environment.
2. Compare against baseline failures; do not claim 100% green if a pre-existing failure remains.
3. Run database upgrade and backup/restore fixtures on realistic data.
4. Install a release APK on a clean device and an upgraded-data device.
5. Manually verify all workflows in the device matrix.
6. Check debug banner, theme, text scaling, audio, offline behavior, app restart, and notification/navigation behavior.
7. Record artifact version, device/OS, commands, screenshots, and failures.
8. Obtain Thai editorial approval for new/changed language content and tone/stroke guidance.

**Acceptance criteria**
- All P1 issues closed or explicitly accepted with owner/risk.
- P2 issues closed or explicitly scheduled with a user-visible limitation.
- Build and tests actually executed and recorded.
- Upgrade/backup tests preserve learner progress.
- No blank lesson, false mastery, or story “playable” scene without content.
- Release APK smoke test passes on at least one clean and one upgrade path.
- Release readiness decision is explicit: ready / conditionally ready / not ready.

---

## 3. Milestones and execution order

### M00 — Learner data and mastery integrity

**Tasks:** AUD-001, AUD-002, AUD-003  
**Objective:** Protect legacy learner data and ensure progress represents actual learning.  
**Dependencies:** None; AUD-003 needs an assessment decision.  
**Can parallelize:** AUD-002 and AUD-003 can use separate files/worktrees. AUD-001 should own DB/import code exclusively.  
**Exit criteria:** v5 migration preservation tests; browsing/skip cannot grant mastery; validated assessment path defined.

### M01 — Lesson runtime stability

**Tasks:** AUD-004  
**Objective:** Find and fix the blank lesson screen.  
**Dependencies:** Device or emulator reproduction.  
**Can parallelize:** With M00 only in a separate worktree.  
**Exit criteria:** Root cause, explicit fallback states, automated regression test.

### M02 — Story state and content contract

**Tasks:** AUD-005, AUD-006  
**Objective:** Validate scene content and centralize progression commits.  
**Dependencies:** Current story schema and implementation plan.  
**Can parallelize:** AUD-005 first; AUD-006 follows the resulting scene/load contract.  
**Exit criteria:** Validator, typed content load, idempotent completion ownership.

### M03 — Sentence progression

**Tasks:** AUD-007  
**Objective:** Make sentence schedule data meaningful.  
**Dependencies:** AUD-001; avoid parallel schema edits.  
**Can parallelize:** Test design may proceed while M00 is in review, but repository implementation should follow migration.  
**Exit criteria:** Due/new/hidden/reviewable tests pass.

### M04 — Visual system and UX repair

**Tasks:** AUD-008, AUD-009, AUD-010, AUD-018  
**Objective:** Fix contrast, navigation feedback, tab fit, localization, and matching layout.  
**Dependencies:** Design token decisions in `DESIGN_SYSTEM.md`.  
**Can parallelize:** AUD-009 and AUD-010 may run in separate worktrees; AUD-008 should merge before screen-specific theme consumers.  
**Exit criteria:** Dark theme contrast, no clipped Tone Studio labels, no cross-route lock toast, matching screen tests.

### M05 — Content and asset quality

**Tasks:** AUD-011, AUD-012, AUD-013  
**Objective:** Improve contextual learning data and resolve missing referenced assets.  
**Dependencies:** Thai review and asset approvals.  
**Can parallelize:** Content chapters and PUA inventory are independent, but each content file must have a single editor at a time.  
**Exit criteria:** Reviewed data, validator report, no unresolved required asset paths.

### M06 — Reliability and consistency

**Tasks:** AUD-014, AUD-015, AUD-016  
**Objective:** Improve error feedback, backup trust, and maintainable flashcard presentation.  
**Dependencies:** Localization and backup compatibility.  
**Can parallelize:** AUD-014 and AUD-015 in separate worktrees; AUD-016 after behavior characterization.  
**Exit criteria:** Safe error UI, partial restore report, card behavior parity.

### M07 — Optional product exploration

**Tasks:** AUD-019, AUD-020  
**Objective:** Add value only after core learning and release gates are stable.  
**Dependencies:** Explicit approval, asset/privacy review.  
**Can parallelize:** Research only; do not merge features into release branch before approval.  
**Exit criteria:** Written decision and acceptance plan; no unapproved source changes.

### M08 — Release readiness

**Tasks:** AUD-017, AUD-021  
**Objective:** Validate actual release artifact and end-to-end regression.  
**Dependencies:** All P1/P2 tasks and available Flutter toolchain.  
**Exit criteria:** Release test evidence and explicit readiness decision.

---

## 4. Parallelism rules

Safe candidates for separate worktrees:
- Alphabet reading mastery vs dark theme.
- Lock feedback vs content PUA inventory.
- Backup restore report vs tone localization.

Do not concurrently edit:
- `VocabRepository`, `AppDatabase`, generated Drift, and importer/migration logic.
- `GameLessonViewModel` with story node-completion behavior.
- `story_curriculum.json` for multiple act authors simultaneously.
- `AppTheme` and several dependent visual tasks without a merge owner.
- `AppTexts`/language helper files across localization tasks.

Every agent handoff must include current branch/worktree, files modified, exact diff summary, tests run, and unresolved assumptions.

---

## 5. Completion policy

A task is complete only when:
- Acceptance criteria are tested.
- No unrelated behavior was changed.
- Relevant documentation and tests are updated.
- The implementation agent reports real command output.
- A second agent/reviewer (when requested) checks the diff and data-safety implications.

A task is **not** complete because a widget renders, an asset path is written, or a test was edited. It must work end-to-end on the intended application path.


# DEVELOPMENT_BACKLOG.md — Canonical Execution Backlog (M00–M08)

> **Notice to Autonomous Coding Agents (Gemini, Jules, Codex):**
> This file is the single canonical execution backlog for `thai-vocab-pro-smart-srs`, superseding `LLM_TASKS_BACKLOG.md`. Execute tasks strictly in milestone order (`M00` -> `M08`), obey all guardrails in `IMPLEMENTATION_RULES.md`, and create an atomic Git commit after every completed task once `flutter analyze` and target tests pass.

---

## Milestone M00 — Critical Defects & Stability Blockers (5 Tasks)
- **Objectives**: Eliminate all P0 blockers preventing users from drawing on the tracing canvas, tapping `"Pokračovať"` on word intro cards, seeing progress/trophies on the Adventure Map, or using the app in `--release` builds.
- **Tasks Included**: `TRC-001`, `LES-001`, `MAP-001`, `MAP-002`, `REL-001`.
- **Dependencies**: None (Must execute first).
- **Parallelism**: `TRC-001`, `LES-001`, and `MAP-001` touch non-overlapping files and may run in parallel; `MAP-002` and `REL-001` run sequentially after `MAP-001`.
- **Exit Criteria**: Zero `RenderFlex` overflows on `WordIntroCard`, zero parent scroll interference on `CharacterTracingWidget`, working Adventure Map progress/quick-jump, and 100% parity between `--debug` and `--release` builds.

---

### TRC-001 — Lock Parent Scroll Physics During Finger Drawing on `CharacterTracingWidget`
- **Priority**: P0 — Critical (`BUG-001`)
- **Objective**: Prevent parent `SingleChildScrollView` and `ModalBottomSheet` containers from stealing vertical drag gestures when the user draws on the character tracing canvas.
- **Problem Being Solved**: Dragging a finger vertically inside `CharacterTracingWidget` scrolls the entire sheet/screen up and down, making it impossible to trace vertical Thai consonant strokes.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/widgets/tracing_canvas_controller.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, and `lib/ui/screens/script_study_screen.dart`.
  2. Add an optional callback `final ValueChanged<bool>? onInteractionChanged;` to `CharacterTracingWidget`.
  3. Wrap the `CustomPaint` drawing canvas inside `CharacterTracingWidget` with a `Listener`:
     - On `onPointerDown`: invoke `onInteractionChanged?.call(true)`.
     - On `onPointerUp` and `onPointerCancel`: invoke `onInteractionChanged?.call(false)`.
  4. Ensure the `GestureDetector` wrapping the canvas sets `behavior: HitTestBehavior.opaque` and records stroke points using `details.localPosition` clamped to `Rect.fromLTWH(0, 0, canvasSize.width, canvasSize.height)`.
  5. Additionally, register an eager `PanGestureRecognizer` (or `RawGestureDetector`) on the canvas box so the canvas wins vertical and horizontal drags in Flutter's gesture arena immediately on pointer down.
  6. In `alphabet_studio_tab.dart`, `script_study_screen.dart`, and `game_lesson_screen.dart`, maintain `bool _isTracingActive = false;` in state. When `_isTracingActive` is `true`, set the parent `SingleChildScrollView` physics to `const NeverScrollableScrollPhysics()` (and set `enableDrag: false` on any enclosing `ModalBottomSheet`).
- **Expected Behavior**: Touching and dragging anywhere inside the tracing canvas draws a smooth ink line under the finger without moving the surrounding scroll view by a single pixel. Dragging outside the canvas scrolls normally.
- **Files Likely Affected**: `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/widgets/tracing_canvas_controller.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/screens/script_study_screen.dart`, `lib/ui/screens/game_lesson_screen.dart`.
- **Dependencies**: None.
- **Acceptance Criteria**:
  - Vertical and horizontal drags inside the canvas bounds record stroke points and keep parent `ScrollController.offset` unchanged (`0.0` delta).
  - `details.localPosition` is used exclusively so strokes appear directly beneath the touch point.
- **Testing Requirements**: Add a widget gesture test in `test/ui/games_and_tracing_test.dart` embedding `CharacterTracingWidget` inside a `SingleChildScrollView`, performing `tester.drag(find.byType(CharacterTracingWidget), const Offset(0, 120))`, and verifying scroll offset stays `0.0` while recorded stroke points > 1.
- **Definition of Done**: `flutter analyze` reports 0 issues; `flutter test test/ui/games_and_tracing_test.dart` passes; changes committed.

---

### LES-001 — Fix `WordIntroCard` 134px Bottom Overflow and Unblock `"Pokračovať"` Button from Mascot Overlay
- **Priority**: P0 — Critical (`BUG-002`)
- **Objective**: Eliminate the `134-pixel` bottom overflow on `WordIntroCard` and prevent `KamzikMascotWidget` from intercepting taps on the `"Pokračovať"` action button in `GameLessonScreen`.
- **Problem Being Solved**: On `WordIntroCard` ("Nové slovo!"), the column overflows the bottom of standard phone screens by `134 pixels`, cutting off the `🔊` and `🐢` audio buttons, while a bottom-left `KamzikMascotWidget` overlay in `GameLessonScreen` swallows taps aimed at `"Pokračovať"`.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart`, and `lib/ui/widgets/kamzik_mascot_widget.dart`.
  2. In `GameLessonScreen`:
     - Remove `KamzikMascotWidget` from any bottom-left `Positioned` / `Stack` layer that overlaps the bottom action bar.
     - Place `KamzikMascotWidget` cleanly inside the top progress/header row (or above the question card) and wrap decorative mascot instances in `IgnorePointer(ignoring: true, child: ...)`.
     - Pin the primary `"Pokračovať"` / `"Skontrolovať"` button inside a dedicated bottom `SafeArea` container outside the scrollable question card area.
  3. In `WordIntroCard` (`lib/ui/widgets/games/word_intro_card.dart`):
     - Wrap the card's interior `Column` inside `SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: ...)`.
     - Compact excessive vertical `SizedBox` spacers (reduce `24–32px` gaps to `10–14px`) so the badge, Thai script (`GoogleFonts.sarabun(height: 1.75)`), phonetic transcription, translation, `SyllableXrayWidget`, and the row of `🔊` (1.0x) and `🐢` (0.6x) audio buttons fit comfortably on a `360x640` screen.
- **Expected Behavior**: `WordIntroCard` renders with zero overflow on all supported screen sizes, both `🔊` and `🐢` buttons are visible and tappable, and tapping anywhere on `"Pokračovať"` immediately advances to the next lesson step.
- **Files Likely Affected**: `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart`.
- **Dependencies**: None.
- **Acceptance Criteria**:
  - Pumping `GameLessonScreen` on a `360x640` test surface produces zero `RenderFlex` overflow errors.
  - Both normal (`1.0x`) and slow (`0.6x`) audio buttons are visible within the viewport.
  - Tapping the left, center, or right of the `"Pokračovať"` button reliably advances `currentIndex`.
- **Testing Requirements**: Add a small-viewport (`360x640`) widget test in `test/ui/games_and_tracing_test.dart` verifying `WordIntroCard` rendering and `"Pokračovať"` tap progression.
- **Definition of Done**: `flutter analyze` passes with 0 warnings; widget tests pass; changes committed.

---

### MAP-001 — Fix Adventure Map Progress Counter (`X/30 precvičené`), Gold Trophies (`🏆`), and Quick-Jump Button
- **Priority**: P0 — Critical (`BUG-003`)
- **Objective**: Ensure completing any lesson node immediately updates practiced word counts, illuminates gold trophies/crowns on `AdventureMapTabWidget`, and enables the `"▶ Pokračovať v ceste"` quick-jump button.
- **Problem Being Solved**: Completing a game session leaves the chapter card stuck at `"0/30 precvičené"` and `🏆 0`, and tapping `"▶ Pokračovať v ceste"` does nothing.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/view_models/game_lesson_view_model.dart`, `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/services/app_settings_service.dart`, and `lib/data/models/chapter_stats.dart`.
  2. In `GameLessonViewModel`:
     - When a question is answered on the first try, call `srsService.recordReview(wordId, Rating.good)` (or equivalent repository method) so `CardProgress.lastRating` is persisted in SQLite.
     - When the final step of a lesson node completes, persist the node key `"chapter_${chapterId}_node_${nodeIndex}"` into `AppSettingsService.completedAdventureNodes`, increment XP, and update `StreakService`.
  3. In `AdventureMapTabWidget` (`lib/ui/screens/tabs/adventure_map_tab.dart`):
     - When navigating to `GameLessonScreen`, `await Navigator.push(...)` and immediately call `ref.invalidate(homeChaptersProvider)` and `ref.invalidate(streakProvider)` upon return.
     - Compute the displayed practiced word count as `final practicedCount = item.learnedCount + item.learningCount;` (counting all words in the chapter where `lastRating != null`, not only mature `interval >= 7` cards) so `"${practicedCount}/${item.totalCount} precvičené"` increments immediately after a user's first lesson.
     - Render the 3 node crowns/trophies (`🏆`) in gold (`Color(0xFFFFB300)`) based on how many nodes (`nodeIndex` 0, 1, 2) for that `chapterId` are present in `completedAdventureNodes` (or proportional to `practicedCount`).
     - Wire the floating `"▶ Pokračovať v ceste"` button's `onPressed` callback to locate the first chapter where fewer than 3 nodes are completed, smoothly scroll the map's `ScrollController` to that chapter's offset (or directly launch `GameLessonScreen(chapterId: targetChapterId, nodeIndex: nextUncompletedNode)`), and refresh state on return.
- **Expected Behavior**: Finishing a node in Chapter 1 immediately updates the map badge (e.g., `"4/30 precvičené"` and `🏆 1`), and tapping `"▶ Pokračovať v ceste"` launches the user's next uncompleted stepping stone.
- **Files Likely Affected**: `lib/ui/view_models/game_lesson_view_model.dart`, `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/services/app_settings_service.dart`.
- **Dependencies**: None.
- **Acceptance Criteria**:
  - Practiced word counter reflects `learnedCount + learningCount`.
  - Completed node keys persist across app restarts in `SharedPreferences`.
  - Tapping `"▶ Pokračovať v ceste"` navigates to `GameLessonScreen` for the active chapter and node.
- **Testing Requirements**: Update `test/ui/adventure_map_tab_test.dart` to test progress badge updates and quick-jump button navigation.
- **Definition of Done**: `flutter analyze` and `flutter test test/ui/adventure_map_tab_test.dart` pass; changes committed.

---

### MAP-002 — Fix Stepping-Stone Node Hit-Testing & Animation Touch Interception on Adventure Map
- **Priority**: P0 — Critical (`BUG-008`)
- **Objective**: Make every stepping-stone node on `AdventureMapTabWidget` immediately responsive across its entire `88x88 dp` area regardless of pulse animations or background scenery painters.
- **Problem Being Solved**: Tapping nodes on the Adventure Map currently works only when tapped with pixel precision while stationary.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/tabs/adventure_map_tab.dart` and `lib/ui/widgets/world_scenery_painter.dart`.
  2. Wrap all decorative `CustomPaint` layers (`WorldSceneryPainter`, winding path connectors, floating clouds/particles) in `IgnorePointer(ignoring: true, child: ...)`.
  3. Refactor the stepping-stone node widget so `GestureDetector` / `InkWell` is the **outermost stationary wrapper** (`behavior: HitTestBehavior.opaque`) with `ConstrainedBox(constraints: const BoxConstraints(minWidth: 88, minHeight: 88))` encompassing both the circular/octagonal node icon and its text label pill below, placing any `AnimatedBuilder` / `Transform.scale` strictly *inside* the `GestureDetector`.
- **Expected Behavior**: Single-tapping anywhere on a node's icon, border ring, or text label reliably opens `GameLessonScreen` with haptic feedback (`HapticFeedback.selectionClick()`).
- **Files Likely Affected**: `lib/ui/screens/tabs/adventure_map_tab.dart`.
- **Dependencies**: `MAP-001`.
- **Acceptance Criteria**:
  - Outer `GestureDetector` has `HitTestBehavior.opaque` and `>= 88x88 dp` bounds outside any transform animation.
  - All decorative `CustomPaint` widgets on the map are wrapped in `IgnorePointer`.
- **Testing Requirements**: Add a widget test in `test/ui/adventure_map_tab_test.dart` tapping both the icon center and the text label of a stepping stone during animation frames.
- **Definition of Done**: `flutter analyze` and `flutter test test/ui/adventure_map_tab_test.dart` pass; changes committed.

---

### REL-001 — Guarantee Release Build Parity for Adventure Map & Alphabet Studio Tabs
- **Priority**: P0 — Critical (`BUG-004`)
- **Objective**: Ensure `--release` APK/iOS builds render Tab 1 (`AdventureMapTabWidget`) and Tab 2 (`AlphabetStudioTabWidget`) identically to `--debug` builds without silent blank screens.
- **Problem Being Solved**: Release builds fail to display the Adventure Map and Alphabet Studio due to silent error handling when asset manifests or JSON files fail to load.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/home_screen.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/services/script_curriculum_service.dart`, and `pubspec.yaml`.
  2. Verify `pubspec.yaml` explicitly declares `assets/chapters/`, `assets/mascot/`, `assets/chapters.json`, `assets/curriculum.json`, `assets/script_curriculum.json`, and `assets/story_curriculum.json`.
  3. In `ScriptCurriculumService`, ensure that if `rootBundle.loadString('assets/script_curriculum.json')` throws an exception or returns empty in release mode, it falls back seamlessly to a complete, self-contained in-memory dataset of the 44 consonants and 32 vowels rather than returning an empty list.
  4. In `AdventureMapTabWidget` and `AlphabetStudioTabWidget`, replace any `error: (_, __) => const SizedBox.shrink()` with a visible recovery card containing a `"Skúsiť znova"` button that triggers `vocabRepository.initializeFromAssets(force: true)` and invalidates the provider.
- **Expected Behavior**: Both Debug and Release builds display all 3 bottom tabs with full 80-chapter and 44-consonant/32-vowel content immediately on launch.
- **Files Likely Affected**: `lib/services/script_curriculum_service.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `pubspec.yaml`.
- **Dependencies**: `MAP-002`.
- **Acceptance Criteria**:
  - Zero `kDebugMode` guards around tabs in `HomeScreen`.
  - `ScriptCurriculumService` returns all 44 consonants and 32 vowels even if asset bundle loading is mocked to fail.
- **Testing Requirements**: Add a fallback unit test in `test/services/script_curriculum_service_test.dart` verifying non-empty consonant/vowel lists on asset load failure.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

## Milestone M01 — Architecture Consolidation & Technical Debt Cleanup (3 Tasks)
- **Objectives**: Unify the split widget directories (`lib/ui/widgets/` vs. `lib/widgets/`), eliminate duplicate tracing/syllable widgets, and decouple legacy paywall routes.
- **Tasks Included**: `ARC-001`, `ARC-002`, `ARC-003`.
- **Dependencies**: `M00`.
- **Parallelism**: Sequential (`ARC-001` -> `ARC-002` -> `ARC-003`) because they refactor imports across `lib/` and `test/`.
- **Exit Criteria**: Single canonical implementation for every widget; zero dead paywall upsells; 100% green test suite.

---

### ARC-001 — Deduplicate Syllable Builder and Character Tracing Widgets Across `lib/widgets/` and `lib/ui/widgets/`
- **Priority**: P2 — Medium (`BUG-011`)
- **Objective**: Eliminate duplicate widget implementations (`lib/widgets/syllable_builder_widget.dart` vs. `lib/ui/widgets/games/syllable_lego_game.dart`) so all screens use the upgraded canonical components.
- **Problem Being Solved**: Changes made to `SyllableLegoGame` or `CharacterTracingWidget` in `lib/ui/widgets/games/` do not appear in `ScriptStudyScreen` or tests that still import `lib/widgets/syllable_builder_widget.dart`.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/widgets/syllable_builder_widget.dart`, `lib/ui/widgets/games/syllable_lego_game.dart`, `lib/ui/screens/script_study_screen.dart`, and `test/widgets/syllable_builder_test.dart`.
  2. Ensure `SyllableLegoGame` (`lib/ui/widgets/games/syllable_lego_game.dart`) supports all callback parameters needed by `ScriptStudyScreen` and `GameLessonScreen`.
  3. Update `lib/ui/screens/script_study_screen.dart` to use `SyllableLegoGame` and `CharacterTracingWidget` from `lib/ui/widgets/games/`.
  4. Either convert `lib/widgets/syllable_builder_widget.dart` into a clean barrel export/adapter delegating to `SyllableLegoGame` or update `test/widgets/syllable_builder_test.dart` and delete the duplicate implementation.
- **Expected Behavior**: Every screen (`GameLessonScreen`, `ScriptStudyScreen`, `AlphabetStudioTabWidget`) renders the exact same tracing and syllable-building components.
- **Files Likely Affected**: `lib/ui/screens/script_study_screen.dart`, `lib/widgets/syllable_builder_widget.dart`, `lib/ui/widgets/games/syllable_lego_game.dart`, `test/widgets/syllable_builder_test.dart`.
- **Dependencies**: `M00`.
- **Acceptance Criteria**:
  - `ScriptStudyScreen` and `GameLessonScreen` invoke the same canonical tracing and syllable widgets.
  - All existing widget tests in `test/widgets/` and `test/ui/` pass.
- **Testing Requirements**: Run `flutter test test/widgets/syllable_builder_test.dart test/ui/games_and_tracing_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### ARC-002 — Decouple Legacy Paywall UI and Enforce 100% Free Tier Across All Screens
- **Priority**: P2 — Medium (`BUG-011`)
- **Objective**: Ensure no UI screen routes to `PaywallScreen` or displays subscription upsell boxes, while preserving clean compilation.
- **Problem Being Solved**: Legacy references to `paywall_screen.dart` and subscription tiers create dead code paths in a 100% free app.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/services/chapter_access_service.dart`, `lib/models/access_tier.dart`, `lib/ui/screens/about_screen.dart`, `lib/ui/screens/home_screen.dart`, and `lib/ui/screens/paywall_screen.dart`.
  2. Verify `ChapterAccessService` returns `true` for all chapters (`1..80`) and all features unconditionally.
  3. Remove any remaining navigation calls or imports pointing to `PaywallScreen` from `home_screen.dart`, `chapter_detail_screen.dart`, and `about_screen.dart`.
- **Expected Behavior**: Users can access all 80 chapters, Smart Study, Alphabet Studio, and Tone Studio without ever encountering a lock icon or paywall modal.
- **Files Likely Affected**: `lib/services/chapter_access_service.dart`, `lib/ui/screens/home_screen.dart`, `lib/ui/screens/about_screen.dart`, `test/services/chapter_access_service_test.dart`.
- **Dependencies**: `ARC-001`.
- **Acceptance Criteria**:
  - `ChapterAccessService` unlocks Chapters 1–80 unconditionally.
  - Zero UI screens import `paywall_screen.dart`.
- **Testing Requirements**: Run `flutter test test/services/chapter_access_service_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### ARC-003 — Normalize Upstream Phonetic Warnings & PUA Glyph Edge Cases
- **Priority**: P2 — Medium (`BUG-014`)
- **Objective**: Audit and resolve any Private Use Area (PUA) characters or fallback warnings recorded in `assets/transcription_warnings.json` and `docs/PUA_GLYPH_REPORT.json`.
- **Problem Being Solved**: PUA glyphs (`U+F700–U+F71A` from legacy Windows/Mac Thai encodings) render as tofu boxes (`□`) in modern mobile fonts (`Sarabun`) and break syllable matching.
- **Detailed Implementation Instructions**:
  1. Inspect `docs/PUA_GLYPH_REPORT.json`, `assets/transcription_warnings.json`, and `test/curriculum_content_validator_test.dart`.
  2. Ensure all 80 chapter JSON files in `assets/chapters/` and `assets/script_curriculum.json` contain zero PUA codepoints (`U+E000–U+F8FF`), normalizing any legacy PUA diacritics to standard Thai Unicode (`U+0E00–U+0E7F`).
  3. Clear resolved warnings in `assets/transcription_warnings.json` and add a strict assertion in `test/curriculum_content_validator_test.dart` banning PUA codepoints across all chapter assets.
- **Expected Behavior**: All 80 chapters contain 100% standard Unicode Thai characters and valid spaced `czph`/`skph` transcriptions.
- **Files Likely Affected**: `assets/chapters/chapter_*.json`, `assets/transcription_warnings.json`, `test/curriculum_content_validator_test.dart`.
- **Dependencies**: `ARC-002`.
- **Acceptance Criteria**:
  - `test/curriculum_content_validator_test.dart` asserts 0 PUA characters across all 80 chapter JSON files and `script_curriculum.json`.
- **Testing Requirements**: Run `flutter test test/curriculum_content_validator_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

## Milestone M02 — Design System, Dark Mode Parity & WCAG 2.1 Accessibility (3 Tasks)
- **Objectives**: Establish semantic color tokens for *Traiyang* consonant classes and Syllable X-Ray pills in `app_theme.dart`, eliminate hardcoded `Colors.white`/`Colors.black` in game screens, and enforce Thai typography (`height: 1.75`).
- **Tasks Included**: `DES-001`, `DES-002`, `DES-003`.
- **Dependencies**: `M01`.
- **Parallelism**: `DES-001` must run first; `DES-002` and `DES-003` can run in parallel afterward.
- **Exit Criteria**: 100% WCAG 2.1 AA contrast compliance (`>= 4.5:1`) in both Light and Dark themes; zero clipped Thai diacritics.

---

### DES-001 — Add Semantic Traiyang & Syllable X-Ray ThemeExtension Tokens to `app_theme.dart`
- **Priority**: P2 — Medium (`BUG-013`)
- **Objective**: Extend `lib/ui/theme/app_theme.dart` with WCAG 2.1 AA compliant color tokens for *Traiyang* consonant classes (Mid, High, Low), Live/Dead syllables, and the 4 Syllable X-Ray linguistic roles across Light and Dark themes.
- **Problem Being Solved**: Hardcoded `#F57C00` Low-Class Amber on white has only `2.70:1` contrast (failing WCAG AA `4.5:1`), and game cards lack dark-mode token equivalents.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/theme/app_theme.dart`.
  2. Add semantic color fields (via `AppStatusColors` or a dedicated `AppLinguisticColors` `ThemeExtension` accessible via `context.linguisticColors`):
     - **Mid Class (*Akson Klaang*)**: Light FG `#1E6B43` on BG `#E8F5E9` (`6.62:1`); Dark FG `#4ADE80` on BG `#1E293B` (`8.40:1`).
     - **High Class (*Akson Suung*)**: Light FG `#0277BD` on BG `#E1F5FE` (`4.80:1`); Dark FG `#38BDF8` on BG `#1E293B` (`6.83:1`).
     - **Low Class (*Akson Tam*)**: Light FG `#C2410C` on BG `#FFEDD5` (`5.18:1`); Dark FG `#FB923C` on BG `#1E293B` (`6.46:1`).
     - **Syllable X-Ray Initial (Blue)**: Light FG `#1D4ED8` on `#DBEAFE` (`5.49:1`); Dark FG `#93C5FD` on `#1E3A8A`.
     - **Syllable X-Ray Vowel (Orange)**: Light FG `#B45309` on `#FEF3C7` (`4.51:1`); Dark FG `#FCD34D` on `#78350F`.
     - **Syllable X-Ray Final (Green)**: Light FG `#15803D` on `#DCFCE7` (`4.57:1`); Dark FG `#86EFAC` on `#14532D`.
     - **Syllable X-Ray Tone/Silent (Purple)**: Light FG `#6D28D9` on `#EDE9FE` (`5.98:1`); Dark FG `#C4B5FD` on `#4C1D95`.
- **Expected Behavior**: All widgets retrieve linguistic and status colors via `BuildContext` extensions, automatically adapting between Light and Dark themes with `>= 4.5:1` contrast.
- **Files Likely Affected**: `lib/ui/theme/app_theme.dart`.
- **Dependencies**: `M01`.
- **Acceptance Criteria**:
  - Every foreground/background token pair in `app_theme.dart` achieves `>= 4.5:1` contrast ratio.
- **Testing Requirements**: Add a unit test verifying `ThemeData.light` and `ThemeData.dark` extensions register and expose non-null linguistic tokens.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### DES-002 — Replace Hardcoded `Colors.white` / `Colors.black` Across Game Screens & Map for Dark Mode Parity
- **Priority**: P2 — Medium (`BUG-013`)
- **Objective**: Audit all game screens and widgets and replace hardcoded surface/text colors with `context.themeBackground`, `context.themeSurface`, `context.themeTextPrimary`, and `context.themeTextSecondary`.
- **Problem Being Solved**: Hardcoded dark text (`#1E293B` / `Colors.black87`) on dark mode card surfaces (`#1E293B`) produces `1.00:1` invisible text.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/widgets/games/*.dart`, and `lib/ui/widgets/victory_summary_widget.dart`.
  2. Replace hardcoded `Colors.white` card backgrounds with `context.themeSurface` and hardcoded `Colors.black` / `Colors.black87` text with `context.themeTextPrimary`.
- **Expected Behavior**: Toggling Dark Mode in Settings renders all 6 mini-games, the Adventure Map, and Alphabet Studio with crisp legibility and zero dark-on-dark or white-on-white collisions.
- **Files Likely Affected**: `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/widgets/games/*.dart`.
- **Dependencies**: `DES-001`.
- **Acceptance Criteria**:
  - Zero hardcoded `Colors.white` or `Colors.black87` on card containers or primary text labels in `lib/ui/widgets/games/`.
- **Testing Requirements**: Pump `GameLessonScreen` and `AdventureMapTabWidget` under `ThemeMode.dark` in widget tests.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### DES-003 — Enforce `GoogleFonts.sarabun(height: 1.75)` & Fix 91px Right Overflow + Localization in Alphabet Studio
- **Priority**: P1 — High (`BUG-010`, `BUG-015`)
- **Objective**: Fix the `RIGHT OVERFLOWED BY 91 PIXELS` error in the Alphabet Studio detail sheet, strip all English/untranslated Czech strings from explanations, remove the duplicate `Hotovo` button in the tracing modal, and enforce `height: 1.75` on all Thai text styles.
- **Problem Being Solved**: The `Vysvetlenie` row in `AlphabetStudioTabWidget` overflows by `91px`, displays `"Krátké A uprostřed slabiky / Short A..."` in Slovak mode, and stacks duplicate bottom buttons.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/services/script_curriculum_service.dart`, `assets/script_curriculum.json`, and `lib/utils/language_helper.dart`.
  2. In `alphabet_studio_tab.dart`:
     - Wrap the `Vysvetlenie` container in `Expanded` (or stack `Výslovnosť` and `Vysvetlenie` vertically in a `Column` with `softWrap: true`).
     - Remove the redundant outer `Hotovo` button at the bottom of the tracing modal so only `CharacterTracingWidget`'s clean two-button bar (`Zmazať` and `Pokračovať`) is shown.
  3. In `script_curriculum_service.dart` and `assets/script_curriculum.json`:
     - Strip all `/ Short A...` and English substrings.
     - Provide clean Slovak (`sk`) and Czech (`cs`) strings (e.g., `sk`: `"Krátke A uprostred slabiky"`, `cs`: `"Krátké A uprostřed slabiky"`).
     - Add a localized `"Ako písať tento znak"` stroke instruction line above the tracing canvas (e.g., *"Začni malým krúžkom (slučkou) v bode 1 a ťahaj plynulým ťahom v smere šípky."*).
  4. Audit all `GoogleFonts.sarabun(...)` usages across `lib/ui/` and ensure `height: 1.75` is set so upper vowels and tone marks never clip.
- **Expected Behavior**: Opening any consonant or vowel in `AlphabetStudioTabWidget` on a `360px` screen shows zero overflow, 100% localized Slovak or Czech explanations, a clear stroke writing guide, and a single clean action bar.
- **Files Likely Affected**: `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/services/script_curriculum_service.dart`, `assets/script_curriculum.json`, `lib/utils/language_helper.dart`.
- **Dependencies**: `DES-001`.
- **Acceptance Criteria**:
  - Zero `RenderFlex` overflow when pumping the Alphabet detail modal at `360x640`.
  - Zero occurrences of `" / Short"` or English explanations in `script_curriculum_service.dart` or `assets/script_curriculum.json`.
  - Only one primary completion button (`Pokračovať`) appears in the tracing modal.
- **Testing Requirements**: Update `test/ui/alphabet_studio_tab_test.dart` to test the detail modal at `Size(360, 640)` in both `sk` and `cs` locales.
- **Definition of Done**: `flutter analyze` and `flutter test test/ui/alphabet_studio_tab_test.dart` pass; changes committed.

---

## Milestone M03 — Core UX, Onboarding & Audio Lifecycle Polish (4 Tasks)
- **Objectives**: Fix TTS auto-play across consecutive lesson cards, finalize `WelcomeSplashScreen` and 4-slide `OnboardingScreen` integration, enforce progressive 3–4 word batching, and add the Thai TTS voice diagnostic helper in Settings.
- **Tasks Included**: `AUD-001`, `AUD-002`, `ONB-001`, `QUE-001`.
- **Dependencies**: `M02`.
- **Parallelism**: `AUD-001`, `ONB-001`, and `QUE-001` can run in parallel; `AUD-002` follows `AUD-001`.
- **Exit Criteria**: Every word card in a lesson automatically speaks Thai when `autoPlayThaiOnReveal` is `true`; onboarding and splash flows pass 100% of widget tests; chapter words are batched progressively in 3–4 word groups.

---

### AUD-001 — Fix TTS Auto-Play Lifecycle Across Consecutive Word Cards in `GameLessonScreen`
- **Priority**: P1 — High (`BUG-007`)
- **Objective**: Ensure automatic Thai TTS playback triggers reliably on the 1st, 2nd, 3rd, and every subsequent word card during a lesson session.
- **Problem Being Solved**: Currently, auto-play works only on the first word card in `GameLessonScreen` because Flutter reuses the child `State` without a unique `ValueKey` or `didUpdateWidget` trigger.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/games/story_encounter_game.dart`, and `lib/ui/widgets/games/listening_ears_game.dart`.
  2. In `GameLessonScreen`, assign a unique `key: ValueKey('lesson_step_${state.currentIndex}_${currentQuestion.word.id}_${currentQuestion.type.name}')` to the active step widget container.
  3. In `WordIntroCard`, `StoryEncounterGame`, and `ListeningEarsGame`, implement both `initState()` and `didUpdateWidget(covariant oldWidget)`: whenever `oldWidget.word.id != widget.word.id` (or on initial mount) and `ref.read(appSettingsServiceProvider).autoPlayThaiOnReveal` is `true`, schedule `WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(ttsServiceProvider).speak(widget.word.th))`.
- **Expected Behavior**: Stepping from Word 1 to Word 2 to Word 3 in `GameLessonScreen` automatically speaks each Thai word aloud as soon as its card appears.
- **Files Likely Affected**: `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/games/story_encounter_game.dart`, `lib/ui/widgets/games/listening_ears_game.dart`.
- **Dependencies**: `M02`.
- **Acceptance Criteria**:
  - Advancing through 3 consecutive `WordIntroCard` steps calls `TtsService.speak()` exactly 3 times.
  - AppBar in `GameLessonScreen` includes a quick toggle for phonetic hints (`showPhoneticsInGames`).
- **Testing Requirements**: Add a widget test in `test/ui/games_and_tracing_test.dart` with a fake/mocked `TtsService` verifying `speak()` call counts across step transitions.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### AUD-002 — Verify Default Auto-Play ON (`true`) & Add Thai Voice Diagnostic Button in `AboutScreen`
- **Priority**: P2 — Medium
- **Objective**: Ensure `autoPlayThaiOnReveal` and `showPhoneticsInGames` default to `true` on fresh installs, and provide a `"Otestovať thajský hlas"` button in Settings (`AboutScreen`).
- **Problem Being Solved**: Users whose Android/iOS device lacks a local `th-TH` TTS voice pack get silent audio without knowing why.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/services/app_settings_service.dart`, `lib/services/tts_service.dart`, and `lib/ui/screens/about_screen.dart`.
  2. Verify `autoPlayThaiOnReveal` and `showPhoneticsInGames` return `true` when their `SharedPreferences` keys are absent.
  3. In `TtsService`, verify or add `Future<bool> isThaiVoiceAvailable()` checking available languages for `th-TH` or `th`.
  4. In `AboutScreen` (`lib/ui/screens/about_screen.dart`), ensure the `"Otestovať thajský hlas"` button speaks `"สวัสดีครับ"` and shows a localized toast/snackbar indicating whether the `th-TH` voice is active or how to enable it in system TTS settings.
- **Expected Behavior**: Fresh installs have audio and phonetics enabled by default, and users can verify their Thai voice in one tap from Settings.
- **Files Likely Affected**: `lib/services/app_settings_service.dart`, `lib/services/tts_service.dart`, `lib/ui/screens/about_screen.dart`, `test/services/app_settings_service_test.dart`.
- **Dependencies**: `AUD-001`.
- **Acceptance Criteria**:
  - `appSettingsService.autoPlayThaiOnReveal` defaults to `true`.
  - `TtsService.isThaiVoiceAvailable()` handles platform channel responses gracefully without throwing.
- **Testing Requirements**: Update `test/services/app_settings_service_test.dart` and add `test/services/tts_service_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### ONB-001 — Verify `WelcomeSplashScreen` & 4-Slide Interactive `OnboardingScreen` Integration
- **Priority**: P1 — High
- **Objective**: Ensure `lib/main.dart` smoothly displays `WelcomeSplashScreen` during startup initialization and routes first-time users through the complete 4-slide `OnboardingScreen`.
- **Problem Being Solved**: Ensuring zero unused splash widgets, zero lint warnings in `lib/main.dart`, and full test alignment in `test/onboarding_test.dart`.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/main.dart`, `lib/ui/screens/welcome_splash_screen.dart`, `lib/ui/screens/onboarding_screen.dart`, and `test/onboarding_test.dart`.
  2. Verify `lib/main.dart` renders `WelcomeSplashScreen` while awaiting settings and version-aware asset initialization, then transitions to `OnboardingScreen` (if onboarding is not completed) or `HomeScreen`.
  3. Verify `OnboardingScreen` includes all 4 interactive slides (Slide 1: Language `sk`/`cs` picker; Slide 2: Adventure Map & Mini-Games; Slide 3: Syllable X-Ray, Phonetics toggle & TTS audio test; Slide 4: `"Začať dobrodružstvo"` completion CTA).
- **Expected Behavior**: Smooth branded splash screen on startup and intuitive 4-step interactive onboarding on first launch.
- **Files Likely Affected**: `lib/main.dart`, `lib/ui/screens/welcome_splash_screen.dart`, `lib/ui/screens/onboarding_screen.dart`, `test/onboarding_test.dart`.
- **Dependencies**: `M02`.
- **Acceptance Criteria**:
  - `test/onboarding_test.dart` exercises all 4 slides and confirms completion routes to `HomeScreen`.
- **Testing Requirements**: Run `flutter test test/onboarding_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test test/onboarding_test.dart` pass; changes committed.

---

### QUE-001 — Enforce Progressive 3–4 Word Cognitive Batching & Real Chapter Distractors in `GameLessonViewModel`
- **Priority**: P1 — High (`BUG-012`)
- **Objective**: Partition all 22 words of a chapter progressively across stepping stones in batches of 3–4 words (never stuck on `.take(5)`), always introducing each batch with `WordIntroCard` before quizzing with real chapter distractors.
- **Problem Being Solved**: Repeating only the first 5 words of a chapter prevents users from learning words 6–22, and quizzing words before introducing them causes frustration.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/view_models/game_lesson_view_model.dart` and `test/lesson_queue_partition_test.dart`.
  2. Partition the chapter's vocabulary list across stepping stones (`nodeIndex` 0, 1, 2) prioritizing unlearned words (`lastRating == null`) in cognitive batches of **3–4 words per round**:
     - Step 1: `GameType.wordIntro` for each of the 3–4 words in the batch.
     - Step 2: `GameType.matchPairs` using those 3–4 words.
     - Step 3: `GameType.lego` (Syllable Forge) and `GameType.tracing` for the key syllables/characters in the batch.
     - Step 4: `GameType.story` / `GameType.listening` / `GameType.sentenceBank` using real distractors drawn from `chapterWords`.
  3. Ensure missed questions display the slide-up explanation banner containing `SyllableXrayWidget` and re-queue the missed item at the end of the session queue.
- **Expected Behavior**: Playing through a chapter's nodes systematically teaches and tests all words and sentences in digestible 3–4 word micro-batches.
- **Files Likely Affected**: `lib/ui/view_models/game_lesson_view_model.dart`, `test/lesson_queue_partition_test.dart`.
- **Dependencies**: `M02`.
- **Acceptance Criteria**:
  - Every new word in a batch appears in a `GameType.wordIntro` step before appearing in any quiz step.
  - Zero hardcoded placeholder distractors (`'Niečo iné'`, `'Falošný preklad'`) exist anywhere in `lib/ui/widgets/games/`.
- **Testing Requirements**: Run and expand `flutter test test/lesson_queue_partition_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

## Milestone M04 — Functional Overhaul of Syllable X-Ray, Tracing & Mini-Games (5 Tasks)
- **Objectives**: Fix scrambled Thai Unicode rendering in `SyllableXrayWidget`, upgrade `SyllableLegoGame` into the spatial Vowel Compass with undo and multi-syllable clarity, and implement per-character stroke guide waypoints in `CharacterTracingWidget`.
- **Tasks Included**: `XRY-001`, `LEG-001`, `TRC-002`, `GAM-001`, `GAM-002`.
- **Dependencies**: `M03`.
- **Parallelism**: `XRY-001`, `TRC-002`, and `GAM-001` touch distinct files and can run in parallel; `LEG-001` runs after `XRY-001`; `GAM-002` runs after `GAM-001`.
- **Exit Criteria**: Valid Thai Unicode order in all X-Ray breakdowns, spatial Vowel Compass slots with undo in `SyllableLegoGame`, and accurate per-character start points (`1 →`) in `CharacterTracingWidget`.

---

### XRY-001 — Fix Scrambled Thai Unicode Order & Sanitize `(implicit 'a')` in `SyllableXrayWidget` & `SyllableBreakdown`
- **Priority**: P1 — High (`BUG-005`)
- **Objective**: Render every Thai syllable in its valid Unicode sequence (`rawSyllable`: `ไม่`, `เป็น`, `ไร`) with per-character role coloring, and sanitize `"implicit 'a'"` / `"์"` into clean localized chips.
- **Problem Being Solved**: Concatenating `initial + vowel + final` scrambles pre-posed vowels (`มไ`, `ป็เน`, `รไ`) and leaks raw `ค(implicit` text into the UI.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/data/models/syllable_breakdown.dart`, `lib/ui/widgets/syllable_xray_widget.dart`, `lib/ui/widgets/word_bottom_sheet.dart`, and `lib/ui/widgets/flashcard_widget.dart`.
  2. In `SyllableBreakdown` (`lib/data/models/syllable_breakdown.dart`):
     - Ensure `initialGlyph`, `vowelGlyph`, `finalGlyph`, and `toneGlyph` getters detect `"implicit"` (e.g., `"implicit 'a'"`, `"implicit 'o'"`) and return `""` for the raw glyph while exposing `bool get hasImplicitVowel => vowelPattern.toLowerCase().contains('implicit');` and localized description getters.
     - Add `bool get isLiveSyllable` (*Kham Pen* vs. *Kham Taai*) and `String get vowelSpatialZone` (`'left'`, `'right'`, `'top'`, `'bottom'`, `'compound'`).
  3. In `SyllableXrayWidget` (`lib/ui/widgets/syllable_xray_widget.dart`):
     - **Never** concatenate `initialConsonant + vowelPattern + finalConsonant + toneMark` to display the Thai syllable.
     - Always render `syllable.rawSyllable` in `GoogleFonts.sarabun(fontSize: 28, height: 1.75, fontWeight: FontWeight.bold)` using `RichText` where each codepoint in `rawSyllable` is colored by its role using the semantic tokens from `DES-001`:
       - Prefix/Suffix/Upper/Lower Vowels (`เ, แ, โ, ใ, ไ, ะ, า, ำ, ิ, ี, ึ, ื, ุ, ู, ั, ็`) -> Vowel Orange token.
       - Tone & Silent Marks (`่, ้, ๊, ๋, ์`) -> Tone Purple token.
       - Initial Consonant (matching `initialGlyph`) -> Initial Blue token.
       - Final Consonant (matching `finalGlyph`) -> Final Green token.
     - Below `rawSyllable` and `transcribedSyllable`, render color-coded breakdown chips **only** for components that exist in that syllable (showing `"Sam.: skryté krátke 'a'"` when `hasImplicitVowel` is true, and `"Znak ticha (Karant ์)"` when `์` is present).
- **Expected Behavior**: Words like `ไม่เป็นไร` render `ไม่`, `เป็น`, `ไร` in natural Thai order with color-coded characters and clean Slovak/Czech breakdown chips.
- **Files Likely Affected**: `lib/data/models/syllable_breakdown.dart`, `lib/ui/widgets/syllable_xray_widget.dart`, `lib/ui/widgets/word_bottom_sheet.dart`, `lib/ui/widgets/flashcard_widget.dart`.
- **Dependencies**: `DES-001`.
- **Acceptance Criteria**:
  - `SyllableXrayWidget` renders `syllable.rawSyllable` verbatim in valid Unicode sequence.
  - Zero occurrences of raw `"(implicit"` appear in any rendered `Text` or `RichText` widget.
- **Testing Requirements**: Expand `test/models/syllable_breakdown_test.dart` and add widget assertions for `ไม่เป็นไร` and `ศูนย์` in `test/ui/games_and_tracing_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### LEG-001 — Overhaul `SyllableLegoGame` into Spatial "Syllable Forge: Vowel Compass & Jaek Look" with Undo & Multi-Syllable Clarity
- **Priority**: P1 — High (`BUG-006`, `FEAT-002`)
- **Objective**: Replace the rigid 4-box linear slots in `SyllableLegoGame` with a dynamic spatial Vowel Compass (Left, Top, Bottom, Right around a central Consonant Core) supporting tap-to-remove undo, category-matched placement, multi-syllable step progression, and *Sakot Kham* highlight synthesis.
- **Problem Being Solved**: Users get stuck when 2-part syllables (`ขอ`) show 4 mandatory slots, when tiles fill wrong slots blindly, when placed tiles cannot be undone, or when multi-syllable phrases (`maj pen raj`) don't specify which syllable to build.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/widgets/games/syllable_lego_game.dart` and `lib/data/models/syllable_breakdown.dart`.
  2. **Multi-Syllable Stepper**:
     - If `word.parsedSyllables` has multiple syllables (e.g., `ไม่เป็นไร` -> `['ไม่', 'เป็น', 'ไร']`), maintain `int _activeSyllableIndex = 0;` and display a clear stepper header: **`Zostav slabiku ${_activeSyllableIndex + 1}/${syllables.length}: "${activeSyllable.transcribedSyllable}" (zo slova: ${word.phonetic} – ${word.translation})`** alongside a speaker button.
  3. **Dynamic Spatial Slots (No Fake Empty Boxes)**:
     - Inspect `activeSyllable` (`SyllableBreakdown`) and create slots **only** for components actually present in `activeSyllable` (ignore `hasImplicitVowel` as a tile requirement):
       - Central Slot: `Začiatočná spoluhláska` (Blue border/badge).
       - Directional Vowel Slot (`Left`, `Top`, `Bottom`, or `Right` based on `activeSyllable.vowelSpatialZone`): `Samohláska` (Orange border/badge) — only if `activeSyllable.vowelGlyph.isNotEmpty`.
       - Right Final Slot: `Koncová spoluhláska` (Green border/badge) — only if `activeSyllable.finalGlyph.isNotEmpty`.
       - Top Diacritic Slot: `Tón / Znak` (Purple border/badge) — only if `activeSyllable.toneGlyph.isNotEmpty`.
  4. **Category-Matched Placement & Tap-to-Undo**:
     - Color-code and label each tile in the bottom bank with its role (`Spoluhláska`, `Samohláska`, `Koncová`, `Tón`).
     - When a user taps a tile in the bank, place it into the corresponding role slot (or selected slot).
     - Wrap every filled slot in an `InkWell` / `GestureDetector`: tapping a filled slot immediately removes the tile and returns it to the bottom bank. Include a `"↺ Resetovať"` button to clear all slots at once.
  5. **Keep Completed Syllable Visible & Run *Sakot Kham* Pulse**:
     - When all required slots for the syllable are filled correctly, animate a 3-step highlight pulse (Central Initial Consonant first → Vowel/Final second → Tone third), play the audio via `ttsServiceProvider`, and keep the assembled `rawSyllable` visible while the bottom `"Správne! Pokračovať"` banner is shown (never reset slots to `?` before the user taps `"Pokračovať"`).
- **Expected Behavior**: Intuitive spatial syllable assembly where slots match the exact structure of each syllable, mistakes can be undone with a single tap, and multi-syllable words step cleanly from syllable 1 to N.
- **Files Likely Affected**: `lib/ui/widgets/games/syllable_lego_game.dart`.
- **Dependencies**: `XRY-001`.
- **Acceptance Criteria**:
  - A 2-part syllable (`ขอ`) renders exactly 2 active slots (`Začiatočná` + `Samohláska`), not 4.
  - Tapping a filled slot returns its tile to the bank.
  - Multi-syllable words display `"1/N: <transcribedSyllable>"` and step through all syllables.
- **Testing Requirements**: Update `test/widgets/syllable_builder_test.dart` and `test/ui/games_and_tracing_test.dart` to test 2-part, 3-part, and multi-syllable words plus tap-to-undo.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### TRC-002 — Implement Accurate Per-Character Stroke Guide Waypoints (`1 →`) & Dependent Vowel Carrier `อ` in `CharacterTracingWidget`
- **Priority**: P1 — High (`BUG-009`)
- **Objective**: Anchor the red start dot (`1`) and curved directional arrows (`→`) directly onto each Thai character's actual loop/beak geometry, and render combining vowels (`ั, ิ, ี, ึ, ื, ุ, ู`) with a muted carrier consonant `อ` (`อั`).
- **Problem Being Solved**: Currently, `CharacterTracingWidget` renders a static top-right `1 →` arrow floating away from the character template, and renders dependent vowels like `ั` without a base consonant.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/widgets/tracing_canvas_controller.dart`, and `lib/services/script_curriculum_service.dart`.
  2. Define normalized stroke waypoints (`List<Offset>` in `0.0..1.0` canvas coordinates) by character geometry in `ScriptCurriculumService` / `CharacterTracingWidget`:
     - **Inner/Lower-Left Loop Group (`จ, ฉ, ช, ซ, ญ, ฐ, ฑ, ฒ, ณ, ด, ต, ถ, ท, น, บ, ป, ผ, ฝ, พ, ฟ, ม, ย, ล, ว, ส, ห, อ, ฮ`)**: Start point `1` on the loop (e.g., for `จ`: `(0.42, 0.58)` → `(0.58, 0.78)` → `(0.62, 0.32)` → `(0.35, 0.38)`).
     - **Beak-First Group (`ก, ธ, ภ`)**: Start point `1` at bottom-left `(0.32, 0.78)` → beak `(0.30, 0.45)` → `(0.36, 0.40)` → roof `(0.52, 0.28)` → bottom-right `(0.68, 0.78)`.
     - **Upper-Left Loop Group (`ข, ฃ, ค, ฅ, ฆ, ง, ร, ศ, ษ`)**: Start point `1` at upper-left loop `(0.36, 0.35)` following the stem downward and up.
     - **Dependent Vowels (`ั, ิ, ี, ึ, ื, ุ, ู, ็, ่, ้, ๊, ๋, ์`)**: Prepend carrier consonant `อ` in the prompt title (`Nakresli znak: อั`) and render `อ` in muted gray on the canvas while highlighting the target vowel diacritic and placing point `1` at the vowel's starting position (above or below `อ`).
  3. In the `CustomPainter`, draw a smooth dashed path through the character's waypoints with directional arrowheads (`→`) and the numbered badge `1` at `waypoints.first`.
- **Expected Behavior**: Every consonant and vowel displays its starting dot `1` and directional path directly over its template stroke, and dependent vowels never render detached without `อ`.
- **Files Likely Affected**: `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/services/script_curriculum_service.dart`.
- **Dependencies**: `TRC-001`.
- **Acceptance Criteria**:
  - `ก`, `จ`, `ข`, and `ั` each return distinct, geometrically accurate `List<Offset>` stroke waypoints.
  - Dependent vowels display with carrier `อ` in both the prompt header and canvas guide.
- **Testing Requirements**: Add unit tests in `test/widgets/tracing_canvas_controller_test.dart` and `test/ui/games_and_tracing_test.dart` verifying waypoint coordinates and carrier `อ` formatting.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### GAM-001 — Enforce Phonetic Transcription Visibility (`skph`/`czph`) & Audio Replay Across All 6 Mini-Games
- **Priority**: P1 — High
- **Objective**: Ensure that whenever `showPhoneticsInGames` is `true`, every Thai word card and word-bank tile across `MatchPairsGame`, `SentenceWordBankGame`, `StoryEncounterGame`, `ListeningEarsGame`, and `SyllableLegoGame` displays its Slovak/Czech phonetic subtitle underneath the Thai script.
- **Problem Being Solved**: Beginners cannot match or assemble Thai words if tiles only display raw Thai script without phonetic subtitles.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/widgets/games/match_pairs_game.dart`, `lib/ui/widgets/games/sentence_word_bank_game.dart`, `lib/ui/widgets/games/story_encounter_game.dart`, and `lib/ui/widgets/games/listening_ears_game.dart`.
  2. Watch `appSettingsServiceProvider` (`showPhoneticsInGames`) and `languageProvider` (`sk` vs `cs`).
  3. On every Thai card/tile in `MatchPairsGame`, `SentenceWordBankGame`, and `StoryEncounterGame`, render the `skph`/`czph` string in a clean secondary style beneath the Thai script whenever `showPhoneticsInGames` is `true` (and in `ListeningEarsGame`, reveal both Thai script and phonetics immediately upon answer selection).
  4. Use flexible container heights (`Wrap` / `ConstrainedBox(minHeight: 56)`) so multi-line translations (e.g., `"Mám sa dobre (hovorí muž)"`) never clip.
- **Expected Behavior**: Beginners see clear phonetic subtitles under every Thai option, and tapping any Thai card/tile plays its TTS audio.
- **Files Likely Affected**: `lib/ui/widgets/games/match_pairs_game.dart`, `lib/ui/widgets/games/sentence_word_bank_game.dart`, `lib/ui/widgets/games/story_encounter_game.dart`, `lib/ui/widgets/games/listening_ears_game.dart`.
- **Dependencies**: `M03`.
- **Acceptance Criteria**:
  - When `showPhoneticsInGames == true`, all Thai options in `MatchPairsGame`, `SentenceWordBankGame`, and `StoryEncounterGame` render their phonetic subtitle.
  - Zero text clipping on multi-line Slovak/Czech translations.
- **Testing Requirements**: Add widget tests in `test/ui/games_and_tracing_test.dart` verifying phonetic subtitle presence when `showPhoneticsInGames` is toggled on and off.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### GAM-002 — Polish `VictorySummaryWidget` with Practiced Word Audio Replay (`1.0x` & `0.6x`)
- **Priority**: P2 — Medium
- **Objective**: Ensure the end-of-lesson celebration screen (`VictorySummaryWidget`) lists all words practiced during the session with one-tap normal (`🔊 1.0x`) and slow snail (`🐢 0.6x`) audio replay buttons.
- **Problem Being Solved**: Consolidates retention at the end of a game session and gives learners a final auditory review before returning to the Adventure Map.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/widgets/victory_summary_widget.dart` and `lib/ui/screens/game_lesson_screen.dart`.
  2. Pass the list of unique `Word` items practiced in the session to `VictorySummaryWidget`.
  3. Render each practiced word with its Thai script, phonetic transcription, localized meaning, and compact `🔊` (`ttsService.speak`) and `🐢` (`ttsService.speakSlow`) icon buttons, plus the `"Pokračovať na mape"` primary CTA.
- **Expected Behavior**: Completing a lesson displays XP earned, accuracy percentage, `KamzikMascotWidget(state: MascotState.celebration)`, and the scrollable list of practiced words with dual-speed audio buttons.
- **Files Likely Affected**: `lib/ui/widgets/victory_summary_widget.dart`, `lib/ui/screens/game_lesson_screen.dart`.
- **Dependencies**: `GAM-001`.
- **Acceptance Criteria**:
  - `VictorySummaryWidget` renders all practiced words from the completed session with working `speak` and `speakSlow` buttons.
- **Testing Requirements**: Add a widget test for `VictorySummaryWidget` in `test/ui/games_and_tracing_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

## Milestone M05 — OBEC Pedagogical Features & Narrative Subsystem Wiring (5 Tasks)
- **Objectives**: Implement the 4-stage OBEC cognitive gating, *Traiyang* badges, Look-Alike contrast alerts, Progressive Active Recall peek buttons, Tone Studio tab integration, and multi-turn NPC dialogue encounters.
- **Tasks Included**: `PED-001`, `PED-002`, `PED-003`, `PED-004`, `PED-005`.
- **Dependencies**: `M04`.
- **Parallelism**: `PED-001` runs first; `PED-002`, `PED-003`, `PED-004`, and `PED-005` can run in parallel afterward.
- **Exit Criteria**: Full OBEC 4-stage progression, Look-Alike alerts, Tone Studio access from Tab 2, and working NPC dialogue boss nodes.

---

### PED-001 — Enrich `ScriptElement` & `ScriptCurriculumService` with OBEC 4-Stage Gating, Gor Gai Anchors & Look-Alike Groups
- **Priority**: P4 — Feature Enhancement (`FEAT-001`, `FEAT-003` — Essential)
- **Objective**: Ensure `ScriptElement` and `ScriptCurriculumService` expose complete *Traiyang* class metadata, *Gor Gai* acrophonic anchors + emojis, Look-Alike character groups, and the 4-stage cognitive progression helper.
- **Problem Being Solved**: Provides the structured pedagogical metadata required for *Traiyang* badges, Look-Alike contrast alerts, and stage-based scaffolding.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/data/models/script_element.dart`, `lib/services/script_curriculum_service.dart`, and `assets/script_curriculum.json`.
  2. Verify or add fields on `ScriptElement`: `toneClass` (`'mid'`, `'high'`, `'low'`), `anchorWordTh`, `anchorMeaningSk`, `anchorMeaningCs`, `anchorEmoji`, `lookAlikeGroup` (`List<String>`), and `traiyangMnemonicHint`.
  3. Implement `int getUnlockedStageForChapter(int chapterId, Set<String> completedNodes)` returning Stage `1` (Ch 1–5), Stage `2` (Ch 6–15), Stage `3` (Ch 16–30), or Stage `4` (Ch 31–80), and `List<ScriptElement> getConfusablePairsForPractice(String char)`.
- **Expected Behavior**: Any UI widget can query `ScriptCurriculumService` for a character's *Traiyang* class, *Gor Gai* anchor, look-alike counterparts, and cognitive stage.
- **Files Likely Affected**: `lib/data/models/script_element.dart`, `lib/services/script_curriculum_service.dart`, `assets/script_curriculum.json`, `test/services/script_curriculum_service_test.dart`.
- **Dependencies**: `M04`.
- **Acceptance Criteria**:
  - All 44 consonants have valid `toneClass` (`9` mid, `11` high, `24` low) and *Gor Gai* anchor metadata.
  - Look-alike groups (`['บ', 'ป', 'ษ']`, `['ด', 'ค', 'ต']`, `['ข', 'ช', 'ซ']`, `['พ', 'ฟ', 'ผ', 'ฝ']`, `['ถ', 'ภ', 'ฤ']`) resolve bidirectionally.
- **Testing Requirements**: Expand `test/services/script_curriculum_service_test.dart` to verify all 44 consonants, 32 vowels, 4 stages, and look-alike groups.
- **Definition of Done**: `flutter analyze` and `flutter test test/services/script_curriculum_service_test.dart` pass; changes committed.

---

### PED-002 — Render Persistent Traiyang Class Badges, Live/Dead Syllable Pills & Look-Alike Contrast Alerts in UI
- **Priority**: P4 — Feature Enhancement (`FEAT-001`, `FEAT-003`, `FEAT-004` — Essential)
- **Objective**: Display color-coded *Traiyang* badges and `"Pozor na dvojníka!"` (Look-Alike Alert) comparison chips on `WordIntroCard` and `AlphabetStudioTabWidget`, plus Live/Dead syllable (*Kham Pen* / *Kham Taai*) badges on `SyllableXrayWidget`.
- **Problem Being Solved**: Connects the linguistic metadata from `PED-001` and color tokens from `DES-001` directly to the learner's visual experience.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/syllable_xray_widget.dart`, and `lib/ui/screens/tabs/alphabet_studio_tab.dart`.
  2. In `AlphabetStudioTabWidget` and `WordIntroCard`, display the consonant's *Traiyang* class badge using the semantic tokens from `DES-001` and render a compact side-by-side `"Pozor na dvojníka!"` chip whenever `lookAlikeGroup` is non-empty.
  3. In `SyllableXrayWidget`, render a compact pill badge indicating `Živá slabika (Kham Pen)` or `Mŕtva slabika (Kham Taai)` based on `syllable.isLiveSyllable` with a localized 1-line tooltip.
- **Expected Behavior**: Learners see consistent *Traiyang* color coding, side-by-side look-alike character comparisons, and Live/Dead syllable badges across cards and sheets.
- **Files Likely Affected**: `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/syllable_xray_widget.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/utils/language_helper.dart`.
- **Dependencies**: `PED-001`.
- **Acceptance Criteria**:
  - Consonants in `lookAlikeGroup` display side-by-side comparison glyphs in `AlphabetStudioTabWidget` and `WordIntroCard`.
  - `SyllableXrayWidget` displays the Live/Dead syllable badge.
- **Testing Requirements**: Add widget assertions in `test/ui/alphabet_studio_tab_test.dart` and `test/ui/games_and_tracing_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### PED-003 — Implement Progressive Active Recall ("Tap-to-Peek" Phonetic Hint Button) in Stage 3+ Quizzes
- **Priority**: P4 — Feature Enhancement (`FEAT-004` — Recommended)
- **Objective**: Encourage genuine Thai script reading in Stage 3+ (Chapters 16–80) by hiding `skph`/`czph` on quiz prompts behind a one-tap `"💡 Ukázať nápovedu"` peek button while keeping phonetics always visible on `WordIntroCard` and in Chapters 1–15.
- **Problem Being Solved**: Prevents learners in intermediate chapters from relying exclusively on Latin phonetics during quizzes.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/widgets/flashcard_widget.dart` and `lib/ui/widgets/games/story_encounter_game.dart`.
  2. When `chapterId >= 16` (Stage 3+) in quiz views (or when the user enables active-recall mode), collapse the phonetic subtitle on the unrevealed question prompt into a compact `"💡 Ukázať prepis"` chip that reveals `skph`/`czph` immediately when tapped.
- **Expected Behavior**: Chapters 1–15 show phonetics automatically; Chapters 16–80 provide a one-tap peek button on quiz prompts while still showing full phonetics on `WordIntroCard` and answer explanations.
- **Files Likely Affected**: `lib/ui/widgets/flashcard_widget.dart`, `lib/ui/widgets/games/story_encounter_game.dart`.
- **Dependencies**: `PED-001`.
- **Acceptance Criteria**:
  - Tapping `"💡 Ukázať prepis"` reveals the phonetic transcription without penalizing the user's answer.
- **Testing Requirements**: Add a widget test verifying the peek button behavior for `chapterId: 20` vs `chapterId: 1`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### PED-004 — Wire `ToneStudioScreen` & Interactive Tone Calculator into `AlphabetStudioTabWidget`
- **Priority**: P4 — Feature Enhancement (`FEAT-005` — Recommended)
- **Objective**: Expose `ToneStudioScreen` (`tone_rule_matrix_widget.dart`, `tone_rule_calculator_interactive_widget.dart`, `tone_discrimination_game_widget.dart`) directly as a sub-tab (`"Tóny & Pravidlá"`) inside `AlphabetStudioTabWidget`.
- **Problem Being Solved**: Makes the existing, tested Tone Studio widgets easily discoverable from the main navigation bar.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/tabs/alphabet_studio_tab.dart` and `lib/ui/screens/tone_studio_screen.dart`.
  2. Expand the `DefaultTabController` in `AlphabetStudioTabWidget` from 3 sub-tabs to 4 sub-tabs:
     - Sub-Tab 1: `Spoluhlásky (44)`
     - Sub-Tab 2: `Samohlásky (32)`
     - Sub-Tab 3: `Tóny & Pravidlá` (embedding `ToneStudioScreen` / tone matrix & calculator)
     - Sub-Tab 4: `Tréning Písania` (`CharacterTracingWidget`)
- **Expected Behavior**: Users can switch to `"Tóny & Pravidlá"` inside Tab 2 to explore the interactive tone matrix, calculator, and tone discrimination drills anytime.
- **Files Likely Affected**: `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/screens/tone_studio_screen.dart`, `lib/utils/language_helper.dart`.
- **Dependencies**: `PED-001`.
- **Acceptance Criteria**:
  - Tapping the `"Tóny & Pravidlá"` sub-tab in `AlphabetStudioTabWidget` renders the interactive tone rule matrix and calculator without layout overflow.
- **Testing Requirements**: Update `test/ui/alphabet_studio_tab_test.dart` to verify all 4 sub-tabs render.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

### PED-005 — Wire `MultiTurnDialogueRunner`, `TravelJournalSheet`, `NpcRapportSheet` & `MemoryEchoSheet` into Adventure Map & Boss Nodes
- **Priority**: P4 — Feature Enhancement (`FEAT-006` — Future/Optional)
- **Objective**: Connect the existing narrative dialogue runner and companion bottom sheets into Stone 3 ("Rozhovor") and every 10th-chapter Boss Node on `AdventureMapTabWidget`.
- **Problem Being Solved**: Activates the rich story curriculum (`assets/story_curriculum.json`, `lib/services/story_service.dart`, `lib/ui/widgets/games/multi_turn_dialogue_runner.dart`) already present in the repository.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/multi_turn_dialogue_runner.dart`, `lib/ui/widgets/travel_journal_sheet.dart`, `lib/ui/widgets/npc_rapport_sheet.dart`, and `lib/ui/widgets/memory_echo_sheet.dart`.
  2. Add quick-access icon buttons in the `AdventureMapTabWidget` header for `TravelJournalSheet` (`Denník cestovateľa`), `NpcRapportSheet` (`Priatelia v Thajsku`), and `MemoryEchoSheet` (`Ozveny pamäte`).
  3. In `GameLessonScreen` / `GameLessonViewModel`, include a `MultiTurnDialogueRunner` encounter at the end of Stone 3 (`nodeIndex == 2`) or Boss Chapters (`chapterId % 10 == 0`) when story dialogue data exists for that chapter in `StoryContentRepository`.
- **Expected Behavior**: Learners can open their Travel Journal, NPC Rapport, and Memory Echoes from the Adventure Map header and play interactive multi-turn dialogues in conversation nodes.
- **Files Likely Affected**: `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/view_models/game_lesson_view_model.dart`.
- **Dependencies**: `PED-001`.
- **Acceptance Criteria**:
  - Header action icons on `AdventureMapTabWidget` open `TravelJournalSheet`, `NpcRapportSheet`, and `MemoryEchoSheet` cleanly.
  - Stone 3 / Boss nodes render `MultiTurnDialogueRunner` when story content is available.
- **Testing Requirements**: Run `flutter test test/story_domain_test.dart test/story_encounter_ui_test.dart test/memory_echoes_script_mastery_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

## Milestone M06 — Performance, Version-Aware DB Seeding & Repaint Isolation (2 Tasks)
- **Objectives**: Ensure instant cold-start launches via version-aware SQLite seeding (`synced_content_version`) and eliminate unnecessary frame repaints on the Adventure Map.
- **Tasks Included**: `PRF-001`, `PRF-002`.
- **Dependencies**: `M05`.
- **Parallelism**: Parallel (`PRF-001` touches `lib/data/repositories/vocab_repository.dart`; `PRF-002` touches `lib/ui/screens/tabs/adventure_map_tab.dart`).
- **Exit Criteria**: Subsequent app launches skip redundant 80-file JSON parsing; smooth 60/120fps scrolling on `AdventureMapTabWidget`.

---

### PRF-001 — Enforce Version-Aware Idempotent 80-Chapter Seeding & Manual Re-Sync in `VocabRepository`
- **Priority**: P2 — Medium
- **Objective**: Skip redundant JSON parsing of `chapter_01.json`–`chapter_80.json` on cold start when `synced_content_version` matches and 80 chapters exist in SQLite, while preserving 100% of `CardProgress` on content upgrades.
- **Problem Being Solved**: Parsing 80 JSON files on every startup slows down cold launch.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/data/repositories/vocab_repository.dart` and `lib/ui/screens/about_screen.dart`.
  2. Verify `kCurrentContentVersion` in `VocabRepository`: if `prefs.getInt('synced_content_version') == kCurrentContentVersion` and the database already contains `>= 80` chapters (and `force == false`), return immediately without re-parsing the 80 JSON files.
  3. When seeding is required (`force == true` or version mismatch), batch-upsert chapters and words inside a single Drift transaction using `insertOnConflictUpdate` so existing `CardProgress` rows are never deleted.
  4. Verify the `"Obnoviť vstavané kapitoly"` button in `AboutScreen` calls `initializeFromAssets(force: true)` and displays a confirmation snackbar.
- **Expected Behavior**: Instantaneous startup on returning launches and safe, idempotent content updates when `kCurrentContentVersion` is bumped.
- **Files Likely Affected**: `lib/data/repositories/vocab_repository.dart`, `lib/ui/screens/about_screen.dart`, `test/vocab_repository_test.dart`.
- **Dependencies**: `M05`.
- **Acceptance Criteria**:
  - Calling `initializeFromAssets()` a second time when `synced_content_version` matches performs zero redundant JSON asset reads.
  - Forcing re-sync preserves existing `CardProgress` intervals and ratings.
- **Testing Requirements**: Add a test in `test/vocab_repository_test.dart` verifying idempotent re-seeding preserves `CardProgress`.
- **Definition of Done**: `flutter analyze` and `flutter test test/vocab_repository_test.dart` pass; changes committed.

---

### PRF-002 — Isolate `WorldSceneryPainter` and `KamzikMascotWidget` Animations in `RepaintBoundary`
- **Priority**: P3 — Low
- **Objective**: Prevent continuous mascot blinking/breathing animations and background scenery painters from triggering full-list repaints on `AdventureMapTabWidget`.
- **Problem Being Solved**: Unbounded `CustomPaint` repaints during scrolling degrade frame timing on mid-range Android devices.
- **Detailed Implementation Instructions**:
  1. Inspect `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/widgets/world_scenery_painter.dart`, and `lib/ui/widgets/kamzik_mascot_widget.dart`.
  2. Wrap `KamzikMascotWidget` and each chapter's `CustomPaint(painter: WorldSceneryPainter(...))` banner in `RepaintBoundary`.
  3. Ensure `WorldSceneryPainter.shouldRepaint(covariant WorldSceneryPainter oldDelegate)` returns `oldDelegate.chapterId != chapterId || oldDelegate.isDarkMode != isDarkMode` (not `true` unconditionally).
- **Expected Behavior**: Scrolling the 80-chapter Adventure Map maintains 60/120fps with minimal GPU raster thread overhead.
- **Files Likely Affected**: `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/widgets/world_scenery_painter.dart`, `lib/ui/widgets/kamzik_mascot_widget.dart`.
- **Dependencies**: `M05`.
- **Acceptance Criteria**:
  - `WorldSceneryPainter.shouldRepaint` returns `false` when `chapterId` and theme parameters are unchanged.
  - Mascot and scenery painters are wrapped in `RepaintBoundary`.
- **Testing Requirements**: Run `flutter test test/ui/adventure_map_tab_test.dart`.
- **Definition of Done**: `flutter analyze` and `flutter test` pass; changes committed.

---

## Milestone M07 — Automated Testing & Regression Prevention Suite (3 Tasks)
- **Objectives**: Close unit test gaps in `test/services/`, add small-screen (`360x640`) overflow regression tests, and add ViewModel unit tests for `GameLessonViewModel` and `SmartStudyViewModel`.
- **Tasks Included**: `TST-001`, `TST-002`, `TST-003`.
- **Dependencies**: `M06`.
- **Parallelism**: All 3 tasks create/update separate test files in `test/` and can run in parallel.
- **Exit Criteria**: 100% of core services and ViewModels have passing unit tests; all key screens pass `360x640` overflow regression tests.

---

### TST-001 — Add Unit Tests for `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService` & `TtsService`
- **Priority**: P3 — Low (`BUG-015`)
- **Objective**: Create dedicated unit tests for untested services in `lib/services/`.
- **Problem Being Solved**: Prevents regressions in achievement unlocking, chapter selection persistence, script mastery tracking, and TTS fallback logic.
- **Detailed Implementation Instructions**:
  1. Create `test/services/achievements_service_test.dart`, `test/services/chapter_selection_service_test.dart`, and `test/services/tts_service_test.dart` (and expand `test/memory_echoes_script_mastery_test.dart`).
  2. Test streak and vocabulary count milestones in `AchievementsService`, chapter selection toggling in `ChapterSelectionService`, and normal (`1.0x`) vs. slow (`0.6x`) rate configuration in `TtsService`.
- **Expected Behavior**: Comprehensive unit test coverage across `lib/services/`.
- **Files Likely Affected**: `test/services/achievements_service_test.dart`, `test/services/chapter_selection_service_test.dart`, `test/services/tts_service_test.dart`.
- **Dependencies**: `M06`.
- **Acceptance Criteria**:
  - All newly created service test files pass 100%.
- **Testing Requirements**: Run `flutter test test/services/`.
- **Definition of Done**: `flutter analyze` and `flutter test test/services/` pass; changes committed.

---

### TST-002 — Add Unit Tests for `GameLessonViewModel` & `SmartStudyViewModel`
- **Priority**: P3 — Low
- **Objective**: Test session progression, first-try SRS grading, mistake re-queueing, combo streak increments, and node completion persistence in `GameLessonViewModel` and `SmartStudyViewModel`.
- **Problem Being Solved**: `home_view_model_test.dart` and `study_view_model_test.dart` exist in `test/ui/view_models/`, but `GameLessonViewModel` and `SmartStudyViewModel` lack dedicated test files.
- **Detailed Implementation Instructions**:
  1. Create `test/ui/view_models/game_lesson_view_model_test.dart` and `test/ui/view_models/smart_study_view_model_test.dart`.
  2. Verify that answering correctly on the 1st try increments combo and records a positive review, answering incorrectly appends the question to the end of the queue and shows the explanation state, and completing the queue saves `"chapter_${chapterId}_node_${nodeIndex}"` in `AppSettingsService`.
- **Expected Behavior**: Full ViewModel test coverage under `test/ui/view_models/`.
- **Files Likely Affected**: `test/ui/view_models/game_lesson_view_model_test.dart`, `test/ui/view_models/smart_study_view_model_test.dart`.
- **Dependencies**: `M06`.
- **Acceptance Criteria**:
  - All 4 ViewModels in `lib/ui/view_models/` have passing unit test suites in `test/ui/view_models/`.
- **Testing Requirements**: Run `flutter test test/ui/view_models/`.
- **Definition of Done**: `flutter analyze` and `flutter test test/ui/view_models/` pass; changes committed.

---

### TST-003 — Add Small-Viewport (`360x640`) Overflow & Gesture Arena Regression Tests
- **Priority**: P3 — Low (`BUG-001`, `BUG-002`, `BUG-010`)
- **Objective**: Prevent future `RenderFlex` overflows (`134px` bottom overflow, `91px` right overflow) and scroll-hijacking regressions by testing all primary screens at `Size(360, 640)` in both `sk` and `cs` locales.
- **Problem Being Solved**: Default Flutter widget tests run on an `800x600` landscape surface, which masks narrow mobile portrait overflows (`360px` width).
- **Detailed Implementation Instructions**:
  1. In `test/ui/games_and_tracing_test.dart` and `test/ui/alphabet_studio_tab_test.dart`, configure `tester.view.physicalSize = const Size(360, 640); tester.view.devicePixelRatio = 1.0;` (resetting with `addTearDown`).
  2. Pump `GameLessonScreen` (across `WordIntroCard`, `SyllableLegoGame`, `CharacterTracingWidget`, `MatchPairsGame`, `SentenceWordBankGame`, `ListeningEarsGame`) and `AlphabetStudioTabWidget` (including the character detail bottom sheet) in both `sk` and `cs` locales and assert zero overflow errors.
- **Expected Behavior**: Any future layout change that causes an overflow on a `360x640` phone fails the test suite immediately.
- **Files Likely Affected**: `test/ui/games_and_tracing_test.dart`, `test/ui/alphabet_studio_tab_test.dart`.
- **Dependencies**: `M06`.
- **Acceptance Criteria**:
  - All 6 mini-games and the Alphabet Studio detail sheet pass `360x640` portrait rendering tests in both `sk` and `cs`.
- **Testing Requirements**: Run `flutter test test/ui/`.
- **Definition of Done**: `flutter analyze` and `flutter test test/ui/` pass; changes committed.

---

## Milestone M08 — Final Polish, CI/CD Versioning & Release Readiness (2 Tasks)
- **Objectives**: Verify automated version bumping (`tools/bump_version.dart` and `.github/workflows/build-mobile.yml`), synchronize canonical documentation files, and execute the final release gate.
- **Tasks Included**: `REL-002`, `REL-003`.
- **Dependencies**: `M07`.
- **Parallelism**: Sequential (`REL-002` -> `REL-003`).
- **Exit Criteria**: `flutter analyze` reports 0 errors/warnings; `flutter test` passes 100%; version incremented; release APK build succeeds.

---

### REL-002 — Verify Auto-Versioning Script (`tools/bump_version.dart`) & CI Build Workflow (`build-mobile.yml`)
- **Priority**: P3 — Low
- **Objective**: Ensure every local release and GitHub Actions run produces an APK with a monotonically increasing version code (`+buildNumber`) so Android devices can update existing installations without signature/downgrade conflicts.
- **Problem Being Solved**: Prevents Android `"App not installed as package conflicts with an existing package"` errors when installing updated APKs.
- **Detailed Implementation Instructions**:
  1. Inspect `pubspec.yaml`, `tools/bump_version.dart`, `.github/workflows/build-mobile.yml`, and `lib/ui/screens/about_screen.dart`.
  2. Verify `dart run tools/bump_version.dart` cleanly increments the patch version and `+buildNumber` in `pubspec.yaml` and updates any displayed version constant in `AboutScreen`.
  3. Verify `.github/workflows/build-mobile.yml` passes `--build-number=${{ github.run_number }}` (or offset) to `flutter build apk --release`.
- **Expected Behavior**: Seamless over-the-air or sideloaded APK upgrades on Android.
- **Files Likely Affected**: `tools/bump_version.dart`, `.github/workflows/build-mobile.yml`, `pubspec.yaml`, `lib/ui/screens/about_screen.dart`.
- **Dependencies**: `M07`.
- **Acceptance Criteria**:
  - Running `dart run tools/bump_version.dart` increments `version:` in `pubspec.yaml` cleanly.
- **Testing Requirements**: Run `flutter analyze` and `flutter test`.
- **Definition of Done**: Version bump verified and committed.

---

### REL-003 — Final Canonical Documentation Sync & Full Repository Verification Gate
- **Priority**: P3 — Low
- **Objective**: Ensure all 9 canonical Markdown documents (`AUDIT_REPORT.md`, `UI_UX_AUDIT.md`, `BUG_REGISTER.md`, `FEATURE_ROADMAP.md`, `DEVELOPMENT_BACKLOG.md`, `IMPLEMENTATION_RULES.md`, `TESTING_STRATEGY.md`, `DESIGN_SYSTEM.md`, `PROJECT_STATUS.md`) and `AGENTS.md` are committed and 100% of static analysis and automated tests pass.
- **Problem Being Solved**: Prevents documentation drift between `AGENTS.md`, `.cursorrules`, `CLAUDE.md`, and `GEMINI.md`.
- **Detailed Implementation Instructions**:
  1. Ensure `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, and `.cursorrules` reference `IMPLEMENTATION_RULES.md` and `DEVELOPMENT_BACKLOG.md`.
  2. Execute `flutter pub get`, `flutter analyze`, and `flutter test` across the entire repository.
  3. Execute `git status` to verify zero untracked temporary scripts (`patch_*.dart`) or build artifacts exist.
- **Expected Behavior**: Clean working tree, 0 analyzer warnings/errors, and 100% passing unit and widget tests.
- **Files Likely Affected**: Root `.md` documentation files.
- **Dependencies**: `REL-002`.
- **Acceptance Criteria**:
  - `flutter analyze` outputs `No issues found!`.
  - `flutter test` passes 100% of test suites.
- **Testing Requirements**: Full repository test run (`flutter test`).
- **Definition of Done**: Final release commit created.
