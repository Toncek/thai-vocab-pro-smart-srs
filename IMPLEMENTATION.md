# Kamzík's Thai Odyssey — Step-by-Step Implementation Plan

**Document:** `IMPLEMENTATION.md`  
**Revision:** 1.0  
**Date:** 11 November 2026  
**Target:** Existing Flutter/Dart codebase; no framework rewrite

---

# IMPLEMENTATION.md — Architectural & Implementation Status

> **Canonical Reference:** This document is synchronized with [`PROJECT_STATUS.md`](./PROJECT_STATUS.md) and [`DEVELOPMENT_BACKLOG.md`](./DEVELOPMENT_BACKLOG.md).

## 1. Implemented Architecture Summary
- **Data & Persistence Layer (`lib/data/`)**:
  - `app_database.dart` (`.g.dart`): Drift SQLite database (v6+ schema) storing `Chapters`, `Words`, `CardProgress`, and `ScriptMastery`.
  - `vocab_repository.dart`: Version-aware idempotent asset loader seeding `assets/chapters/chapter_01.json`–`chapter_80.json` and `assets/script_curriculum.json`.
  - `story_content_repository.dart`: Loads `assets/story_curriculum.json` for NPC dialogues and narrative encounters.
  - `syllable_breakdown.dart` & `script_element.dart`: Domain models for syntactic word breakdown, *Traiyang* consonant classes, and *Gor Gai* anchors.
- **Services Layer (`lib/services/`)**:
  - **SRS & Queueing**: `sm2_scheduler.dart`, `srs_service.dart`, `smart_queue_service.dart`, `srs_analytics_service.dart`, `srs_heat_calendar_service.dart`.
  - **Audio & Speech**: `tts_service.dart` (dual-speed `1.0x` and `0.6x` `th-TH` synthesis), `audio_playback_controller.dart`, `audio_cache_manager.dart`, `sound_effects_service.dart`, `pronunciation_assessment_service.dart`.
  - **Curriculum & Gamification**: `script_curriculum_service.dart`, `script_mastery_service.dart`, `story_service.dart`, `streak_service.dart`, `achievements_service.dart`, `chapter_access_service.dart` (100% free access across all 80 chapters).
  - **Settings & Sync**: `app_settings_service.dart` (`autoPlayThaiOnReveal: true`, `showPhoneticsInGames: true`, `completedAdventureNodes`), `language_provider.dart` (`sk`/`cs`), `cloud_backup_service.dart`, `deck_sync_service.dart`, `google_auth_service.dart`.
- **Presentation Layer (`lib/ui/`)**:
  - **Startup**: `welcome_splash_screen.dart` -> `onboarding_screen.dart` (4 interactive slides) -> `home_screen.dart`.
  - **Main 3-Tab Shell (`home_screen.dart`)**:
    1. `AdventureMapTabWidget` (`lib/ui/screens/tabs/adventure_map_tab.dart`)
    2. `AlphabetStudioTabWidget` (`lib/ui/screens/tabs/alphabet_studio_tab.dart`) + `ToneStudioScreen` (`lib/ui/screens/tone_studio_screen.dart`)
    3. `_FlashcardsTabWidget` + `StudyScreen` + `SmartStudyScreen`
  - **Game Engine (`game_lesson_screen.dart` & `game_lesson_view_model.dart`)**:
    - Orchestrates `WordIntroCard`, `CharacterTracingWidget`, `SyllableLegoGame`, `MatchPairsGame`, `StoryEncounterGame`, `SentenceWordBankGame`, `ListeningEarsGame`, `MultiTurnDialogueRunner`, and `VictorySummaryWidget`.

---

## 1.2. Active Execution Roadmap (`M00`–`M08`)
Refer to [`DEVELOPMENT_BACKLOG.md`](./DEVELOPMENT_BACKLOG.md) for detailed task instructions:
- **`M00` (Immediate)**: Fix P0 blockers (`TRC-001` canvas scroll lock, `LES-001` `134px` overflow & mascot `IgnorePointer`, `MAP-001`/`MAP-002` map progress & hit-testing, `REL-001` release parity).
- **`M01`**: Consolidate `lib/widgets/` into `lib/ui/widgets/`, deduplicate syllable/tracing widgets, decouple `PaywallScreen`, and verify zero PUA glyphs (`ARC-001`–`ARC-003`).
- **`M02`**: Apply WCAG 2.1 AA *Traiyang* and X-Ray color tokens, fix Dark Mode hardcoded colors, and fix the `91px` right overflow & localization in Alphabet Studio (`DES-001`–`DES-003`).
- **`M03`**: Fix TTS auto-play across consecutive cards (`ValueKey` + `didUpdateWidget`), add voice diagnostics, and enforce 3–4 word batching (`AUD-001`, `AUD-002`, `ONB-001`, `QUE-001`).
- **`M04`**: Fix `SyllableXrayWidget` Unicode rendering order (`rawSyllable`), upgrade `SyllableLegoGame` to the spatial Vowel Compass with undo, and add per-character stroke waypoints (`XRY-001`, `LEG-001`, `TRC-002`, `GAM-001`, `GAM-002`).
- **`M05`–`M08`**: Complete OBEC 4-stage gating, Look-Alike alerts, Tone Studio & Story wiring, version-aware seeding, `360x640` viewport tests, and release automation (`PED-001`–`REL-003`).
---

## 2. Target architecture

### 2.1 Layer responsibilities

| Layer | Current ownership | Target responsibility |
|---|---|---|
| Assets / content | `assets/chapters/chapter_XX.json`, `assets/script_curriculum.json` | Add `assets/story_curriculum.json`; validate stable IDs, Thai Unicode, translations, sentence segments, scene references, and all four locales. |
| Database | `lib/data/database/app_database.dart` | Drift v6 with distinct words, sentences, sentence progress, story node progress, NPC affinity, journal state, and review metadata. |
| Repository | `lib/data/repositories/vocab_repository.dart` | Keep word APIs word-only; add sentence/story repositories or focused methods; run content reconciliation and stable-ID import. |
| Domain services | `lib/services/` | Add `StoryService`, `StoryContentRepository` or equivalent, `StoryProgressService`, and `ScriptMasteryService`; keep one SRS scheduler. |
| Lesson state | `lib/ui/view_models/game_lesson_view_model.dart` | Use typed lesson questions, deterministic word partitions, sentence selection, retry handling, resume state, and explicit completion evidence. |
| Narrative UI | `lib/ui/widgets/games/` | Implement a reusable dialogue scene runner and question types without embedding content in widget code. |
| Map UI | `lib/ui/screens/tabs/adventure_map_tab.dart` | Render eight acts/biomes, chapter routes, node status, resume action, and optional Memory Echoes. |
| Journal / NPC UI | New widgets or screens under `lib/ui/` | Render unlocked artifacts and NPC memories using asset-defined text plus DB-backed learner state. |
| Backup | `lib/services/cloud_backup_service.dart`, `lib/models/cloud_backup_model.dart` | Version 2 backup with word, sentence, script, story, affinity, journal, streak, and settings data. |

### 2.2 Service boundaries

**`VocabRepository`** remains the source of vocabulary records and word progress. Its existing public methods such as `getWordsForChapter`, `getStudyWordsForChapter`, `getNewWordsForChapters`, `getDueWordsForChapters`, `searchWords`, and chapter statistics must no longer receive sentence rows.

**`SentenceRepository`** (or a clearly separated section within `VocabRepository` if the project prefers fewer classes) owns sentence lookup, reviewed segments, sentence search, sentence progress, and sentence-specific SRS methods.

**`StoryContentRepository`** loads and validates `story_curriculum.json`; it maps stable scene/question/NPC/act IDs to typed content models.

**`StoryService`** owns narrative transitions, flags, affinity events, scene resolution, journal unlocks, and reward idempotency. It does not own word or sentence SRS scheduling.

**`ScriptMasteryService`** owns reading/writing evidence for Thai characters and syllable components and returns a support level for a target word/syllable.

**`SrsService`** remains the canonical scheduling service for word and sentence reviews (using the same rating semantics). Avoid creating a third scheduler. `Sm2Scheduler` is a duplicate baseline implementation; deprecate it or prove that a required caller exists before using it.

---

## 3. Phase 0 — Establish a safe baseline

### Goals

- Understand exactly what the checked-in working tree contains.
- Record test/build status before any changes.
- Protect learner progress and paid chapter access.

### Steps

1. Extract the archive into a clean working directory and inspect the current Git status.
2. Run the existing commands in the coding environment:
   - `flutter --version`
   - `dart --version`
   - `flutter pub get`
   - `dart format --output=none --set-exit-if-changed lib test`
   - `flutter analyze`
   - `flutter test`
3. Record pre-existing warnings/failures separately. Do not “fix” unrelated code in the same commit as a story change unless it blocks the next task.
4. Inspect existing tests around `VocabRepository`, `GameLessonViewModel`, `AdventureMapTabWidget`, `CloudBackupService`, settings, SRS, and script curriculum.
5. Add a regression fixture that captures the number of imported chapter words/sentences and current persisted word progress on a test database.
6. Create a release branch or checkpoint before the first DB migration.

### Exit criteria

- Baseline test output is recorded.
- Existing schema is confirmed as v5.
- A test fixture can demonstrate the existing sentence-as-word behavior and can later prove the migration fixed it.
- No app source code has been refactored merely for style.

---

## 4. Phase 1 — Canonical content and data repair

### 4.1 Resolve the curriculum conflict

1. Keep the actual `chapter_01.json`–`chapter_80.json` order as the playable source.
2. Inspect `assets/curriculum.json` version 5.0. It currently describes a different topic sequence (including practice chapters at IDs 10, 20, 30, and so on) and is not included in `pubspec.yaml`.
3. Do not merge the old block structure into the running 80 chapter IDs. Either archive the unused file or rebuild it from the actual chapter JSON and formally declare which metadata file owns display groups.
4. Add a generated/checked content manifest that states the chapter count, content schema, content version, canonical order, and valid act/chapter mapping.
5. Add a test that all 80 IDs exist exactly once and `orderIndex` is strictly increasing.

### 4.2 Create a content QA report

For every chapter record, validate:

- required fields (`id`, `th`, `cz`, `sk`, `en`, `czph`, `skph`),
- no duplicate IDs,
- no duplicate or empty Thai entries unless explicitly justified,
- no private-use Unicode or replacement characters,
- all Thai string values are valid Unicode and visually checked,
- all sentence IDs are stable,
- translation fields are not swapped or copied accidentally,
- every story reference resolves to an existing chapter/content ID.

The audit found 27 vocabulary field values with private-use characters U+F706, U+F708, or U+F709. Build a report with the exact chapter, record ID, field, and code point. Propose replacements only after checking each item. The glyph mapping appears consistent with Thai marks in some cases, but a qualified Thai reviewer must confirm every lexical word before the JSON is edited.

### 4.3 Fix named defects

- Chapter 30 `w_30_0`: replace `ห้องน่งั ลน่` with `ห้องนั่งเล่น` after validating its translations.
- Correct the `name_en` values:
  - Ch 15: `Adjectives I`
  - Ch 16: `Adjectives II`
  - Ch 18: `Adverbs`
  - Ch 21: `Words with ใ (Mai Muan)` or a concise equivalent.
  - Ch 70: `Measures and Weights`
  - Ch 77: `Mountains, Rivers and Cardinal Directions`.
- Correct additional malformed Thai forms found by the QA report. For example, spacing before tone marks and any PUA remnants should be manually reviewed, not guessed.
- Chapter 23 currently has two words. Expand it into an intentional vowel-pattern mini-curriculum: include enough real examples to make the four nodes meaningful. Do not create artificial entries or reuse unrelated chapter words as “vowels”. Use consonant-vowel examples and clear patterns; get Thai-language review.

### 4.4 Replace repeated sentences

Chapters 11, 12, and 17–21 each contain the generic sentence group. Replace them with short sentences using the actual chapter targets:

| Chapter | Target | Example direction for the replacement set |
|---:|---|---|
| 11 — Numbers | Numbers in real situations | Count items, ask how many, give an amount, confirm a total. |
| 12 — Pronouns | Speaker/reference clarity | Short exchanges that contrast ผม / ฉัน / คุณ / เขา / เรา in clear contexts. |
| 17 — Conjunctions/prepositions | Relations between ideas/places | Use และ, แต่, หรือ, จาก, ใน, บน, ใต้ naturally in short directions. |
| 18 — Adverbs | Location and manner | Use ข้างนอก, ข้างใน, ข้างหน้า, ข้างหลัง, ตรงนี้, ที่นั่น in meaningful descriptions. |
| 19 — Colours II | Shade/colour descriptions | Describe two objects, compare shades, identify a specific item. |
| 20 — Time II | Everyday clock expressions | Give a meeting time, ask when something starts, correct a time misunderstanding. |
| 21 — Mai Muan | Words with ใ | Use natural words from the chapter's valid ใ list, especially in short, comprehensible contexts. |

Every sentence needs Thai review, Czech and Slovak translation review, English translation, tone-aware learner transcription, and sentence segmentation before it is usable in the word-bank game.

### Exit criteria

- One content QA report exists.
- All named defects are resolved or explicitly marked “blocked pending Thai review”.
- The canonical live chapter order is documented and tested.
- The 80-chapter act map matches the live files.

---

## 5. Phase 2 — Drift schema v6 migration

### 5.1 Add tables first, do not delete content

Change `AppDatabase.schemaVersion` from 5 to 6. Add the following tables:

1. `Sentences`
2. `SentenceProgress`
3. `StoryProgress`
4. `NpcAffinity`
5. `StoryJournalEntries`

Add `lapseCount` and `lastReviewedAt` to `CardProgress`. The required field definitions and indexes are specified in `MASTER_APP_SPECIFICATION.md`.

Update the `@DriftDatabase(tables: [...])` declaration and regenerate Drift code via the project's build runner. Do not hand-edit generated `.g.dart` files.

### 5.2 Migration implementation

The `onUpgrade` branch should only create tables and add columns. Do not parse asset JSON from inside the SQL migration callback.

Recommended migration shape:

- v5→v6: create new tables and indexes; add progress columns with safe defaults.
- application startup content-migration phase: validate assets, then reclassify legacy sentence-as-word rows in a repository transaction.
- after verification: set a migration marker in a metadata store/table so reconciliation does not run again.

### 5.3 Legacy sentence reconciliation

The old importer in `VocabRepository.upsertChapterFromJson()` concatenates `words` and `sentences` into `allItems`. For string IDs, it generates integer IDs from chapter ID and array position. That behavior creates a recoverable pattern in the provided archive:

- old vocabulary row index `i` (0-based) generally has ID `chapterId * 1000 + i + 1`;
- old sentence row index `j` generally has ID `chapterId * 1000 + wordCount + j + 1`.

Do not rely only on the arithmetic. Use chapter ID, stable source JSON, old record content, and row order as a verification tuple. If a row does not match the expected asset record, preserve it and report it for manual reconciliation.

**Migration transaction algorithm:**

1. Load and validate one chapter's canonical JSON.
2. Read that chapter's existing `Words` rows and any linked `CardProgress` rows.
3. Match expected vocabulary records to legacy rows and preserve their existing integer IDs and progress.
4. Match sentence records against the trailing legacy rows created from the old concatenated list.
5. Insert each sentence into `Sentences` using its stable `sourceId`/`contentKey`.
6. If the old sentence row has `CardProgress`, copy the schedule data into `SentenceProgress` and mark it as migrated legacy sentence progress (via migration provenance if that field is implemented). Do not drop the old progress until the new row has been verified.
7. Verify inserted sentence count, translated text, chapter FK, stable ID, and progress row count.
8. Delete the old sentence pseudo-word's `CardProgress` and `Words` row only after verification succeeds.
9. Commit the chapter transaction and update the migration marker.
10. If verification fails, roll back that chapter and continue app startup in a safe fallback or show an actionable error. Do not partially delete.

Make this idempotent. Running it twice must not duplicate sentences, renumber words, or award extra story rewards.

### 5.4 Stable ID import going forward

Add explicit `sourceId`/`contentKey` support. Future imports must upsert by stable asset ID, not by list position. If integer primary keys are required by existing relations, maintain a deterministic identity map from source key to integer row ID. Array order may change without changing a content item's identity.

### 5.5 Word-only and sentence-only repository APIs

After migration:

- `getWordsForChapter()` returns vocabulary only.
- `getStudyWordsForChapter()` returns vocabulary only.
- `getNewWordsForChapters()` and `getDueWordsForChapters()` return vocabulary only.
- word search and chapter stats count only vocabulary.
- `getSentencesForChapter()` returns sentence objects.
- `getDueSentencesForChapters()` returns reviewable due sentences.
- sentence review writes only `SentenceProgress`.

### Exit criteria

- Fresh DB creation passes.
- v5→v6 migration tests pass with old word rows and old sentence pseudo-word rows.
- All existing word IDs and their SRS values survive exactly.
- All sentence rows have unique stable IDs and are no longer returned by word queries.
- A failed migration cannot leave a half-deleted chapter.

---

## 6. Phase 3 — Story content model, validation, and service

### 6.1 Add content assets

Add `assets/story_curriculum.json` and its path to `pubspec.yaml`. Keep scene content separate from vocabulary files so narrative copy can change without re-importing word progress.

Add a typed content model set, for example:

- `StoryCurriculum`
- `StoryAct`
- `StoryBiome`
- `StoryNpc`
- `StoryScene`
- `DialogueLine`
- `StoryQuestion`
- `StoryChoice`
- `JournalArtifactDefinition`

Names may be adjusted to existing conventions, but IDs and field semantics must match the JSON contract.

### 6.2 Content repository

Create a provider-backed story content repository that:

1. loads JSON once and caches decoded models;
2. validates the version and required fields;
3. indexes scenes by chapter/node and IDs;
4. provides act/NPC/dialogue/question lookups;
5. returns a typed error for invalid or missing content;
6. offers a safe fallback to the old exercise where only optional story content is missing.

### 6.3 StoryService responsibilities

`StoryService` should expose explicit operations, for example:

- `startNode(chapterId, nodeIndex)`
- `resumeNode(chapterId, nodeIndex)`
- `getCurrentScene(chapterId, nodeIndex)`
- `advanceDialogue(sceneId, currentTurn)`
- `resolveChoice(questionId, choiceId)`
- `recordLearningEvidence(contentRef, result)`
- `completeNode(chapterId, nodeIndex)`
- `applyAffinityEvent(eventId, npcId, delta)`
- `unlockJournalArtifact(artifactId)`

These are conceptual interfaces; align method names with the actual view-model architecture. The important behavior is transactional and idempotent state transitions.

**Idempotency:** completing a node twice cannot award XP twice, create duplicate journal entries, or increment affinity twice for the same event ID.

### 6.4 Story flags

Use small, namespaced flags such as `met_mali`, `viewed_home`, `knows_near_far`, or `clinic_visit_complete`. Keep them in `StoryProgress.storyFlagsJson` with typed serialization. Avoid storing a complete dialogue transcript in the DB; the bundled story content can reconstruct it.

### Exit criteria

- The story JSON loads offline.
- Every scene/question/choice ID resolves.
- Every chapter has four node definitions or an explicit fallback definition.
- State transitions and reward idempotency have unit tests.

---

## 7. Phase 4 — Rebuild lesson question types and partitioning

### 7.1 Replace the word-only question object

Current `GameQuestion` contains only a `Word` and `GameType`. This cannot represent separate sentence questions safely.

Replace it with a sealed/union-style typed question reference, or equivalent Dart model:

- `WordQuestion(wordId, gameType, ...metadata)`
- `SentenceQuestion(sentenceId, gameType, ...metadata)`
- `DialogueQuestion(sceneId, questionId, ...)`

The runtime resolves the reference through the appropriate repository. Do not represent a sentence by manufacturing a `Word` object.

### 7.2 Balanced four-way vocabulary partition

Partition eligible **vocabulary words only**. A deterministic, balanced algorithm may calculate:

```text
base = totalWords ~/ 4
remainder = totalWords % 4
size(node) = base + (node < remainder ? 1 : 0)
start(node) = node * base + min(node, remainder)
end(node) = start(node) + size(node)
```

This creates non-overlapping ranges whose union is the complete ordered word set. Do not use modulo wraparound, `clamp(3,4)`, or sorted-progress positions that cause the same words to change node assignment after every review.

Prefer a stable content ordering for first exposure (for example, asset `sortIndex`). SRS priority can add a separate review list; it should not reorder the permanent new-word partition.

Test totals of 0, 1, 2, 3, 4, 5, 17, 20, 25, and 30. Every eligible ID must occur exactly once across the four partitions.

### 7.3 Node-specific queue assembly

**Node 0**
- For unintroduced words in batch 0, queue `WordIntroCard`.
- Queue match/meaning/audio items for that batch.
- Use the chapter's opening story scene.

**Node 1**
- Introduce any new words in batch 1.
- Use Syllable Lego and `SyllableXRayWidget` for the batch.
- Add a tone/consonant/vowel exercise only when the target data has reviewed metadata.

**Node 2**
- Introduce any new words in batch 2.
- Queue writing/tracing for suitable Thai characters or words.
- Queue sentence questions from the chapter's own `Sentences` table, using `segmentsJson`.
- Do not put a sentence through a character-tracing widget merely because it has Thai text.

**Node 3**
- Introduce any new words in batch 3.
- Queue listening for the batch.
- Start the multi-turn NPC scene and use dialogue questions with chapter-specific learning targets.
- Resolve the chapter narrative and journal artifact.

Due word/sentence review items may be added in a controlled small number. Label them `review`, and use their own progress table.

### 7.4 SentenceWordBankGame redesign

The current widget accepts a `Word`, creates tokens from `parsedSyllables` or whitespace, and therefore cannot reliably handle unsegmented Thai sentences. Replace the interface with `Sentence` plus a reviewed segment list.

Required behavior:

- build the target list from `sentence.segments`;
- preserve the concatenated Thai string;
- shuffle complete reviewed segments (not random syllable parts unless the exercise explicitly teaches syllable order);
- provide one or more distractor segments from reviewed vocabulary or grammar material;
- validate by exact segment sequence and exact reconstructed target string;
- show translation, audio, optional phonetics, and grammatical clue;
- gracefully disable this game if segments are absent/invalid and choose listening/recognition instead.

### 7.5 SRS and retries

- Word question results call the canonical word `SrsService`.
- Sentence question results call the same scheduler policy using `SentenceProgress` values.
- Story choice selection changes story state, not SRS, unless a specific question is an explicit language assessment.
- Incorrect learning answers can be retried; the retry must not count as a second independent content item.
- Ensure node completion requires all mandatory questions to be resolved, not just advancing the index.

### Exit criteria

- No sentence ID enters a word-only query.
- All eligible vocabulary appears in exactly one node batch.
- SentenceBank is reached by real node data.
- Chapter 23 empty/short node handling is explicit.
- Retry and SRS tests pass for both words and sentences.

---

## 8. Phase 5 — Multi-turn story encounter UI

### 8.1 Build the new encounter as a reusable scene runner

Implement in incremental steps:

1. Static scene header and NPC identity.
2. One dialogue line with Thai, translation, and TTS.
3. Next-line state and dialogue sequence.
4. A learner-response choice question.
5. Correct/incorrect feedback with replay and explanation.
6. Tone-trap choice and phonetic support.
7. Scene flags and a completion callback.
8. Resume from saved turn after app pause/restart.
9. Journal artifact reveal after node completion.

Keep scene content in JSON. Widgets should receive typed content and callbacks, not hardcoded chapter-specific Thai strings.

### 8.2 Audio

Reuse `TtsService`, `AudioPlaybackController`, and cache services. Ensure:

- playback cancellation when changing lines;
- slow playback does not permanently alter the normal TTS rate;
- no repeated autoplay loop caused by rebuilds;
- the learner can replay any line;
- visual text remains available when TTS fails or is unsupported;
- story completion is not blocked by offline TTS.

### 8.3 Animation and mascot

Reuse `KamzikMascotWidget`. Existing states are sufficient for the first release. NPC portraits and additional animation are optional art milestones. Do not block the data/logic implementation on new animation assets.

### 8.4 Accessibility

Support large font settings, logical reading order, screen reader labels for answer controls, reduced motion, minimum tap targets, and a persistent text alternative for all spoken dialogue.

### Exit criteria

- One complete multi-turn scene works on a small Android screen and one larger screen.
- App interruption resumes safely.
- TTS error paths do not block progress.
- Correct and incorrect outcomes give useful language feedback.

---

## 9. Phase 6 — Map, NPC affinity, and journal

### 9.1 Act map

Refactor `AdventureMapTabWidget` in place rather than replacing the entire home/navigation architecture.

- Show eight acts from the story bible.
- Load act labels, chapter IDs, biome, and NPC presence from `story_curriculum.json`.
- Retain chapter IDs and the existing four-node progression.
- Display the current chapter, next incomplete node, completed nodes, and chapter mastery summary.
- Add a “Resume journey” action.
- Add an act detail panel with location, story objective, and current NPCs.
- Keep chapter search/accessibility from the current chapter selection behavior.

### 9.2 Story progress compatibility

Existing `completedAdventureNodes` lives in SharedPreferences as strings like `chapter_1_node_0`. During migration:

1. Read the old string list.
2. Parse only exact, valid chapter/node keys.
3. Upsert corresponding `StoryProgress` rows as `completed`.
4. Keep the old preference during a compatibility window.
5. Confirm every old completion is present in the new table.
6. Only after backup/restore and release validation, decide whether to stop writing the old key.

Never reset the map silently after upgrading.

### 9.3 Regional biome painter

Replace modulo colour selection with explicit `biomeId` / palette data. Pass theme-aware colors to `WorldSceneryPainter` or use a theme-aware decoration widget. Test light and dark mode.

### 9.4 NPC affinity

- Add affinity state in `NpcAffinity`.
- Use a single service operation that accepts an idempotent event ID.
- Clamp scores 0–100.
- Derive relationship labels from thresholds.
- Award rapport only from social/optional outcomes; no punishment for language mistakes.
- Display one short progress cue; avoid turning every conversation into a points screen.

### 9.5 Travel Journal

- Load artifact definitions from story JSON.
- Store only unlock/view metadata in SQLite.
- Render Thai content and relevant word/sentence links.
- Allow a one-tap revision session using the original content references.
- Preserve journal state in backup.

### Exit criteria

- All 80 chapters have an act assignment.
- All existing completed node keys remain completed after migration.
- Map biome is driven by content metadata and respects theme mode.
- Affinity and journal entries are idempotent and persist.

---

## 10. Phase 7 — Memory Echoes, script weaning, and orphan-widget integration

### 10.1 Memory Echoes

Implement only after separate sentence/word data and the story map exist.

1. Add `lapseCount` and `lastReviewedAt` to `CardProgress`.
2. Update canonical `SrsService` calls to persist last review time and increment lapse count for rating 0; reset/decrease according to a documented policy after successful recalls if desired.
3. Add repository query methods for due cards and difficult cards.
4. Extend `SmartQueueService` carefully; do not change its core in-session queue semantics.
5. Convert candidate word IDs into a short story overlay using an NPC/location associated with the original chapter.
6. Route the actual response to SRS and store the story event separately.
7. Cap Echoes per visit; avoid duplicate items and avoid interrupting an active lesson.
8. Add user setting to disable/limit story reminders if desired.

Initial leech candidate rule: four or more Again/lapse events, pending product tuning. Do not call one failed response a leech.

### 10.2 Script mastery

1. Add repository methods for fetching/updating `ScriptProgress`.
2. Separate reading and writing review events.
3. Track which character and relevant vowel/tone/final-consonant elements a target exercise tests.
4. Define mastery as a configurable series of successful, spaced retrieval events; a single correct attempt is insufficient.
5. Add `ScriptMasteryService.getPhoneticSupportLevel(wordOrSyllable)`.
6. Integrate support level into `WordIntroCard`, `SyllableXRayWidget`, `StoryEncounterGame`, flashcards, and listening/reading exercises.
7. Preserve global settings. If the user explicitly chooses always-show phonetics, never hide them.
8. Test unknown characters, unsupported syllables, mixed mastery, and old progress records.

### 10.3 Orphaned tone/syllable widgets

Do not integrate every widget in one change. First inventory and add a feature matrix:

| Widget | Intended placement |
|---|---|
| `ToneDiscriminationGameWidget` | Node 1 or Node 3 when a reviewed tone contrast exists. |
| `ToneRuleCalculatorInteractiveWidget` | Optional “why this tone?” explanation after a tone question. |
| `ToneRuleMatrixWidget` | Reference panel in Alphabet Studio / Niran workshop. |
| `ConsonantClusterDrillWidget` | Node 1 decoding for chapters with consonant clusters. |
| `SyllableBuilderWidget` | Node 1 or Node 2 with syllable data. |
| `SpeedQuizWidget` | Optional practice/side activity, never a mandatory timed gate. |
| `TraiyangConsonantCard` | Script reference / consonant-class lesson. |

Each integration must have a target, accessibility support, and test. No widget should be added just to increase feature count.

### Exit criteria

- Memory Echoes use existing SRS state and do not duplicate schedules.
- Script progress is genuinely updated/read by gameplay.
- Phonetic support can be forced on by the learner.
- Tone widgets appear only when their data prerequisites are satisfied.

---

## 11. Phase 8 — Backup, localization, themes, and release hardening

### 11.1 Cloud backup

The existing `CloudBackupService` currently backs up word/script progress, streak, and a subset of preferences. It does not include narrative progress. In addition, the preference keys read by the backup do not align with the keys used in `AppSettingsState`, and `completedAdventureNodes` is read as a string instead of the list used by the settings provider.

Implement backup schema version 2:

- word progress,
- sentence progress,
- script progress,
- story progress,
- NPC affinity,
- journal unlock/view state,
- streak,
- settings using one shared key/serialization contract,
- timestamp, database schema version, content schema/version.

Keep v1 restore support. Validate all incoming row IDs/FKs before writing. Use a transaction for database rows and a clear restore order.

### 11.2 Language helper

Replace nested ternaries with an explicit `switch`/lookup function. The first branch should not make the second `lang == 'th'` branch unreachable. Add tests for all locales and fallback behavior.

### 11.3 Theme repair

- Replace hardcoded white card backgrounds in `VictorySummaryWidget` with theme surface tokens.
- Ensure story dialogue choices, feedback, map panels, and journal artifacts use the active theme.
- Make success/failure distinguishable by icon/text as well as colour.
- Respect large text scaling.

### 11.4 Directory and duplicate-component cleanup

Do not reorganise every widget directory before the feature ships. First choose one canonical flashcard implementation and add a deprecation path for the other. Move only files that are touched by the story implementation; update imports with tests. Directory normalisation can be a separate cleanup after release.

### 11.5 Chapter access and monetisation

Run every chapter scene launch through the current `ChapterAccessService`. Verify free/core/premium behavior, restore purchases, and existing product IDs. The new map must not show content that appears unlocked but fails to open because the UI and service disagree.

### 11.6 Release checklist

- Fresh install and upgrade from v5.
- Existing local word progress preserved.
- Existing completed map nodes preserved.
- Cloud backup v1 restore / v2 round-trip.
- Offline act/scene playback.
- Thai TTS available/fallback.
- Czech, Slovak, English, and Thai UI paths.
- Light and dark themes.
- Small Android screen and accessibility text scaling.
- Chapter 23 four-node behavior.
- No private-use characters in shipped Thai content.
- No unreviewed tone-trap distractor shipped.
- `flutter analyze` and complete test suite.

---

## 12. Test plan

### 12.1 Data and content tests

- Parse all 80 chapter JSON files.
- Assert exact chapter ID set 1–80 and unique stable IDs.
- Assert 1,552 vocabulary/450 sentence baseline counts before editorial changes, then update expected counts intentionally after data repair.
- Assert chapter 23 meets its new minimum content requirement.
- Assert no PUA/replacement characters remain in Thai learner-facing strings.
- Assert each sentence segment sequence reconstructs the original Thai string.
- Assert every story target ID exists.
- Assert all required locale fields exist or use a declared fallback.

### 12.2 Database and repository tests

- Fresh v6 DB creates all tables/indexes.
- v5→v6 creates the new schema without deleting word data.
- Legacy word/sentence split is idempotent.
- Legacy sentence progress is preserved if present.
- Word repository methods return only `Words` records.
- Sentence repository methods return only `Sentences` records.
- Stable source IDs survive content array reorder.
- Search and chapter counts remain type-correct.

### 12.3 Lesson and SRS tests

- Partition sizes sum to total.
- Every word ID occurs in exactly one node partition.
- No modulo duplicates or omissions.
- `SentenceQuestion` calls sentence progress, not word progress.
- Wrong-answer retry does not award duplicate XP or count the item twice as new.
- Dialogue choice does not alter SRS unless it is a declared assessment.
- Node completion is idempotent.

### 12.4 Narrative tests

- Story JSON with a missing NPC/line/choice is rejected by validator.
- Every scene has an appropriate node and chapter ID.
- Scene resumes from saved `dialogueTurnIndex`.
- Story flags persist.
- Affinity changes once per event ID and remains between 0 and 100.
- Journal artifacts unlock once and open related learning IDs.
- One incorrect answer can be corrected without blocking the scene.

### 12.5 Widget tests

- Multi-turn dialogue displays the correct speaker and localization.
- Thai audio buttons invoke TTS without autoplay loops.
- Phonetics toggle and mastery stages work.
- Tone-trap explanation displays correct meanings.
- Sentence bank works with reviewed segments and refuses invalid unsegmented sentences.
- Map has eight acts and all 80 chapters.
- Memory Echo appears only when candidate data exists.
- Story screen works under text scaling and dark mode.

### 12.6 Backup tests

- v1 backup restores to v6 with safe defaults for new story tables.
- v2 backup round-trips all progress.
- Completed node list is serialised as a JSON array and restored correctly.
- Settings are read from the same keys the settings provider writes.
- Invalid backup data produces a clear error without partial database corruption.

---

## 13. Operational guardrails for coding agents

- Read `AGENTS.md` and project instructions before modifying source.
- Keep tasks scoped. Do not perform a Flutter rewrite or replace Riverpod/Drift.
- Do not edit generated Drift files manually.
- Do not modify existing content IDs without a migration map.
- Do not delete or reclassify rows until the new table has been populated and verified.
- Do not generate Thai dialogue without a reviewer status field and QA pass.
- Do not invent `czph`/`skph` from English romanisation.
- Do not use spaces as an assumption for Thai word segmentation.
- Do not put story flags in the SRS table or SRS intervals in the story-progress table.
- Do not change billing entitlement IDs or premium access logic during map refactoring.
- After each phase: format, analyze, run targeted tests, run the full tests if possible, inspect the diff, and commit the phase separately.
- If a test fails, identify whether it is pre-existing or caused by the change. Do not hide failures or weaken tests to make the build green.

---

## 14. Suggested implementation milestones

| Milestone | Deliverable | Release gate |
|---|---|---|
| M0 — Stable baseline | Current app/test snapshot | Baseline failures known. |
| M1 — Clean content | Canonical chapter data + validator | No critical data corruption or unreviewed labels. |
| M2 — Safe v6 data | Sentences separate; migrations pass | Word progress preserved. |
| M3 — Story foundation | Story JSON, typed models, StoryService | All scene references validate. |
| M4 — Lesson integration | Typed questions, sentence bank, balanced partition | All content is reachable and type-correct. |
| M5 — First story vertical slice | Multi-turn Ch 1 scene and one act biome | Offline and resume pass. |
| M6 — Full act map | Eight act regions and journal | Old completion state preserved. |
| M7 — Learning depth | Tone traps, script weaning, Memory Echoes | Linguistic review and SRS tests pass. |
| M8 — Release hardening | Backup v2, all locales/themes, full test suite | No regression in entitlement or progress. |
