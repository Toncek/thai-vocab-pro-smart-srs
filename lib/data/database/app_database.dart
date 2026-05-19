import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart'; // ← ZMEŇ (bolo drift_sqflite)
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

  @override
  Set<Column> get primaryKey => {wordId};
}

@DriftDatabase(tables: [Chapters, Words, CardProgress])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.connection);

  @override
  int get schemaVersion => 3;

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
