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
  static const VerificationMeta _lapseCountMeta =
      const VerificationMeta('lapseCount');
  @override
  late final GeneratedColumn<int> lapseCount = GeneratedColumn<int>(
      'lapse_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastReviewedAtMeta =
      const VerificationMeta('lastReviewedAt');
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>('last_reviewed_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        wordId,
        easeFactor,
        interval,
        repetitions,
        nextReviewDate,
        isHidden,
        lastRating,
        isSynced,
        lapseCount,
        lastReviewedAt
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
    if (data.containsKey('lapse_count')) {
      context.handle(
          _lapseCountMeta,
          lapseCount.isAcceptableOrUnknown(
              data['lapse_count']!, _lapseCountMeta));
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
          _lastReviewedAtMeta,
          lastReviewedAt.isAcceptableOrUnknown(
              data['last_reviewed_at']!, _lastReviewedAtMeta));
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
      lapseCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}lapse_count'])!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_reviewed_at']),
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
  final int lapseCount;
  final DateTime? lastReviewedAt;
  const CardProgressData(
      {required this.wordId,
      required this.easeFactor,
      required this.interval,
      required this.repetitions,
      required this.nextReviewDate,
      required this.isHidden,
      this.lastRating,
      required this.isSynced,
      required this.lapseCount,
      this.lastReviewedAt});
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
    map['lapse_count'] = Variable<int>(lapseCount);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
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
      lapseCount: Value(lapseCount),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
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
      lapseCount: serializer.fromJson<int>(json['lapseCount']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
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
      'lapseCount': serializer.toJson<int>(lapseCount),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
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
          bool? isSynced,
          int? lapseCount,
          Value<DateTime?> lastReviewedAt = const Value.absent()}) =>
      CardProgressData(
        wordId: wordId ?? this.wordId,
        easeFactor: easeFactor ?? this.easeFactor,
        interval: interval ?? this.interval,
        repetitions: repetitions ?? this.repetitions,
        nextReviewDate: nextReviewDate ?? this.nextReviewDate,
        isHidden: isHidden ?? this.isHidden,
        lastRating: lastRating.present ? lastRating.value : this.lastRating,
        isSynced: isSynced ?? this.isSynced,
        lapseCount: lapseCount ?? this.lapseCount,
        lastReviewedAt:
            lastReviewedAt.present ? lastReviewedAt.value : this.lastReviewedAt,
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
      lapseCount:
          data.lapseCount.present ? data.lapseCount.value : this.lapseCount,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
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
          ..write('isSynced: $isSynced, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('lastReviewedAt: $lastReviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      wordId,
      easeFactor,
      interval,
      repetitions,
      nextReviewDate,
      isHidden,
      lastRating,
      isSynced,
      lapseCount,
      lastReviewedAt);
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
          other.isSynced == this.isSynced &&
          other.lapseCount == this.lapseCount &&
          other.lastReviewedAt == this.lastReviewedAt);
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
  final Value<int> lapseCount;
  final Value<DateTime?> lastReviewedAt;
  const CardProgressCompanion({
    this.wordId = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.interval = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.nextReviewDate = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.lastRating = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.lapseCount = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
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
    this.lapseCount = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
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
    Expression<int>? lapseCount,
    Expression<DateTime>? lastReviewedAt,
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
      if (lapseCount != null) 'lapse_count': lapseCount,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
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
      Value<bool>? isSynced,
      Value<int>? lapseCount,
      Value<DateTime?>? lastReviewedAt}) {
    return CardProgressCompanion(
      wordId: wordId ?? this.wordId,
      easeFactor: easeFactor ?? this.easeFactor,
      interval: interval ?? this.interval,
      repetitions: repetitions ?? this.repetitions,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      isHidden: isHidden ?? this.isHidden,
      lastRating: lastRating ?? this.lastRating,
      isSynced: isSynced ?? this.isSynced,
      lapseCount: lapseCount ?? this.lapseCount,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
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
    if (lapseCount.present) {
      map['lapse_count'] = Variable<int>(lapseCount.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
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
          ..write('isSynced: $isSynced, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('lastReviewedAt: $lastReviewedAt')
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

class $SentencesTable extends Sentences
    with TableInfo<$SentencesTable, Sentence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SentencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _contentKeyMeta =
      const VerificationMeta('contentKey');
  @override
  late final GeneratedColumn<String> contentKey = GeneratedColumn<String>(
      'content_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES chapters (id)'));
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
      'source_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortIndexMeta =
      const VerificationMeta('sortIndex');
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
      'sort_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _thMeta = const VerificationMeta('th');
  @override
  late final GeneratedColumn<String> th = GeneratedColumn<String>(
      'th', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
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
  static const VerificationMeta _enMeta = const VerificationMeta('en');
  @override
  late final GeneratedColumn<String> en = GeneratedColumn<String>(
      'en', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _czphMeta = const VerificationMeta('czph');
  @override
  late final GeneratedColumn<String> czph = GeneratedColumn<String>(
      'czph', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _skphMeta = const VerificationMeta('skph');
  @override
  late final GeneratedColumn<String> skph = GeneratedColumn<String>(
      'skph', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _segmentsJsonMeta =
      const VerificationMeta('segmentsJson');
  @override
  late final GeneratedColumn<String> segmentsJson = GeneratedColumn<String>(
      'segments_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagsJsonMeta =
      const VerificationMeta('tagsJson');
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
      'tags_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _reviewableMeta =
      const VerificationMeta('reviewable');
  @override
  late final GeneratedColumn<bool> reviewable = GeneratedColumn<bool>(
      'reviewable', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("reviewable" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        contentKey,
        chapterId,
        sourceId,
        sortIndex,
        th,
        cz,
        sk,
        en,
        czph,
        skph,
        segmentsJson,
        tagsJson,
        difficulty,
        reviewable
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sentences';
  @override
  VerificationContext validateIntegrity(Insertable<Sentence> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_key')) {
      context.handle(
          _contentKeyMeta,
          contentKey.isAcceptableOrUnknown(
              data['content_key']!, _contentKeyMeta));
    } else if (isInserting) {
      context.missing(_contentKeyMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta));
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('sort_index')) {
      context.handle(_sortIndexMeta,
          sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta));
    }
    if (data.containsKey('th')) {
      context.handle(_thMeta, th.isAcceptableOrUnknown(data['th']!, _thMeta));
    } else if (isInserting) {
      context.missing(_thMeta);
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
    if (data.containsKey('en')) {
      context.handle(_enMeta, en.isAcceptableOrUnknown(data['en']!, _enMeta));
    }
    if (data.containsKey('czph')) {
      context.handle(
          _czphMeta, czph.isAcceptableOrUnknown(data['czph']!, _czphMeta));
    }
    if (data.containsKey('skph')) {
      context.handle(
          _skphMeta, skph.isAcceptableOrUnknown(data['skph']!, _skphMeta));
    }
    if (data.containsKey('segments_json')) {
      context.handle(
          _segmentsJsonMeta,
          segmentsJson.isAcceptableOrUnknown(
              data['segments_json']!, _segmentsJsonMeta));
    }
    if (data.containsKey('tags_json')) {
      context.handle(_tagsJsonMeta,
          tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta));
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    }
    if (data.containsKey('reviewable')) {
      context.handle(
          _reviewableMeta,
          reviewable.isAcceptableOrUnknown(
              data['reviewable']!, _reviewableMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sentence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sentence(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      contentKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content_key'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_id'])!,
      sortIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_index'])!,
      th: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}th'])!,
      cz: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cz'])!,
      sk: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sk'])!,
      en: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}en'])!,
      czph: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}czph'])!,
      skph: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}skph'])!,
      segmentsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}segments_json']),
      tagsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags_json']),
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}difficulty'])!,
      reviewable: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}reviewable'])!,
    );
  }

  @override
  $SentencesTable createAlias(String alias) {
    return $SentencesTable(attachedDatabase, alias);
  }
}

class Sentence extends DataClass implements Insertable<Sentence> {
  final int id;
  final String contentKey;
  final int chapterId;
  final String sourceId;
  final int sortIndex;
  final String th;
  final String cz;
  final String sk;
  final String en;
  final String czph;
  final String skph;
  final String? segmentsJson;
  final String? tagsJson;
  final int difficulty;
  final bool reviewable;
  const Sentence(
      {required this.id,
      required this.contentKey,
      required this.chapterId,
      required this.sourceId,
      required this.sortIndex,
      required this.th,
      required this.cz,
      required this.sk,
      required this.en,
      required this.czph,
      required this.skph,
      this.segmentsJson,
      this.tagsJson,
      required this.difficulty,
      required this.reviewable});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_key'] = Variable<String>(contentKey);
    map['chapter_id'] = Variable<int>(chapterId);
    map['source_id'] = Variable<String>(sourceId);
    map['sort_index'] = Variable<int>(sortIndex);
    map['th'] = Variable<String>(th);
    map['cz'] = Variable<String>(cz);
    map['sk'] = Variable<String>(sk);
    map['en'] = Variable<String>(en);
    map['czph'] = Variable<String>(czph);
    map['skph'] = Variable<String>(skph);
    if (!nullToAbsent || segmentsJson != null) {
      map['segments_json'] = Variable<String>(segmentsJson);
    }
    if (!nullToAbsent || tagsJson != null) {
      map['tags_json'] = Variable<String>(tagsJson);
    }
    map['difficulty'] = Variable<int>(difficulty);
    map['reviewable'] = Variable<bool>(reviewable);
    return map;
  }

  SentencesCompanion toCompanion(bool nullToAbsent) {
    return SentencesCompanion(
      id: Value(id),
      contentKey: Value(contentKey),
      chapterId: Value(chapterId),
      sourceId: Value(sourceId),
      sortIndex: Value(sortIndex),
      th: Value(th),
      cz: Value(cz),
      sk: Value(sk),
      en: Value(en),
      czph: Value(czph),
      skph: Value(skph),
      segmentsJson: segmentsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(segmentsJson),
      tagsJson: tagsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tagsJson),
      difficulty: Value(difficulty),
      reviewable: Value(reviewable),
    );
  }

  factory Sentence.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sentence(
      id: serializer.fromJson<int>(json['id']),
      contentKey: serializer.fromJson<String>(json['contentKey']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
      th: serializer.fromJson<String>(json['th']),
      cz: serializer.fromJson<String>(json['cz']),
      sk: serializer.fromJson<String>(json['sk']),
      en: serializer.fromJson<String>(json['en']),
      czph: serializer.fromJson<String>(json['czph']),
      skph: serializer.fromJson<String>(json['skph']),
      segmentsJson: serializer.fromJson<String?>(json['segmentsJson']),
      tagsJson: serializer.fromJson<String?>(json['tagsJson']),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      reviewable: serializer.fromJson<bool>(json['reviewable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentKey': serializer.toJson<String>(contentKey),
      'chapterId': serializer.toJson<int>(chapterId),
      'sourceId': serializer.toJson<String>(sourceId),
      'sortIndex': serializer.toJson<int>(sortIndex),
      'th': serializer.toJson<String>(th),
      'cz': serializer.toJson<String>(cz),
      'sk': serializer.toJson<String>(sk),
      'en': serializer.toJson<String>(en),
      'czph': serializer.toJson<String>(czph),
      'skph': serializer.toJson<String>(skph),
      'segmentsJson': serializer.toJson<String?>(segmentsJson),
      'tagsJson': serializer.toJson<String?>(tagsJson),
      'difficulty': serializer.toJson<int>(difficulty),
      'reviewable': serializer.toJson<bool>(reviewable),
    };
  }

  Sentence copyWith(
          {int? id,
          String? contentKey,
          int? chapterId,
          String? sourceId,
          int? sortIndex,
          String? th,
          String? cz,
          String? sk,
          String? en,
          String? czph,
          String? skph,
          Value<String?> segmentsJson = const Value.absent(),
          Value<String?> tagsJson = const Value.absent(),
          int? difficulty,
          bool? reviewable}) =>
      Sentence(
        id: id ?? this.id,
        contentKey: contentKey ?? this.contentKey,
        chapterId: chapterId ?? this.chapterId,
        sourceId: sourceId ?? this.sourceId,
        sortIndex: sortIndex ?? this.sortIndex,
        th: th ?? this.th,
        cz: cz ?? this.cz,
        sk: sk ?? this.sk,
        en: en ?? this.en,
        czph: czph ?? this.czph,
        skph: skph ?? this.skph,
        segmentsJson:
            segmentsJson.present ? segmentsJson.value : this.segmentsJson,
        tagsJson: tagsJson.present ? tagsJson.value : this.tagsJson,
        difficulty: difficulty ?? this.difficulty,
        reviewable: reviewable ?? this.reviewable,
      );
  Sentence copyWithCompanion(SentencesCompanion data) {
    return Sentence(
      id: data.id.present ? data.id.value : this.id,
      contentKey:
          data.contentKey.present ? data.contentKey.value : this.contentKey,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      th: data.th.present ? data.th.value : this.th,
      cz: data.cz.present ? data.cz.value : this.cz,
      sk: data.sk.present ? data.sk.value : this.sk,
      en: data.en.present ? data.en.value : this.en,
      czph: data.czph.present ? data.czph.value : this.czph,
      skph: data.skph.present ? data.skph.value : this.skph,
      segmentsJson: data.segmentsJson.present
          ? data.segmentsJson.value
          : this.segmentsJson,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      reviewable:
          data.reviewable.present ? data.reviewable.value : this.reviewable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sentence(')
          ..write('id: $id, ')
          ..write('contentKey: $contentKey, ')
          ..write('chapterId: $chapterId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('th: $th, ')
          ..write('cz: $cz, ')
          ..write('sk: $sk, ')
          ..write('en: $en, ')
          ..write('czph: $czph, ')
          ..write('skph: $skph, ')
          ..write('segmentsJson: $segmentsJson, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('reviewable: $reviewable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      contentKey,
      chapterId,
      sourceId,
      sortIndex,
      th,
      cz,
      sk,
      en,
      czph,
      skph,
      segmentsJson,
      tagsJson,
      difficulty,
      reviewable);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sentence &&
          other.id == this.id &&
          other.contentKey == this.contentKey &&
          other.chapterId == this.chapterId &&
          other.sourceId == this.sourceId &&
          other.sortIndex == this.sortIndex &&
          other.th == this.th &&
          other.cz == this.cz &&
          other.sk == this.sk &&
          other.en == this.en &&
          other.czph == this.czph &&
          other.skph == this.skph &&
          other.segmentsJson == this.segmentsJson &&
          other.tagsJson == this.tagsJson &&
          other.difficulty == this.difficulty &&
          other.reviewable == this.reviewable);
}

class SentencesCompanion extends UpdateCompanion<Sentence> {
  final Value<int> id;
  final Value<String> contentKey;
  final Value<int> chapterId;
  final Value<String> sourceId;
  final Value<int> sortIndex;
  final Value<String> th;
  final Value<String> cz;
  final Value<String> sk;
  final Value<String> en;
  final Value<String> czph;
  final Value<String> skph;
  final Value<String?> segmentsJson;
  final Value<String?> tagsJson;
  final Value<int> difficulty;
  final Value<bool> reviewable;
  const SentencesCompanion({
    this.id = const Value.absent(),
    this.contentKey = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.th = const Value.absent(),
    this.cz = const Value.absent(),
    this.sk = const Value.absent(),
    this.en = const Value.absent(),
    this.czph = const Value.absent(),
    this.skph = const Value.absent(),
    this.segmentsJson = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.reviewable = const Value.absent(),
  });
  SentencesCompanion.insert({
    this.id = const Value.absent(),
    required String contentKey,
    required int chapterId,
    required String sourceId,
    this.sortIndex = const Value.absent(),
    required String th,
    required String cz,
    required String sk,
    this.en = const Value.absent(),
    this.czph = const Value.absent(),
    this.skph = const Value.absent(),
    this.segmentsJson = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.reviewable = const Value.absent(),
  })  : contentKey = Value(contentKey),
        chapterId = Value(chapterId),
        sourceId = Value(sourceId),
        th = Value(th),
        cz = Value(cz),
        sk = Value(sk);
  static Insertable<Sentence> custom({
    Expression<int>? id,
    Expression<String>? contentKey,
    Expression<int>? chapterId,
    Expression<String>? sourceId,
    Expression<int>? sortIndex,
    Expression<String>? th,
    Expression<String>? cz,
    Expression<String>? sk,
    Expression<String>? en,
    Expression<String>? czph,
    Expression<String>? skph,
    Expression<String>? segmentsJson,
    Expression<String>? tagsJson,
    Expression<int>? difficulty,
    Expression<bool>? reviewable,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentKey != null) 'content_key': contentKey,
      if (chapterId != null) 'chapter_id': chapterId,
      if (sourceId != null) 'source_id': sourceId,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (th != null) 'th': th,
      if (cz != null) 'cz': cz,
      if (sk != null) 'sk': sk,
      if (en != null) 'en': en,
      if (czph != null) 'czph': czph,
      if (skph != null) 'skph': skph,
      if (segmentsJson != null) 'segments_json': segmentsJson,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (difficulty != null) 'difficulty': difficulty,
      if (reviewable != null) 'reviewable': reviewable,
    });
  }

  SentencesCompanion copyWith(
      {Value<int>? id,
      Value<String>? contentKey,
      Value<int>? chapterId,
      Value<String>? sourceId,
      Value<int>? sortIndex,
      Value<String>? th,
      Value<String>? cz,
      Value<String>? sk,
      Value<String>? en,
      Value<String>? czph,
      Value<String>? skph,
      Value<String?>? segmentsJson,
      Value<String?>? tagsJson,
      Value<int>? difficulty,
      Value<bool>? reviewable}) {
    return SentencesCompanion(
      id: id ?? this.id,
      contentKey: contentKey ?? this.contentKey,
      chapterId: chapterId ?? this.chapterId,
      sourceId: sourceId ?? this.sourceId,
      sortIndex: sortIndex ?? this.sortIndex,
      th: th ?? this.th,
      cz: cz ?? this.cz,
      sk: sk ?? this.sk,
      en: en ?? this.en,
      czph: czph ?? this.czph,
      skph: skph ?? this.skph,
      segmentsJson: segmentsJson ?? this.segmentsJson,
      tagsJson: tagsJson ?? this.tagsJson,
      difficulty: difficulty ?? this.difficulty,
      reviewable: reviewable ?? this.reviewable,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentKey.present) {
      map['content_key'] = Variable<String>(contentKey.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (th.present) {
      map['th'] = Variable<String>(th.value);
    }
    if (cz.present) {
      map['cz'] = Variable<String>(cz.value);
    }
    if (sk.present) {
      map['sk'] = Variable<String>(sk.value);
    }
    if (en.present) {
      map['en'] = Variable<String>(en.value);
    }
    if (czph.present) {
      map['czph'] = Variable<String>(czph.value);
    }
    if (skph.present) {
      map['skph'] = Variable<String>(skph.value);
    }
    if (segmentsJson.present) {
      map['segments_json'] = Variable<String>(segmentsJson.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (reviewable.present) {
      map['reviewable'] = Variable<bool>(reviewable.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SentencesCompanion(')
          ..write('id: $id, ')
          ..write('contentKey: $contentKey, ')
          ..write('chapterId: $chapterId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('th: $th, ')
          ..write('cz: $cz, ')
          ..write('sk: $sk, ')
          ..write('en: $en, ')
          ..write('czph: $czph, ')
          ..write('skph: $skph, ')
          ..write('segmentsJson: $segmentsJson, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('reviewable: $reviewable')
          ..write(')'))
        .toString();
  }
}

class $SentenceProgressTable extends SentenceProgress
    with TableInfo<$SentenceProgressTable, SentenceProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SentenceProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sentenceIdMeta =
      const VerificationMeta('sentenceId');
  @override
  late final GeneratedColumn<int> sentenceId = GeneratedColumn<int>(
      'sentence_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES sentences (id)'));
  static const VerificationMeta _easeFactorMeta =
      const VerificationMeta('easeFactor');
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
      'ease_factor', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.5));
  static const VerificationMeta _intervalMeta =
      const VerificationMeta('interval');
  @override
  late final GeneratedColumn<int> interval = GeneratedColumn<int>(
      'interval', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _repetitionsMeta =
      const VerificationMeta('repetitions');
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
      'repetitions', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextReviewDateMeta =
      const VerificationMeta('nextReviewDate');
  @override
  late final GeneratedColumn<DateTime> nextReviewDate =
      GeneratedColumn<DateTime>('next_review_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastRatingMeta =
      const VerificationMeta('lastRating');
  @override
  late final GeneratedColumn<int> lastRating = GeneratedColumn<int>(
      'last_rating', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lastReviewedAtMeta =
      const VerificationMeta('lastReviewedAt');
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>('last_reviewed_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lapseCountMeta =
      const VerificationMeta('lapseCount');
  @override
  late final GeneratedColumn<int> lapseCount = GeneratedColumn<int>(
      'lapse_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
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
  @override
  List<GeneratedColumn> get $columns => [
        sentenceId,
        easeFactor,
        interval,
        repetitions,
        nextReviewDate,
        lastRating,
        lastReviewedAt,
        lapseCount,
        isHidden
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sentence_progress';
  @override
  VerificationContext validateIntegrity(
      Insertable<SentenceProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sentence_id')) {
      context.handle(
          _sentenceIdMeta,
          sentenceId.isAcceptableOrUnknown(
              data['sentence_id']!, _sentenceIdMeta));
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
          _easeFactorMeta,
          easeFactor.isAcceptableOrUnknown(
              data['ease_factor']!, _easeFactorMeta));
    }
    if (data.containsKey('interval')) {
      context.handle(_intervalMeta,
          interval.isAcceptableOrUnknown(data['interval']!, _intervalMeta));
    }
    if (data.containsKey('repetitions')) {
      context.handle(
          _repetitionsMeta,
          repetitions.isAcceptableOrUnknown(
              data['repetitions']!, _repetitionsMeta));
    }
    if (data.containsKey('next_review_date')) {
      context.handle(
          _nextReviewDateMeta,
          nextReviewDate.isAcceptableOrUnknown(
              data['next_review_date']!, _nextReviewDateMeta));
    } else if (isInserting) {
      context.missing(_nextReviewDateMeta);
    }
    if (data.containsKey('last_rating')) {
      context.handle(
          _lastRatingMeta,
          lastRating.isAcceptableOrUnknown(
              data['last_rating']!, _lastRatingMeta));
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
          _lastReviewedAtMeta,
          lastReviewedAt.isAcceptableOrUnknown(
              data['last_reviewed_at']!, _lastReviewedAtMeta));
    }
    if (data.containsKey('lapse_count')) {
      context.handle(
          _lapseCountMeta,
          lapseCount.isAcceptableOrUnknown(
              data['lapse_count']!, _lapseCountMeta));
    }
    if (data.containsKey('is_hidden')) {
      context.handle(_isHiddenMeta,
          isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sentenceId};
  @override
  SentenceProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SentenceProgressData(
      sentenceId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sentence_id'])!,
      easeFactor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ease_factor'])!,
      interval: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval'])!,
      repetitions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}repetitions'])!,
      nextReviewDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_review_date'])!,
      lastRating: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_rating']),
      lastReviewedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_reviewed_at']),
      lapseCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}lapse_count'])!,
      isHidden: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_hidden'])!,
    );
  }

  @override
  $SentenceProgressTable createAlias(String alias) {
    return $SentenceProgressTable(attachedDatabase, alias);
  }
}

class SentenceProgressData extends DataClass
    implements Insertable<SentenceProgressData> {
  final int sentenceId;
  final double easeFactor;
  final int interval;
  final int repetitions;
  final DateTime nextReviewDate;
  final int? lastRating;
  final DateTime? lastReviewedAt;
  final int lapseCount;
  final bool isHidden;
  const SentenceProgressData(
      {required this.sentenceId,
      required this.easeFactor,
      required this.interval,
      required this.repetitions,
      required this.nextReviewDate,
      this.lastRating,
      this.lastReviewedAt,
      required this.lapseCount,
      required this.isHidden});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sentence_id'] = Variable<int>(sentenceId);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['interval'] = Variable<int>(interval);
    map['repetitions'] = Variable<int>(repetitions);
    map['next_review_date'] = Variable<DateTime>(nextReviewDate);
    if (!nullToAbsent || lastRating != null) {
      map['last_rating'] = Variable<int>(lastRating);
    }
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['lapse_count'] = Variable<int>(lapseCount);
    map['is_hidden'] = Variable<bool>(isHidden);
    return map;
  }

  SentenceProgressCompanion toCompanion(bool nullToAbsent) {
    return SentenceProgressCompanion(
      sentenceId: Value(sentenceId),
      easeFactor: Value(easeFactor),
      interval: Value(interval),
      repetitions: Value(repetitions),
      nextReviewDate: Value(nextReviewDate),
      lastRating: lastRating == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRating),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      lapseCount: Value(lapseCount),
      isHidden: Value(isHidden),
    );
  }

  factory SentenceProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SentenceProgressData(
      sentenceId: serializer.fromJson<int>(json['sentenceId']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      interval: serializer.fromJson<int>(json['interval']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      nextReviewDate: serializer.fromJson<DateTime>(json['nextReviewDate']),
      lastRating: serializer.fromJson<int?>(json['lastRating']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      lapseCount: serializer.fromJson<int>(json['lapseCount']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sentenceId': serializer.toJson<int>(sentenceId),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'interval': serializer.toJson<int>(interval),
      'repetitions': serializer.toJson<int>(repetitions),
      'nextReviewDate': serializer.toJson<DateTime>(nextReviewDate),
      'lastRating': serializer.toJson<int?>(lastRating),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'lapseCount': serializer.toJson<int>(lapseCount),
      'isHidden': serializer.toJson<bool>(isHidden),
    };
  }

  SentenceProgressData copyWith(
          {int? sentenceId,
          double? easeFactor,
          int? interval,
          int? repetitions,
          DateTime? nextReviewDate,
          Value<int?> lastRating = const Value.absent(),
          Value<DateTime?> lastReviewedAt = const Value.absent(),
          int? lapseCount,
          bool? isHidden}) =>
      SentenceProgressData(
        sentenceId: sentenceId ?? this.sentenceId,
        easeFactor: easeFactor ?? this.easeFactor,
        interval: interval ?? this.interval,
        repetitions: repetitions ?? this.repetitions,
        nextReviewDate: nextReviewDate ?? this.nextReviewDate,
        lastRating: lastRating.present ? lastRating.value : this.lastRating,
        lastReviewedAt:
            lastReviewedAt.present ? lastReviewedAt.value : this.lastReviewedAt,
        lapseCount: lapseCount ?? this.lapseCount,
        isHidden: isHidden ?? this.isHidden,
      );
  SentenceProgressData copyWithCompanion(SentenceProgressCompanion data) {
    return SentenceProgressData(
      sentenceId:
          data.sentenceId.present ? data.sentenceId.value : this.sentenceId,
      easeFactor:
          data.easeFactor.present ? data.easeFactor.value : this.easeFactor,
      interval: data.interval.present ? data.interval.value : this.interval,
      repetitions:
          data.repetitions.present ? data.repetitions.value : this.repetitions,
      nextReviewDate: data.nextReviewDate.present
          ? data.nextReviewDate.value
          : this.nextReviewDate,
      lastRating:
          data.lastRating.present ? data.lastRating.value : this.lastRating,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      lapseCount:
          data.lapseCount.present ? data.lapseCount.value : this.lapseCount,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SentenceProgressData(')
          ..write('sentenceId: $sentenceId, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('interval: $interval, ')
          ..write('repetitions: $repetitions, ')
          ..write('nextReviewDate: $nextReviewDate, ')
          ..write('lastRating: $lastRating, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('isHidden: $isHidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sentenceId, easeFactor, interval, repetitions,
      nextReviewDate, lastRating, lastReviewedAt, lapseCount, isHidden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SentenceProgressData &&
          other.sentenceId == this.sentenceId &&
          other.easeFactor == this.easeFactor &&
          other.interval == this.interval &&
          other.repetitions == this.repetitions &&
          other.nextReviewDate == this.nextReviewDate &&
          other.lastRating == this.lastRating &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.lapseCount == this.lapseCount &&
          other.isHidden == this.isHidden);
}

class SentenceProgressCompanion extends UpdateCompanion<SentenceProgressData> {
  final Value<int> sentenceId;
  final Value<double> easeFactor;
  final Value<int> interval;
  final Value<int> repetitions;
  final Value<DateTime> nextReviewDate;
  final Value<int?> lastRating;
  final Value<DateTime?> lastReviewedAt;
  final Value<int> lapseCount;
  final Value<bool> isHidden;
  const SentenceProgressCompanion({
    this.sentenceId = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.interval = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.nextReviewDate = const Value.absent(),
    this.lastRating = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.lapseCount = const Value.absent(),
    this.isHidden = const Value.absent(),
  });
  SentenceProgressCompanion.insert({
    this.sentenceId = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.interval = const Value.absent(),
    this.repetitions = const Value.absent(),
    required DateTime nextReviewDate,
    this.lastRating = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.lapseCount = const Value.absent(),
    this.isHidden = const Value.absent(),
  }) : nextReviewDate = Value(nextReviewDate);
  static Insertable<SentenceProgressData> custom({
    Expression<int>? sentenceId,
    Expression<double>? easeFactor,
    Expression<int>? interval,
    Expression<int>? repetitions,
    Expression<DateTime>? nextReviewDate,
    Expression<int>? lastRating,
    Expression<DateTime>? lastReviewedAt,
    Expression<int>? lapseCount,
    Expression<bool>? isHidden,
  }) {
    return RawValuesInsertable({
      if (sentenceId != null) 'sentence_id': sentenceId,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (interval != null) 'interval': interval,
      if (repetitions != null) 'repetitions': repetitions,
      if (nextReviewDate != null) 'next_review_date': nextReviewDate,
      if (lastRating != null) 'last_rating': lastRating,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (lapseCount != null) 'lapse_count': lapseCount,
      if (isHidden != null) 'is_hidden': isHidden,
    });
  }

  SentenceProgressCompanion copyWith(
      {Value<int>? sentenceId,
      Value<double>? easeFactor,
      Value<int>? interval,
      Value<int>? repetitions,
      Value<DateTime>? nextReviewDate,
      Value<int?>? lastRating,
      Value<DateTime?>? lastReviewedAt,
      Value<int>? lapseCount,
      Value<bool>? isHidden}) {
    return SentenceProgressCompanion(
      sentenceId: sentenceId ?? this.sentenceId,
      easeFactor: easeFactor ?? this.easeFactor,
      interval: interval ?? this.interval,
      repetitions: repetitions ?? this.repetitions,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
      lastRating: lastRating ?? this.lastRating,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      lapseCount: lapseCount ?? this.lapseCount,
      isHidden: isHidden ?? this.isHidden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sentenceId.present) {
      map['sentence_id'] = Variable<int>(sentenceId.value);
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
    if (lastRating.present) {
      map['last_rating'] = Variable<int>(lastRating.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (lapseCount.present) {
      map['lapse_count'] = Variable<int>(lapseCount.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SentenceProgressCompanion(')
          ..write('sentenceId: $sentenceId, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('interval: $interval, ')
          ..write('repetitions: $repetitions, ')
          ..write('nextReviewDate: $nextReviewDate, ')
          ..write('lastRating: $lastRating, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('isHidden: $isHidden')
          ..write(')'))
        .toString();
  }
}

class $StoryProgressTable extends StoryProgress
    with TableInfo<$StoryProgressTable, StoryProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES chapters (id)'));
  static const VerificationMeta _nodeIndexMeta =
      const VerificationMeta('nodeIndex');
  @override
  late final GeneratedColumn<int> nodeIndex = GeneratedColumn<int>(
      'node_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('locked'));
  static const VerificationMeta _sceneIdMeta =
      const VerificationMeta('sceneId');
  @override
  late final GeneratedColumn<String> sceneId = GeneratedColumn<String>(
      'scene_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dialogueTurnIndexMeta =
      const VerificationMeta('dialogueTurnIndex');
  @override
  late final GeneratedColumn<int> dialogueTurnIndex = GeneratedColumn<int>(
      'dialogue_turn_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _storyFlagsJsonMeta =
      const VerificationMeta('storyFlagsJson');
  @override
  late final GeneratedColumn<String> storyFlagsJson = GeneratedColumn<String>(
      'story_flags_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _attemptCountMeta =
      const VerificationMeta('attemptCount');
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
      'attempt_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _xpAwardedMeta =
      const VerificationMeta('xpAwarded');
  @override
  late final GeneratedColumn<int> xpAwarded = GeneratedColumn<int>(
      'xp_awarded', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        chapterId,
        nodeIndex,
        status,
        sceneId,
        dialogueTurnIndex,
        storyFlagsJson,
        startedAt,
        completedAt,
        attemptCount,
        xpAwarded,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_progress';
  @override
  VerificationContext validateIntegrity(Insertable<StoryProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('node_index')) {
      context.handle(_nodeIndexMeta,
          nodeIndex.isAcceptableOrUnknown(data['node_index']!, _nodeIndexMeta));
    } else if (isInserting) {
      context.missing(_nodeIndexMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('scene_id')) {
      context.handle(_sceneIdMeta,
          sceneId.isAcceptableOrUnknown(data['scene_id']!, _sceneIdMeta));
    }
    if (data.containsKey('dialogue_turn_index')) {
      context.handle(
          _dialogueTurnIndexMeta,
          dialogueTurnIndex.isAcceptableOrUnknown(
              data['dialogue_turn_index']!, _dialogueTurnIndexMeta));
    }
    if (data.containsKey('story_flags_json')) {
      context.handle(
          _storyFlagsJsonMeta,
          storyFlagsJson.isAcceptableOrUnknown(
              data['story_flags_json']!, _storyFlagsJsonMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
          _attemptCountMeta,
          attemptCount.isAcceptableOrUnknown(
              data['attempt_count']!, _attemptCountMeta));
    }
    if (data.containsKey('xp_awarded')) {
      context.handle(_xpAwardedMeta,
          xpAwarded.isAcceptableOrUnknown(data['xp_awarded']!, _xpAwardedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chapterId, nodeIndex};
  @override
  StoryProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryProgressData(
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      nodeIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}node_index'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      sceneId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scene_id']),
      dialogueTurnIndex: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}dialogue_turn_index'])!,
      storyFlagsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}story_flags_json']),
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at']),
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      attemptCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempt_count'])!,
      xpAwarded: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}xp_awarded'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $StoryProgressTable createAlias(String alias) {
    return $StoryProgressTable(attachedDatabase, alias);
  }
}

class StoryProgressData extends DataClass
    implements Insertable<StoryProgressData> {
  final int chapterId;
  final int nodeIndex;
  final String status;
  final String? sceneId;
  final int dialogueTurnIndex;
  final String? storyFlagsJson;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int attemptCount;
  final int xpAwarded;
  final DateTime updatedAt;
  const StoryProgressData(
      {required this.chapterId,
      required this.nodeIndex,
      required this.status,
      this.sceneId,
      required this.dialogueTurnIndex,
      this.storyFlagsJson,
      this.startedAt,
      this.completedAt,
      required this.attemptCount,
      required this.xpAwarded,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chapter_id'] = Variable<int>(chapterId);
    map['node_index'] = Variable<int>(nodeIndex);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sceneId != null) {
      map['scene_id'] = Variable<String>(sceneId);
    }
    map['dialogue_turn_index'] = Variable<int>(dialogueTurnIndex);
    if (!nullToAbsent || storyFlagsJson != null) {
      map['story_flags_json'] = Variable<String>(storyFlagsJson);
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    map['xp_awarded'] = Variable<int>(xpAwarded);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StoryProgressCompanion toCompanion(bool nullToAbsent) {
    return StoryProgressCompanion(
      chapterId: Value(chapterId),
      nodeIndex: Value(nodeIndex),
      status: Value(status),
      sceneId: sceneId == null && nullToAbsent
          ? const Value.absent()
          : Value(sceneId),
      dialogueTurnIndex: Value(dialogueTurnIndex),
      storyFlagsJson: storyFlagsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(storyFlagsJson),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      attemptCount: Value(attemptCount),
      xpAwarded: Value(xpAwarded),
      updatedAt: Value(updatedAt),
    );
  }

  factory StoryProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryProgressData(
      chapterId: serializer.fromJson<int>(json['chapterId']),
      nodeIndex: serializer.fromJson<int>(json['nodeIndex']),
      status: serializer.fromJson<String>(json['status']),
      sceneId: serializer.fromJson<String?>(json['sceneId']),
      dialogueTurnIndex: serializer.fromJson<int>(json['dialogueTurnIndex']),
      storyFlagsJson: serializer.fromJson<String?>(json['storyFlagsJson']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      xpAwarded: serializer.fromJson<int>(json['xpAwarded']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chapterId': serializer.toJson<int>(chapterId),
      'nodeIndex': serializer.toJson<int>(nodeIndex),
      'status': serializer.toJson<String>(status),
      'sceneId': serializer.toJson<String?>(sceneId),
      'dialogueTurnIndex': serializer.toJson<int>(dialogueTurnIndex),
      'storyFlagsJson': serializer.toJson<String?>(storyFlagsJson),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'xpAwarded': serializer.toJson<int>(xpAwarded),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StoryProgressData copyWith(
          {int? chapterId,
          int? nodeIndex,
          String? status,
          Value<String?> sceneId = const Value.absent(),
          int? dialogueTurnIndex,
          Value<String?> storyFlagsJson = const Value.absent(),
          Value<DateTime?> startedAt = const Value.absent(),
          Value<DateTime?> completedAt = const Value.absent(),
          int? attemptCount,
          int? xpAwarded,
          DateTime? updatedAt}) =>
      StoryProgressData(
        chapterId: chapterId ?? this.chapterId,
        nodeIndex: nodeIndex ?? this.nodeIndex,
        status: status ?? this.status,
        sceneId: sceneId.present ? sceneId.value : this.sceneId,
        dialogueTurnIndex: dialogueTurnIndex ?? this.dialogueTurnIndex,
        storyFlagsJson:
            storyFlagsJson.present ? storyFlagsJson.value : this.storyFlagsJson,
        startedAt: startedAt.present ? startedAt.value : this.startedAt,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        attemptCount: attemptCount ?? this.attemptCount,
        xpAwarded: xpAwarded ?? this.xpAwarded,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  StoryProgressData copyWithCompanion(StoryProgressCompanion data) {
    return StoryProgressData(
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      nodeIndex: data.nodeIndex.present ? data.nodeIndex.value : this.nodeIndex,
      status: data.status.present ? data.status.value : this.status,
      sceneId: data.sceneId.present ? data.sceneId.value : this.sceneId,
      dialogueTurnIndex: data.dialogueTurnIndex.present
          ? data.dialogueTurnIndex.value
          : this.dialogueTurnIndex,
      storyFlagsJson: data.storyFlagsJson.present
          ? data.storyFlagsJson.value
          : this.storyFlagsJson,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      xpAwarded: data.xpAwarded.present ? data.xpAwarded.value : this.xpAwarded,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryProgressData(')
          ..write('chapterId: $chapterId, ')
          ..write('nodeIndex: $nodeIndex, ')
          ..write('status: $status, ')
          ..write('sceneId: $sceneId, ')
          ..write('dialogueTurnIndex: $dialogueTurnIndex, ')
          ..write('storyFlagsJson: $storyFlagsJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('xpAwarded: $xpAwarded, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      chapterId,
      nodeIndex,
      status,
      sceneId,
      dialogueTurnIndex,
      storyFlagsJson,
      startedAt,
      completedAt,
      attemptCount,
      xpAwarded,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryProgressData &&
          other.chapterId == this.chapterId &&
          other.nodeIndex == this.nodeIndex &&
          other.status == this.status &&
          other.sceneId == this.sceneId &&
          other.dialogueTurnIndex == this.dialogueTurnIndex &&
          other.storyFlagsJson == this.storyFlagsJson &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.attemptCount == this.attemptCount &&
          other.xpAwarded == this.xpAwarded &&
          other.updatedAt == this.updatedAt);
}

class StoryProgressCompanion extends UpdateCompanion<StoryProgressData> {
  final Value<int> chapterId;
  final Value<int> nodeIndex;
  final Value<String> status;
  final Value<String?> sceneId;
  final Value<int> dialogueTurnIndex;
  final Value<String?> storyFlagsJson;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int> attemptCount;
  final Value<int> xpAwarded;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const StoryProgressCompanion({
    this.chapterId = const Value.absent(),
    this.nodeIndex = const Value.absent(),
    this.status = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.dialogueTurnIndex = const Value.absent(),
    this.storyFlagsJson = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.xpAwarded = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoryProgressCompanion.insert({
    required int chapterId,
    required int nodeIndex,
    this.status = const Value.absent(),
    this.sceneId = const Value.absent(),
    this.dialogueTurnIndex = const Value.absent(),
    this.storyFlagsJson = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.xpAwarded = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : chapterId = Value(chapterId),
        nodeIndex = Value(nodeIndex),
        updatedAt = Value(updatedAt);
  static Insertable<StoryProgressData> custom({
    Expression<int>? chapterId,
    Expression<int>? nodeIndex,
    Expression<String>? status,
    Expression<String>? sceneId,
    Expression<int>? dialogueTurnIndex,
    Expression<String>? storyFlagsJson,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? attemptCount,
    Expression<int>? xpAwarded,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chapterId != null) 'chapter_id': chapterId,
      if (nodeIndex != null) 'node_index': nodeIndex,
      if (status != null) 'status': status,
      if (sceneId != null) 'scene_id': sceneId,
      if (dialogueTurnIndex != null) 'dialogue_turn_index': dialogueTurnIndex,
      if (storyFlagsJson != null) 'story_flags_json': storyFlagsJson,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (xpAwarded != null) 'xp_awarded': xpAwarded,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoryProgressCompanion copyWith(
      {Value<int>? chapterId,
      Value<int>? nodeIndex,
      Value<String>? status,
      Value<String?>? sceneId,
      Value<int>? dialogueTurnIndex,
      Value<String?>? storyFlagsJson,
      Value<DateTime?>? startedAt,
      Value<DateTime?>? completedAt,
      Value<int>? attemptCount,
      Value<int>? xpAwarded,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return StoryProgressCompanion(
      chapterId: chapterId ?? this.chapterId,
      nodeIndex: nodeIndex ?? this.nodeIndex,
      status: status ?? this.status,
      sceneId: sceneId ?? this.sceneId,
      dialogueTurnIndex: dialogueTurnIndex ?? this.dialogueTurnIndex,
      storyFlagsJson: storyFlagsJson ?? this.storyFlagsJson,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      attemptCount: attemptCount ?? this.attemptCount,
      xpAwarded: xpAwarded ?? this.xpAwarded,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (nodeIndex.present) {
      map['node_index'] = Variable<int>(nodeIndex.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sceneId.present) {
      map['scene_id'] = Variable<String>(sceneId.value);
    }
    if (dialogueTurnIndex.present) {
      map['dialogue_turn_index'] = Variable<int>(dialogueTurnIndex.value);
    }
    if (storyFlagsJson.present) {
      map['story_flags_json'] = Variable<String>(storyFlagsJson.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (xpAwarded.present) {
      map['xp_awarded'] = Variable<int>(xpAwarded.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryProgressCompanion(')
          ..write('chapterId: $chapterId, ')
          ..write('nodeIndex: $nodeIndex, ')
          ..write('status: $status, ')
          ..write('sceneId: $sceneId, ')
          ..write('dialogueTurnIndex: $dialogueTurnIndex, ')
          ..write('storyFlagsJson: $storyFlagsJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('xpAwarded: $xpAwarded, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NpcAffinityTable extends NpcAffinity
    with TableInfo<$NpcAffinityTable, NpcAffinityData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NpcAffinityTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _npcIdMeta = const VerificationMeta('npcId');
  @override
  late final GeneratedColumn<String> npcId = GeneratedColumn<String>(
      'npc_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
      'score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _relationshipStageMeta =
      const VerificationMeta('relationshipStage');
  @override
  late final GeneratedColumn<String> relationshipStage =
      GeneratedColumn<String>('relationship_stage', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('acquaintance'));
  static const VerificationMeta _lastInteractionAtMeta =
      const VerificationMeta('lastInteractionAt');
  @override
  late final GeneratedColumn<DateTime> lastInteractionAt =
      GeneratedColumn<DateTime>('last_interaction_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _unlockedMemoriesJsonMeta =
      const VerificationMeta('unlockedMemoriesJson');
  @override
  late final GeneratedColumn<String> unlockedMemoriesJson =
      GeneratedColumn<String>('unlocked_memories_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        npcId,
        score,
        relationshipStage,
        lastInteractionAt,
        unlockedMemoriesJson,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'npc_affinity';
  @override
  VerificationContext validateIntegrity(Insertable<NpcAffinityData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('npc_id')) {
      context.handle(
          _npcIdMeta, npcId.isAcceptableOrUnknown(data['npc_id']!, _npcIdMeta));
    } else if (isInserting) {
      context.missing(_npcIdMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    }
    if (data.containsKey('relationship_stage')) {
      context.handle(
          _relationshipStageMeta,
          relationshipStage.isAcceptableOrUnknown(
              data['relationship_stage']!, _relationshipStageMeta));
    }
    if (data.containsKey('last_interaction_at')) {
      context.handle(
          _lastInteractionAtMeta,
          lastInteractionAt.isAcceptableOrUnknown(
              data['last_interaction_at']!, _lastInteractionAtMeta));
    }
    if (data.containsKey('unlocked_memories_json')) {
      context.handle(
          _unlockedMemoriesJsonMeta,
          unlockedMemoriesJson.isAcceptableOrUnknown(
              data['unlocked_memories_json']!, _unlockedMemoriesJsonMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {npcId};
  @override
  NpcAffinityData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NpcAffinityData(
      npcId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}npc_id'])!,
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}score'])!,
      relationshipStage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}relationship_stage'])!,
      lastInteractionAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_interaction_at']),
      unlockedMemoriesJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unlocked_memories_json']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $NpcAffinityTable createAlias(String alias) {
    return $NpcAffinityTable(attachedDatabase, alias);
  }
}

class NpcAffinityData extends DataClass implements Insertable<NpcAffinityData> {
  final String npcId;
  final int score;
  final String relationshipStage;
  final DateTime? lastInteractionAt;
  final String? unlockedMemoriesJson;
  final DateTime updatedAt;
  const NpcAffinityData(
      {required this.npcId,
      required this.score,
      required this.relationshipStage,
      this.lastInteractionAt,
      this.unlockedMemoriesJson,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['npc_id'] = Variable<String>(npcId);
    map['score'] = Variable<int>(score);
    map['relationship_stage'] = Variable<String>(relationshipStage);
    if (!nullToAbsent || lastInteractionAt != null) {
      map['last_interaction_at'] = Variable<DateTime>(lastInteractionAt);
    }
    if (!nullToAbsent || unlockedMemoriesJson != null) {
      map['unlocked_memories_json'] = Variable<String>(unlockedMemoriesJson);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NpcAffinityCompanion toCompanion(bool nullToAbsent) {
    return NpcAffinityCompanion(
      npcId: Value(npcId),
      score: Value(score),
      relationshipStage: Value(relationshipStage),
      lastInteractionAt: lastInteractionAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastInteractionAt),
      unlockedMemoriesJson: unlockedMemoriesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedMemoriesJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory NpcAffinityData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NpcAffinityData(
      npcId: serializer.fromJson<String>(json['npcId']),
      score: serializer.fromJson<int>(json['score']),
      relationshipStage: serializer.fromJson<String>(json['relationshipStage']),
      lastInteractionAt:
          serializer.fromJson<DateTime?>(json['lastInteractionAt']),
      unlockedMemoriesJson:
          serializer.fromJson<String?>(json['unlockedMemoriesJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'npcId': serializer.toJson<String>(npcId),
      'score': serializer.toJson<int>(score),
      'relationshipStage': serializer.toJson<String>(relationshipStage),
      'lastInteractionAt': serializer.toJson<DateTime?>(lastInteractionAt),
      'unlockedMemoriesJson': serializer.toJson<String?>(unlockedMemoriesJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NpcAffinityData copyWith(
          {String? npcId,
          int? score,
          String? relationshipStage,
          Value<DateTime?> lastInteractionAt = const Value.absent(),
          Value<String?> unlockedMemoriesJson = const Value.absent(),
          DateTime? updatedAt}) =>
      NpcAffinityData(
        npcId: npcId ?? this.npcId,
        score: score ?? this.score,
        relationshipStage: relationshipStage ?? this.relationshipStage,
        lastInteractionAt: lastInteractionAt.present
            ? lastInteractionAt.value
            : this.lastInteractionAt,
        unlockedMemoriesJson: unlockedMemoriesJson.present
            ? unlockedMemoriesJson.value
            : this.unlockedMemoriesJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  NpcAffinityData copyWithCompanion(NpcAffinityCompanion data) {
    return NpcAffinityData(
      npcId: data.npcId.present ? data.npcId.value : this.npcId,
      score: data.score.present ? data.score.value : this.score,
      relationshipStage: data.relationshipStage.present
          ? data.relationshipStage.value
          : this.relationshipStage,
      lastInteractionAt: data.lastInteractionAt.present
          ? data.lastInteractionAt.value
          : this.lastInteractionAt,
      unlockedMemoriesJson: data.unlockedMemoriesJson.present
          ? data.unlockedMemoriesJson.value
          : this.unlockedMemoriesJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NpcAffinityData(')
          ..write('npcId: $npcId, ')
          ..write('score: $score, ')
          ..write('relationshipStage: $relationshipStage, ')
          ..write('lastInteractionAt: $lastInteractionAt, ')
          ..write('unlockedMemoriesJson: $unlockedMemoriesJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(npcId, score, relationshipStage,
      lastInteractionAt, unlockedMemoriesJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NpcAffinityData &&
          other.npcId == this.npcId &&
          other.score == this.score &&
          other.relationshipStage == this.relationshipStage &&
          other.lastInteractionAt == this.lastInteractionAt &&
          other.unlockedMemoriesJson == this.unlockedMemoriesJson &&
          other.updatedAt == this.updatedAt);
}

class NpcAffinityCompanion extends UpdateCompanion<NpcAffinityData> {
  final Value<String> npcId;
  final Value<int> score;
  final Value<String> relationshipStage;
  final Value<DateTime?> lastInteractionAt;
  final Value<String?> unlockedMemoriesJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NpcAffinityCompanion({
    this.npcId = const Value.absent(),
    this.score = const Value.absent(),
    this.relationshipStage = const Value.absent(),
    this.lastInteractionAt = const Value.absent(),
    this.unlockedMemoriesJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NpcAffinityCompanion.insert({
    required String npcId,
    this.score = const Value.absent(),
    this.relationshipStage = const Value.absent(),
    this.lastInteractionAt = const Value.absent(),
    this.unlockedMemoriesJson = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  })  : npcId = Value(npcId),
        updatedAt = Value(updatedAt);
  static Insertable<NpcAffinityData> custom({
    Expression<String>? npcId,
    Expression<int>? score,
    Expression<String>? relationshipStage,
    Expression<DateTime>? lastInteractionAt,
    Expression<String>? unlockedMemoriesJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (npcId != null) 'npc_id': npcId,
      if (score != null) 'score': score,
      if (relationshipStage != null) 'relationship_stage': relationshipStage,
      if (lastInteractionAt != null) 'last_interaction_at': lastInteractionAt,
      if (unlockedMemoriesJson != null)
        'unlocked_memories_json': unlockedMemoriesJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NpcAffinityCompanion copyWith(
      {Value<String>? npcId,
      Value<int>? score,
      Value<String>? relationshipStage,
      Value<DateTime?>? lastInteractionAt,
      Value<String?>? unlockedMemoriesJson,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return NpcAffinityCompanion(
      npcId: npcId ?? this.npcId,
      score: score ?? this.score,
      relationshipStage: relationshipStage ?? this.relationshipStage,
      lastInteractionAt: lastInteractionAt ?? this.lastInteractionAt,
      unlockedMemoriesJson: unlockedMemoriesJson ?? this.unlockedMemoriesJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (npcId.present) {
      map['npc_id'] = Variable<String>(npcId.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (relationshipStage.present) {
      map['relationship_stage'] = Variable<String>(relationshipStage.value);
    }
    if (lastInteractionAt.present) {
      map['last_interaction_at'] = Variable<DateTime>(lastInteractionAt.value);
    }
    if (unlockedMemoriesJson.present) {
      map['unlocked_memories_json'] =
          Variable<String>(unlockedMemoriesJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NpcAffinityCompanion(')
          ..write('npcId: $npcId, ')
          ..write('score: $score, ')
          ..write('relationshipStage: $relationshipStage, ')
          ..write('lastInteractionAt: $lastInteractionAt, ')
          ..write('unlockedMemoriesJson: $unlockedMemoriesJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoryJournalEntriesTable extends StoryJournalEntries
    with TableInfo<$StoryJournalEntriesTable, StoryJournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryJournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _artifactIdMeta =
      const VerificationMeta('artifactId');
  @override
  late final GeneratedColumn<String> artifactId = GeneratedColumn<String>(
      'artifact_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _chapterIdMeta =
      const VerificationMeta('chapterId');
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
      'chapter_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES chapters (id)'));
  static const VerificationMeta _actIdMeta = const VerificationMeta('actId');
  @override
  late final GeneratedColumn<String> actId = GeneratedColumn<String>(
      'act_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _unlockedAtMeta =
      const VerificationMeta('unlockedAt');
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
      'unlocked_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _viewedAtMeta =
      const VerificationMeta('viewedAt');
  @override
  late final GeneratedColumn<DateTime> viewedAt = GeneratedColumn<DateTime>(
      'viewed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _metadataJsonMeta =
      const VerificationMeta('metadataJson');
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
      'metadata_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [artifactId, chapterId, actId, unlockedAt, viewedAt, metadataJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_journal_entries';
  @override
  VerificationContext validateIntegrity(Insertable<StoryJournalEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('artifact_id')) {
      context.handle(
          _artifactIdMeta,
          artifactId.isAcceptableOrUnknown(
              data['artifact_id']!, _artifactIdMeta));
    } else if (isInserting) {
      context.missing(_artifactIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(_chapterIdMeta,
          chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta));
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('act_id')) {
      context.handle(
          _actIdMeta, actId.isAcceptableOrUnknown(data['act_id']!, _actIdMeta));
    } else if (isInserting) {
      context.missing(_actIdMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
          _unlockedAtMeta,
          unlockedAt.isAcceptableOrUnknown(
              data['unlocked_at']!, _unlockedAtMeta));
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    if (data.containsKey('viewed_at')) {
      context.handle(_viewedAtMeta,
          viewedAt.isAcceptableOrUnknown(data['viewed_at']!, _viewedAtMeta));
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
          _metadataJsonMeta,
          metadataJson.isAcceptableOrUnknown(
              data['metadata_json']!, _metadataJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {artifactId};
  @override
  StoryJournalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryJournalEntry(
      artifactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}artifact_id'])!,
      chapterId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_id'])!,
      actId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}act_id'])!,
      unlockedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}unlocked_at'])!,
      viewedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}viewed_at']),
      metadataJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metadata_json']),
    );
  }

  @override
  $StoryJournalEntriesTable createAlias(String alias) {
    return $StoryJournalEntriesTable(attachedDatabase, alias);
  }
}

class StoryJournalEntry extends DataClass
    implements Insertable<StoryJournalEntry> {
  final String artifactId;
  final int chapterId;
  final String actId;
  final DateTime unlockedAt;
  final DateTime? viewedAt;
  final String? metadataJson;
  const StoryJournalEntry(
      {required this.artifactId,
      required this.chapterId,
      required this.actId,
      required this.unlockedAt,
      this.viewedAt,
      this.metadataJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['artifact_id'] = Variable<String>(artifactId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['act_id'] = Variable<String>(actId);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    if (!nullToAbsent || viewedAt != null) {
      map['viewed_at'] = Variable<DateTime>(viewedAt);
    }
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    return map;
  }

  StoryJournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return StoryJournalEntriesCompanion(
      artifactId: Value(artifactId),
      chapterId: Value(chapterId),
      actId: Value(actId),
      unlockedAt: Value(unlockedAt),
      viewedAt: viewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(viewedAt),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
    );
  }

  factory StoryJournalEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryJournalEntry(
      artifactId: serializer.fromJson<String>(json['artifactId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      actId: serializer.fromJson<String>(json['actId']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
      viewedAt: serializer.fromJson<DateTime?>(json['viewedAt']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'artifactId': serializer.toJson<String>(artifactId),
      'chapterId': serializer.toJson<int>(chapterId),
      'actId': serializer.toJson<String>(actId),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
      'viewedAt': serializer.toJson<DateTime?>(viewedAt),
      'metadataJson': serializer.toJson<String?>(metadataJson),
    };
  }

  StoryJournalEntry copyWith(
          {String? artifactId,
          int? chapterId,
          String? actId,
          DateTime? unlockedAt,
          Value<DateTime?> viewedAt = const Value.absent(),
          Value<String?> metadataJson = const Value.absent()}) =>
      StoryJournalEntry(
        artifactId: artifactId ?? this.artifactId,
        chapterId: chapterId ?? this.chapterId,
        actId: actId ?? this.actId,
        unlockedAt: unlockedAt ?? this.unlockedAt,
        viewedAt: viewedAt.present ? viewedAt.value : this.viewedAt,
        metadataJson:
            metadataJson.present ? metadataJson.value : this.metadataJson,
      );
  StoryJournalEntry copyWithCompanion(StoryJournalEntriesCompanion data) {
    return StoryJournalEntry(
      artifactId:
          data.artifactId.present ? data.artifactId.value : this.artifactId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      actId: data.actId.present ? data.actId.value : this.actId,
      unlockedAt:
          data.unlockedAt.present ? data.unlockedAt.value : this.unlockedAt,
      viewedAt: data.viewedAt.present ? data.viewedAt.value : this.viewedAt,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryJournalEntry(')
          ..write('artifactId: $artifactId, ')
          ..write('chapterId: $chapterId, ')
          ..write('actId: $actId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('metadataJson: $metadataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      artifactId, chapterId, actId, unlockedAt, viewedAt, metadataJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryJournalEntry &&
          other.artifactId == this.artifactId &&
          other.chapterId == this.chapterId &&
          other.actId == this.actId &&
          other.unlockedAt == this.unlockedAt &&
          other.viewedAt == this.viewedAt &&
          other.metadataJson == this.metadataJson);
}

class StoryJournalEntriesCompanion extends UpdateCompanion<StoryJournalEntry> {
  final Value<String> artifactId;
  final Value<int> chapterId;
  final Value<String> actId;
  final Value<DateTime> unlockedAt;
  final Value<DateTime?> viewedAt;
  final Value<String?> metadataJson;
  final Value<int> rowid;
  const StoryJournalEntriesCompanion({
    this.artifactId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.actId = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.viewedAt = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoryJournalEntriesCompanion.insert({
    required String artifactId,
    required int chapterId,
    required String actId,
    required DateTime unlockedAt,
    this.viewedAt = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : artifactId = Value(artifactId),
        chapterId = Value(chapterId),
        actId = Value(actId),
        unlockedAt = Value(unlockedAt);
  static Insertable<StoryJournalEntry> custom({
    Expression<String>? artifactId,
    Expression<int>? chapterId,
    Expression<String>? actId,
    Expression<DateTime>? unlockedAt,
    Expression<DateTime>? viewedAt,
    Expression<String>? metadataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (artifactId != null) 'artifact_id': artifactId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (actId != null) 'act_id': actId,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (viewedAt != null) 'viewed_at': viewedAt,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoryJournalEntriesCompanion copyWith(
      {Value<String>? artifactId,
      Value<int>? chapterId,
      Value<String>? actId,
      Value<DateTime>? unlockedAt,
      Value<DateTime?>? viewedAt,
      Value<String?>? metadataJson,
      Value<int>? rowid}) {
    return StoryJournalEntriesCompanion(
      artifactId: artifactId ?? this.artifactId,
      chapterId: chapterId ?? this.chapterId,
      actId: actId ?? this.actId,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      viewedAt: viewedAt ?? this.viewedAt,
      metadataJson: metadataJson ?? this.metadataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (artifactId.present) {
      map['artifact_id'] = Variable<String>(artifactId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (actId.present) {
      map['act_id'] = Variable<String>(actId.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (viewedAt.present) {
      map['viewed_at'] = Variable<DateTime>(viewedAt.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryJournalEntriesCompanion(')
          ..write('artifactId: $artifactId, ')
          ..write('chapterId: $chapterId, ')
          ..write('actId: $actId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('metadataJson: $metadataJson, ')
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
  late final $SentencesTable sentences = $SentencesTable(this);
  late final $SentenceProgressTable sentenceProgress =
      $SentenceProgressTable(this);
  late final $StoryProgressTable storyProgress = $StoryProgressTable(this);
  late final $NpcAffinityTable npcAffinity = $NpcAffinityTable(this);
  late final $StoryJournalEntriesTable storyJournalEntries =
      $StoryJournalEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        chapters,
        words,
        cardProgress,
        scriptProgress,
        sentences,
        sentenceProgress,
        storyProgress,
        npcAffinity,
        storyJournalEntries
      ];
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

  static MultiTypedResultKey<$SentencesTable, List<Sentence>>
      _sentencesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.sentences,
              aliasName:
                  $_aliasNameGenerator(db.chapters.id, db.sentences.chapterId));

  $$SentencesTableProcessedTableManager get sentencesRefs {
    final manager = $$SentencesTableTableManager($_db, $_db.sentences)
        .filter((f) => f.chapterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sentencesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StoryProgressTable, List<StoryProgressData>>
      _storyProgressRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.storyProgress,
              aliasName: $_aliasNameGenerator(
                  db.chapters.id, db.storyProgress.chapterId));

  $$StoryProgressTableProcessedTableManager get storyProgressRefs {
    final manager = $$StoryProgressTableTableManager($_db, $_db.storyProgress)
        .filter((f) => f.chapterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_storyProgressRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StoryJournalEntriesTable, List<StoryJournalEntry>>
      _storyJournalEntriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.storyJournalEntries,
              aliasName: $_aliasNameGenerator(
                  db.chapters.id, db.storyJournalEntries.chapterId));

  $$StoryJournalEntriesTableProcessedTableManager get storyJournalEntriesRefs {
    final manager =
        $$StoryJournalEntriesTableTableManager($_db, $_db.storyJournalEntries)
            .filter((f) => f.chapterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_storyJournalEntriesRefsTable($_db));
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

  Expression<bool> sentencesRefs(
      Expression<bool> Function($$SentencesTableFilterComposer f) f) {
    final $$SentencesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sentences,
        getReferencedColumn: (t) => t.chapterId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SentencesTableFilterComposer(
              $db: $db,
              $table: $db.sentences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> storyProgressRefs(
      Expression<bool> Function($$StoryProgressTableFilterComposer f) f) {
    final $$StoryProgressTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyProgress,
        getReferencedColumn: (t) => t.chapterId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryProgressTableFilterComposer(
              $db: $db,
              $table: $db.storyProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> storyJournalEntriesRefs(
      Expression<bool> Function($$StoryJournalEntriesTableFilterComposer f) f) {
    final $$StoryJournalEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyJournalEntries,
        getReferencedColumn: (t) => t.chapterId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryJournalEntriesTableFilterComposer(
              $db: $db,
              $table: $db.storyJournalEntries,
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

  Expression<T> sentencesRefs<T extends Object>(
      Expression<T> Function($$SentencesTableAnnotationComposer a) f) {
    final $$SentencesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sentences,
        getReferencedColumn: (t) => t.chapterId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SentencesTableAnnotationComposer(
              $db: $db,
              $table: $db.sentences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> storyProgressRefs<T extends Object>(
      Expression<T> Function($$StoryProgressTableAnnotationComposer a) f) {
    final $$StoryProgressTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.storyProgress,
        getReferencedColumn: (t) => t.chapterId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StoryProgressTableAnnotationComposer(
              $db: $db,
              $table: $db.storyProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> storyJournalEntriesRefs<T extends Object>(
      Expression<T> Function($$StoryJournalEntriesTableAnnotationComposer a)
          f) {
    final $$StoryJournalEntriesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.storyJournalEntries,
            getReferencedColumn: (t) => t.chapterId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$StoryJournalEntriesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.storyJournalEntries,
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
    PrefetchHooks Function(
        {bool wordsRefs,
        bool sentencesRefs,
        bool storyProgressRefs,
        bool storyJournalEntriesRefs})> {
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
          prefetchHooksCallback: (
              {wordsRefs = false,
              sentencesRefs = false,
              storyProgressRefs = false,
              storyJournalEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (wordsRefs) db.words,
                if (sentencesRefs) db.sentences,
                if (storyProgressRefs) db.storyProgress,
                if (storyJournalEntriesRefs) db.storyJournalEntries
              ],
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
                        typedResults: items),
                  if (sentencesRefs)
                    await $_getPrefetchedData<Chapter, $ChaptersTable,
                            Sentence>(
                        currentTable: table,
                        referencedTable:
                            $$ChaptersTableReferences._sentencesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ChaptersTableReferences(db, table, p0)
                                .sentencesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.chapterId == item.id),
                        typedResults: items),
                  if (storyProgressRefs)
                    await $_getPrefetchedData<Chapter, $ChaptersTable,
                            StoryProgressData>(
                        currentTable: table,
                        referencedTable: $$ChaptersTableReferences
                            ._storyProgressRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ChaptersTableReferences(db, table, p0)
                                .storyProgressRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.chapterId == item.id),
                        typedResults: items),
                  if (storyJournalEntriesRefs)
                    await $_getPrefetchedData<Chapter, $ChaptersTable,
                            StoryJournalEntry>(
                        currentTable: table,
                        referencedTable: $$ChaptersTableReferences
                            ._storyJournalEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ChaptersTableReferences(db, table, p0)
                                .storyJournalEntriesRefs,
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
    PrefetchHooks Function(
        {bool wordsRefs,
        bool sentencesRefs,
        bool storyProgressRefs,
        bool storyJournalEntriesRefs})>;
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
  Value<int> lapseCount,
  Value<DateTime?> lastReviewedAt,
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
  Value<int> lapseCount,
  Value<DateTime?> lastReviewedAt,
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

  ColumnFilters<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnFilters(column));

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

  ColumnOrderings<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnOrderings(column));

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

  GeneratedColumn<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt, builder: (column) => column);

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
            Value<int> lapseCount = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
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
            lapseCount: lapseCount,
            lastReviewedAt: lastReviewedAt,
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
            Value<int> lapseCount = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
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
            lapseCount: lapseCount,
            lastReviewedAt: lastReviewedAt,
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
typedef $$SentencesTableCreateCompanionBuilder = SentencesCompanion Function({
  Value<int> id,
  required String contentKey,
  required int chapterId,
  required String sourceId,
  Value<int> sortIndex,
  required String th,
  required String cz,
  required String sk,
  Value<String> en,
  Value<String> czph,
  Value<String> skph,
  Value<String?> segmentsJson,
  Value<String?> tagsJson,
  Value<int> difficulty,
  Value<bool> reviewable,
});
typedef $$SentencesTableUpdateCompanionBuilder = SentencesCompanion Function({
  Value<int> id,
  Value<String> contentKey,
  Value<int> chapterId,
  Value<String> sourceId,
  Value<int> sortIndex,
  Value<String> th,
  Value<String> cz,
  Value<String> sk,
  Value<String> en,
  Value<String> czph,
  Value<String> skph,
  Value<String?> segmentsJson,
  Value<String?> tagsJson,
  Value<int> difficulty,
  Value<bool> reviewable,
});

final class $$SentencesTableReferences
    extends BaseReferences<_$AppDatabase, $SentencesTable, Sentence> {
  $$SentencesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias(
          $_aliasNameGenerator(db.sentences.chapterId, db.chapters.id));

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<int>('chapter_id')!;

    final manager = $$ChaptersTableTableManager($_db, $_db.chapters)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SentenceProgressTable, List<SentenceProgressData>>
      _sentenceProgressRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.sentenceProgress,
              aliasName: $_aliasNameGenerator(
                  db.sentences.id, db.sentenceProgress.sentenceId));

  $$SentenceProgressTableProcessedTableManager get sentenceProgressRefs {
    final manager =
        $$SentenceProgressTableTableManager($_db, $_db.sentenceProgress)
            .filter((f) => f.sentenceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_sentenceProgressRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SentencesTableFilterComposer
    extends Composer<_$AppDatabase, $SentencesTable> {
  $$SentencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentKey => $composableBuilder(
      column: $table.contentKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortIndex => $composableBuilder(
      column: $table.sortIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get th => $composableBuilder(
      column: $table.th, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cz => $composableBuilder(
      column: $table.cz, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sk => $composableBuilder(
      column: $table.sk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get en => $composableBuilder(
      column: $table.en, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get czph => $composableBuilder(
      column: $table.czph, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get skph => $composableBuilder(
      column: $table.skph, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get segmentsJson => $composableBuilder(
      column: $table.segmentsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagsJson => $composableBuilder(
      column: $table.tagsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get reviewable => $composableBuilder(
      column: $table.reviewable, builder: (column) => ColumnFilters(column));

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

  Expression<bool> sentenceProgressRefs(
      Expression<bool> Function($$SentenceProgressTableFilterComposer f) f) {
    final $$SentenceProgressTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sentenceProgress,
        getReferencedColumn: (t) => t.sentenceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SentenceProgressTableFilterComposer(
              $db: $db,
              $table: $db.sentenceProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SentencesTableOrderingComposer
    extends Composer<_$AppDatabase, $SentencesTable> {
  $$SentencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentKey => $composableBuilder(
      column: $table.contentKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortIndex => $composableBuilder(
      column: $table.sortIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get th => $composableBuilder(
      column: $table.th, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cz => $composableBuilder(
      column: $table.cz, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sk => $composableBuilder(
      column: $table.sk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get en => $composableBuilder(
      column: $table.en, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get czph => $composableBuilder(
      column: $table.czph, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get skph => $composableBuilder(
      column: $table.skph, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get segmentsJson => $composableBuilder(
      column: $table.segmentsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagsJson => $composableBuilder(
      column: $table.tagsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get reviewable => $composableBuilder(
      column: $table.reviewable, builder: (column) => ColumnOrderings(column));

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

class $$SentencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SentencesTable> {
  $$SentencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contentKey => $composableBuilder(
      column: $table.contentKey, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<String> get th =>
      $composableBuilder(column: $table.th, builder: (column) => column);

  GeneratedColumn<String> get cz =>
      $composableBuilder(column: $table.cz, builder: (column) => column);

  GeneratedColumn<String> get sk =>
      $composableBuilder(column: $table.sk, builder: (column) => column);

  GeneratedColumn<String> get en =>
      $composableBuilder(column: $table.en, builder: (column) => column);

  GeneratedColumn<String> get czph =>
      $composableBuilder(column: $table.czph, builder: (column) => column);

  GeneratedColumn<String> get skph =>
      $composableBuilder(column: $table.skph, builder: (column) => column);

  GeneratedColumn<String> get segmentsJson => $composableBuilder(
      column: $table.segmentsJson, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<bool> get reviewable => $composableBuilder(
      column: $table.reviewable, builder: (column) => column);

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

  Expression<T> sentenceProgressRefs<T extends Object>(
      Expression<T> Function($$SentenceProgressTableAnnotationComposer a) f) {
    final $$SentenceProgressTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sentenceProgress,
        getReferencedColumn: (t) => t.sentenceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SentenceProgressTableAnnotationComposer(
              $db: $db,
              $table: $db.sentenceProgress,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SentencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SentencesTable,
    Sentence,
    $$SentencesTableFilterComposer,
    $$SentencesTableOrderingComposer,
    $$SentencesTableAnnotationComposer,
    $$SentencesTableCreateCompanionBuilder,
    $$SentencesTableUpdateCompanionBuilder,
    (Sentence, $$SentencesTableReferences),
    Sentence,
    PrefetchHooks Function({bool chapterId, bool sentenceProgressRefs})> {
  $$SentencesTableTableManager(_$AppDatabase db, $SentencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SentencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SentencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SentencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> contentKey = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> sourceId = const Value.absent(),
            Value<int> sortIndex = const Value.absent(),
            Value<String> th = const Value.absent(),
            Value<String> cz = const Value.absent(),
            Value<String> sk = const Value.absent(),
            Value<String> en = const Value.absent(),
            Value<String> czph = const Value.absent(),
            Value<String> skph = const Value.absent(),
            Value<String?> segmentsJson = const Value.absent(),
            Value<String?> tagsJson = const Value.absent(),
            Value<int> difficulty = const Value.absent(),
            Value<bool> reviewable = const Value.absent(),
          }) =>
              SentencesCompanion(
            id: id,
            contentKey: contentKey,
            chapterId: chapterId,
            sourceId: sourceId,
            sortIndex: sortIndex,
            th: th,
            cz: cz,
            sk: sk,
            en: en,
            czph: czph,
            skph: skph,
            segmentsJson: segmentsJson,
            tagsJson: tagsJson,
            difficulty: difficulty,
            reviewable: reviewable,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String contentKey,
            required int chapterId,
            required String sourceId,
            Value<int> sortIndex = const Value.absent(),
            required String th,
            required String cz,
            required String sk,
            Value<String> en = const Value.absent(),
            Value<String> czph = const Value.absent(),
            Value<String> skph = const Value.absent(),
            Value<String?> segmentsJson = const Value.absent(),
            Value<String?> tagsJson = const Value.absent(),
            Value<int> difficulty = const Value.absent(),
            Value<bool> reviewable = const Value.absent(),
          }) =>
              SentencesCompanion.insert(
            id: id,
            contentKey: contentKey,
            chapterId: chapterId,
            sourceId: sourceId,
            sortIndex: sortIndex,
            th: th,
            cz: cz,
            sk: sk,
            en: en,
            czph: czph,
            skph: skph,
            segmentsJson: segmentsJson,
            tagsJson: tagsJson,
            difficulty: difficulty,
            reviewable: reviewable,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SentencesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {chapterId = false, sentenceProgressRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sentenceProgressRefs) db.sentenceProgress
              ],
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
                    referencedTable:
                        $$SentencesTableReferences._chapterIdTable(db),
                    referencedColumn:
                        $$SentencesTableReferences._chapterIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sentenceProgressRefs)
                    await $_getPrefetchedData<Sentence, $SentencesTable,
                            SentenceProgressData>(
                        currentTable: table,
                        referencedTable: $$SentencesTableReferences
                            ._sentenceProgressRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SentencesTableReferences(db, table, p0)
                                .sentenceProgressRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.sentenceId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SentencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SentencesTable,
    Sentence,
    $$SentencesTableFilterComposer,
    $$SentencesTableOrderingComposer,
    $$SentencesTableAnnotationComposer,
    $$SentencesTableCreateCompanionBuilder,
    $$SentencesTableUpdateCompanionBuilder,
    (Sentence, $$SentencesTableReferences),
    Sentence,
    PrefetchHooks Function({bool chapterId, bool sentenceProgressRefs})>;
typedef $$SentenceProgressTableCreateCompanionBuilder
    = SentenceProgressCompanion Function({
  Value<int> sentenceId,
  Value<double> easeFactor,
  Value<int> interval,
  Value<int> repetitions,
  required DateTime nextReviewDate,
  Value<int?> lastRating,
  Value<DateTime?> lastReviewedAt,
  Value<int> lapseCount,
  Value<bool> isHidden,
});
typedef $$SentenceProgressTableUpdateCompanionBuilder
    = SentenceProgressCompanion Function({
  Value<int> sentenceId,
  Value<double> easeFactor,
  Value<int> interval,
  Value<int> repetitions,
  Value<DateTime> nextReviewDate,
  Value<int?> lastRating,
  Value<DateTime?> lastReviewedAt,
  Value<int> lapseCount,
  Value<bool> isHidden,
});

final class $$SentenceProgressTableReferences extends BaseReferences<
    _$AppDatabase, $SentenceProgressTable, SentenceProgressData> {
  $$SentenceProgressTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $SentencesTable _sentenceIdTable(_$AppDatabase db) =>
      db.sentences.createAlias($_aliasNameGenerator(
          db.sentenceProgress.sentenceId, db.sentences.id));

  $$SentencesTableProcessedTableManager get sentenceId {
    final $_column = $_itemColumn<int>('sentence_id')!;

    final manager = $$SentencesTableTableManager($_db, $_db.sentences)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sentenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SentenceProgressTableFilterComposer
    extends Composer<_$AppDatabase, $SentenceProgressTable> {
  $$SentenceProgressTableFilterComposer({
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

  ColumnFilters<int> get lastRating => $composableBuilder(
      column: $table.lastRating, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isHidden => $composableBuilder(
      column: $table.isHidden, builder: (column) => ColumnFilters(column));

  $$SentencesTableFilterComposer get sentenceId {
    final $$SentencesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sentenceId,
        referencedTable: $db.sentences,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SentencesTableFilterComposer(
              $db: $db,
              $table: $db.sentences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SentenceProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $SentenceProgressTable> {
  $$SentenceProgressTableOrderingComposer({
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

  ColumnOrderings<int> get lastRating => $composableBuilder(
      column: $table.lastRating, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isHidden => $composableBuilder(
      column: $table.isHidden, builder: (column) => ColumnOrderings(column));

  $$SentencesTableOrderingComposer get sentenceId {
    final $$SentencesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sentenceId,
        referencedTable: $db.sentences,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SentencesTableOrderingComposer(
              $db: $db,
              $table: $db.sentences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SentenceProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $SentenceProgressTable> {
  $$SentenceProgressTableAnnotationComposer({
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

  GeneratedColumn<int> get lastRating => $composableBuilder(
      column: $table.lastRating, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt, builder: (column) => column);

  GeneratedColumn<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  $$SentencesTableAnnotationComposer get sentenceId {
    final $$SentencesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sentenceId,
        referencedTable: $db.sentences,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SentencesTableAnnotationComposer(
              $db: $db,
              $table: $db.sentences,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SentenceProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SentenceProgressTable,
    SentenceProgressData,
    $$SentenceProgressTableFilterComposer,
    $$SentenceProgressTableOrderingComposer,
    $$SentenceProgressTableAnnotationComposer,
    $$SentenceProgressTableCreateCompanionBuilder,
    $$SentenceProgressTableUpdateCompanionBuilder,
    (SentenceProgressData, $$SentenceProgressTableReferences),
    SentenceProgressData,
    PrefetchHooks Function({bool sentenceId})> {
  $$SentenceProgressTableTableManager(
      _$AppDatabase db, $SentenceProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SentenceProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SentenceProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SentenceProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> sentenceId = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> interval = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            Value<DateTime> nextReviewDate = const Value.absent(),
            Value<int?> lastRating = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
            Value<int> lapseCount = const Value.absent(),
            Value<bool> isHidden = const Value.absent(),
          }) =>
              SentenceProgressCompanion(
            sentenceId: sentenceId,
            easeFactor: easeFactor,
            interval: interval,
            repetitions: repetitions,
            nextReviewDate: nextReviewDate,
            lastRating: lastRating,
            lastReviewedAt: lastReviewedAt,
            lapseCount: lapseCount,
            isHidden: isHidden,
          ),
          createCompanionCallback: ({
            Value<int> sentenceId = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> interval = const Value.absent(),
            Value<int> repetitions = const Value.absent(),
            required DateTime nextReviewDate,
            Value<int?> lastRating = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
            Value<int> lapseCount = const Value.absent(),
            Value<bool> isHidden = const Value.absent(),
          }) =>
              SentenceProgressCompanion.insert(
            sentenceId: sentenceId,
            easeFactor: easeFactor,
            interval: interval,
            repetitions: repetitions,
            nextReviewDate: nextReviewDate,
            lastRating: lastRating,
            lastReviewedAt: lastReviewedAt,
            lapseCount: lapseCount,
            isHidden: isHidden,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SentenceProgressTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({sentenceId = false}) {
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
                if (sentenceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sentenceId,
                    referencedTable:
                        $$SentenceProgressTableReferences._sentenceIdTable(db),
                    referencedColumn: $$SentenceProgressTableReferences
                        ._sentenceIdTable(db)
                        .id,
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

typedef $$SentenceProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SentenceProgressTable,
    SentenceProgressData,
    $$SentenceProgressTableFilterComposer,
    $$SentenceProgressTableOrderingComposer,
    $$SentenceProgressTableAnnotationComposer,
    $$SentenceProgressTableCreateCompanionBuilder,
    $$SentenceProgressTableUpdateCompanionBuilder,
    (SentenceProgressData, $$SentenceProgressTableReferences),
    SentenceProgressData,
    PrefetchHooks Function({bool sentenceId})>;
typedef $$StoryProgressTableCreateCompanionBuilder = StoryProgressCompanion
    Function({
  required int chapterId,
  required int nodeIndex,
  Value<String> status,
  Value<String?> sceneId,
  Value<int> dialogueTurnIndex,
  Value<String?> storyFlagsJson,
  Value<DateTime?> startedAt,
  Value<DateTime?> completedAt,
  Value<int> attemptCount,
  Value<int> xpAwarded,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$StoryProgressTableUpdateCompanionBuilder = StoryProgressCompanion
    Function({
  Value<int> chapterId,
  Value<int> nodeIndex,
  Value<String> status,
  Value<String?> sceneId,
  Value<int> dialogueTurnIndex,
  Value<String?> storyFlagsJson,
  Value<DateTime?> startedAt,
  Value<DateTime?> completedAt,
  Value<int> attemptCount,
  Value<int> xpAwarded,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$StoryProgressTableReferences extends BaseReferences<_$AppDatabase,
    $StoryProgressTable, StoryProgressData> {
  $$StoryProgressTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias(
          $_aliasNameGenerator(db.storyProgress.chapterId, db.chapters.id));

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<int>('chapter_id')!;

    final manager = $$ChaptersTableTableManager($_db, $_db.chapters)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoryProgressTableFilterComposer
    extends Composer<_$AppDatabase, $StoryProgressTable> {
  $$StoryProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get nodeIndex => $composableBuilder(
      column: $table.nodeIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sceneId => $composableBuilder(
      column: $table.sceneId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dialogueTurnIndex => $composableBuilder(
      column: $table.dialogueTurnIndex,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storyFlagsJson => $composableBuilder(
      column: $table.storyFlagsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get xpAwarded => $composableBuilder(
      column: $table.xpAwarded, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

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
}

class $$StoryProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryProgressTable> {
  $$StoryProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get nodeIndex => $composableBuilder(
      column: $table.nodeIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sceneId => $composableBuilder(
      column: $table.sceneId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dialogueTurnIndex => $composableBuilder(
      column: $table.dialogueTurnIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storyFlagsJson => $composableBuilder(
      column: $table.storyFlagsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get xpAwarded => $composableBuilder(
      column: $table.xpAwarded, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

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

class $$StoryProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryProgressTable> {
  $$StoryProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get nodeIndex =>
      $composableBuilder(column: $table.nodeIndex, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get sceneId =>
      $composableBuilder(column: $table.sceneId, builder: (column) => column);

  GeneratedColumn<int> get dialogueTurnIndex => $composableBuilder(
      column: $table.dialogueTurnIndex, builder: (column) => column);

  GeneratedColumn<String> get storyFlagsJson => $composableBuilder(
      column: $table.storyFlagsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => column);

  GeneratedColumn<int> get xpAwarded =>
      $composableBuilder(column: $table.xpAwarded, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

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
}

class $$StoryProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoryProgressTable,
    StoryProgressData,
    $$StoryProgressTableFilterComposer,
    $$StoryProgressTableOrderingComposer,
    $$StoryProgressTableAnnotationComposer,
    $$StoryProgressTableCreateCompanionBuilder,
    $$StoryProgressTableUpdateCompanionBuilder,
    (StoryProgressData, $$StoryProgressTableReferences),
    StoryProgressData,
    PrefetchHooks Function({bool chapterId})> {
  $$StoryProgressTableTableManager(_$AppDatabase db, $StoryProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> chapterId = const Value.absent(),
            Value<int> nodeIndex = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> sceneId = const Value.absent(),
            Value<int> dialogueTurnIndex = const Value.absent(),
            Value<String?> storyFlagsJson = const Value.absent(),
            Value<DateTime?> startedAt = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<int> attemptCount = const Value.absent(),
            Value<int> xpAwarded = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoryProgressCompanion(
            chapterId: chapterId,
            nodeIndex: nodeIndex,
            status: status,
            sceneId: sceneId,
            dialogueTurnIndex: dialogueTurnIndex,
            storyFlagsJson: storyFlagsJson,
            startedAt: startedAt,
            completedAt: completedAt,
            attemptCount: attemptCount,
            xpAwarded: xpAwarded,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int chapterId,
            required int nodeIndex,
            Value<String> status = const Value.absent(),
            Value<String?> sceneId = const Value.absent(),
            Value<int> dialogueTurnIndex = const Value.absent(),
            Value<String?> storyFlagsJson = const Value.absent(),
            Value<DateTime?> startedAt = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<int> attemptCount = const Value.absent(),
            Value<int> xpAwarded = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              StoryProgressCompanion.insert(
            chapterId: chapterId,
            nodeIndex: nodeIndex,
            status: status,
            sceneId: sceneId,
            dialogueTurnIndex: dialogueTurnIndex,
            storyFlagsJson: storyFlagsJson,
            startedAt: startedAt,
            completedAt: completedAt,
            attemptCount: attemptCount,
            xpAwarded: xpAwarded,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StoryProgressTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({chapterId = false}) {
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
                if (chapterId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.chapterId,
                    referencedTable:
                        $$StoryProgressTableReferences._chapterIdTable(db),
                    referencedColumn:
                        $$StoryProgressTableReferences._chapterIdTable(db).id,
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

typedef $$StoryProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoryProgressTable,
    StoryProgressData,
    $$StoryProgressTableFilterComposer,
    $$StoryProgressTableOrderingComposer,
    $$StoryProgressTableAnnotationComposer,
    $$StoryProgressTableCreateCompanionBuilder,
    $$StoryProgressTableUpdateCompanionBuilder,
    (StoryProgressData, $$StoryProgressTableReferences),
    StoryProgressData,
    PrefetchHooks Function({bool chapterId})>;
typedef $$NpcAffinityTableCreateCompanionBuilder = NpcAffinityCompanion
    Function({
  required String npcId,
  Value<int> score,
  Value<String> relationshipStage,
  Value<DateTime?> lastInteractionAt,
  Value<String?> unlockedMemoriesJson,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$NpcAffinityTableUpdateCompanionBuilder = NpcAffinityCompanion
    Function({
  Value<String> npcId,
  Value<int> score,
  Value<String> relationshipStage,
  Value<DateTime?> lastInteractionAt,
  Value<String?> unlockedMemoriesJson,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$NpcAffinityTableFilterComposer
    extends Composer<_$AppDatabase, $NpcAffinityTable> {
  $$NpcAffinityTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get npcId => $composableBuilder(
      column: $table.npcId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get relationshipStage => $composableBuilder(
      column: $table.relationshipStage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastInteractionAt => $composableBuilder(
      column: $table.lastInteractionAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unlockedMemoriesJson => $composableBuilder(
      column: $table.unlockedMemoriesJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$NpcAffinityTableOrderingComposer
    extends Composer<_$AppDatabase, $NpcAffinityTable> {
  $$NpcAffinityTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get npcId => $composableBuilder(
      column: $table.npcId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get relationshipStage => $composableBuilder(
      column: $table.relationshipStage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastInteractionAt => $composableBuilder(
      column: $table.lastInteractionAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unlockedMemoriesJson => $composableBuilder(
      column: $table.unlockedMemoriesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$NpcAffinityTableAnnotationComposer
    extends Composer<_$AppDatabase, $NpcAffinityTable> {
  $$NpcAffinityTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get npcId =>
      $composableBuilder(column: $table.npcId, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<String> get relationshipStage => $composableBuilder(
      column: $table.relationshipStage, builder: (column) => column);

  GeneratedColumn<DateTime> get lastInteractionAt => $composableBuilder(
      column: $table.lastInteractionAt, builder: (column) => column);

  GeneratedColumn<String> get unlockedMemoriesJson => $composableBuilder(
      column: $table.unlockedMemoriesJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NpcAffinityTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NpcAffinityTable,
    NpcAffinityData,
    $$NpcAffinityTableFilterComposer,
    $$NpcAffinityTableOrderingComposer,
    $$NpcAffinityTableAnnotationComposer,
    $$NpcAffinityTableCreateCompanionBuilder,
    $$NpcAffinityTableUpdateCompanionBuilder,
    (
      NpcAffinityData,
      BaseReferences<_$AppDatabase, $NpcAffinityTable, NpcAffinityData>
    ),
    NpcAffinityData,
    PrefetchHooks Function()> {
  $$NpcAffinityTableTableManager(_$AppDatabase db, $NpcAffinityTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NpcAffinityTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NpcAffinityTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NpcAffinityTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> npcId = const Value.absent(),
            Value<int> score = const Value.absent(),
            Value<String> relationshipStage = const Value.absent(),
            Value<DateTime?> lastInteractionAt = const Value.absent(),
            Value<String?> unlockedMemoriesJson = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NpcAffinityCompanion(
            npcId: npcId,
            score: score,
            relationshipStage: relationshipStage,
            lastInteractionAt: lastInteractionAt,
            unlockedMemoriesJson: unlockedMemoriesJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String npcId,
            Value<int> score = const Value.absent(),
            Value<String> relationshipStage = const Value.absent(),
            Value<DateTime?> lastInteractionAt = const Value.absent(),
            Value<String?> unlockedMemoriesJson = const Value.absent(),
            required DateTime updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              NpcAffinityCompanion.insert(
            npcId: npcId,
            score: score,
            relationshipStage: relationshipStage,
            lastInteractionAt: lastInteractionAt,
            unlockedMemoriesJson: unlockedMemoriesJson,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NpcAffinityTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NpcAffinityTable,
    NpcAffinityData,
    $$NpcAffinityTableFilterComposer,
    $$NpcAffinityTableOrderingComposer,
    $$NpcAffinityTableAnnotationComposer,
    $$NpcAffinityTableCreateCompanionBuilder,
    $$NpcAffinityTableUpdateCompanionBuilder,
    (
      NpcAffinityData,
      BaseReferences<_$AppDatabase, $NpcAffinityTable, NpcAffinityData>
    ),
    NpcAffinityData,
    PrefetchHooks Function()>;
typedef $$StoryJournalEntriesTableCreateCompanionBuilder
    = StoryJournalEntriesCompanion Function({
  required String artifactId,
  required int chapterId,
  required String actId,
  required DateTime unlockedAt,
  Value<DateTime?> viewedAt,
  Value<String?> metadataJson,
  Value<int> rowid,
});
typedef $$StoryJournalEntriesTableUpdateCompanionBuilder
    = StoryJournalEntriesCompanion Function({
  Value<String> artifactId,
  Value<int> chapterId,
  Value<String> actId,
  Value<DateTime> unlockedAt,
  Value<DateTime?> viewedAt,
  Value<String?> metadataJson,
  Value<int> rowid,
});

final class $$StoryJournalEntriesTableReferences extends BaseReferences<
    _$AppDatabase, $StoryJournalEntriesTable, StoryJournalEntry> {
  $$StoryJournalEntriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias($_aliasNameGenerator(
          db.storyJournalEntries.chapterId, db.chapters.id));

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<int>('chapter_id')!;

    final manager = $$ChaptersTableTableManager($_db, $_db.chapters)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoryJournalEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $StoryJournalEntriesTable> {
  $$StoryJournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get artifactId => $composableBuilder(
      column: $table.artifactId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actId => $composableBuilder(
      column: $table.actId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get viewedAt => $composableBuilder(
      column: $table.viewedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson, builder: (column) => ColumnFilters(column));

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
}

class $$StoryJournalEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryJournalEntriesTable> {
  $$StoryJournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get artifactId => $composableBuilder(
      column: $table.artifactId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actId => $composableBuilder(
      column: $table.actId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get viewedAt => $composableBuilder(
      column: $table.viewedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson,
      builder: (column) => ColumnOrderings(column));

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

class $$StoryJournalEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryJournalEntriesTable> {
  $$StoryJournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get artifactId => $composableBuilder(
      column: $table.artifactId, builder: (column) => column);

  GeneratedColumn<String> get actId =>
      $composableBuilder(column: $table.actId, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
      column: $table.unlockedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get viewedAt =>
      $composableBuilder(column: $table.viewedAt, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson, builder: (column) => column);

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
}

class $$StoryJournalEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoryJournalEntriesTable,
    StoryJournalEntry,
    $$StoryJournalEntriesTableFilterComposer,
    $$StoryJournalEntriesTableOrderingComposer,
    $$StoryJournalEntriesTableAnnotationComposer,
    $$StoryJournalEntriesTableCreateCompanionBuilder,
    $$StoryJournalEntriesTableUpdateCompanionBuilder,
    (StoryJournalEntry, $$StoryJournalEntriesTableReferences),
    StoryJournalEntry,
    PrefetchHooks Function({bool chapterId})> {
  $$StoryJournalEntriesTableTableManager(
      _$AppDatabase db, $StoryJournalEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryJournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryJournalEntriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoryJournalEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> artifactId = const Value.absent(),
            Value<int> chapterId = const Value.absent(),
            Value<String> actId = const Value.absent(),
            Value<DateTime> unlockedAt = const Value.absent(),
            Value<DateTime?> viewedAt = const Value.absent(),
            Value<String?> metadataJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoryJournalEntriesCompanion(
            artifactId: artifactId,
            chapterId: chapterId,
            actId: actId,
            unlockedAt: unlockedAt,
            viewedAt: viewedAt,
            metadataJson: metadataJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String artifactId,
            required int chapterId,
            required String actId,
            required DateTime unlockedAt,
            Value<DateTime?> viewedAt = const Value.absent(),
            Value<String?> metadataJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoryJournalEntriesCompanion.insert(
            artifactId: artifactId,
            chapterId: chapterId,
            actId: actId,
            unlockedAt: unlockedAt,
            viewedAt: viewedAt,
            metadataJson: metadataJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StoryJournalEntriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({chapterId = false}) {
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
                if (chapterId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.chapterId,
                    referencedTable: $$StoryJournalEntriesTableReferences
                        ._chapterIdTable(db),
                    referencedColumn: $$StoryJournalEntriesTableReferences
                        ._chapterIdTable(db)
                        .id,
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

typedef $$StoryJournalEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoryJournalEntriesTable,
    StoryJournalEntry,
    $$StoryJournalEntriesTableFilterComposer,
    $$StoryJournalEntriesTableOrderingComposer,
    $$StoryJournalEntriesTableAnnotationComposer,
    $$StoryJournalEntriesTableCreateCompanionBuilder,
    $$StoryJournalEntriesTableUpdateCompanionBuilder,
    (StoryJournalEntry, $$StoryJournalEntriesTableReferences),
    StoryJournalEntry,
    PrefetchHooks Function({bool chapterId})>;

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
  $$SentencesTableTableManager get sentences =>
      $$SentencesTableTableManager(_db, _db.sentences);
  $$SentenceProgressTableTableManager get sentenceProgress =>
      $$SentenceProgressTableTableManager(_db, _db.sentenceProgress);
  $$StoryProgressTableTableManager get storyProgress =>
      $$StoryProgressTableTableManager(_db, _db.storyProgress);
  $$NpcAffinityTableTableManager get npcAffinity =>
      $$NpcAffinityTableTableManager(_db, _db.npcAffinity);
  $$StoryJournalEntriesTableTableManager get storyJournalEntries =>
      $$StoryJournalEntriesTableTableManager(_db, _db.storyJournalEntries);
}
