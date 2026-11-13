# IMPLEMENTATION.md — Thajčina Technical Architecture & Implementation Status

> **Document Version:** 2.0  
> **Status:** Active (Canonical Architecture & Implementation Reference)  
> **Owner:** Architecture & Core Engineering  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`)  
> **Related Docs:** [MASTER_APP_SPECIFICATION.md](MASTER_APP_SPECIFICATION.md) · [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) · [TESTING_STRATEGY.md](TESTING_STRATEGY.md) · [PROJECT_STATUS.md](PROJECT_STATUS.md)

---

## 1. Technology Stack & Repository Layout

- **Framework:** Flutter (Material 3), Dart SDK `>=3.4.3 <5.0.0`, package `thajcina` `1.0.0+3` (`pubspec.yaml`).
- **State Management:** `flutter_riverpod` (`ConsumerWidget`, `ConsumerStatefulWidget`, Riverpod Notifiers/ViewModels in `lib/ui/view_models/`).
- **Local Persistence:**
  - **Drift SQLite:** `lib/data/database/app_database.dart` (`AppDatabase.schemaVersion => 6`).
  - **Key-Value Preferences:** `SharedPreferences` via `lib/services/app_settings_service.dart`.
- **Bundled Assets (`pubspec.yaml:45-49`):**
  - `assets/chapters/chapter_01.json` .. `chapter_80.json`
  - `assets/story_curriculum.json`
  - `assets/script_curriculum.json`
  - `assets/mascot/`
  *(Note: Legacy `assets/curriculum.json` is not bundled.)*
- **CI / Tooling:**
  - [.github/workflows/ci.yml](.github/workflows/ci.yml) — `flutter analyze` & `flutter test`
  - [.github/workflows/build-apk.yml](.github/workflows/build-apk.yml) — Android APK workflow
  - [tools/bump_version.dart](tools/bump_version.dart) — Semver + build bump utility

---

## 2. Database Schema (Drift `schemaVersion = 6`) & Startup Lifecycle

### 2.1 Database Tables & Version
- `kCurrentContentVersion = "2.0.0"` (`lib/data/repositories/vocab_repository.dart:37`).
- Core curriculum & SRS tables: `Chapters`, `Words`, `CardProgress`, `Sentences`, `SentenceProgress`, `ScriptMastery`, `StoryProgress`, `JournalUnlock` *(verify exact Drift table definitions in `lib/data/database/app_database.dart` when modifying queries)*.

### 2.2 Startup Sequence (`lib/main.dart`)
1. Checks `synced_content_version` in `SharedPreferences` against `kCurrentContentVersion`.
2. Runs one-time `vocabRepository.reconcileLegacySentences()` guarded by `legacy_sentences_reconciled_v6` (`lib/main.dart:77-90`) so legacy sentence rows stored inside `Words` are safely migrated to `Sentences` / `SentenceProgress` (preserving unmatched/ambiguous rows cleanly).
3. Invokes `storyContentRepositoryProvider.load()` (`lib/data/repositories/story_content_repository.dart`) — **Known Defect `BUG-007` (`TASK-008`)**: load currently catches/swallows exceptions and does not execute `validate()`.
4. Routes through `WelcomeSplashScreen` -> `OnboardingScreen` (first run) or `HomeScreen`.

---

## 3. Core Services & Known Architectural Boundaries

- **Access Control:** `lib/services/chapter_access_service.dart` returns `AccessTier.free` unconditionally for all chapters (`1`–`80`). Legacy `PaywallScreen` / `BillingService` navigation remains in `lib/ui/screens/about_screen.dart:876` (`BUG-019` / `TASK-020`).
- **Curriculum & Phonetics:** `ScriptCurriculumService` (`lib/services/script_curriculum_service.dart`) includes `lookAlike` groupings (`:482-505`), while `ScriptMasteryService` tracks reading/writing mastery and phonetic support level (`getSupportLevelForWord`).
- **Audio / TTS:** `TtsService` (`flutter_tts`) + `AppSettingsService` (`autoPlayThaiOnReveal = true`, `showPhoneticsInGames = true`, `reverseCardDirection = false`).
- **Lesson Orchestration:**
  - `GameLessonViewModel` (`lib/ui/view_models/game_lesson_view_model.dart`) exposes sealed `LessonQuestion` subtypes (`WordQuestion`, `SentenceQuestion`, `DialogueQuestion`), partitions chapter words with `partitionFourWay`, and drives `GameLessonScreen`.
  - **Open Gaps:** `SentenceQuestion` queuing (`:271-287`) is not yet governed by `SentenceProgress` SRS intervals (`BUG-005` / `TASK-010`); `MultiTurnDialogueRunner` (`:111-116`) calls `storyService.completeNode()` directly (`BUG-006` / `TASK-007`); `GameLessonScreen` falls back to `SizedBox.shrink()` (`:326`) or `Text('Error: $err')` (`:207`) (`TASK-004`).
- **Widget Hierarchy Debt:** Both `lib/widgets/` (10 legacy standalone widgets) and `lib/ui/widgets/` + `lib/ui/widgets/games/` exist (`BUG-019` / `TASK-019`), and `SmartStudyScreen` still imports `FlashcardWidget` from `study_screen.dart`.

---

## 4. Historical Story Upgrade (`T01`–`T10`) Implementation Status

The Gen 1 Story Upgrade plan (`T01`–`T10`, commits `80f810f`..`e93e223`) completed the **structural schema, routing, and game-widget scaffolding**, leaving **content authoring, audit fixes, and release hardening** in [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md):

| Historical Phase | Scope | Verified Code Status (2026-11-13) | Remaining Work |
|---|---|---|---|
| **T01 Baseline** | Baseline snapshot & asset inventory | **Complete** (archived in [archive/STORY_UPGRADE_BASELINE.md](archive/STORY_UPGRADE_BASELINE.md)) | — |
| **T02 Corpus QA** | Chapter validator & PUA audit | **Partial** (`test/curriculum_content_validator_test.dart` passes; `docs/PUA_GLYPH_REPORT.json` generated) | Replace 33 PUA glyphs (`TASK-017`); fix Ch23 2-word & 7 repeated chapters (`TASK-016`) |
| **T03 Schema v6** | Drift `schemaVersion = 6` tables & migrations | **Complete** (`database_v6_migration_test.dart` passes) | — |
| **T04 Legacy Split** | `reconcileLegacySentences` & startup hook | **Complete** (`lib/main.dart:77-90`, `vocab_repository.dart:908+`) | Manual re-sync UI trigger (`TASK-003`) |
| **T05 Story Models** | `StoryContentRepository` & `StoryService` | **Partial** (models & tests exist; `load()` swallows errors & `validate()` skipped) | Wire fail-safe load + `validate()` (`TASK-008`) |
| **T06 Typed Queue** | `LessonQuestion`, `partitionFourWay`, sentence gameplay | **Partial** (`partitionFourWay` & `SentenceWordBankGame` implemented) | Sentence SRS scheduling (`TASK-010`), fallback recovery UI (`TASK-004`) |
| **T07 Story Vertical Slice** | `StoryEncounterGame` + `MultiTurnDialogueRunner` | **Partial** (`ch01_node0_arrival_greeting` authored & tested) | Centralize `completeNode()` (`TASK-007`), author remaining 319 scenes (`TASK-009`) |
| **T08 Adventure Map** | 8 acts, `TravelJournalSheet`, `NpcRapportSheet` | **Partial** (core UI & sheets wired, stationary hit-test fixed) | Scoped lock feedback (`TASK-014`), localization (`TASK-015`), art assets (`TASK-018`) |
| **T09 Echoes & Script** | `MemoryEchoSheet`, reading vs writing separation, Tone Studio | **Partial** (`_markMastered` removed, scroll-lock tracing fixed) | OBEC 4-stage gating (`TASK-011`), per-stroke paths (`TASK-001`), Tone Studio UX (`TASK-012`, `TASK-015`) |
| **T10 Backup & Release** | Backup v2, theme/locale/regression | **Partial** (`CloudBackupService` v2 exists; 223/223 tests pass) | Restore error reporting (`TASK-002`), dark-mode/contrast (`TASK-013`), release verification (`TASK-027`) |
