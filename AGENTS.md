# AGENTS.md — Thajčina (`com.thajcina`)

> **Document Version:** 2.0  
> **Status:** Active (Canonical Agent Governance & Workflow)  
> **Owner:** Shared AI Operations Governance (Antigravity + Codex)  
> **Last Audited:** 2026-11-13  
> **Related Docs:** [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [LLM_TASKS_BACKLOG.md](LLM_TASKS_BACKLOG.md) · [TESTING_STRATEGY.md](TESTING_STRATEGY.md)

---

## 1. Shared Operating Rules: Antigravity + Codex

`AGENTS.md` is the single source of truth for agent governance across Antigravity (`agy`) and Codex (`codex`). Both subscriptions are active peers; use official subscription authentication only (never API keys, unofficial OAuth bridges, or paid API billing for normal work).

### 1.1 Task Ownership & Provider Allocation
- Select **one owner per task**.
- **Antigravity (`agy`):** Preferred for broad analysis, specifications, architecture, feature decomposition, cross-cutting design, and complex reasoning.
- **Codex (`codex`):** Preferred for focused implementation, Dart/Flutter/Kotlin edits, refactoring, build tooling, tests, compile/debug loops, and verification.
- Invoke the second provider for independent review only when the task warrants spending the extra allowance.

### 1.2 Model Selection & Quota Hygiene
- Prefer the highest-capability model appropriate in the live selector when available: e.g., high-reasoning models for complex architecture/debugging and faster flash/routine models for mechanical work. Never hard-code model IDs into scripts or assume selector availability.
- Check quota/usage limits (`/usage` or `/quota` in Antigravity; `/status` in Codex) before long sessions. Keep AI Credit Overages disabled unless explicitly authorized.
- Never restart an in-flight task on the second provider while the first may have modified files in the same working tree.

### 1.3 Handoffs & Documentation Hierarchy
- Check `git status` before starting work and preserve unrelated user changes.
- Before handing off across agents, record a concise structured summary (objective, decisions, modified files, test results, remaining work) or update the active task note in [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md).
- Never let two agents edit the same working tree concurrently; parallel implementation requires separate Git worktrees.
- Follow canonical Documentation V2.0 ownership (see [README.md](README.md)). Do not create duplicate spec/backlog documents or ad-hoc task lists.

---

## 2. Git Safety & Anti-Data-Loss Protocol

1. **Commit & Push Policy (Authoritative):** Always commit (staging only task-related files while preserving unrelated user changes) and push to the active remote branch when you finish work, after required verification (`flutter analyze` and relevant `flutter test` checks) passes—unless the user explicitly instructs otherwise.
2. **Forbidden Destructive Commands:** **NEVER** run `git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, or `git clean -fd`. Fix errors surgically in place and inspect changes with `git diff HEAD`.
3. **No Temporary Patch Scripts:** Edit files directly with file-editing tools. If any temporary script (`patch_*.dart`, helper scripts) is ever created, delete it before running `flutter analyze` and never commit it.
4. **Phase Verification:** Run `flutter analyze` (expect `0` issues) and relevant `flutter test` targets after each implementation phase. Report exact commands run and exact counts observed.

---

## 3. Core Project Stack & Verification Commands

- **Stack:** Flutter (Material 3, Primary Teal `#00897B`), Riverpod (`ConsumerWidget`/`Notifier`, ViewModels in `lib/ui/view_models/`), Drift SQLite (`AppDatabase` `schemaVersion = 6`), `SharedPreferences` (`AppSettingsService`), `flutter_tts`.
- **Verification Commands:**
  - `flutter pub get`
  - `dart run build_runner build --delete-conflicting-outputs`
  - `dart run tools/bump_version.dart patch` (ALWAYS run before building a release AAB/APK for Google Play Console so `versionCode` is strictly incremented)
  - `flutter analyze` (must pass with `0` issues)
  - `flutter test` (all active tests must pass; on Linux hosts missing unversioned `libsqlite3.so`, set `LD_LIBRARY_PATH` to a directory symlinking `libsqlite3.so -> libsqlite3.so.0`)
- **CI Workflows:** [.github/workflows/ci.yml](.github/workflows/ci.yml) and [.github/workflows/build-apk.yml](.github/workflows/build-apk.yml).

---

## 4. Non-Negotiable Product & Engineering Guardrails

1. **100% Free Offline Access:** Thajčina is a 100% free, offline-first 80-chapter Thai SRS game for Slovak (`sk`/`skph`) and Czech (`cs`/`czph`) learners (`ChapterAccessService` returns `AccessTier.free`). Do not introduce paywalls or lock chapters behind billing tiers.
2. **Coding & Thai Script Constraints:** Follow [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md) strictly—especially:
   - Render `syllable.rawSyllable` directly in Thai Unicode order; never concatenate components or leak `"(implicit"` text.
   - Lock parent scroll physics during tracing gestures and wrap decorative `KamzikMascotWidget` / `WorldSceneryPainter` layers in `IgnorePointer`.
   - Use theme helpers (`context.themeBackground`, `context.themeSurface`, `context.themePrimary`) and `GoogleFonts.sarabun(height: 1.6..1.8)`.
   - Never expose raw `e.toString()` exceptions in UI.
   - Use [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) + [LLM_TASKS_BACKLOG.md](LLM_TASKS_BACKLOG.md) when picking implementation tasks.
3. **Documentation-Only vs. Code Changes:** Do not modify application source code during documentation tasks, and keep code diffs separate from doc updates unless explicitly paired. Read targeted ranges (`rg` + ranged reads) and verify symbols before citing them.

## Local Image Generation (`vega64_generate_image` / `vega64-img`)
- Generate Thajčina chapter scenery, Kamzík mascot illustrations, and Play Store graphics locally via the `vega64_generate_image` MCP tool or `~/.local/bin/vega64-img` (SDXL Lightning 4-step with `--vae-tiling`; auto-pauses/restarts `vega64-llm.service`).
- Keep art aligned with Material 3 teal (`#00897B`) and the warm fantasy aesthetic, and package generated assets offline in the app bundle in accordance with the 100% free offline access rule.
