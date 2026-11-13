# Kamzík's Thai Odyssey — LLM Execution Backlog

**Document:** `LLM_TASKS_BACKLOG.md`  
**Revision:** 1.0  
**Target agents:** Gemini, Codex, Claude Code, Cursor  
**Execution:** Tasks T01–T10, in order; one task per agent run unless explicitly approved otherwise

---

## 0. Global instructions for the coding agent

You are the senior Flutter/Dart engineer implementing a story-driven upgrade to the existing Thai learning app.

Before changing anything:

1. Read the repository's `AGENTS.md`, `GEMINI.md`, and any relevant local instructions.
2. Read these product documents:
   - `MASTER_APP_SPECIFICATION.md`
   - `STORY_CURRICULUM_DESIGN.md`
   - `IMPLEMENTATION.md`
   - this backlog.
3. Inspect the actual working tree. Do not assume the archive summary is more accurate than source code currently in the repository.
4. Confirm the current Git status and do not overwrite unrelated user changes.

### Mandatory engineering rules

- Preserve Flutter/Dart, Riverpod, Drift, the existing app navigation, SRS, audio services, chapter IDs, and billing entitlements.
- Keep each task scoped to its stated goal. Do not implement later tasks early.
- Do not perform a framework rewrite, broad folder reorganisation, or visual redesign unrelated to the task.
- Never manually edit generated Drift files. Use the project's build runner.
- Never delete, reassign, or renumber a learner's word/SRS row without a verified migration map and tests.
- Words and sentences are distinct content types. Never manufacture a `Word` object to represent a sentence.
- Use stable content IDs, not display strings or array positions, for story/content references.
- Never tokenise Thai sentences by assuming spaces separate words. Use reviewed sentence segments.
- Do not mechanically invent or replace `czph`/`skph` with RTGS romanisation. Preserve and validate the project's learner-facing transcription convention.
- Treat Thai dialogue and phonetics as editorial content. Mark LLM-generated material as draft until checked by a qualified Thai reviewer.
- Keep narrative state, NPC affinity, journal state, and SRS scheduling separate.
- A story choice does not change SRS intervals unless it is explicitly a learning assessment that records a review result.
- Wrong language answers must not reduce affinity or permanently block core story progress.
- Reuse the current `SrsService` as the canonical live scheduler. Do not introduce a third scheduling algorithm.
- Respect Free/Core/Premium access using the existing chapter access service.
- Never weaken or delete tests just to make the build pass.

### Required task completion response

At the end of each task, report:

1. What changed, with file paths.
2. What was intentionally not changed.
3. Tests and commands run, with pass/fail output summaries.
4. Any pre-existing failures, missing tooling, or reviewer blockers.
5. A brief diff summary.
6. Whether the next task is safe to start.


### Standard verification commands

Run the commands available in the environment, adapting only when required by the project:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

When Drift schema changes are involved:

```bash
dart run build_runner build --delete-conflicting-outputs
```

If Flutter/Dart is unavailable, do not claim tests passed. Report the blocker and use source-level/static checks where useful.

---

## T01 — Baseline verification and implementation map

**Task 1 · Baseline only · No feature implementation**

### Ready-to-copy prompt

```text
TASK T01 — BASELINE VERIFICATION ONLY

Act as a senior Flutter/Dart engineer. Read AGENTS.md, GEMINI.md, MASTER_APP_SPECIFICATION.md, STORY_CURRICULUM_DESIGN.md, IMPLEMENTATION.md, and this backlog before inspecting the code.

Goal:
Create a reliable baseline for the story upgrade without changing application behavior.

Inspect and verify these areas against the current working tree:
- pubspec / Dart and Flutter versions
- Drift AppDatabase schema version and tables
- VocabRepository chapter import and word/sentence reads
- GameLessonViewModel queue construction and GameType values
- GameLessonScreen widget dispatch
- StoryEncounterGame and SentenceWordBankGame
- AdventureMapTabWidget and completedAdventureNodes
- ScriptProgress creation and actual read/write usage
- SrsService versus Sm2Scheduler call sites
- CloudBackupService, CloudBackupModel, settings keys
- chapter JSON files and assets/curriculum.json / pubspec asset declarations
- existing tests related to the areas above

Run available baseline commands:
flutter --version
 dart --version
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

If commands cannot run, report exactly why. Do not fabricate test results.

Create `docs/STORY_UPGRADE_BASELINE.md` containing:
1. Verified architecture and exact schema version.
2. Source file map for each feature area.
3. Confirmed defects and corrections to the initial audit.
4. Baseline test output/failures.
5. Risks to learner data, chapter IDs, and billing.
6. Recommended task order and any blocker requiring human review.

Important verified nuance to check, not blindly trust: the current importer appears to merge `sentences` into `Words`; that means sentences are mis-modelled as words, not necessarily dropped. Also verify the four-way lesson partition for omissions and confirm whether ScriptProgress is used anywhere beyond initialisation/backup.

Do not edit application source, JSON content, pubspec dependencies, schema, or generated files. Only create the baseline report if the findings are supported.

Stop after T01 and report the findings and verification commands.
```

### Acceptance criteria

- No application behavior changed.
- Baseline report uses evidence from the current working tree.
- Test status is honest and reproducible.
- High-risk migration details are identified.

---

## T02 — Curriculum source-of-truth, content validator, and data repair

**Task 2**

### Ready-to-copy prompt

```text
TASK T02 — CONTENT INTEGRITY AND CURRICULUM GOVERNANCE

Read the project instructions and all four story-upgrade documents. Verify the actual chapter JSON and content metadata before editing.

Goal:
Make the live 80-chapter JSON corpus safe to use as the story-driven curriculum and add a repeatable content QA validator.

Scope:
1. Confirm `assets/chapters/chapter_01.json` through `chapter_80.json` are the currently imported source.
2. Investigate `assets/curriculum.json`. It describes a different 8-block/72-vocabulary/8-practice sequence and is not bundled by pubspec in the supplied baseline. Do not silently replace the live chapter order or chapter IDs. Either document it as archived/legacy or reconcile it only if the current repository has a clearly approved source of truth.
3. Add a validator/test for chapter IDs, stable IDs, required locale fields, duplicate IDs, missing translations, malformed Thai Unicode, private-use glyphs, sentence segment integrity (when segments exist), and story references if any already exist.
4. Fix the verified English `name_en` errors:
   - Ch 15 `Adjectives I`
   - Ch 16 `Adjectives II`
   - Ch 18 `Adverbs`
   - Ch 21 `Words with ใ (Mai Muan)` (or an equally precise short label)
   - Ch 70 `Measures and Weights`
   - Ch 77 `Mountains, Rivers and Cardinal Directions`
5. Correct Ch 30 `w_30_0` Thai from `ห้องน่งั ลน่` to `ห้องนั่งเล่น`, checking its existing Czech, Slovak, and English meanings.
6. Scan all chapter data for U+F706/U+F708/U+F709 and other private-use/replacement characters. Produce a machine-readable report. Do not globally replace these glyphs without verifying each lexical item; if no qualified Thai reviewer is available, preserve affected values and mark them as blocked for editorial review.
7. Replace the repeated generic sentences in Ch 11, 12, and 17–21 with chapter-specific draft sentences only when their Thai is natural and uses the actual chapter vocabulary. If a qualified reviewer is not available, mark the new records as draft/not release-approved and document that limitation.
8. Expand Chapter 23's two-word vowel chapter with a coherent, reviewed set of real vowel-pattern examples. Do not pad it with unrelated words or duplicate items. If linguistic review is unavailable, create a clearly marked draft proposal and do not claim it is production-ready.

Do not change database schema or importer behavior in this task. Do not add story scenes or change lesson queue behavior.

Tests:
- All 80 chapter files exist exactly once.
- Chapter IDs remain 1–80 and orderIndex is valid.
- No duplicate content IDs within the content pack.
- Validator reports every remaining PUA glyph with file, record ID, field, and code point.
- Tests prove the corrected labels and Ch 30 spelling.
- Existing chapter repository tests remain unchanged/passing.

Run formatting, analysis, and tests available in the environment. Review the complete JSON diff carefully; do not reformat or rewrite every chapter unnecessarily.

Stop after T02. Report all unresolved Thai-review blockers explicitly.
```

### Acceptance criteria

- The canonical live curriculum is explicit.
- A repeatable QA validator/test exists.
- Known metadata and Ch 30 defects are fixed.
- Unreviewed private-use glyphs are not silently replaced.
- Sentence/Chapter 23 editorial work is marked honestly as reviewed or draft.

---

## T03 — Drift schema v6 additive migration

**Task 3 · Learner-data critical**

### Ready-to-copy prompt

```text
TASK T03 — DRIFT SCHEMA V6 ADDITIVE MIGRATION

Read MASTER_APP_SPECIFICATION.md sections 7–8 and IMPLEMENTATION.md Phase 2. Inspect the actual current AppDatabase schema and migration code before editing.

Goal:
Add the schema required for separate sentence learning and persistent story progression without yet deleting or reclassifying any existing Words rows.

Required changes:
1. Raise Drift schema version from 5 to 6.
2. Add `Sentences` with stable content/source key, chapter FK, ordering, Thai/Czech/Slovak/English fields, `czph`, `skph`, reviewed `segmentsJson`, tags, difficulty, and reviewable flag.
3. Add `SentenceProgress` with its own SRS state and sentence FK.
4. Add `StoryProgress` keyed by chapterId + nodeIndex (0–3), with status, scene/turn resume state, story flags, started/completed timestamps, attempt count, XP idempotency field, and updatedAt.
5. Add `NpcAffinity` keyed by stable npcId, score 0–100, relationship stage, last interaction time, unlocked memory IDs, and updatedAt.
6. Add `StoryJournalEntries` with artifact ID, chapter/act references, unlockedAt/viewedAt, and compact metadata.
7. Add `lapseCount` (default 0) and nullable `lastReviewedAt` to `CardProgress`.
8. Update the Drift database table list and regenerate `.g.dart` using build_runner. Never hand-edit generated files.

Migration constraints:
- v5→v6 migration is additive and safe.
- Do not delete or move any existing Words/CardProgress records in the migration callback.
- Do not parse assets or access SharedPreferences from the low-level SQL migration callback.
- Existing v5 word progress must remain byte/value-equivalent after the migration.
- Use proper indexes/FKs/unique constraints; enforce nodeIndex 0–3 where Drift/SQLite support allows.

Tests:
- Fresh v6 database creation.
- v5→v6 migration from a fixture containing Chapters, Words, CardProgress, and ScriptProgress.
- Assert existing word IDs, progress ratings, intervals, repetitions, hidden state, and next review dates are preserved.
- Assert new tables accept valid rows and reject duplicate stable keys/invalid FK references where supported.

Do not change VocabRepository importer behavior in this task. Do not migrate legacy sentence rows yet; that is T04.

Run:
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

Stop after T03. Report migration assumptions and test evidence. Do not proceed if the migration risks losing existing progress.
```

### Acceptance criteria

- Drift v6 compiles and generated files are up to date.
- Fresh-create and v5-upgrade tests pass.
- No existing word progress is deleted or altered.
- No legacy sentence reclassification has happened yet.

---

## T04 — Split sentence import and preserve legacy progress

**Task 4 · Learner-data critical**

### Ready-to-copy prompt

```text
TASK T04 — SEPARATE WORD AND SENTENCE REPOSITORIES / LEGACY RECONCILIATION

Read the Master Specification data contracts and IMPLEMENTATION.md Phase 2. Verify the actual current `VocabRepository.upsertChapterFromJson()` behavior before changing it.

Goal:
Stop merging sentence records into Words and safely convert legacy sentence pseudo-word rows into Sentences/SentenceProgress.

Required changes:
1. Rewrite asset import so `words` insert/upsert only into `Words` and `sentences` insert/upsert only into `Sentences`.
2. Assign and persist stable source IDs/content keys from JSON IDs. Do not use array position as the ongoing identity mechanism.
3. Preserve the integer IDs of existing vocabulary Words rows so CardProgress and related features remain valid.
4. Add sentence APIs such as `getSentencesForChapter`, due/new sentence queries, and sentence-progress read/write methods.
5. Ensure all word-only repository methods—chapter lookup, study words, smart queue, new/due lists, search and chapter statistics—cannot return Sentence rows.
6. Implement a separate, idempotent post-schema content reconciliation for old v5 data. Use the old importer pattern only as one part of the match: verify chapter ID, row position, content strings, and the canonical source JSON before classifying a legacy row as a sentence.
7. If a legacy sentence pseudo-word has CardProgress, copy its scheduling data to SentenceProgress before deleting its old word-progress/word row. Keep provenance or a clear migration marker if supported.
8. Preserve unexpected rows. If a row cannot be confidently matched, keep it and report it rather than deleting it.
9. Update content-version/import logic so DB schema migration and content asset migration remain separate operations.

Critical safety requirements:
- Use a transaction per chapter or a safe migration batch.
- Verify inserted sentence rows and progress before deleting old rows.
- A failed chapter reconciliation must roll back that chapter.
- Running reconciliation twice must not duplicate sentences or change word IDs/progress.
- Preserve the old `completedAdventureNodes` setting; do not change map completion in this task.

Tests:
- Import a fresh chapter with both words and sentences and assert distinct tables.
- Migrate a v5 fixture matching the old generated IDs and verify old word progress exactly.
- Preserve/migrate legacy sentence progress when present.
- Confirm mismatch/unmatched rows are not deleted.
- Verify word search/word counts/new-card queries no longer include sentence strings.
- Verify import is idempotent and stable after JSON array order changes when IDs remain the same.

Do not add story UI or change GameLessonViewModel in this task.

Run code generation if needed, format, analyze, and full tests. Inspect the diff for any data deletion.

Stop after T04. Report before/after word/sentence row counts and migration evidence.
```

### Acceptance criteria

- Words and sentences are truly separate entities.
- Existing vocabulary SRS values survive unchanged.
- No sentence is returned as a word.
- Reconciliation is safe, verifiable, and idempotent.

---

## T05 — Story content models, asset validator, and StoryService

**Task 5**

### Ready-to-copy prompt

```text
TASK T05 — STORY DOMAIN AND DATA-DRIVEN CURRICULUM

Read the story bible and the `story_curriculum.json` contract in MASTER_APP_SPECIFICATION.md. Inspect the actual project architecture and Riverpod provider conventions.

Goal:
Introduce a declarative story content layer and persistent story state, without building the new encounter UI yet.

Required changes:
1. Add `assets/story_curriculum.json` and include it in pubspec asset declarations.
2. Populate the data file with:
   - the eight acts and chapter assignments from STORY_CURRICULUM_DESIGN.md;
   - the NPC definitions from the story bible;
   - biome IDs/palette tokens;
   - a scene/node stub for every chapter's four nodes, or an explicit validated fallback definition;
   - a complete multi-turn Chapter 1 sample scene with dialogue lines and choices;
   - a few reviewed/draft sample scene references for Chapters 21 and 27/30 if editorial status allows.
3. Add typed Dart models for acts, biomes, NPCs, scenes, dialogue lines, questions, choices, and journal artifact definitions.
4. Add a StoryContentRepository that loads once, caches content, indexes it by ID and chapter/node, and returns typed validation errors.
5. Add content validation for unique IDs, chapter existence, node index 0–3, NPC references, scene/line/question/choice references, valid locale keys, and learning-target references.
6. Add StoryService operations to start/resume a node, move dialogue state, resolve a choice, persist story flags, complete a node, apply an affinity event, and unlock a journal artifact.
7. Make completion and affinity operations idempotent. A repeated scene completion must not award XP/affinity/artifact duplicates.
8. Add repository/provider tests for offline asset loading and malformed content.

Content rules:
- Story content is data, not hardcoded in widgets.
- Stable IDs must not derive from displayed Thai strings or array positions.
- Preserve Czech, Slovak, English, and Thai fields; never silently substitute Czech for Slovak.
- Mark generated Thai/phonetics as draft until a qualified Thai reviewer approves them.
- Core scene route must converge after wrong answers.
- StoryService must not own or directly modify SRS schedules.

Do not change the chapter lesson queue or replace StoryEncounterGame in this task. Do not edit the SRS scheduler.

Run formatting, analysis, and tests. Stop after T05 and report validation coverage and all missing scene/data blockers.
```

### Acceptance criteria

- Story assets load offline.
- All acts map the correct 80 live chapters.
- Typed story models and validation exist.
- Chapter 1 scene state persists and completion is idempotent.
- No story UI replacement yet.

---

## T06 — Typed lesson questions, correct four-way partition, and sentence gameplay

**Task 6**

### Ready-to-copy prompt

```text
TASK T06 — LESSON QUEUE REWORK AND REAL SENTENCE BANK

Read IMPLEMENTATION.md Phase 4 and the four-node contract in MASTER_APP_SPECIFICATION.md. Inspect existing GameLessonViewModel, GameLessonScreen, SentenceWordBankGame, and repository APIs.

Goal:
Make all chapter vocabulary reachable exactly once across four balanced batches and activate sentence exercises using actual Sentence records.

Required changes:
1. Replace the word-only GameQuestion shape with a typed question reference that can represent WordQuestion, SentenceQuestion, and DialogueQuestion (use a sealed model or an equally type-safe approach compatible with the project Dart version).
2. Implement deterministic balanced four-way partitioning of vocabulary only. Use the algorithm from IMPLEMENTATION.md; no modulo wraparound, no 3–4 clamp, and no sentence rows in the vocabulary length.
3. Ensure every eligible vocabulary ID appears exactly once across the four first-exposure batches. SRS review items may be added separately and must be identified as reviews.
4. Keep four node roles:
   - Node 0: context hook, word introductions, matching/recognition.
   - Node 1: syllable/script decoding and X-Ray/tone practice where data supports it.
   - Node 2: writing/tracing where suitable plus sentence construction from actual `Sentences` records.
   - Node 3: listening plus dialogue encounter question references.
5. Add real sentence question creation from `getSentencesForChapter`. Queue only sentences with validated/reviewed `segmentsJson` for word-bank construction.
6. Rewrite SentenceWordBankGame to accept a Sentence and its reviewed segments. Do not pass a fake Word or split Thai by spaces. If segments are unavailable, route to a different sentence task and explain the fallback in debug logs.
7. Route word answers to CardProgress/SrsService and sentence answers to SentenceProgress using the same canonical scheduler policy. Do not create a new SRS algorithm.
8. Preserve retry semantics: a wrong item can be retried without awarding duplicate XP or counting it as a separate new card.
9. Define explicit behavior for chapters with fewer than four words; never duplicate words silently. Add a validator warning or a reviewed alternative exercise. Chapter 23 must be flagged until editorial data meets the contract.
10. Ensure node completion persists to StoryProgress while preserving compatibility with current completedAdventureNodes during the transition.

Tests:
- Partition edge cases: totals 0, 1, 2, 3, 4, 5, 17, 20, 25, 30.
- Assert no omission/duplicate across partitions.
- Assert sentences never appear in Word queries/questions.
- Assert SentenceBank uses segments and exact target reconstruction.
- Assert invalid/unsegmented sentence falls back safely.
- Assert sentence SRS writes SentenceProgress only.
- Assert incorrect retry and node completion are idempotent.

Do not build the new NPC dialogue UI in this task. DialogueQuestion may be a typed reference/fallback only.

Run formatting, analysis, targeted tests, and full tests. Stop after T06.
```

### Acceptance criteria

- All vocabulary records are reachable without duplication or omission.
- Sentence bank is reachable and operates on sentence segments.
- No sentence-to-Word casting remains.
- SRS updates the correct content-type table.

---

## T07 — StoryEncounterGame 2.0 multi-turn dialogue vertical slice

**Task 7**

### Ready-to-copy prompt

```text
TASK T07 — MULTI-TURN STORY ENCOUNTER UI

Read MASTER_APP_SPECIFICATION.md section 5.1 and STORY_CURRICULUM_DESIGN.md sections 5–6. Inspect existing TTS/audio services and the StoryService/content repository added in T05.

Goal:
Replace the fake single-word StoryEncounterGame with a data-driven dialogue scene runner and complete one polished Chapter 1 vertical slice.

Required changes:
1. Implement a reusable scene runner that receives a validated Scene/DialogueLine/Question model from StoryContentRepository.
2. Render:
   - chapter/act/location/scene objective;
   - NPC name and portrait/placeholder visual;
   - Kamzík mascot state;
   - Thai dialogue text;
   - CZ/SK/EN translation according to active UI language;
   - optional czph/skph support;
   - normal/slow TTS replay;
   - continue and answer controls;
   - clear correct/incorrect explanation.
3. Implement scene state transitions and resume state using StoryService. Do not embed chapter-specific Thai in the widget.
4. Implement the Chapter 1 multi-turn scene from the story bible, with at least one meaningful response question and one retryable wrong answer.
5. Add one tone-trap interaction using reviewed content metadata if available. If Thai review is missing, keep this interaction behind draft/test data and do not ship the material as approved.
6. Ensure the learner can replay audio, reveal phonetics, hide translations after inspection, and continue when TTS is unavailable.
7. Preserve the existing StoryEncounterGame call site or adapt it with a safe feature flag/fallback, so other chapters do not crash before their scene content is authored.
8. Prevent repeated autoplay caused by Flutter rebuilds; cancel/stop previous audio on line change and dispose.
9. Preserve the rule that wrong language answers do not subtract NPC affinity or permanently block the story.
10. Add widget/view-model tests for multi-turn progression, wrong/right answer, language toggle, TTS fallback, app resume, and missing optional scene content.

Do not build the full regional map or Memory Echoes in this task. Do not hardcode all 80 chapter dialogues in Dart.

Run formatting, analysis, targeted tests, and full tests. Stop after T07 and provide a short manual QA script for the Chapter 1 scene.
```

### Acceptance criteria

- A real multi-turn conversation renders from JSON.
- The NPC/speaker identity and translations are correct.
- A wrong answer is explained and recoverable.
- TTS failure does not block the scene.
- Fallback works for chapters without approved dialogue data.

---

## T08 — Eight-act Adventure Map, NPC Affinity, and Travel Journal

**Task 8**

### Ready-to-copy prompt

```text
TASK T08 — STORY MAP, RAPPORT, AND JOURNAL

Read MASTER_APP_SPECIFICATION.md sections 5.2–5.4 and STORY_CURRICULUM_DESIGN.md sections 2–4, 7–8. Inspect current AdventureMapTabWidget and existing SharedPreferences completion keys.

Goal:
Turn the existing chapter list into an act-based regional journey while preserving all 80 chapter IDs, four node states, access tiers, and old completion data.

Required changes:
1. Refactor AdventureMapTabWidget in place to show eight act regions from story_curriculum.json.
2. Add act detail with biome/location, short summary, NPCs, chapter list, progress, and next objective.
3. Display completed/available/locked state correctly. A locked node must explain its prerequisite; do not leave locked-looking nodes tappable without explanation.
4. Add a prominent Resume Journey action to the next incomplete node.
5. Replace chapterId-modulo scenery with explicit biome/palette metadata. Make painter/theme colors explicit and test dark mode.
6. Migrate old `completedAdventureNodes` SharedPreferences entries into StoryProgress. Parse valid values only, verify all entries, and retain compatibility during transition. Never reset completed nodes.
7. Implement NPC rapport using NpcAffinity with range 0–100 and idempotent event IDs. Do not penalize wrong language answers or gate core learning on affinity.
8. Implement Travel Journal artifact unlock/view state from story JSON definitions. Text stays in assets; DB stores learner-specific unlock/view state.
9. Journal artifact actions should navigate to original vocabulary/sentence IDs, not create duplicate cards or schedules.
10. Verify chapter launches still use the existing ChapterAccessService and Free/Core/Premium behavior.

Tests:
- All 80 chapters map to exactly one act.
- Existing completion keys migrate correctly and remain visible.
- Map act/chapter/node navigation and resume action.
- Light/dark palettes.
- Affinity idempotency and score bounds.
- Journal unlock/view persistence and learning-target links.
- Entitlement checks for representative Free/Core/Premium chapters.

Do not implement Memory Echoes or script weaning in this task. Avoid a broad home-screen redesign.

Run formatting, analysis, tests, and inspect the map manually at narrow and wide sizes. Stop after T08.
```

### Acceptance criteria

- Eight act regions render from data.
- All 80 chapter IDs remain stable and reachable under existing access rules.
- Old node progress is preserved.
- NPC rapport/journal state persists and is idempotent.

---

## T09 — Memory Echoes, script mastery, and relevant tone widgets

**Task 9**

### Ready-to-copy prompt

```text
TASK T09 — SRS MEMORY ECHOES AND SCRIPT PROGRESSION

Read MASTER_APP_SPECIFICATION.md sections 5.5–5.6 and 6. Inspect SrsService, SmartQueueService, ScriptProgress, ScriptCurriculumService, AlphabetStudio, SyllableXRayWidget, and orphan tone/syllable widgets.

Goal:
Use the existing learning systems to provide contextual recall and progressive script support. Do not create a parallel scheduler.

Memory Echo requirements:
1. Confirm CardProgress has `lapseCount` and `lastReviewedAt` from T03; if not, stop and report the missing schema dependency rather than adding ad-hoc state.
2. Update SrsService persistence so review events maintain last-reviewed timestamp and documented lapse count semantics. Keep the existing interval/rating contract unchanged unless a separate approved scheduling task exists.
3. Add repository methods to query due and difficult cards, excluding hidden cards and respecting chapter access.
4. Extend SmartQueueService/map presentation with a small capped number of optional Memory Echo candidates per visit. Do not interrupt an active lesson and do not duplicate a card already in the session.
5. Render each Echo through the chapter's NPC/location context while sending the actual answer to the canonical SRS service.
6. Initial difficulty threshold may be four or more lapses; keep it configurable and documented. A single mistake is not a leech.

Script mastery requirements:
7. Add real read/write methods for ScriptProgress; do not leave it as a seeded-only table.
8. Track reading and writing evidence independently.
9. Implement ScriptMasteryService to return a phonetic support level for a target character/syllable based on demonstrated mastery of its relevant components.
10. Integrate progressive support into WordIntroCard, SyllableXRayWidget, story dialogue, and the most relevant existing study view.
11. A global user preference to always show phonetics is a hard override. Do not hide aids based only on chapter number.

Widget integration:
12. Integrate ToneDiscriminationGameWidget, ToneRuleCalculatorInteractiveWidget, ToneRuleMatrixWidget, ConsonantClusterDrillWidget, SyllableBuilderWidget, SpeedQuizWidget, or TraiyangConsonantCard only where the chapter data and exercise objective justify them. Keep timed speed practice optional; never gate mandatory progress on speed.
13. Do not move all widgets between directories. Do not add an exercise without tests and a data prerequisite.

Tests:
- Lapse counter/time tracking and existing SRS interval invariants.
- Due/leech candidate filters and cap.
- Hidden-card exclusion.
- Echo result updates SRS once and story state separately.
- Script reading/writing progress independently.
- Mastery stage transitions, phonetics override, unknown/unmastered fallback.
- Tone widgets only offered when validated data exists.

Do not change CloudBackupService in this task; backup is T10.

Run formatting, analysis, targeted tests, and full tests. Stop after T09.
```

### Acceptance criteria

- Echoes use real due/lapse state, remain optional, and do not alter story SRS semantics.
- ScriptProgress is read and written by gameplay.
- Phonetic weaning respects demonstrated mastery and user override.
- No orphan widget is integrated without a relevant data/UX case.

---

## T10 — Backup v2, localization/theme fixes, and release regression

**Task 10**

### Ready-to-copy prompt

```text
TASK T10 — BACKUP V2 AND RELEASE HARDENING

Read MASTER_APP_SPECIFICATION.md sections 8–10 and IMPLEMENTATION.md Phase 8. Inspect the current CloudBackupService, CloudBackupModel, AppSettingsState, AppTexts, VictorySummaryWidget, WorldSceneryPainter, entitlement service, and all related tests.

Goal:
Finish compatibility and release hardening after the story/data features are in place.

Required changes:
1. Upgrade the cloud backup model to schemaVersion 2.
2. Include:
   - CardProgress (including lapseCount/lastReviewedAt),
   - SentenceProgress,
   - ScriptProgress,
   - StoryProgress,
   - NpcAffinity,
   - StoryJournalEntries,
   - streak data,
   - user settings,
   - backup time and content/schema version metadata.
3. Keep schema v1 restore support. Missing story/sentence fields default safely; existing word and script progress is preserved.
4. Repair SharedPreferences key mismatches: use the same canonical keys/serialisation as AppSettingsState. completedAdventureNodes must round-trip as a string list, not a string containing JSON text. Prefer a shared key/codec rather than duplicated literals.
5. Validate backup FK/ID consistency and use a safe restore order/transaction. Invalid backups must not partially overwrite local progress.
6. Repair AppTexts duplicate `lang == 'th'` ternary branches with a readable locale switch/map. Add tests for `th`, `en`, `sk`, `cz`, and unknown fallback.
7. Remove hardcoded white surfaces from VictorySummaryWidget and story/map/journal surfaces; use theme tokens. Keep success/error readable in both light and dark themes.
8. Confirm the new biome painter respects the theme and act metadata.
9. Audit existing chapter entitlement logic; do not change product IDs or silently modify access tier mapping.
10. Add or update regression tests for backup v1 restore, backup v2 round-trip, all settings, four languages, light/dark theme, and representative Free/Core/Premium chapter paths.
11. Run full verification and prepare a release QA checklist documenting any remaining human Thai-review blockers.

Do not add new narrative systems or change the SRS scheduling algorithm in this task. Do not remove compatibility fields until all restore tests pass.

Run:
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test

If possible, also build at least the Android debug target. If tooling/environment blocks a command, report it accurately. Inspect the final diff and ensure no user data migration path was weakened.

Stop after T10. Provide a release-readiness report, all remaining risks, and a concise list of manual device QA steps.
```

### Acceptance criteria

- Backup v2 round-trips all learning and story state.
- Backup v1 restores without loss of existing progress.
- Settings keys are consistent and completed nodes restore as a list.
- Language helper works in all four locales.
- Dark mode no longer uses hardcoded white story/summary cards.
- Entitlements are unchanged and verified.
- Full test/analyze results and all outstanding reviewer blockers are documented.

---

## 11. Suggested single-message orchestration prompt

Use this only if the coding agent supports a long-running `/goal` workflow and you intentionally want it to execute the backlog as a sequence. It does not replace the per-task acceptance gates above.

```text
/goal
Implement the Kamzík's Thai Odyssey upgrade by following `LLM_TASKS_BACKLOG.md` tasks T01 through T10 in exact order.

First read AGENTS.md, GEMINI.md, MASTER_APP_SPECIFICATION.md, STORY_CURRICULUM_DESIGN.md, IMPLEMENTATION.md, and LLM_TASKS_BACKLOG.md. Inspect the real working tree and current Git status.

Execute one task at a time. After every task:
- run its required tests and verification commands;
- inspect the complete diff;
- report changed files, test results, risks, and blockers;
- commit the completed task as a separate logical change if repository policy allows;
- do not begin the next task if the current task has a failing migration, data-loss risk, unresolved type error, or missing prerequisite.

Never claim a test passed unless it actually ran. Never guess Thai spelling, pronunciation, tone, or `czph`/`skph`; mark material for qualified review. Preserve existing user progress, chapter IDs, billing behavior, and the canonical SRS policy.

The most critical sequence is: content validator -> Drift v6 additive migration -> verified sentence/word split -> story domain -> typed lesson queue -> dialogue UI -> map/affinity/journal -> Memory Echoes/script mastery -> backup/release hardening.

Do not perform a Flutter rewrite, do not mass-reorganise widget directories, and do not skip a task's acceptance criteria. If the context or execution budget is insufficient, stop at the last fully tested task and write a continuation report that names the next task and any dependencies.
```

---

## 12. Backlog completion checklist

- [ ] T01 baseline verified and recorded.
- [ ] T02 content validation/source-of-truth resolved; Thai review blockers listed.
- [ ] T03 Drift v6 additive migration tested.
- [ ] T04 legacy sentence data separated without losing progress.
- [ ] T05 story data models, validator, and StoryService tested.
- [ ] T06 balanced four-node partition and sentence gameplay tested.
- [ ] T07 multi-turn encounter works as a vertical slice.
- [ ] T08 act map, affinity, and journal persist.
- [ ] T09 Memory Echoes and script weaning tested.
- [ ] T10 backup v2, localization, theme, entitlements, and release regression verified.

# LLM_TASKS_BACKLOG.md — Autonomous Agent Task Index

> **IMPORTANT:** The full, detailed specification for all 32 implementation-ready tasks is maintained in [`DEVELOPMENT_BACKLOG.md`](./DEVELOPMENT_BACKLOG.md). All coding agents must follow [`IMPLEMENTATION_RULES.md`](./IMPLEMENTATION_RULES.md) and commit after every completed task.

## Quick Execution Index (Milestones M00–M08)

| Task ID | Milestone | Priority | Summary | Target Files |
| :--- | :--- | :--- | :--- | :--- |
| `TRC-001` | `M00` | P0 | Lock parent scroll physics (`NeverScrollableScrollPhysics`) during finger drawing on `CharacterTracingWidget` | `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart` |
| `LES-001` | `M00` | P0 | Fix `WordIntroCard` 134px bottom overflow and unblock `"Pokračovať"` button from `KamzikMascotWidget` overlay | `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart` |
| `MAP-001` | `M00` | P0 | Fix Adventure Map practiced counter (`learned + learning`), gold trophies (`🏆`), and `"▶ Pokračovať v ceste"` button | `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/view_models/game_lesson_view_model.dart` |
| `MAP-002` | `M00` | P0 | Place `GestureDetector(behavior: HitTestBehavior.opaque)` (`88x88 dp`) outside node pulse animations and wrap scenery in `IgnorePointer` | `lib/ui/screens/tabs/adventure_map_tab.dart` |
| `REL-001` | `M00` | P0 | Guarantee `--release` build parity for Adventure Map & Alphabet Studio with in-memory curriculum fallback | `lib/services/script_curriculum_service.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`, `pubspec.yaml` |
| `ARC-001` | `M01` | P2 | Deduplicate `syllable_builder_widget.dart` vs `syllable_lego_game.dart` across `lib/widgets/` and `lib/ui/widgets/` | `lib/ui/screens/script_study_screen.dart`, `lib/widgets/syllable_builder_widget.dart` |
| `ARC-002` | `M01` | P2 | Decouple legacy `PaywallScreen` routes and verify 100% free access across all 80 chapters | `lib/services/chapter_access_service.dart`, `lib/ui/screens/home_screen.dart`, `lib/ui/screens/about_screen.dart` |
| `ARC-003` | `M01` | P2 | Normalize upstream phonetic warnings & verify 0 PUA glyphs across all 80 chapter JSON files | `assets/chapters/*.json`, `assets/transcription_warnings.json`, `test/curriculum_content_validator_test.dart` |
| `DES-001` | `M02` | P2 | Add WCAG 2.1 AA compliant *Traiyang* (`#1E6B43`, `#0277BD`, `#C2410C`) and X-Ray tokens to `app_theme.dart` | `lib/ui/theme/app_theme.dart` |
| `DES-002` | `M02` | P2 | Replace hardcoded `Colors.white` / `Colors.black87` across game screens and map for Dark Mode parity | `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/*.dart` |
| `DES-003` | `M02` | P1 | Fix `91px` right overflow & Czech/English text in Alphabet Studio detail sheet; enforce `Sarabun(height: 1.75)` | `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/services/script_curriculum_service.dart`, `assets/script_curriculum.json` |
| `AUD-001` | `M03` | P1 | Fix TTS auto-play across consecutive word cards using unique `ValueKey` and `didUpdateWidget` | `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/widgets/games/word_intro_card.dart` |
| `AUD-002` | `M03` | P2 | Verify `autoPlayThaiOnReveal: true` default and add `"Otestovať thajský hlas"` diagnostic in `AboutScreen` | `lib/services/app_settings_service.dart`, `lib/services/tts_service.dart`, `lib/ui/screens/about_screen.dart` |
| `ONB-001` | `M03` | P1 | Verify `WelcomeSplashScreen` & 4-slide `OnboardingScreen` integration and tests | `lib/main.dart`, `lib/ui/screens/onboarding_screen.dart`, `test/onboarding_test.dart` |
| `QUE-001` | `M03` | P1 | Enforce progressive 3–4 word batching (`WordIntroCard` first) & real chapter distractors in `GameLessonViewModel` | `lib/ui/view_models/game_lesson_view_model.dart`, `test/lesson_queue_partition_test.dart` |
| `XRY-001` | `M04` | P1 | Render valid Thai Unicode sequence (`rawSyllable`) in `SyllableXrayWidget` & sanitize `(implicit 'a')` | `lib/data/models/syllable_breakdown.dart`, `lib/ui/widgets/syllable_xray_widget.dart` |
| `LEG-001` | `M04` | P1 | Upgrade `SyllableLegoGame` into spatial Vowel Compass with dynamic slots, tap-to-undo, and multi-syllable stepper | `lib/ui/widgets/games/syllable_lego_game.dart` |
| `TRC-002` | `M04` | P1 | Add per-character stroke waypoints (`1 →`) and dependent vowel carrier `อ` (`อั`) in `CharacterTracingWidget` | `lib/ui/widgets/games/character_tracing_widget.dart`, `lib/services/script_curriculum_service.dart` |
| `GAM-001` | `M04` | P1 | Enforce `skph`/`czph` subtitle visibility & flexible multi-line heights across all 6 mini-games | `lib/ui/widgets/games/match_pairs_game.dart`, `sentence_word_bank_game.dart`, `story_encounter_game.dart` |
| `GAM-002` | `M04` | P2 | Add practiced word list with `1.0x` (`🔊`) and `0.6x` (`🐢`) audio replay to `VictorySummaryWidget` | `lib/ui/widgets/victory_summary_widget.dart` |
| `PED-001` | `M05` | P4 | Enrich `ScriptElement` & `ScriptCurriculumService` with OBEC 4-stage gating, *Gor Gai* anchors & Look-Alike groups | `lib/data/models/script_element.dart`, `lib/services/script_curriculum_service.dart` |
| `PED-002` | `M05` | P4 | Render *Traiyang* badges, Live/Dead syllable pills & `"Pozor na dvojníka!"` Look-Alike comparison chips | `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/syllable_xray_widget.dart`, `alphabet_studio_tab.dart` |
| `PED-003` | `M05` | P4 | Add `"💡 Ukázať prepis"` tap-to-peek active recall button for Stage 3+ (Chapters 16–80) quizzes | `lib/ui/widgets/flashcard_widget.dart`, `lib/ui/widgets/games/story_encounter_game.dart` |
| `PED-004` | `M05` | P4 | Wire `ToneStudioScreen` & interactive tone calculator as Sub-Tab 3 (`"Tóny & Pravidlá"`) in `AlphabetStudioTabWidget` | `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/screens/tone_studio_screen.dart` |
| `PED-005` | `M05` | P4 | Wire `MultiTurnDialogueRunner`, `TravelJournalSheet`, `NpcRapportSheet` & `MemoryEchoSheet` into Map & Boss nodes | `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/game_lesson_screen.dart` |
| `PRF-001` | `M06` | P2 | Enforce version-aware idempotent 80-chapter seeding (`synced_content_version`) preserving `CardProgress` | `lib/data/repositories/vocab_repository.dart`, `test/vocab_repository_test.dart` |
| `PRF-002` | `M06` | P3 | Wrap `WorldSceneryPainter` & `KamzikMascotWidget` in `RepaintBoundary` and optimize `shouldRepaint` | `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/widgets/world_scenery_painter.dart` |
| `TST-001` | `M07` | P3 | Add unit tests for `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService` & `TtsService` | `test/services/achievements_service_test.dart`, `chapter_selection_service_test.dart`, `tts_service_test.dart` |
| `TST-002` | `M07` | P3 | Add unit tests for `GameLessonViewModel` & `SmartStudyViewModel` | `test/ui/view_models/game_lesson_view_model_test.dart`, `smart_study_view_model_test.dart` |
| `TST-003` | `M07` | P3 | Add `360x640` portrait viewport overflow & gesture arena regression tests in `sk` and `cs` locales | `test/ui/games_and_tracing_test.dart`, `test/ui/alphabet_studio_tab_test.dart` |
| `REL-002` | `M08` | P3 | Verify `tools/bump_version.dart` & `.github/workflows/build-mobile.yml` auto-incrementing build numbers | `tools/bump_version.dart`, `.github/workflows/build-mobile.yml`, `pubspec.yaml` |
| `REL-003` | `M08` | P3 | Final canonical documentation sync, `flutter analyze` (0 issues), and `flutter test` (100% pass) | Root `.md` files |

