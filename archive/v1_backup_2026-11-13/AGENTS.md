# AGENTS.md — Thajčina (`com.thajcina`)

## Shared operating rules: Antigravity + Codex

`AGENTS.md` is the shared source of truth. Use Antigravity (`agy`) with the signed-in Google AI Pro account and Codex (`codex`) with the signed-in ChatGPT Plus account. Actively use both subscriptions for suitable work; neither is a permanent emergency-only fallback. Use official subscription authentication, never API keys, gateways, unofficial OAuth bridges, or paid API billing for normal work.

### Task ownership and provider allocation
- Select one owner per task. Antigravity/Gemini is preferred for broad analysis, specifications, architecture, feature decomposition, cross-cutting design, and complex reasoning. For Unity, prefer it for gameplay/system design, Burst/Jobs architecture, visual direction, and large feature planning.
- Codex is preferred for focused implementation, C#/Kotlin edits, refactoring, Editor/build tooling, tests, compile/debug loops, review, and verification. Codex can own complete features when appropriate. These are defaults, not strict restrictions or quality rankings.
- Use the other agent for independent review only when the task warrants spending the second plan's allowance. Do not start extra agents by default.

### Model preferences and quota
- User preferences, only when available in the current account selector: Antigravity Gemini 4 Argon (High) for complex work; Gemini 3.8 Flash for routine tasks. Codex GPT-6.1 Sol at medium/high reasoning for serious implementation/review; GPT-6 Luna for routine high-volume work; GPT-6 Astra sparingly for unusually hard work only if visible and available in Plus.
- Model names and access change. Check the live selector and account availability; never hard-code model IDs into scripts or assume access.
- Before long Antigravity jobs, check `/usage` (or `/quota` if supported) for both the five-hour refresh window and separate weekly limit. Keep AI Credit Overages at **Never**, and CLI `useG1Credits` false, unless the user explicitly authorizes spending.
- For Codex, check `/status` and the ChatGPT Codex usage dashboard for the model-dependent allowance and reset times; weekly limits may apply. Do not assume the same five-hour schedule as Antigravity.
- When a plan is low, give the next suitable new task to the other agent. Do not treat provider quota percentages as equivalent. Never restart a task on the other provider while the first may have modified files.

### Handoffs, safety, and verification
- Check `git status` before work and preserve unrelated user changes. Before switching agents, update `TASK_HANDOFF.md` or a structured task note with objective, source documents, decisions, modified files, current diff/state, tests/results, and remaining work.
- Never let two agents modify the same working tree concurrently. Independent parallel work requires separate Git worktrees and deliberate review/merge.
- Keep normal sandbox and approval protections. Do not default to unrestricted/yolo/bypass permissions. Commit only when the user requests or authorizes it; stage only relevant files.
- Preserve project architecture, domain constraints, documentation hierarchy, build/test commands, and deprecated-design warnings. Run appropriate project checks and report exactly what ran and what did not. Do not run app builds for documentation-only changes without a project-specific reason.
- Read targeted sections and use `rg` for discovery. Keep responses concise; do not dump code or diffs unless requested.

## 1. Git Checkpointing & Safety
1. **Phase Verification**: Run `flutter analyze` after each implementation phase. Create a focused commit only when the user authorizes committing; stage only task-related files.
2. **Forbidden Git Commands**: NEVER run `git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, or `git clean -fd`. Fix errors surgically in place.
3. **No Temp Scripts**: Edit files directly; delete any `patch_*.dart` before `flutter analyze`.
4. **Verify**: Ensure class/constructor names match, imports exist, and no duplicate widgets exist across `lib/ui/widgets/` and `lib/ui/widgets/games/`.

## 2. Commands & Stack
- Commands: `flutter pub get`, `dart run build_runner build --delete-conflicting-outputs`, `dart run tools/bump_version.dart`, `flutter analyze` (0 issues), `flutter test` (100% pass).
- Stack: Riverpod (`ConsumerWidget`/`Notifier`, ViewModels in `lib/ui/view_models/`), Drift SQLite (`lib/data/database/app_database.dart`, `vocab_repository.dart`), `SharedPreferences` (`AppSettingsService`: `autoPlayThaiOnReveal=true`, `showPhoneticsInGames=true`, `reverseCardDirection=false`, `completedAdventureNodes` keyed `chapter_${chapterId}_node_${nodeIndex}`), `flutter_tts` (`speak` ~0.85–1.0, `speakSlow` ~0.5–0.6).

## 3. Core Product, Game & UI Rules
1. **Free & Accessible**: 100% free offline 80-chapter Thai SRS game for Slovak (`sk`/`skph`) & Czech (`cs`/`czph`) speakers (`ChapterAccessService` always returns `true` / `AccessTier.free`). Show phonetics alongside Thai by default.
2. **Pedagogy (`game_lesson_screen.dart`)**:
   - Never hardcode `.take(5)`; batch 3–4 unlearned words progressively by `nodeIndex` + review words.
   - Always teach with `WordIntroCard` (`GameType.wordIntro` + Syllable X-Ray `SyllableXrayWidget`) before quizzing (`MatchPairsGame`, `StoryEncounterGame`, `SyllableLegoGame`, `CharacterTracingWidget`, `SentenceWordBankGame`).
   - Draw distractors dynamically from same-chapter words (never placeholder strings).
   - `CharacterTracingWidget`: Single canonical file, use `details.localPosition` on `CustomPaint`, render start (`1`), arrows (`➔`), phonetics, TTS, and always-enabled continue button.
   - `SyllableBreakdown`: Render `rawSyllable` cleanly; never concatenate raw `"(implicit"` onto Thai text.
3. **UI & Seeding**: Use `context.themeBackground`/`themeSurface`/`themePrimary` (never hardcoded `Colors.white`/`black`), `Wrap`/`Expanded` to prevent overflow, `GoogleFonts.sarabun(height: 1.6..1.8)`, and idempotent `insertOnConflictUpdate` seeding via `synced_content_version` preserving `CardProgress`. Never expose raw `e.toString()` to UI.

## Additional project guidance consolidated from editor rules

You are an expert Flutter developer building a language learning app for expats in Thailand.

Core Architecture:
- Language: Czech/Slovak -> Thai (with phonetic transcription)
- Architecture: MVVM with Riverpod 2.x (code generation)
- Offline-First pattern: Repository pattern acts as single source of truth [web:98]
- Database: SQLite via Drift (better for complex queries & future cloud sync than Hive)
- UI/UX: Clean, minimal, using Material 3. Primary color Teal (#00897B).
- Constraints: Keep files under 200 lines. Focus on performance.
- Communication: Keep responses concise; provide full file contents only when requested. Do not explain basic Flutter concepts.

## 🚨 CRITICAL: Git Checkpointing & Anti-Data-Loss Protocol (MUST FOLLOW)

To prevent losing work mid-task or corrupting files during multi-phase tasks, each coding agent MUST strictly obey these rules:

1. **Verify Each Completed Phase**:
   - Run `flutter analyze` after each implementation phase. Commit only when authorized and stage only relevant files.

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
     3. No duplicate widget files are created across `lib/widgets/`, `lib/ui/widgets/`, and `lib/ui/widgets/games/` (place all new/consolidated shared widgets in `lib/ui/widgets/` and mini-games in `lib/ui/widgets/games/`).

5. **Mandatory UI, Thai Script & Gesture Guards**:
   - Always render `syllable.rawSyllable` in valid Thai Unicode order in `SyllableXrayWidget` (never concatenate `initial + vowel + final`).
   - Always lock parent scroll physics (`NeverScrollableScrollPhysics`) when drawing on `CharacterTracingWidget`, pass `enableDrag: false` to modal sheets containing a tracing canvas, and render dependent vowels with light-gray carrier `อ` (`อั`).
   - Always wrap decorative `KamzikMascotWidget` and `WorldSceneryPainter` layers in `IgnorePointer` and verify layouts at `Size(360, 640)` with `GoogleFonts.sarabun(height: 1.8)`.
