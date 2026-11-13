# DOCUMENTATION_V2_MIGRATION_REPORT.md — Thajčina Documentation Consolidation Report

> **Document Version:** 2.0  
> **Status:** Active (Migration Deliverable B)  
> **Owner:** Principal Documentation Architect  
> **Completed:** 2026-11-13  
> **Recoverable V1 Backup:** [archive/v1_backup_2026-11-13/README.md](archive/v1_backup_2026-11-13/README.md)

---

## 1. Executive Summary

Prior to this migration, the repository accumulated **three overlapping documentation generations** across 18 root Markdown files (`6,642` lines) and supporting files (`docs/`, dot-rules):
1. **Gen 1 (`T01`–`T10` Story Upgrade Specs, Nov 11):** Preserved outdated `schemaVersion == 5` and `kCurrentContentVersion == "1.0.3"` baselines even after commits `80f810f`..`e93e223` upgraded the codebase to Drift v6 and `"2.0.0"`.
2. **Gen 2 (Audit A, Nov 12):** Authored an audit suite containing broken `../` cross-links (as if living in `docs/`) and referenced files/sections that had already changed in subsequent fix commits (`e07ce22`).
3. **Gen 3 (Audit B, Nov 13 — `508fbb2` / `5d1e77f`):** Concatenated a complete second audit directly onto the bottom of 10 root `.md` files (`AUDIT_REPORT.md`, `BUG_REGISTER.md`, `DESIGN_SYSTEM.md`, `DEVELOPMENT_BACKLOG.md`, `FEATURE_ROADMAP.md`, `IMPLEMENTATION.md`, `IMPLEMENTATION_RULES.md`, `LLM_TASKS_BACKLOG.md`, `PROJECT_STATUS.md`, `UI_UX_AUDIT.md`), producing colliding `BUG-001..015` IDs, competing task lists (`AUD-001..021` vs. `TRC-001..REL-003` vs. `T01..T10`), and contradictory engineering rules.

**Documentation System V2.0** establishes a single source of truth with strict topic ownership, zero colliding IDs, verified source/toolchain grounding (`flutter analyze` `0` issues; `223/223` tests passing across `45` files), and an explicit distinction between verified-implemented code, open defects, unverified runtime claims, and future roadmap items.

---

## 2. Original Documentation Inventory & Actions

- **Total primary files inspected:** `18` root `.md` files
- **Supporting files inspected:** `5` (`docs/STORY_UPGRADE_BASELINE.md`, `docs/DRAFT_CONTENT_PROPOSALS.md`, `docs/PUA_GLYPH_REPORT.json`, `.antigravityrules`, `.cursorrules`)
- **Pre-migration backup created at:** `archive/v1_backup_2026-11-13/` (all 23 files copied preserving directory layout before edits)

| File | Original Problem | V2.0 Action |
|---|---|---|
| `README.md` | Default Flutter `"A new Flutter project"` stub | **Rewrote** as project quickstart, CI guide, and V2.0 doc map |
| `AGENTS.md` | Contained duplicated `"Additional project guidance consolidated from editor rules"` block repeating git rules verbatim | **Rewrote / Consolidated** as single governance & git safety owner |
| `GEMINI.md` / `CLAUDE.md` | Minimal pointers lacking V2.0 doc paths | **Updated** cleanly as minimal pointers to `AGENTS.md` + `IMPLEMENTATION_RULES.md` |
| `IMPLEMENTATION_RULES.md` | Doubled file; Audit B section forced automatic `git commit` after every task (violating `AGENTS.md`) & cited deleted `build-mobile.yml` | **Rewrote** code/Thai-script/UI safety rules; deferred git rules to `AGENTS.md` |
| `MASTER_APP_SPECIFICATION.md` | Outdated `schemaVersion == 5` baseline & monetisation tiers conflicting with 100% free decision | **Rewrote** against live v6/`"2.0.0"` codebase and 100% free `ChapterAccessService` contract |
| `DESIGN_SYSTEM.md` | Doubled file; Teal `#00897B` contradicted Audit B `#0284C7` | **Rewrote** enforcing `#00897B` (`AppTheme.primary`), `Sarabun` spacing, dark-mode `TextTheme` & WCAG tokens |
| `STORY_CURRICULUM_DESIGN.md` | Presented 80-chapter design without asset completeness reality check | **Updated header + added Verified Asset Status section** preserving all 80 chapters |
| `IMPLEMENTATION.md` | Doubled file mixing stale T01–T10 v5 steps with Audit B snippet | **Rewrote** canonical technical architecture + accurate `T01`–`T10` status matrix |
| `TESTING_STRATEGY.md` | Referenced `build-mobile.yml` and lacked live 223-test / SQLite Linux baseline | **Rewrote** with verified `223/223` baseline, `ci.yml`/`build-apk.yml`, and gap list |
| `PROJECT_STATUS.md` | Doubled file (`0 P0` vs `4 P0`) | **Rewrote** with single reconciled executive status & live metrics |
| `AUDIT_INDEX.md` | Broken `../` and missing `docs/` links | **Rewrote** with verified root/archive/docs links |
| `AUDIT_REPORT.md` | Missing Audit A body (header-only) + pasted Audit B footer | **Rewrote** synthesizing both audits reconciled against live code |
| `UI_UX_AUDIT.md` | Doubled screen audit mixing fixed issues with open issues | **Rewrote** separating verified fixes from still-open screen issues |
| `BUG_REGISTER.md` | Colliding `BUG-001..015` across two stacked registers (`38` raw entries) | **Rewrote** into collision-free `BUG-001`..`BUG-033` (Active vs. Verified Fixed) |
| `DEVELOPMENT_BACKLOG.md` | `1,488`-line doubled backlog (`AUD-*` + `TRC-*..REL-*`) | **Rewrote** into `27` structured Sec 6.1 tasks (`TASK-001`..`TASK-027`) + Retired log |
| `LLM_TASKS_BACKLOG.md` | Competing Gen 1 `T01..T10` checklist + second 32-task index | **Rewrote** strictly as execution playbook pointing to `DEVELOPMENT_BACKLOG.md` |
| `FEATURE_ROADMAP.md` | Doubled file with `E1–F2` + `FEAT-001–006` | **Rewrote** mapped cleanly to `M00`–`M08` and `TASK-xxx` IDs |
| `docs/STORY_UPGRADE_BASELINE.md` | Historical pre-T01 `schemaVersion == 5` snapshot sitting in `docs/` | **Archived** to `archive/STORY_UPGRADE_BASELINE.md` with non-authoritative banner |
| `docs/DRAFT_CONTENT_PROPOSALS.md` | Cited legacy `LLM_TASKS_BACKLOG.md (T02)` | **Updated ref** to `DEVELOPMENT_BACKLOG.md` (`TASK-009`, `TASK-016`), kept marked Draft |

---

## 3. Contradictions Resolved

1. **Primary Brand Color (`#00897B` vs `#0284C7`):** Verified `AppTheme.primary = Color(0xFF00897B)` in `lib/ui/theme/app_theme.dart`; retired Audit B `#0284C7`.
2. **Git Commit Authority (`AGENTS.md` vs `IMPLEMENTATION_RULES.md`):** Enforced `AGENTS.md` rule ("commit only when the user authorizes it"); removed Audit B's mandatory post-task `git commit` instruction.
3. **Chapter Monetization (`MASTER_APP_SPECIFICATION.md` vs `ChapterAccessService`):** Confirmed app is 100% free (`AccessTier.free`); recorded V1 billing tiers as superseded and tracked removal of dormant `PaywallScreen`/`about_screen.dart:876` routes in `TASK-020`.
4. **CI Workflow Names (`build-mobile.yml` vs `ci.yml` + `build-apk.yml`):** Updated all docs to actual workflows in `.github/workflows/`.
5. **Bug & Task Counts (`0 P0 / 6 P1` vs `4 P0 / 6 P1`):** Reconciled via direct source inspection -> **`3` Open/Investigate P0, `8` Open P1, `10` Open P2, `2` Open/Investigate P3** plus **`10` Verified Fixed** defects.
6. **`SyllableLegoGame` Current State:** Verified Spatial Compass (`_buildSpatialCompass` at `:210`) and tap-to-undo (`:366-377`) ARE already implemented; narrowed remaining defect `BUG-009`/`TASK-005` cleanly to multi-syllable `1/N` stepping + accessibility/dark-mode polish.
7. **`WordIntroCard` & Map Fixes:** Verified `SingleChildScrollView`, AppBar `IgnorePointer` mascot, `didUpdateWidget` TTS auto-play reset, map counter `learnedCount + learningCount`, stationary `HitTestBehavior.opaque` node taps, and vowel sheet `91px` overflow ARE already fixed in code.

---

## 4. Duplicate Information Eliminated

1. Removed concatenated second documents across **10 root `.md` files**.
2. Eliminated verbatim repetition of Git Checkpointing & Forbidden Git Commands between `AGENTS.md` top/bottom and `IMPLEMENTATION_RULES.md`.
3. Eliminated competing task lists across `DEVELOPMENT_BACKLOG.md` (`AUD-*` + `TRC-*..REL-*`), `LLM_TASKS_BACKLOG.md` (`T01..T10` + 32-task index), `FEATURE_ROADMAP.md` (`E1..F2` + `FEAT-*`), and `PROJECT_STATUS.md`.
4. Unified overlapping bug definitions (`BUG-003` + `TRC` tracing, `BUG-014` + `BUG-014` PUA glyphs, `BUG-019` + `BUG-011` duplicates, `BUG-011` + `BUG-010` Slovak strings).
5. Replaced duplicated design/test checklists across `IMPLEMENTATION_RULES.md`, `DESIGN_SYSTEM.md`, `TESTING_STRATEGY.md`, and `UI_UX_AUDIT.md` with cross-references to canonical owners.

---

## 5. Completed Work Retired & Backlog Consolidation Summary

- **Verified Fixed Bugs Closed (`10`):** `BUG-024`..`BUG-033` (startup reconciliation, sheet auto-mastery, tracing scroll-lock/skip/`อ` carrier, `WordIntroCard` overflow/mascot unblock, map counter/trophies, `SyllableXrayWidget` Thai Unicode order, stationary node hit-test, TTS `didUpdateWidget` lifecycle, vowel sheet `91px` overflow, 4-way partition).
- **Verified Completed V1 Tasks Graduated (`16`):** `AUD-001`, `AUD-002`, `TRC-001`, `LES-001`, `MAP-001`, `MAP-002`, `DES-003` (layout), `AUD-001`/`AUD-002` (TTS/voice diagnostic), `ONB-001`, `QUE-001`, `XRY-001`, `GAM-002`, `T01`, `T03`, `T04`.
- **Canonical Remaining Tasks (`27`):** `TASK-001`..`TASK-027` structured per Section 6.1 in [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md).

---

## 6. Unresolved Questions & Remaining Risks

1. **Android Release APK Runtime Parity (`BUG-003`, `BUG-022`):** Needs real-device `flutter build apk --release` test (`TASK-027`) because desktop unit/static checks cannot verify release APK rendering or `DEBUG` banner behavior.
2. **Thai Native Linguistic Sign-Off (`TASK-009`, `TASK-016`, `TASK-017`):** `319` empty story scenes, Chapter `23` (`2` words), `7` chapters' generic sentences, and `33` PUA glyphs require qualified Thai editorial review before release authoring.
3. **Biome Art Strategy (`TASK-018`):** Product owner should confirm whether to add bundled biome raster/SVG assets or remove asset paths cleanly in favor of procedural `WorldSceneryPainter` themes.
4. **Linux Test Environment Footnote:** Local `flutter test` required `libsqlite3.so` symlinked via `LD_LIBRARY_PATH`; documented explicitly in [TESTING_STRATEGY.md](TESTING_STRATEGY.md).
