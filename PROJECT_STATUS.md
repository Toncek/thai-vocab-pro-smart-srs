# PROJECT_STATUS.md — Thajčina Executive Status & Release Readiness

> **Document Version:** 2.0  
> **Status:** Active (Canonical Executive Status Snapshot)  
> **Owner:** Technical & Product Leads  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`, live `flutter analyze`, and live `flutter test`)  
> **Related Docs:** [AUDIT_REPORT.md](AUDIT_REPORT.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md)

---

## 1. Release Verdict

- **Overall Readiness Verdict:** **NOT PRODUCTION-READY FOR PUBLIC RELEASE** *(Strong engineering foundation and clean unit suite, but blocked by `3` P0 issues, `8` P1 defects/content gaps, `9` P2 quality items, and unverified release APK runtime parity.)*
- **Access Model Confirmed:** **100% Free Offline Learning App** (`ChapterAccessService` returns `AccessTier.free` for all 80 chapters).

---

## 2. Live Toolchain & Codebase Metrics (Verified 2026-11-13)

| Metric | Verified Measurement |
|---|---|
| `flutter analyze` | **0 issues** |
| `flutter test` (`--no-pub`) | **223 / 223 passed** across **45 test files** *(with Linux `libsqlite3.so` in `LD_LIBRARY_PATH`)* |
| Drift DB Schema / Content Version | `schemaVersion = 6` / `kCurrentContentVersion = "2.0.0"` |
| Curriculum Chapters Bundled | **80 chapters** (`assets/chapters/chapter_01.json` .. `chapter_80.json`) |
| Story Scenes Populated | **1 / 320** (`ch01_node0_arrival_greeting` authored; `319` scenes empty shells) |
| Tracked Private-Use Unicode Glyphs | **33** (`docs/PUA_GLYPH_REPORT.json`) |
| Untested / Under-tested Service Modules | `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SrsService` edge cases, `GameLessonViewModel`, `SmartStudyViewModel` |

---

## 3. Verified Defect & Backlog Summary

- **Open / Needs-Verification Bugs ([BUG_REGISTER.md](BUG_REGISTER.md)):**
  - **P0 (`3`):** Empty 319/320 story scenes (`BUG-001`), blank lesson `SizedBox.shrink()` fallback (`BUG-002`), unverified release APK tab parity (`BUG-003` — needs device check).
  - **P1 (`8`):** Dark `TextTheme` incomplete (`BUG-004`), unscheduled sentence SRS (`BUG-005`), premature `completeNode()` inside `MultiTurnDialogueRunner` (`BUG-006`), swallowed `StoryContentRepository.load()` & missing `validate()` (`BUG-007`), silent `CloudBackupService` restore catches (`BUG-008`), `SyllableLegoGame` single-syllable `1/N` missing (`BUG-009`), hardcoded light/dark/amber `#F57C00` contrast issues (`BUG-010`), 33 PUA glyphs & phonetic edge warnings (`BUG-011`).
  - **P2 (`10`):** Scoped map feedback (`BUG-012`), `ToneStudioScreen` `TabBar` clipping (`BUG-013`), hardcoded Slovak UI copy (`BUG-014`), Ch23 2-word deficit (`BUG-015`), 7 chapters' repeated sentences (`BUG-016`), missing 8 act biome art files (`BUG-017`), raw exception text UI leaks (`BUG-018`), duplicate `FlashcardWidget`/`lib/widgets/` & dormant Paywall UI (`BUG-019`), heuristic tracing stroke guides (`BUG-020`), missing service/VM tests & modal ergonomics (`BUG-021`).
  - **P3 (`2`):** Release `DEBUG` ribbon confirmation (`BUG-022` — verify on device), `MatchPairsGame` vertical balance (`BUG-023`).
- **Verified Fixed Since Prior Audits (`10` Closed):** Legacy startup reconciliation (`BUG-024`), sheet auto-mastery removal (`BUG-025`), tracing scroll-lock / skip-no-mastery / `อ` carrier (`BUG-026`), `WordIntroCard` overflow & mascot button blockage (`BUG-027`), map counter/trophies (`BUG-028`), `SyllableXrayWidget` Thai Unicode order (`BUG-029`), map node stationary hit-testing (`BUG-030`), TTS auto-play lifecycle across cards (`BUG-031`), vowel sheet 91px overflow (`BUG-032`), 4-way partition / `.take(5)` removal (`BUG-033`).
- **Remaining Development Backlog ([DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)):** **`27` consolidated tasks (`TASK-001`..`TASK-027`)** organized cleanly across Milestones `M00`–`M08`.

---

## 4. Milestone Status (`M00`–`M08`)

| Milestone | Scope | Current Status | Open Tasks |
|---|---|---|---|
| **M00** | Data Integrity, Tracing Guardrails & Backup Recovery | **In Progress** (startup v6 split & tracing lock done) | `TASK-001`, `TASK-002`, `TASK-003` |
| **M01** | Lesson Runtime Stability & Mini-Game Fluency | **In Progress** (`WordIntroCard`, X-Ray, `VictorySummary` done) | `TASK-004`, `TASK-005`, `TASK-006` |
| **M02** | Story Curriculum Content & State Centralization | **Blocked by Content** (`1/320` scenes authored) | `TASK-007`, `TASK-008`, `TASK-009` |
| **M03** | Sentence SRS & OBEC Script Pedagogy | **Partial** (4-way word batching & `lookAlike` wired) | `TASK-010`, `TASK-011`, `TASK-012` |
| **M04** | Visual System, Dark Mode Contrast & Localization | **Open** | `TASK-013`, `TASK-014`, `TASK-015` |
| **M05** | Curriculum Corpus QA, PUA Cleanup & Biome Art | **Open** | `TASK-016`, `TASK-017`, `TASK-018` |
| **M06** | Architecture Deduplication & Canvas Performance | **Open** | `TASK-019`, `TASK-020`, `TASK-021` |
| **M07** | Comprehensive Test Coverage & Optional Post-V2 Extensions | **Partial** (223 core tests passing) | `TASK-022`..`TASK-026` |
| **M08** | Release APK Parity, CI/Versioning & Final Sign-Off | **Pending `M00`–`M06`** | `TASK-027` |
