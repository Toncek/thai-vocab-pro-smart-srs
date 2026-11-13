# LLM_TASKS_BACKLOG.md — AI Agent Execution Interface & Prompt Playbook

> **Document Version:** 2.0  
> **Status:** Active (Execution Playbook — NOT an independent task list)  
> **Owner:** Shared AI Operations (`Antigravity` + `Codex`)  
> **Last Audited:** 2026-11-13  
> **Authoritative Task List:** [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) *(single source of truth for all `TASK-001`..`TASK-027` specs and status)*

---

## 1. Execution Protocol for LLM Agents

Do **NOT** duplicate task descriptions or create alternate IDs here. Always follow this workflow:

1. **Read Governance & Rules First:** Load [AGENTS.md](AGENTS.md) and [IMPLEMENTATION_RULES.md](IMPLEMENTATION_RULES.md). Check `git status` and ensure no conflicting agent is editing the same working tree.
2. **Pick One Canonical Task:** Select the highest-priority `TODO` task in [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) whose dependencies are satisfied.
3. **Update Status on Claim:** Set `Status: IN_PROGRESS` in [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) (or pass in structured handoff notes if parallelizing in separate worktrees).
4. **Implement & Verify:**
   - Make minimal, clean changes in `lib/` and `test/`.
   - Never use forbidden destructive git commands (`git reset --hard`, `git stash`, `git checkout -- .`, `git restore .`, `git clean -fd`).
   - Run `flutter analyze` (`0` issues) and `flutter test` (`100%` passing).
5. **Close & Sync Docs:**
   - Update the task's `Status: DONE` and check off acceptance criteria in [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md).
   - Mark any resolved `BUG-xxx` as `FIXED` in [BUG_REGISTER.md](BUG_REGISTER.md) with exact file/line evidence.
   - Commit **only when the user authorizes committing** (per [AGENTS.md](AGENTS.md)).

---

## 2. Canonical Task Queue & Agent Allocation Index

*(Default owner guidance per [AGENTS.md](AGENTS.md): **Antigravity** for architecture, cross-cutting design, curriculum analysis; **Codex** for focused Dart/Flutter edits, refactoring, tests, and debug loops.)*

| Task ID | Milestone | Priority | Suggested Owner | Dependencies | Summary |
|---|---|---|---|---|---|
| `TASK-004` | M01 | `P0` | Codex | — | Replace blank `SizedBox.shrink()` fallback & raw `$err` text |
| `TASK-008` | M02 | `P1` | Codex | — | Surface `StoryContentRepository.load()` errors & run `validate()` |
| `TASK-007` | M02 | `P1` | Codex | — | Centralize `storyService.completeNode()` in `GameLessonViewModel` |
| `TASK-002` | M00 | `P1` | Codex | — | Replace silent `catch` blocks in `CloudBackupService` restore |
| `TASK-013` | M04 | `P1` | Antigravity / Codex | — | Complete `AppTheme.darkTheme` + WCAG `ThaiLinguisticColors` |
| `TASK-010` | M03 | `P1` | Codex | — | Schedule-aware `SentenceProgress` SRS selection |
| `TASK-005` | M01 | `P1` | Codex | `TASK-013` | Multi-syllable `1/N` stepper & polish in `SyllableLegoGame` |
| `TASK-017` | M05 | `P1` | Antigravity (+Thai review) | Editorial sign-off | Eliminate 33 PUA glyphs (`docs/PUA_GLYPH_REPORT.json`) |
| `TASK-016` | M05 | `P2` | Antigravity (+Thai review) | Editorial sign-off | Expand Chapter 23 & diversify 7 repeated sentence chapters |
| `TASK-009` | M02 | `P0` | Antigravity (+Thai review) | `TASK-008`, `016`, `017` | Author remaining `319` story scenes in `assets/story_curriculum.json` |
| `TASK-014` | M04 | `P2` | Codex | — | Replace global Adventure Map `SnackBar`s with scoped feedback |
| `TASK-015` | M04 | `P2` | Codex | — | Localize hardcoded Slovak UI copy & scroll `ToneStudioScreen` tabs |
| `TASK-001` | M00 | `P2` | Codex | — | Curated per-character tracing stroke paths & modal polish |
| `TASK-003` | M00 | `P2` | Codex | — | Manual curriculum re-sync trigger in `AboutScreen` |
| `TASK-006` | M01 | `P3` | Codex | — | Audit game phonetics replay & `MatchPairsGame` spacing |
| `TASK-011` | M03 | `P2` | Antigravity / Codex | — | OBEC 4-stage script gating & Gor Gai reference anchors |
| `TASK-012` | M03 | `P2` | Codex | `TASK-011`, `015` | Stage 3+ tap-to-peek in lesson quizzes & embedded Tone Studio tab |
| `TASK-018` | M05 | `P2` | Antigravity | — | Provide 8 biome backdrops or formal procedural painter contract |
| `TASK-019` | M06 | `P2` | Codex | `TASK-013` | Unify duplicate `FlashcardWidget` & `lib/widgets/` tree |
| `TASK-020` | M06 | `P2` | Codex | — | Remove dormant `PaywallScreen` & `BillingService` nav routes |
| `TASK-021` | M06 | `P2` | Codex | — | Wrap animated scenery & mascot painters in `RepaintBoundary` |
| `TASK-022` | M07 | `P2` | Codex | `TASK-007` | Unit tests for untested services (`StoryService`, `ScriptMasteryService`, etc.) |
| `TASK-023` | M07 | `P2` | Codex | `TASK-004`, `007`, `010` | ViewModel tests for `GameLessonViewModel` & `SmartStudyViewModel` |
| `TASK-024` | M07 | `P2` | Codex | `TASK-004`, `013`, `015` | `360x640` overflow, contrast & gesture-lock regression tests |
| `TASK-025` | M07 | `P3` | Antigravity | `M00`–`M06` | Explore optional offline illustrated vocabulary contract |
| `TASK-026` | M07 | `P3` | Antigravity | `M00`–`M06` | Explore optional speaking/pronunciation UX |
| `TASK-027` | M08 | `P0` | Codex / QA | `TASK-001`..`024` | Release APK device verification, CI check & sign-off |

---

## 3. Reusable Prompt Templates

### A. Code / Bugfix Execution Prompt (`TASK-xxx`)
```text
Read AGENTS.md, IMPLEMENTATION_RULES.md, DESIGN_SYSTEM.md, and TASK-xxx in DEVELOPMENT_BACKLOG.md.
Inspect only the relevant source files with rg and ranged reads.
Implement TASK-xxx cleanly without breaking existing progress preservation, Thai Unicode rawSyllable rendering, or scroll-lock guards.
Add/update tests covering every acceptance criterion.
Run `flutter analyze` (0 issues) and `flutter test` (100% pass).
Do NOT commit unless explicitly authorized. Report modified files, exact test results, and suggested BUG_REGISTER.md / DEVELOPMENT_BACKLOG.md updates.
```

### B. Curriculum / Story Content Authoring Prompt (`TASK-009`, `TASK-016`, `TASK-017`)
```text
Read AGENTS.md, STORY_CURRICULUM_DESIGN.md, docs/DRAFT_CONTENT_PROPOSALS.md, and TASK-xxx in DEVELOPMENT_BACKLOG.md.
Draft natural Thai lines + authentic Czech (`cz`), Slovak (`sk`), and `czph`/`skph` transcriptions using only target/known chapter vocabulary where practical.
Flag all newly authored Thai/phonetic items clearly as pending qualified native Thai reviewer sign-off before release approval.
Verify `test/curriculum_content_validator_test.dart` passes with zero PUA codepoints (`U+E000..U+F8FF`).
```

---

## 4. Historical Gen 1 Tasks (`T01`–`T10`) Disposition

V1 prompt specs `T01`–`T10` drove the initial Story Upgrade (`80f810f`..`e93e223`). Structural phases (`T01`, `T03`, `T04`) are **completed and verified in code**; remaining incomplete deliverables from `T02` and `T05`–`T10` have been merged into canonical `TASK-xxx` IDs above (see [IMPLEMENTATION.md](IMPLEMENTATION.md) Section 4 and [DOCUMENTATION_V2_MIGRATION_MAP.md](DOCUMENTATION_V2_MIGRATION_MAP.md)).
