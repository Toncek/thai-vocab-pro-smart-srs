# Application Audit Documentation Index

**Project:** Thajčina / Thai Vocab Pro  
**Audit snapshot:** 12 November 2026  
**Inputs:** Source ZIP and replacement usage video `1000118072.mp4`

This index is the entry point for the audit and implementation package. Read in the following order.

## 1. Audit and evidence

| Document | Purpose |
|---|---|
| [`AUDIT_REPORT.md`](AUDIT_REPORT.md) | Executive assessment, architecture map, video findings, functional/technical findings, security/performance/test limits, recommended sequence |
| [`UI_UX_AUDIT.md`](UI_UX_AUDIT.md) | Screen-by-screen usability and visual audit, contrast, typography, layout, interaction and accessibility |
| [`BUG_REGISTER.md`](BUG_REGISTER.md) | Unique issue IDs, priority, confidence, evidence, affected files, cause, fix, reproduction and verification |
| [`FEATURE_ROADMAP.md`](FEATURE_ROADMAP.md) | Essential, recommended, and optional product improvements with dependencies and acceptance criteria |

## 2. Execution

| Document | Purpose |
|---|---|
| [`DEVELOPMENT_BACKLOG.md`](DEVELOPMENT_BACKLOG.md) | Canonical audit-remediation task list AUD-001–AUD-021, implementation instructions, acceptance criteria, dependencies and milestone order |
| [`IMPLEMENTATION_RULES.md`](IMPLEMENTATION_RULES.md) | Project-specific rules for coding agents, architecture, migrations, SRS, story, UI, accessibility, errors, and testing |
| [`TESTING_STRATEGY.md`](TESTING_STRATEGY.md) | Unit, integration, widget, migration, manual/device, performance and release test plan |
| [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) | Existing palette, semantic token mapping, typography, spacing, components, interaction states and accessibility rules |
| [`PROJECT_STATUS.md`](PROJECT_STATUS.md) | Current audit snapshot, issue totals, milestone status, limitations and release readiness disposition |

## 3. Existing canonical project documents

These existing files remain authoritative for their original scope; the audit does not replace them.

| Existing file | Authority |
|---|---|
| [`../MASTER_APP_SPECIFICATION.md`](../MASTER_APP_SPECIFICATION.md) | Canonical product and architecture specification; see the new audit addendum at the top for current snapshot facts |
| [`../IMPLEMENTATION.md`](../IMPLEMENTATION.md) | Story-upgrade architecture and phased implementation plan |
| [`../LLM_TASKS_BACKLOG.md`](../LLM_TASKS_BACKLOG.md) | Existing T01–T10 story-upgrade execution backlog |
| [`../AGENTS.md`](../AGENTS.md) | Shared coding-agent operating rules and constraints |
| [`../STORY_CURRICULUM_DESIGN.md`](../STORY_CURRICULUM_DESIGN.md) | Narrative world, acts, characters, and curriculum design |
| [`STORY_UPGRADE_BASELINE.md`](STORY_UPGRADE_BASELINE.md) | Historical T01 baseline; describes an earlier v5 snapshot and must not be treated as the current v6 implementation report |
| [`DRAFT_CONTENT_PROPOSALS.md`](DRAFT_CONTENT_PROPOSALS.md) | Draft material only; not Thai editorial approval |

## 4. How to use the package

1. Read `AUDIT_REPORT.md` and `BUG_REGISTER.md`.
2. Read `UI_UX_AUDIT.md` and `DESIGN_SYSTEM.md` before UI changes.
3. Read `IMPLEMENTATION_RULES.md` before assigning coding agents.
4. Execute one task at a time from `DEVELOPMENT_BACKLOG.md`.
5. Use `TESTING_STRATEGY.md` to validate each change and the final release.
6. Keep `PROJECT_STATUS.md` and issue dispositions up to date after each milestone.
7. Do not use the previous v5 baseline as evidence of current v6 build/test status.

## 5. Audit scope disclaimer

This package combines source-level inspection and observation of the supplied usage video. Runtime build/tests, APK installation, performance profiling, security penetration testing, and Thai editorial certification were not performed in the audit environment. See `AUDIT_REPORT.md` for the complete limitations.
