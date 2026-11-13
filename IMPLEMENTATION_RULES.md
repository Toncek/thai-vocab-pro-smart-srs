# IMPLEMENTATION_RULES.md — Thajčina Engineering & UI Safety Constraints

> **Document Version:** 2.0  
> **Status:** Active (Canonical Coding Rules)  
> **Owner:** Engineering & QA Leads  
> **Last Audited:** 2026-11-13  
> **Related Docs:** [AGENTS.md](AGENTS.md) · [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) · [TESTING_STRATEGY.md](TESTING_STRATEGY.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

This file defines mandatory **code-level engineering, Thai linguistics rendering, UI/accessibility, and data-integrity rules**. Git workflow and multi-agent governance live exclusively in [AGENTS.md](AGENTS.md).

---

## 1. Architecture & Code Structure Rules

1. **MVVM + Riverpod:** Keep UI widgets presentation-only; place screen/lesson state in `lib/ui/view_models/` and domain/persistence logic in `lib/services/` and `lib/data/repositories/`.
2. **File Size & Duplication Hygiene:** Keep widget/service files modular (target `< 200` lines for new widgets where practical). Do not create duplicate widget directories or competing implementations across `lib/widgets/`, `lib/ui/widgets/`, and `lib/ui/widgets/games/`. New shared widgets belong in `lib/ui/widgets/`; mini-games belong in `lib/ui/widgets/games/`.
3. **Class & Import Integrity:** Before finishing any UI edit, verify exact class/constructor names, import paths, and absence of dead imports.
4. **No Paywalls / 100% Free:** `ChapterAccessService` returns `AccessTier.free` for all chapters (`1`–`80`). Do not add billing gates or locked-tier chapter blocks.

---

## 2. Database, Seeding & Backup Rules

1. **Idempotent Seeding (`VocabRepository`):** Seed via `insertOnConflictUpdate` preserving existing `CardProgress`, `SentenceProgress`, `ScriptMastery`, `StoryProgress`, and `JournalUnlock` user rows. Never wipe user SRS history during content updates.
2. **Versioned Sync:** Startup checks `synced_content_version` against `kCurrentContentVersion` (`"2.0.0"` in `lib/data/repositories/vocab_repository.dart`) and runs one-time legacy sentence reconciliation (`legacy_sentences_reconciled_v6`) before setting completion markers.
3. **No Silent Corruption / Catch Swallowing:** Do not swallow exceptions silently with empty `catch (_) {}` blocks in data loading (`StoryContentRepository`) or backup import (`CloudBackupService`). Surface structured warnings/partial-import reports safely without raw `e.toString()` stack/internal errors in user-facing UI.
4. **Curriculum & Story Content Integrity:** Every chapter JSON in `assets/chapters/` and scene in `assets/story_curriculum.json` must pass `test/curriculum_content_validator_test.dart` without introducing new Private-Use Area (`U+E000..U+F8FF`) Unicode codepoints.

---

## 3. Thai Script, Phonetics & Pedagogy Rules

1. **Authentic Thai Unicode Rendering (`SyllableXrayWidget` / `SyllableBreakdown`):**
   - Always render `syllable.rawSyllable` directly in valid Thai visual/Unicode sequence.
   - Never reconstruct displayed words via naive string concatenation (`initial + vowel + final`), which scrambles pre-posed vowels (`เ แ ไ โ ใ`) and tone/vowel diacritics.
   - Never leak parser annotations such as `"(implicit"` or `"(implicit 'a')"` into learner-facing Thai text; render implicit vowels cleanly inside explanation metadata.
2. **Alphabet & Writing Integrity:**
   - Never mark a letter `isReadingMastered` simply for opening a consonant/vowel reference bottom sheet.
   - Never mark a letter `isWritingMastered` on `Skip`; only validated tracing attempts (`StrokeAssessment.evaluate`) may record writing practice.
   - Dependent vowels on `CharacterTracingWidget` must render a light-gray placeholder carrier `อ` (e.g., `อั`) so diacritic/vowel placement relative to the baseline consonant is clear.
   - Render start indicator (`1`), directional arrows (`➔`), phonetics, TTS audio playback, and keep an always-enabled continue/advance path so learners never get deadlocked.
3. **Lesson Queue & Pedagogy (`GameLessonViewModel` / `GameLessonScreen`):**
   - Teach with `WordIntroCard` (`GameType.wordIntro` + `SyllableXrayWidget`) before quizzing with recognition/production mini-games (`MatchPairsGame`, `StoryEncounterGame`, `SyllableLegoGame`, `CharacterTracingWidget`, `SentenceWordBankGame`, `ListeningEarsGame`).
   - Batch 3–4 words per node dynamically using `partitionFourWay` rather than legacy `.take(5)` slices.
   - Draw quiz distractors dynamically from chapter vocabulary (never placeholder strings).
   - Default TTS auto-play ON (`autoPlayThaiOnReveal = true`) and phonetics visible ON (`showPhoneticsInGames = true`); reset `_audioPlayed` in `didUpdateWidget` and assign distinct `ValueKey` per step so consecutive cards auto-play reliably.
   - Centralize `storyService.completeNode(...)` in the lesson completion coordinator rather than firing prematurely inside child widgets like `MultiTurnDialogueRunner`.
4. **Phonetic Priority:** Respect user language (`sk` -> `skph`, `cs` -> `czph`, fallback to `en` where applicable). Show Slovak/Czech phonetics alongside Thai whenever `showPhoneticsInGames` is enabled, respecting optional progressive active-recall hide/tap-to-peek rules for advanced stages.

---

## 4. UI, Theme, Gestures & Performance Rules

1. **Semantic Theme Tokens (Zero Hardcoded Light/Dark Collisions):**
   - Use `context.themeBackground`, `context.themeSurface`, `context.themePrimary` (`#00897B` Teal — see [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)), `context.themeTextPrimary`, and `Theme.of(context).colorScheme` tokens.
   - Never hardcode `Colors.white`, `Colors.black`, or low-contrast fixed amber (`#F57C00`) text on light/dark cards without verifying WCAG AA contrast (`>= 4.5:1` normal text, `>= 3.0:1` large text/UI components).
   - Define every `TextTheme` slot used across screens (`displayLarge`, `displayMedium`, `headlineMedium`, `titleLarge`, `bodyLarge`, `bodyMedium`) in both `AppTheme.lightTheme` and `AppTheme.darkTheme`.
2. **Thai Typography:** Wrap Thai script strings in `GoogleFonts.sarabun(height: 1.6..1.8)` (never default tight line heights) so upper tone marks (` ่ ้ ๊ ๋ `) and lower vowels (` ุ ู `) never clip vertically.
3. **Overflow Prevention & Responsive `360x640` Rule:**
   - Wrap multi-chip rows in `Wrap`, flexible text in `Expanded`/`Flexible`, and scrollable forms/cards in `SingleChildScrollView`.
   - Test every lesson card, detail sheet, and screen at `Size(360, 640)` without RenderFlex overflow.
4. **Gesture Arena & Pointer Safety:**
   - Lock parent scroll physics (`NeverScrollableScrollPhysics`) whenever a user draws on `CharacterTracingWidget`, pass `enableDrag: false` to modal sheets hosting a tracing canvas, and use `Listener` + `details.localPosition` on the `CustomPaint` surface.
   - Wrap decorative mascot (`KamzikMascotWidget`) and background canvas (`WorldSceneryPainter`) layers in `IgnorePointer` so they never steal taps from action buttons or stepping-stone nodes.
   - Wrap animated `CustomPaint` scenery/mascot subtrees in `RepaintBoundary` once performance refactor `TASK-020` is implemented.
   - Keep `GestureDetector` hit areas stationary inside `HitTestBehavior.opaque` targets (never wrap the interactive target inside a translating `AnimatedBuilder` that drops rapid taps).
5. **Scoped Feedback & Localization:**
   - Show locked-node or map warnings in context (inline banner or locally cleared feedback) rather than leaving stale global `ScaffoldMessenger` SnackBars across tab switches.
   - Localize all user-facing strings across `sk`, `cz` (`cs`), and `en` via `AppTexts`; never leave raw hardcoded Slovak strings on `cz`/`en` UI screens.
6. **Clean Error & Empty States:** Replace `Error: $err` / `SizedBox.shrink()` silent failures with friendly localized recovery UI + retry/back action.

---

## 5. Verification Before Completing Any Task

1. Run `flutter analyze` -> `0` issues.
2. Run `flutter test` -> `100%` passing across unit, service, repository, and widget tests.
3. Keep `assets/story_curriculum.json`, `assets/chapters/*.json`, and `docs/PUA_GLYPH_REPORT.json` passing `test/curriculum_content_validator_test.dart`.
