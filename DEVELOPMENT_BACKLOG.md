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
