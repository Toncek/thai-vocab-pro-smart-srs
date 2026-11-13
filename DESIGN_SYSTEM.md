# DESIGN_SYSTEM.md — Thajčina Visual, Typography & Accessibility System

> **Document Version:** 2.0  
> **Status:** Active (Canonical Visual & UI Token Spec)  
> **Owner:** Design & Frontend Leads  
> **Last Audited:** 2026-11-13 (verified against `lib/ui/theme/app_theme.dart`)  
> **Related Docs:** [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) · [UI_UX_AUDIT.md](UI_UX_AUDIT.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md)

---

## 1. Brand Palette & Authoritative Color Decision

> **V2.0 Conflict Resolution:** V1 Audit B temporarily referenced `#0284C7` (Sky Blue), whereas `AppTheme.primary` in `lib/ui/theme/app_theme.dart` and V1 Audit A specify **Teal `#00897B`**. **Teal `#00897B` is the canonical primary brand color.**

### 1.1 Core Surface & Semantic Tokens
| Token / Extension Helper | Light Mode | Dark Mode | Usage |
|---|---|---|---|
| `AppTheme.primary` / `context.themePrimary` | `#00897B` (Teal 600) | `#26A69A` / Teal family | Primary actions, progress indicators, active tabs, audio buttons |
| `context.themeBackground` | Light canvas (`AppTheme.lightTheme`) | Dark canvas (`AppTheme.darkTheme`) | Screen scaffolds (`Scaffold.backgroundColor`) |
| `context.themeSurface` | Light elevated card | Dark elevated card | Cards, choice tiles, bottom sheets, word pieces |
| `context.themeTextPrimary` | High-contrast ink | High-contrast light ink | Primary Thai, SK/CS meanings, headings |

### 1.2 Prohibited Hardcoded Colors (Active Cleanup in `TASK-013`)
Do **NOT** use hardcoded colors that break Dark Mode or fail WCAG AA contrast (`4.5:1` normal text, `3.0:1` large text):
- Avoid `Colors.white` / `Colors.black` / `Colors.black87` on adaptive cards, speech bubbles, and choice containers.
- Avoid `Colors.green.shade50` / `Colors.red.shade50` without dark-mode surface counterparts (`MultiTurnDialogueRunner:395-396`).
- Avoid raw `#F57C00` (`Color(0xFFF57C00)`) text/badges on light surfaces (measured `2.70:1` WCAG failure in Low-Class *Traiyang* badges in `WordIntroCard:183` and `SyllableXrayWidget:60-97`). Replace via a semantic `ThemeExtension` (e.g., `ThaiLinguisticColors` with WCAG-AA-verified light & dark foreground/background pairs for High/Mid/Low consonant classes and Live/Dead syllables).

---

## 2. Thai Script & Multilingual Typography

- **Primary Font Family:** `GoogleFonts.sarabun(...)` for all Thai script displays.
- **Mandatory Line Height (`height: 1.6..1.8`):** Thai stacked diacritics—upper vowels (` ิ ี ึ ื ั `), tone marks (` ่ ้ ๊ ๋ `), and lower vowels (` ุ ู `)—clip vertically at default Material line heights (`1.1–1.2`). Every prominent Thai `Text` / `RichText` style MUST specify `height` between `1.6` and `1.8`.
- **Complete `TextTheme` Coverage (`BUG-004` / `TASK-013`):** Both `AppTheme.lightTheme` and `AppTheme.darkTheme` must explicitly populate all slots consumed by UI screens (`displayLarge`, `displayMedium`, `headlineMedium`, `titleLarge`, `bodyLarge`, `bodyMedium`). *(Verified gap: `AppTheme.darkTheme:194-218` currently defines only 5 styles, omitting `displayMedium` used by `tone_discrimination_game_widget.dart:102`.)*

---

## 3. Linguistic & Component Patterns

1. **Syllable X-Ray (`SyllableXrayWidget`):**
   - Render `syllable.rawSyllable` directly via `RichText`—never concatenate `initial + vowel + final` strings.
   - Display *Traiyang* class chip + Live/Dead syllable indicator using semantic tokens and concise localized explanation (`vowelExplanation`).
2. **Dependent Vowel Carrier (`CharacterTracingWidget`):**
   - Prefix/anchor dependent vowels (such as `ั`, `ิ`, `ี`, `ุ`, `ู`) with a muted carrier **`อ`** so learners see exact spatial position above, below, before, or after the baseline consonant.
   - Always render step start number (`1`), directional guide (`➔`), phonetics, and audio button cleanly without colliding with drawing bounds.
3. **Spatial Compass (`SyllableLegoGame`):**
   - Arrange consonant, left/top/right/bottom vowel, final consonant, and tone mark slots cleanly around the central initial consonant anchor, supporting tap-to-undo and multi-syllable stepping (`TASK-005`).
4. **Decorative Mascot & World Scenery:**
   - Wrap `KamzikMascotWidget` overlays and `WorldSceneryPainter` layers in `IgnorePointer` (and `RepaintBoundary` once `TASK-021` lands) so decorative animation never blocks buttons or stepping stones.

---

## 4. Responsive Layout & Viewport Contract (`360x640`)

- **Minimum Design Viewport:** `Size(360, 640)` portrait with accessibility text scaling up to `1.3x`.
- **Layout Guards:**
  - Multi-badge headers and X-Ray rows MUST use `Wrap` instead of unbounded `Row`.
  - Scrollable modal sheets and lesson cards MUST wrap content cleanly in `SingleChildScrollView` (avoiding `Expanded` inside unbounded scroll columns—prefer `MainAxisSize.min` or bounded heights).
  - Multi-tab bars with `> 3` tabs (including `ToneStudioScreen`) MUST set `isScrollable: true` (`TASK-015`).
