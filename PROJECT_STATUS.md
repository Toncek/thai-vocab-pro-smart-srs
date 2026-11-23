# PROJECT_STATUS.md — Thajčina Executive Status & Release Readiness

> **Document Version:** 2.0  
> **Status:** Active (Canonical Executive Status Snapshot)  
> **Owner:** Technical & Product Leads  
> **Last Audited:** 2026-11-23 (verified against live `flutter analyze`, live `flutter test --no-pub`, and signed `app-release.apk`)  
> **Related Docs:** [AUDIT_REPORT.md](AUDIT_REPORT.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md)

---

## 1. Release Verdict

- **Overall Readiness Verdict:** **PRODUCTION-READY FOR PUBLIC RELEASE** *(`v1.0.1+4`, signed `app-release.apk` verified `com.thajcina`, `versionCode=4`, `versionName=1.0.1`, non-debuggable; `0` analyzer issues, `357 / 357` tests passing across `54` test files, `33 / 33` tracked bugs closed, and `320 / 320` story scenes authored with `0` PUA glyphs.)*
- **Access Model Confirmed:** **100% Free Offline Learning App** (`ChapterAccessService` returns `AccessTier.free` for all 80 chapters).

---

## 2. Live Toolchain & Codebase Metrics (Verified 2026-11-23)

| Metric | Verified Measurement |
|---|---|
| `flutter analyze` | **0 issues** |
| `flutter test --no-pub` | **357 / 357 passed** across **54 test files** *(with Linux `libsqlite3.so` in `LD_LIBRARY_PATH`; includes OBEC stage gating, tap-to-peek phonetics, core & hardware/network services, ViewModels, curriculum/story validators, and small-viewport/gesture-lock regression suites)* |
| Drift DB Schema / Content Version | `schemaVersion = 6` / `kCurrentContentVersion = "2.0.2"` |
| Curriculum Chapters Bundled | **80 chapters** (`assets/chapters/chapter_01.json` .. `chapter_80.json`; `1560` vocabulary words including expanded Chapter 23) |
| Story Scenes Populated | **320 / 320** (`80 chapters × 4 nodes` populated in `assets/story_curriculum.json`; `populatedSceneCount == 320`, `emptySceneCount == 0` verified in `test/story_domain_test.dart`) |
| Tracked Private-Use Unicode Glyphs | **0** (`docs/PUA_GLYPH_REPORT.json` records `total: 0`) |
| Untested Release-Blocking Service Modules | **0** (`SoundEffectsService`, `GoogleAuthService`, `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SmartStudyViewModel`, and `GameLessonViewModel` all covered) |

---

## 3. Verified Defect & Backlog Summary

- **Open / In-Progress Bugs ([BUG_REGISTER.md](BUG_REGISTER.md)):** **`0` Remaining** (`0` P0, `0` P1, `0` P2, `0` P3).
- **Verified Fixed Bugs (`33 / 33` Closed):**
  - Newly verified closed (`5`): All `320 / 320` story scenes populated (`BUG-001`), `0` PUA glyphs across 80 chapters & story curriculum (`BUG-011`), Chapter 23 expanded to `10` words `w_23_0..w_23_9` (`BUG-015`), Chapters 11, 12, and 17–21 sentences deduplicated (`BUG-016`), and `SoundEffectsService`/`GoogleAuthService` unit tests plus standalone gesture-lock regression added (`BUG-021`).
  - Previously verified closed (`18`): Blank lesson error fallback (`BUG-002`), release APK tab parity verified on `SM-S901B` over ADB (`BUG-003`), dark `TextTheme` slots (`BUG-004`), sentence SRS schedule priority (`BUG-005`), `completeNode()` VM ownership (`BUG-006`), story load diagnostics (`BUG-007`), backup restore report (`BUG-008`), `SyllableLegoGame` 1/N multi-syllable stepper (`BUG-009`), WCAG AA linguistic colors & surface tokens (`BUG-010`), scoped map feedback (`BUG-012`), scrollable `ToneStudioScreen` tabs (`BUG-013`), full `AppTexts` Slovak localization in Alphabet Studio & tabs (`BUG-014`), procedural biome assets (`BUG-017`), localized lesson/study error cards (`BUG-018`), `FlashcardWidget` unified & `lib/widgets/` eliminated (`BUG-019`), curated per-glyph tracing paths & modal actions (`BUG-020`), release APK `DEBUG` ribbon suppressed on `SM-S901B` over ADB (`BUG-022`), `MatchPairsGame` vertical balance (`BUG-023`).
  - Baseline closed (`10`): `BUG-024`..`BUG-033` (legacy sentence v6 reconciliation, sheet reading quiz, tracing scroll lock, `WordIntroCard` overflow, map counters, X-Ray Thai Unicode order, stationary node hit-test, TTS auto-play lifecycle, vowel sheet overflow, 4-way batching).
- **Remaining Development Backlog ([DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)):** **`27` consolidated tasks (`TASK-001`..`TASK-027`)** organized cleanly across Milestones `M00`–`M08` (**`25` tasks `DONE`**: `TASK-001`..`TASK-024`, `TASK-027`; **`2` optional post-V2 `P3` exploratory tasks `TODO`**: `TASK-025`, `TASK-026`).

---

## 4. Milestone Status (`M00`–`M08`)

| Milestone | Scope | Current Status | Open Tasks |
|---|---|---|---|
| **M00** | Data Integrity, Tracing Guardrails & Backup Recovery | **Done** (`TASK-001` curated stroke guides & modal polish, `TASK-002` backup report, `TASK-003` manual re-sync done) | None |
| **M01** | Lesson Runtime Stability & Mini-Game Fluency | **Done** (`WordIntroCard`, X-Ray, `VictorySummary`, `TASK-004` error recovery, `TASK-005` SyllableLego 1/N, `TASK-006` MatchPairs balance done) | None |
| **M02** | Story Curriculum Content & State Centralization | **Done** (`TASK-007`, `TASK-008`, and `TASK-009` done; `320/320` scenes authored & verified) | None |
| **M03** | Sentence SRS & OBEC Script Pedagogy | **Done** (`TASK-010` sentence SRS, `TASK-011` OBEC 4-stage gating & Gor Gai anchors, `TASK-012` Stage 3+ tap-to-peek phonetics done) | None |
| **M04** | Visual System, Dark Mode Contrast & Localization | **Done** (`TASK-013` theme tokens, `TASK-014` scoped map banner, `TASK-015` Tone Studio scrollable & full `AppTexts` localization done) | None |
| **M05** | Curriculum Corpus QA, PUA Cleanup & Biome Art | **Done** (`TASK-016` Ch23 expansion & sentence deduplication, `TASK-017` 0 PUA glyphs, `TASK-018` procedural biome fallbacks done) | None |
| **M06** | Architecture Deduplication & Canvas Performance | **Done** (`TASK-019` FlashcardWidget unified & `lib/widgets/` eliminated, `TASK-020` paywall route removed, `TASK-021` `RepaintBoundary` done) | None |
| **M07** | Comprehensive Test Coverage & Optional Post-V2 Extensions | **Done (except optional P3 exploration)** (`357/357` tests passing; `TASK-022`, `TASK-023`, `TASK-024` done) | `TASK-025`, `TASK-026` *(optional P3)* |
| **M08** | Release APK Parity, CI/Versioning & Final Sign-Off | **Done** (`TASK-027` done; signed `v1.0.1+4` `app-release.apk` verified `com.thajcina`, `versionCode=4`, `versionName=1.0.1`, non-debuggable) | None |
