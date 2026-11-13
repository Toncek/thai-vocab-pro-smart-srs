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

This is an audit disposition, not a claim that the application cannot run. Release readiness must be decided only after P1 work, the agreed P2 gate, actual build/tests, and manual device verification are complete.
