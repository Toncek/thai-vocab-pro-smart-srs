import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'package:sqlite3/sqlite3.dart';

part 'app_database.g.dart';

class Chapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get orderIndex => integer()();
}

class Words extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get chapterId => integer().references(Chapters, #id)();
  TextColumn get cz => text()();
  TextColumn get sk => text()();
  TextColumn get th => text()();
  TextColumn get czph => text()();
  TextColumn get skph => text()();
  TextColumn get syllablesJson => text().nullable()();
  TextColumn get en => text().withDefault(const Constant(''))();
}

class CardProgress extends Table {
  IntColumn get wordId => integer().references(Words, #id)();
  RealColumn get easeFactor => real()();
  IntColumn get interval => integer()();
  IntColumn get repetitions => integer()();
  DateTimeColumn get nextReviewDate => dateTime()();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  IntColumn get lastRating => integer().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  IntColumn get lapseCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {wordId};
}

class ScriptProgress extends Table {
  TextColumn get charId => text()(); // The character e.g. "ก"
  RealColumn get readingEaseFactor => real().withDefault(const Constant(2.5))();
  IntColumn get readingInterval => integer().withDefault(const Constant(0))();
  IntColumn get readingRepetitions =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get readingNextReviewDate => dateTime()();

  RealColumn get writingEaseFactor => real().withDefault(const Constant(2.5))();
  IntColumn get writingInterval => integer().withDefault(const Constant(0))();
  IntColumn get writingRepetitions =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get writingNextReviewDate => dateTime()();

  @override
  Set<Column> get primaryKey => {charId};
}

class Sentences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get contentKey => text().unique()();
  IntColumn get chapterId => integer().references(Chapters, #id)();
  TextColumn get sourceId => text()();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();
  TextColumn get th => text()();
  TextColumn get cz => text()();
  TextColumn get sk => text()();
  TextColumn get en => text().withDefault(const Constant(''))();
  TextColumn get czph => text().withDefault(const Constant(''))();
  TextColumn get skph => text().withDefault(const Constant(''))();
  TextColumn get segmentsJson => text().nullable()();
  TextColumn get tagsJson => text().nullable()();
  IntColumn get difficulty => integer().withDefault(const Constant(1))();
  BoolColumn get reviewable => boolean().withDefault(const Constant(true))();
}

class SentenceProgress extends Table {
  IntColumn get sentenceId => integer().references(Sentences, #id)();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get interval => integer().withDefault(const Constant(0))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextReviewDate => dateTime()();
  IntColumn get lastRating => integer().nullable()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  IntColumn get lapseCount => integer().withDefault(const Constant(0))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {sentenceId};
}

class StoryProgress extends Table {
  IntColumn get chapterId => integer().references(Chapters, #id)();
  IntColumn get nodeIndex => integer()(); // 0-3
  TextColumn get status => text().withDefault(
      const Constant('locked'))(); // locked, available, inProgress, completed
  TextColumn get sceneId => text().nullable()();
  IntColumn get dialogueTurnIndex => integer().withDefault(const Constant(0))();
  TextColumn get storyFlagsJson => text().nullable()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  IntColumn get xpAwarded => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {chapterId, nodeIndex};
}

class NpcAffinity extends Table {
  TextColumn get npcId => text()();
  IntColumn get score => integer().withDefault(const Constant(0))();
  TextColumn get relationshipStage =>
      text().withDefault(const Constant('acquaintance'))();
  DateTimeColumn get lastInteractionAt => dateTime().nullable()();
  TextColumn get unlockedMemoriesJson => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {npcId};
}

class StoryJournalEntries extends Table {
  TextColumn get artifactId => text()();
  IntColumn get chapterId => integer().references(Chapters, #id)();
  TextColumn get actId => text()();
  DateTimeColumn get unlockedAt => dateTime()();
  DateTimeColumn get viewedAt => dateTime().nullable()();
  TextColumn get metadataJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {artifactId};
}

@DriftDatabase(tables: [
  Chapters,
  Words,
  CardProgress,
  ScriptProgress,
  Sentences,
  SentenceProgress,
  StoryProgress,
  NpcAffinity,
  StoryJournalEntries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.connection);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 3) {
            await m.addColumn(cardProgress, cardProgress.isHidden);
            await m.addColumn(cardProgress, cardProgress.lastRating);
          }
          if (from < 4) {
            await m.createTable(scriptProgress);
            await m.addColumn(words, words.syllablesJson);
          }
          if (from < 5) {
            await m.addColumn(words, words.en);
          }
          if (from < 6) {
            await m.createTable(sentences);
            await m.createTable(sentenceProgress);
            await m.createTable(storyProgress);
            await m.createTable(npcAffinity);
            await m.createTable(storyJournalEntries);
            await m.addColumn(cardProgress, cardProgress.lapseCount);
            await m.addColumn(cardProgress, cardProgress.lastReviewedAt);
          }
        },
      );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'vocab.db'));

      if (Platform.isAndroid) {
        applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
      }

      final cachebase = (await getTemporaryDirectory()).path;
      sqlite3.tempDirectory = cachebase;

      return NativeDatabase.createInBackground(file);
    });
  }
}
