# MASTER_APP_SPECIFICATION.md — Thajčina Product & Functional Specification

> **Document Version:** 2.0  
> **Status:** Active (Canonical Product & Functional Spec)  
> **Owner:** Product & Architecture Leads  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`)  
> **Related Docs:** [STORY_CURRICULUM_DESIGN.md](STORY_CURRICULUM_DESIGN.md) · [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) · [IMPLEMENTATION.md](IMPLEMENTATION.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## 1. Product Vision & Target Audience

**Thajčina** (`com.thajcina`, package `thajcina`) is an offline-first Thai language learning and spaced-repetition (SRS) mobile application built specifically for **Slovak (`sk` / `skph`)** and **Czech (`cs` / `czph`)** speakers living in, traveling through, or relocating to Thailand (with English fallback strings where supported).

### Core Product Guarantees
1. **100% Free Offline Curriculum:** All 80 chapters are accessible with zero paywalls (`ChapterAccessService` returns `AccessTier.free`). *(Historical monetization sections from V1 specs are superseded; dormant `PaywallScreen`/`BillingService` cleanup is tracked in `TASK-020`.)*
2. **Offline-First Persistence:** Vocabulary, sentences, script elements, SRS schedules, adventure map progress, story rapport, and travel journal unlocks live locally in Drift SQLite (`AppDatabase` `schemaVersion = 6`) + `SharedPreferences` (`AppSettingsService`), supplemented by offline Thai TTS (`flutter_tts`) and exportable/cloud JSON backup (`CloudBackupService`).
3. **Phonetics Always Available Alongside Thai:** Slovak/Czech phonetic transcriptions (`skph`/`czph`) appear by default (`showPhoneticsInGames = true`, `autoPlayThaiOnReveal = true`), with optional active-recall hiding in advanced flashcard stages.

---

## 2. Functional Modules & Verified Baseline vs. Target

| Module | Primary Screens / Services | Verified Implementation State (2026-11-13) | Open Gaps / Backlog Ref |
|---|---|---|---|
| **Onboarding & Shell** | `WelcomeSplashScreen`, `OnboardingScreen`, `HomeScreen` | **Implemented:** 4-slide onboarding wired in `lib/main.dart`; bottom navigation tabs cover Home/Adventure Map, Smart Study, Alphabet Studio, and Stats/Settings (`AboutScreen`). | Expand runtime widget/small-viewport test coverage (`TASK-024`). |
| **80-Chapter Adventure Map** | `AdventureMapTabWidget`, `StoryService`, `ChapterSelectionService` | **Implemented (Core):** 8 acts, 4-node paths per chapter, trophy counter (`completedNodes.length`), learned+learning progress counter, stationary hit-tested nodes, `Scrollable.ensureVisible`, `MemoryEchoSheet`, `TravelJournalSheet`, `NpcRapportSheet`, `IgnorePointer` scenery layer. | Global `ScaffoldMessenger` lock SnackBars (`TASK-014`); hardcoded Slovak UI strings (`TASK-015`); missing art files (`TASK-018`); `RepaintBoundary` optimization (`TASK-021`). |
| **Game Lesson Loop** | `GameLessonScreen`, `GameLessonViewModel`, 7 game widgets | **Implemented (Core):** Progressive `partitionFourWay` 4-node batching, `WordIntroCard` teaching step + `SyllableXrayWidget`, `StoryEncounterGame` (`MultiTurnDialogueRunner`), `CharacterTracingWidget`, `SyllableLegoGame`, `MatchPairsGame`, `SentenceWordBankGame`, `ListeningEarsGame`, `VictorySummaryWidget` with `1.0x`/`0.6x` audio. | Blank `SizedBox.shrink()` fallback & raw `Error: $err` (`TASK-004`); premature `completeNode` inside `MultiTurnDialogueRunner` (`TASK-007`); non-SRS sentence selection (`TASK-010`); `SyllableLegoGame` single-syllable limit (`TASK-005`). |
| **Smart Study & SRS** | `SmartStudyScreen`, `SrsService`, `Sm2Scheduler`, `SmartQueueService` | **Implemented (Core):** SM-2 spaced repetition, due/learning queues, `FlashcardWidget` tap-to-peek phonetic crutch for `stage >= 3`, heat calendar & analytics. | `SmartStudyScreen` imports duplicate `FlashcardWidget` from `study_screen.dart` (`TASK-019`); raw `err.toString()` display (`TASK-004`). |
| **Alphabet & Tone Studio** | `AlphabetStudioTabWidget`, `ToneStudioScreen`, `ScriptCurriculumService`, `ScriptMasteryService` | **Implemented (Core):** 3-tab studio (Consonants/Vowels/Drills), reading/writing mastery separated from passive sheet inspection, tracing canvas scroll-lock + `อ` vowel carrier + `StrokeAssessment.evaluate`, AppBar link to `ToneStudioScreen`. | Curated per-stroke vectors (`TASK-001`), OBEC 4-stage gating (`TASK-011`), Tone Studio `TabBar` scrolling & SK/CS localization (`TASK-012`, `TASK-015`). |
| **Story Curriculum & Assets** | `StoryContentRepository`, `assets/chapters/*.json`, `assets/story_curriculum.json` | **Partial:** 80 chapters exist (with `schemaVersion = 6`, `kCurrentContentVersion = "2.0.0"`, startup `reconcileLegacySentences` wired), validator test passes `223/223`. However, `story_curriculum.json` has 320 scene shells where **only `ch01_node0_arrival_greeting` has dialogue content**. | Populate 319 scenes (`TASK-009`), enable load error surfacing & `validate()` (`TASK-008`), repair Ch23 & 7 chapters' repeated sentences (`TASK-016`), eliminate 33 PUA glyphs (`TASK-017`). |
| **Backup & Settings** | `CloudBackupService`, `AppSettingsService`, `AboutScreen` | **Implemented (Core):** Backup schema v2, audio autoplay toggle, Thai voice diagnostic button in `AboutScreen`. | Silent `empty catch` blocks during backup restore (`TASK-002`); manual curriculum re-sync trigger (`TASK-003`); release APK parity audit (`TASK-027`). |

---

## 3. Core Pedagogy Loop

Every Adventure Map chapter progresses through four pedagogical nodes (`nodeIndex` `0..3`), balancing cognitive load before testing:

1. **Node 0 — New Foundations & Story Hook (`StoryEncounterGame` + `WordIntroCard`):** Introduces first batch of unlearned chapter words with authentic Thai script (`SyllableXrayWidget`), phonetics, audio, *Traiyang* class indicator, and situational dialogue.
2. **Node 1 — Orthographic & Audio Drills:** Reinforces recognition via `CharacterTracingWidget` (reading separated from writing mastery), `SyllableLegoGame`, `ListeningEarsGame`, and `MatchPairsGame`.
3. **Node 2 — Sentence Integration & Production:** Drills words in contextual sentences (`SentenceWordBankGame`) plus SRS review reinforcement. *(Target: schedule-aware `SentenceProgress` selection in `TASK-010`.)*
4. **Node 3 — Chapter Boss & Narrative Resolution:** Combines multi-turn dialogue encounter (`MultiTurnDialogueRunner`), cumulative review, and journal/rapport rewards (with completion committed centrally upon lesson finish in `TASK-007`).

---

## 4. Access & Monetization Policy (Authoritative Resolution)

- **Decision:** All 80 chapters, Alphabet Studio, Tone Studio, Smart Study, and Story Encounters are **100% free** with zero locked-tier paywalls (`ChapterAccessService` always returns `AccessTier.free`).
- **Superseded Requirement:** V1 specifications (`MASTER_APP_SPECIFICATION.md` Sec 8.4) described Free/Core/Premium monetization tiers (`AccessTier.core` / `AccessTier.premium`). Those requirements are **archived/superseded**; remaining dormant UI hooks (`PaywallScreen`, `about_screen.dart:876`) are queued for removal in `TASK-020`.

---

## 5. Out-of-Scope / Future Exploration (`M07`)

Two product ideas from Audit A remain exploratory (`P3`) and are explicitly excluded from release-critical scope until `M00`–`M06` pass:
- Lightweight offline vector/illustrated vocabulary reference (`TASK-025`).
- Primary learner-facing pronunciation assessment UX built atop `PronunciationAssessmentService` (`TASK-026`).
