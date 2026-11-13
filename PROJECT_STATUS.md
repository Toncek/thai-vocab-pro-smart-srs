# PROJECT_STATUS.md — Thajčina Executive Status & Release Readiness

> **Document Version:** 2.0  
> **Status:** Active (Canonical Executive Status Snapshot)  
> **Owner:** Technical & Product Leads  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`, live `flutter analyze`, and live `flutter test`)  
> **Related Docs:** [AUDIT_REPORT.md](AUDIT_REPORT.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md)

---

## 1. Release Verdict

- **Overall Readiness Verdict:** **NOT PRODUCTION-READY FOR PUBLIC RELEASE** *(Strong engineering foundation and clean unit suite, but blocked by `2` P0 issues (`1` open, `1` investigate), `1` P1 defect (`1` open: `BUG-011`), `6` P2 quality items (`3` open, `3` partial), `1` P3 investigate (`BUG-022`), and unverified release APK runtime parity.)*
- **Access Model Confirmed:** **100% Free Offline Learning App** (`ChapterAccessService` returns `AccessTier.free` for all 80 chapters).

---

## 2. Live Toolchain & Codebase Metrics (Verified 2026-11-13)

| Metric | Verified Measurement |
|---|---|
| `flutter analyze` | **0 issues** |
| `flutter test` (`--no-pub`) | **279 / 279 passed** across **51 test files** *(with Linux `libsqlite3.so` in `LD_LIBRARY_PATH`; 252 tests after Wave 3A + 27 new tests in `core_services_unit_test.dart` and `smart_study_view_model_test.dart`)* |
| Drift DB Schema / Content Version | `schemaVersion = 6` / `kCurrentContentVersion = "2.0.0"` |
| Curriculum Chapters Bundled | **80 chapters** (`assets/chapters/chapter_01.json` .. `chapter_80.json`) |
| Story Scenes Populated | **1 / 320** (`ch01_node0_arrival_greeting` authored; `319` scenes empty shells) |
| Tracked Private-Use Unicode Glyphs | **33** (`docs/PUA_GLYPH_REPORT.json`) |
| Untested / Under-tested Service Modules | Hardware/network wrappers `SoundEffectsService`, `GoogleAuthService` (`AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SmartStudyViewModel`, and `GameLessonViewModel` now covered) |

---

## 3. Verified Defect & Backlog Summary

- **Open / In-Progress / Needs-Verification Bugs ([BUG_REGISTER.md](BUG_REGISTER.md)):**
  - **P0 (`2`):** Empty 319/320 story scenes (`BUG-001`), unverified release APK tab parity (`BUG-003` — needs device check). *(`BUG-002` fixed)*
  - **P1 (`1`):** 33 PUA glyphs & phonetic edge warnings (`BUG-011`). *(`BUG-004`, `BUG-005`, `BUG-006`, `BUG-007`, `BUG-008`, `BUG-009`, `BUG-010` fixed)*
  - **P2 (`6`):** Ch23 2-word deficit (`BUG-015`), 7 chapters' repeated sentences (`BUG-016`), missing 8 act biome art files (`BUG-017`), parallel `lib/widgets/` consolidation (`BUG-019` — partial; `FlashcardWidget` unified into `lib/ui/widgets/flashcard_widget.dart`, paywall removed), heuristic tracing stroke guides (`BUG-020` — partial), tracing modal button density & remaining service wrappers (`BUG-021` — partial; core services & `SmartStudyViewModel` covered). *(`BUG-012`, `BUG-013`, `BUG-014`, `BUG-018` fixed)*
  - **P3 (`1`):** Release `DEBUG` ribbon confirmation (`BUG-022` — verify on device). *(`BUG-023` fixed)*
- **Verified Fixed Bugs (`23` Closed):**
  - Newly verified closed (`13`): Blank lesson error fallback (`BUG-002`), dark `TextTheme` slots (`BUG-004`), sentence SRS schedule priority (`BUG-005`), `completeNode()` VM ownership (`BUG-006`), story load diagnostics (`BUG-007`), backup restore report (`BUG-008`), `SyllableLegoGame` 1/N multi-syllable stepper (`BUG-009`), WCAG AA linguistic colors & surface tokens (`BUG-010`), scoped map feedback (`BUG-012`), scrollable `ToneStudioScreen` tabs (`BUG-013`), full `AppTexts` Slovak localization in Alphabet Studio & tabs (`BUG-014`), localized lesson/study error cards (`BUG-018`), `MatchPairsGame` vertical balance (`BUG-023`).
  - Previously closed (`10`): `BUG-024`..`BUG-033` (legacy sentence v6 reconciliation, sheet reading quiz, tracing scroll lock, `WordIntroCard` overflow, map counters, X-Ray Thai Unicode order, stationary node hit-test, TTS auto-play lifecycle, vowel sheet overflow, 4-way batching).
- **Remaining Development Backlog ([DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)):** **`27` consolidated tasks (`TASK-001`..`TASK-027`)** organized cleanly across Milestones `M00`–`M08` (14 tasks completed: `TASK-002`, `TASK-003`, `TASK-004`, `TASK-005`, `TASK-006`, `TASK-007`, `TASK-008`, `TASK-010`, `TASK-013`, `TASK-014`, `TASK-015`, `TASK-020`, `TASK-021`, `TASK-023`; 3 in progress: `TASK-019`, `TASK-022`, `TASK-024`).

---

## 4. Milestone Status (`M00`–`M08`)

| Milestone | Scope | Current Status | Open Tasks |
|---|---|---|---|
| **M00** | Data Integrity, Tracing Guardrails & Backup Recovery | **In Progress** (startup v6 split, tracing lock, `TASK-002` backup report, `TASK-003` manual re-sync done) | `TASK-001` |
| **M01** | Lesson Runtime Stability & Mini-Game Fluency | **Done** (`WordIntroCard`, X-Ray, `VictorySummary`, `TASK-004` error recovery, `TASK-005` SyllableLego 1/N, `TASK-006` MatchPairs balance done) | None |
| **M02** | Story Curriculum Content & State Centralization | **Blocked by Content** (`TASK-007` & `TASK-008` done; `1/320` scenes authored) | `TASK-009` |
| **M03** | Sentence SRS & OBEC Script Pedagogy | **In Progress** (4-way word batching & `lookAlike` wired, `TASK-010` sentence SRS done) | `TASK-011`, `TASK-012` |
| **M04** | Visual System, Dark Mode Contrast & Localization | **Done** (`TASK-013` theme tokens, `TASK-014` scoped map banner, `TASK-015` Tone Studio scrollable & full `AppTexts` localization done) | None |
| **M05** | Curriculum Corpus QA, PUA Cleanup & Biome Art | **Open** | `TASK-016`, `TASK-017`, `TASK-018` |
| **M06** | Architecture Deduplication & Canvas Performance | **In Progress** (`TASK-020` paywall route removed, `TASK-021` `RepaintBoundary` done; `TASK-019` FlashcardWidget unified, `lib/widgets/` consolidation remains) | `TASK-019` |
| **M07** | Comprehensive Test Coverage & Optional Post-V2 Extensions | **In Progress** (279 tests passing; `TASK-023` done, `TASK-022` core services tested, `TASK-024` 360x640 suites added) | `TASK-022`, `TASK-024`..`TASK-026` |
| **M08** | Release APK Parity, CI/Versioning & Final Sign-Off | **Pending `M00`–`M06`** | `TASK-027` |
