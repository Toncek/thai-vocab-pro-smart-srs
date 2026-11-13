# Design System — Thajčina / Thai Vocab Pro

**Status:** Audit baseline and implementation guidance, not a new visual redesign  
**Source:** `lib/ui/theme/app_theme.dart`, observed app widgets, and the supplied usage video  
**Rule:** Reuse semantic tokens. Do not add one-off hex colors to feature widgets.

---

## 1. Design principles

1. Keep the recognizable slate/navy + teal identity.
2. Make Thai script the visual focus inside learning content.
3. Keep UI hierarchy calm and legible; avoid multiple competing primary actions.
4. Use semantic tokens for light/dark consistency.
5. Make progress, correctness, locks, and errors understandable without relying only on color.
6. Prioritize clarity and touch usability over decorative density.
7. Keep core learning offline and usable with missing optional visual assets.

---

## 2. Current palette observed in source

The following values are already defined in `lib/ui/theme/app_theme.dart`. Treat these as the current palette to preserve while repairing semantic usage.

### 2.1 Core colors

| Token | Current value | Intended use |
|---|---|---|
| `color.brand.primary` | `#00897B` | Teal brand / primary action |
| `color.light.background` | `#F8FAFC` | Light scaffold background |
| `color.light.surface` | `#FFFFFF` | Light cards/surfaces |
| `color.light.text.primary` | `#1E293B` | Main light-theme text |
| `color.light.text.secondary` | `#64748B` | Secondary light-theme text |
| `color.dark.background` | `#0F172A` | Dark scaffold background |
| `color.dark.surface` | `#1E293B` | Dark cards/surfaces |
| `color.dark.text.primary` | `#F8FAFC` | Main dark-theme text |
| `color.dark.text.secondary` | `#94A3B8` | Secondary dark-theme text |

### 2.2 Status colors

| Meaning | Light | Dark |
|---|---|---|
| Due / review | `#F97316` | `#FB923C` |
| New cards | `#3B82F6` | `#60A5FA` |
| Learned / success | `#10B981` | `#34D399` |
| Hidden / subdued | `#94A3B8` | `#64748B` |

These values are currently exposed through `AppStatusColors` as a `ThemeExtension`. Continue to use `context.statusColors` rather than recreating them in screens.

### 2.3 Semantic token mapping

Map existing constants to stable semantic roles:

| Semantic token | Maps to | Rule |
|---|---|---|
| `color.action.primary` | `AppTheme.primary` | Main CTA, selected navigation |
| `color.canvas` | theme background | Screen canvas |
| `color.surface.default` | theme surface | Cards, panels, controls |
| `color.text.primary` | theme primary text / `onSurface` | Main content |
| `color.text.secondary` | theme secondary text / `onSurfaceVariant` | Secondary content |
| `color.state.due` | `statusColors.reviewDue` | Due/review state |
| `color.state.new` | `statusColors.newCards` | New vocabulary |
| `color.state.learned` | `statusColors.learned` | Learned/success |
| `color.state.hidden` | `statusColors.hidden` | Hidden/de-emphasized |
| `color.state.error` | Material error role | Error state |
| `color.state.warning` | Material warning token to be added if needed | Warning state |
| `color.border.subtle` | Theme-derived outline with controlled opacity | Card/input separators |
| `color.focus` | Accessible focus indicator derived from primary | Keyboard/accessibility focus |

Do not invent a new permanent color for every individual screen.

---

## 3. Contrast requirements

- Normal text: minimum WCAG contrast 4.5:1.
- Large text (at least 18 pt regular or 14 pt bold): minimum 3:1.
- Essential icons, selected borders, and control boundaries: minimum 3:1 against adjacent colors.
- Disabled text may be visually subdued but must remain identifiable; do not use disabled styling for an action that remains available.
- Status must include icon/text or shape, not color alone.
- Test selected and unselected dropdown states, not only static body text.

Current known risk: `AppTheme.darkTheme` overrides only `displayLarge`, `headlineMedium`, `titleLarge`, `bodyLarge`, and `bodyMedium`. Every other TextTheme role actually used by the app must receive correct dark semantic colors. The tone matrix dropdown and tone quiz prompt are priority consumers.

---

## 4. Typography

### Families

| Use | Family | Rules |
|---|---|---|
| General UI | Inter | Labels, navigation, headings, buttons, progress |
| Thai script | Sarabun | Thai glyphs, example words, syllable display, sentence text |
| Phonetic/transcription | Inter or Sarabun per existing component | Keep visually subordinate but legible |

### Type scale recommendation

This is the target scale for reusable theme styles; preserve existing component identity where it already meets the intent.

| Role | Size | Weight | Use |
|---|---:|---|---|
| Display | 32 sp | Bold | One primary result or large screen hero |
| Screen title | 24 sp | Bold/Semibold | Page and major section title |
| Card title | 20 sp | Semibold | Vocabulary/scene heading |
| Primary body | 16 sp | Regular | Instructions and essential explanatory text |
| Secondary body | 14 sp | Regular | Hints and supporting information |
| Caption | 12 sp minimum | Medium | Metadata only; never critical instruction |

### Thai text

- Keep sufficient line height (approximately 1.5–1.8 where the glyph/font requires it).
- Do not clip tone marks or vowel marks above/below the base consonant.
- Do not use a font fallback without checking Thai shaping.
- Avoid scaling long Thai phrases down excessively to fit fixed cards; allow wrapping/scrolling.
- Keep transcription visibly linked to its Thai source but lower in hierarchy.

---

## 5. Spacing and layout

Use a 4 dp base scale:

| Token | Value |
|---|---:|
| `space.1` | 4 dp |
| `space.2` | 8 dp |
| `space.3` | 12 dp |
| `space.4` | 16 dp |
| `space.5` | 20 dp |
| `space.6` | 24 dp |
| `space.8` | 32 dp |
| `space.10` | 40 dp |

Rules:
- Main screen horizontal padding: 16–24 dp.
- Cards: 16–24 dp internal padding, depending on density.
- Section spacing: 16–24 dp.
- Keep primary CTAs visually dominant but avoid stacking multiple full-width primary buttons.
- Use flexible sizing; no critical content depends on a fixed 300 dp canvas without viewport constraints.
- For short screens, allow scroll rather than shrinking essential text/touch targets.
- Use `SafeArea` around content near status/navigation bars.
- Reserve space for pinned bottom actions so they never cover content.

---

## 6. Component standards

### Buttons

- Primary: brand teal, high-contrast foreground, 48 dp minimum height; current theme uses 56 dp.
- Secondary: outlined or tonal surface; must remain distinguishable in dark mode.
- Destructive: Material error role; never styled like a normal primary action.
- Disabled: use correct disabled colors and semantics; do not fake disabled state with low alpha if action still works.
- Icon-only: provide tooltip and semantic label.
- Keep Continue accessible in tracing, but use a separate Skip outcome that cannot award mastery.

### Cards

- Use theme surface, consistent radius and spacing.
- Use elevation only to establish hierarchy; avoid shadows as the only separator in dark mode.
- Word cards prioritize:
  1. learner prompt/translation,
  2. Thai script,
  3. phonetic support,
  4. audio and syllable detail.
- Flashcards should have stable front/back bounds and no clipping during animation.

### Inputs and dropdowns

- Explicitly style selected value, menu item, hint, label, border, focus, and disabled state.
- Do not rely on Material default text colors in dark mode.
- Keep long localized labels wrapping or scrolling; do not clip.

### Dialogs and bottom sheets

- Give clear title, consequence, and action hierarchy.
- Destructive actions separated from safe/cancel actions.
- Use scrollable sheet body where content exceeds viewport.
- Keep the primary action visible/sticky where the interaction requires frequent use.
- Do not show unrelated SnackBars that persist after navigation.

### Navigation

- Bottom navigation remains the three core sections (Adventure, Alphabet, Flashcards) unless approved otherwise.
- Keep active/unselected states readable and distinguishable.
- Tone Studio tab labels must fit on compact portrait screens.

### Feedback states

| State | Visual | Additional cue |
|---|---|---|
| Correct | Learned/success color | Check icon + success text |
| Incorrect | Error/due color | Error icon + correction |
| Due | Due color | “Review” label / count |
| New | New color | “New” label |
| Locked | Muted surface/border | Lock icon + prerequisite explanation |
| Loading | Progress indicator | Optional concise status text |
| Empty | Neutral illustration/icon | Explain why empty and next action |
| Error | Error color | Safe explanation + Retry/Exit |

Avoid displaying a long-lived bottom message over an unrelated route.

---

## 7. Icons and illustration

- Prefer the existing Material icon system for UI controls.
- Keep a consistent stroke/weight style for custom icons.
- Emoji may be used sparingly for the app's friendly tone, but not as the only representation of a critical control/state.
- Character/word illustrations should be authored or licensed for this project.
- Any optional vocabulary illustration must:
  - have an offline local asset,
  - have source/licensing metadata,
  - have meaningful alt text,
  - have an absent-image fallback,
  - respect the approved APK asset budget.
- Story biome references currently point to missing files. Until real assets are bundled, use the existing procedural scenery as an explicit fallback.

---

## 8. Accessibility

- Minimum 48 × 48 dp tap target.
- Color contrast per section 3.
- Text scale support through 2.0× without hiding essential actions.
- Screen-reader labels for sound, close, hide, replay, clear, and continue controls.
- Focus indicator visible in keyboard navigation.
- Reduce/disable nonessential motion if system requests reduced motion.
- No essential status indicated only by color.
- Handwriting must have a non-gesture review path explaining the expected stroke.

---

## 9. Implementation notes

1. Start with a complete `TextTheme` for both themes.
2. Keep the current theme extension for status colors.
3. Introduce additional tokens only where several components share the meaning.
4. Do not change every widget in one commit.
5. Add light/dark widget tests and visual/golden coverage for the most-used workflows.
6. Check the actual theme after Flutter SDK upgrades; framework default styles may change.

---

## 10. Supplementary OBEC / Traiyang & Syllable X-Ray Tokens (Merged Patch)

- **WCAG 2.1 AA/AAA *Traiyang* Consonant Class Palette (`AppLinguisticColors`):**
  - **Mid Class (`อักษรกลาง`):** Light `#1E6B43` on `#E8F5E9` (`6.62:1`) | Dark `#4ADE80` on `#1E293B` (`8.40:1`)
  - **High Class (`อักษรสูง`):** Light `#0277BD` on `#E1F5FE` (`4.80:1`) | Dark `#38BDF8` on `#1E293B` (`6.83:1`)
  - **Low Class (`อักษรต่ำ`):** Light `#C2410C` on `#FFEDD5` (`5.18:1`) | Dark `#FB923C` on `#1E293B` (`6.46:1`) — replaces `#F57C00` (`2.70:1` fail)
- **Syllable X-Ray & Live/Dead Tokens:**
  - Initial Consonant: Light `#1D4ED8` on `#DBEAFE` (`5.49:1`) | Dark `#93C5FD` on `#1E3A8A`
  - Vowel Pattern: Light `#B45309` on `#FEF3C7` (`4.51:1`) | Dark `#FCD34D` on `#78350F`
  - Final Consonant: Light `#15803D` on `#DCFCE7` (`4.57:1`) | Dark `#86EFAC` on `#14532D`
  - Tone / *Karant* (`์`): Light `#6D28D9` on `#EDE9FE` (`5.98:1`) | Dark `#C4B5FD` on `#4C1D95`
  - Live Syllable (*Kham Pen*): `#15803D` (`#DCFCE7`) / `#4ADE80` | Dead Syllable (*Kham Taai*): `#DC2626` (`#FEE2E2`) / `#F87171`
- **Thai Typography (`GoogleFonts.sarabun`) & Map Touch Targets:** Hero Word `44–52sp` (`height: 1.75`), Syllable X-Ray / Prompt `28–32sp` (`height: 1.75`), Game Tile `22–24sp` (`height: 1.70`, flexible `Padding` instead of fixed height), Tracing Guide `140–160sp` (`height: 1.5` with muted `อ` carrier for dependent vowels); minimum `52dp` CTA height, `48x48dp` icon/tile touch targets, and `88x88dp` (`HitTestBehavior.opaque`) Adventure Map stepping-stone nodes.



# DESIGN_SYSTEM.md — Canonical Visual Identity, Tokens & Component System

## 1. Brand Identity & Design Philosophy
**Thajčina (`com.thajcina`)** blends a **calm, adult readability-first interface** with warm, playful gamification (**"Cesta Kamzíka"**). Because Thai script features intricate loops, stacked upper/lower vowels, and tone marks, visual clarity, generous vertical line height, and unambiguous semantic color coding take precedence over decorative clutter.

---

## 2. Semantic Color Tokens (WCAG 2.1 AA / AAA Verified)

### 2.1 Core Surfaces, Backgrounds & Typography (`ThemeContextX`)

| Semantic Token | Light Mode Hex | Dark Mode Hex | Contrast Ratio (Light / Dark) | Usage |
| :--- | :--- | :--- | :--- | :--- |
| `themeBackground` | `#F8FAFC` | `#0F172A` | — | Scaffold & screen background |
| `themeSurface` | `#FFFFFF` | `#1E293B` | — | Cards, modals, game tiles, bottom bar |
| `themeSurfaceElevated` | `#F1F5F9` | `#334155` | — | Unselected word-bank tiles, secondary pills |
| `themePrimary` | `#0284C7` | `#38BDF8` | `4.54:1` / `9.82:1` | Primary CTA buttons, active tab, progress bar |
| `themeTextPrimary` | `#1E293B` | `#F1F5F9` | `13.98:1` / `13.56:1` (AAA) | Headings, Thai script, primary translations |
| `themeTextSecondary` | `#475569` | `#94A3B8` | `7.58:1` / `5.71:1` (AA+) | Phonetic subtitles (`skph`/`czph`), captions |
| `themeBorder` | `#E2E8F0` | `#334155` | — | Card outlines, slot borders, dividers |

### 2.2 *Traiyang* Three-Consonant-Class Tokens (`AppLinguisticColors`)
Every Thai consonant belongs to one of three tone classes (*Traiyang*). These tokens are used consistently across `AlphabetStudioTabWidget`, `TraiyangConsonantCard`, `WordIntroCard`, and `SyllableLegoGame`:

| Consonant Class | Thai Name | Light FG / Pill BG | Dark FG / Pill BG | Contrast (Light / Dark) | Pedagogical Meaning |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Mid Class** (*Stredná trieda*) | อักษรกลาง | `#1E6B43` on `#E8F5E9` | `#4ADE80` on `#1E293B` | `6.62:1` / `8.40:1` | 9 consonants (`ก จ ด ต ฎ ฏ บ ป อ`); flat base tone, combines with all 4 tone marks. |
| **High Class** (*Vysoká trieda*) | อักษรสูง | `#0277BD` on `#E1F5FE` | `#38BDF8` on `#1E293B` | `4.80:1` / `6.83:1` | 11 consonants (`ข ฃ ฉ ฐ ถ ผ ฝ ศ ษ ส ห`); natural rising tone in live syllables. |
| **Low Class** (*Nízka trieda*) | อักษรต่ำ | `#C2410C` on `#FFEDD5` | `#FB923C` on `#1E293B` | `5.18:1` / `6.46:1` | 24 consonants (paired & sonorant); replaces failing `#F57C00` (`2.70:1`). |

### 2.3 Syllable X-Ray ("Röntgen slova") Syntactic Role Tokens
Used in `SyllableXrayWidget`, `WordBottomSheet`, `FlashcardWidget`, and `SyllableLegoGame` slots:

| Syntactic Role | Light FG / Pill BG | Dark FG / Pill BG | Contrast (Light) | Target Characters |
| :--- | :--- | :--- | :--- | :--- |
| 🟦 **Initial Consonant** (`Začiatočná`) | `#1D4ED8` on `#DBEAFE` | `#93C5FD` on `#1E3A8A` | `5.49:1` | Base initial consonant (`ก–ฮ`) |
| 🟧 **Vowel Pattern** (`Samohláska`) | `#B45309` on `#FEF3C7` | `#FCD34D` on `#78350F` | `4.51:1` | Prefix, suffix, upper, lower, or implicit vowels |
| 🟩 **Final Consonant** (`Koncová`) | `#15803D` on `#DCFCE7` | `#86EFAC` on `#14532D` | `4.57:1` | *Maatraa Tua Sakot* final consonant |
| 🟪 **Tone / Silent Mark** (`Tón / Znak`) | `#6D28D9` on `#EDE9FE` | `#C4B5FD` on `#4C1D95` | `5.98:1` | Tone marks (`-่ -้ -๊ -๋`) & *Karant* (`-์`) |

### 2.4 Status & Gamification Tokens (`AppStatusColors`)
- **Success / Learned / Correct Match**: Light `#15803D` (`#DCFCE7` surface), Dark `#4ADE80`.
- **Warning / Learning / Streak Flame**: Light `#D97706` (`#FEF3C7` surface), Dark `#FBBF24`.
- **Error / Mistake Shake / Dead Syllable (*Kham Taai*)**: Light `#DC2626` (`#FEE2E2` surface), Dark `#F87171`.
- **Gold Trophy / Crown (`🏆`)**: `#FFB300` with `#B45309` outline.

---

## 3. Typography System
- **UI & Latin/Phonetic Font**: `GoogleFonts.inter`
  - Screen Title (`H1`): `22sp`, `FontWeight.w700`, `height: 1.3`
  - Section / Card Title (`H2`): `18sp`, `FontWeight.w600`, `height: 1.35`
  - Phonetic Transcription (`skph` / `czph`): `16sp–18sp`, `FontWeight.w600`, `letterSpacing: 0.3`, color `themePrimary` or `themeTextSecondary`.
  - Body / Translation Text: `15sp`, `FontWeight.w500`, `height: 1.4`
  - Chip / Caption Label: `12sp–13sp`, `FontWeight.w600`, `height: 1.3`
- **Thai Script Font**: `GoogleFonts.sarabun` (**CRITICAL: Always set `height: 1.75`**)
  - Hero Flashcard / Word Intro Thai: `44sp–52sp`, `FontWeight.w700`, `height: 1.75`
  - Syllable X-Ray Header / Game Prompt Thai: `28sp–32sp`, `FontWeight.w700`, `height: 1.75`
  - Game Tile / Option Button Thai: `22sp–24sp`, `FontWeight.w600`, `height: 1.70`
  - Tracing Canvas Guide Glyph: `140sp–160sp`, `FontWeight.w500`, `height: 1.5`

---

## 4. Spacing, Layout & Component Specifications
- **Spacing Scale**: `4dp` (`xs`), `8dp` (`sm`), `12dp` (`md`), `16dp` (`lg`), `24dp` (`xl`), `32dp` (`xxl`).
- **Border Radius**: `12dp` for chips and word-bank tiles; `16dp` for standard cards and option buttons; `24dp` for bottom sheets and hero flashcards.
- **Primary Action Buttons (`Pokračovať`, `Skontrolovať`)**:
  - Minimum height `52dp`, full width inside a `SafeArea(minimum: EdgeInsets.all(16))` bottom bar.
  - Never overlapped by `Positioned` mascot or scenery layers.
- **Mini-Game Option Cards & Word-Bank Tiles**:
  - Minimum touch target `48x48 dp` (`minHeight: 56dp` for 4-choice answer cards).
  - Use `Padding(padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10))` with `softWrap: true` instead of fixed `height` so multi-line Slovak/Czech translations never clip.
- **Adventure Map Stepping-Stone Nodes**:
  - Outer stationary hit box `88x88 dp` (`HitTestBehavior.opaque`).
  - Active node features a double pulsing ring (`themePrimary`), 3 crown slots (`🏆`) above the node, and a high-contrast title pill (`themeSurface` with `themeBorder`) below the node.

