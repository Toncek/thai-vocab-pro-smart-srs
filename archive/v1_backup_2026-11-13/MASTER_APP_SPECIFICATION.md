# Kamzík's Thai Odyssey — Master App Specification

**Document:** `MASTER_APP_SPECIFICATION.md`  
**Product:** Thai Vocab Pro (`package: thajcina`, Android application ID `com.thajcina`)  
**Baseline archive:** `thai-vocab-pro-smart-srs-main.zip`  
**Specification revision:** 1.0  
**Date:** 11 November 2026  
**Status:** Target-state specification; not an implementation report

---

## 1. Executive vision

Transform Thai Vocab Pro from a vocabulary-and-exercise app with an adventure-map skin into a genuinely story-driven Thai-learning RPG. The story must be a learning interface, not decoration placed around disconnected quizzes.

The player follows **Kamzík**, a chamois from the Tatra mountains, through Thailand. He arrives with a small travel journal and a damaged map. Local people help him find his way; in return, he learns to communicate, understand signs, solve everyday problems, and build relationships through respectful conversation. Every chapter's real vocabulary and sentences become useful in the immediate situation. The player should remember not only what a Thai word means, but when, how, and with whom to use it.

The upgrade has four non-negotiable goals:

1. **Preserve the working learning foundation.** Keep Flutter, Dart, Riverpod, Drift, the existing four-node chapter map, the SM-2-style review service, script practice, TTS, audio cache, billing, backup, and language options. Improve them incrementally rather than replacing the application.
2. **Make story content real and data-driven.** Add recurring NPCs, multi-turn scenes, meaningful dialogue choices, chapter-specific objectives, regional map acts, and persistent story progress.
3. **Separate the learning data correctly.** Words and sentences are different content entities. They require separate persistence, retrieval, SRS state, analytics, and gameplay question types.
4. **Make Thai pedagogy visible in play.** Use tone contrasts, vowel/consonant decoding, sentence context, appropriate polite particles and register, listening, and gradual reduction of phonetic support.

The narrative is a motivating progression system. It must never reward a learner for guessing a wrong Thai form, punish them for using an alternative polite form that is acceptable, or make the story impossible to complete because a tone is difficult.

### 1.1 Product promise

> Learn Thai by helping Kamzík make his way through real situations in Thailand. Read signs, order food, find a place to stay, ask for help, travel, and speak to people. Every successful conversation is a language skill you can use outside the game.

### 1.2 Target learner

The existing app supports Czech, Slovak, English, and Thai UI/content fields. The story upgrade must preserve all four. Czech and Slovak are first-class learner languages, not aliases; their phonetic aids (`czph`, `skph`) must remain independent fields.

The default story experience assumes a beginner-to-intermediate learner who may initially rely on phonetic transcription. It should progressively encourage Thai-script reading without abruptly removing help.

### 1.3 Product principles

| Principle | Required behavior |
|---|---|
| Learning before spectacle | Every story choice or minigame has a named language objective. |
| Context before memorisation | A word appears in a situation, sentence, sign, menu, or conversation. |
| Fair challenge | Errors produce clear explanations and another opportunity, not a dead end. |
| Respectful Thai | NPC speech reflects role, relationship, and situation without caricature. |
| Persistent consequences | Story flags, affinity, chapter state, and journal artifacts survive app restarts. |
| Offline-first | All core story and learning data is bundled or local; internet is not required for a chapter. |
| SRS remains authoritative | Narrative progress cannot silently overwrite word or sentence scheduling. |
| Accessibility and choice | Phonetics, text size, audio replay, reduced motion, and contrast remain usable. |

---

## 2. Verified repository baseline

The archive was inspected at source level. These are facts about the supplied snapshot, not assumptions about a later working tree.

### 2.1 Technology and architecture

| Area | Verified baseline |
|---|---|
| Framework | Flutter / Dart; `pubspec.yaml` requires Dart `>=3.4.3 <5.0.0`. |
| Platforms | Android, iOS, Web, macOS, Windows, and Linux project scaffolding is present. |
| Package | `thajcina`; app title is `Thai Vocab Pro`. |
| State | `flutter_riverpod` 3.x and Riverpod `Notifier` / `AsyncValue` patterns. |
| Persistence | Drift + SQLite (`sqlite3`, `sqlite3_flutter_libs`); `AppDatabase.schemaVersion == 5`. |
| Current database tables | `Chapters`, `Words`, `CardProgress`, `ScriptProgress`. |
| Review | `SrsService` is the service used by lesson/study flows. It implements an SM-2-style schedule with ratings 0, 2, 3, and 4. |
| Separate scheduler | `Sm2Scheduler` is a second implementation; it is not the scheduler used by the main gameplay paths found in the archive. Avoid maintaining two competing scheduling authorities. |
| State / content | `VocabRepository` imports `assets/chapters/chapter_XX.json`; `main.dart` uses `kCurrentContentVersion == "1.0.3"` in `SharedPreferences` to decide when to re-import. |
| UI languages | Czech (`cz`), Slovak (`sk`), English (`en`), and Thai (`th`) through `AppTexts` and `languageProvider`. |
| Audio | `flutter_tts`, `just_audio`, audio playback/cache services, and sound effects are present. |
| Monetisation | `ChapterAccessService` has Free/Core/Premium tiers and `BillingService` exists. Story must respect these existing entitlements rather than hardcoding a replacement paywall. |
| Mascot | `KamzikMascotWidget`; `MascotState { idle, jumping, bow, celebration, mistake }`; assets `idle.png`, `blink.png`, `bow.png`, `rare.png`. |
| Existing map | `AdventureMapTabWidget` lists chapters and four stepping stones per chapter. Completion keys are stored in SharedPreferences as `chapter_<id>_node_<index>`. |

### 2.2 Existing database schema

The v5 Drift schema contains:

- `Chapters`: integer `id`, `name`, `orderIndex`.
- `Words`: integer `id`, `chapterId`, `cz`, `sk`, `th`, `czph`, `skph`, nullable `syllablesJson`, and `en`.
- `CardProgress`: `wordId` primary key, `easeFactor`, `interval`, `repetitions`, `nextReviewDate`, `isHidden`, nullable `lastRating`, `isSynced`.
- `ScriptProgress`: `charId` primary key and separate reading/writing ease, interval, repetition, and next-review fields.

There are no `Sentences`, `SentenceProgress`, `StoryProgress`, `NpcAffinity`, or journal tables in v5.

### 2.3 Existing lesson loop

`HomeScreen` has three primary tabs:

1. Adventure map (`AdventureMapTabWidget`)
2. Alphabet studio (`AlphabetStudioTabWidget`)
3. Flashcards / SRS review

Each chapter map card displays four stepping stones. The lesson view model currently assigns:

| Node | Existing primary game type |
|---|---|
| 0 | Match pairs + `StoryEncounterGame` |
| 1 | Syllable Lego |
| 2 | Character tracing |
| 3 | Listening |

Unseen records are prepended as `WordIntroCard` items. `GameLessonScreen` has a widget-dispatch branch for `GameType.sentenceBank`, but the view model does not enqueue that type.

### 2.4 Actual bundled chapter corpus

The app imports 80 `assets/chapters/chapter_01.json` through `chapter_80.json` files. The verified corpus contains **1,552 vocabulary records and 450 sentence records** (2,002 content records total before the current importer merges the types).

- Chapters 1–10: 20 vocabulary records and 10 sentences per chapter.
- Chapters 11–80: generally 12–20 vocabulary records and 5 sentences per chapter, with some smaller chapters.
- Chapter 23 currently has only two vocabulary records.
- The topic order used by the live JSON files is the 80-chapter sequence detailed in `STORY_CURRICULUM_DESIGN.md`.

### 2.5 Canonical curriculum decision

The archive also contains `assets/curriculum.json`, metadata version 5.0, describing eight 10-chapter blocks, 72 vocabulary chapters, and eight practice chapters. This conflicts with the 80 live `chapter_XX.json` files: **79 of 80 chapter titles differ by ID**, and practice chapters in that metadata occupy IDs that are vocabulary chapters in the live JSON. `assets/curriculum.json` is not listed in `pubspec.yaml` and is not loaded by the app in the inspected code.

**Decision for this upgrade:** treat `assets/chapters/chapter_XX.json` as the canonical playable curriculum because that is the data actually imported by the current application. Do not merge the version-5 `curriculum.json` into the live lesson sequence or assign practice chapter IDs from it. In the first data-governance task, either archive the stale file or reconcile it against the live chapter corpus and explicitly declare the new canonical owner. Do not silently repurpose the 80 chapter IDs.

---

## 3. Defect audit and required remediation

The initial audit is directionally useful, but several statements need correction based on the actual archive.

| # | Finding | Source-level evidence | Required remediation |
|---:|---|---|---|
| 1 | `StoryEncounterGame` is a fake story encounter | It receives a single `Word`, plays TTS, shows the mascot, and presents translation choices. No NPC identity, scene, turn sequence, dialogue state, or story consequence exists. | Replace its responsibility with a reusable multi-turn dialogue encounter backed by story JSON. Retain the old quiz as a fallback exercise only until the new encounter is proven. |
| 2 | Sentences have no distinct data model | **Correction:** the importer reads `sentences`, concatenates them to `words`, and inserts both into `Words`. Sentences are therefore not dropped; they are incorrectly represented as words. | Create `Sentences` and `SentenceProgress`. Migrate the sentence-like legacy `Words` rows safely, preserve progress, then make every word-only query exclude sentences by construction. |
| 3 | Sentence word-bank game is dead code | `GameType.sentenceBank` and its widget-dispatch branch exist; `GameLessonViewModel.initialize()` never queues it. | Queue `SentenceQuestion` items from the chapter's actual sentence set. Rewrite the widget to use sentence tokens/segments, not a `Word` or Thai whitespace split. |
| 4 | Repeated placeholder sentence data | Chapters 11, 12, and 17–21 repeat the generic examples such as `คำนี้แปลว่าอะไรครับ` rather than illustrating their specific learning targets. | Write reviewed, chapter-specific sentences that demonstrably use the chapter's vocabulary or grammar target. Preserve IDs only if their source identity remains valid; otherwise version the content and update references. |
| 5 | Thai/data defects | Chapter 30 has `ห้องน่งั ลน่` where `ห้องนั่งเล่น` is intended. Chapter 23 has two vocabulary entries. English labels include Ch 15/16 “Additional names”, Ch 18 “Proverbs”, Ch 21 “Words with”, Ch 70 “Rates, scales”, and Ch 77 “world parties”. | Correct content with a data QA manifest and bilingual review. Do not pad Chapter 23 with arbitrary words. Give it a purpose-built vowel curriculum with enough examples for all four nodes. |
| 6 | Widgets are split and some learning widgets are detached | Widgets live under both `lib/ui/widgets/` and `lib/widgets/`; two flashcard implementations exist. Tone and syllable tools are present but are not integrated into the adventure/story sequence. | Do not mass-move code in the first release. Establish a feature ownership map, select one flashcard implementation, wrap reusable components behind domain-neutral interfaces, and integrate the tone tools one at a time with tests. |
| 7 | Dead language-helper branches | Several `AppTexts` methods test `lang == 'th'` twice in the same ternary chain, making the intended English branch unreachable. | Replace repeated nested ternaries with one explicit locale switch/helper and add coverage for `th`, `en`, `sk`, `cz`, and unknown locale fallback. |
| 8 | Visual/theme defects | `VictorySummaryWidget` hardcodes `Colors.white` for cards. `WorldSceneryPainter` selects one of five pastel gradients via `chapterId % 5`, unrelated to story regions. | Use `Theme.of(context).colorScheme.surface` / semantic theme tokens. Supply a biome palette to the painter from act metadata rather than calculating it from chapter ID. |
| 9 | Lesson partitioning does not partition the chapter | `batchSize = ceil(length / 4).clamp(3,4)` caps the batch at four. With 20 words it exposes at most 16 unique positions across four nodes; with the current merged 25–30 records it also omits most records. For a two-word chapter, modulo indexing causes the same two words to recur in every node. | Implement deterministic, balanced four-way partitions of vocabulary records only. Sentence records get their own selection strategy. Add edge-case tests for lengths 0, 1, 2, 3, 4, 5, 17, 20, 25, and 30. |
| 10 | Sentence word-bank tokenisation is not Thai-safe | The existing widget treats a no-space Thai sentence as one whole token when no parsed syllables are present. Thai orthography does not use spaces between every lexical word. | Add explicit reviewed `segments` / `tokens` to sentence data. Never infer lexical token boundaries from `String.split(' ')` for Thai. |
| 11 | Script progress is effectively inert | `ScriptProgress` is seeded for consonants/vowels and backed up, but application code does not read or update its reading/writing review state. `getUnlockedStageForChapter` is chapter-number logic, not evidence of mastery. | Implement reading and writing assessment events, a mastery threshold, query APIs, and a phonetic-weaning policy. Keep user override available. |
| 12 | Memory Echoes cannot identify leeches robustly yet | `CardProgress` has no lapse count or last-reviewed timestamp. Current `SmartQueueService` manages an in-session queue but does not spawn story map encounters. | Add persisted lapse metadata (or review history), query due/leech candidates, and build Memory Echoes as optional story wrappers around existing SRS cards. |
| 13 | Backup needs a schema and settings repair before story state | `CloudBackupService` only stores card/script progress, streak, and a subset of settings. It does not back up story/affinity/journal data. It reads SharedPreferences names that do not match the current settings provider's keys and treats completed nodes as a string rather than the provider's string list. | Version the backup format, use one shared settings-key contract, back up new tables and flags, and write migration tests from old backup schema v1. |
| 14 | Two SRS implementations exist | Main app paths use `SrsService`; `Sm2Scheduler` contains a second SM-2 implementation and a different rating model. | Keep `SrsService` as the sole live scheduler unless an intentional scheduling redesign is approved. Mark the duplicate implementation deprecated or add an explicit adapter and test before any future reuse. |
| 15 | Content versioning is too coarse for schema/content reconciliation | `main.dart` uses a single SharedPreferences content version to invoke the asset import. It does not itself provide a safe migration for reclassifying records. | Separate DB schema migrations from content-pack migrations. Add a content manifest with `schemaVersion`, `contentVersion`, and stable source IDs. |

### 3.1 Important content QA finding: private-use glyphs

A corpus scan found 27 vocabulary-field occurrences containing private-use characters from the U+F706, U+F708, and U+F709 range. They appear in multiple chapters (including 19, 26–27, 31–32, 35–36, 39, 45, 48–49, 54, 63, 66, 68–69, 72, and 77). These are not standard Thai Unicode characters and may be remnants of font/PDF glyph extraction. Some appear to correspond to Thai marks such as mai tho, mai chattawa, or thanthakhat, but every replacement must be checked against the intended lexical item by a qualified Thai reviewer. Never run a blind global replacement without a before/after QA report.

### 3.2 Test/verification constraint

The uploaded archive contains a broad Flutter test tree, including service, widget, repository, SRS, backup, and map tests. The Flutter SDK executable was not available in the inspection environment, so no `flutter test` or `flutter analyze` run is claimed here. The implementation backlog requires the coding agent's environment to run and report these commands.

---

## 4. Learning and story architecture

### 4.1 Three coordinated progression systems

The target application has three parallel progression tracks. They can influence presentation and quest availability, but they must not share the same state fields.

| Track | What it measures | Source of truth | What it unlocks |
|---|---|---|---|
| Language mastery | Word, sentence, script-reading, script-writing, tone/listening recall | `CardProgress`, `SentenceProgress`, `ScriptProgress` and existing SRS service | Exercise difficulty, phonetic support, Memory Echoes |
| Story progression | Chapter nodes, scene completion, narrative flags, chapter/act milestones | `StoryProgress` | Scenes, locations, journal pages, act transitions |
| NPC rapport | Trust/rapport from respectful choices and optional side interactions | `NpcAffinity` | Alternate greetings, personal memories, optional side quests, cosmetic journal notes |

Do not equate story completion with language mastery. A learner can pass the story node after completing its required learning evidence; a single incorrect dialogue choice must not destroy affinity or reset SRS intervals.

### 4.2 Core learning loop

1. The map shows the next available chapter node and, when appropriate, a Memory Echo from an earlier chapter.
2. The player sees a short scene hook that establishes who is speaking, where they are, and what must be achieved.
3. New vocabulary is introduced in context with Thai script, audio, learner-language meaning, and optional phonetics.
4. The node uses one primary retrieval skill: recognition, decoding, writing/construction, or listening/conversation.
5. Feedback explains the linguistic reason for an answer, especially when a distractor is a tone, vowel, classifier, pronoun, or register trap.
6. The SRS layer records only a valid review event. Story state records the scene/node result separately.
7. The chapter's final node creates a small narrative resolution and grants a journal artifact.
8. Returning to the map reveals the next scene, visible act progression, and any due Memory Echoes.

### 4.3 The four-node contract

Every playable chapter has the same four-node contract. The narrative situation is chapter-specific; the pedagogical purpose is consistent.

| Node | Narrative purpose | Required learning activity | Completion evidence |
|---|---|---|---|
| 0 — Meet & Discover | NPC introduces a real need and the chapter objective. | New-word reveal, audio, match/recognition, first-use phrase. | Learner can recognise the chapter's assigned vocabulary batch. |
| 1 — Decode the World | The player interprets signs, labels, maps, notes, menus, or objects. | Syllable Lego, `SyllableXRayWidget`, relevant consonant/vowel/tone drills. | Learner decodes assigned Thai forms or completes the accessible equivalent. |
| 2 — Make It Yours | The player writes, orders, or builds a message needed by the NPC. | Character tracing where suitable; sentence construction using the chapter's real `Sentences` data. | Learner constructs or recognises a complete contextual sentence. |
| 3 — Speak & Resolve | A multi-turn dialogue resolves the immediate story problem. | Listening, dialogue choices, tone traps, polite-particle/register choice, replay. | Learner completes the conversation objective and receives a chapter/scene outcome. |

**Partitioning rule:** vocabulary is partitioned deterministically into four balanced, non-overlapping batches, one per node. Sentences are stored and scheduled separately and can be selected in Nodes 2–3. Each node can also include a small number of earlier due review items. The partition function must never use modulo wraparound to fill a node, and must never count sentences as words.

### 4.4 How the existing 80-chapter order becomes a story

The story follows the real topic order in the imported chapter JSON files, not the conflicting `curriculum.json` metadata:

1. Chapters 1–10: first arrival and everyday survival.
2. Chapters 11–26: language foundations, grammar, script, calendar, and kinship.
3. Chapters 27–38: finding and settling into a Chiang Mai home; community hobbies.
4. Chapters 39–48: weather, clothing, food, markets, entertainment, and city life.
5. Chapters 49–60: a southern journey, transport, a health incident, and navigating care.
6. Chapters 61–64: wildlife, environment, and meeting people with different occupations.
7. Chapters 65–74: school, work, post, bank, authorities, measurement, cars, and motorbikes.
8. Chapters 75–80: geography, provinces, national holidays, religion, and the final journey.

Detailed act, chapter, and NPC assignments are in `STORY_CURRICULUM_DESIGN.md`.

---

## 5. UX specification

### 5.1 StoryEncounterGame 2.0

`StoryEncounterGame` becomes a scene runner, not a word quiz with a mascot. Implement the runtime as a widget backed by an explicit view model/service. Keep content declarative.

**Required screen composition**

1. **Scene header:** act/chapter label, location, scene objective, optional chapter progress.
2. **Visual stage:** one background illustration or lightweight regional scene; NPC portrait/sprite; Kamzík state/emote. Do not depend on network imagery.
3. **Dialogue area:** speaker name, role, Thai line, optional phonetic line, learner-language translation toggle, TTS replay/slow replay.
4. **Interaction area:** tap-to-continue, selectable response, ordering task, listening response, tone contrast, or polite-particle selection.
5. **Feedback rail:** answer result, natural-language explanation, replay/slow audio, optional phonetic hint, and next action.
6. **Story result:** scene flag(s), small NPC rapport change if applicable, and optional journal update.

**Interaction states**

`loading -> sceneIntro -> npcLine -> learnerPrompt -> answerFeedback -> npcReaction -> nextLine -> sceneResolution -> completed`.

A scene may skip `learnerPrompt` for exposition, but not skip required content validation. The view model must tolerate pause/resume, app backgrounding, route disposal, and a restored session.

**Dialogue line model**

Each line must declare `speakerId`, `thai`, `cz`, `sk`, `en`, optional `czph`/`skph`, optional audio key, line intent, and any learning target IDs. The runtime must not infer which NPC is speaking from the previous turn.

**Question types**

- `recognizeMeaning`: select the intended meaning.
- `hearAndSelect`: listen to Thai and select the matching Thai form/meaning.
- `toneContrast`: select the correct item in a specific context; explain both meanings.
- `buildSentence`: order reviewed sentence segments.
- `choosePoliteness`: choose a suitable particle/register for the speaker and context.
- `replyInContext`: choose a context-appropriate response.
- `freeListenRepeat`: optional speech assessment only if the existing assessment service gives reliable, explainable results; otherwise do not gate progress on speech recognition.

**Choice consequences**

Choices may change dialogue wording, flags, optional rapport, or which explanation appears. The main learning route must converge so a learner cannot permanently miss a required word or story chapter because they selected an incorrect answer.

**Error handling**

A wrong answer should produce:
- the correct Thai form,
- a literal or natural meaning in the chosen learner language,
- the specific sound/script/register reason,
- one retry or an assisted answer,
- no loss of previously earned NPC affinity.

The encounter must not pretend a wrong tone is a harmless synonym. It should show how the intended word differs from the distractor in meaning and sound.

### 5.2 Adventure map and regional biomes

Replace the current 80 visually identical chapter panels with an act-based map while retaining a way to open all existing chapter IDs.

**Map hierarchy**

- World route: 8 act regions.
- Act view: regional illustration, short story summary, act objective, current NPCs, chapter nodes.
- Chapter card: chapter name, current story beat, four nodes, completion summary, language mastery summary.
- Node detail: objective, estimated activity type, required review content, and whether the node is available.

**Biome palette tokens**

Use act metadata tokens (`river_city`, `northern_learning_house`, `chiang_mai_home`, `market_festival`, `southern_coast`, `wildlife_reserve`, `road_and_institutions`, `thai_atlas`). The painter receives its palette, weather/time state, and theme brightness as explicit inputs. It must not calculate a biome from `chapterId % 5`.

**Map state**

- Current act and chapter are prominent.
- Completed nodes are visually distinct from merely available nodes.
- Locked nodes explain the missing prerequisite; they are not silently tappable.
- A resume action opens the last incomplete story node.
- Memory Echoes appear as optional, clearly identified revisits and do not obscure the next story node.
- All chapter IDs remain stable so existing word progress and purchase entitlement mappings are not broken.

### 5.3 NPC Affinity

Affinity represents rapport and familiarity, not romance and not the learner's worth. It should be a small, explainable reward loop.

**Suggested scale**

| Score | Label | Presentation |
|---:|---|---|
| 0–19 | New acquaintance | NPC uses introductory dialogue. |
| 20–49 | Familiar face | NPC remembers a completed shared task. |
| 50–79 | Trusted friend | Optional side conversation / journal note appears. |
| 80–100 | Close companion | A personal memory scene or cosmetic badge appears. |

Scores are capped at 100 and updates are idempotent per scene/choice event. Only narrative-social choices and optional help tasks award affinity. Wrong language answers do not subtract affinity. A learner can choose a different particle or acceptable response without losing rapport when the answer is linguistically valid.

Do not lock core lessons or essential language explanations behind affinity. NPCs may have different speech styles, but content remains reviewable.

### 5.4 Travel Journal artifacts

The journal turns learning progress into a collectible narrative record.

Possible artifacts:

- greeting card or arrival stamp,
- number/price receipt,
- illustrated map annotation,
- home rental checklist,
- market menu,
- train/airport/port ticket,
- clinic information card,
- animal observation page,
- office form,
- motorbike maintenance checklist,
- province map stamp,
- holiday or temple etiquette note.

Each artifact includes:

- stable `artifactId`, `chapterId`, `actId`, `npcId` if relevant,
- localized title and short narrative description,
- Thai language content tied to the chapter,
- unlock timestamp and viewed state,
- related vocabulary/sentence IDs,
- optional replay audio action.

Artifacts are local-first and backed up. They should be useful revision material rather than decorative-only trophies.

### 5.5 SRS Memory Echoes

An Echo is a short optional encounter with a character/object from an earlier chapter that brings due or difficult content back into context.

**Candidate selection**

- Due vocabulary first, prioritised by lateness and chapter relevance.
- Difficult cards next, based on a persisted lapse count (initial threshold proposal: 4 or more Again ratings; tune only with observed data).
- A small capped set per map visit (for example 1–3 items) to avoid interrupting the story.
- No duplicate item in the current visit/session.
- No Echo for hidden cards or cards excluded by the learner's settings.

**Interaction**

A due card can appear as a character greeting, note, sign, order, or travel memory. The actual SRS answer and rating are passed to the existing `SrsService`. An optional story result may update the journal, but only the review service updates the next due date.

**Important:** `CardProgress` currently has no `lapseCount` or `lastReviewedAt`. Add those fields or a proper review log before calling a card a leech. Do not infer a leech from a single wrong answer.

### 5.6 Progressive script weaning

Phonetic support should decrease only when the learner demonstrates reliable script recognition.

For a target syllable, track the Thai components actually required to decode it: initial consonant (including leading consonant behavior where relevant), vowel pattern/length, final consonant, tone mark, and tone outcome. A syllable can be marked ready for reduced phonetics when each relevant component has sufficient correct reading evidence. Writing mastery can be tracked separately.

Suggested stages:

1. **Full support:** Thai + `czph`/`skph` + meaning + audio.
2. **Prompted recall:** phonetics hidden by default; a reveal control remains.
3. **Thai-first:** Thai + meaning + audio; phonetics appear only on request.
4. **Independent:** Thai-only prompt with translation/audio available after answer.

Do not hide phonetics based solely on chapter number. `ScriptProgress` currently stores separate reading/writing values but the app does not use them in its gameplay path. Implement the update/query pipeline first. Preserve the global user setting as a hard override.

---

## 6. Thai-language correctness and pedagogical rules

### 6.1 Tones are a system, not a decoration

Standard Thai has five contrastive tones. The four written tone marks do not map one-to-one to five spoken tones; the initial consonant class and syllable ending category also affect the result. The game must therefore avoid teaching simplistic rules such as “mai ek always means low tone” or “mai tho always means falling tone” without context.

Use the actual pronunciation of a lexical item as the answer key. If the learner is taught a rule, the exercise must include the relevant consonant class, vowel length, tone mark, and live/dead ending condition. See the official NECTEC Thai language reference and standardisation material in the references section.

### 6.2 Tone-trap examples

The following are useful candidates for contrastive scenes. They must be checked against the app's transcription convention and by a qualified Thai language reviewer before shipping audio/phonetics.

| Thai | Learner pronunciation cue | Meaning | Learning point |
|---|---|---|---|
| ใกล้ | falling tone; often represented `glâi` | near | Contrast with ไกล. |
| ไกล | mid tone; often represented `glai` | far | A tone change alters the meaning. |
| มา | mid tone; `maa` | come | Contrast with ม้า and หมา. |
| ม้า | high tone; `máa` | horse | The tone distinguishes the noun from the verb. |
| หมา | rising tone; `mǎa` | dog | A different consonant-class spelling plus tone rule. |
| ข้าว | falling tone; `khâao` | rice | Contrast in context with other similar-sounding words. |

The game must never generate arbitrary tone distractors by changing a mark mechanically. Distractors must be real, valid Thai words and the explanation must make sense for the actual spoken form.

### 6.3 Polite particles and register

Teach particles as speaker choices that depend on the speaker's style/identity and situation, not the listener's gender. The conventional patterns for the game's NPC voices are:

- `ครับ` (`khráp`) commonly used as a polite particle by male speakers.
- `ค่ะ` (`khâ`, falling) commonly used by female speakers in statements/replies.
- `คะ` (`khá`, high) commonly used by female speakers in many questions and after `นะ` in forms such as `นะคะ`.

This is an introductory convention, not a universal identity rule. Speakers may vary with identity, relationship, and setting. The player must be able to set a preferred voice/speech style or practise multiple speaker profiles. NPC profiles may use a stable voice convention for teaching consistency, with explicit notes that natural Thai varies.

Role-based register should be taught in context: an official, teacher, clinician, shop vendor, friend, and monk do not all speak identically. Avoid caricatured “street Thai” and avoid treating a monk or official as a joke character.

### 6.4 Romanisation policy

The current `czph` and `skph` fields are learner-facing transcription aids. Do not replace them with official RTGS automatically. The UK Government's Romanization of Thai guide notes that RTGS transcription omits tone marks and other pronunciation cues, which makes it unsuitable as a drop-in replacement for a beginner tone-learning aid.

Retain distinct `czph` and `skph` fields. Add a metadata field identifying the scheme/version when new transcriptions are produced. Never copy one language's transcription into the other as a permanent content rule without editorial review.

### 6.5 Sentence construction

Thai sentence segmentation cannot rely on spaces as word separators. The data model must include reviewed `segments` (or a token reference list) for word-bank exercises. Sentence tokens should preserve punctuation and the original sentence string. If a sentence has no reviewed segmentation, the game should choose a different exercise instead of silently tokenising it incorrectly.

---

## 7. Data contracts

The following contracts are normative. Exact Drift declarations may vary in naming style, but their semantics, constraints, uniqueness, and migration guarantees must be preserved.

### 7.1 `story_curriculum.json`

Bundle at `assets/story_curriculum.json` and list it in `pubspec.yaml`.

```json
{
  "schemaVersion": 1,
  "contentVersion": "1.0.0",
  "storyId": "kamziks_thai_odyssey",
  "defaultLocale": "en",
  "supportedLocales": ["cz", "sk", "en", "th"],
  "chapterCount": 80,
  "nodeCountPerChapter": 4,
  "acts": [
    {
      "id": "act_01_first_footsteps",
      "order": 1,
      "title": {"cz": "První kroky", "sk": "Prvé kroky", "en": "First Footsteps", "th": "ก้าวแรก"},
      "chapterIds": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
      "biomeId": "river_city",
      "locationId": "bangkok_riverfront",
      "summary": {"cz": "...", "sk": "...", "en": "...", "th": "..."},
      "objectiveId": "learn_to_handle_first_contacts",
      "npcIds": ["mali", "niran"],
      "chapterMilestoneId": "act_01_stamp"
    }
  ],
  "npcs": [
    {
      "id": "mali",
      "nameTh": "มะลิ",
      "romanizedName": "Mali",
      "displayName": {"cz": "Mali", "sk": "Mali", "en": "Mali", "th": "มะลิ"},
      "role": "homestay_host_and_local_guide",
      "voiceProfile": "female_conventional_polite",
      "defaultRegister": "friendly_polite",
      "personalityTags": ["patient", "observant", "warm"],
      "associatedChapterIds": [1, 5, 9, 27, 28, 30, 34, 44, 46],
      "affinityEnabled": true
    }
  ],
  "biomes": [
    {
      "id": "river_city",
      "paletteToken": "river_city",
      "backgroundAsset": "assets/story/biomes/river_city.webp",
      "ambientAudioKey": "river_city_ambient",
      "weatherVariants": ["clear", "rain"]
    }
  ],
  "scenes": [
    {
      "id": "ch01_node0_arrival_greeting",
      "chapterId": 1,
      "nodeIndex": 0,
      "actId": "act_01_first_footsteps",
      "locationId": "bangkok_riverfront",
      "npcIds": ["mali"],
      "sceneType": "story_hook",
      "objective": {"cz": "...", "sk": "...", "en": "Greet Mali and introduce yourself.", "th": "..."},
      "openingLineIds": ["ch01_l01", "ch01_l02"],
      "questionIds": ["ch01_q01"],
      "completionFlags": ["met_mali"],
      "journalArtifactId": "arrival_greeting_card"
    }
  ],
  "dialogueLines": [
    {
      "id": "ch01_l01",
      "sceneId": "ch01_node0_arrival_greeting",
      "turnIndex": 1,
      "speakerId": "kamzik",
      "thai": "สวัสดีครับ ผมชื่อคามซิกครับ",
      "czph": "sawat-dii khráp, phǒm chʉ̂ʉ Kham-sik khráp",
      "skph": "sawat-dí khráp, phǒm čchʉ̂ Kamsik khráp",
      "cz": "Dobrý den, jmenuji se Kamzík.",
      "sk": "Dobrý deň, volám sa Kamzík.",
      "en": "Hello, my name is Kamzík.",
      "intent": "self_introduction",
      "learningTargetIds": ["w_1_0"],
      "audioKey": null
    }
  ],
  "questions": [
    {
      "id": "ch01_q01",
      "sceneId": "ch01_node0_arrival_greeting",
      "type": "replyInContext",
      "promptLineId": "ch01_l02",
      "targetIds": ["w_1_0"],
      "choiceIds": ["ch01_q01_a", "ch01_q01_b"],
      "correctChoiceId": "ch01_q01_a",
      "explanation": {"cz": "...", "sk": "...", "en": "...", "th": "..."},
      "retryPolicy": "explain_then_retry",
      "affinityEventId": null
    }
  ],
  "choices": [
    {
      "id": "ch01_q01_a",
      "questionId": "ch01_q01",
      "thai": "สวัสดีครับ",
      "czph": "sawat-dii khráp",
      "skph": "sawat-dí khráp",
      "cz": "Dobrý den.",
      "sk": "Dobrý deň.",
      "en": "Hello.",
      "isCorrect": true,
      "storyFlags": [],
      "affinityDelta": 1
    }
  ],
  "journalArtifacts": [
    {
      "id": "arrival_greeting_card",
      "chapterId": 1,
      "actId": "act_01_first_footsteps",
      "title": {"cz": "První pozdrav", "sk": "Prvý pozdrav", "en": "First Greeting", "th": "คำทักทายแรก"},
      "description": {"cz": "...", "sk": "...", "en": "A keepsake from Kamzík's first conversation.", "th": "..."},
      "thaiContent": ["สวัสดี", "ครับ", "ขอบคุณ"],
      "learningTargetIds": ["w_1_0"],
      "artifactType": "conversation_card"
    }
  ]
}
```

**Contract rules**

- IDs are stable, ASCII, namespaced, and never derived from a display string.
- Every scene references a valid chapter, act, NPC, and node index 0–3.
- All localized display fields support `cz`, `sk`, `en`, and `th`; if a translation is not ready, use an explicit fallback policy rather than silently borrowing a wrong language.
- Every learning question references stable `wordId` or `sentenceId` values. Do not use UI strings as identifiers.
- Choice consequences are data, not embedded `if/else` chains in widgets.
- Missing optional content degrades to the existing lesson fallback. Invalid required fields fail validation before release.
- Never let story JSON contain executable Dart or arbitrary code expressions.

### 7.2 Upgraded `chapter_XX.json`

Retain current IDs and fields for compatibility; add schema/version metadata and reviewed sentence segments. Existing `words` remain vocabulary only. Existing `sentences` become independent sentence records.

```json
{
  "schemaVersion": 2,
  "contentVersion": "1.1.0",
  "id": 30,
  "blockId": 3,
  "name": "Obývací pokoj",
  "name_en": "Living room",
  "orderIndex": 29,
  "actId": "act_03_a_home_in_chiang_mai",
  "words": [
    {
      "id": "w_30_0",
      "th": "ห้องนั่งเล่น",
      "cz": "obývací pokoj",
      "sk": "obývačka",
      "en": "living room",
      "czph": "...",
      "skph": "...",
      "syllables": [],
      "tags": ["home", "room"],
      "toneTargets": []
    }
  ],
  "sentences": [
    {
      "id": "s_30_0",
      "th": "ห้องนั่งเล่นอยู่ข้างหน้า",
      "cz": "Obývací pokoj je vpředu.",
      "sk": "Obývačka je vpredu.",
      "en": "The living room is at the front.",
      "czph": "...",
      "skph": "...",
      "segments": [
        {"text": "ห้องนั่งเล่น", "wordId": "w_30_0", "kind": "word"},
        {"text": "อยู่", "wordId": null, "kind": "particle_or_grammar"},
        {"text": "ข้างหน้า", "wordId": null, "kind": "word"}
      ],
      "tags": ["location", "home"],
      "difficulty": 1,
      "reviewable": true
    }
  ]
}
```

**Chapter-data rules**

- `words[].id` and `sentences[].id` must be unique within the content pack and stable across versions.
- `segments` preserve the full original Thai sentence when concatenated in order; punctuation and spaces are explicit where needed.
- `wordId` references an existing vocabulary item where possible. Grammar/function segments may have no direct word reference.
- A sentence with missing translation or no checked segmentation may still be displayed as reading/listening content, but it must not be used by the word-bank game.
- Story-specific dialogue belongs in `story_curriculum.json`, not duplicated into chapter vocabulary.
- Content validators must verify translation fields, stable IDs, valid Thai Unicode, segmentation integrity, and references.

### 7.3 Drift schema v6

Database schema target: **v6**. The new tables required by the story upgrade are `Sentences`, `StoryProgress`, and `NpcAffinity`. Two supporting tables (`SentenceProgress`, `StoryJournalEntries`) and progress metadata columns are strongly recommended because otherwise the requirements cannot be implemented safely.

#### `Sentences`

| Column | Type | Constraints / purpose |
|---|---|---|
| `id` | INTEGER | Primary key, auto-increment. |
| `contentKey` | TEXT | Unique stable key, e.g. `s_30_0`. |
| `chapterId` | INTEGER | FK to `Chapters.id`, indexed. |
| `sourceId` | TEXT | Original asset ID, unique within content pack. |
| `sortIndex` | INTEGER | Deterministic order within chapter. |
| `th`, `cz`, `sk`, `en` | TEXT | Thai source and translations. |
| `czph`, `skph` | TEXT | Optional learner transcription; nullable/empty allowed. |
| `segmentsJson` | TEXT | Reviewed token/segment sequence for sentence tasks. |
| `tagsJson` | TEXT | Compact search/learning tags. |
| `difficulty` | INTEGER | Controlled 1–5 content rating. |
| `reviewable` | BOOLEAN | Whether the item may enter sentence SRS. |

Unique index: `contentKey`; index: `(chapterId, sortIndex)`.

#### `SentenceProgress`

| Column | Type | Constraints / purpose |
|---|---|---|
| `sentenceId` | INTEGER | PK and FK to `Sentences.id`. |
| `easeFactor` | REAL | Default 2.5. |
| `interval` | INTEGER | Default 0 days. |
| `repetitions` | INTEGER | Default 0. |
| `nextReviewDate` | DATETIME | Required. |
| `lastRating` | INTEGER | Nullable; same agreed rating scale as `SrsService`. |
| `lastReviewedAt` | DATETIME | Nullable. |
| `lapseCount` | INTEGER | Default 0. |
| `isHidden` | BOOLEAN | Default false. |

This table uses the same scheduler policy as word SRS, but the content type is sentence-specific. Do not create a separate, subtly different algorithm.

#### `StoryProgress`

Use one row per chapter/node; a unique composite key avoids storing all state in a JSON blob.

| Column | Type | Constraints / purpose |
|---|---|---|
| `chapterId` | INTEGER | FK to `Chapters.id`. |
| `nodeIndex` | INTEGER | CHECK 0–3. |
| `status` | TEXT | `locked`, `available`, `inProgress`, `completed`. |
| `sceneId` | TEXT | Current/last stable scene ID. |
| `dialogueTurnIndex` | INTEGER | Resume position; default 0. |
| `storyFlagsJson` | TEXT | Small, validated scene/chapter flag map. |
| `startedAt` | DATETIME | Nullable. |
| `completedAt` | DATETIME | Nullable. |
| `attemptCount` | INTEGER | Default 0. |
| `xpAwarded` | INTEGER | Default 0; idempotent reward guard. |
| `updatedAt` | DATETIME | Required. |

Primary key: `(chapterId, nodeIndex)`. Index: `(status, chapterId)`.

#### `NpcAffinity`

| Column | Type | Constraints / purpose |
|---|---|---|
| `npcId` | TEXT | Primary key, stable story NPC ID. |
| `score` | INTEGER | 0–100, clamped. |
| `relationshipStage` | TEXT | Derived label; can be recalculated from score. |
| `lastInteractionAt` | DATETIME | Nullable. |
| `unlockedMemoriesJson` | TEXT | Stable IDs only, not duplicated dialogue text. |
| `updatedAt` | DATETIME | Required. |

NPC definitions remain in bundled JSON; the database stores only learner-specific state.

#### `StoryJournalEntries`

| Column | Type | Constraints / purpose |
|---|---|---|
| `artifactId` | TEXT | Primary key, stable artifact ID. |
| `chapterId` | INTEGER | FK to `Chapters.id`. |
| `actId` | TEXT | Story act ID. |
| `unlockedAt` | DATETIME | Required. |
| `viewedAt` | DATETIME | Nullable. |
| `metadataJson` | TEXT | Small references/choice context only. |

Journal text and translations stay in assets; DB stores unlock/view state.

#### Additions to `CardProgress`

Add `lapseCount INTEGER NOT NULL DEFAULT 0` and `lastReviewedAt DATETIME NULL`. These are needed for Echo prioritisation and leech detection. Add an index on `nextReviewDate` if query plans justify it.

### 7.4 Stable content identity

Existing import derives integer IDs for string-based word/sentence source IDs from `chapterId * 1000 + position`. This makes source identity dependent on array order. The new importer must use a stable `sourceId`/`contentKey` field and maintain a content identity map. Preserve existing integer word IDs for existing progress; do not renumber vocabulary rows merely to make the schema cleaner.

---

## 8. Persistence, backup, and compatibility requirements

### 8.1 Database migration

- Raise Drift schema version from 5 to 6.
- Add all new tables and columns in the v5→v6 migration.
- Migration must be transactional and safe if interrupted.
- Do not perform a destructive rewrite inside `MigrationStrategy.onUpgrade` based on unvalidated JSON assumptions.
- Reclassify legacy sentence rows in a separate repository content-migration phase after v6 tables exist and bundled content has passed validation.
- Preserve any legacy progress tied to former sentence rows by migrating it into `SentenceProgress` with a migration marker or documented provenance. Do not silently discard the learner's work.
- Verify counts and references before deleting old pseudo-word rows or their `CardProgress` records.
- Make migration idempotent and include recovery behavior for partial completion.

### 8.2 Content migration

Use separate versions:

- `databaseSchemaVersion`: Drift schema version, currently 5 and moving to 6.
- `contentSchemaVersion`: shape of chapter/story JSON.
- `contentVersion`: actual content bundle release.

Do not rely on the existing `synced_content_version` preference as a database migration mechanism.

### 8.3 Cloud backup

Bump backup JSON to schema version 2. Include:

- word progress,
- sentence progress,
- script progress,
- story chapter/node progress and flags,
- NPC affinity,
- journal artifact unlock/view state,
- streak and current user settings,
- backup timestamp and content/schema versions.

For schema v1 restore, map existing fields, preserve progress, default missing story state to new-game state, and restore SharedPreferences using the actual keys defined by the settings provider. Keep a round-trip test with `completedAdventureNodes` as a list.

### 8.4 Billing and access tiers

- Do not move chapter IDs or rewrite chapter access mappings as part of story implementation.
- A story scene must ask the existing chapter-access service whether its chapter can be opened.
- Journal entries from already unlocked content remain visible after an entitlement change, subject to existing product/legal behavior.
- Avoid placing an essential NPC explanation, required tone rule, or basic safety instruction behind a premium-only route.

---

## 9. Non-functional requirements

| Area | Requirement |
|---|---|
| Offline | Core chapter story, dialogue, sentence segmentation, and NPC assets work offline. TTS uses available local platform voice; audio assets may be cached. |
| Performance | Load only the current act's scene assets and current chapter content. Do not parse all dialogue into widgets on every rebuild. |
| Resilience | Missing optional scene content falls back to existing exercises with a visible diagnostic in debug builds. Invalid required content fails pre-release validation. |
| Accessibility | Large text support, contrast, screen reader labels, replay audio, reduced motion, non-colour-only answer feedback. |
| Dark mode | No hardcoded white surfaces; all map and lesson surfaces use theme tokens. |
| Localization | Czech, Slovak, English, Thai labels/translations for player-facing story UI. Thai dialogue itself must remain canonical. |
| Data quality | Native-reviewed Thai, verified phonetics, valid Unicode, stable IDs, translation completeness, segmentation checks. |
| Analytics | Log only learning/feature events needed to evaluate the design; avoid storing free-form personal dialogue or sensitive data. |
| Testing | Unit tests for content parsing, migrations, partitioning, scheduler invariants, story state, backup, and widget states. |

---

## 10. Release acceptance criteria

The story upgrade is ready for a staged release only when all of the following are true:

1. All 80 chapter JSON files load; chapter order and IDs remain unchanged.
2. Words and sentences are distinct in SQLite and all word-only queries exclude sentences.
3. Existing word SRS progress is preserved across v5→v6.
4. Legacy sentence rows are migrated or explicitly reported, not silently lost.
5. The 450 sentence records are imported as sentences with stable IDs; all sentence-bank-enabled records have reviewed segments.
6. Every chapter's four vocabulary partitions are balanced, deterministic, non-overlapping, and collectively cover all eligible words.
7. Chapter 23 has enough reviewed vowel examples and all four nodes can run without repeating the same two items.
8. The story encounter renders multiple dialogue turns and uses the correct NPC, chapter, translations, audio, and choice feedback.
9. A learner can complete a chapter with a wrong first attempt, assisted retry, app pause/resume, and offline operation.
10. Tone traps use real words with reviewed tone data and meaningful explanations.
11. Polite-particle exercises account for speaker and sentence function (`ครับ`, `ค่ะ`, `คะ`) without forcing the player to adopt an identity.
12. Phonetic weaning reads real script mastery state and never overrides the user's setting.
13. NPC affinity, story flags, journal artifacts, and Memory Echoes persist after process restart.
14. A story choice cannot overwrite SRS intervals or delete progress.
15. Cloud backup schema v2 round-trips all learner progress and restores schema v1 backups.
16. Four UI languages, dark/light themes, and existing Free/Core/Premium behavior pass regression tests.
17. `flutter analyze` and `flutter test` pass in the coding environment; any pre-existing failures are identified and documented before implementation begins.

---

## 11. External Thai-language references

These sources support the linguistic guardrails, not the story plot or repository audit.

1. **NECTEC, Standardization and Implementations of Thai Language** — reference material on consonants, vowels, tone marks, and the five Thai tones. The important implementation lesson is that tone marks do not determine spoken tone by themselves; consonant class and syllable ending also matter.  
   <https://www.nectec.or.th/www.nectec.or.th/it-standards/thaistd.pdf>
2. **Thailand Foundation, “How to use Krub and Kha in the Thai Language”** — explains the common polite-particle patterns and the historical context behind their conventional speaker association. Treat the patterns as useful conventions, not a rigid rule for every individual.  
   <https://thailandfoundation.or.th/how-to-use-krub-and-kha-in-the-thai-language/>
3. **UK Government, Romanization of Thai** — explains the RTGS transcription method and notes that tone marks and several other pronunciation marks are omitted. This is why RTGS should not automatically replace the learner-specific `czph`/`skph` support fields.  
   <https://assets.publishing.service.gov.uk/media/5ab4e60aed915d78b9a459f5/ROMANIZATION_OF_THAI.pdf>
4. **Thai phonology reference** — detailed discussion of the five contrastive tones and live/dead syllable structure.  
   <https://www.thai-language.com/resources/slayden-thai-phonology.pdf>

---

## 12. Decision log

| Decision | Reason |
|---|---|
| Keep Flutter/Dart/Riverpod/Drift | It is a functioning cross-platform application with existing SRS, audio, billing, and tests. A framework rewrite is outside scope. |
| Keep current `chapter_XX.json` order as canonical | It is the content actually imported in the app; the other curriculum file conflicts and is not bundled. |
| Add separate sentence storage | The current importer conflates content types and corrupts learning/reporting semantics. |
| Use one canonical scheduler (`SrsService`) | The live app already uses it; two distinct SM-2 implementations create inconsistent progress. |
| Four nodes remain per chapter | Existing map state and user-facing progression use four nodes; preserve compatibility. |
| Story data remains declarative | Enables content review, localization, testing, and LLM-generated authoring without widget rewrites. |
| NPC rapport never gates core learning | Learning content must remain accessible and errors must be safe to make. |
| Migrate progressively with fallbacks | Avoid risking existing learner progress or billing. |
