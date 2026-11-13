# Project Status — Audit Snapshot

**Project:** Thajčina / Thai Vocab Pro  
**Snapshot date:** 12 November 2026  
**Source archive:** `thai-vocab-pro-smart-srs-main`  
**Video reviewed:** `1000118072.mp4` (6:01, portrait)  
**Status owner:** Project owner / release owner  
**Audit status:** Source and video review completed; runtime verification pending

---

## 1. Current condition

The supplied snapshot is a functioning Flutter/Dart codebase with an established offline-learning foundation, Riverpod state management, Drift schema v6, vocabulary and sentence models, word/sentence SRS services, alphabet practice, tone tools, Smart Study, story state models, backup integration, and an existing test suite.

The application is **not yet demonstrated release-ready by this audit**. Several problems directly affect learner progress correctness and the integrity of the story experience. The top release blockers are:
- Legacy sentence reconciliation exists but is not called on the production startup path.
- Alphabet detail browsing grants reading mastery.
- Handwriting Continue grants writing mastery without evaluating the drawing.
- Only one of the 320 declared story scenes contains actual dialogue and question content.
- The recorded lesson flow shows an extended blank content area.
- Dark-theme text in Tone Studio is insufficiently readable.

This is not a recommendation to rewrite the app. The preferred path is targeted correction and verification inside the current architecture.

---

## 2. Verified technical baseline

| Area | Supplied snapshot |
|---|---|
| Framework | Flutter / Dart |
| State | Riverpod (`Notifier`, `AsyncValue`) |
| Database | Drift + SQLite, schema version 6 |
| Content corpus | 80 chapter JSON files |
| Word content | 1,552 records |
| Sentence content | 450 records with segments and Czech/Slovak text fields |
| Story structure | 8 acts, 9 NPCs, 8 biomes, 320 scene records |
| Story authoring coverage | 1 scene with non-empty opening dialogue and question references; 319 empty narrative scenes |
| SRS | `SrsService` for word and sentence review |
| Backup | Cloud backup model schema version 2 |
| Main navigation | Adventure map, Alphabet Studio, Flashcards |
| Runtime tests in this audit | Not run; Flutter/Dart executables unavailable |
| Git history | Not available in supplied ZIP (no `.git` directory) |

---

## 3. Issue summary

The issue register contains **23 findings**:

| Priority | Count | Current meaning |
|---|---:|---|
| P0 Critical | 0 | No P0 confirmed in the inspected source/video |
| P1 High | 6 | Learner-data integrity, mastery integrity, story completeness, dark-theme contrast, blank lesson symptom |
| P2 Medium | 12 | Sentence scheduling, progression ownership, localization/layout, content and asset gaps, error/backup reporting |
| P3 Low | 3 | Duplicate flashcard implementations, release banner verification, matching layout polish |
| P4 Optional | 2 | Illustrated vocabulary reference and speaking-practice opportunity |
| **Total** | **23** | Findings are not the same as implementation tasks |

Evidence labels and affected files are in `BUG_REGISTER.md`.

---

## 4. Milestones and status

| Milestone | Objective | Status |
|---|---|---|
| M00 | Preserve learner data and mastery integrity | Not started |
| M01 | Eliminate blank lesson runtime state | Reproduction required |
| M02 | Story content/load contract and completion ownership | Not started |
| M03 | Sentence SRS selection | Not started |
| M04 | Theme, navigation feedback, localization, responsive UX | Not started |
| M05 | Chapter content, PUA inventory, biome assets | Editorial/asset decisions required |
| M06 | Safe errors, backup restore report, flashcard consistency | Not started |
| M07 | Optional product exploration | Deferred pending approval |
| M08 | Release build and regression sign-off | Blocked on toolchain and P1/P2 closure |

See `DEVELOPMENT_BACKLOG.md` for task-level sequencing, dependencies, and parallelism rules.

---

## 5. Recommended immediate sequence

1. AUD-001 — Wire legacy sentence reconciliation safely.
2. AUD-002 — Stop reading mastery from opening a reference.
3. AUD-003 — Separate handwriting skip from validated writing mastery.
4. AUD-004 — Reproduce and fix blank lesson content.
5. AUD-005/AUD-006 — Validate playable story content and centralize node completion.
6. AUD-008 — Complete dark-theme semantic text styles.
7. AUD-007 — Make sentence review schedule-aware.
8. AUD-009/AUD-010 — Fix lock feedback and Tone Studio layout/localization.
9. AUD-011–AUD-015 — Complete content, assets, error, and backup work.
10. AUD-021 — Full regression/release sign-off.

Do not start optional image or speaking features before the integrity and release gates are met.

---

## 6. Completed audit deliverables

Created under `docs/`:

- `AUDIT_REPORT.md`
- `UI_UX_AUDIT.md`
- `BUG_REGISTER.md`
- `FEATURE_ROADMAP.md`
- `DEVELOPMENT_BACKLOG.md`
- `IMPLEMENTATION_RULES.md`
- `TESTING_STRATEGY.md`
- `DESIGN_SYSTEM.md`
- `PROJECT_STATUS.md`
- `AUDIT_INDEX.md`

Updated in the project root:
- `MASTER_APP_SPECIFICATION.md` — current-snapshot audit addendum.
- `README.md` — project documentation index.

The source implementation, generated files, database, JSON content, dependencies, build workflows, and release configuration were not changed by this audit.

---

## 7. Verification status and limitations

### Performed
- ZIP archive extracted and file tree inspected.
- Existing Markdown documents read, including canonical specification, implementation plan, agents rules, and previous baseline.
- Current source paths inspected for the issues listed in the bug register.
- Chapter and story JSON parsed for counts, completeness, and repeated content.
- Replacement video inspected by timestamp and selected frames.
- Documentation package authored from these observations.

### Not performed
- Flutter/Dart build, analyzer, or tests (executables unavailable in audit environment).
- APK installation or interactive runtime reproduction.
- Dynamic performance profiling.
- Dependency vulnerability scan or penetration test.
- Thai linguistic, tone-rule, and stroke-order editorial sign-off.
- Tablet, landscape, screen-reader, and large-text manual testing.

### Release readiness

**NOT VERIFIED — NOT READY TO SIGN OFF**

This is an audit disposition, not a claim that the application cannot run. Release readiness must be decided only after P1 work, the agreed P2 gate, actual build/tests, and manual device verification are complete


# PROJECT_STATUS.md — Current Condition, Risk Register & Release Readiness

> **Note:** This document updates and supersedes `IMPLEMENTATION.md` and `LLM_TASKS_BACKLOG.md`.

## 1. Current Project Condition Summary
- **Curriculum & Assets**: **100% Complete (80/80 Chapters Bundled).** `assets/chapters/chapter_01.json` through `chapter_80.json`, `assets/script_curriculum.json`, and `assets/story_curriculum.json` are present in the repository archive.
- **Core Services & Database**: **90% Complete.** Drift SQLite v6 schema (`app_database.dart`), SM-2 scheduling (`sm2_scheduler.dart`), streak tracking (`streak_service.dart`), audio caching (`audio_cache_manager.dart`), and cloud backup (`cloud_backup_service.dart`) are implemented and covered by unit tests.
- **Gamified UI ("Cesta Kamzíka")**: **75% Complete (Blocked by 4 P0 and 6 P1 bugs).** The 3-tab `HomeScreen`, `AdventureMapTabWidget`, `AlphabetStudioTabWidget`, `GameLessonScreen`, `KamzikMascotWidget`, `WorldSceneryPainter`, and all 6 mini-games exist in `lib/ui/`, but suffer from gesture arena conflicts, viewport overflows, scrambled X-Ray Thai rendering, and progress persistence bugs identified during device testing.

---

## 2. Completed Work Inventory
- [x] Full 80-chapter vocabulary and sentence JSON generation with spaced phonetics (`czph`/`skph`) and `syllables` breakdown arrays.
- [x] Removal of 30 temporary `patch_*.dart` scripts from the repository root.
- [x] Extraction of Riverpod ViewModels (`home_view_model.dart`, `study_view_model.dart`, `smart_study_view_model.dart`, `game_lesson_view_model.dart`).
- [x] Creation of `WelcomeSplashScreen`, redesigned 4-slide `OnboardingScreen`, and `tools/bump_version.dart`.
- [x] Implementation of `ToneStudioScreen` (`tone_rule_matrix_widget.dart`, `tone_rule_calculator_interactive_widget.dart`) and story/dialogue widgets (`multi_turn_dialogue_runner.dart`, `memory_echo_sheet.dart`, `npc_rapport_sheet.dart`, `travel_journal_sheet.dart`).
- [x] 45 automated unit, migration, and widget test files under `test/`.

---

## 3. Outstanding Work & Milestone Execution Sequence
All remaining work is organized into **32 implementation-ready tasks** across **9 sequential milestones** in `DEVELOPMENT_BACKLOG.md`:

| Milestone | Focus Area | Task IDs | Task Count | Status |
| :--- | :--- | :--- | :--- | :--- |
| **`M00`** | Critical Stability, Gesture Arena & Layout Blockers (P0) | `TRC-001`, `LES-001`, `MAP-001`, `MAP-002`, `REL-001` | 5 | **Next Up (Immediate)** |
| **`M01`** | Architecture Consolidation, Widget Dedup & PUA Cleanup | `ARC-001`, `ARC-002`, `ARC-003` | 3 | Pending `M00` |
| **`M02`** | Design System Tokens, Dark Mode Parity & WCAG 2.1 AA | `DES-001`, `DES-002`, `DES-003` | 3 | Pending `M01` |
| **`M03`** | Core UX, TTS Auto-Play Lifecycle & Batch Queue Pacing | `AUD-001`, `AUD-002`, `ONB-001`, `QUE-001` | 4 | Pending `M02` |
| **`M04`** | Syllable X-Ray Unicode Fix, Vowel Compass & Stroke Guides | `XRY-001`, `LEG-001`, `TRC-002`, `GAM-001`, `GAM-002` | 5 | Pending `M03` |
| **`M05`** | OBEC 4-Stage Pedagogy, Look-Alikes, Tone & Story Wiring | `PED-001`, `PED-002`, `PED-003`, `PED-004`, `PED-005` | 5 | Pending `M04` |
| **`M06`** | Version-Aware DB Seeding & `RepaintBoundary` Optimization | `PRF-001`, `PRF-002` | 2 | Pending `M05` |
| **`M07`** | Service, ViewModel & `360x640` Viewport Regression Tests | `TST-001`, `TST-002`, `TST-003` | 3 | Pending `M06` |
| **`M08`** | Auto-Versioning Verification & Final Release Gate | `REL-002`, `REL-003` | 2 | Pending `M07` |

---

## 4. Major Risks & Mitigations
1. **Risk — Agent Context Loss / Destructive Git Resets During Multi-File Edits**:
   - *Mitigation*: Enforce `IMPLEMENTATION_RULES.md` Section 1: mandatory `git commit` after every single backlog task and strict prohibition of `git reset --hard`, `git stash`, or `git clean`.
2. **Risk — Narrow Screen `RenderFlex` Overflows on Verbose Slovak/Czech Translations**:
   - *Mitigation*: Enforce `TST-003` (`360x640` portrait viewport widget tests) and wrap all card bodies in `SingleChildScrollView` with pinned bottom action bars.
3. **Risk — Missing Local `th-TH` TTS Voice on User Devices**:
   - *Mitigation*: `AUD-002` adds `TtsService.isThaiVoiceAvailable()` and a one-tap `"Otestovať thajský hlas"` diagnostic button in Settings (`AboutScreen`).

---

## 5. Release Readiness Checklist
- [ ] All 5 `M00` P0 blocker tasks (`TRC-001`, `LES-001`, `MAP-001`, `MAP-002`, `REL-001`) merged and verified.
- [ ] `SyllableXrayWidget` renders valid Thai Unicode order (`ไม่`, `เป็น`, `ไร`) with zero `(implicit` leakage (`XRY-001`).
- [ ] `SyllableLegoGame` renders dynamic spatial slots with tap-to-undo (`LEG-001`).
- [ ] `CharacterTracingWidget` locks parent scrolling and renders accurate per-glyph stroke arrows (`TRC-001`, `TRC-002`).
- [ ] `flutter analyze` passes with **0 errors and 0 warnings**.
- [ ] `flutter test` passes **100%** across all unit, ViewModel, and `360x640` widget test suites.
- [ ] `flutter build apk --release` succeeds and renders all 3 tabs identically to debug mode..
