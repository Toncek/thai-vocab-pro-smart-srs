# Thajčina — Thai Vocabulary & Smart SRS

[![CI Tests & Static Analysis](https://github.com/Toncek/thai-vocab-pro-smart-srs/actions/workflows/ci.yml/badge.svg)](https://github.com/Toncek/thai-vocab-pro-smart-srs/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)

Offline-first Slovak (`sk` / `skph`) and Czech (`cs` / `czph`) Thai vocabulary, script, tone, and situational story learning application built with Flutter, Riverpod, Drift SQLite, and offline TTS. All 80 curriculum chapters are 100% free (`AccessTier.free`).

- **Live Interactive Showcase:** [https://toncek.github.io/anton_skapik_cv/apps/](https://toncek.github.io/anton_skapik_cv/apps/)
- **Privacy Policy:** [https://toncek.github.io/thajcina-privacy-policy/](https://toncek.github.io/thajcina-privacy-policy/)

---

## Architecture & Engineering Highlights

- **Flutter & Riverpod State Management:** Modular feature architecture powered by `flutter_riverpod` and `riverpod_annotation`, separating UI screens, SRS scheduling logic, audio/TTS services, and persistence repositories.
- **Drift SQLite v6 with Tested Migrations:** Local relational storage (`drift`, `sqlite3_flutter_libs`) at `schemaVersion = 6` with verified upgrade paths, spaced-repetition tracking, and optional Google Drive backup.
- **80 Free Offline Chapters:** Complete 8-act, 9-NPC situational narrative curriculum (`assets/chapters/`, `assets/story_curriculum.json`, `assets/script_curriculum.json`) plus Thai script & tone drills and offline `flutter_tts` pronunciation.
- **Deterministic PyThaiNLP Phonetics:** Slovak and Czech phonetic transcriptions generated via [`thai-cs-transcription`](https://github.com/Toncek/thai-cs-transcription) for reproducible, rule-verified Thai-to-Central-European pronunciation mapping.
- **223+ Automated Tests:** Unit, widget, Drift migration, and curriculum content validator tests across 45+ test files, verifying Thai Unicode/PUA glyph integrity and strict `flutter analyze` compliance.

---

## Quickstart

### Prerequisites
- Flutter stable SDK (`>=3.4.3 <5.0.0` Dart SDK)
- On Linux desktop test hosts where Drift/SQLite loads `libsqlite3.so`: install `libsqlite3-dev` (e.g., `sudo apt-get install -y libsqlite3-dev`) or ensure `libsqlite3.so` is on `LD_LIBRARY_PATH`.

### Commands
```bash
# Install dependencies
flutter pub get

# Regenerate Drift / Riverpod / codegen files when modifying annotated sources
dart run build_runner build --delete-conflicting-outputs

# Static analysis (must report 0 issues)
flutter analyze

# Full unit, widget, and curriculum validator test suite
flutter test
```

---

## Deeper Engineering Documentation

<details>
<summary>Expand to browse product specs, architecture docs, QA strategy, and audit reports</summary>

### Product & Engineering Specifications
- [MASTER_APP_SPECIFICATION.md](MASTER_APP_SPECIFICATION.md) — Canonical product vision, pedagogy loop, access policy, and functional modules.
- [STORY_CURRICULUM_DESIGN.md](STORY_CURRICULUM_DESIGN.md) — 80-chapter / 8-act / 9-NPC narrative bible and asset completeness status.
- [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) — Visual tokens (`#00897B` Teal primary), Thai `Sarabun` typography, dark/light themes, and small-viewport (`360x640`) rules.
- [IMPLEMENTATION.md](IMPLEMENTATION.md) — Technical architecture, startup flow, Drift `schemaVersion = 6` schema, and service layers.
- [TESTING_STRATEGY.md](TESTING_STRATEGY.md) — QA gates, test inventory (`223` tests across `45` files), CI/CD workflows, and regression requirements.

### Project Health, Audits & Roadmap
- [PROJECT_STATUS.md](PROJECT_STATUS.md) — Executive milestone status (`M00`–`M08`), build/test health, and release readiness.
- [AUDIT_INDEX.md](AUDIT_INDEX.md) · [AUDIT_REPORT.md](AUDIT_REPORT.md) · [UI_UX_AUDIT.md](UI_UX_AUDIT.md) — Engineering, runtime, UI/UX, and security audit artifacts.
- [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [FEATURE_ROADMAP.md](FEATURE_ROADMAP.md) — Issue tracking, remaining backlog, and milestone roadmap.

### Governance & Security
- [SECURITY.md](SECURITY.md) — Responsible vulnerability disclosure policy.
- [LICENSE](LICENSE) — MIT License.

</details>
