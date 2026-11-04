// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ChaptersTable extends Chapters with TableInfo<$ChaptersTable, Chapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _orderIndexMeta =
      const VerificationMeta('orderIndex');
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
      'order_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, name, orderIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(Insertable<Chapter> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
          _orderIndexMeta,
          orderIndex.isAcceptableOrUnknown(
              data['order_index']!, _orderIndexMeta));
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Chapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chapter(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      orderIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order_index'])!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class Chapter extends DataClass implements Insertable<Chapter> {
  final int id;
  final String name;
  final int orderIndex;
  const Chapter(
      {required this.id, required this.name, required this.orderIndex});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['order_index'] = Variable<int>(orderIndex);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      name: Value(name),
      orderIndex: Value(orderIndex),
    );
  }

  factory Chapter.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chapter(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'orderIndex': serializer.toJson<int>(orderIndex),
    };
  }

  Chapter copyWith({int? id, String? name, int? orderIndex}) => Chapter(
        id: id ?? this.id,
        name: name ?? this.name,
        orderIndex: orderIndex ?? this.orderIndex,
      );
  Chapter copyWithCompanion(ChaptersCompanion data) {
    return Chapter(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      orderIndex:
          data.orderIndex.present ? data.orderIndex.value : this.orderIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chapter(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, orderIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chapter &&
          other.id == this.id &&
          other.name == this.name &&
          other.orderIndex == this.orderIndex);
}

class ChaptersCompanion extends UpdateCompanion<Chapter> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> orderIndex;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.orderIndex = const Value.absent(),
  });
  ChaptersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int orderIndex,
  })  : name = Value(name),
        orderIndex = Value(orderIndex);
  static Insertable<Chapter> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? orderIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (orderIndex != null) 'order_index': orderIndex,
    });
  }

  ChaptersCompanion copyWith(
      {Value<int>? id, Value<String>? name, Value<int>? orderIndex}) {
    return ChaptersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }
}

class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES chapters (id)'));
  static const VerificationMeta _czMeta = const VerificationMeta('cz');
  @override
  late final GeneratedColumn<String> cz = GeneratedColumn<String>(
      'cz', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _skMeta = const VerificationMeta('sk');
  @override
  late final GeneratedColumn<String> sk = GeneratedColumn<String>(
      'sk', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _thMeta = const VerificationMeta('th');
  @override
  late final GeneratedColumn<String> th = GeneratedColumn<String>(
      'th', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _czphMeta = const VerificationMeta('czph');
  @override
  late final GeneratedColumn<String> czph = GeneratedColumn<String>(
      'czph', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _skphMeta = const VerificationMeta('skph');
  @override
  late final GeneratedColumn<String> skph = GeneratedColumn<String>(
      'skph', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syllablesJsonMeta =
      const VerificationMeta('syllablesJson');
  @override
  late final GeneratedColumn<String> syllablesJson = GeneratedColumn<String>(
      'syllables_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _enMeta = const VerificationMeta('en');
  @override
  late final GeneratedColumn<String> en = GeneratedColumn<String>(
      'en', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, chapterId, cz, sk, th, czph, skph, syllablesJson, en];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(Insertable<Word> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('cz')) {
      context.handle(_czMeta, cz.isAcceptableOrUnknown(data['cz']!, _czMeta));
    } else if (isInserting) {
      context.missing(_czMeta);
    }
    if (data.containsKey('sk')) {
      context.handle(_skMeta, sk.isAcceptableOrUnknown(data['sk']!, _skMeta));
    } else if (isInserting) {
      context.missing(_skMeta);
    }
    if (data.containsKey('th')) {
      context.handle(_thMeta, th.isAcceptableOrUnknown(data['th']!, _thMeta));
    } else if (isInserting) {
      context.missing(_thMeta);
    }
    if (data.containsKey('czph')) {
      context.handle(
          _czphMeta, czph.isAcceptableOrUnknown(data['czph']!, _czphMeta));
    } else if (isInserting) {
      context.missing(_czphMeta);
    }
    if (data.containsKey('skph')) {
      context.handle(
          _skphMeta, skph.isAcceptableOrUnknown(data['skph']!, _skphMeta));
    } else if (isInserting) {
      context.missing(_skphMeta);
    }
    if (data.containsKey('syllables_json')) {
      context.handle(
          _syllablesJsonMeta,
          syllablesJson.isAcceptableOrUnknown(
              data['syllables_json']!, _syllablesJsonMeta));
    }
    if (data.containsKey('en')) {
      context.handle(_enMeta, en.isAcceptableOrUnknown(data['en']!, _enMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      cz: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cz'])!,
      sk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sk'])!,
      th: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}th'])!,
      czph: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}czph'])!,
      skph: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}skph'])!,
      syllablesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}syllables_json']),
      en: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}en'])!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  final int id;
  final int chapterId;
  final String cz;
  final String sk;
  final String th;
  final String czph;
  final String skph;
  final String? syllablesJson;
  final String en;
  const Word(
      {required this.id,
      required this.chapterId,
      required this.cz,
      required this.sk,
      required this.th,
      required this.czph,
      required this.skph,
      this.syllablesJson,
      required this.en});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chapter_id'] = Variable<int>(chapterId);
    map['cz'] = Variable<String>(cz);
    map['sk'] = Variable<String>(sk);
    map['th'] = Variable<String>(th);
    map['czph'] = Variable<String>(czph);
    map['skph'] = Variable<String>(skph);
    if (!nullToAbsent || syllablesJson != null) {
      map['syllables_json'] = Variable<String>(syllablesJson);
    }
    map['en'] = Variable<String>(en);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      chapterId: Value(chapterId),
      cz: Value(cz),
      sk: Value(sk),
      th: Value(th),
      czph: Value(czph),
      skph: Value(skph),
      syllablesJson: syllablesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(syllablesJson),
      en: Value(en),
    );
  }

  factory Word.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      id: serializer.fromJson<int>(json['id']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      cz: serializer.fromJson<String>(json['cz']),
      sk: serializer.fromJson<String>(json['sk']),
      th: serializer.fromJson<String>(json['th']),
      czph: serializer.fromJson<String>(json['czph']),
      skph: serializer.fromJson<String>(json['skph']),
      syllablesJson: serializer.fromJson<String?>(json['syllablesJson']),
      en: serializer.fromJson<String>(json['en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chapterId': serializer.toJson<int>(chapterId),
      'cz': serializer.toJson<String>(cz),
      'sk': serializer.toJson<String>(sk),
      'th': serializer.toJson<String>(th),
      'czph': serializer.toJson<String>(czph),
      'skph': serializer.toJson<String>(skph),
      'syllablesJson': serializer.toJson<String?>(syllablesJson),
      'en': serializer.toJson<String>(en),
    };
  }

  Word copyWith(
          {int? id,
          int? chapterId,
          String? cz,
          String? sk,
          String? th,
          String? czph,
          String? skph,
          Value<String?> syllablesJson = const Value.absent(),
          String? en}) =>
      Word(
        id: id ?? this.id,
        chapterId: chapterId ?? this.chapterId,
        cz: cz ?? this.cz,
        sk: sk ?? this.sk,
        th: th ?? this.th,
        czph: czph ?? this.czph,
        skph: skph ?? this.skph,
        syllablesJson:
            syllablesJson.present ? syllablesJson.value : this.syllablesJson,
        en: en ?? this.en,
      );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      id: data.id.present ? data.id.value : this.id,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      cz: data.cz.present ? data.cz.value : this.cz,
      sk: data.sk.present ? data.sk.value : this.sk,
      th: data.th.present ? data.th.value : this.th,
      czph: data.czph.present ? data.czph.value : this.czph,
      skph: data.skph.present ? data.skph.value : this.skph,
      syllablesJson: data.syllablesJson.present
          ? data.syllablesJson.value
          : this.syllablesJson,
      en: data.en.present ? data.en.value : this.en,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('cz: $cz, ')
          ..write('sk: $sk, ')
          ..write('th: $th, ')
          ..write('czph: $czph, ')
          ..write('skph: $skph, ')
          ..write('syllablesJson: $syllablesJson, ')
          ..write('en: $en')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, chapterId, cz, sk, th, czph, skph, syllablesJson, en);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.id == this.id &&
          other.chapterId == this.chapterId &&
          other.cz == this.cz &&
          other.sk == this.sk &&
          other.th == this.th &&
          other.czph == this.czph &&
          other.skph == this.skph &&
          other.syllablesJson == this.syllablesJson &&
          other.en == this.en);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<int> id;
  final Value<int> chapterId;
  final Value<String> cz;
  final Value<String> sk;
  final Value<String> th;
  final Value<String> czph;
  final Value<String> skph;
  final Value<String?> syllablesJson;
  final Value<String> en;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.cz = const Value.absent(),
    this.sk = const Value.absent(),
    this.th = const Value.absent(),
    this.czph = const Value.absent(),
    this.skph = const Value.absent(),
    this.syllablesJson = const Value.absent(),
    this.en = const Value.absent(),
  });
  WordsCompanion.insert({
    this.id = const Value.absent(),
    required int chapterId,
    required String cz,
    required String sk,
    required String th,
    required String czph,
    required String skph,
    this.syllablesJson = const Value.absent(),
    this.en = const Value.absent(),
  })  : chapterId = Value(chapterId),
        cz = Value(cz),
        sk = Value(sk),
        th = Value(th),
        czph = Value(czph),
        skph = Value(skph);
  static Insertable<Word> custom({
    Expression<int>? id,
    Expression<int>? chapterId,
    Expression<String>? cz,
    Expression<String>? sk,
    Expression<String>? th,
    Expression<String>? czph,
    Expression<String>? skph,
    Expression<String>? syllablesJson,
    Expression<String>? en,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chapterId != null) 'chapter_id': chapterId,
      if (cz != null) 'cz': cz,
      if (sk != null) 'sk': sk,
      if (th != null) 'th': th,
      if (czph != null) 'czph': czph,
      if (skph != null) 'skph': skph,
      if (syllablesJson != null) 'syllables_json': syllablesJson,
      if (en != null) 'en': en,
    });
  }

  WordsCompanion copyWith(
      {Value<int>? id,
      Value<int>? chapterId,
      Value<String>? cz,
      Value<String>? sk,
      Value<String>? th,
      Value<String>? czph,
      Value<String>? skph,
      Value<String?>? syllablesJson,
      Value<String>? en}) {
    return WordsCompanion(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      cz: cz ?? this.cz,
      sk: sk ?? this.sk,
      th: th ?? this.th,
      czph: czph ?? this.czph,
      skph: skph ?? this.skph,
      syllablesJson: syllablesJson ?? this.syllablesJson,
      en: en ?? this.en,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (cz.present) {
      map['cz'] = Variable<String>(cz.value);
    }
    if (sk.present) {
      map['sk'] = Variable<String>(sk.value);
    }
    if (th.present) {
      map['th'] = Variable<String>(th.value);
    }
    if (czph.present) {
      map['czph'] = Variable<String>(czph.value);
    }
    if (skph.present) {
      map['skph'] = Variable<String>(skph.value);
    }
    if (syllablesJson.present) {
      map['syllables_json'] = Variable<String>(syllablesJson.value);
    }
    if (en.present) {
      map['en'] = Variable<String>(en.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('cz: $cz, ')
          ..write('sk: $sk, ')
          ..write('th: $th, ')
          ..write('czph: $czph, ')
          ..write('skph: $skph, ')
          ..write('syllablesJson: $syllablesJson, ')
          ..write('en: $en')
          ..write(')'))
        .toString();
  }
}

class $CardProgressTable extends CardProgress
    with TableInfo<$CardProgressTable, CardProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
      'word_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES words (id)'));
  static const VerificationMeta _easeFactorMeta =
      const VerificationMeta('easeFactor');
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
      'ease_factor', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _intervalMeta =
      const VerificationMeta('interval');
  @override
  late final GeneratedColumn<int> interval = GeneratedColumn<int>(
      'interval', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _repetitionsMeta =
      const VerificationMeta('repetitions');
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
      'repetitions', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _nextReviewDateMeta =
      const VerificationMeta('nextReviewDate');
  @override
  late final GeneratedColumn<DateTime> nextReviewDate =
      GeneratedColumn<DateTime>('next_review_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isHiddenMeta =
      const VerificationMeta('isHidden');
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
      'is_hidden', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_hidden" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _lastRatingMeta =
      const VerificationMeta('lastRating');
  @override
  late final GeneratedColumn<int> lastRating = GeneratedColumn<int>(
      'last_rating', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        wordId,
        easeFactor,
        interval,
        repetitions,
        nextReviewDate,
        isHidden,
        lastRating,
        isSynced
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_progress';
  @override
  VerificationContext validateIntegrity(Insertable<CardProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(_wordIdMeta,
          wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta));
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
          _easeFactorMeta,
          easeFactor.isAcceptableOrUnknown(
              data['ease_factor']!, _easeFactorMeta));
    } else if (isInserting) {
      context.missing(_easeFactorMeta);
    }
    if (data.containsKey('interval')) {
      context.handle(_intervalMeta,
          interval.isAcceptableOrUnknown(data['interval']!, _intervalMeta));
    } else if (isInserting) {
      context.missing(_intervalMeta);
    }
    if (data.containsKey('repetitions')) {
      context.handle(
          _repetitionsMeta,
          repetitions.isAcceptableOrUnknown(
              data['repetitions']!, _repetitionsMeta));
    } else if (isInserting) {
      context.missing(_repetitionsMeta);
    }
    if (data.containsKey('next_review_date')) {
      context.handle(
          _nextReviewDateMeta,
          nextReviewDate.isAcceptableOrUnknown(
              data['next_review_date']!, _nextReviewDateMeta));
    } else if (isInserting) {
      context.missing(_nextReviewDateMeta);
    }
    if (data.containsKey('is_hidden')) {
      context.handle(_isHiddenMeta,
          isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta));
    }
    if (data.containsKey('last_rating')) {
      context.handle(
          _lastRatingMeta,
          lastRating.isAcceptableOrUnknown(
              data['last_rating']!, _lastRatingMeta));
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId};
  @override
  CardProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardProgressData(
      wordId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_id'])!,
      easeFactor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ease_factor'])!,
      interval: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval'])!,
      repetitions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}repetitions'])!,
      nextReviewDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_review_date'])!,
      isHidden: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_hidden'])!,
      lastRating: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_rating']),
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
    );
  }

  @override
  $CardProgressTable createAlias(String alias) {
    return $CardProgressTable(attachedDatabase, alias);
  }
}

class CardProgressData extends DataClass
    implements Insertable<CardProgressData> {
  final int wordId;
  final double easeFactor;
  final int interval;
  final int repetitions;
  final DateTime nextReviewDate;
  final bool isHidden;
  final int? lastRating;
  final bool isSynced;
  const CardProgressData(
      {required this.wordId,
      required this.easeFactor,
      required this.interval,
      required this.repetitions,
      required this.nextReviewDate,
      required this.isHidden,
      this.lastRating,
      required this.isSynced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<int>(wordId);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['interval'] = Variable<int>(interval);
    map['repetitions'] = Variable<int>(repetitions);
    map['next_review_date'] = Variable<DateTime>(nextReviewDate);
    map['is_hidden'] = Variable<bool>(isHidden);
    if (!nullToAbsent || lastRating != null) {
      map['last_rating'] = Variable<int>(lastRating);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  CardProgressCompanion toCompanion(bool nullToAbsent) {
    return CardProgressCompanion(
      wordId: Value(wordId),
      easeFactor: Value(easeFactor),
      interval: Value(interval),
      repetitions: Value(repetitions),
      nextReviewDate: Value(nextReviewDate),
      isHidden: Value(isHidden),
      lastRating: lastRating == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRating),
      isSynced: Value(isSynced),
    );
  }

  factory CardProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardProgressData(
      wordId: serializer.fromJson<int>(json['wordId']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      interval: serializer.fromJson<int>(json['interval']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      nextReviewDate: serializer.fromJson<DateTime>(json['nextReviewDate']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      lastRating: serializer.fromJson<int?>(json['lastRating']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<int>(wordId),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'interval': serializer.toJson<int>(interval),
      'repetitions': serializer.toJson<int>(repetitions),
      'nextReviewDate': serializer.toJson<DateTime>(nextReviewDate),
      'isHidden': serializer.toJson<bool>(isHidden),
      'lastRating': serializer.toJson<int?>(lastRating),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  CardProgressData copyWith(
          {int? wordId,
          double? easeFactor,
          int? interval,
          int? repetitions,
          DateTime? nextReviewDate,
          bool? isHidden,
          Value<int?> lastRating = const Value.absent(),
          bool? isSynced}) =>
      CardProgressData(
        wordId: wordId ?? this.wordId,
        easeFactor: easeFactor ?? this.easeFactor,
        interval: interval ?? this.interval,
        repetitions: repetitions ?? this.repetitions,
        nextReviewDate: nextReviewDate ?? this.nextReviewDate,
        isHidden: isHidden ?? this.isHidden,
        lastRating: lastRating.present ? lastRating.value : this.lastRating,
        isSynced: isSynced ?? this.isSynced,
      );
  CardProgressData copyWithCompanion(CardProgressCompanion data) {
    return CardProgressData(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      easeFactor:
          data.easeFactor.present ? data.easeFactor.value : this.easeFactor,
      interval: data.interval.present ? data.interval.value : this.interval,
      repetitions:
          data.repetitions.present ? data.repetitions.value : this.repetitions,
      nextReviewDate: data.nextReviewDate.present
          ? data.nextReviewDate.value
          : this.nextReviewDate,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      lastRating:
          data.lastRating.present ? data.lastRating.value : this.lastRating,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardProgressData(')
          ..write('wordId: $wordId, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('interval: $interval, ')
          ..write('repetitions: $repetitions, ')
          ..write('nextReviewDate: $nextReviewDate, ')
          ..write('isHidden: $isHidden, ')
          ..write('lastRating: $lastRating, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wordId, easeFactor, interval, repetitions,
      nextReviewDate, isHidden, lastRating, isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardProgressData &&
          other.wordId == this.wordId &&
          other.easeFactor == this.easeFactor &&
          other.interval == this.interval &&
          other.repetitions == this.repetitions &&
          other.nextReviewDate == this.nextReviewDate &&
          other.isHidden == this.isHidden &&
          other.lastRating == this.lastRating &&
          other.isSynced == this.isSynced);
}

class CardProgressCompanion extends UpdateCompanion<CardProgressData> {
  final Value<int> wordId;
  final Value<double> easeFactor;
  final Value<int> interval;
  final Value<int> repetitions;
  final Value<DateTime> nextReviewDate;
  final Value<bool> isHidden;
  final Value<int?> lastRating;
  final Value<bool> isSynced;
  const CardProgressCompanion({
    this.wordId = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.interval = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.nextReviewDate = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.lastRating = const Value.absent(),
    this.isSynced = const Value.absent(),
  });
  CardProgressCompanion.insert({
    this.wordId = const Value.absent(),
    required double easeFactor,
    required int interval,
    required int repetitions,
    required DateTime nextReviewDate,
    this.isHidden = const Value.absent(),
    this.lastRating = const Value.absent(),
    this.isSynced = const Value.absent(),
  })  : easeFactor = Value(easeFactor),
        interval = Value(interval),
        repetitions = Value(repetitions),
        nextReviewDate = Value(nextReviewDate);
  static Insertable<CardProgressData> custom({
    Expression<int>? wordId,
    Expression<double>? easeFactor,
    Expression<int>? interval,
    Expression<int>? repetitions,
    Expression<DateTime>? nextReviewDate,
    Expression<bool>? isHidden,
    Expression<int>? lastRating,
    Expression<bool>? isSynced,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (interval != null) 'interval': interval,
      if (repetitions != null) 'repetitions': repetitions,
      if (nextReviewDate != null) 'next_review_date': nextReviewDate,
      if (isHidden != null) 'is_hidden': isHidden,
      if (lastRating != null) 'last_rating': lastRating,
      if (isSynced != null) 'is_synced': isSynced,
    });
  }

  CardProgressCompanion copyWith(
      {Value<int>? wordId,
      Value<double>? easeFactor,
      Value<int>? interval,
      Value<int>? repetitions,
      Value<DateTime>? nextReviewDate,
      Value<bool>? isHidden,
      Value<int?>? lastRating,
      Value<bool>? isSynced}) {
    return CardProgressCompanion(
      wordId: wordId ?? this.wordId,
      easeFactor: easeFactor ?? this.easeFactor,
      interval: interval ?? this.interval,
      repetitions: repetitions ?? this.repetitions,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      isHidden: isHidden ?? this.isHidden,
      lastRating: lastRating ?? this.lastRating,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (interval.present) {
      map['interval'] = Variable<int>(interval.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (nextReviewDate.present) {
      map['next_review_date'] = Variable<DateTime>(nextReviewDate.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (lastRating.present) {
      map['last_rating'] = Variable<int>(lastRating.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardProgressCompanion(')
          ..write('wordId: $wordId, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('interval: $interval, ')
          ..write('repetitions: $repetitions, ')
          ..write('nextReviewDate: $nextReviewDate, ')
          ..write('isHidden: $isHidden, ')
          ..write('lastRating: $lastRating, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }
}

class $ScriptProgressTable extends ScriptProgress
    with TableInfo<$ScriptProgressTable, ScriptProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScriptProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _charIdMeta = const VerificationMeta('charId');
  @override
  late final GeneratedColumn<String> charId = GeneratedColumn<String>(
      'char_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _readingEaseFactorMeta =
      const VerificationMeta('readingEaseFactor');
  @override
  late final GeneratedColumn<double> readingEaseFactor =
      GeneratedColumn<double>('reading_ease_factor', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(2.5));
  static const VerificationMeta _readingIntervalMeta =
      const VerificationMeta('readingInterval');
  @override
  late final GeneratedColumn<int> readingInterval = GeneratedColumn<int>(
      'reading_interval', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _readingRepetitionsMeta =
      const VerificationMeta('readingRepetitions');
  @override
  late final GeneratedColumn<int> readingRepetitions = GeneratedColumn<int>(
      'reading_repetitions', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _readingNextReviewDateMeta =
      const VerificationMeta('readingNextReviewDate');
  @override
  late final GeneratedColumn<DateTime> readingNextReviewDate =
      GeneratedColumn<DateTime>('reading_next_review_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _writingEaseFactorMeta =
      const VerificationMeta('writingEaseFactor');
  @override
  late final GeneratedColumn<double> writingEaseFactor =
      GeneratedColumn<double>('writing_ease_factor', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(2.5));
  static const VerificationMeta _writingIntervalMeta =
      const VerificationMeta('writingInterval');
  @override
  late final GeneratedColumn<int> writingInterval = GeneratedColumn<int>(
      'writing_interval', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _writingRepetitionsMeta =
      const VerificationMeta('writingRepetitions');
  @override
  late final GeneratedColumn<int> writingRepetitions = GeneratedColumn<int>(
      'writing_repetitions', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _writingNextReviewDateMeta =
      const VerificationMeta('writingNextReviewDate');
  @override
  late final GeneratedColumn<DateTime> writingNextReviewDate =
      GeneratedColumn<DateTime>('writing_next_review_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        charId,
        readingEaseFactor,
        readingInterval,
        readingRepetitions,
        readingNextReviewDate,
        writingEaseFactor,
        writingInterval,
        writingRepetitions,
        writingNextReviewDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'script_progress';
  @override
  VerificationContext validateIntegrity(Insertable<ScriptProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('char_id')) {
      context.handle(_charIdMeta,
          charId.isAcceptableOrUnknown(data['char_id']!, _charIdMeta));
    } else if (isInserting) {
      context.missing(_charIdMeta);
    }
    if (data.containsKey('reading_ease_factor')) {
      context.handle(
          _readingEaseFactorMeta,
          readingEaseFactor.isAcceptableOrUnknown(
              data['reading_ease_factor']!, _readingEaseFactorMeta));
    }
    if (data.containsKey('reading_interval')) {
      context.handle(
          _readingIntervalMeta,
          readingInterval.isAcceptableOrUnknown(
              data['reading_interval']!, _readingIntervalMeta));
    }
    if (data.containsKey('reading_repetitions')) {
      context.handle(
          _readingRepetitionsMeta,
          readingRepetitions.isAcceptableOrUnknown(
              data['reading_repetitions']!, _readingRepetitionsMeta));
    }
    if (data.containsKey('reading_next_review_date')) {
      context.handle(
          _readingNextReviewDateMeta,
          readingNextReviewDate.isAcceptableOrUnknown(
              data['reading_next_review_date']!, _readingNextReviewDateMeta));
    } else if (isInserting) {
      context.missing(_readingNextReviewDateMeta);
    }
    if (data.containsKey('writing_ease_factor')) {
      context.handle(
          _writingEaseFactorMeta,
          writingEaseFactor.isAcceptableOrUnknown(
              data['writing_ease_factor']!, _writingEaseFactorMeta));
    }
    if (data.containsKey('writing_interval')) {
      context.handle(
          _writingIntervalMeta,
          writingInterval.isAcceptableOrUnknown(
              data['writing_interval']!, _writingIntervalMeta));
    }
    if (data.containsKey('writing_repetitions')) {
      context.handle(
          _writingRepetitionsMeta,
          writingRepetitions.isAcceptableOrUnknown(
              data['writing_repetitions']!, _writingRepetitionsMeta));
    }
    if (data.containsKey('writing_next_review_date')) {
      context.handle(
          _writingNextReviewDateMeta,
          writingNextReviewDate.isAcceptableOrUnknown(
              data['writing_next_review_date']!, _writingNextReviewDateMeta));
    } else if (isInserting) {
      context.missing(_writingNextReviewDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {charId};
  @override
  ScriptProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScriptProgressData(
      charId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}char_id'])!,
      readingEaseFactor: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}reading_ease_factor'])!,
      readingInterval: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reading_interval'])!,
      readingRepetitions: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}reading_repetitions'])!,
      readingNextReviewDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}reading_next_review_date'])!,
      writingEaseFactor: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}writing_ease_factor'])!,
      writingInterval: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}writing_interval'])!,
      writingRepetitions: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}writing_repetitions'])!,
      writingNextReviewDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}writing_next_review_date'])!,
    );
  }

  @override
  $ScriptProgressTable createAlias(String alias) {
    return $ScriptProgressTable(attachedDatabase, alias);
  }
}

class ScriptProgressData extends DataClass
    implements Insertable<ScriptProgressData> {
  final String charId;
  final double readingEaseFactor;
  final int readingInterval;
  final int readingRepetitions;
  final DateTime readingNextReviewDate;
  final double writingEaseFactor;
  final int writingInterval;
  final int writingRepetitions;
  final DateTime writingNextReviewDate;
  const ScriptProgressData(
      {required this.charId,
      required this.readingEaseFactor,
      required this.readingInterval,
      required this.readingRepetitions,
      required this.readingNextReviewDate,
      required this.writingEaseFactor,
      required this.writingInterval,
      required this.writingRepetitions,
      required this.writingNextReviewDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['char_id'] = Variable<String>(charId);
    map['reading_ease_factor'] = Variable<double>(readingEaseFactor);
    map['reading_interval'] = Variable<int>(readingInterval);
    map['reading_repetitions'] = Variable<int>(readingRepetitions);
    map['reading_next_review_date'] = Variable<DateTime>(readingNextReviewDate);
    map['writing_ease_factor'] = Variable<double>(writingEaseFactor);
    map['writing_interval'] = Variable<int>(writingInterval);
    map['writing_repetitions'] = Variable<int>(writingRepetitions);
    map['writing_next_review_date'] = Variable<DateTime>(writingNextReviewDate);
    return map;
  }

  ScriptProgressCompanion toCompanion(bool nullToAbsent) {
    return ScriptProgressCompanion(
      charId: Value(charId),
      readingEaseFactor: Value(readingEaseFactor),
      readingInterval: Value(readingInterval),
      readingRepetitions: Value(readingRepetitions),
      readingNextReviewDate: Value(readingNextReviewDate),
      writingEaseFactor: Value(writingEaseFactor),
      writingInterval: Value(writingInterval),
      writingRepetitions: Value(writingRepetitions),
      writingNextReviewDate: Value(writingNextReviewDate),
    );
  }

  factory ScriptProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScriptProgressData(
      charId: serializer.fromJson<String>(json['charId']),
      readingEaseFactor: serializer.fromJson<double>(json['readingEaseFactor']),
      readingInterval: serializer.fromJson<int>(json['readingInterval']),
      readingRepetitions: serializer.fromJson<int>(json['readingRepetitions']),
      readingNextReviewDate:
          serializer.fromJson<DateTime>(json['readingNextReviewDate']),
      writingEaseFactor: serializer.fromJson<double>(json['writingEaseFactor']),
      writingInterval: serializer.fromJson<int>(json['writingInterval']),
      writingRepetitions: serializer.fromJson<int>(json['writingRepetitions']),
      writingNextReviewDate:
          serializer.fromJson<DateTime>(json['writingNextReviewDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'charId': serializer.toJson<String>(charId),
      'readingEaseFactor': serializer.toJson<double>(readingEaseFactor),
      'readingInterval': serializer.toJson<int>(readingInterval),
      'readingRepetitions': serializer.toJson<int>(readingRepetitions),
      'readingNextReviewDate':
          serializer.toJson<DateTime>(readingNextReviewDate),
      'writingEaseFactor': serializer.toJson<double>(writingEaseFactor),
      'writingInterval': serializer.toJson<int>(writingInterval),
      'writingRepetitions': serializer.toJson<int>(writingRepetitions),
      'writingNextReviewDate':
          serializer.toJson<DateTime>(writingNextReviewDate),
    };
  }

  ScriptProgressData copyWith(
          {String? charId,
          double? readingEaseFactor,
          int? readingInterval,
          int? readingRepetitions,
          DateTime? readingNextReviewDate,
          double? writingEaseFactor,
          int? writingInterval,
          int? writingRepetitions,
          DateTime? writingNextReviewDate}) =>
      ScriptProgressData(
        charId: charId ?? this.charId,
        readingEaseFactor: readingEaseFactor ?? this.readingEaseFactor,
        readingInterval: readingInterval ?? this.readingInterval,
        readingRepetitions: readingRepetitions ?? this.readingRepetitions,
        readingNextReviewDate:
            readingNextReviewDate ?? this.readingNextReviewDate,
        writingEaseFactor: writingEaseFactor ?? this.writingEaseFactor,
        writingInterval: writingInterval ?? this.writingInterval,
        writingRepetitions: writingRepetitions ?? this.writingRepetitions,
        writingNextReviewDate:
            writingNextReviewDate ?? this.writingNextReviewDate,
      );
  ScriptProgressData copyWithCompanion(ScriptProgressCompanion data) {
    return ScriptProgressData(
      charId: data.charId.present ? data.charId.value : this.charId,
      readingEaseFactor: data.readingEaseFactor.present
          ? data.readingEaseFactor.value
          : this.readingEaseFactor,
      readingInterval: data.readingInterval.present
          ? data.readingInterval.value
          : this.readingInterval,
      readingRepetitions: data.readingRepetitions.present
          ? data.readingRepetitions.value
          : this.readingRepetitions,
      readingNextReviewDate: data.readingNextReviewDate.present
          ? data.readingNextReviewDate.value
          : this.readingNextReviewDate,
      writingEaseFactor: data.writingEaseFactor.present
          ? data.writingEaseFactor.value
          : this.writingEaseFactor,
      writingInterval: data.writingInterval.present
          ? data.writingInterval.value
          : this.writingInterval,
      writingRepetitions: data.writingRepetitions.present
          ? data.writingRepetitions.value
          : this.writingRepetitions,
      writingNextReviewDate: data.writingNextReviewDate.present
          ? data.writingNextReviewDate.value
          : this.writingNextReviewDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScriptProgressData(')
          ..write('charId: $charId, ')
          ..write('readingEaseFactor: $readingEaseFactor, ')
          ..write('readingInterval: $readingInterval, ')
          ..write('readingRepetitions: $readingRepetitions, ')
          ..write('readingNextReviewDate: $readingNextReviewDate, ')
          ..write('writingEaseFactor: $writingEaseFactor, ')
          ..write('writingInterval: $writingInterval, ')
          ..write('writingRepetitions: $writingRepetitions, ')
          ..write('writingNextReviewDate: $writingNextReviewDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      charId,
      readingEaseFactor,
      readingInterval,
      readingRepetitions,
      readingNextReviewDate,
      writingEaseFactor,
      writingInterval,
      writingRepetitions,
      writingNextReviewDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScriptProgressData &&
          other.charId == this.charId &&
          other.readingEaseFactor == this.readingEaseFactor &&
          other.readingInterval == this.readingInterval &&
          other.readingRepetitions == this.readingRepetitions &&
          other.readingNextReviewDate == this.readingNextReviewDate &&
          other.writingEaseFactor == this.writingEaseFactor &&
          other.writingInterval == this.writingInterval &&
          other.writingRepetitions == this.writingRepetitions &&
          other.writingNextReviewDate == this.writingNextReviewDate);
}

class ScriptProgressCompanion extends UpdateCompanion<ScriptProgressData> {
  final Value<String> charId;
  final Value<double> readingEaseFactor;
  final Value<int> readingInterval;
  final Value<int> readingRepetitions;
  final Value<DateTime> readingNextReviewDate;
  final Value<double> writingEaseFactor;
  final Value<int> writingInterval;
  final Value<int> writingRepetitions;
  final Value<DateTime> writingNextReviewDate;
  final Value<int> rowid;
  const ScriptProgressCompanion({
    this.charId = const Value.absent(),
    this.readingEaseFactor = const Value.absent(),
    this.readingInterval = const Value.absent(),
    this.readingRepetitions = const Value.absent(),
    this.readingNextReviewDate = const Value.absent(),
    this.writingEaseFactor = const Value.absent(),
    this.writingInterval = const Value.absent(),
    this.writingRepetitions = const Value.absent(),
    this.writingNextReviewDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScriptProgressCompanion.insert({
    required String charId,
    this.readingEaseFactor = const Value.absent(),
    this.readingInterval = const Value.absent(),
    this.readingRepetitions = const Value.absent(),
    required DateTime readingNextReviewDate,
    this.writingEaseFactor = const Value.absent(),
    this.writingInterval = const Value.absent(),
    this.writingRepetitions = const Value.absent(),
    required DateTime writingNextReviewDate,
    this.rowid = const Value.absent(),
  })  : charId = Value(charId),
        readingNextReviewDate = Value(readingNextReviewDate),
        writingNextReviewDate = Value(writingNextReviewDate);
  static Insertable<ScriptProgressData> custom({
    Expression<String>? charId,
    Expression<double>? readingEaseFactor,
    Expression<int>? readingInterval,
    Expression<int>? readingRepetitions,
    Expression<DateTime>? readingNextReviewDate,
    Expression<double>? writingEaseFactor,
    Expression<int>? writingInterval,
    Expression<int>? writingRepetitions,
    Expression<DateTime>? writingNextReviewDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (charId != null) 'char_id': charId,
      if (readingEaseFactor != null) 'reading_ease_factor': readingEaseFactor,
      if (readingInterval != null) 'reading_interval': readingInterval,
      if (readingRepetitions != null) 'reading_repetitions': readingRepetitions,
      if (readingNextReviewDate != null)
        'reading_next_review_date': readingNextReviewDate,
      if (writingEaseFactor != null) 'writing_ease_factor': writingEaseFactor,
      if (writingInterval != null) 'writing_interval': writingInterval,
      if (writingRepetitions != null) 'writing_repetitions': writingRepetitions,
      if (writingNextReviewDate != null)
        'writing_next_review_date': writingNextReviewDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScriptProgressCompanion copyWith(
      {Value<String>? charId,
      Value<double>? readingEaseFactor,
      Value<int>? readingInterval,
      Value<int>? readingRepetitions,
      Value<DateTime>? readingNextReviewDate,
      Value<double>? writingEaseFactor,
      Value<int>? writingInterval,
      Value<int>? writingRepetitions,
      Value<DateTime>? writingNextReviewDate,
      Value<int>? rowid}) {
    return ScriptProgressCompanion(
      charId: charId ?? this.charId,
      readingEaseFactor: readingEaseFactor ?? this.readingEaseFactor,
      readingInterval: readingInterval ?? this.readingInterval,
      readingRepetitions: readingRepetitions ?? this.readingRepetitions,
      readingNextReviewDate:
          readingNextReviewDate ?? this.readingNextReviewDate,
      writingEaseFactor: writingEaseFactor ?? this.writingEaseFactor,
      writingInterval: writingInterval ?? this.writingInterval,
      writingRepetitions: writingRepetitions ?? this.writingRepetitions,
      writingNextReviewDate:
          writingNextReviewDate ?? this.writingNextReviewDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (charId.present) {
      map['char_id'] = Variable<String>(charId.value);
    }
    if (readingEaseFactor.present) {
      map['reading_ease_factor'] = Variable<double>(readingEaseFactor.value);
    }
    if (readingInterval.present) {
      map['reading_interval'] = Variable<int>(readingInterval.value);
    }
    if (readingRepetitions.present) {
      map['reading_repetitions'] = Variable<int>(readingRepetitions.value);
    }
    if (readingNextReviewDate.present) {
      map['reading_next_review_date'] =
          Variable<DateTime>(readingNextReviewDate.value);
    }
    if (writingEaseFactor.present) {
      map['writing_ease_factor'] = Variable<double>(writingEaseFactor.value);
    }
    if (writingInterval.present) {
      map['writing_interval'] = Variable<int>(writingInterval.value);
    }
    if (writingRepetitions.present) {
      map['writing_repetitions'] = Variable<int>(writingRepetitions.value);
    }
    if (writingNextReviewDate.present) {
      map['writing_next_review_date'] =
          Variable<DateTime>(writingNextReviewDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScriptProgressCompanion(')
          ..write('charId: $charId, ')
          ..write('readingEaseFactor: $readingEaseFactor, ')
          ..write('readingInterval: $readingInterval, ')
          ..write('readingRepetitions: $readingRepetitions, ')
          ..write('readingNextReviewDate: $readingNextReviewDate, ')
          ..write('writingEaseFactor: $writingEaseFactor, ')
          ..write('writingInterval: $writingInterval, ')
          ..write('writingRepetitions: $writingRepetitions, ')
          ..write('writingNextReviewDate: $writingNextReviewDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $WordsTable words = $WordsTable(this);
  late final $CardProgressTable cardProgress = $CardProgressTable(this);
  late final $ScriptProgressTable scriptProgress = $ScriptProgressTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [chapters, words, cardProgress, scriptProgress];
}

typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  required String name,
  required int orderIndex,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> orderIndex,
});

final class $$ChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $ChaptersTable, Chapter> {
  $$ChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordsTable, List<Word>> _wordsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.words,
          aliasName: $_aliasNameGenerator(db.chapters.id, db.words.chapterId));

  $$WordsTableProcessedTableManager get wordsRefs {
    final manager = $$WordsTableTableManager($_db, $_db.words)
        .filter((f) => f.chapterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnFilters(column));

  Expression<bool> wordsRefs(
      Expression<bool> Function($$WordsTableFilterComposer f) f) {
    final $$WordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.chapterId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableFilterComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnOrderings(column));
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => column);

  Expression<T> wordsRefs<T extends Object>(
      Expression<T> Function($$WordsTableAnnotationComposer a) f) {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.chapterId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableAnnotationComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ChaptersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChaptersTable,
    Chapter,
    $$ChaptersTableFilterComposer,
    $$ChaptersTableOrderingComposer,
    $$ChaptersTableAnnotationComposer,
    $$ChaptersTableCreateCompanionBuilder,
    $$ChaptersTableUpdateCompanionBuilder,
    (Chapter, $$ChaptersTableReferences),
    Chapter,
    PrefetchHooks Function({bool wordsRefs})> {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> orderIndex = const Value.absent(),
          }) =>
              ChaptersCompanion(
            id: id,
            name: name,
            orderIndex: orderIndex,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required int orderIndex,
          }) =>
              ChaptersCompanion.insert(
            id: id,
            name: name,
            orderIndex: orderIndex,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ChaptersTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({wordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (wordsRefs) db.words],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wordsRefs)
                    await $_getPrefetchedData<Chapter, $ChaptersTable, Word>(
                        currentTable: table,
                        referencedTable:
                            $$ChaptersTableReferences._wordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ChaptersTableReferences(db, table, p0).wordsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.chapterId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ChaptersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChaptersTable,
    Chapter,
    $$ChaptersTableFilterComposer,
    $$ChaptersTableOrderingComposer,
    $$ChaptersTableAnnotationComposer,
    $$ChaptersTableCreateCompanionBuilder,
    $$ChaptersTableUpdateCompanionBuilder,
    (Chapter, $$ChaptersTableReferences),
    Chapter,
    PrefetchHooks Function({bool wordsRefs})>;
typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  required int chapterId,
  required String cz,
  required String sk,
  required String th,
  required String czph,
  required String skph,
  Value<String?> syllablesJson,
  Value<String> en,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  Value<int> chapterId,
  Value<String> cz,
  Value<String> sk,
  Value<String> th,
  Value<String> czph,
  Value<String> skph,
  Value<String?> syllablesJson,
  Value<String> en,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, Word> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) => db.chapters
      .createAlias($_aliasNameGenerator(db.words.chapterId, db.chapters.id));

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<int>('chapter_id')!;

    final manager = $$ChaptersTableTableManager($_db, $_db.chapters)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CardProgressTable, List<CardProgressData>>
      _cardProgressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.cardProgress,
          aliasName: $_aliasNameGenerator(db.words.id, db.cardProgress.wordId));

  $$CardProgressTableProcessedTableManager get cardProgressRefs {
    final manager = $$CardProgressTableTableManager($_db, $_db.cardProgress)
        .filter((f) => f.wordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardProgressRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cz => $composableBuilder(
      column: $table.cz, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sk => $composableBuilder(
      column: $table.sk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get th => $composableBuilder(
      column: $table.th, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get czph => $composableBuilder(
      column: $table.czph, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get skph => $composableBuilder(
      column: $table.skph, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syllablesJson => $composableBuilder(
      column: $table.syllablesJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get en => $composableBuilder(
      column: $table.en, builder: (column) => ColumnFilters(column));

  $$ChaptersTableFilterComposer get chapterId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.chapterId,
        referencedTable: $db.chapters,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ChaptersTableFilterComposer(
              $db: $db,
              $table: $db.chapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> cardProgressRefs(
      Expression<bool> Function($$CardProgressTableFilterComposer f) f) {
    final $$CardProgressTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.cardProgress,
        getReferencedColumn: (t) => t.wordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardProgressTableFilterComposer(
              $db: $db,
              $table: $db.cardProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cz => $composableBuilder(
      column: $table.cz, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sk => $composableBuilder(
      column: $table.sk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get th => $composableBuilder(
      column: $table.th, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get czph => $composableBuilder(
      column: $table.czph, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get skph => $composableBuilder(
      column: $table.skph, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syllablesJson => $composableBuilder(
      column: $table.syllablesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get en => $composableBuilder(
      column: $table.en, builder: (column) => ColumnOrderings(column));

  $$ChaptersTableOrderingComposer get chapterId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.chapterId,
        referencedTable: $db.chapters,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ChaptersTableOrderingComposer(
              $db: $db,
              $table: $db.chapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cz =>
      $composableBuilder(column: $table.cz, builder: (column) => column);

  GeneratedColumn<String> get sk =>
      $composableBuilder(column: $table.sk, builder: (column) => column);

  GeneratedColumn<String> get th =>
      $composableBuilder(column: $table.th, builder: (column) => column);

  GeneratedColumn<String> get czph =>
      $composableBuilder(column: $table.czph, builder: (column) => column);

  GeneratedColumn<String> get skph =>
      $composableBuilder(column: $table.skph, builder: (column) => column);

  GeneratedColumn<String> get syllablesJson => $composableBuilder(
      column: $table.syllablesJson, builder: (column) => column);

  GeneratedColumn<String> get en =>
      $composableBuilder(column: $table.en, builder: (column) => column);

  $$ChaptersTableAnnotationComposer get chapterId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.chapterId,
        referencedTable: $db.chapters,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ChaptersTableAnnotationComposer(
              $db: $db,
              $table: $db.chapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> cardProgressRefs<T extends Object>(
      Expression<T> Function($$CardProgressTableAnnotationComposer a) f) {
    final $$CardProgressTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.cardProgress,
        getReferencedColumn: (t) => t.wordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardProgressTableAnnotationComposer(
              $db: $db,
              $table: $db.cardProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WordsTable,
    Word,
    $$WordsTableFilterComposer,
    $$WordsTableOrderingComposer,
    $$WordsTableAnnotationComposer,
    $$WordsTableCreateCompanionBuilder,
    $$WordsTableUpdateCompanionBuilder,
    (Word, $$WordsTableReferences),
    Word,
    PrefetchHooks Function({bool chapterId, bool cardProgressRefs})> {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> cz = const Value.absent(),
            Value<String> sk = const Value.absent(),
            Value<String> th = const Value.absent(),
            Value<String> czph = const Value.absent(),
            Value<String> skph = const Value.absent(),
            Value<String?> syllablesJson = const Value.absent(),
            Value<String> en = const Value.absent(),
          }) =>
              WordsCompanion(
            id: id,
            chapterId: chapterId,
            cz: cz,
            sk: sk,
            th: th,
            czph: czph,
            skph: skph,
            syllablesJson: syllablesJson,
            en: en,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int chapterId,
            required String cz,
            required String sk,
            required String th,
            required String czph,
            required String skph,
            Value<String?> syllablesJson = const Value.absent(),
            Value<String> en = const Value.absent(),
          }) =>
              WordsCompanion.insert(
            id: id,
            chapterId: chapterId,
            cz: cz,
            sk: sk,
            th: th,
            czph: czph,
            skph: skph,
            syllablesJson: syllablesJson,
            en: en,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$WordsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {chapterId = false, cardProgressRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cardProgressRefs) db.cardProgress],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (chapterId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.chapterId,
                    referencedTable: $$WordsTableReferences._chapterIdTable(db),
                    referencedColumn:
                        $$WordsTableReferences._chapterIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cardProgressRefs)
                    await $_getPrefetchedData<Word, $WordsTable,
                            CardProgressData>(
                        currentTable: table,
                        referencedTable:
                            $$WordsTableReferences._cardProgressRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WordsTableReferences(db, table, p0)
                                .cardProgressRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.wordId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$WordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WordsTable,
    Word,
    $$WordsTableFilterComposer,
    $$WordsTableOrderingComposer,
    $$WordsTableAnnotationComposer,
    $$WordsTableCreateCompanionBuilder,
    $$WordsTableUpdateCompanionBuilder,
    (Word, $$WordsTableReferences),
    Word,
    PrefetchHooks Function({bool chapterId, bool cardProgressRefs})>;
typedef $$CardProgressTableCreateCompanionBuilder = CardProgressCompanion
    Function({
  Value<int> wordId,
  required double easeFactor,
  required int interval,
  required int repetitions,
  required DateTime nextReviewDate,
  Value<bool> isHidden,
  Value<int?> lastRating,
  Value<bool> isSynced,
});
typedef $$CardProgressTableUpdateCompanionBuilder = CardProgressCompanion
    Function({
  Value<int> wordId,
  Value<double> easeFactor,
  Value<int> interval,
  Value<int> repetitions,
  Value<DateTime> nextReviewDate,
  Value<bool> isHidden,
  Value<int?> lastRating,
  Value<bool> isSynced,
});

final class $$CardProgressTableReferences extends BaseReferences<_$AppDatabase,
    $CardProgressTable, CardProgressData> {
  $$CardProgressTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) => db.words
      .createAlias($_aliasNameGenerator(db.cardProgress.wordId, db.words.id));

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<int>('word_id')!;

    final manager = $$WordsTableTableManager($_db, $_db.words)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CardProgressTableFilterComposer
    extends Composer<_$AppDatabase, $CardProgressTable> {
  $$CardProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get interval => $composableBuilder(
      column: $table.interval, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextReviewDate => $composableBuilder(
      column: $table.nextReviewDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isHidden => $composableBuilder(
      column: $table.isHidden, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastRating => $composableBuilder(
      column: $table.lastRating, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableFilterComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CardProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $CardProgressTable> {
  $$CardProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get interval => $composableBuilder(
      column: $table.interval, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextReviewDate => $composableBuilder(
      column: $table.nextReviewDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isHidden => $composableBuilder(
      column: $table.isHidden, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastRating => $composableBuilder(
      column: $table.lastRating, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableOrderingComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CardProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardProgressTable> {
  $$CardProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => column);

  GeneratedColumn<int> get interval =>
      $composableBuilder(column: $table.interval, builder: (column) => column);

  GeneratedColumn<int> get repetitions => $composableBuilder(
      column: $table.repetitions, builder: (column) => column);

  GeneratedColumn<DateTime> get nextReviewDate => $composableBuilder(
      column: $table.nextReviewDate, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<int> get lastRating => $composableBuilder(
      column: $table.lastRating, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableAnnotationComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CardProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CardProgressTable,
    CardProgressData,
    $$CardProgressTableFilterComposer,
    $$CardProgressTableOrderingComposer,
    $$CardProgressTableAnnotationComposer,
    $$CardProgressTableCreateCompanionBuilder,
    $$CardProgressTableUpdateCompanionBuilder,
    (CardProgressData, $$CardProgressTableReferences),
    CardProgressData,
    PrefetchHooks Function({bool wordId})> {
  $$CardProgressTableTableManager(_$AppDatabase db, $CardProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> wordId = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> interval = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<DateTime> nextReviewDate = const Value.absent(),
            Value<bool> isHidden = const Value.absent(),
            Value<int?> lastRating = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
          }) =>
              CardProgressCompanion(
            wordId: wordId,
            easeFactor: easeFactor,
            interval: interval,
            repetitions: repetitions,
            nextReviewDate: nextReviewDate,
            isHidden: isHidden,
            lastRating: lastRating,
            isSynced: isSynced,
          ),
          createCompanionCallback: ({
            Value<int> wordId = const Value.absent(),
            required double easeFactor,
            required int interval,
            required int repetitions,
            required DateTime nextReviewDate,
            Value<bool> isHidden = const Value.absent(),
            Value<int?> lastRating = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
          }) =>
              CardProgressCompanion.insert(
            wordId: wordId,
            easeFactor: easeFactor,
            interval: interval,
            repetitions: repetitions,
            nextReviewDate: nextReviewDate,
            isHidden: isHidden,
            lastRating: lastRating,
            isSynced: isSynced,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$CardProgressTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (wordId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.wordId,
                    referencedTable:
                        $$CardProgressTableReferences._wordIdTable(db),
                    referencedColumn:
                        $$CardProgressTableReferences._wordIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CardProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CardProgressTable,
    CardProgressData,
    $$CardProgressTableFilterComposer,
    $$CardProgressTableOrderingComposer,
    $$CardProgressTableAnnotationComposer,
    $$CardProgressTableCreateCompanionBuilder,
    $$CardProgressTableUpdateCompanionBuilder,
    (CardProgressData, $$CardProgressTableReferences),
    CardProgressData,
    PrefetchHooks Function({bool wordId})>;
typedef $$ScriptProgressTableCreateCompanionBuilder = ScriptProgressCompanion
    Function({
  required String charId,
  Value<double> readingEaseFactor,
  Value<int> readingInterval,
  Value<int> readingRepetitions,
  required DateTime readingNextReviewDate,
  Value<double> writingEaseFactor,
  Value<int> writingInterval,
  Value<int> writingRepetitions,
  required DateTime writingNextReviewDate,
  Value<int> rowid,
});
typedef $$ScriptProgressTableUpdateCompanionBuilder = ScriptProgressCompanion
    Function({
  Value<String> charId,
  Value<double> readingEaseFactor,
  Value<int> readingInterval,
  Value<int> readingRepetitions,
  Value<DateTime> readingNextReviewDate,
  Value<double> writingEaseFactor,
  Value<int> writingInterval,
  Value<int> writingRepetitions,
  Value<DateTime> writingNextReviewDate,
  Value<int> rowid,
});

class $$ScriptProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ScriptProgressTable> {
  $$ScriptProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get charId => $composableBuilder(
      column: $table.charId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get readingEaseFactor => $composableBuilder(
      column: $table.readingEaseFactor,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get readingInterval => $composableBuilder(
      column: $table.readingInterval,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get readingRepetitions => $composableBuilder(
      column: $table.readingRepetitions,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get readingNextReviewDate => $composableBuilder(
      column: $table.readingNextReviewDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get writingEaseFactor => $composableBuilder(
      column: $table.writingEaseFactor,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get writingInterval => $composableBuilder(
      column: $table.writingInterval,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get writingRepetitions => $composableBuilder(
      column: $table.writingRepetitions,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get writingNextReviewDate => $composableBuilder(
      column: $table.writingNextReviewDate,
      builder: (column) => ColumnFilters(column));
}

class $$ScriptProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ScriptProgressTable> {
  $$ScriptProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get charId => $composableBuilder(
      column: $table.charId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get readingEaseFactor => $composableBuilder(
      column: $table.readingEaseFactor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get readingInterval => $composableBuilder(
      column: $table.readingInterval,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get readingRepetitions => $composableBuilder(
      column: $table.readingRepetitions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get readingNextReviewDate => $composableBuilder(
      column: $table.readingNextReviewDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get writingEaseFactor => $composableBuilder(
      column: $table.writingEaseFactor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get writingInterval => $composableBuilder(
      column: $table.writingInterval,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get writingRepetitions => $composableBuilder(
      column: $table.writingRepetitions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get writingNextReviewDate => $composableBuilder(
      column: $table.writingNextReviewDate,
      builder: (column) => ColumnOrderings(column));
}

class $$ScriptProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScriptProgressTable> {
  $$ScriptProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get charId =>
      $composableBuilder(column: $table.charId, builder: (column) => column);

  GeneratedColumn<double> get readingEaseFactor => $composableBuilder(
      column: $table.readingEaseFactor, builder: (column) => column);

  GeneratedColumn<int> get readingInterval => $composableBuilder(
      column: $table.readingInterval, builder: (column) => column);

  GeneratedColumn<int> get readingRepetitions => $composableBuilder(
      column: $table.readingRepetitions, builder: (column) => column);

  GeneratedColumn<DateTime> get readingNextReviewDate => $composableBuilder(
      column: $table.readingNextReviewDate, builder: (column) => column);

  GeneratedColumn<double> get writingEaseFactor => $composableBuilder(
      column: $table.writingEaseFactor, builder: (column) => column);

  GeneratedColumn<int> get writingInterval => $composableBuilder(
      column: $table.writingInterval, builder: (column) => column);

  GeneratedColumn<int> get writingRepetitions => $composableBuilder(
      column: $table.writingRepetitions, builder: (column) => column);

  GeneratedColumn<DateTime> get writingNextReviewDate => $composableBuilder(
      column: $table.writingNextReviewDate, builder: (column) => column);
}

class $$ScriptProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ScriptProgressTable,
    ScriptProgressData,
    $$ScriptProgressTableFilterComposer,
    $$ScriptProgressTableOrderingComposer,
    $$ScriptProgressTableAnnotationComposer,
    $$ScriptProgressTableCreateCompanionBuilder,
    $$ScriptProgressTableUpdateCompanionBuilder,
    (
      ScriptProgressData,
      BaseReferences<_$AppDatabase, $ScriptProgressTable, ScriptProgressData>
    ),
    ScriptProgressData,
    PrefetchHooks Function()> {
  $$ScriptProgressTableTableManager(
      _$AppDatabase db, $ScriptProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScriptProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScriptProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScriptProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> charId = const Value.absent(),
            Value<double> readingEaseFactor = const Value.absent(),
            Value<int> readingInterval = const Value.absent(),
            Value<int> readingRepetitions = const Value.absent(),
            Value<DateTime> readingNextReviewDate = const Value.absent(),
            Value<double> writingEaseFactor = const Value.absent(),
            Value<int> writingInterval = const Value.absent(),
            Value<int> writingRepetitions = const Value.absent(),
            Value<DateTime> writingNextReviewDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ScriptProgressCompanion(
            charId: charId,
            readingEaseFactor: readingEaseFactor,
            readingInterval: readingInterval,
            readingRepetitions: readingRepetitions,
            readingNextReviewDate: readingNextReviewDate,
            writingEaseFactor: writingEaseFactor,
            writingInterval: writingInterval,
            writingRepetitions: writingRepetitions,
            writingNextReviewDate: writingNextReviewDate,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String charId,
            Value<double> readingEaseFactor = const Value.absent(),
            Value<int> readingInterval = const Value.absent(),
            Value<int> readingRepetitions = const Value.absent(),
            required DateTime readingNextReviewDate,
            Value<double> writingEaseFactor = const Value.absent(),
            Value<int> writingInterval = const Value.absent(),
            Value<int> writingRepetitions = const Value.absent(),
            required DateTime writingNextReviewDate,
            Value<int> rowid = const Value.absent(),
          }) =>
              ScriptProgressCompanion.insert(
            charId: charId,
            readingEaseFactor: readingEaseFactor,
            readingInterval: readingInterval,
            readingRepetitions: readingRepetitions,
            readingNextReviewDate: readingNextReviewDate,
            writingEaseFactor: writingEaseFactor,
            writingInterval: writingInterval,
            writingRepetitions: writingRepetitions,
            writingNextReviewDate: writingNextReviewDate,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ScriptProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ScriptProgressTable,
    ScriptProgressData,
    $$ScriptProgressTableFilterComposer,
    $$ScriptProgressTableOrderingComposer,
    $$ScriptProgressTableAnnotationComposer,
    $$ScriptProgressTableCreateCompanionBuilder,
    $$ScriptProgressTableUpdateCompanionBuilder,
    (
      ScriptProgressData,
      BaseReferences<_$AppDatabase, $ScriptProgressTable, ScriptProgressData>
    ),
    ScriptProgressData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$CardProgressTableTableManager get cardProgress =>
      $$CardProgressTableTableManager(_db, _db.cardProgress);
  $$ScriptProgressTableTableManager get scriptProgress =>
      $$ScriptProgressTableTableManager(_db, _db.scriptProgress);
}
