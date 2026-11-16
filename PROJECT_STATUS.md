# PROJECT_STATUS.md — Thajčina Executive Status & Release Readiness

> **Document Version:** 2.0  
> **Status:** Active (Canonical Executive Status Snapshot)  
> **Owner:** Technical & Product Leads  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`, live `flutter analyze`, and live `flutter test`)  
> **Related Docs:** [AUDIT_REPORT.md](AUDIT_REPORT.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md)

---

## 1. Release Verdict

- **Overall Readiness Verdict:** **NOT PRODUCTION-READY FOR PUBLIC RELEASE** *(Strong engineering foundation, clean unit suite, and on-device release APK parity verified on `SM-S901B` over ADB with `BUG-003` and `BUG-022` closed; blocked by `1` P0 issue (`BUG-001` story content), `1` P1 defect (`BUG-011` PUA glyphs), and remaining P2 quality/content items.)*
- **Access Model Confirmed:** **100% Free Offline Learning App** (`ChapterAccessService` returns `AccessTier.free` for all 80 chapters).

---

## 2. Live Toolchain & Codebase Metrics (Verified 2026-11-13)

| Metric | Verified Measurement |
|---|---|
| `flutter analyze` | **0 issues** |
| `flutter test` (`--no-pub`) | **296 / 296 passed** across **53 test files** *(with Linux `libsqlite3.so` in `LD_LIBRARY_PATH`; includes OBEC stage gating, tap-to-peek phonetics, core services, and small-viewport regression suites)* |
| Drift DB Schema / Content Version | `schemaVersion = 6` / `kCurrentContentVersion = "2.0.0"` |
| Curriculum Chapters Bundled | **80 chapters** (`assets/chapters/chapter_01.json` .. `chapter_80.json`) |
| Story Scenes Populated | **1 / 320** (`ch01_node0_arrival_greeting` authored; `319` scenes empty shells) |
| Tracked Private-Use Unicode Glyphs | **33** (`docs/PUA_GLYPH_REPORT.json`) |
| Untested / Under-tested Service Modules | Hardware/network wrappers `SoundEffectsService`, `GoogleAuthService` (`AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SmartStudyViewModel`, and `GameLessonViewModel` now covered) |

---

## 3. Verified Defect & Backlog Summary

- **Open / In-Progress Bugs ([BUG_REGISTER.md](BUG_REGISTER.md)):**
  - **P0 (`1`):** Empty 319/320 story scenes (`BUG-001`). *(`BUG-002`, `BUG-003` fixed)*
  - **P1 (`1`):** 33 PUA glyphs & phonetic edge warnings (`BUG-011`). *(`BUG-004`..`BUG-010` fixed)*
  - **P2 (`3`):** Ch23 2-word deficit (`BUG-015`), 7 chapters' repeated sentences (`BUG-016`), remaining service unit wrappers (`BUG-021` — partial; core services, `SmartStudyViewModel`, and tracing modal consolidation done). *(`BUG-012`, `BUG-013`, `BUG-014`, `BUG-017`, `BUG-018`, `BUG-019`, `BUG-020`, `BUG-023` fixed)*
  - **P3 (`0`):** None open. *(`BUG-022`, `BUG-023` fixed)*
- **Verified Fixed Bugs (`28` Closed):**
  - Newly verified closed (`18`): Blank lesson error fallback (`BUG-002`), release APK tab parity verified on `SM-S901B` over ADB (`BUG-003`), dark `TextTheme` slots (`BUG-004`), sentence SRS schedule priority (`BUG-005`), `completeNode()` VM ownership (`BUG-006`), story load diagnostics (`BUG-007`), backup restore report (`BUG-008`), `SyllableLegoGame` 1/N multi-syllable stepper (`BUG-009`), WCAG AA linguistic colors & surface tokens (`BUG-010`), scoped map feedback (`BUG-012`), scrollable `ToneStudioScreen` tabs (`BUG-013`), full `AppTexts` Slovak localization in Alphabet Studio & tabs (`BUG-014`), procedural biome assets (`BUG-017`), localized lesson/study error cards (`BUG-018`), `FlashcardWidget` unified & `lib/widgets/` eliminated (`BUG-019`), curated per-glyph tracing paths & modal actions (`BUG-020`), release APK `DEBUG` ribbon suppressed on `SM-S901B` over ADB (`BUG-022`), `MatchPairsGame` vertical balance (`BUG-023`).
  - Previously closed (`10`): `BUG-024`..`BUG-033` (legacy sentence v6 reconciliation, sheet reading quiz, tracing scroll lock, `WordIntroCard` overflow, map counters, X-Ray Thai Unicode order, stationary node hit-test, TTS auto-play lifecycle, vowel sheet overflow, 4-way batching).
- **Remaining Development Backlog ([DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)):** **`27` consolidated tasks (`TASK-001`..`TASK-027`)** organized cleanly across Milestones `M00`–`M08` (19 tasks completed: `TASK-001`..`TASK-008`, `TASK-010`, `TASK-011`, `TASK-012`, `TASK-013`, `TASK-014`, `TASK-015`, `TASK-018`, `TASK-019`, `TASK-020`, `TASK-021`, `TASK-023`; 2 in progress: `TASK-022`, `TASK-024`; `TASK-027` release APK parity verified on `SM-S901B` pending content sign-off).

---

## 4. Milestone Status (`M00`–`M08`)

| Milestone | Scope | Current Status | Open Tasks |
|---|---|---|---|
| **M00** | Data Integrity, Tracing Guardrails & Backup Recovery | **Done** (`TASK-001` curated stroke guides & modal polish, `TASK-002` backup report, `TASK-003` manual re-sync done) | None |
| **M01** | Lesson Runtime Stability & Mini-Game Fluency | **Done** (`WordIntroCard`, X-Ray, `VictorySummary`, `TASK-004` error recovery, `TASK-005` SyllableLego 1/N, `TASK-006` MatchPairs balance done) | None |
| **M02** | Story Curriculum Content & State Centralization | **Blocked by Content** (`TASK-007` & `TASK-008` done; `1/320` scenes authored) | `TASK-009` |
| **M03** | Sentence SRS & OBEC Script Pedagogy | **Done** (`TASK-010` sentence SRS, `TASK-011` OBEC 4-stage gating & Gor Gai anchors, `TASK-012` Stage 3+ tap-to-peek phonetics done) | None |
| **M04** | Visual System, Dark Mode Contrast & Localization | **Done** (`TASK-013` theme tokens, `TASK-014` scoped map banner, `TASK-015` Tone Studio scrollable & full `AppTexts` localization done) | None |
| **M05** | Curriculum Corpus QA, PUA Cleanup & Biome Art | **Open** (`TASK-018` biome procedural fallbacks done; `TASK-016` & `TASK-017` open) | `TASK-016`, `TASK-017` |
| **M06** | Architecture Deduplication & Canvas Performance | **Done** (`TASK-019` FlashcardWidget unified & `lib/widgets/` eliminated, `TASK-020` paywall route removed, `TASK-021` `RepaintBoundary` done) | None |
| **M07** | Comprehensive Test Coverage & Optional Post-V2 Extensions | **In Progress** (296 tests passing; `TASK-023` done, `TASK-022` core services tested, `TASK-024` 360x640 suites added) | `TASK-022`, `TASK-024`..`TASK-026` |
| **M08** | Release APK Parity, CI/Versioning & Final Sign-Off | **In Progress** (Release APK parity verified on `SM-S901B` over ADB with `BUG-003` and `BUG-022` closed; pending M02/M05 content sign-off) | `TASK-027` |
