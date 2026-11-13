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

# FEATURE_ROADMAP.md — Product & Pedagogical Feature Roadmap

## 1. Essential Features (Must-Have for Core Literacy & Retention)

### FEAT-001 — OBEC 4-Stage Cognitive Load Sequencing & Traiyang Color System
- **What It Does**: Structures the 44 Thai consonants, 32 vowels, and tone marks into 4 progressive cognitive stages across Chapters 1–80, paired with persistent *Traiyang* tone-class color badges (Mid = Emerald, High = Cerulean, Low = Deep Amber) and *Gor Gai* semantic anchor emojis (`ก ไก่ 🐔`).
- **Why It Is Valuable / User Problem Solved**: Complete beginners abandon Thai apps when all 44 consonants and complex tone rules are dumped on them at once. Grouping characters by *Traiyang* class from Day 1 builds effortless muscle memory for tone calculation later.
- **Behavioral Specification**:
  - **Stage 1 (Chapters 1–5)**: Unlocks the 9 Mid-Class consonants (`ก จ ด ต ฎ ฏ บ ป อ`) with flat, predictable tones and *Gor Gai* anchors.
  - **Stage 2 (Chapters 6–15)**: Introduces 11 High-Class (naturally rising tone) and 24 Low-Class consonants alongside Look-Alike discrimination pairs.
  - **Stage 3 (Chapters 16–30)**: Introduces spatial vowel zones, Live Syllables (*Kham Pen*) vs. Dead Syllables (*Kham Taai*), and the 4 tone marks (`-่ -้ -๊ -๋`).
  - **Stage 4 (Chapters 31–80)**: Introduces consonant clusters, irregular final consonants, and the silent *Karant* mark (`์`).
- **Where It Belongs**: `lib/data/models/script_element.dart`, `lib/services/script_curriculum_service.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/widgets/games/word_intro_card.dart`.
- **Dependencies**: `M00` and `M02` (Design System tokens).
- **Complexity**: Medium.
- **Potential Risks**: Over-restricting users who want to browse ahead; mitigate by keeping all characters inspectable in `AlphabetStudioTabWidget` while highlighting the current stage on the Adventure Map.
- **Acceptance Criteria**:
  1. Every consonant in `ScriptCurriculumService` exposes `toneClass` (`mid`/`high`/`low`), `anchorWordTh`, `anchorEmoji`, `lookAlikeGroup`, and localized `traiyangMnemonicHint`.
  2. `getUnlockedStageForChapter(chapterId, completedNodes)` accurately returns Stage 1..4.
  3. Mid, High, and Low class badges render with WCAG AA compliant colors on `WordIntroCard`, `SyllableXrayWidget`, and `AlphabetStudioTabWidget`.

---

### FEAT-002 — "Syllable Forge: Vowel Compass & Jaek Look" Spatial Mini-Game
- **What It Does**: Upgrades `SyllableLegoGame` into a two-mode spatial literacy game teaching *Jaek Look Sakot Kham* (how vowels wrap around a central consonant in Left, Top, Bottom, and Right zones, and how swapping initial consonants changes meaning).
- **Why It Is Valuable / User Problem Solved**: In Thai, vowels written to the *left* of a consonant (`เ-`, `แ-`, `ไ-`, `ใ-`, `โ-`) are still pronounced *after* the consonant. Linear left-to-right slots teach the wrong mental model.
- **Behavioral Specification**:
  - **Mode A (Spatial Vowel Compass)**: Renders a central Consonant Core slot surrounded by directional Left, Top, Bottom, and Right slots (displaying *only* the slots present in the target syllable). Upon completion, runs a 3-step *Sakot Kham* highlight pulse: (1) Central Initial Consonant pulses first, (2) Vowel + Final Consonant pulse second, (3) Tone mark pulses third while `ttsServiceProvider` speaks the syllable.
  - **Mode B (Jaek Look Substitution Forge)**: Locks a shared vowel + final consonant frame (e.g., `-าน` or `-า`) and asks the learner to slot in different initial consonants (`ก`, `ม`, `น`) to forge target words from the chapter.
- **Where It Belongs**: `lib/ui/widgets/games/syllable_lego_game.dart`, `lib/data/models/syllable_breakdown.dart`.
- **Dependencies**: `BUG-006` fix, `FEAT-001`.
- **Complexity**: Medium-High.
- **Acceptance Criteria**:
  1. Only non-empty slots for the target `SyllableBreakdown` are rendered around the central consonant slot.
  2. Tapping a filled slot removes the tile back to the bank.
  3. Completing the syllable triggers the 3-step *Sakot Kham* highlight animation and TTS audio playback.

---

### FEAT-003 — Look-Alike Character Contrast Alerts & Discrimination Drills
- **What It Does**: Displays a side-by-side `"Pozor na dvojníka!"` (Look-Alike Alert) comparison box on `WordIntroCard` and `AlphabetStudioTabWidget` for visually similar characters (`['บ', 'ป', 'ษ']`, `['ด', 'ค', 'ต']`, `['ข', 'ช', 'ซ']`, `['พ', 'ฟ', 'ผ', 'ฝ']`, `['ถ', 'ภ', 'ฤ']`), and injects look-alike distractors into review quizzes.
- **Why It Is Valuable / User Problem Solved**: Learners constantly confuse `บ` (short tail) with `ป` (tall tail) or `ด` (inward loop) with `ค` (outward loop). Explicit side-by-side visual contrast accelerates visual discrimination.
- **Where It Belongs**: `lib/services/script_curriculum_service.dart`, `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/screens/tabs/alphabet_studio_tab.dart`.
- **Dependencies**: `FEAT-001`.
- **Complexity**: Low-Medium.
- **Acceptance Criteria**:
  1. `ScriptCurriculumService.getConfusablePairsForPractice()` returns the look-alike group for any target character.
  2. `AlphabetStudioTabWidget` detail sheet and `WordIntroCard` display side-by-side comparison chips when `lookAlikeGroup` is non-empty.

---

## 2. Recommended Features (High-Impact Engagement & Mastery)

### FEAT-004 — Progressive Active Recall ("Tap-to-Peek" Phonetic Crutch) + Live/Dead Syllable X-Ray Badges
- **What It Does**: Adds Live Syllable (*Živá slabika – Kham Pen*) vs. Dead Syllable (*Mŕtva slabika – Kham Taai*) badges to `SyllableXrayWidget`, and transitions quiz screens (`StoryEncounterGame`, `FlashcardWidget`) in Stage 3+ (Chapters 16–80) to hide `skph`/`czph` behind a compact `"💡 Ukázať nápovedu"` peek button.
- **Why It Is Valuable / User Problem Solved**: Permanent phonetics in intermediate chapters cause learners to read only the Latin letters and ignore the Thai script ("external notebook syndrome").
- **Where It Belongs**: `lib/data/models/syllable_breakdown.dart`, `lib/ui/widgets/syllable_xray_widget.dart`, `lib/ui/widgets/flashcard_widget.dart`, `lib/ui/widgets/games/story_encounter_game.dart`.
- **Dependencies**: `BUG-005`, `FEAT-001`.
- **Complexity**: Low-Medium.
- **Acceptance Criteria**:
  1. `SyllableBreakdown.isLiveSyllable` accurately classifies *Kham Pen* vs. *Kham Taai* syllables and renders a localized badge + tooltip in `SyllableXrayWidget`.
  2. In Chapters 16–80 (or when user toggles active recall), quiz prompts provide a one-tap `"💡 Ukázať nápovedu"` button to reveal `skph`/`czph` on demand.

---

### FEAT-005 — Integrated Tone Studio & Interactive Tone Calculator Access
- **What It Does**: Connects the existing `ToneStudioScreen` (`lib/ui/screens/tone_studio_screen.dart`), `ToneRuleMatrixWidget` (`lib/widgets/tone_rule_matrix_widget.dart`), `ToneRuleCalculatorInteractiveWidget` (`lib/widgets/tone_rule_calculator_interactive_widget.dart`), and `ToneDiscriminationGameWidget` (`lib/widgets/tone_discrimination_game_widget.dart`) directly into Tab 2 (`AlphabetStudioTabWidget`) as a sub-tab (`"Tóny & Pravidlá"`) and into Stage 3 Adventure Map nodes.
- **Why It Is Valuable / User Problem Solved**: These rich tone widgets are already implemented and tested in `test/widgets/tone_*_test.dart`, but users lack a prominent entry point from the main navigation bar.
- **Where It Belongs**: `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/screens/tone_studio_screen.dart`.
- **Dependencies**: `M01` (Widget consolidation).
- **Complexity**: Low.
- **Acceptance Criteria**:
  1. `AlphabetStudioTabWidget` includes a `"Tóny & Pravidlá"` sub-tab launching `ToneStudioScreen` / interactive tone calculator.

---

## 3. Future / Optional Features (Narrative Depth & Advanced Practice)

### FEAT-006 — Multi-Turn NPC Dialogue Encounters, Travel Journal & Memory Echoes Wiring
- **What It Does**: Integrates the existing narrative modules—`MultiTurnDialogueRunner` (`lib/ui/widgets/games/multi_turn_dialogue_runner.dart`), `NpcRapportSheet` (`lib/ui/widgets/npc_rapport_sheet.dart`), `TravelJournalSheet` (`lib/ui/widgets/travel_journal_sheet.dart`), and `MemoryEchoSheet` (`lib/ui/widgets/memory_echo_sheet.dart`)—into Stone 3 ("Rozhovor") and every 10th Boss Chapter node on the Adventure Map.
- **Why It Is Valuable / User Problem Solved**: Turns every 10th review chapter into a memorable conversational boss encounter with recurring Thai NPCs (`assets/story_curriculum.json`).
- **Where It Belongs**: `lib/ui/screens/tabs/adventure_map_tab.dart`, `lib/ui/screens/game_lesson_screen.dart`, `lib/services/story_service.dart`.
- **Dependencies**: `M03`, `M04`.
- **Complexity**: Medium.
- **Acceptance Criteria**:
  1. Tapping Stone 3 or a 10th-chapter Boss Node launches a multi-turn NPC dialogue step using `story_curriculum.json` and updates `TravelJournalSheet` / `NpcRapportSheet` accessible from the Adventure Map header.
