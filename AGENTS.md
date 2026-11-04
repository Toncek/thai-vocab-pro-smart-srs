# AGENTS.md — Thajčina

## 🚨 Orchestration & Token Conservation Rule (Zero-Approval Parallel Jules Mode)
- **Role Separation**:
  - **Local Assistant (Antigravity)**: Strictly planner, orchestrator, and verifier. **NEVER** write or edit source/test files locally. Immediately split work into parallel non-overlapping tasks and dispatch to Google Jules via `python3 "/home/toncek/work projects/.agents/skills/jules-delegate/scripts/julesctl.py" batch` (or `quick-dispatch`). **Zero approval is needed** before dispatching or communicating with Jules (`watch`, `approve-plan`, `reply`, `pull`).
  - **Remote Google Jules Worker (Cloud VM)**: You are the designated implementer executing the bounded task in the cloud VM. Implement the requested code/data/tests directly within your assigned `scope`, run `flutter analyze && flutter test`, and commit cleanly.
- **Parallel Dispatch**: Always partition independent changes into non-overlapping file scopes and launch multiple Jules agents in parallel.

## Project Overview
- **Name**: Thajčina (Application ID: `com.thajcina`)
- **Author**: Anton Škápik (anton.skapik@gmail.com)
- **Goal**: A 100% free, offline-first, mobile-first Flutter language learning game and Spaced Repetition System (SRS) teaching Thai (script, reading, writing, vocabulary, and sentences) to Slovak (`sk`) and Czech (`cs`) speakers—from complete beginner to intermediate across 80 thematic chapters.
- **Core Philosophy**:
  - **Step-by-Step Gamified Progression ("Cesta Kamzíka")**: Learners progress along a winding adventure map with the Kamzík mascot (`assets/mascot/`), first learning new words and characters with clear explanations ("Röntgen slova" / Syllable X-Ray) before playing interactive mini-games.
  - **Beginner-Friendly Phonetics First**: Complete beginners cannot read raw Thai script yet. Phonetic transcription (`skph` / `czph`) MUST be shown alongside Thai script (`th`) by default (`showPhoneticsInGames = true`), with an easy toggle in the lesson top bar and Settings for advanced learners.
  - **Audio-First Immersion**: Auto-play Thai TTS audio is enabled by default (`autoPlayThaiOnReveal = true`), featuring both normal speed (`1.0x`) and slow snail speed (`0.6x`).
  - **100% Free & Unlimited**: All 80 chapters and all features are unlocked for free (`ChapterAccessService` always returns `true` / `AccessTier.free`). Never show paywalls or subscription upsells.

---

## 🚨 CRITICAL: Git Checkpointing & Anti-Data-Loss Protocol (MUST FOLLOW)

To prevent losing work mid-task or corrupting files during multi-phase tasks, every autonomous agent (Jules, Cursor, Antigravity) MUST strictly obey these rules:

1. **Commit After Every Completed Phase (Mandatory Checkpoints)**:
   - Whenever a task is divided into phases (e.g., `Phase 1`, `Phase 2`, `Phase 3`) or logical milestones, you **MUST** create a Git commit on the current working branch as soon as each phase compiles and passes `flutter analyze`:
     ```bash
     flutter analyze
     git add -A
     git commit -m "feat(phase-X): concise summary of completed phase"
     ```
   - Never accumulate changes across 4–6 phases without committing in between. Each phase commit acts as a safe restore point.

2. **Forbidden Destructive Git Commands**:
   - **NEVER** run `git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, or `git clean -fd` to recover from a compiler error. Doing so wipes out files created in earlier phases!
   - If a file has a syntax error or broken import, fix the specific lines surgically in place. If you must inspect what changed since the previous phase, use `git diff HEAD` (which compares against your last phase commit without losing previous phases).

3. **Zero Temporary `patch_*.dart` Scripts in Repository**:
   - Edit source files directly using your file-editing tools.
   - If you ever write a temporary helper script (such as `patch_*.dart` or a Python script) to batch-update code, you **MUST delete the temporary script (`rm -f patch_*.dart`) immediately** before running `flutter analyze` and committing. Never commit `patch_*.dart` files to Git.

4. **Verify Before Moving to the Next Phase**:
   - After modifying any UI screen or widget, immediately verify:
     1. Class names and constructor names match exactly (e.g., never leave `const HomeScreen` inside `class _FlashcardsTabWidget`).
     2. All imported files exist at the exact relative or package path.
     3. No duplicate widget files are created in both `lib/ui/widgets/` and `lib/ui/widgets/games/`.

---

## Standard Execution & Verification Commands
- `flutter pub get` — Fetch dependencies.
- `dart run build_runner build --delete-conflicting-outputs` — Regenerate Riverpod (`.g.dart`) and Drift (`app_database.g.dart`) code when database tables or annotated providers change.
- `dart run tools/bump_version.dart` — Increment app version and build number in `pubspec.yaml`.
- `flutter analyze` — Run static analysis (0 errors and 0 warnings required before every phase commit and final PR).
- `flutter test` — Run all unit and widget test suites (100% pass rate required before finishing).

---

## Architecture & Tech Stack
- **State Management**: Riverpod (`ConsumerWidget`, `ConsumerStatefulWidget`, `Notifier` / `AsyncNotifier`). Complex screens (`HomeScreen`, `StudyScreen`, `SmartStudyScreen`, `GameLessonScreen`) delegate session and queue state to ViewModels in `lib/ui/view_models/`.
- **Navigation Structure (`lib/ui/screens/home_screen.dart`)**:
  - **Tab 1 (`AdventureMapTabWidget`)**: Vertical winding path across 80 chapters with 4 stepping-stone nodes per chapter, crown progress indicators, and "Pokračovať v ceste" quick jump.
  - **Tab 2 (`AlphabetStudioTabWidget`)**: Interactive studio for all 44 Thai consonants and 32 vowels, displaying consonant class, initial vs. final sound rules, example chapter words, and finger tracing.
  - **Tab 3 (`_FlashcardsTabWidget`)**: Classic SRS dashboard, workload overview, category checklist, and Smart Study / Practice modes.
- **Startup & Onboarding (`lib/main.dart`)**:
  - Uses `WelcomeSplashScreen` (`lib/ui/screens/welcome_splash_screen.dart`) during initial settings load and version-aware asset synchronization, then routes to `OnboardingScreen` (first launch) or `HomeScreen`.
- **Local Database**: Drift (`SQLite`) in `lib/data/database/app_database.dart` and `lib/data/repositories/vocab_repository.dart`.
- **Settings & Persistence**: `SharedPreferences` managed via `AppSettingsService` (`lib/services/app_settings_service.dart`):
  - `autoPlayThaiOnReveal`: defaults to `true`.
  - `showPhoneticsInGames`: defaults to `true`.
  - `reverseCardDirection`: defaults to `false`.
  - `completedAdventureNodes`: persists completed stepping-stone nodes (`chapter_${chapterId}_node_${nodeIndex}`) so crowns/trophies light up immediately upon completing a game session.
- **Localization**: Dynamically localized in Slovak (`sk`) and Czech (`cs`) via `AppTexts` (`lib/utils/language_helper.dart`) and `languageProvider`. Always prefer `word.sk` / `word.skph` when `lang == 'sk'` (with fallback to `cz` / `czph`), and `word.cz` / `word.czph` when `lang == 'cs'`.
- **Text-to-Speech (TTS)**: `flutter_tts` via `ttsServiceProvider` (`lib/services/tts_service.dart`). Supports normal speed (`speak`, rate ~0.85–1.0) and slow snail speed (`speakSlow`, rate ~0.5–0.6) for listening exercises.

---

## Game Engine & Pedagogical Rules (`lib/ui/screens/game_lesson_screen.dart`)
- **Gradual Batching (No Repeating Only the First 5 Words)**:
  - Never hardcode `.take(5)` on a chapter's word list. Select words progressively in small batches (3–4 words per round) based on `nodeIndex` and unlearned status (`lastRating == null`), mixing in previously seen words for review.
- **Teach Before Testing**:
  - Always introduce new words with `WordIntroCard` (`GameType.wordIntro`) showing Thai script, phonetic transcription, meaning, normal + slow audio buttons, and the color-coded **Syllable X-Ray ("Rozklad slova")** BEFORE quizzing those words in `MatchPairsGame`, `StoryEncounterGame`, `SyllableLegoGame`, `CharacterTracingWidget`, or `SentenceWordBankGame`.
- **Real Chapter Distractors**:
  - Never use hardcoded placeholder strings (like `'Falošný preklad'`) in quizzes or match boards. Always draw distractor options dynamically from other words in the same chapter.
- **Character Tracing (`CharacterTracingWidget`)**:
  - Keep a single canonical implementation (do not duplicate across `widgets/` and `widgets/games/`).
  - Always use `details.localPosition` inside the `GestureDetector` directly wrapping the `CustomPaint` canvas so the drawn stroke appears 100% under the user's finger.
  - Render a start-point indicator (`1`) at the character's head/loop, directional guide arrows (`➔`), phonetic sound header, TTS speaker button, and an always-accessible **"Pokračovať / Ďalej"** button so the user is never stuck.
- **Syllable Breakdown (`lib/data/models/syllable_breakdown.dart` & `SyllableXrayWidget`)**:
  - Parse `syllables` from chapter JSON (`raw_syllable`, `initial_consonant`, `vowel_pattern`, `final_consonant`, `tone_mark`, `transcribed_syllable`).
  - Never concatenate raw `"(implicit"` text onto Thai characters. Render `rawSyllable` cleanly and display human-readable explanations (e.g., `"skryté 'a'"`, `"znak ticha (์)"`).

---

## UI, Theming & Layout Guidelines
- **Theme-Aware Colors (Light & Dark Mode Parity)**:
  - Never hardcode `Colors.white` or `Colors.black` for screen backgrounds or card surfaces in games or maps.
  - Always use `context.themeBackground`, `context.themeSurface`, `context.themePrimary`, `context.themeTextPrimary`, `context.themeTextSecondary`, and `context.statusColors`.
- **RenderFlex Overflow & Text Clipping Prevention**:
  - Use `Wrap` with `spacing` and `runSpacing` or flexible containers instead of fixed-height buttons that clip multi-line translations (e.g., `"Mám sa dobre (hovorí muž)"`).
  - Wrap text inside `Row` widgets with `Expanded` or `Flexible`.
- **Thai Script Typography**:
  - Use `GoogleFonts.sarabun` for Thai script with `height: 1.6` to `1.8` so upper vowels and tone marks are never clipped.

---

## Database, Versioning & Asset Synchronization
- **80-Chapter Curriculum**:
  - Bundled in `assets/chapters/chapter_01.json` through `chapter_80.json` and `assets/script_curriculum.json`.
- **Version-Aware Idempotent Seeding**:
  - Database seeding in `VocabRepository` checks `synced_content_version` in `SharedPreferences` (and verifies 80 chapters exist). When bumped, it upserts chapters and words using `insertOnConflictUpdate` inside a transaction/batch so existing user `CardProgress` (SRS history, intervals, streaks) is 100% preserved.
- **CI/CD & Auto-Versioning**:
  - `.github/workflows/build-mobile.yml` and `tools/bump_version.dart` manage version increments so Android APKs can always be updated cleanly over existing installs.

## Security & Quality Standards
- Never expose raw exception stack traces (`e.toString()`) to end-user UI; use localized messages from `AppTexts`.
- Use explicit type checks (`is Map<String, dynamic>`) when parsing JSON.