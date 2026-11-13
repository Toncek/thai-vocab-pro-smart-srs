# AUDIT_REPORT.md — Consolidated Technical, Runtime & Content Audit Report

> **Document Version:** 2.0  
> **Status:** Active (Canonical Consolidated Audit Synthesis)  
> **Owner:** Principal Software & QA Leads  
> **Last Audited:** 2026-11-13 (reconciling V1 Audit A, V1 Audit B, and live source/toolchain verification at `5d1e77f`)  
> **Related Docs:** [PROJECT_STATUS.md](PROJECT_STATUS.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [UI_UX_AUDIT.md](UI_UX_AUDIT.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## 1. Executive Summary

Thajčina has undergone the structural **Story Upgrade (`T01`–`T10`)** (`schemaVersion = 6`, `kCurrentContentVersion = "2.0.0"`, `partitionFourWay`, `StoryEncounterGame`, `AdventureMapTabWidget`, `AlphabetStudioTabWidget`, `CloudBackupService` v2) plus targeted stabilization commits (`e07ce22`, `87b71dd`). Static analysis (`flutter analyze`) reports **`0` issues**, and **`223/223` tests pass across `45` files**.

Despite strong architectural foundations and a passing unit suite, **the application is NOT yet production-ready for public release**:
- **319 of 320 story scenes (`assets/story_curriculum.json`) remain empty shells** (`BUG-001` / `TASK-009`).
- **Lesson runtime edge states remain fragile** (`SizedBox.shrink()` fallback `BUG-002`, raw `Error: $err` UI leaks `BUG-018`, premature `completeNode()` inside `MultiTurnDialogueRunner` `BUG-006`, non-SRS sentence queuing `BUG-005`).
- **Dark theme & WCAG contrast bugs** (`AppTheme.darkTheme` missing `displayMedium` `BUG-004`, hardcoded `#F57C00`/`Colors.white`/`Colors.grey` tokens `BUG-010`) and **unlocalized Slovak UI strings** (`BUG-014`) persist across key learning views.
- **Release Android APK runtime parity (`BUG-003`, `BUG-022`)** requires direct device verification (`TASK-027`).

---

## 2. Reconciliation of Historical Audits (Audit A vs. Audit B)

Prior V1 documentation stacked two independent audits onto the same files (`commit 5d1e77f`), causing contradictory P0/P1 counts (`0 P0 / 6 P1` in Audit A vs. `4 P0 / 6 P1` in Audit B) and colliding `BUG-001`–`BUG-015` IDs. Direct code inspection on `2026-11-13` established the ground truth:

| Audit Area | Historical V1 Claim | Live Code Verification (`2026-11-13`) | V2.0 Disposition |
|---|---|---|---|
| **Legacy Sentence Startup Reconciliation** | Audit A `BUG-001` (Open P1) | Wired in `lib/main.dart:77-90` (`legacy_sentences_reconciled_v6` + `reconcileLegacySentences`) | **Closed (`BUG-024`)** |
| **Reference Sheet Reading Mastery** | Audit A `BUG-002` (Open P1) | `_markMastered()` removed from `alphabet_studio_tab.dart` | **Closed (`BUG-025`)** |
| **Tracing Scroll Lock, Skip Mastery & `อ` Carrier** | Audit A `BUG-003` + Audit B `BUG-001`/`009` (P0/P1) | Scroll-lock (`NeverScrollableScrollPhysics`), `enableDrag: false`, skip `onAnswer(false)`, `อ` carrier, `calculateStartPoint` all present | **Mostly Closed (`BUG-026`)**; curated per-stroke paths queued (`BUG-020` / `TASK-001`) |
| **`WordIntroCard` 134px Overflow & Mascot Blockage** | Audit B `BUG-002` (P0) | `SingleChildScrollView` + AppBar `IgnorePointer` mascot | **Closed (`BUG-027`)**; dark-mode colors moved to `BUG-010` |
| **Map Counter (`0/30`), Trophies & Node Hit-Test** | Audit B `BUG-003` (P0) & `BUG-008` (P1) | `learnedCount + learningCount`, `${completedNodes.length}`, `Scrollable.ensureVisible`, stationary `HitTestBehavior.opaque`, `IgnorePointer` scenery | **Closed (`BUG-028`, `BUG-030`)** |
| **`SyllableXrayWidget` Unicode & Implicit Leak** | Audit B `BUG-005` (P1) | Uses `s.rawSyllable` via `RichText` + clean `vowelExplanation` | **Closed (`BUG-029`)** |
| **Auto-Play Lifecycle & 4-Way Partition** | Audit B `BUG-007` (P1), `BUG-012` (P2) | `didUpdateWidget` resets `_audioPlayed` + `ValueKey`; `partitionFourWay` used | **Closed (`BUG-031`, `BUG-033`)** |
| **Vowel Sheet `91px` Overflow** | Audit B `BUG-010` (P2) | Fixed via `Column(crossAxisAlignment: CrossAxisAlignment.stretch)` (`alphabet_studio_tab.dart:358-371`) | **Closed (`BUG-032`)** |
| **319 Empty Story Scenes, Blank Fallback, Sentence SRS, Dialogue `completeNode`, Dark `displayMedium`, Silent Backup Catch, PUA Glyphs, Ch23** | Audit A `BUG-004..018` + Audit B `BUG-006`, `011`, `013`, `014` | **Confirmed still present in source/assets** | **Active (`BUG-001`..`BUG-023`)** |
| **Release APK Missing Tabs & `DEBUG` Ribbon** | Audit A `BUG-020`, Audit B `BUG-004` | Cannot verify statically; requires clean release APK device test | **Needs Verification (`BUG-003`, `BUG-022` / `TASK-027`)** |

---

## 3. Verified Strengths

1. **Solid Local Persistence & Non-Destructive Upgrades:** Drift `schemaVersion = 6`, `insertOnConflictUpdate` seeding (`"2.0.0"`), and `reconcileLegacySentences()` protect learner history.
2. **Clean Static & Unit Test Hygiene:** `flutter analyze` passes cleanly (`0` issues); `223` automated tests validate schema migrations, corpus structure, SM-2 scheduling, partition logic, and audio services.
3. **Pedagogical Direction:** `WordIntroCard`, `SyllableXrayWidget`, Spatial Compass `SyllableLegoGame`, look-alike alerts, and 8-act Adventure Map architecture align cleanly with Slovak/Czech beginner needs.

---

## 4. Top Risk Areas Requiring Immediate Remediation

1. **Content Readiness Risk (`P0` / `TASK-009`, `TASK-016`, `TASK-017`):** Only 1 of 320 story scenes has authored dialogue; Chapter 23 has 2 words; 7 chapters duplicate sentences; 33 PUA glyphs remain (`docs/PUA_GLYPH_REPORT.json`).
2. **Runtime State & Data Safety (`P0–P1` / `TASK-002`, `TASK-004`, `TASK-007`, `TASK-008`, `TASK-010`):** Blank fallback in `GameLessonScreen:326`, swallowed `StoryContentRepository.load()` exceptions, silent `CloudBackupService` restore catches, node completion inside `MultiTurnDialogueRunner`, and unscheduled sentence review selection.
3. **Accessibility, Dark Mode & Localization (`P1–P2` / `TASK-013`, `TASK-014`, `TASK-015`):** Incomplete `AppTheme.darkTheme.textTheme`, hardcoded `#F57C00`/`Colors.white`/`Colors.grey`, unscrollable `ToneStudioScreen` `TabBar`, global map `SnackBar`, and hardcoded Slovak strings.
4. **Release Verification Blind Spot (`P0` / `TASK-027`):** Desktop tests pass, but Android release APK verification must confirm tabs, TTS playback, and absence of `DEBUG` banner.
