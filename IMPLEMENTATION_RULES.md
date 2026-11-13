# Implementation Rules for Codex, Gemini, and Human Contributors

**Project:** Thajčina / Thai Vocab Pro  
**Applies to:** Flutter/Dart app, content JSON, tests, assets, and build/release workflows  
**Canonical companion documents:** `AGENTS.md`, `MASTER_APP_SPECIFICATION.md`, `IMPLEMENTATION.md`, `LLM_TASKS_BACKLOG.md`, `docs/DEVELOPMENT_BACKLOG.md`

---

## 1. Authority and decision hierarchy

1. `AGENTS.md` contains shared agent safety, ownership, Git, and implementation rules. Follow it.
2. `MASTER_APP_SPECIFICATION.md` defines product and architectural intent. Use the audit addendum at its top to distinguish the current supplied source snapshot from older target-state assumptions.
3. `IMPLEMENTATION.md` and `LLM_TASKS_BACKLOG.md` remain the canonical sequence for the story-upgrade T01–T10 implementation.
4. `docs/DEVELOPMENT_BACKLOG.md` owns audit remediation tasks only. It must not create a competing product specification.
5. `STORY_CURRICULUM_DESIGN.md` owns narrative canon; `assets/story_curriculum.json` owns machine-readable scene content.
6. `docs/DRAFT_CONTENT_PROPOSALS.md` contains proposals, not Thai editorial sign-off.

When documents disagree, do not silently choose one. Record the conflict and ask for a project-owner decision unless a later explicit decision already resolves it.

---

## 2. Architecture constraints

### Required stack

- Keep Flutter and Dart.
- Keep Riverpod for UI/application state.
- Keep Drift + SQLite for persistent learning/story data.
- Keep `VocabRepository` as the vocabulary repository boundary.
- Keep `SrsService` as the canonical word/sentence scheduling implementation.
- Keep current app navigation and four-node chapter-map contract unless an approved specification revision says otherwise.
- Keep the existing offline-first behavior. A network request must not be required to complete the core learning loop.

### Layer ownership

| Layer | Responsibility |
|---|---|
| `lib/ui/screens/` | Route/screen composition and screen-level state presentation |
| `lib/ui/view_models/` | UI orchestration, queues, screen state transitions |
| `lib/ui/widgets/` / `lib/widgets/` | Reusable presentation and game controls |
| `lib/data/repositories/` | Data access, content import, query semantics |
| `lib/data/database/` | Drift tables, schema and migration code |
| `lib/services/` | SRS, audio, story state, backup, permissions, application services |
| `lib/data/models/`, `lib/models/` | Typed domain/transfer models |
| `assets/chapters/` | Canonical chapter vocabulary/sentence data |
| `assets/story_curriculum.json` | Declarative story data |
| `assets/script_curriculum.json` | Thai script curriculum |

Do not introduce a new layer or dependency-injection framework for a single feature.

### Riverpod

- Follow the current Riverpod 3 patterns in this repository (`Notifier`, `AsyncValue`, generated providers where already used).
- UI must distinguish `loading`, `data`, and `error` states.
- Do not run side effects in `build()` except controlled post-frame work that has an explicit idempotency guard.
- Use `ref.watch` for render dependencies and `ref.read` for event handlers.
- Dispose controllers/subscriptions and cancel asynchronous work when the owning widget/service is disposed.
- Do not launch concurrent initialization/migration work from multiple providers.

---

## 3. Data and migration rules

### Words and sentences are distinct

- `Words` and `Sentences` are separate content types.
- A sentence must never be manufactured as a `Word` to reuse a word-only UI or repository API.
- Word counts, chapter statistics, Smart Study, search, and word SRS must exclude sentence content.
- Sentence queues use `SentenceProgress` and `SrsService.reviewSentence()`.
- Sentence token boundaries must come from reviewed `segments` data. Never use whitespace splitting to infer Thai lexical segmentation.
- A sentence without valid reviewed segments is not eligible for sentence-bank gameplay. Keep it available for display/reference if the product rules allow.

### Stable IDs

- Do not renumber chapter IDs `1..80`.
- Use stable content IDs from JSON; never use display text, array position, or translated labels as a persistent key.
- Do not reuse a deleted ID for semantically different content.
- If content identity changes, version the ID and define how progress is migrated.
- Preserve existing `chapter_<id>_node_<index>` compatibility unless a deliberate migration is approved.

### Drift

- Schema changes must be additive by default.
- Update table declarations/migrations and use `dart run build_runner build --delete-conflicting-outputs` to regenerate code.
- Never manually edit `app_database.g.dart`.
- Test fresh database creation and every supported upgrade path.
- Use real v5 fixtures for v5→v6 migration tests.
- Preserve foreign-key dependencies; insert parent/content rows before progress rows.
- A migration must be idempotent or be guarded by a version marker.
- Never delete old rows before reading back and verifying their replacement.
- If matching legacy content is ambiguous, preserve the original record and report it.

### SharedPreferences

- Use the exact constants in `AppSettingsState` / `AppSettingsService`; do not invent near-duplicate keys.
- Completed adventure nodes are stored as a `List<String>` under the canonical completed-nodes key.
- Any legacy key support must be explicit, tested, and eventually documented.
- Do not make SharedPreferences the canonical store for data that belongs in Drift.

---

## 4. Learning and SRS rules

- `SrsService` is the only canonical live scheduler. Do not add or reactivate a second SM-2 scheduler without an approved technical decision.
- Keep word and sentence progress independent.
- A story choice does not change SRS unless it is explicitly an assessed learning response.
- Wrong language answers may schedule a review according to the existing rating policy, but must not reduce NPC affinity or block essential story progress.
- Opening a reference card, playing audio, scrolling, tapping Continue, or skipping an exercise does not prove mastery.
- A reading assessment requires an actual learner answer.
- A writing assessment requires a validated writing attempt. Continue must remain available; a skip path must never be counted as a successful attempt.
- Phonetic support can be reduced only from reliable script progress and the documented mastery rule. A stale UI preference/cache is not proof of mastery.
- New/review/due selection must use the intended entity's progress table and `reviewable`/hidden rules.
- Every lesson question subtype needs an explicit dispatch path and queue-state test.

---

## 5. Story rules

- Story content is declarative JSON; do not hardcode NPC dialogue or choice text in Flutter widgets.
- Story IDs are stable and locale-independent.
- Scene references must resolve to a valid act, NPC, dialogue line, question, choice, target content ID, and optional journal artifact.
- A scene is not playable narrative unless its required content is present and reviewed.
- Do not call an empty scene “complete”. Use an explicit `practiceOnly`/non-story type if that is the intended experience.
- `StoryContentRepository` must validate content before advertising it as loaded.
- `MultiTurnDialogueRunner` owns dialogue presentation/turn interaction, not final lesson-node completion.
- `GameLessonViewModel` owns completion of the entire node queue; `StoryService.completeNode()` must be idempotent.
- XP, affinity, and journal unlocks must happen once and at the specified completion event.
- Affinity never gates core vocabulary/script progress.
- LLM-generated Thai dialogue is draft until reviewed by a qualified Thai speaker/editor.

---

## 6. UI and design system rules

### Colors

- Use `context.themeBackground`, `context.themeSurface`, `context.themePrimary`, `context.themeTextPrimary`, `context.themeTextSecondary`, and `context.statusColors` where appropriate.
- Prefer `Theme.of(context).colorScheme.onSurface` and `onSurfaceVariant` for semantic text in theme-aware components.
- Do not hardcode `Colors.black`/`Colors.white` for general text or surfaces. Fixed white text on a known dark/brand button is acceptable only when its contrast is verified and the button palette is controlled.
- Do not add isolated hex values in feature widgets. Add a semantic token to the theme only when the meaning is reusable.
- Success, warning, error, due, new, learned, hidden, selected, and disabled states must remain distinguishable in both themes.
- Never rely on color alone; add an icon, label, shape, or text cue.

### Typography

- Inter is the general UI family in the current theme.
- Sarabun is the preferred Thai-script family already used by content widgets.
- Keep Thai diacritics/combining marks legible; test line-height and glyph clipping.
- Complete every used Material TextTheme role in both brightness modes. Do not rely on framework default colors.
- General body text should be 16 sp where feasible; secondary/instruction text should usually be at least 14 sp. Do not use 12 sp for essential instructions.
- Support platform text scaling without clipping.

### Layout and interaction

- Minimum touch target: 48 × 48 dp.
- Use responsive constraints, `Expanded`, `Flexible`, `Wrap`, and scroll views to avoid overflow.
- Pinned actions must not overlap system navigation or other transient overlays.
- Important content must not be hidden behind persistent SnackBars.
- Use `SafeArea` where content approaches system bars.
- Tabs must remain readable on the 360 dp narrow portrait target.
- Loading, empty, error, selected, disabled, success, and locked states must be explicit.
- Do not use a blank `SizedBox.shrink()` as a user-visible fallback for an unexpected domain state.
- Prefer local/contextual lock explanation instead of global feedback that persists across routes.

### Animation

- Preserve purposeful animations.
- Provide reduced-motion behavior for flips, shakes, scale effects, and mascot animation.
- Do not interpret a single sampled mid-animation video frame as a persistent layout defect without reproduction.

---

## 7. Accessibility

- Add semantic labels to icon-only buttons.
- Keep 48 dp touch targets.
- Maintain logical focus order in dialogs and bottom sheets.
- Ensure keyboard/screen-reader discoverability for all essential actions.
- Correct/incorrect/locked/selected states must have non-color cues.
- Test text scaling at 1.0×, 1.5×, and 2.0×.
- Provide a non-drawing route to understand the stroke order; do not require gesture-only input to access learning content.
- Respect reduced motion and platform accessibility settings.
- Do not make transient messages the sole way to communicate an essential prerequisite.

---

## 8. Error handling and privacy

- Never display raw `e.toString()` or stack traces to learners.
- Log diagnostic errors only through controlled debug/diagnostic paths; avoid personal data, access tokens, or user-authored sensitive text.
- User-facing errors must be localized and actionable (Retry, Back, Exit, or Open Settings).
- A loading operation must eventually resolve to data, empty, or an error state.
- Do not swallow backup restore errors silently; return counts and an explicit partial-success state.
- Microphone access must be learner-initiated and explained.
- No voice recording begins on screen entry.
- Core study must continue when optional network/audio/permission integrations are unavailable.

---

## 9. Performance and asset rules

- Profile before optimizing.
- Avoid querying every sentence/word in a chapter repeatedly if a bounded query can supply the required data.
- Avoid doing file parsing, database migration, or asset decoding synchronously on the UI thread.
- Use isolates for heavy JSON parsing where the current code already follows that pattern.
- Keep bitmap assets compressed and provide declared dimensions/format.
- Do not add network-only assets to a core offline workflow.
- Every asset path in declarative JSON must exist and be included in `pubspec.yaml`, or have an explicit optional fallback.
- Set an approved APK asset budget before a large illustration pipeline.

---

## 10. Testing and documentation

- Write tests for the bug before or with the fix.
- Never delete/disable tests just to make CI green.
- Test fresh install and database upgrade separately.
- Test dark and light themes, selected locale, narrow portrait, and increased text scale for UI changes.
- For story/content changes, run the JSON validator and test all references.
- For SRS changes, test new/due/future/hidden/incorrect/correct paths.
- For any data migration, test preservation and idempotency.
- Update `MASTER_APP_SPECIFICATION.md` only for product/architecture decisions; update the appropriate backlog/task/status docs for implementation status.
- Keep the current audit docs factual; mark unverified runtime findings as such.
- Record commands actually run. Do not claim a build or test passed if it did not execute.

---

## 11. Supplementary Thai Script, Gesture & Layout Guards (Merged Patch)

- **Thai Unicode & Line Height:** Always render `syllable.rawSyllable` in valid Unicode order via `RichText` (never concatenate `initialConsonant + vowelPattern + finalConsonant + toneMark`) and enforce `GoogleFonts.sarabun(height: 1.8)` (minimum `1.6` in compact pills) so stacked upper vowels and tone marks never clip.
- **Scroll-Arena & Carrier Protection for Tracing:** Lock parent scroll physics (`NeverScrollableScrollPhysics`) when drawing on `CharacterTracingWidget`, pass `enableDrag: false` on bottom sheets hosting a tracing canvas, and prepend light-gray carrier `อ` for dependent vowels (`อั`).
- **Non-Blocking Decorative Layers & Overflow Safety:** Wrap decorative `KamzikMascotWidget` and `WorldSceneryPainter` layers in `IgnorePointer`, wrap card interiors in `Expanded` + `SingleChildScrollView`, wrap multi-line text inside `Row`s with `Expanded`/`Flexible`, and verify constrained layouts at `Size(360, 640)`.
- **Widget & Free-Access Consolidation:** Consolidate active shared widgets under `lib/ui/widgets/` (avoid adding to legacy `lib/widgets/`), and preserve 100% free access across all 80 chapters in `ChapterAccessService` with no active paywall routes.



# IMPLEMENTATION_RULES.md — Mandatory Engineering & Agent Rules

> **Authority:** This specification governs all autonomous coding agents (Gemini, Jules, Codex, Claude, Cursor, Antigravity) and human engineers working on `thai-vocab-pro-smart-srs` (`com.thajcina`). It harmonizes and extends `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, and `.cursorrules`.

---

## 1. Git Checkpointing & Anti-Data-Loss Protocol (NON-NEGOTIABLE)
1. **Mandatory Atomic Commit After Every Task / Phase**:
   - As soon as a backlog task (e.g., `TRC-001`, `LES-001`) compiles and passes `flutter analyze` and its target `flutter test`, you **MUST** commit immediately before starting the next task:
     ```bash
     flutter analyze
     git add -A
     git commit -m "fix(TRC-001): lock parent scroll physics during character tracing"
     ```
2. **Strictly Forbidden Destructive Git Commands**:
   - **NEVER** execute `git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, or `git clean -fd` to recover from a syntax or compiler error. Running those commands wipes out completed work from earlier phases.
   - Fix compiler errors surgically in place. Use `git diff HEAD` to inspect changes since the last task checkpoint.
3. **Zero Temporary `patch_*.dart` Scripts**:
   - Edit Dart and JSON files directly using file-editing tools. Never commit temporary `patch_*.dart` or ad-hoc Python mutation scripts to the repository root.

---

## 2. Architecture & State Management Constraints
1. **Riverpod & ViewModel Separation**:
   - Complex screens (`HomeScreen`, `StudyScreen`, `SmartStudyScreen`, `GameLessonScreen`) must delegate business logic, queue partitioning, and SRS grading to ViewModels in `lib/ui/view_models/`.
   - When modifying `@riverpod` annotated classes or Drift tables (`lib/data/database/app_database.dart`), regenerate code using:
     ```bash
     dart run build_runner build --delete-conflicting-outputs
     ```
2. **Single Canonical Widget Directory (`lib/ui/widgets/`)**:
   - Do **not** create duplicate widgets in both `lib/widgets/` and `lib/ui/widgets/`. All new or refactored shared widgets belong in `lib/ui/widgets/` (and game widgets in `lib/ui/widgets/games/`).
3. **100% Free Curriculum Rule**:
   - All 80 chapters and all features are unlocked for free (`ChapterAccessService` always returns `true`). Never re-introduce paywall gates or subscription upsells.

---

## 3. UI Consistency, Layout & Thai Typography Rules
1. **Thai Script Vertical Line-Height (`GoogleFonts.sarabun`)**:
   - Every `TextStyle` rendering Thai characters (`U+0E00–U+0E7F`) **MUST** use `GoogleFonts.sarabun` with `height: 1.7` to `1.8` so upper vowels (`-ิ, -ี, -ึ, -ื`) and tone marks (`-่, -้, -๊, -๋, -์`) are never clipped.
2. **Valid Unicode Thai Order in `SyllableXrayWidget`**:
   - Never concatenate `initialConsonant + vowelPattern + finalConsonant + toneMark` to render a Thai syllable. Always render `syllable.rawSyllable` in valid Thai Unicode sequence and strip `"(implicit 'a')"` metadata before rendering glyphs.
3. **`RenderFlex` Overflow Prevention (`360x640` Minimum Viewport)**:
   - Wrap multi-word or multi-line text inside `Row` widgets with `Expanded` or `Flexible`.
   - Use `Wrap(spacing: 8, runSpacing: 8)` instead of unconstrained `Row` widgets for breakdown chips and word banks.
   - Keep primary action buttons (`"Pokračovať"`, `"Skontrolovať"`) pinned in a bottom `SafeArea` while wrapping card content in `Expanded` + `SingleChildScrollView`.
4. **Decorative Overlays & Hit-Testing**:
   - Any decorative `CustomPaint` (`WorldSceneryPainter`) or mascot overlay (`KamzikMascotWidget`) placed inside a `Stack` **MUST** be wrapped in `IgnorePointer(ignoring: true)` so it never steals touch events from buttons or map nodes.
   - Interactive map nodes must place `GestureDetector(behavior: HitTestBehavior.opaque)` *outside* any pulsing/scaling `Transform`.
5. **Canvas Gesture Isolation**:
   - Any freehand drawing canvas (`CharacterTracingWidget`) placed inside a scrollable view must lock parent scroll physics (`NeverScrollableScrollPhysics`) on pointer down and use `details.localPosition` exclusively.

---

## 4. Theme & Localization Rules
1. **Light & Dark Mode Token Enforcement**:
   - Never hardcode `Colors.white` or `Colors.black87` on card surfaces or text. Always use `context.themeBackground`, `context.themeSurface`, `context.themeTextPrimary`, `context.themeTextSecondary`, `context.statusColors`, and `context.linguisticColors`.
2. **Slovak (`sk`) and Czech (`cs`) Parity (`lib/utils/language_helper.dart`)**:
   - All user-facing strings must be localized in both Slovak (`sk`) and Czech (`cs`) via `AppTexts`.
   - Never leave English explanations (e.g., `"/ Short A..."`, `"(implicit 'a')"`) in UI widgets or curriculum services.
   - Always select `word.sk` / `word.skph` when `lang == 'sk'` (fallback `word.cz` / `word.czph`) and `word.cz` / `word.czph` when `lang == 'cs'`.

---

## 5. Data Persistence & Regression Prevention
1. **Idempotent Database Seeding**:
   - `VocabRepository.initializeFromAssets()` must never wipe `cardProgress`, `scriptMastery`, or user streaks when updating chapter content. Always use `insertOnConflictUpdate` inside a transaction.
2. **Mandatory Verification Gate**:
   - Every task requires running `flutter analyze` (0 errors, 0 warnings) and `flutter test` (100% pass rate) before completion.
