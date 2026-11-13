# DOCUMENTATION_V2_MIGRATION_MAP.md — Complete V1 -> V2.0 Traceability Map

> **Document Version:** 2.0  
> **Status:** Active (Migration Deliverable C)  
> **Owner:** Principal Documentation Architect  
> **Last Audited:** 2026-11-13  
> **V1 Source Backup:** [archive/v1_backup_2026-11-13/README.md](archive/v1_backup_2026-11-13/README.md)

---

## 1. Document-Level Migration Table

| V1 Source File | Disposition | V2.0 Canonical Destination | Notes |
|---|---|---|---|
| `README.md` (16L Flutter template) | **REWRITE** | [README.md](README.md) | Replaced stub with project overview, quickstart, CI links, V2.0 index |
| `AGENTS.md` | **REWRITE / MERGE** | [AGENTS.md](AGENTS.md) | Retained shared agy/codex & git safety rules; removed duplicated editor rules tail |
| `GEMINI.md` | **REWRITE (LIGHT)** | [GEMINI.md](GEMINI.md) | Pointer updated to `AGENTS.md` + `IMPLEMENTATION_RULES.md` + `DEVELOPMENT_BACKLOG.md` |
| `CLAUDE.md` | **REWRITE (LIGHT)** | [CLAUDE.md](CLAUDE.md) | Retained Claude inactive status & canonical V2.0 pointers |
| `IMPLEMENTATION_RULES.md` (A + B) | **REWRITE / MERGE** | [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) | Merged coding/Thai-script/UI guards; removed conflicting auto-commit demand |
| `MASTER_APP_SPECIFICATION.md` | **REWRITE** | [MASTER_APP_SPECIFICATION.md](MASTER_APP_SPECIFICATION.md) | Updated from v5/billing draft to verified v6/`"2.0.0"` & 100% free model |
| `DESIGN_SYSTEM.md` (A + B) | **REWRITE / MERGE** | [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) | Enforced `#00897B` Teal (retired `#0284C7`); consolidated `Sarabun` & WCAG specs |
| `STORY_CURRICULUM_DESIGN.md` | **KEEP + STATUS SYNC** | [STORY_CURRICULUM_DESIGN.md](STORY_CURRICULUM_DESIGN.md) | Preserved full 80-chapter bible; added Sec 0 verified asset reality check |
| `IMPLEMENTATION.md` (Gen1 + B) | **REWRITE / MERGE** | [IMPLEMENTATION.md](IMPLEMENTATION.md) | Consolidated v6 architecture + accurate `T01`–`T10` completion status |
| `TESTING_STRATEGY.md` (A + Sec 11 B) | **REWRITE** | [TESTING_STRATEGY.md](TESTING_STRATEGY.md) | Added live `223/223` test baseline, `ci.yml` ref, service gaps, `360x640` gates |
| `PROJECT_STATUS.md` (A + B) | **REWRITE / MERGE** | [PROJECT_STATUS.md](PROJECT_STATUS.md) | Single reconciled executive summary & `M00`–`M08` snapshot |
| `AUDIT_INDEX.md` | **REWRITE** | [AUDIT_INDEX.md](AUDIT_INDEX.md) | Fixed broken `../` and `docs/` links to V2.0 root/archive paths |
| `AUDIT_REPORT.md` (stub A + B) | **REWRITE / MERGE** | [AUDIT_REPORT.md](AUDIT_REPORT.md) | Rebuilt complete synthesized audit with live code verification table |
| `UI_UX_AUDIT.md` (A + B) | **REWRITE / MERGE** | [UI_UX_AUDIT.md](UI_UX_AUDIT.md) | Consolidated screen-by-screen matrix distinguishing FIXED vs. OPEN |
| `BUG_REGISTER.md` (A `001..023` + B `001..015`) | **REWRITE / MERGE** | [BUG_REGISTER.md](BUG_REGISTER.md) | Eliminated colliding IDs -> unified `BUG-001`..`BUG-033` |
| `DEVELOPMENT_BACKLOG.md` (`AUD-*` + `TRC-*`) | **REWRITE / MERGE** | [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) | Consolidated into `TASK-001`..`TASK-027` + Completed reference table |
| `LLM_TASKS_BACKLOG.md` (`T01..T10` + index) | **REWRITE** | [LLM_TASKS_BACKLOG.md](LLM_TASKS_BACKLOG.md) | Converted into execution playbook + prompt templates (`TASK-001`..`027`) |
| `FEATURE_ROADMAP.md` (`E1..F2` + `FEAT-*`) | **REWRITE / MERGE** | [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md) | Mapped strategic epics `M00`–`M08` strictly to `DEVELOPMENT_BACKLOG.md` |
| `docs/STORY_UPGRADE_BASELINE.md` | **ARCHIVE** | [archive/STORY_UPGRADE_BASELINE.md](archive/STORY_UPGRADE_BASELINE.md) | Preserved v5 pre-T01 snapshot marked NON-AUTHORITATIVE |
| `docs/DRAFT_CONTENT_PROPOSALS.md` | **KEEP (UPDATED REF)** | [docs/DRAFT_CONTENT_PROPOSALS.md](docs/DRAFT_CONTENT_PROPOSALS.md) | Updated backlog reference to `TASK-009` / `TASK-016`; retained Draft notice |
| `docs/PUA_GLYPH_REPORT.json` | **KEEP (UNMODIFIED)** | [docs/PUA_GLYPH_REPORT.json](docs/PUA_GLYPH_REPORT.json) | Required by `test/curriculum_content_validator_test.dart:180` |
| `.antigravityrules` / `.cursorrules` | **KEEP (BACKUP)** | Root hidden rule stubs (untouched) | Preserved as tool loader files pointing to repo rules |

---

## 2. Bug ID Traceability (`BUG-001..023` Audit A & `BUG-001..015` Audit B -> V2.0)

| V1 Audit Origin ID | V2.0 ID | V2.0 Status | Linked Task |
|---|---|---|---|
| Audit A `BUG-001` | `BUG-024` | `FIXED` | *(Retired `AUD-001`)* |
| Audit A `BUG-002` | `BUG-025` | `FIXED` | *(Retired `AUD-002`)* |
| Audit A `BUG-003` | `BUG-026` | `FIXED` (core safeguards) | Residual polish in `TASK-001` |
| Audit A `BUG-004` | `BUG-001` | `OPEN` (`P0`) | `TASK-009` |
| Audit A `BUG-005` | `BUG-004` | `OPEN` (`P1`) | `TASK-013` |
| Audit A `BUG-006` | `BUG-002` | `OPEN` (`P0`) | `TASK-004` |
| Audit A `BUG-007` | `BUG-005` | `OPEN` (`P1`) | `TASK-010` |
| Audit A `BUG-008` | `BUG-006` | `OPEN` (`P1`) | `TASK-007` |
| Audit A `BUG-009` | `BUG-012` | `OPEN` (`P2`) | `TASK-014` |
| Audit A `BUG-010` | `BUG-013` | `OPEN` (`P2`) | `TASK-015` |
| Audit A `BUG-011` | `BUG-014` | `OPEN` (`P2`) | `TASK-015` |
| Audit A `BUG-012` | `BUG-015` | `OPEN` (`P2`) | `TASK-016` |
| Audit A `BUG-013` | `BUG-016` | `OPEN` (`P2`) | `TASK-016` |
| Audit A `BUG-014` | `BUG-011` | `OPEN` (`P1`, merged) | `TASK-017` |
| Audit A `BUG-015` | `BUG-017` | `OPEN` (`P2`) | `TASK-018` |
| Audit A `BUG-016` | `BUG-018` | `OPEN` (`P2`) | `TASK-004` |
| Audit A `BUG-017` | `BUG-007` | `OPEN` (`P1`) | `TASK-008` |
| Audit A `BUG-018` | `BUG-008` | `OPEN` (`P1`) | `TASK-002` |
| Audit A `BUG-019` | `BUG-019` | `OPEN` (`P2`, merged) | `TASK-019` |
| Audit A `BUG-020` | `BUG-022` | `INVESTIGATE` (`P3`) | `TASK-027` |
| Audit A `BUG-021` | `BUG-023` | `OPEN` (`P3`) | `TASK-006` |
| Audit A `BUG-022` | — | Reclassified (`F1` Feature) | `TASK-025` |
| Audit A `BUG-023` | — | Reclassified (`F2` Feature) | `TASK-026` |
| Audit B `BUG-001` | `BUG-026` | `FIXED` | *(Retired `TRC-001`)* |
| Audit B `BUG-002` | `BUG-027` | `FIXED` | *(Retired `LES-001`)* |
| Audit B `BUG-003` | `BUG-028` | `FIXED` | *(Retired `MAP-001`)* |
| Audit B `BUG-004` | `BUG-003` | `INVESTIGATE` (`P0`) | `TASK-027` |
| Audit B `BUG-005` | `BUG-029` | `FIXED` | *(Retired `XRY-001`)* |
| Audit B `BUG-006` | `BUG-009` | `PARTIAL` (`P1`) | `TASK-005` |
| Audit B `BUG-007` | `BUG-031` | `FIXED` | *(Retired Audit B `AUD-001`)* |
| Audit B `BUG-008` | `BUG-030` | `FIXED` | *(Retired `MAP-002`)* |
| Audit B `BUG-009` | `BUG-026` + `BUG-020` | Split (`อ` fixed / stroke paths open) | `TASK-001` |
| Audit B `BUG-010` | `BUG-032` + `BUG-014` | Split (`91px` overflow fixed / l10n open) | `TASK-015` |
| Audit B `BUG-011` | `BUG-019` | `OPEN` (`P2`, merged) | `TASK-019`, `TASK-020` |
| Audit B `BUG-012` | `BUG-033` | `FIXED` | *(Retired `QUE-001`)* |
| Audit B `BUG-013` | `BUG-010` | `OPEN` (`P1`) | `TASK-013` |
| Audit B `BUG-014` | `BUG-011` | `OPEN` (`P1`, merged) | `TASK-017` |
| Audit B `BUG-015` | `BUG-021` | `OPEN` (`P2`) | `TASK-001`, `TASK-022`, `TASK-023` |

---

## 3. Task ID Traceability (`AUD-*`, `TRC-*..REL-*`, `T01..T10` -> V2.0 `TASK-001..027`)

- **Graduated / Retired Completed Tasks:** Audit A `AUD-001`, `AUD-002`; Audit B `TRC-001`, `LES-001`, `MAP-001`, `MAP-002`, `DES-003` (overflow), `AUD-001` (TTS), `AUD-002` (voice test), `ONB-001`, `QUE-001`, `XRY-001`, `GAM-002`, `PED-002`/`PED-005` scaffolding; Gen 1 `T01`, `T03`, `T04`.
- **Active V2.0 Mapping:**
  - `AUD-003` + `TRC-002` + `BUG-015` (buttons) -> `TASK-001`
  - `AUD-015` + `T10` (backup restore) -> `TASK-002`
  - `PRF-001` (UI manual trigger) -> `TASK-003`
  - `AUD-004` + `AUD-014` -> `TASK-004`
  - `LEG-001` (multi-syllable remainder) -> `TASK-005`
  - `AUD-018` + `GAM-001` verification -> `TASK-006`
  - `AUD-006` + `PED-005` (centralization) -> `TASK-007`
  - `AUD-005` + `T05` (load/validate) -> `TASK-008`
  - `T07` remainder + `BUG-004` (319 scenes) -> `TASK-009`
  - `AUD-007` -> `TASK-010`
  - `PED-001` + `FEAT-001` -> `TASK-011`
  - `PED-003` + `PED-004` + `FEAT-004`/`005` -> `TASK-012`
  - `AUD-008` + `DES-001` + `DES-002` -> `TASK-013`
  - `AUD-009` -> `TASK-014`
  - `AUD-010` + `DES-003` (l10n) -> `TASK-015`
  - `AUD-011` + `T02` (Ch23/sentences) -> `TASK-016`
  - `AUD-012` + `ARC-003` -> `TASK-017`
  - `AUD-013` -> `TASK-018`
  - `AUD-016` + `ARC-001` -> `TASK-019`
  - `ARC-002` -> `TASK-020`
  - `PRF-002` -> `TASK-021`
  - `TST-001` -> `TASK-022`
  - `TST-002` -> `TASK-023`
  - `TST-003` -> `TASK-024`
  - `AUD-019` (`F1`) -> `TASK-025`
  - `AUD-020` (`F2`) -> `TASK-026`
  - `AUD-017` + `AUD-021` + `REL-001` + `REL-002` + `REL-003` -> `TASK-027`
