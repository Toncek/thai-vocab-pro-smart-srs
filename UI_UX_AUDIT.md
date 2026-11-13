# UI_UX_AUDIT.md — Consolidated Screen-by-Screen UI/UX Audit

> **Document Version:** 2.0  
> **Status:** Active (Canonical Screen-by-Screen UI/UX Audit)  
> **Owner:** Design & Frontend QA  
> **Last Audited:** 2026-11-13 (merges Video Runtime Audit A + Deep UI/Tracing Audit B + live source check)  
> **Related Docs:** [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) · [BUG_REGISTER.md](BUG_REGISTER.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## 1. Cross-Cutting UI & Accessibility Findings

| Theme / Pattern | Current Verified State | Status | Canonical Ref |
|---|---|---|---|
| **Thai Typography (`Sarabun`)** | Prominent cards use `GoogleFonts.sarabun(height: 1.6..1.8)`, preventing diacritic clipping. Must be enforced consistently across new/refactored widgets. | Ongoing rule | [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) |
| **Dark Mode Surface & TextTheme** | `AppTheme.darkTheme` (`app_theme.dart:194-218`) defines only 5 text styles (omitting `displayMedium` used in `tone_discrimination_game_widget.dart:102`); hardcoded `Colors.white`, `Colors.grey`, `Colors.green.shade50`, and `#F57C00` still appear in game widgets. | **Open (`P1`)** | `BUG-004`, `BUG-010` / `TASK-013` |
| **Localization (`sk` / `cz` / `en`)** | Multiple screens render hardcoded Slovak literals instead of `AppTexts.*`. | **Open (`P2`)** | `BUG-014` / `TASK-015` |
| **Duplicate Flashcard / Legacy Widgets** | `SmartStudyScreen` imports `FlashcardWidget` from `study_screen.dart` rather than `lib/ui/widgets/flashcard_widget.dart`; `lib/widgets/` (`10` files) coexists with `lib/ui/widgets/`. | **Open (`P2`)** | `BUG-019` / `TASK-019` |

---

## 2. Screen-by-Screen Audit Matrix

### 2.1 Welcome & Onboarding (`WelcomeSplashScreen`, `OnboardingScreen`, `HomeScreen`)
- **Verified Fixed / Implemented:** `WelcomeSplashScreen` routes to 4-slide `OnboardingScreen` on first run (`lib/main.dart:112,134`), covered by `test/onboarding_test.dart`.
- **Open UX Improvements:** Verify narrow `360x640` viewport fit and bottom navigation clarity across tabs (`TASK-024`); confirm release APK builds render tabs cleanly without `DEBUG` ribbon (`BUG-003`, `BUG-022` / `TASK-027`).

### 2.2 Adventure Map (`AdventureMapTabWidget` — `lib/ui/screens/tabs/adventure_map_tab.dart`)
- **Verified Fixed:**
  - Progress counter sums `learnedCount + learningCount` (`:588`), header shows trophies `${completedNodes.length}` (`:184`), quick-scroll uses `Scrollable.ensureVisible` (`:52`).
  - `WorldSceneryPainter` wrapped in `IgnorePointer` (`:523`), stepping-stone `GestureDetector` stays stationary with `HitTestBehavior.opaque` (`:795`).
  - `TravelJournalSheet`, `NpcRapportSheet`, and `MemoryEchoSheet` wired (`:171,177,272`).
- **Still Open:**
  - Locked-node/locked-chapter warnings use global `ScaffoldMessenger.of(context).showSnackBar` (`:468,485`) instead of scoped feedback (`BUG-012` / `TASK-014`).
  - Hardcoded Slovak strings (`Denník`, `'Kam skočíme dnes? Vyber si políčko!'`, `'Máš slovo na precvičenie'`) (`BUG-014` / `TASK-015`).
  - Hardcoded white/black map label containers (`:855-865`) and un-isolated canvas repaints (`TASK-013`, `TASK-021`).
  - Missing bundled biome artwork files (`BUG-017` / `TASK-018`).

### 2.3 Game Lesson & Mini-Games (`GameLessonScreen` & `lib/ui/widgets/games/*`)
- **Verified Fixed:**
  - `WordIntroCard`: `SingleChildScrollView` prevents 134px overflow (`BUG-027`), `didUpdateWidget` resets `_audioPlayed` for consecutive auto-play (`BUG-031`), AppBar mascot wrapped in `IgnorePointer`.
  - `SyllableXrayWidget`: `RichText` renders `s.rawSyllable` cleanly in Thai Unicode order; no `"(implicit"` leakage (`BUG-029`).
  - `SyllableLegoGame`: Spatial Compass (`_buildSpatialCompass` at `:210`) + tap-to-undo (`:366-377`) + TTS replay are implemented.
  - `VictorySummaryWidget`: Displays practiced words with `1.0x` and `0.6x` audio controls using `context.themeSurface`.
- **Still Open:**
  - `GameLessonScreen`: `SizedBox.shrink()` silent fallback (`:326`, `BUG-002`) and raw `Text('Error: $err')` (`:207`, `BUG-018`) -> `TASK-004`.
  - `SyllableLegoGame`: Only steps `syllables.first` (needs `1/N` multi-syllable stepper + dark-mode color polish, `BUG-009` / `TASK-005`).
  - `WordIntroCard` & `SyllableXrayWidget`: Low-class amber `0xFFF57C00` WCAG failure (`BUG-010` / `TASK-013`).
  - `MatchPairsGame`: Excessive vertical empty space on taller screens (`BUG-023` / `TASK-006`).
  - `MultiTurnDialogueRunner`: Hardcoded Slovak prompt headers (`'Kontext dialógu'`, `'Vyberte vhodnú odpoveď:'`), light-only choice tinting (`Colors.green.shade50`), and premature `completeNode()` call (`BUG-006`, `BUG-010`, `BUG-014`).
  - Lesson quizzes lack `stage >= 3` tap-to-peek active recall (`TASK-012`).

### 2.4 Alphabet Studio & Tracing (`AlphabetStudioTabWidget`, `CharacterTracingWidget`)
- **Verified Fixed:**
  - `_markMastered()` removed from sheet taps (`BUG-025`).
  - Vowel detail sheet `91px` right overflow fixed via `Column(crossAxisAlignment: CrossAxisAlignment.stretch)` (`BUG-032`).
  - `CharacterTracingWidget` locks parent scroll during finger drawing (`NeverScrollableScrollPhysics`), modal sheets set `enableDrag: false`, `_skip()` does not mark mastery, dependent vowels render muted `อ` carrier, and `calculateStartPoint` differentiates glyph groups (`BUG-026`).
- **Still Open:**
  - Curated per-character stroke vector paths and streamlined modal button layout (`BUG-020`, `BUG-021` / `TASK-001`).
  - OBEC 4-stage progressive gating & Gor Gai anchor surfacing (`TASK-011`).
  - Untranslated Czech/English strings in Alphabet detail sheets (`BUG-014` / `TASK-015`).

### 2.5 Tone Studio (`ToneStudioScreen` & Tone Widgets)
- **Still Open:**
  - `TabBar` (`tone_studio_screen.dart:69-78`) omits `isScrollable: true`, clipping tab labels on narrow (`360px`) screens (`BUG-013` / `TASK-015`).
  - Hardcoded Slovak titles/labels (`BUG-014` / `TASK-015`).
  - `tone_discrimination_game_widget.dart:102` reads `displayMedium`, missing in `AppTheme.darkTheme` (`BUG-004` / `TASK-013`).
  - Expose integrated tone studio / tone calculator directly inside `AlphabetStudioTabWidget` navigation cleanly (`TASK-012`).

### 2.6 Smart Study & Settings / About (`SmartStudyScreen`, `AboutScreen`)
- **Still Open:**
  - `SmartStudyScreen` shows raw `err.toString()` (`:103`, `BUG-018`) and imports duplicate `FlashcardWidget` from `study_screen.dart` (`BUG-019` / `TASK-019`).
  - `AboutScreen` retains dormant `PaywallScreen` entry (`:876`, `BUG-019` / `TASK-020`), hardcoded Slovak voice-test SnackBar (`:319,329`, `BUG-014` / `TASK-015`), and lacks a manual curriculum re-sync trigger (`TASK-003`).
