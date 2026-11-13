# Thajčina (`com.thajcina`)

> **Document Version:** 2.0  
> **Status:** Active (Canonical Entry Point)  
> **Owner:** Project Documentation Index  
> **Last Audited:** 2026-11-13 (verified against commit `5d1e77f`)  
> **App Package / Version:** `thajcina` `1.0.0+3` (`pubspec.yaml`) · Dart SDK `>=3.4.3 <5.0.0` · Drift DB `schemaVersion = 6` · Content Version `"2.0.0"`

Offline-first Slovak (`sk` / `skph`) and Czech (`cs` / `czph`) Thai vocabulary, script, tone, and situational story learning app built with Flutter, Riverpod, Drift SQLite, and offline TTS. All 80 curriculum chapters are configured as **100% free (`AccessTier.free`)**.

---

## Documentation System V2.0 Map

Each topic in this repository has **one canonical owner**. Do not duplicate rules, bug IDs, or task backlogs across multiple files.

### 1. Product & Engineering Specifications
- [MASTER_APP_SPECIFICATION.md](MASTER_APP_SPECIFICATION.md) — Canonical product vision, pedagogy loop, access policy, functional modules, and implemented-vs-planned baseline.
- [STORY_CURRICULUM_DESIGN.md](STORY_CURRICULUM_DESIGN.md) — Canonical 80-chapter / 8-act / 9-NPC narrative bible plus verified asset completeness status.
- [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) — Canonical visual tokens (`#00897B` Teal primary), Thai `Sarabun` typography, dark/light theme contracts, WCAG & small-viewport (`360x640`) rules.
- [IMPLEMENTATION.md](IMPLEMENTATION.md) — Canonical technical architecture, startup flow, Drift `schemaVersion = 6` schema, services, and T01–T10 historical implementation status.
- [TESTING_STRATEGY.md](TESTING_STRATEGY.md) — Canonical QA gates, test inventory (`223` tests across `45` files), CI/CD workflows, and regression requirements.

### 2. Project Health, Audits & Execution Backlog
- [PROJECT_STATUS.md](PROJECT_STATUS.md) — Executive milestone status (`M00`–`M08`), verified build/test health, and release readiness verdict.
- [AUDIT_INDEX.md](AUDIT_INDEX.md) — Navigation hub across current audit, UI/UX, bug, and migration artifacts.
- [AUDIT_REPORT.md](AUDIT_REPORT.md) — Synthesized engineering, runtime, UI/UX, and security audit findings.
- [UI_UX_AUDIT.md](UI_UX_AUDIT.md) — Screen-by-screen UI/UX findings (verified fixed vs. still open).
- [BUG_REGISTER.md](BUG_REGISTER.md) — Single authoritative bug register (`BUG-001`..`BUG-032`) separating active defects from verified fixes.
- [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) — Single authoritative backlog of remaining tasks (`TASK-001`..`TASK-027`).
- [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md) — Strategic release milestones (`M00`–`M08`) and planned feature epics mapped to backlog tasks.

### 3. AI Agent Governance & Execution
- [AGENTS.md](AGENTS.md) — Shared rules for Antigravity (`agy`) & Codex (`codex`), git safety rules, build/test commands, and agent allocation.
- [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) — Strict Flutter/Dart, Drift, Thai script Unicode, gesture, and UI safety coding rules.
- [LLM_TASKS_BACKLOG.md](LLM_TASKS_BACKLOG.md) — Execution playbook and prompt templates pointing to `TASK-xxx` in `DEVELOPMENT_BACKLOG.md`.
- [GEMINI.md](GEMINI.md) · [CLAUDE.md](CLAUDE.md) — Tool-specific pointer files deferring to `AGENTS.md`.

### 4. Supporting Artifacts & Migration Reports
- [docs/DRAFT_CONTENT_PROPOSALS.md](docs/DRAFT_CONTENT_PROPOSALS.md) — Uncommitted draft narrative & content proposals (non-authoritative until integrated into `assets/`).
- [docs/PUA_GLYPH_REPORT.json](docs/PUA_GLYPH_REPORT.json) — Machine-verified inventory of 33 Private-Use Area (`U+F706`, etc.) glyphs across `assets/chapters/*.json` (required by `test/curriculum_content_validator_test.dart`).
- [archive/STORY_UPGRADE_BASELINE.md](archive/STORY_UPGRADE_BASELINE.md) — Archived pre-migration v5 snapshot (non-authoritative).
- [archive/v1_backup_2026-11-13/README.md](archive/v1_backup_2026-11-13/README.md) — Full recoverable backup of pre-V2.0 documentation.
- [DOCUMENTATION_V2_MIGRATION_REPORT.md](DOCUMENTATION_V2_MIGRATION_REPORT.md) · [DOCUMENTATION_V2_MIGRATION_MAP.md](DOCUMENTATION_V2_MIGRATION_MAP.md) · [DOCUMENTATION_V2_HEALTH_REPORT.md](DOCUMENTATION_V2_HEALTH_REPORT.md) — V2.0 audit and migration traceability reports.

---

## Development Quickstart

### Prerequisites
- Flutter stable SDK (`>=3.4.3 <5.0.0` Dart)
- On Linux desktop test hosts where Drift/SQLite looks for `libsqlite3.so`: ensure `libsqlite3.so` is reachable on `LD_LIBRARY_PATH` (e.g., symlink `/usr/lib/x86_64-linux-gnu/libsqlite3.so.0` into a temp directory passed via `LD_LIBRARY_PATH`).

### Essential Commands
```bash
# Install dependencies
flutter pub get

# Generate Drift / Riverpod / Freezed files when modifying annotated sources
dart run build_runner build --delete-conflicting-outputs

# Static analysis (must report 0 issues)
flutter analyze

# Full unit & widget test suite
flutter test

# Bump build/app version in pubspec.yaml
dart run tools/bump_version.dart [major|minor|patch|build]
```

### CI/CD Workflows
- [.github/workflows/ci.yml](.github/workflows/ci.yml) — Runs `flutter analyze` and `flutter test` on pull requests (`main`/`master`) and manual dispatch.
- [.github/workflows/build-apk.yml](.github/workflows/build-apk.yml) — Android release/debug APK build workflow.
- [.github/workflows/cleanup-artifacts.yml](.github/workflows/cleanup-artifacts.yml) — GitHub Actions artifact retention cleanup.
