# PROJECT_STATUS.md — Thajčina Executive Status & Release Readiness

> **Document Version:** 2.0  
> **Status:** Active (Canonical Executive Status Snapshot)  
> **Owner:** Technical & Product Leads  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`, live `flutter analyze`, and live `flutter test`)  
> **Related Docs:** [AUDIT_REPORT.md](AUDIT_REPORT.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md)

---

## 1. Release Verdict

- **Overall Readiness Verdict:** **NOT PRODUCTION-READY FOR PUBLIC RELEASE** *(Strong engineering foundation and clean unit suite, but blocked by `2` P0 issues (`1` open, `1` investigate), `2` P1 defects/content gaps (`1` open, `1` partial), `7` P2 quality items (`4` open, `3` partial), and unverified release APK runtime parity.)*
- **Access Model Confirmed:** **100% Free Offline Learning App** (`ChapterAccessService` returns `AccessTier.free` for all 80 chapters).

---

## 2. Live Toolchain & Codebase Metrics (Verified 2026-11-13)

| Metric | Verified Measurement |
|---|---|
| `flutter analyze` | **0 issues** |
| `flutter test` (`--no-pub`) | **241 / 241 passed** across **48 test files** *(with Linux `libsqlite3.so` in `LD_LIBRARY_PATH`)* |
| Drift DB Schema / Content Version | `schemaVersion = 6` / `kCurrentContentVersion = "2.0.0"` |
| Curriculum Chapters Bundled | **80 chapters** (`assets/chapters/chapter_01.json` .. `chapter_80.json`) |
| Story Scenes Populated | **1 / 320** (`ch01_node0_arrival_greeting` authored; `319` scenes empty shells) |
| Tracked Private-Use Unicode Glyphs | **33** (`docs/PUA_GLYPH_REPORT.json`) |
| Untested / Under-tested Service Modules | `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SrsService` edge cases, `SmartStudyViewModel` (`GameLessonViewModel` covered) |

---

## 3. Verified Defect & Backlog Summary

- **Open / In-Progress / Needs-Verification Bugs ([BUG_REGISTER.md](BUG_REGISTER.md)):**
  - **P0 (`2`):** Empty 319/320 story scenes (`BUG-001`), unverified release APK tab parity (`BUG-003` — needs device check). *(`BUG-002` fixed)*
  - **P1 (`2`):** 33 PUA glyphs & phonetic edge warnings (`BUG-011`), `SyllableLegoGame` single-syllable `1/N` missing (`BUG-009` — partial). *(`BUG-004`, `BUG-005`, `BUG-006`, `BUG-007`, `BUG-008`, `BUG-010` fixed)*
  - **P2 (`7`):** Hardcoded Slovak copy cleanup in Alphabet Studio (`BUG-014` — partial), Ch23 2-word deficit (`BUG-015`), 7 chapters' repeated sentences (`BUG-016`), missing 8 act biome art files (`BUG-017`), duplicate `FlashcardWidget`/`lib/widgets/` consolidation (`BUG-019` — partial; paywall removed), heuristic tracing stroke guides (`BUG-020` — partial), missing service/`SmartStudyViewModel` tests & modal button density (`BUG-021`). *(`BUG-012`, `BUG-013`, `BUG-018` fixed)*
  - **P3 (`2`):** Release `DEBUG` ribbon confirmation (`BUG-022` — verify on device), `MatchPairsGame` vertical balance (`BUG-023`).
- **Verified Fixed Bugs (`20` Closed):**
  - Newly verified closed (`10`): Blank lesson error fallback (`BUG-002`), dark `TextTheme` slots (`BUG-004`), sentence SRS schedule priority (`BUG-005`), `completeNode()` VM ownership (`BUG-006`), story load diagnostics (`BUG-007`), backup restore report (`BUG-008`), WCAG AA linguistic colors & surface tokens (`BUG-010`), scoped map feedback (`BUG-012`), scrollable `ToneStudioScreen` tabs (`BUG-013`), localized lesson/study error cards (`BUG-018`).
  - Previously closed (`10`): `BUG-024`..`BUG-033` (legacy sentence v6 reconciliation, sheet reading quiz, tracing scroll lock, `WordIntroCard` overflow, map counters, X-Ray Thai Unicode order, stationary node hit-test, TTS auto-play lifecycle, vowel sheet overflow, 4-way batching).
- **Remaining Development Backlog ([DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)):** **`27` consolidated tasks (`TASK-001`..`TASK-027`)** organized cleanly across Milestones `M00`–`M08` (9 tasks completed: `TASK-002`, `TASK-004`, `TASK-007`, `TASK-008`, `TASK-010`, `TASK-013`, `TASK-014`, `TASK-020`, `TASK-021`).

---

## 4. Milestone Status (`M00`–`M08`)

| Milestone | Scope | Current Status | Open Tasks |
|---|---|---|---|
| **M00** | Data Integrity, Tracing Guardrails & Backup Recovery | **In Progress** (startup v6 split, tracing lock, `TASK-002` backup report done) | `TASK-001`, `TASK-003` |
| **M01** | Lesson Runtime Stability & Mini-Game Fluency | **In Progress** (`WordIntroCard`, X-Ray, `VictorySummary`, `TASK-004` error recovery done) | `TASK-005`, `TASK-006` |
| **M02** | Story Curriculum Content & State Centralization | **Blocked by Content** (`TASK-007` & `TASK-008` done; `1/320` scenes authored) | `TASK-009` |
| **M03** | Sentence SRS & OBEC Script Pedagogy | **In Progress** (4-way word batching & `lookAlike` wired, `TASK-010` sentence SRS done) | `TASK-011`, `TASK-012` |
| **M04** | Visual System, Dark Mode Contrast & Localization | **In Progress** (`TASK-013` & `TASK-014` done; `TASK-015` Tone Studio scrollable done / Alphabet Studio copy cleanup in progress) | `TASK-015` |
| **M05** | Curriculum Corpus QA, PUA Cleanup & Biome Art | **Open** | `TASK-016`, `TASK-017`, `TASK-018` |
| **M06** | Architecture Deduplication & Canvas Performance | **In Progress** (`TASK-020` paywall route removed, `TASK-021` `RepaintBoundary` done; `TASK-019` open) | `TASK-019` |
| **M07** | Comprehensive Test Coverage & Optional Post-V2 Extensions | **In Progress** (241 core tests passing; `TASK-023` & `TASK-024` partially done) | `TASK-022`..`TASK-026` |
| **M08** | Release APK Parity, CI/Versioning & Final Sign-Off | **Pending `M00`–`M06`** | `TASK-027` |
