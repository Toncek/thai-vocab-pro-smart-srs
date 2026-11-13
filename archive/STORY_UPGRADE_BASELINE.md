# STORY_UPGRADE_BASELINE.md — Historical Pre-Migration v5 Snapshot

> **STATUS: NON-AUTHORITATIVE HISTORICAL ARCHIVE**  
> **Archived:** 2026-11-13 (moved from `docs/STORY_UPGRADE_BASELINE.md` during Documentation V2.0 consolidation)  
> **Snapshot Context:** Pre-T01..T10 Story Upgrade baseline recorded against Drift `schemaVersion == 5` and `kCurrentContentVersion == "1.0.3"` before commits `80f810f`..`e93e223` upgraded the app to `schemaVersion == 6` and `"2.0.0"`.

**Do NOT use this file as current technical documentation.**  
For current verified architecture and implementation status, see [IMPLEMENTATION.md](../IMPLEMENTATION.md) and [PROJECT_STATUS.md](../PROJECT_STATUS.md).

---

## Original V1 Snapshot Content (Preserved for Historical Traceability)

### Baseline Verification (2026-11-11, pre-T01)
- Drift schema at snapshot time: `schemaVersion == 5` (`Chapters`, `Words`, `CardProgress`, `Sentences`)
- Seed version at snapshot time: `kCurrentContentVersion = "1.0.3"`
- Legacy tests baseline: 48 tests passing (`flutter analyze` 0 issues at snapshot time).
- Pre-T01 defects captured here (`wordIntro` unrendered, duplicate 260-word `words`/`sentences` tables, placeholder sentence seed data across Chapters 3–80, empty node 3 `StoryEncounterGame`, binary chapter lock checks) were addressed by the T01–T10 commit series (`80f810f`..`e93e223`) and subsequently audited in [AUDIT_REPORT.md](../AUDIT_REPORT.md) and [BUG_REGISTER.md](../BUG_REGISTER.md).

*(Full verbatim snapshot preserved in [v1_backup_2026-11-13/docs/STORY_UPGRADE_BASELINE.md](v1_backup_2026-11-13/docs/STORY_UPGRADE_BASELINE.md).)*
