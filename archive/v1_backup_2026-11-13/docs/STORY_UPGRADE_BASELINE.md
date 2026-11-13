# Kamzík's Thai Odyssey — Story Upgrade Baseline Report (Task T01)

**Document:** `docs/STORY_UPGRADE_BASELINE.md`  
**Task:** T01 — Baseline verification and implementation map  
**Date:** 11 November 2026  
**Status:** Baseline Complete & Verified  

---

## 1. Verified Architecture & Environment

### 1.1 Toolchain & Package Identity
- **Flutter Version:** 3.44.0-0.2.pre (channel beta, revision `8dc49c65cc`, Engine revision `86ee39d259`)
- **Dart SDK Version:** 3.12.0-327.3.beta (`build 3.12.0-327.3.beta`) on `linux_x64`
- **Application Package:** `thajcina`
- **Android Application ID:** `com.thajcina` (from Android Gradle config)
- **Pubspec Version:** `1.0.0+3` (`sdk: ">=3.4.3 <5.0.0"`)
- **State Management:** Riverpod 3.x (`flutter_riverpod: ^3.3.1`, `riverpod_annotation: ^4.0.2`, `riverpod_generator: ^4.0.3`)
- **Database / Persistence:** Drift 2.31.0 (`drift: ^2.28.2`, `sqlite3: ^2.4.0`, `sqlite3_flutter_libs: ^0.5.42`, `drift_dev: ^2.28.0`)
- **Audio / Media:** `flutter_tts: ^4.2.5`, `just_audio: ^0.10.6`
- **Billing / Purchases:** `in_app_purchase: ^3.2.0`
- **Cloud Backup:** `googleapis: ^13.2.0`, `google_sign_in: ^6.2.2`, `shared_preferences: ^2.3.0`

### 1.2 Database Schema (v5 Baseline)
The active database is defined in `lib/data/database/app_database.dart`:
- **Current `schemaVersion`:** `5`
- **Defined Tables:**
  1. `Chapters` (`id` int autoIncrement, `name` text, `orderIndex` int)
  2. `Words` (`id` int autoIncrement, `chapterId` int references Chapters, `cz` text, `sk` text, `th` text, `czph` text, `skph` text, `syllablesJson` text nullable, `en` text default `''`)
  3. `CardProgress` (`wordId` int PK references Words, `easeFactor` real, `interval` int, `repetitions` int, `nextReviewDate` dateTime, `isHidden` bool default false, `lastRating` int nullable, `isSynced` bool default false)
  4. `ScriptProgress` (`charId` text PK, `readingEaseFactor` real, `readingInterval` int, `readingRepetitions` int, `readingNextReviewDate` dateTime, `writingEaseFactor` real, `writingInterval` int, `writingRepetitions` int, `writingNextReviewDate` dateTime)
- **Omissions in v5:** There are no `Sentences`, `SentenceProgress`, `StoryProgress`, `NpcAffinity`, or `JournalArtifacts` tables in v5.

---

## 2. Source File Map by Feature Area

| Feature Area | Key Files in Repository | Responsibility & Status |
|---|---|---|
| **Database & Schema** | `lib/data/database/app_database.dart`<br>`lib/data/database/app_database.g.dart` | SQLite schema v5 via Drift; migrations 1->5. Needs additive migration to v6. |
| **Content Repository** | `lib/data/repositories/vocab_repository.dart` | Loads assets, parses chapters, manages word & card progress queries. |
| **Curriculum Assets** | `assets/chapters/chapter_01.json` .. `chapter_80.json`<br>`assets/script_curriculum.json`<br>`assets/curriculum.json` | 80 active chapter JSONs; `script_curriculum.json` active; `curriculum.json` unbundled legacy blueprint. |
| **Lesson Queue & Flow** | `lib/ui/view_models/game_lesson_view_model.dart`<br>`lib/ui/screens/game_lesson_screen.dart` | 4-node lesson dispatcher, `GameQuestion` queue, scoring and SRS updates. |
| **Games & Tracing** | `lib/ui/widgets/games/word_intro_card.dart`<br>`lib/ui/widgets/games/match_pairs_game.dart`<br>`lib/ui/widgets/games/story_encounter_game.dart`<br>`lib/ui/widgets/games/syllable_lego_game.dart`<br>`lib/ui/widgets/games/character_tracing_widget.dart`<br>`lib/ui/widgets/games/sentence_word_bank_game.dart`<br>`lib/ui/widgets/games/listening_ears_game.dart` | Minigames for node activities; `StoryEncounterGame` is currently just a 4-choice vocabulary quiz. |
| **Adventure Map** | `lib/ui/screens/tabs/adventure_map_tab.dart`<br>`lib/ui/widgets/world_scenery_painter.dart` | Stepping stone node map per chapter; reads `completedAdventureNodes`. |
| **SRS Review** | `lib/services/srs_service.dart`<br>`lib/ui/view_models/study_view_model.dart`<br>`lib/ui/screens/study_screen.dart` | Authoritative live SM-2 scheduling service (`srsServiceProvider`). |
| **Orphaned Scheduler** | `lib/services/sm2_scheduler.dart` | Duplicate scheduler, only referenced in `test/services/sm2_scheduler_test.dart`. |
| **Cloud Backup** | `lib/services/cloud_backup_service.dart`<br>`lib/models/cloud_backup_model.dart` | Backs up `cardProgress`, `scriptProgress`, streak, and settings to Google Drive. |
| **Settings & Storage** | `lib/services/app_settings_service.dart` | Persistent preferences (`SharedPreferences`): audio, phonetics, node completions. |
| **Access & Monetisation** | `lib/services/chapter_access_service.dart`<br>`lib/services/billing_service.dart` | Tier management; `ChapterAccessService` currently returns free access for all chapters. |
| **Alphabet Studio** | `lib/ui/screens/tabs/alphabet_studio_tab.dart`<br>`lib/services/script_curriculum_service.dart` | Consonants/vowels reference; does NOT write to `ScriptProgress`. |

---

## 3. Confirmed Defects & Nuances Checked

### 3.1 Importer Sentence-to-Word Merging (Verified)
- In `lib/data/repositories/vocab_repository.dart` (lines 124–157):
  ```dart
  final wordsJson = data['words'] as List<dynamic>? ?? [];
  final sentencesJson = data['sentences'] as List<dynamic>? ?? [];
  final allItems = [...wordsJson, ...sentencesJson];
  ```
  Sentences (`s_X_Y`) are merged directly into `allItems` and inserted into the `Words` table.
- ID generation assigns `(chapterId * 1000 + idx)` consecutively across both words and sentences.
- Any learner review results for sentences are stored in `CardProgress` referencing these synthetic `wordId` keys.
- **Correction:** Sentences were **not dropped**, but **mis-modeled as words**. Splitting sentences into a dedicated `Sentences` table (T04) must remap existing sentence progress rather than deleting it.

### 3.2 Four-Way Lesson Partition & Truncation (Verified)
- In `lib/ui/view_models/game_lesson_view_model.dart` (lines 98–108):
  ```dart
  final int length = sortedWords.length;
  final int batchSize = (length / 4).ceil().clamp(3, 4).toInt();
  final startIndex = length > 0 ? (nodeIndex * batchSize) % length : 0;
  ```
- Because `batchSize` is clamped to a maximum of 4:
  - If a chapter has 20–25 words, 4 nodes * 4 words = 16 words covered.
  - Words at index 16 and above are **never** scheduled in nodes 0, 1, 2, or 3.
  - Furthermore, `GameType.sentenceBank` is declared in the enum and dispatched in `GameLessonScreen`, but **never** added to the queue in `GameLessonViewModel`.

### 3.3 ScriptProgress Orphaned from Learning Flows (Verified)
- `ScriptProgress` table is created in schema v4 and seeded in `initializeFromAssets`.
- It is backed up and restored in `CloudBackupService`.
- **However**, `AlphabetStudioTabWidget` and related character practice screens **never write to or read from `ScriptProgress`**. Script learning does not update review intervals or dates.

### 3.4 SrsService vs. Sm2Scheduler (Verified)
- `srsServiceProvider` (`SrsService`) is the single canonical scheduler used by `GameLessonViewModel`, `StudyViewModel`, `SmartStudyViewModel`, and `StudyScreen`.
- `Sm2Scheduler` is completely orphaned and unused across the entire application codebase (tested only by `sm2_scheduler_test.dart`).

### 3.5 CloudBackupService Settings Key Discrepancies (Verified)
A severe mismatch exists between `AppSettingsService` and `CloudBackupService`:
- `AppSettingsService` uses:
  - `auto_play_thai_on_reveal`
  - `reverse_card_direction`
  - `show_phonetics_in_games`
  - `sound_effects_enabled`
  - `haptics_enabled`
  - `completed_adventure_nodes` (as `List<String>`)
- `CloudBackupService` reads:
  - `auto_play_thai` (mismatch)
  - `reverse_card` (mismatch)
  - `show_phonetics` (mismatch)
  - `sound_effects` (mismatch)
  - `completed_adventure_nodes` (calls `prefs.getString` instead of `prefs.getStringList`)

### 3.6 Curriculum Assets Status
- `assets/chapters/chapter_01.json` through `chapter_80.json`: 80 files exist and are bundled by `pubspec.yaml` (`- assets/chapters/`).
- `assets/curriculum.json`: Exists on disk (23 KB), describes an 8-block x 10-chapter curriculum, but is **not** bundled in `pubspec.yaml` and is not imported by the repository.
- `assets/script_curriculum.json`: Bundled and active.

### 3.7 Content Defects in Chapter JSONs
- **Chapter Titles (`name_en`):**
  - Ch 15: `"Additional names I"` (Czech/Slovak: "Prídavné mená I" -> Adjectives I)
  - Ch 16: `"Additional names II"` (Adjectives II)
  - Ch 18: `"Proverbs"` (Slovak: "Príslovky" -> Adverbs)
  - Ch 21: `"Words with "` (Truncated label for Mai Muan)
  - Ch 70: `"Rates, scales"` (Slovak: "Miery, váhy" -> Measures and Weights)
  - Ch 77: `"World - mountains, rivers, world parties"` (Slovak: "Svetové strany" -> Cardinal Directions)
- **Ch 30 Thai Spelling:**
  - `w_30_0` is `"ห้องน่งั ลน่"` with misplaced vowel mark `ั` after consonant `ง` and missing tone mark on `ลน่`. Correct standard Thai is `ห้องนั่งเล่น`.
- **Chapter 23 Vowel Anomaly:**
  - Contains only 2 vocabulary words (`อักขระ` and `สระ`).
- **Repetitive Generic Sentences:**
  - Chapters 11, 12, and 17–21 repeat the exact same 5 generic boilerplate sentences ("คำนี้แปลว่าอะไรครับ", etc.).
- **Private Use Area (PUA) Characters:**
  - Scan revealed exactly 33 PUA characters (e.g., U+F706, U+F708, U+F709) across chapter vocabulary and syllable fields (e.g., Ch 19, 26, 27, 31, 32, 35, 36, 39, 45, 48, 49). These are font-specific presentation glyphs that must be reviewed rather than blindly bulk-replaced.

---

## 4. Baseline Test & Verification Results

### 4.1 Verification Commands Run
1. `flutter --version && dart --version`:
   - Flutter 3.44.0-0.2.pre • Dart 3.12.0-327.3.beta. Exited 0.
2. `flutter pub get`:
   - Dependencies resolved cleanly. Exited 0.
3. `dart format --output=none --set-exit-if-changed lib test`:
   - Formatted 130 files (93 files have existing formatting differences under Dart 3.12 default formatter). Exited 1.
4. `flutter analyze`:
   - Found 1 existing deprecation issue:
     `info • 'withOpacity' is deprecated and shouldn't be used. Use .withValues() • lib/widgets/tone_practice_card.dart:113:22 • deprecated_member_use`
5. `flutter test` (System environment):
   - SQLite FFI dynamic library requirement:
     On native Linux, Dart FFI looks for `libsqlite3.so`. The host has `/usr/lib/x86_64-linux-gnu/libsqlite3.so.0` and pre-built `libsqlite3.so` in `/tmp/sqlite_lib/libsqlite3.so`.
     When run without specifying library path, SQLite-dependent tests threw:
     `Invalid argument(s): Failed to load dynamic library 'libsqlite3.so'`.
6. `LD_LIBRARY_PATH=/tmp/sqlite_lib flutter test`:
   - **Result:** **161 of 161 tests passed! (100% PASS)**
   - All 37 test files succeeded across widgets, database repository helpers, audio cache, SRS calculations, and UI tabs.

---

## 5. Risks to Learner Data, Chapter IDs, and Billing

1. **CardProgress Foreign Key Loss on Split (Critical):**
   - In v5, sentence IDs were generated as `(chapterId * 1000 + idx)` and stored as `wordId` in `CardProgress`.
   - If sentences are migrated to a `Sentences` table and deleted from `Words`, existing `CardProgress` rows for sentences would fail foreign key constraints or be orphaned.
   - **Mitigation:** The v6 migration must create `Sentences` and `SentenceProgress`, copy progress records to `SentenceProgress` using the legacy ID map, and only clean up after verification.
2. **Chapter ID Stability:**
   - 80 chapters are keyed `1..80`. Any change to IDs would invalidate user completion flags in `AppSettings.completedAdventureNodes` (`chapter_{id}_node_{nodeIndex}`) and chapter stats.
   - **Rule:** Never renumber chapter IDs.
3. **Billing Entitlements:**
   - `ChapterAccessService` currently returns `AccessTier.free` for all chapters.
   - Upgrading story progression must respect this service without hardcoding new locked barriers that break current offline access.

---

## 6. Recommended Execution Order (T02 – T10)

The backlog tasks are cleanly decoupled and should be executed in exact sequential order:

1. **T02 — Curriculum source-of-truth, content validator, and data repair:**
   - Build repeatable content QA validator test.
   - Repair verified English labels (`name_en`) and Ch 30 spelling `ห้องนั่งเล่น`.
   - Produce machine-readable PUA character inventory.
   - Draft natural contextual sentences for Ch 11, 12, 17–21 and expansion for Ch 23 (marked draft).
2. **T03 — Drift schema v6 additive migration:**
   - Add `Sentences`, `SentenceProgress`, `StoryProgress`, `NpcAffinity`, `JournalArtifacts` tables additively.
   - Implement clean v5 -> v6 migration strategy with migration tests preserving all user progress.
3. **T04 — Split sentence import and preserve legacy progress:**
   - Update `VocabRepository` to separate `words` and `sentences`.
   - Remap legacy sentence card progress to `SentenceProgress`.
4. **T05 — Story content models, asset validator, and StoryService:**
   - Define data models for story dialogue, NPC profiles, scene nodes, and choices.
5. **T06 — Typed lesson questions, correct four-way partition, and sentence gameplay:**
   - Upgrade `GameQuestion` to typed polymorphism (`WordQuestion`, `SentenceQuestion`, etc.).
   - Fix 4-node batching calculation to cover 100% of chapter vocabulary.
   - Re-enable `SentenceWordBankGame` with reviewed segments.
6. **T07 — StoryEncounterGame 2.0 multi-turn dialogue vertical slice:**
   - Replace 4-choice vocabulary quiz with multi-turn narrative dialogue.
7. **T08 — Eight-act Adventure Map, NPC Affinity, and Travel Journal:**
   - Group 80 chapters into 8 acts with regional backdrops, NPC relationship tracking, and journal unlocking.
8. **T09 — Memory Echoes, script mastery, and relevant tone widgets:**
   - Hook `ScriptProgress` into active alphabet practice; add review echoes and tone training.
9. **T10 — Backup v2, localization/theme fixes, and release regression:**
   - Align `CloudBackupService` settings keys and serialize new tables; full regression verification.

---

## 7. Task T01 Conclusion

- Baseline inspection and verification are complete.
- No application source code, JSON data, or dependencies were altered in T01.
- All defects and architectural nuances noted in `LLM_TASKS_BACKLOG.md` were confirmed against the live codebase.
- **Task T02 is safe to begin.**
- *Note:* The historical v5 combined word/sentence schema was superseded by Drift schema v6 and AUD-001 legacy sentence reconciliation.
