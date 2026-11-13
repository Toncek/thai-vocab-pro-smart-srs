# Feature Roadmap

**Purpose:** Separate required corrections from product enhancements discovered during the application audit. This roadmap does not authorize implementation by itself; execution order and acceptance criteria are in `DEVELOPMENT_BACKLOG.md`.

---

## 1. Essential — protect learning integrity and make existing promises real

### E1. Trustworthy script mastery

**What:** Separate reference browsing from reading/writing assessments.  
**Value:** Script mastery currently feeds phonetic support decisions, so false mastery can remove helpful transcription too early.  
**Behavior:** Opening a character detail sheet is informational only. Reading mastery changes only after an explicit reading assessment. Writing mastery changes only after a validated writing attempt. Skip remains possible but is not a pass.  
**Location:** Alphabet Studio and `ScriptMasteryService`.  
**Dependencies:** Agreed assessment contract and reviewed character data.  
**Complexity:** Medium–High.  
**Risk:** Incorrect thresholds could make phonetic support too aggressive.  
**Acceptance:** Browsing/skip leaves SRS unchanged; assessment updates only the correct character and channel; phonetic support reflects verified data.

### E2. Safe sentence migration for existing learners

**What:** Invoke the existing legacy reconciliation as part of a versioned upgrade path.  
**Value:** Prevent old sentence pseudo-words and their SRS rows from remaining in vocabulary/Smart Study after the importer split.  
**Behavior:** Migrate old word-linked sentence progress into sentence progress, verify, then remove only confidently matched legacy records.  
**Location:** Database startup and `VocabRepository`.  
**Dependencies:** Realistic v5 fixture, legacy ID/content map.  
**Complexity:** Medium–High.  
**Risk:** Data loss if unmatched or colliding records are deleted.  
**Acceptance:** Idempotent migration tests preserve every field; uncertain rows remain intact and are reported.

### E3. Story scene completeness

**What:** Make the declared 320-scene structure playable rather than metadata-only.  
**Value:** The product specification promises a story across 8 acts and 80 chapters; the current JSON has only one populated narrative scene.  
**Behavior:** Each node intended as a story encounter has authored dialogue, meaningful question/choice, consequences/flags, and reviewed localized copy. Use an explicit “practice-only” node type for nodes not intended to be narrative.  
**Location:** `assets/story_curriculum.json`, dialogue runner, story design documents.  
**Dependencies:** Approval of story scope and Thai editorial review.  
**Complexity:** Very High; author by act, not in one unreviewed batch.  
**Risk:** LLM-generated Thai may be grammatically or pragmatically wrong.  
**Acceptance:** Validator reports scene coverage by act/node; only reviewed scenes are playable as canonical narrative; no scene silently falls back to a generic quiz while being advertised as a story.

### E4. Sentence SRS scheduling

**What:** Use `SentenceProgress` to determine which sentences are new, due, hidden, or not yet due.  
**Value:** The current sentence scheduler stores progress but node 2 queues all sentences each time.  
**Behavior:** Select sentence exercises from due/new sentence pools, respect `reviewable`, hidden state, and reviewed segments.  
**Location:** `VocabRepository`, `GameLessonViewModel`, `SrsService`.  
**Dependencies:** E2 migration.  
**Complexity:** Medium.  
**Risk:** Overloading learners with sentences or accidentally excluding new content.  
**Acceptance:** Sentence progression is deterministic and covered for new/due/future/hidden cases.

### E5. Recoverable lesson and content states

**What:** No lesson body should remain blank when data is missing or a transition fails.  
**Value:** The video shows a blank body during a lesson.  
**Behavior:** Every state is loading, playable, empty-with-reason, or recoverable-error.  
**Location:** Lesson screen, view model, story runner.  
**Dependencies:** Instrumented reproduction.  
**Complexity:** Medium.  
**Risk:** A generic retry loop could hide a permanent data defect.  
**Acceptance:** Root cause documented; exact screen flow regression-tested.

---

## 2. Recommended — consistency, content quality, and reliability

### R1. Complete dark-theme semantic typography

**What:** Define all Material text roles and semantic foreground colors for light/dark themes.  
**Value:** Tone screen controls and prompts currently render too dark in dark mode.  
**Behavior:** Dropdowns, table content, prompts, labels, disabled states, and helper text all use semantic tokens.  
**Location:** `AppTheme`, tone widgets.  
**Dependencies:** `DESIGN_SYSTEM.md`.  
**Complexity:** Medium.  
**Risk:** Global changes may affect screens not shown in video.  
**Acceptance:** Contrast and golden tests cover all screens using non-overridden text roles.

### R2. Lock feedback scoped to its source

**What:** Explain locked nodes locally and clear feedback on route changes.  
**Value:** A bottom message appears on unrelated screens in the recording.  
**Behavior:** The learner sees the prerequisite and a direct navigation action; no stale SnackBar covers other workflows.  
**Location:** Adventure map / navigation.  
**Complexity:** Low–Medium.  
**Acceptance:** Cross-route test passes.

### R3. Full locale consistency

**What:** Localize Tone Studio and dashboard summary for supported locales.  
**Value:** The app mixes Slovak and English and has a fixed Slovak summary.  
**Behavior:** One selected locale is used consistently for title, tabs, prompts, choices, feedback, and empty/error states.  
**Location:** `AppTexts` / language resource files and affected screens.  
**Complexity:** Medium.  
**Acceptance:** CZ/SK/EN widget tests assert no unintended language mixing.

### R4. Content QA for thin/repeated content

**What:** Expand Chapter 23 with a purpose-built vowel curriculum and replace repeated generic sentences in Chapters 11, 12, 17–21.  
**Value:** Exercises should reinforce the chapter objective rather than repeat the same general phrases.  
**Location:** chapter JSON and content proposals.  
**Dependencies:** Thai editorial review, stable ID policy.  
**Complexity:** Medium–High.  
**Risk:** Incorrect example translations, segmentation, or reused IDs.  
**Acceptance:** Each new sentence is context-relevant, reviewed, segmented, and localized.

### R5. PUA glyph inventory and font validation

**What:** Review the remaining `U+F706`, `U+F708`, `U+F709` occurrences.  
**Value:** Font-specific private-use glyphs may render inconsistently.  
**Behavior:** Each occurrence gets a verified semantic replacement or an explicit supported-font requirement.  
**Location:** vocabulary JSON, content validator, Thai typography.  
**Complexity:** Medium.  
**Risk:** Blind replacement could destroy phonetic information.  
**Acceptance:** No undocumented PUA code point remains in learner-facing data.

### R6. Biome art asset resolution

**What:** Supply or formally remove the eight missing biome `backgroundAsset` references.  
**Value:** Story map metadata currently promises art that is not included in the archive.  
**Behavior:** Bundled asset or stable procedural fallback is always available.  
**Location:** `assets/story/biomes`, `story_curriculum.json`, `pubspec.yaml`, painter.  
**Complexity:** Medium–High.  
**Risk:** APK size and licensing.  
**Acceptance:** Asset validator passes and all acts render on a clean install.

### R7. Safe error surfaces and restore reports

**What:** Replace raw error strings and silent restore skips with safe, actionable feedback.  
**Value:** Learners should not see internal exception details or be told a restore succeeded when records were silently omitted.  
**Behavior:** Localized retry/exit, internal diagnostic logs, partial restore counts.  
**Location:** `GameLessonScreen`, `SmartStudyScreen`, `CloudBackupService`.  
**Complexity:** Medium.  
**Acceptance:** Fault-injection tests assert user-facing message and diagnostic report.

### R8. Single reusable flashcard presentation

**What:** Reconcile two separate `FlashcardWidget` implementations without a broad folder rewrite.  
**Value:** Reduce visual/behavior drift.  
**Location:** `lib/ui/widgets/flashcard_widget.dart`, `lib/ui/screens/study_screen.dart`, Smart Study.  
**Complexity:** Medium.  
**Risk:** Breaking flip animation, settings behavior, or SRS review callbacks.  
**Acceptance:** All existing card modes retain current behavior and use shared tested presentation.

---

## 3. Future / optional

### F1. Illustrated vocabulary reference

**What:** Optional offline images for concrete words, displayed in word detail and a searchable illustrated glossary.  
**User problem:** Text-only nouns/actions can be harder to remember without a visual referent.  
**Behavior:** Show an image when present; gracefully fall back to text/audio when absent.  
**Dependencies:** Asset licensing, image style guide, size budget, stable content IDs.  
**Complexity:** High.  
**Risk:** APK growth, inconsistent art, copyright/licensing.  
**Acceptance:** All images have source/licensing metadata, size constraints, and useful alt text.

### F2. Optional speaking/pronunciation practice

**What:** A learner-initiated speaking exercise that uses the existing pronunciation service only after an audit of platform and offline behavior.  
**User problem:** Recognition exercises do not fully train production.  
**Behavior:** User explicitly starts recording, hears the target, records their own voice, and receives cautious feedback. Unavailable microphone/uncertain recognition never penalizes SRS.  
**Dependencies:** Permission UX, privacy policy, service reliability, platform test matrix.  
**Complexity:** High.  
**Risk:** False negative assessments, privacy, platform inconsistency.  
**Acceptance:** Permission denied/offline/noisy input tests and explicit opt-in; no automatic recording.

---

## 4. Roadmap gates

Do not start future features while P1 work remains open. The recommended gates are:

1. **Integrity gate:** migrations and script mastery tests pass.
2. **Story gate:** narrative coverage is validated and reviewed, or the UI clearly labels non-story nodes as practice.
3. **Reliability gate:** no blank lesson state; all failures are recoverable.
4. **UX gate:** dark theme, tabs, notifications, localization, and small-screen layout pass.
5. **Release gate:** clean release APK, full test suite, manual device matrix, backup/restore checks.

---

## 5. Merged OBEC Pedagogical & Mini-Game Enhancements

- **FEAT-001 — OBEC 4-Stage Cognitive Load Sequencing & *Traiyang* Color System:** Group consonants across Stage 1 (Ch 1–5: 9 Mid-Class `ก จ ด ต ฎ ฏ บ ป อ` + *Gor Gai* emoji anchors), Stage 2 (Ch 6–15: 11 High-Class + 24 Low-Class + look-alike pairs), Stage 3 (Ch 16–30: spatial vowel zones, Live/Dead syllables, 4 tone marks `-่ -้ -๊ -๋`), and Stage 4 (Ch 31–80: clusters, irregular finals, *Karant* `์`), keeping all characters browsable in `AlphabetStudioTabWidget`.
- **FEAT-002 — "Syllable Forge: Vowel Compass & *Jaek Look*" (`SyllableLegoGame`):**
  - *Mode A (Spatial Vowel Compass):* Central Consonant Core with directional Left/Top/Bottom/Right slots rendered **only** for components present in the target syllable, tap-to-remove undo, multi-syllable stepper (`1/N`), and 3-step *Sakot Kham* highlight pulse + TTS.
  - *Mode B (Jaek Look Substitution Forge):* Lock a shared rhyme frame (e.g. `-าน`, `-า`) and swap initial consonants (`ก`, `ม`, `น`) to build chapter words.
- **FEAT-003 — Look-Alike Contrast Alerts (`"Pozor na dvojníka!"`):** Surface side-by-side comparison chips on `WordIntroCard` and `AlphabetStudioTabWidget` for `lookAlikeGroup` sets (`['บ','ป','ษ']`, `['ด','ค','ต']`, `['ข','ช','ซ']`, `['พ','ฟ','ผ','ฝ']`, `['ถ','ภ','ฤ']`).
- **FEAT-004 — Progressive Active Recall ("Tap-to-Peek") & Live/Dead Syllable Pills:** Render *Živá slabika (Kham Pen)* / *Mŕtva slabika (Kham Taai)* pills in `SyllableXrayWidget` and collapse `skph`/`czph` behind a `"💡 Ukázať prepis"` peek button on Stage 3+ (Ch 16–80) quiz prompts.
- **FEAT-005 — Integrated Tone Studio Sub-Tab:** Expose `ToneStudioScreen` (`ToneRuleMatrixWidget`, `ToneRuleCalculatorInteractiveWidget`, `ToneDiscriminationGameWidget`) as a `"Tóny & Pravidlá"` sub-tab inside `AlphabetStudioTabWidget`.
- **FEAT-006 — Narrative & Companion Sheet Wiring:** Link `TravelJournalSheet`, `NpcRapportSheet`, and `MemoryEchoSheet` from the `AdventureMapTabWidget` header and trigger `MultiTurnDialogueRunner` on conversation/boss nodes when story data exists.
