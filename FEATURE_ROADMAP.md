# FEATURE_ROADMAP.md — Thajčina Strategic Product & Release Roadmap

> **Document Version:** 2.0  
> **Status:** Active (Canonical Strategic Roadmap — NOT an execution backlog)  
> **Owner:** Product & Technical Leads  
> **Last Audited:** 2026-11-13  
> **Execution Backlog Owner:** [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) *(every roadmap item executes exclusively via `TASK-xxx` IDs there)*

---

## 1. Strategic Sequencing Rule

1. **Stabilize Before Expanding:** Release blockers (`M00`–`M06`: runtime error safety, dark-mode WCAG contrast, story content population, PUA cleanup, localization, and test coverage) take strict priority over optional feature enhancements (`M07` optional).
2. **Preserve Zero-Paywall Guarantee:** All roadmap waves apply to the 100% free offline experience.

---

## 2. Release & Consolidation Epics (`M00`–`M08`)

| Wave / Milestone | Strategic Theme | Legacy Audit Epics Consolidated | Linked Backlog Tasks |
|---|---|---|---|
| **M00: Foundation & Data Safety** | Trustworthy script mastery, non-destructive backup restore, manual curriculum re-sync | Audit A `E1`, `E2` (mostly done), `R7` | `TASK-001`, `TASK-002`, `TASK-003` |
| **M01: Lesson Stability & Fluency** | Eliminate blank fallbacks/raw errors, multi-syllable `1/N` Syllable Forge (`FEAT-002` finish), match balance | Audit A `E5`, Audit B `FEAT-002` | `TASK-004`, `TASK-005`, `TASK-006` |
| **M02: Story World Completeness** | Centralize node completion, startup story validation, author Chapters 1–80 narrative scenes (`FEAT-006` scale-out) | Audit A `E3`, Audit B `FEAT-006` | `TASK-007`, `TASK-008`, `TASK-009` |
| **M03: Adaptive SRS & OBEC Script Progression** | Schedule-aware sentence SRS, OBEC 4-stage gating (`FEAT-001`), Stage 3+ tap-to-peek quizzes (`FEAT-004`), embedded Tone Calculator (`FEAT-005`) | Audit A `E4`, Audit B `FEAT-001`, `FEAT-003`, `FEAT-004`, `FEAT-005` | `TASK-010`, `TASK-011`, `TASK-012` |
| **M04: Inclusive Design & Localization** | Complete dark-mode typography & WCAG contrast (`#00897B` Teal + Traiyang `ThemeExtension`), scoped map notices, full `sk`/`cz`/`en` localization | Audit A `R1`, `R2`, `R3` | `TASK-013`, `TASK-014`, `TASK-015` |
| **M05: Linguistic & Content Quality** | Expand Ch23, diversify 7 chapters' repeated sentences, eliminate 33 PUA glyphs, resolve 8 biome backdrops | Audit A `R4`, `R5`, `R6` | `TASK-016`, `TASK-017`, `TASK-018` |
| **M06: Architectural Hygiene & Speed** | Single flashcard/widget tree, remove dormant paywall routes, isolate custom painters in `RepaintBoundary` | Audit A `R8` | `TASK-019`, `TASK-020`, `TASK-021` |
| **M07: QA Depth & Future Product Ideas** | Full ViewModel/service/360x640 test gates; post-V2 exploration: illustrated vocabulary reference (`F1`) & optional speaking practice (`F2`) | Audit A `F1`, `F2` | `TASK-022`..`TASK-026` |
| **M08: Release Parity & Sign-Off** | On-device release APK verification (`ci.yml` + `build-apk.yml`), zero `DEBUG` banner check, final sign-off | Audit A `AUD-021`, Audit B `REL-001`..`REL-003` | `TASK-027` |

---

## 3. Recently Landed Milestones (Historical Achievements — Verified in Code)

- **V2 Schema & Legacy Reconciliation (`E2` / `T03–T04`):** Drift `schemaVersion = 6`, `"2.0.0"` sync, and startup `reconcileLegacySentences()`.
- **Core Mini-Game Upgrades (`FEAT-002` / `FEAT-003` / `FEAT-006` Foundations):** Spatial Compass + tap-to-undo in `SyllableLegoGame`, `SyllableXrayWidget` Unicode rendering, `lookAlike` groupings, tracing scroll-lock + `อ` carrier, `WordIntroCard` progressive scaffolding, `VictorySummaryWidget` dual-speed audio, `TravelJournalSheet`, `NpcRapportSheet`, and `MemoryEchoSheet`.
