# TESTING_STRATEGY.md — Thajčina QA, Verification & CI Strategy

> **Document Version:** 2.0  
> **Status:** Active (Canonical QA & Test Strategy)  
> **Owner:** QA & Engineering Leads  
> **Last Audited:** 2026-11-13 (live verification: `flutter analyze` 0 issues; `223/223` tests passing across 45 files)  
> **Related Docs:** [AGENTS.md](AGENTS.md) · [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## 1. Verified Test Baseline (2026-11-13)

| Check | Command | Observed Result | Environment Notes |
|---|---|---|---|
| **Static Analysis** | `flutter analyze` | `No issues found!` (`0` issues) | Must remain `0` issues after every phase. |
| **Unit, Repository & Widget Suite** | `flutter test` (`flutter test --no-pub`) | **223 / 223 passing** across **45** test files | On Linux hosts without unversioned `libsqlite3.so` in default linker paths, run with `LD_LIBRARY_PATH=/path/to/sqlite_lib` symlinking `libsqlite3.so -> libsqlite3.so.0`. |
| **Content & PUA Validator** | `test/curriculum_content_validator_test.dart` | **Passing** (included in suite) | Validates 80 chapter files, `assets/story_curriculum.json`, and asserts presence of `docs/PUA_GLYPH_REPORT.json`. |
| **CI Pipeline** | [.github/workflows/ci.yml](.github/workflows/ci.yml) & [.github/workflows/build-apk.yml](.github/workflows/build-apk.yml) | Defined in repository | Runs `flutter analyze` and `flutter test` on PRs to `main`/`master`. *(Supersedes removed V1 references to `build-mobile.yml`.)* |

---

## 2. Test Architecture & Mandatory Coverage Gates

### 2.1 Existing Coverage Layers
- **Database & Migration (`test/database_v6_migration_test.dart`, `vocab_repository_test.dart`):** Verifies `schemaVersion = 6`, idempotent seeding, and `reconcileLegacySentences()`.
- **Curriculum & Story Domain (`test/curriculum_content_validator_test.dart`, `story_domain_test.dart`, `story_encounter_ui_test.dart`, `adventure_map_acts_test.dart`):** Validates JSON structures, 8 acts, and vertical-slice encounter UI.
- **Pedagogy & Services (`test/lesson_queue_partition_test.dart`, `test/memory_echoes_script_mastery_test.dart`, `test/srs_service_test.dart`, `test/services/*`):** Covers 4-way batch partitioning, SM-2 scheduling, audio controller, cloud backup, script curriculum, streaks, and settings.
- **Widgets & Onboarding (`test/onboarding_test.dart`, `test/widgets/*`):** Covers onboarding slides and individual `lib/widgets/` components.

### 2.2 Identified Coverage Gaps (Backlog `TASK-022`..`TASK-024`)
The following production modules currently lack dedicated unit/ViewModel/viewport regression tests and are queued for `M07`:
1. **Untested Services (`TASK-022`):** `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SrsService` edge paths, `GoogleAuthService`, `SoundEffectsService`, `AnalyticsService`.
2. **Untested ViewModels (`TASK-023`):** `GameLessonViewModel` (node progression, sentence SRS selection, error states) and `SmartStudyViewModel` (`SmartStudyScreen` duplicate widget switch).
3. **Small-Viewport & Gesture Regression (`TASK-024`):**
   - Render all game cards (`WordIntroCard`, `SyllableXrayWidget`, `SyllableLegoGame`, `CharacterTracingWidget`, `ToneStudioScreen`, `AlphabetStudioTabWidget` sheets) at **`Size(360, 640)`** with text scale factor `1.0` and `1.3` asserting zero RenderFlex overflows.
   - Verify `CharacterTracingWidget` vertical drag locks parent `Scrollable` (`NeverScrollableScrollPhysics`), skip never increments writing mastery, and `WordIntroCard` / `ListeningEarsGame` replay audio across consecutive step keys.
   - Verify `AppTheme.darkTheme` defines every `TextTheme` style used in active screens (`displayMedium`, etc.) and semantic badge contrast meets WCAG AA (`>= 4.5:1` / `>= 3.0:1`).

---

## 3. Release Verification Checklist (`TASK-027`)

Before any store or tester release, execute both automated CI and on-device release APK checks:
1. Run `flutter analyze` (`0` issues) and `flutter test` (`100%` pass).
2. Build release APK via `.github/workflows/build-apk.yml` or `flutter build apk --release`.
3. Install on physical/emulator Android device and verify:
   - Zero `DEBUG` banner (`BUG-022`).
   - Adventure Map & Alphabet Studio tabs render cleanly without blank screens (`BUG-003`).
   - Fresh install + upgrade from prior Drift schema preserves `CardProgress` and completes `legacy_sentences_reconciled_v6` cleanly.
   - Thai TTS plays across consecutive cards and tracing works inside scrollable sheets without scrolling the background.
