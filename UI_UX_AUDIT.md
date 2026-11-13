# UI / UX Audit

**Project:** Thajčina / Thai Vocab Pro  
**Evidence:** Usage video `1000118072.mp4` + supplied Flutter source snapshot  
**Review mode:** Video observation and source inspection; no live device testing in this audit

---

## 1. Design direction

The application already has a consistent visual direction: deep slate backgrounds, slightly lighter surfaces, teal brand/action color, and distinct new/due/learned status colors. Keep this identity. The goal is not a redesign; it is to make the existing components coherent, readable, accessible, and predictable.

### What works

- Dark navy/slate background creates a recognizable identity.
- Teal is used consistently for selected navigation and primary actions.
- Thai script receives enough size and visual prominence in most learning cards.
- Matching tiles have useful touch size and visible selection feedback.
- The three bottom navigation destinations are understandable: adventure, alphabet, flashcards.
- Feedback uses color and icons rather than relying only on text.

### Global issues

1. Dark ThemeData does not explicitly define all Material text roles.
2. Some widgets rely on inherited styles or hardcoded colors rather than semantic tokens.
3. Some secondary screens are only partially localized.
4. Bottom notification behavior can obscure unrelated screens.
5. The fixed Tone Studio tab bar truncates labels on the tested portrait width.
6. Not all interaction surfaces have a consistent loading/error/empty state.

---

## 2. Screen-by-screen review

### 2.1 Dashboard / Adventure map

**Video:** 00:00–00:20 and 01:10–01:20; source: `lib/ui/screens/home_screen.dart`, `lib/ui/screens/tabs/adventure_map_tab.dart`.

**Observed**
- The dashboard uses a dark theme, chapter summary, mascot, and persistent three-item bottom navigation.
- Chapter cards and the continue action make the learning journey visible.
- A locked-node message later appears over unrelated screens.

**Problems**
- The “locked” feedback comes from a SnackBar in `_AdventureChapterNode._onNodeTap()` rather than a persistent explanation associated with that node.
- The same notice is visible over later routes in the recording and obscures part of the screen.
- Some dashboard copy is hardcoded in Slovak instead of using the locale helper.

**Recommended change**
- On a locked-node tap, show a short inline explanation on the map card or a small dialog anchored to the selected node.
- Message should identify the prerequisite in user language and provide a direct “Go to previous node” action.
- Ensure a route change removes any transient lock feedback.
- Localize the dashboard summary through `AppTexts`.
- Preserve the current map/chapter hierarchy and navigation.

**Acceptance**
- A locked node cannot start.
- The prerequisite is explicit.
- No lock message appears on unrelated tabs or routes.
- The screen remains readable at 360 × 640 dp and with 1.5× text scaling.

### 2.2 Settings

**Video:** 00:20–01:10; source: `lib/ui/screens/about_screen.dart` and settings subcomponents.

**Observed**
- Settings are grouped into language, appearance, data/cloud backup, learning, notification, and about sections.
- Toggles are understandable and use the selected theme.
- The cloud section shows a loading indicator in the recording.

**Review**
- The video does not show cloud sign-in success, error, disconnect, or restore flows.
- Loading feedback should be explicit and bounded. A spinner must not appear indefinitely without an error or retry state.
- Destructive restore/reset actions should be visually separated from ordinary preference controls.

**Acceptance**
- Cloud operations expose loading, success, partial failure, and retry states.
- Current user preferences are not changed by entering settings.
- Destructive actions require confirmation.

### 2.3 Matching game (“Spoj dvojice!”)

**Video:** 01:20–02:10; source: `lib/ui/widgets/games/match_pairs_game.dart`.

**Observed**
- Two columns of large tiles are easy to understand.
- Correct pairs turn green; mismatches have a shake/reset response.
- There is substantial unused space below the cards on this portrait layout.

**Problems**
- Content is top-heavy. Large unused space makes the interaction feel unfinished.
- The screen should make the number of pairs remaining and completion state more explicit.
- The game layout should be tested for longer translations and font scaling.

**Recommended change**
- Keep tile touch sizes; distribute the pair grid vertically within available height rather than forcing all content to the top.
- Add a compact “Matched 2/4” progress indicator.
- Keep mismatch animation short and reduce it when “reduce motion” is requested.
- Use `Expanded`/scroll constraints so longer translations do not overflow.
- Avoid a decorative full-screen redesign.

**Acceptance**
- All tiles fit or scroll on the smallest supported screen.
- Every tile has a minimum 48 dp interaction target.
- Progress is clear without relying only on color.
- Correct completion is announced to accessibility services.

### 2.4 Lesson flow / blank screen

**Video:** approximately 02:20–02:50; source: `lib/ui/screens/game_lesson_screen.dart`, `lib/ui/view_models/game_lesson_view_model.dart`, `lib/ui/widgets/games/multi_turn_dialogue_runner.dart`.

**Observed**
- Toolbar, sound/phonetics controls, and lesson status remain visible.
- Main content area appears blank for an extended interval.
- The user exits shortly afterward.

**Assessment**
- Confirmed video symptom.
- Source includes a `SizedBox.shrink()` fallback for an unhandled question payload and a minimal `"..."` fallback for unresolved story content, but the exact cause is not proven.

**Recommended change**
- Log the current lesson question runtime type, queue index/count, chapter/node IDs, scene ID, and whether a widget branch rendered.
- Replace blank fallback with a clear loading/error state and a Back/Retry action.
- Add a widget test for every sealed `LessonQuestion` subtype and for null/missing focus data.
- Add an integration test for node progression after a correct match and after returning from a story scene.

**Acceptance**
- No valid lesson state can render an empty body without explanatory feedback.
- Unsupported question data produces a safe error message and a retry/exit action.
- The scenario from the recording is reproducible in an automated test or documented as a manually verified transition.

### 2.5 Alphabet grid and character detail

**Video:** approximately 03:10–04:10; source: `lib/ui/screens/tabs/alphabet_studio_tab.dart`, `lib/ui/widgets/games/character_tracing_widget.dart`.

**Observed**
- Character grid uses large Thai glyphs and distinct cards.
- Character detail sheet shows Thai glyph, explanation, examples, stroke guide, large drawing canvas, and Clear/Continue actions.
- The sheet is vertically dense; lower actions are not initially visible without scrolling.

**Problems**
- Reading mastery is incorrectly recorded when the detail sheet opens.
- Writing mastery is recorded on Continue even when the learner draws nothing.
- Stroke guidance text is generic and ignores the character parameter.
- The custom painter draws a small number of approximate path templates, not reviewed per-character stroke data.
- The fixed 300 × 300 canvas plus sheet content can push critical actions below the initial viewport.
- The canvas has no equivalent accessible non-gesture interaction for screen-reader users.

**Recommended change**
- Separate “view character” from “practice/assessment”.
- Keep Continue available, but record a writing success only when a defined assessment succeeds.
- Offer “Skip” as a non-mastery path.
- Use per-character reviewed start point, stroke sequence, direction, and path data.
- Keep the canvas visible and actions sticky at the bottom of the sheet; allow content above to scroll.
- Add an accessibility description, stroke instruction text, and a non-drawing way to review the correct sequence.
- Ensure Thai grapheme handling is deliberate; do not blindly treat every Unicode code point in a word as an independent learner-facing character.

**Acceptance**
- Opening a detail sheet never increments reading SRS.
- Skipping drawing never increments writing SRS.
- A validated attempt updates only the character(s) actually assessed.
- Clear resets the current attempt.
- The canvas and actions fit at 360 × 640 dp without clipping.

### 2.6 Tone Studio / rules matrix / tone quiz

**Video:** approximately 04:20–04:50; source: `lib/ui/screens/tone_studio_screen.dart`, `lib/widgets/tone_rule_matrix_widget.dart`, `lib/widgets/tone_discrimination_game_widget.dart`, `lib/ui/theme/app_theme.dart`.

**Observed**
- Three tabs: calculator, rule matrix, tone practice.
- The selected dropdown values appear almost black on the dark surface.
- Tab labels are visibly truncated on the portrait device.
- Tone quiz prompt text has poor contrast.
- Tone Studio labels/quiz feedback mix Slovak and English.

**Source cause**
- Dark theme overrides only some text styles. The matrix uses an unstyled `DropdownButton`, and tone quiz prompts inherit `displayMedium`, which is not explicitly configured in the dark theme.
- The TabBar uses three icon+label tabs with `isScrollable` left at its default `false`.
- Several labels and feedback strings are literals rather than locale-aware helpers.

**Recommended change**
- Define every used Material text role for light and dark themes.
- Pass semantic `style` values to dropdowns and table text.
- Use a scrollable tab bar or compact segmented navigation with fully readable labels.
- Translate every title, tab, prompt, answer feedback, and empty state for supported locales.
- Review tone-rule edge cases with a Thai-language expert; invalid/unusual mark/class combinations must not silently fall through to an unrelated default result.

**Acceptance**
- Dropdown value, labels, prompt, and table text meet contrast requirements in both themes.
- No tab label is truncated at 360 dp.
- Czech, Slovak, and English produce consistent language output.
- Every tone-rule combination is either correctly calculated or explicitly marked unsupported.

### 2.7 Smart Study

**Video:** approximately 05:10–05:30; source: `lib/ui/screens/smart_study_screen.dart`, `lib/services/smart_queue_service.dart`, `lib/ui/screens/study_screen.dart`.

**Observed**
- Three progress badges summarize new/reviewed/studied counts.
- A flip-card interaction is visible; one sampled frame shows the card at an angle, followed later by the stable face.
- Four rating actions appear after reveal.

**Assessment**
- The angled card is likely an intermediate flip-animation frame; do not treat it as a confirmed layout bug.
- The bottom lock notice reduces available space and covers content.
- Error state displays the raw exception string.

**Recommended change**
- Keep the card's current visual concept, but test flip duration, reduced-motion behavior, and stable orientation.
- Use a safe localized error message and log raw details only in diagnostics.
- Ensure rating buttons remain reachable above system navigation and do not get covered by global notices.

**Acceptance**
- Card front/back remain legible during and after flip.
- Rating controls are visible on small portrait screens and landscape.
- Error UI is actionable and does not expose exception details.

### 2.8 New-word detail and vocabulary selection

**Video:** approximately 05:30–06:00; source: `lib/ui/widgets/games/word_intro_card.dart`, `lib/ui/widgets/syllable_xray_widget.dart`, `lib/ui/screens/home_screen.dart`.

**Observed**
- Word detail shows a large Thai form, phonetic form, translation, syllable breakdown, and audio controls.
- Category selection uses a clear list with a pinned Start Learning action.
- Bottom lock feedback competes with the pinned action in the recording.

**Recommended change**
- Preserve the multi-modal word explanation.
- Keep primary study CTA separate from transient alerts.
- Add a future visual glossary image slot for concrete words, but do not make image availability a dependency for core learning.
- Validate long word, phrase, and translation behavior at large font sizes.

---

## 3. Design-system recommendations

### Color

Retain current semantic tokens as the starting point. Do not introduce isolated color changes. Use `DESIGN_SYSTEM.md` for current values and required contrast work.

- `primary` and selected states should be readable on both light and dark surfaces.
- Normal text: target contrast at least 4.5:1.
- Large text and bold display text: at least 3:1.
- Meaningful icons/borders/control boundaries: at least 3:1.
- Every status must have icon/text support, not color alone.
- Do not use low-alpha brand colors for essential text.

### Typography

- Inter for general UI.
- Sarabun for Thai display/body text.
- Never assume `TextTheme` defaults are appropriate for both brightness modes.
- UI body text should start at 16 sp; secondary copy should normally be 14 sp or larger; critical instructional copy should not be 12 sp.
- Support text scaling without clipping.

### Spacing and touch

- Use a 4/8 dp spacing scale.
- Main screen horizontal padding: typically 16–24 dp.
- Section spacing: 16–24 dp.
- Tap targets: at least 48 × 48 dp.
- Keep important actions within thumb reach but out of system-navigation/gesture regions.

### States

Every screen with asynchronous data must provide:
- loading state,
- loaded state,
- empty state,
- recoverable error state,
- retry or exit path where appropriate.

Avoid blank fallbacks and indefinite spinners.

---

## 4. Accessibility checklist

- [ ] 48 dp minimum touch targets for all primary actions.
- [ ] Screen-reader labels for icon-only controls.
- [ ] Selected, correct, incorrect, disabled, and locked states communicated without color alone.
- [ ] Dynamic type / 1.5× and 2× text-scale checks.
- [ ] High-contrast dark and light themes.
- [ ] Reduced-motion support for card flips, shakes, and mascot animation.
- [ ] Handwriting practice has a non-gesture explanation/review path.
- [ ] Thai text uses a font with correct marks, combining behavior, and line height.
- [ ] Focus order remains logical in dialogs, bottom sheets, and games.
- [ ] No fixed bottom message obscures the main action.

---

## 5. Recommended UI implementation order

1. Fix complete dark text theme and tone-screen contrast.
2. Reproduce and fix the blank lesson body.
3. Scope lock feedback and prevent cross-route obstruction.
4. Make Tone Studio tabs readable and fully localized.
5. Improve handwriting sheet layout and assessment feedback.
6. Improve matching screen vertical balance and progress visibility.
7. Run small-screen, large-font, orientation, and accessibility checks.

Do not begin a wholesale restyle before these targeted fixes are measured.

# UI_UX_AUDIT.md — Visual Design, Usability & Accessibility Audit

## 1. Screen-by-Screen Usability & Visual Findings

### 1.1 Welcome Splash & Onboarding (`welcome_splash_screen.dart`, `onboarding_screen.dart`)
- **Finding (`CONFIRMED`)**: `WelcomeSplashScreen` displays `KamzikMascotWidget(state: MascotState.bow)` during asset initialization, and `OnboardingScreen` provides a 4-slide interactive setup (Language selection `sk`/`cs`, Adventure Map intro, Phonetics & TTS voice test, and `"Začať dobrodružstvo"` CTA).
- **UX Recommendation**: Ensure `lib/main.dart` renders `WelcomeSplashScreen` cleanly without flicker during `initializeFromAssets()`, and verify Slide 4 of `OnboardingScreen` persists `onboardingCompleted = true` and routes directly to Tab 1 (`AdventureMapTabWidget`).

### 1.2 Home Screen & 3-Tab Navigation (`home_screen.dart`)
- **Finding (`CONFIRMED`)**: Bottom navigation switches between Tab 1 (`Dobrodružstvo` / `AdventureMapTabWidget`), Tab 2 (`Abeceda & Písanie` / `AlphabetStudioTabWidget`), and Tab 3 (`Kartičky & Prehľad` / `_FlashcardsTabWidget`).
- **UX Problem (`BUG-004`)**: In `--release` builds, Tabs 1 and 2 fail to render if an unhandled async asset exception returns an empty container.
- **Before / After**:
  - *Before*: `AsyncValue.error` returns `const SizedBox.shrink()`.
  - *After*: Render a styled, theme-aware fallback card with `KamzikMascotWidget`, a localized explanation, and an `"Obnoviť dáta"` (Retry) button that invokes `vocabRepository.initializeFromAssets(force: true)` and invalidates the provider.

### 1.3 Adventure Map Tab (`adventure_map_tab.dart`)
- **Finding 1 — Hit Target & Animation Conflict (`BUG-008`, `CONFIRMED`)**: Stepping-stone buttons only register taps when hit dead-center while stationary.
  - *Before*: `AnimatedBuilder` / `Transform.translate` wraps `GestureDetector`, moving the hit box every frame while `WorldSceneryPainter` sits in the `Stack` without `IgnorePointer`.
  - *After*: Wrap `WorldSceneryPainter` in `IgnorePointer(ignoring: true)`. Place `GestureDetector(behavior: HitTestBehavior.opaque)` as the stationary outer parent (`minWidth: 88, minHeight: 88`) wrapping both the animated node circle and its text pill below.
- **Finding 2 — Invisible Progress & Broken Quick-Jump (`BUG-003`, `CONFIRMED`)**: Chapter progress stays at `"0/30 precvičené"` and `🏆 0`, and `"▶ Pokračovať v ceste"` does not respond.
  - *Before*: Progress counter queries only `item.learnedCount` (`interval >= 7`), ignoring newly practiced words (`item.learningCount`).
  - *After*: Compute practiced words as `item.learnedCount + item.learningCount` (`lastRating != null`), light up 1 to 3 gold crowns (`🏆`) based on `completedAdventureNodes` in `AppSettingsService`, and wire `"▶ Pokračovať v ceste"` to scroll to and launch the next uncompleted stepping stone.

### 1.4 Game Lesson Screen & Word Intro Card (`game_lesson_screen.dart`, `word_intro_card.dart`)
- **Finding 1 — `134px` Bottom Overflow & Blocked Continue Button (`BUG-002`, `CONFIRMED`)**:
  - *Before*: `WordIntroCard` uses a rigid `Column` that overflows by `134 pixels` on standard phone screens, clipping the `🔊` and `🐢` buttons. Simultaneously, `KamzikMascotWidget` is positioned in the bottom-left of `GameLessonScreen`'s `Stack` directly on top of the blue `"Pokračovať"` button.
  - *After*: Move `KamzikMascotWidget` into the top header row (wrapped in `IgnorePointer` when decorative). Wrap `WordIntroCard` content inside `Expanded(child: SingleChildScrollView(...))` with compact spacing (`12px` instead of `24px`), pinning the `"Pokračovať"` button inside a fixed bottom `SafeArea` bar.

### 1.5 Character Tracing Modal & Widget (`character_tracing_widget.dart`, `alphabet_studio_tab.dart`)
- **Finding 1 — Vertical Scroll Hijacking (`BUG-001`, `CONFIRMED`)**:
  - *Before*: Dragging vertically on the canvas scrolls the parent `ModalBottomSheet` / `SingleChildScrollView`.
  - *After*: Wrap the `260x260` canvas in a `Listener` (`onPointerDown` / `onPointerUp`) that toggles `_isCanvasTouchActive = true` on the parent scroll view, switching its `physics` to `const NeverScrollableScrollPhysics()` and disabling bottom-sheet drag-to-dismiss while drawing.
- **Finding 2 — Static Floating Arrow & Missing Carrier `อ` (`BUG-009`, `CONFIRMED`)**:
  - *Before*: Red start dot `1 →` floats at a fixed top-right coordinate; dependent vowel `ั` renders alone (`Nakresli znak pre slovo: ั`).
  - *After*: Anchor start dot `1` and curved dashed stroke arrows to per-glyph normalized coordinates (`0.0..1.0`) matching the actual loop/beak of each character, and render combining vowels on a muted carrier consonant `อ` (`อั`).
- **Finding 3 — `91px` Right Overflow & English/Czech Text (`BUG-010`, `CONFIRMED`)**:
  - *Before*: `Výslovnosť` and `Vysvetlenie` sit in a `Row` without `Expanded`, overflowing right by `91 pixels` and showing `"Krátké A uprostřed slabiky / Short A..."`.
  - *After*: Wrap the `Vysvetlenie` card in `Expanded` (or stack vertically on narrow screens) and strip all English suffixes, serving pure Slovak (`sk`) or Czech (`cs`) text from `ScriptCurriculumService`.

### 1.6 Syllable X-Ray & Syllable Lego (`syllable_xray_widget.dart`, `syllable_lego_game.dart`)
- **Finding 1 — Scrambled Thai Script (`BUG-005`, `CONFIRMED`)**:
  - *Before*: Concatenating `initial + vowel + final` renders `มไ` instead of `ไม่`, `ป็เน` instead of `เป็น`, and leaks `ค(implicit`.
  - *After*: Render `syllable.rawSyllable` in valid Thai Unicode order using `RichText` character-role coloring, and display human-readable localized chips (`"skryté krátke 'a'"`, `"znak ticha Karant (์)"`).
- **Finding 2 — Rigid 4-Slot Mismatch (`BUG-006`, `CONFIRMED`)**:
  - *Before*: Always shows 4 linear boxes (`Začiatočná`, `Samohláska`, `Koncová`, `Tón`), fills them blindly from index 0 to 3, and cannot undo placed tiles.
  - *After*: Render a spatial **Vowel Compass** (Left, Top, Bottom, Right around the central Consonant Core) showing only the slots present in the target syllable, with tap-to-remove undo and an active syllable indicator (`"Zostav 1. slabiku: maj (z výrazu: maj pen raj)"`).

## 2. Accessibility & Contrast Compliance Summary
- **WCAG 2.1 AA Contrast**: All foreground/background pairs must achieve at least `4.5:1` for normal text and `3.0:1` for large Thai script (`>= 24sp`) and UI borders.
- **Touch Targets**: Minimum `48x48 dp` for all buttons and tiles; `88x88 dp` for Adventure Map stepping-stone nodes.
- **Line Height for Thai Script**: Enforce `GoogleFonts.sarabun(height: 1.75)` across all widgets so upper vowels (`-ิ, -ี, -ึ, -ื`) and tone marks (`-่, -้, -๊, -๋, -์`) never clip.

