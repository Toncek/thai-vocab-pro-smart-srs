# TESTING_STRATEGY.md — Thajčina QA, Verification & CI Strategy

> **Document Version:** 2.0  
> **Status:** Active (Canonical QA & Test Strategy)  
> **Owner:** QA & Engineering Leads  
> **Last Audited:** 2026-11-23 (live verification: `flutter analyze` `0` issues; `357 / 357` tests passing across `54` files; signed `v1.0.1+4` release APK verified)  
> **Related Docs:** [AGENTS.md](AGENTS.md) · [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## 1. Verified Test Baseline (2026-11-23)

| Check | Command | Observed Result | Environment Notes |
|---|---|---|---|
| **Static Analysis** | `flutter analyze` | `No issues found!` (`0` issues) | Must remain `0` issues after every phase. |
| **Unit, Repository & Widget Suite** | `flutter test --no-pub` | **357 / 357 passing** across **54** test files | On Linux hosts without unversioned `libsqlite3.so` in default linker paths, run with `LD_LIBRARY_PATH=/path/to/sqlite_lib` symlinking `libsqlite3.so -> libsqlite3.so.0`. |
| **Content & PUA Validator** | `test/curriculum_content_validator_test.dart` | **Passing** (included in suite) | Validates 80 chapter files, sentence-set uniqueness, `assets/story_curriculum.json`, and asserts `0` PUA glyphs via `docs/PUA_GLYPH_REPORT.json`. |
| **CI Pipeline** | [.github/workflows/ci.yml](.github/workflows/ci.yml) & [.github/workflows/build-apk.yml](.github/workflows/build-apk.yml) | Defined in repository | Runs `flutter analyze` and `flutter test` on PRs to `main`/`master`. *(Supersedes removed V1 references to `build-mobile.yml`.)* |

---

## 2. Test Architecture & Mandatory Coverage Gates

### 2.1 Existing Coverage Layers
- **Database & Migration (`test/database_v6_migration_test.dart`, `vocab_repository_test.dart`):** Verifies `schemaVersion = 6`, idempotent seeding, and `reconcileLegacySentences()`.
- **Curriculum & Story Domain (`test/curriculum_content_validator_test.dart`, `story_domain_test.dart`, `story_encounter_ui_test.dart`, `adventure_map_acts_test.dart`):** Validates JSON structures, 8 acts, `320/320` populated scenes, and vertical-slice encounter UI.
- **Pedagogy & Services (`test/lesson_queue_partition_test.dart`, `test/memory_echoes_script_mastery_test.dart`, `test/srs_service_test.dart`, `test/services/*`):** Covers 4-way batch partitioning, SM-2 scheduling, audio controller, cloud backup, script curriculum, streaks, and settings.
- **Widgets & Onboarding (`test/onboarding_test.dart`, `test/widgets/*`):** Covers onboarding slides and individual `lib/ui/widgets/` components.

### 2.2 Completed Coverage Gates (`TASK-022`..`TASK-024` — DONE)
All targeted unit, ViewModel, and viewport/gesture regression suites for `M07` are implemented and passing:
1. **Services (`TASK-022` — DONE):** `AchievementsService`, `ChapterSelectionService`, `ScriptMasteryService`, `StoryService`, `SoundEffectsService`, and `GoogleAuthService` covered in `test/services/core_services_unit_test.dart`; `SrsService` in `test/srs_service_test.dart`.
2. **ViewModels (`TASK-023` — DONE):** `GameLessonViewModel` (node progression, Node 2 story prioritization, sentence SRS selection, error states) in `test/view_models/game_lesson_view_model_test.dart` and `SmartStudyViewModel` in `test/view_models/smart_study_view_model_test.dart`.
3. **Small-Viewport & Gesture Regression (`TASK-024` — DONE):**
   - `Size(360, 640)` overflow checks (`textScaleFactor` `1.0` and `1.3`) active in `test/ui/lesson_recovery_theme_test.dart`, `test/ui/tone_studio_localization_test.dart`, `test/ui/games_and_tracing_test.dart`, and `test/ui/alphabet_studio_tab_test.dart`.
   - Standalone gesture-lock regression in `test/ui/games_and_tracing_test.dart` verifies `CharacterTracingWidget` vertical drag locks parent `Scrollable` (`NeverScrollableScrollPhysics`), skip never increments writing mastery, and `WordIntroCard` / `ListeningEarsGame` replay audio across consecutive step keys.
   - `AppTheme.darkTheme` `TextTheme` completeness and WCAG AA semantic badge contrast (`>= 4.5:1` / `>= 3.0:1`) verified in `test/ui/lesson_recovery_theme_test.dart`.

---

## 3. Release Verification Checklist (`TASK-027` — DONE)

Before any store or tester release, execute both automated CI and on-device release APK checks:
1. Run `flutter analyze` (`0` issues) and `flutter test --no-pub` (`357 / 357` passing across `54` files as of `2026-11-23`).
2. Build signed release APK via `.github/workflows/build-apk.yml` or `flutter build apk --release` (verified `v1.0.1+4`, `com.thajcina`, `versionCode=4`, `versionName=1.0.1`, non-debuggable, signed `app-release.apk`).
3. Install on physical/emulator Android device (verified on `SM-S901B` over ADB) and confirm:
   - Zero `DEBUG` banner (`BUG-022`).
   - Adventure Map & Alphabet Studio tabs render cleanly without blank screens (`BUG-003`).
   - Fresh install + upgrade from prior Drift schema preserves `CardProgress` and completes `legacy_sentences_reconciled_v6` cleanly.
   - Thai TTS plays across consecutive cards and tracing works inside scrollable sheets without scrolling the background.
