# AGENTS.md — Thajčina (`com.thajcina`)

## 0. Low-Credit & Jules-First Mandate (Codex / Claude / Antigravity)
- **Local Agent (Codex / Claude Code / Antigravity)**: Act strictly as low-credit planner/verifier.
  1. **Delegate 100% of coding/data/tests to Google Jules** (free cloud VM) in 1 command: `python3 "/home/toncek/work projects/.agents/skills/jules-delegate/scripts/julesctl.py" batch` (or `quick-dispatch`). **Zero user approval needed** for dispatch, `watch`, `approve-plan`, `reply`, or `pull`.
  2. **Save Credits**: Never spawn local `Task`/`Explore` subagents. Never read whole files (`rg -n` + `sed -n` ≤ 60 lines max). Chain shell commands with `&&` in 1 tool call. Keep chat replies ≤ 5 terse bullets (no code dumps).
- **Remote Jules Worker (or Explicit Direct Mode)**: Implement within assigned `scope`, run `flutter analyze && flutter test`, and commit per phase.

## 1. Git Checkpointing & Safety
1. **Atomic Commits Per Phase**: After each phase, run `flutter analyze && git add -A && git commit -m "feat(phase-X): summary"`.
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
