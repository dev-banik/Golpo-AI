// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $StoriesTable extends Stories with TableInfo<$StoriesTable, Story> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bn'),
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _toneMeta = const VerificationMeta('tone');
  @override
  late final GeneratedColumn<String> tone = GeneratedColumn<String>(
    'tone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audienceMeta = const VerificationMeta(
    'audience',
  );
  @override
  late final GeneratedColumn<String> audience = GeneratedColumn<String>(
    'audience',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _memoryJsonMeta = const VerificationMeta(
    'memoryJson',
  );
  @override
  late final GeneratedColumn<String> memoryJson = GeneratedColumn<String>(
    'memory_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    language,
    genre,
    tone,
    audience,
    memoryJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Story> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('tone')) {
      context.handle(
        _toneMeta,
        tone.isAcceptableOrUnknown(data['tone']!, _toneMeta),
      );
    }
    if (data.containsKey('audience')) {
      context.handle(
        _audienceMeta,
        audience.isAcceptableOrUnknown(data['audience']!, _audienceMeta),
      );
    }
    if (data.containsKey('memory_json')) {
      context.handle(
        _memoryJsonMeta,
        memoryJson.isAcceptableOrUnknown(data['memory_json']!, _memoryJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Story map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Story(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      )!,
      tone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tone'],
      )!,
      audience: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audience'],
      )!,
      memoryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memory_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StoriesTable createAlias(String alias) {
    return $StoriesTable(attachedDatabase, alias);
  }
}

class Story extends DataClass implements Insertable<Story> {
  final String id;
  final String title;
  final String language;
  final String genre;
  final String tone;
  final String audience;

  /// JSON-encoded StoryMemory (characters, setting, events, unresolved, styles).
  final String memoryJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Story({
    required this.id,
    required this.title,
    required this.language,
    required this.genre,
    required this.tone,
    required this.audience,
    required this.memoryJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['language'] = Variable<String>(language);
    map['genre'] = Variable<String>(genre);
    map['tone'] = Variable<String>(tone);
    map['audience'] = Variable<String>(audience);
    map['memory_json'] = Variable<String>(memoryJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StoriesCompanion toCompanion(bool nullToAbsent) {
    return StoriesCompanion(
      id: Value(id),
      title: Value(title),
      language: Value(language),
      genre: Value(genre),
      tone: Value(tone),
      audience: Value(audience),
      memoryJson: Value(memoryJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Story.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Story(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      language: serializer.fromJson<String>(json['language']),
      genre: serializer.fromJson<String>(json['genre']),
      tone: serializer.fromJson<String>(json['tone']),
      audience: serializer.fromJson<String>(json['audience']),
      memoryJson: serializer.fromJson<String>(json['memoryJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'language': serializer.toJson<String>(language),
      'genre': serializer.toJson<String>(genre),
      'tone': serializer.toJson<String>(tone),
      'audience': serializer.toJson<String>(audience),
      'memoryJson': serializer.toJson<String>(memoryJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Story copyWith({
    String? id,
    String? title,
    String? language,
    String? genre,
    String? tone,
    String? audience,
    String? memoryJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Story(
    id: id ?? this.id,
    title: title ?? this.title,
    language: language ?? this.language,
    genre: genre ?? this.genre,
    tone: tone ?? this.tone,
    audience: audience ?? this.audience,
    memoryJson: memoryJson ?? this.memoryJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Story copyWithCompanion(StoriesCompanion data) {
    return Story(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      language: data.language.present ? data.language.value : this.language,
      genre: data.genre.present ? data.genre.value : this.genre,
      tone: data.tone.present ? data.tone.value : this.tone,
      audience: data.audience.present ? data.audience.value : this.audience,
      memoryJson: data.memoryJson.present
          ? data.memoryJson.value
          : this.memoryJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Story(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('genre: $genre, ')
          ..write('tone: $tone, ')
          ..write('audience: $audience, ')
          ..write('memoryJson: $memoryJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    language,
    genre,
    tone,
    audience,
    memoryJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Story &&
          other.id == this.id &&
          other.title == this.title &&
          other.language == this.language &&
          other.genre == this.genre &&
          other.tone == this.tone &&
          other.audience == this.audience &&
          other.memoryJson == this.memoryJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StoriesCompanion extends UpdateCompanion<Story> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> language;
  final Value<String> genre;
  final Value<String> tone;
  final Value<String> audience;
  final Value<String> memoryJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const StoriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.language = const Value.absent(),
    this.genre = const Value.absent(),
    this.tone = const Value.absent(),
    this.audience = const Value.absent(),
    this.memoryJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoriesCompanion.insert({
    required String id,
    required String title,
    this.language = const Value.absent(),
    this.genre = const Value.absent(),
    this.tone = const Value.absent(),
    this.audience = const Value.absent(),
    this.memoryJson = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Story> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? language,
    Expression<String>? genre,
    Expression<String>? tone,
    Expression<String>? audience,
    Expression<String>? memoryJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (language != null) 'language': language,
      if (genre != null) 'genre': genre,
      if (tone != null) 'tone': tone,
      if (audience != null) 'audience': audience,
      if (memoryJson != null) 'memory_json': memoryJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? language,
    Value<String>? genre,
    Value<String>? tone,
    Value<String>? audience,
    Value<String>? memoryJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return StoriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      language: language ?? this.language,
      genre: genre ?? this.genre,
      tone: tone ?? this.tone,
      audience: audience ?? this.audience,
      memoryJson: memoryJson ?? this.memoryJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (tone.present) {
      map['tone'] = Variable<String>(tone.value);
    }
    if (audience.present) {
      map['audience'] = Variable<String>(audience.value);
    }
    if (memoryJson.present) {
      map['memory_json'] = Variable<String>(memoryJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('StoriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('genre: $genre, ')
          ..write('tone: $tone, ')
          ..write('audience: $audience, ')
          ..write('memoryJson: $memoryJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodesTable extends Episodes with TableInfo<$EpisodesTable, Episode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stories (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _userIdeaMeta = const VerificationMeta(
    'userIdea',
  );
  @override
  late final GeneratedColumn<String> userIdea = GeneratedColumn<String>(
    'user_idea',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storyId,
    number,
    title,
    summary,
    userIdea,
    status,
    projectId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Episode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storyIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('user_idea')) {
      context.handle(
        _userIdeaMeta,
        userIdea.isAcceptableOrUnknown(data['user_idea']!, _userIdeaMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Episode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Episode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      userIdea: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_idea'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EpisodesTable createAlias(String alias) {
    return $EpisodesTable(attachedDatabase, alias);
  }
}

class Episode extends DataClass implements Insertable<Episode> {
  final String id;
  final String storyId;
  final int number;
  final String title;

  /// Short summary of what happened (feeds the next episode's context).
  final String summary;
  final String userIdea;

  /// 'draft' | 'approved'. Approved episodes are immutable.
  final String status;

  /// The video project produced from this episode.
  final String? projectId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Episode({
    required this.id,
    required this.storyId,
    required this.number,
    required this.title,
    required this.summary,
    required this.userIdea,
    required this.status,
    this.projectId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['story_id'] = Variable<String>(storyId);
    map['number'] = Variable<int>(number);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['user_idea'] = Variable<String>(userIdea);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EpisodesCompanion toCompanion(bool nullToAbsent) {
    return EpisodesCompanion(
      id: Value(id),
      storyId: Value(storyId),
      number: Value(number),
      title: Value(title),
      summary: Value(summary),
      userIdea: Value(userIdea),
      status: Value(status),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Episode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Episode(
      id: serializer.fromJson<String>(json['id']),
      storyId: serializer.fromJson<String>(json['storyId']),
      number: serializer.fromJson<int>(json['number']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      userIdea: serializer.fromJson<String>(json['userIdea']),
      status: serializer.fromJson<String>(json['status']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storyId': serializer.toJson<String>(storyId),
      'number': serializer.toJson<int>(number),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'userIdea': serializer.toJson<String>(userIdea),
      'status': serializer.toJson<String>(status),
      'projectId': serializer.toJson<String?>(projectId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Episode copyWith({
    String? id,
    String? storyId,
    int? number,
    String? title,
    String? summary,
    String? userIdea,
    String? status,
    Value<String?> projectId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Episode(
    id: id ?? this.id,
    storyId: storyId ?? this.storyId,
    number: number ?? this.number,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    userIdea: userIdea ?? this.userIdea,
    status: status ?? this.status,
    projectId: projectId.present ? projectId.value : this.projectId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Episode copyWithCompanion(EpisodesCompanion data) {
    return Episode(
      id: data.id.present ? data.id.value : this.id,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      userIdea: data.userIdea.present ? data.userIdea.value : this.userIdea,
      status: data.status.present ? data.status.value : this.status,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Episode(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('userIdea: $userIdea, ')
          ..write('status: $status, ')
          ..write('projectId: $projectId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storyId,
    number,
    title,
    summary,
    userIdea,
    status,
    projectId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Episode &&
          other.id == this.id &&
          other.storyId == this.storyId &&
          other.number == this.number &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.userIdea == this.userIdea &&
          other.status == this.status &&
          other.projectId == this.projectId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EpisodesCompanion extends UpdateCompanion<Episode> {
  final Value<String> id;
  final Value<String> storyId;
  final Value<int> number;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> userIdea;
  final Value<String> status;
  final Value<String?> projectId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const EpisodesCompanion({
    this.id = const Value.absent(),
    this.storyId = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.userIdea = const Value.absent(),
    this.status = const Value.absent(),
    this.projectId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodesCompanion.insert({
    required String id,
    required String storyId,
    required int number,
    required String title,
    this.summary = const Value.absent(),
    this.userIdea = const Value.absent(),
    this.status = const Value.absent(),
    this.projectId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storyId = Value(storyId),
       number = Value(number),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Episode> custom({
    Expression<String>? id,
    Expression<String>? storyId,
    Expression<int>? number,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? userIdea,
    Expression<String>? status,
    Expression<String>? projectId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storyId != null) 'story_id': storyId,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (userIdea != null) 'user_idea': userIdea,
      if (status != null) 'status': status,
      if (projectId != null) 'project_id': projectId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodesCompanion copyWith({
    Value<String>? id,
    Value<String>? storyId,
    Value<int>? number,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? userIdea,
    Value<String>? status,
    Value<String?>? projectId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return EpisodesCompanion(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      number: number ?? this.number,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      userIdea: userIdea ?? this.userIdea,
      status: status ?? this.status,
      projectId: projectId ?? this.projectId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (userIdea.present) {
      map['user_idea'] = Variable<String>(userIdea.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('EpisodesCompanion(')
          ..write('id: $id, ')
          ..write('storyId: $storyId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('userIdea: $userIdea, ')
          ..write('status: $status, ')
          ..write('projectId: $projectId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, Project> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storyIdMeta = const VerificationMeta(
    'storyId',
  );
  @override
  late final GeneratedColumn<String> storyId = GeneratedColumn<String>(
    'story_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bn'),
  );
  static const VerificationMeta _userIdeaMeta = const VerificationMeta(
    'userIdea',
  );
  @override
  late final GeneratedColumn<String> userIdea = GeneratedColumn<String>(
    'user_idea',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _targetDurationSecMeta = const VerificationMeta(
    'targetDurationSec',
  );
  @override
  late final GeneratedColumn<int> targetDurationSec = GeneratedColumn<int>(
    'target_duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aspectMeta = const VerificationMeta('aspect');
  @override
  late final GeneratedColumn<String> aspect = GeneratedColumn<String>(
    'aspect',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('9:16'),
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<int> quality = GeneratedColumn<int>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(720),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _scriptJsonMeta = const VerificationMeta(
    'scriptJson',
  );
  @override
  late final GeneratedColumn<String> scriptJson = GeneratedColumn<String>(
    'script_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _renderJsonMeta = const VerificationMeta(
    'renderJson',
  );
  @override
  late final GeneratedColumn<String> renderJson = GeneratedColumn<String>(
    'render_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _videoKindMeta = const VerificationMeta(
    'videoKind',
  );
  @override
  late final GeneratedColumn<String> videoKind = GeneratedColumn<String>(
    'video_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finalVideoPathMeta = const VerificationMeta(
    'finalVideoPath',
  );
  @override
  late final GeneratedColumn<String> finalVideoPath = GeneratedColumn<String>(
    'final_video_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _srtPathMeta = const VerificationMeta(
    'srtPath',
  );
  @override
  late final GeneratedColumn<String> srtPath = GeneratedColumn<String>(
    'srt_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finalDurationSecMeta = const VerificationMeta(
    'finalDurationSec',
  );
  @override
  late final GeneratedColumn<double> finalDurationSec = GeneratedColumn<double>(
    'final_duration_sec',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    contentType,
    storyId,
    episodeId,
    language,
    userIdea,
    optionsJson,
    targetDurationSec,
    aspect,
    quality,
    status,
    scriptJson,
    renderJson,
    videoKind,
    finalVideoPath,
    thumbnailPath,
    srtPath,
    finalDurationSec,
    metadataJson,
    lastError,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Project> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('story_id')) {
      context.handle(
        _storyIdMeta,
        storyId.isAcceptableOrUnknown(data['story_id']!, _storyIdMeta),
      );
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('user_idea')) {
      context.handle(
        _userIdeaMeta,
        userIdea.isAcceptableOrUnknown(data['user_idea']!, _userIdeaMeta),
      );
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('target_duration_sec')) {
      context.handle(
        _targetDurationSecMeta,
        targetDurationSec.isAcceptableOrUnknown(
          data['target_duration_sec']!,
          _targetDurationSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetDurationSecMeta);
    }
    if (data.containsKey('aspect')) {
      context.handle(
        _aspectMeta,
        aspect.isAcceptableOrUnknown(data['aspect']!, _aspectMeta),
      );
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('script_json')) {
      context.handle(
        _scriptJsonMeta,
        scriptJson.isAcceptableOrUnknown(data['script_json']!, _scriptJsonMeta),
      );
    }
    if (data.containsKey('render_json')) {
      context.handle(
        _renderJsonMeta,
        renderJson.isAcceptableOrUnknown(data['render_json']!, _renderJsonMeta),
      );
    }
    if (data.containsKey('video_kind')) {
      context.handle(
        _videoKindMeta,
        videoKind.isAcceptableOrUnknown(data['video_kind']!, _videoKindMeta),
      );
    }
    if (data.containsKey('final_video_path')) {
      context.handle(
        _finalVideoPathMeta,
        finalVideoPath.isAcceptableOrUnknown(
          data['final_video_path']!,
          _finalVideoPathMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('srt_path')) {
      context.handle(
        _srtPathMeta,
        srtPath.isAcceptableOrUnknown(data['srt_path']!, _srtPathMeta),
      );
    }
    if (data.containsKey('final_duration_sec')) {
      context.handle(
        _finalDurationSecMeta,
        finalDurationSec.isAcceptableOrUnknown(
          data['final_duration_sec']!,
          _finalDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Project map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Project(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      )!,
      storyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}story_id'],
      ),
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      userIdea: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_idea'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      )!,
      targetDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_duration_sec'],
      )!,
      aspect: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aspect'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      scriptJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}script_json'],
      ),
      renderJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}render_json'],
      )!,
      videoKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_kind'],
      ),
      finalVideoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_video_path'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      srtPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}srt_path'],
      ),
      finalDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}final_duration_sec'],
      ),
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class Project extends DataClass implements Insertable<Project> {
  final String id;
  final String title;

  /// 'story' | 'episode' | 'reel' | 'video'
  final String contentType;
  final String? storyId;
  final String? episodeId;
  final String language;
  final String userIdea;

  /// JSON of the creation options (genre, tone, characters, setting, audience...).
  final String optionsJson;
  final int targetDurationSec;
  final String aspect;
  final int quality;

  /// 'draft' | 'scripted' | 'rendering' | 'completed' | 'published' | 'failed'
  final String status;

  /// JSON-encoded GeneratedScript (approved/edited version).
  final String? scriptJson;

  /// JSON of render settings (voice, music, subtitles, volumes, intro/outro).
  final String renderJson;

  /// 'image_animated' | 'text_card' | 'ai_motion' — what the final video really is.
  final String? videoKind;
  final String? finalVideoPath;
  final String? thumbnailPath;
  final String? srtPath;
  final double? finalDurationSec;

  /// JSON-encoded VideoMetadata.
  final String? metadataJson;
  final String? lastError;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Project({
    required this.id,
    required this.title,
    required this.contentType,
    this.storyId,
    this.episodeId,
    required this.language,
    required this.userIdea,
    required this.optionsJson,
    required this.targetDurationSec,
    required this.aspect,
    required this.quality,
    required this.status,
    this.scriptJson,
    required this.renderJson,
    this.videoKind,
    this.finalVideoPath,
    this.thumbnailPath,
    this.srtPath,
    this.finalDurationSec,
    this.metadataJson,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['content_type'] = Variable<String>(contentType);
    if (!nullToAbsent || storyId != null) {
      map['story_id'] = Variable<String>(storyId);
    }
    if (!nullToAbsent || episodeId != null) {
      map['episode_id'] = Variable<String>(episodeId);
    }
    map['language'] = Variable<String>(language);
    map['user_idea'] = Variable<String>(userIdea);
    map['options_json'] = Variable<String>(optionsJson);
    map['target_duration_sec'] = Variable<int>(targetDurationSec);
    map['aspect'] = Variable<String>(aspect);
    map['quality'] = Variable<int>(quality);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || scriptJson != null) {
      map['script_json'] = Variable<String>(scriptJson);
    }
    map['render_json'] = Variable<String>(renderJson);
    if (!nullToAbsent || videoKind != null) {
      map['video_kind'] = Variable<String>(videoKind);
    }
    if (!nullToAbsent || finalVideoPath != null) {
      map['final_video_path'] = Variable<String>(finalVideoPath);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    if (!nullToAbsent || srtPath != null) {
      map['srt_path'] = Variable<String>(srtPath);
    }
    if (!nullToAbsent || finalDurationSec != null) {
      map['final_duration_sec'] = Variable<double>(finalDurationSec);
    }
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      title: Value(title),
      contentType: Value(contentType),
      storyId: storyId == null && nullToAbsent
          ? const Value.absent()
          : Value(storyId),
      episodeId: episodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeId),
      language: Value(language),
      userIdea: Value(userIdea),
      optionsJson: Value(optionsJson),
      targetDurationSec: Value(targetDurationSec),
      aspect: Value(aspect),
      quality: Value(quality),
      status: Value(status),
      scriptJson: scriptJson == null && nullToAbsent
          ? const Value.absent()
          : Value(scriptJson),
      renderJson: Value(renderJson),
      videoKind: videoKind == null && nullToAbsent
          ? const Value.absent()
          : Value(videoKind),
      finalVideoPath: finalVideoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(finalVideoPath),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      srtPath: srtPath == null && nullToAbsent
          ? const Value.absent()
          : Value(srtPath),
      finalDurationSec: finalDurationSec == null && nullToAbsent
          ? const Value.absent()
          : Value(finalDurationSec),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Project.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Project(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      contentType: serializer.fromJson<String>(json['contentType']),
      storyId: serializer.fromJson<String?>(json['storyId']),
      episodeId: serializer.fromJson<String?>(json['episodeId']),
      language: serializer.fromJson<String>(json['language']),
      userIdea: serializer.fromJson<String>(json['userIdea']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      targetDurationSec: serializer.fromJson<int>(json['targetDurationSec']),
      aspect: serializer.fromJson<String>(json['aspect']),
      quality: serializer.fromJson<int>(json['quality']),
      status: serializer.fromJson<String>(json['status']),
      scriptJson: serializer.fromJson<String?>(json['scriptJson']),
      renderJson: serializer.fromJson<String>(json['renderJson']),
      videoKind: serializer.fromJson<String?>(json['videoKind']),
      finalVideoPath: serializer.fromJson<String?>(json['finalVideoPath']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      srtPath: serializer.fromJson<String?>(json['srtPath']),
      finalDurationSec: serializer.fromJson<double?>(json['finalDurationSec']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'contentType': serializer.toJson<String>(contentType),
      'storyId': serializer.toJson<String?>(storyId),
      'episodeId': serializer.toJson<String?>(episodeId),
      'language': serializer.toJson<String>(language),
      'userIdea': serializer.toJson<String>(userIdea),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'targetDurationSec': serializer.toJson<int>(targetDurationSec),
      'aspect': serializer.toJson<String>(aspect),
      'quality': serializer.toJson<int>(quality),
      'status': serializer.toJson<String>(status),
      'scriptJson': serializer.toJson<String?>(scriptJson),
      'renderJson': serializer.toJson<String>(renderJson),
      'videoKind': serializer.toJson<String?>(videoKind),
      'finalVideoPath': serializer.toJson<String?>(finalVideoPath),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'srtPath': serializer.toJson<String?>(srtPath),
      'finalDurationSec': serializer.toJson<double?>(finalDurationSec),
      'metadataJson': serializer.toJson<String?>(metadataJson),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Project copyWith({
    String? id,
    String? title,
    String? contentType,
    Value<String?> storyId = const Value.absent(),
    Value<String?> episodeId = const Value.absent(),
    String? language,
    String? userIdea,
    String? optionsJson,
    int? targetDurationSec,
    String? aspect,
    int? quality,
    String? status,
    Value<String?> scriptJson = const Value.absent(),
    String? renderJson,
    Value<String?> videoKind = const Value.absent(),
    Value<String?> finalVideoPath = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
    Value<String?> srtPath = const Value.absent(),
    Value<double?> finalDurationSec = const Value.absent(),
    Value<String?> metadataJson = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Project(
    id: id ?? this.id,
    title: title ?? this.title,
    contentType: contentType ?? this.contentType,
    storyId: storyId.present ? storyId.value : this.storyId,
    episodeId: episodeId.present ? episodeId.value : this.episodeId,
    language: language ?? this.language,
    userIdea: userIdea ?? this.userIdea,
    optionsJson: optionsJson ?? this.optionsJson,
    targetDurationSec: targetDurationSec ?? this.targetDurationSec,
    aspect: aspect ?? this.aspect,
    quality: quality ?? this.quality,
    status: status ?? this.status,
    scriptJson: scriptJson.present ? scriptJson.value : this.scriptJson,
    renderJson: renderJson ?? this.renderJson,
    videoKind: videoKind.present ? videoKind.value : this.videoKind,
    finalVideoPath: finalVideoPath.present
        ? finalVideoPath.value
        : this.finalVideoPath,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    srtPath: srtPath.present ? srtPath.value : this.srtPath,
    finalDurationSec: finalDurationSec.present
        ? finalDurationSec.value
        : this.finalDurationSec,
    metadataJson: metadataJson.present ? metadataJson.value : this.metadataJson,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Project copyWithCompanion(ProjectsCompanion data) {
    return Project(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      storyId: data.storyId.present ? data.storyId.value : this.storyId,
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      language: data.language.present ? data.language.value : this.language,
      userIdea: data.userIdea.present ? data.userIdea.value : this.userIdea,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      targetDurationSec: data.targetDurationSec.present
          ? data.targetDurationSec.value
          : this.targetDurationSec,
      aspect: data.aspect.present ? data.aspect.value : this.aspect,
      quality: data.quality.present ? data.quality.value : this.quality,
      status: data.status.present ? data.status.value : this.status,
      scriptJson: data.scriptJson.present
          ? data.scriptJson.value
          : this.scriptJson,
      renderJson: data.renderJson.present
          ? data.renderJson.value
          : this.renderJson,
      videoKind: data.videoKind.present ? data.videoKind.value : this.videoKind,
      finalVideoPath: data.finalVideoPath.present
          ? data.finalVideoPath.value
          : this.finalVideoPath,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      srtPath: data.srtPath.present ? data.srtPath.value : this.srtPath,
      finalDurationSec: data.finalDurationSec.present
          ? data.finalDurationSec.value
          : this.finalDurationSec,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Project(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('contentType: $contentType, ')
          ..write('storyId: $storyId, ')
          ..write('episodeId: $episodeId, ')
          ..write('language: $language, ')
          ..write('userIdea: $userIdea, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('targetDurationSec: $targetDurationSec, ')
          ..write('aspect: $aspect, ')
          ..write('quality: $quality, ')
          ..write('status: $status, ')
          ..write('scriptJson: $scriptJson, ')
          ..write('renderJson: $renderJson, ')
          ..write('videoKind: $videoKind, ')
          ..write('finalVideoPath: $finalVideoPath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('srtPath: $srtPath, ')
          ..write('finalDurationSec: $finalDurationSec, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    contentType,
    storyId,
    episodeId,
    language,
    userIdea,
    optionsJson,
    targetDurationSec,
    aspect,
    quality,
    status,
    scriptJson,
    renderJson,
    videoKind,
    finalVideoPath,
    thumbnailPath,
    srtPath,
    finalDurationSec,
    metadataJson,
    lastError,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Project &&
          other.id == this.id &&
          other.title == this.title &&
          other.contentType == this.contentType &&
          other.storyId == this.storyId &&
          other.episodeId == this.episodeId &&
          other.language == this.language &&
          other.userIdea == this.userIdea &&
          other.optionsJson == this.optionsJson &&
          other.targetDurationSec == this.targetDurationSec &&
          other.aspect == this.aspect &&
          other.quality == this.quality &&
          other.status == this.status &&
          other.scriptJson == this.scriptJson &&
          other.renderJson == this.renderJson &&
          other.videoKind == this.videoKind &&
          other.finalVideoPath == this.finalVideoPath &&
          other.thumbnailPath == this.thumbnailPath &&
          other.srtPath == this.srtPath &&
          other.finalDurationSec == this.finalDurationSec &&
          other.metadataJson == this.metadataJson &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProjectsCompanion extends UpdateCompanion<Project> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> contentType;
  final Value<String?> storyId;
  final Value<String?> episodeId;
  final Value<String> language;
  final Value<String> userIdea;
  final Value<String> optionsJson;
  final Value<int> targetDurationSec;
  final Value<String> aspect;
  final Value<int> quality;
  final Value<String> status;
  final Value<String?> scriptJson;
  final Value<String> renderJson;
  final Value<String?> videoKind;
  final Value<String?> finalVideoPath;
  final Value<String?> thumbnailPath;
  final Value<String?> srtPath;
  final Value<double?> finalDurationSec;
  final Value<String?> metadataJson;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.contentType = const Value.absent(),
    this.storyId = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.language = const Value.absent(),
    this.userIdea = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.targetDurationSec = const Value.absent(),
    this.aspect = const Value.absent(),
    this.quality = const Value.absent(),
    this.status = const Value.absent(),
    this.scriptJson = const Value.absent(),
    this.renderJson = const Value.absent(),
    this.videoKind = const Value.absent(),
    this.finalVideoPath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.srtPath = const Value.absent(),
    this.finalDurationSec = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String id,
    required String title,
    required String contentType,
    this.storyId = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.language = const Value.absent(),
    this.userIdea = const Value.absent(),
    this.optionsJson = const Value.absent(),
    required int targetDurationSec,
    this.aspect = const Value.absent(),
    this.quality = const Value.absent(),
    this.status = const Value.absent(),
    this.scriptJson = const Value.absent(),
    this.renderJson = const Value.absent(),
    this.videoKind = const Value.absent(),
    this.finalVideoPath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.srtPath = const Value.absent(),
    this.finalDurationSec = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       contentType = Value(contentType),
       targetDurationSec = Value(targetDurationSec),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Project> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? contentType,
    Expression<String>? storyId,
    Expression<String>? episodeId,
    Expression<String>? language,
    Expression<String>? userIdea,
    Expression<String>? optionsJson,
    Expression<int>? targetDurationSec,
    Expression<String>? aspect,
    Expression<int>? quality,
    Expression<String>? status,
    Expression<String>? scriptJson,
    Expression<String>? renderJson,
    Expression<String>? videoKind,
    Expression<String>? finalVideoPath,
    Expression<String>? thumbnailPath,
    Expression<String>? srtPath,
    Expression<double>? finalDurationSec,
    Expression<String>? metadataJson,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (contentType != null) 'content_type': contentType,
      if (storyId != null) 'story_id': storyId,
      if (episodeId != null) 'episode_id': episodeId,
      if (language != null) 'language': language,
      if (userIdea != null) 'user_idea': userIdea,
      if (optionsJson != null) 'options_json': optionsJson,
      if (targetDurationSec != null) 'target_duration_sec': targetDurationSec,
      if (aspect != null) 'aspect': aspect,
      if (quality != null) 'quality': quality,
      if (status != null) 'status': status,
      if (scriptJson != null) 'script_json': scriptJson,
      if (renderJson != null) 'render_json': renderJson,
      if (videoKind != null) 'video_kind': videoKind,
      if (finalVideoPath != null) 'final_video_path': finalVideoPath,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (srtPath != null) 'srt_path': srtPath,
      if (finalDurationSec != null) 'final_duration_sec': finalDurationSec,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? contentType,
    Value<String?>? storyId,
    Value<String?>? episodeId,
    Value<String>? language,
    Value<String>? userIdea,
    Value<String>? optionsJson,
    Value<int>? targetDurationSec,
    Value<String>? aspect,
    Value<int>? quality,
    Value<String>? status,
    Value<String?>? scriptJson,
    Value<String>? renderJson,
    Value<String?>? videoKind,
    Value<String?>? finalVideoPath,
    Value<String?>? thumbnailPath,
    Value<String?>? srtPath,
    Value<double?>? finalDurationSec,
    Value<String?>? metadataJson,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      contentType: contentType ?? this.contentType,
      storyId: storyId ?? this.storyId,
      episodeId: episodeId ?? this.episodeId,
      language: language ?? this.language,
      userIdea: userIdea ?? this.userIdea,
      optionsJson: optionsJson ?? this.optionsJson,
      targetDurationSec: targetDurationSec ?? this.targetDurationSec,
      aspect: aspect ?? this.aspect,
      quality: quality ?? this.quality,
      status: status ?? this.status,
      scriptJson: scriptJson ?? this.scriptJson,
      renderJson: renderJson ?? this.renderJson,
      videoKind: videoKind ?? this.videoKind,
      finalVideoPath: finalVideoPath ?? this.finalVideoPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      srtPath: srtPath ?? this.srtPath,
      finalDurationSec: finalDurationSec ?? this.finalDurationSec,
      metadataJson: metadataJson ?? this.metadataJson,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (storyId.present) {
      map['story_id'] = Variable<String>(storyId.value);
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (userIdea.present) {
      map['user_idea'] = Variable<String>(userIdea.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (targetDurationSec.present) {
      map['target_duration_sec'] = Variable<int>(targetDurationSec.value);
    }
    if (aspect.present) {
      map['aspect'] = Variable<String>(aspect.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(quality.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (scriptJson.present) {
      map['script_json'] = Variable<String>(scriptJson.value);
    }
    if (renderJson.present) {
      map['render_json'] = Variable<String>(renderJson.value);
    }
    if (videoKind.present) {
      map['video_kind'] = Variable<String>(videoKind.value);
    }
    if (finalVideoPath.present) {
      map['final_video_path'] = Variable<String>(finalVideoPath.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (srtPath.present) {
      map['srt_path'] = Variable<String>(srtPath.value);
    }
    if (finalDurationSec.present) {
      map['final_duration_sec'] = Variable<double>(finalDurationSec.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('contentType: $contentType, ')
          ..write('storyId: $storyId, ')
          ..write('episodeId: $episodeId, ')
          ..write('language: $language, ')
          ..write('userIdea: $userIdea, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('targetDurationSec: $targetDurationSec, ')
          ..write('aspect: $aspect, ')
          ..write('quality: $quality, ')
          ..write('status: $status, ')
          ..write('scriptJson: $scriptJson, ')
          ..write('renderJson: $renderJson, ')
          ..write('videoKind: $videoKind, ')
          ..write('finalVideoPath: $finalVideoPath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('srtPath: $srtPath, ')
          ..write('finalDurationSec: $finalDurationSec, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScenesTable extends Scenes with TableInfo<$ScenesTable, Scene> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScenesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _narrationMeta = const VerificationMeta(
    'narration',
  );
  @override
  late final GeneratedColumn<String> narration = GeneratedColumn<String>(
    'narration',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dialogueJsonMeta = const VerificationMeta(
    'dialogueJson',
  );
  @override
  late final GeneratedColumn<String> dialogueJson = GeneratedColumn<String>(
    'dialogue_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _visualPromptMeta = const VerificationMeta(
    'visualPrompt',
  );
  @override
  late final GeneratedColumn<String> visualPrompt = GeneratedColumn<String>(
    'visual_prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _shotsJsonMeta = const VerificationMeta(
    'shotsJson',
  );
  @override
  late final GeneratedColumn<String> shotsJson = GeneratedColumn<String>(
    'shots_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _charactersJsonMeta = const VerificationMeta(
    'charactersJson',
  );
  @override
  late final GeneratedColumn<String> charactersJson = GeneratedColumn<String>(
    'characters_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _shotImagesJsonMeta = const VerificationMeta(
    'shotImagesJson',
  );
  @override
  late final GeneratedColumn<String> shotImagesJson = GeneratedColumn<String>(
    'shot_images_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _durationOverrideSecMeta =
      const VerificationMeta('durationOverrideSec');
  @override
  late final GeneratedColumn<double> durationOverrideSec =
      GeneratedColumn<double>(
        'duration_override_sec',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageStatusMeta = const VerificationMeta(
    'imageStatus',
  );
  @override
  late final GeneratedColumn<String> imageStatus = GeneratedColumn<String>(
    'image_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _imageSourceMeta = const VerificationMeta(
    'imageSource',
  );
  @override
  late final GeneratedColumn<String> imageSource = GeneratedColumn<String>(
    'image_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioStatusMeta = const VerificationMeta(
    'audioStatus',
  );
  @override
  late final GeneratedColumn<String> audioStatus = GeneratedColumn<String>(
    'audio_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _userAudioMeta = const VerificationMeta(
    'userAudio',
  );
  @override
  late final GeneratedColumn<bool> userAudio = GeneratedColumn<bool>(
    'user_audio',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("user_audio" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _audioDurationSecMeta = const VerificationMeta(
    'audioDurationSec',
  );
  @override
  late final GeneratedColumn<double> audioDurationSec = GeneratedColumn<double>(
    'audio_duration_sec',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clipPathMeta = const VerificationMeta(
    'clipPath',
  );
  @override
  late final GeneratedColumn<String> clipPath = GeneratedColumn<String>(
    'clip_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clipStatusMeta = const VerificationMeta(
    'clipStatus',
  );
  @override
  late final GeneratedColumn<String> clipStatus = GeneratedColumn<String>(
    'clip_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _aiClipPathMeta = const VerificationMeta(
    'aiClipPath',
  );
  @override
  late final GeneratedColumn<String> aiClipPath = GeneratedColumn<String>(
    'ai_clip_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    position,
    narration,
    dialogueJson,
    visualPrompt,
    caption,
    shotsJson,
    charactersJson,
    shotImagesJson,
    durationOverrideSec,
    imagePath,
    imageStatus,
    imageSource,
    audioPath,
    audioStatus,
    userAudio,
    audioDurationSec,
    clipPath,
    clipStatus,
    aiClipPath,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scenes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Scene> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('narration')) {
      context.handle(
        _narrationMeta,
        narration.isAcceptableOrUnknown(data['narration']!, _narrationMeta),
      );
    } else if (isInserting) {
      context.missing(_narrationMeta);
    }
    if (data.containsKey('dialogue_json')) {
      context.handle(
        _dialogueJsonMeta,
        dialogueJson.isAcceptableOrUnknown(
          data['dialogue_json']!,
          _dialogueJsonMeta,
        ),
      );
    }
    if (data.containsKey('visual_prompt')) {
      context.handle(
        _visualPromptMeta,
        visualPrompt.isAcceptableOrUnknown(
          data['visual_prompt']!,
          _visualPromptMeta,
        ),
      );
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    }
    if (data.containsKey('shots_json')) {
      context.handle(
        _shotsJsonMeta,
        shotsJson.isAcceptableOrUnknown(data['shots_json']!, _shotsJsonMeta),
      );
    }
    if (data.containsKey('characters_json')) {
      context.handle(
        _charactersJsonMeta,
        charactersJson.isAcceptableOrUnknown(
          data['characters_json']!,
          _charactersJsonMeta,
        ),
      );
    }
    if (data.containsKey('shot_images_json')) {
      context.handle(
        _shotImagesJsonMeta,
        shotImagesJson.isAcceptableOrUnknown(
          data['shot_images_json']!,
          _shotImagesJsonMeta,
        ),
      );
    }
    if (data.containsKey('duration_override_sec')) {
      context.handle(
        _durationOverrideSecMeta,
        durationOverrideSec.isAcceptableOrUnknown(
          data['duration_override_sec']!,
          _durationOverrideSecMeta,
        ),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('image_status')) {
      context.handle(
        _imageStatusMeta,
        imageStatus.isAcceptableOrUnknown(
          data['image_status']!,
          _imageStatusMeta,
        ),
      );
    }
    if (data.containsKey('image_source')) {
      context.handle(
        _imageSourceMeta,
        imageSource.isAcceptableOrUnknown(
          data['image_source']!,
          _imageSourceMeta,
        ),
      );
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('audio_status')) {
      context.handle(
        _audioStatusMeta,
        audioStatus.isAcceptableOrUnknown(
          data['audio_status']!,
          _audioStatusMeta,
        ),
      );
    }
    if (data.containsKey('user_audio')) {
      context.handle(
        _userAudioMeta,
        userAudio.isAcceptableOrUnknown(data['user_audio']!, _userAudioMeta),
      );
    }
    if (data.containsKey('audio_duration_sec')) {
      context.handle(
        _audioDurationSecMeta,
        audioDurationSec.isAcceptableOrUnknown(
          data['audio_duration_sec']!,
          _audioDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('clip_path')) {
      context.handle(
        _clipPathMeta,
        clipPath.isAcceptableOrUnknown(data['clip_path']!, _clipPathMeta),
      );
    }
    if (data.containsKey('clip_status')) {
      context.handle(
        _clipStatusMeta,
        clipStatus.isAcceptableOrUnknown(data['clip_status']!, _clipStatusMeta),
      );
    }
    if (data.containsKey('ai_clip_path')) {
      context.handle(
        _aiClipPathMeta,
        aiClipPath.isAcceptableOrUnknown(
          data['ai_clip_path']!,
          _aiClipPathMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Scene map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Scene(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      narration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}narration'],
      )!,
      dialogueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dialogue_json'],
      )!,
      visualPrompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visual_prompt'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
      shotsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shots_json'],
      )!,
      charactersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}characters_json'],
      )!,
      shotImagesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shot_images_json'],
      )!,
      durationOverrideSec: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duration_override_sec'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      imageStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_status'],
      )!,
      imageSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_source'],
      ),
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      audioStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_status'],
      )!,
      userAudio: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}user_audio'],
      )!,
      audioDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}audio_duration_sec'],
      ),
      clipPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clip_path'],
      ),
      clipStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clip_status'],
      )!,
      aiClipPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_clip_path'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $ScenesTable createAlias(String alias) {
    return $ScenesTable(attachedDatabase, alias);
  }
}

class Scene extends DataClass implements Insertable<Scene> {
  final String id;
  final String projectId;
  final int position;
  final String narration;
  final String dialogueJson;
  final String visualPrompt;
  final String caption;

  /// v2: English camera-shot prompts (JSON list, 0–3) from the script.
  final String shotsJson;

  /// v2: names of the characters visible in the scene (JSON list).
  final String charactersJson;

  /// v2: generated pictures for shots 2..n (JSON list of paths; shot 1 is
  /// [imagePath]). Empty when only one picture exists.
  final String shotImagesJson;

  /// Optional user-chosen duration override (seconds); null = follow narration.
  final double? durationOverrideSec;
  final String? imagePath;

  /// 'pending' | 'done' | 'failed' | 'fallback' (text card used)
  final String imageStatus;

  /// 'ai' | 'user' | 'text_card' | 'ai_video'
  final String? imageSource;
  final String? audioPath;
  final String audioStatus;

  /// True when [audioPath] is a user recording (never regenerated by TTS).
  final bool userAudio;
  final double? audioDurationSec;

  /// Rendered per-scene MP4 and (Phase 2) provider-generated AI clip.
  final String? clipPath;
  final String clipStatus;
  final String? aiClipPath;
  final String? lastError;
  const Scene({
    required this.id,
    required this.projectId,
    required this.position,
    required this.narration,
    required this.dialogueJson,
    required this.visualPrompt,
    required this.caption,
    required this.shotsJson,
    required this.charactersJson,
    required this.shotImagesJson,
    this.durationOverrideSec,
    this.imagePath,
    required this.imageStatus,
    this.imageSource,
    this.audioPath,
    required this.audioStatus,
    required this.userAudio,
    this.audioDurationSec,
    this.clipPath,
    required this.clipStatus,
    this.aiClipPath,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['position'] = Variable<int>(position);
    map['narration'] = Variable<String>(narration);
    map['dialogue_json'] = Variable<String>(dialogueJson);
    map['visual_prompt'] = Variable<String>(visualPrompt);
    map['caption'] = Variable<String>(caption);
    map['shots_json'] = Variable<String>(shotsJson);
    map['characters_json'] = Variable<String>(charactersJson);
    map['shot_images_json'] = Variable<String>(shotImagesJson);
    if (!nullToAbsent || durationOverrideSec != null) {
      map['duration_override_sec'] = Variable<double>(durationOverrideSec);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['image_status'] = Variable<String>(imageStatus);
    if (!nullToAbsent || imageSource != null) {
      map['image_source'] = Variable<String>(imageSource);
    }
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    map['audio_status'] = Variable<String>(audioStatus);
    map['user_audio'] = Variable<bool>(userAudio);
    if (!nullToAbsent || audioDurationSec != null) {
      map['audio_duration_sec'] = Variable<double>(audioDurationSec);
    }
    if (!nullToAbsent || clipPath != null) {
      map['clip_path'] = Variable<String>(clipPath);
    }
    map['clip_status'] = Variable<String>(clipStatus);
    if (!nullToAbsent || aiClipPath != null) {
      map['ai_clip_path'] = Variable<String>(aiClipPath);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  ScenesCompanion toCompanion(bool nullToAbsent) {
    return ScenesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      position: Value(position),
      narration: Value(narration),
      dialogueJson: Value(dialogueJson),
      visualPrompt: Value(visualPrompt),
      caption: Value(caption),
      shotsJson: Value(shotsJson),
      charactersJson: Value(charactersJson),
      shotImagesJson: Value(shotImagesJson),
      durationOverrideSec: durationOverrideSec == null && nullToAbsent
          ? const Value.absent()
          : Value(durationOverrideSec),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      imageStatus: Value(imageStatus),
      imageSource: imageSource == null && nullToAbsent
          ? const Value.absent()
          : Value(imageSource),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      audioStatus: Value(audioStatus),
      userAudio: Value(userAudio),
      audioDurationSec: audioDurationSec == null && nullToAbsent
          ? const Value.absent()
          : Value(audioDurationSec),
      clipPath: clipPath == null && nullToAbsent
          ? const Value.absent()
          : Value(clipPath),
      clipStatus: Value(clipStatus),
      aiClipPath: aiClipPath == null && nullToAbsent
          ? const Value.absent()
          : Value(aiClipPath),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory Scene.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Scene(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      position: serializer.fromJson<int>(json['position']),
      narration: serializer.fromJson<String>(json['narration']),
      dialogueJson: serializer.fromJson<String>(json['dialogueJson']),
      visualPrompt: serializer.fromJson<String>(json['visualPrompt']),
      caption: serializer.fromJson<String>(json['caption']),
      shotsJson: serializer.fromJson<String>(json['shotsJson']),
      charactersJson: serializer.fromJson<String>(json['charactersJson']),
      shotImagesJson: serializer.fromJson<String>(json['shotImagesJson']),
      durationOverrideSec: serializer.fromJson<double?>(
        json['durationOverrideSec'],
      ),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      imageStatus: serializer.fromJson<String>(json['imageStatus']),
      imageSource: serializer.fromJson<String?>(json['imageSource']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      audioStatus: serializer.fromJson<String>(json['audioStatus']),
      userAudio: serializer.fromJson<bool>(json['userAudio']),
      audioDurationSec: serializer.fromJson<double?>(json['audioDurationSec']),
      clipPath: serializer.fromJson<String?>(json['clipPath']),
      clipStatus: serializer.fromJson<String>(json['clipStatus']),
      aiClipPath: serializer.fromJson<String?>(json['aiClipPath']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'position': serializer.toJson<int>(position),
      'narration': serializer.toJson<String>(narration),
      'dialogueJson': serializer.toJson<String>(dialogueJson),
      'visualPrompt': serializer.toJson<String>(visualPrompt),
      'caption': serializer.toJson<String>(caption),
      'shotsJson': serializer.toJson<String>(shotsJson),
      'charactersJson': serializer.toJson<String>(charactersJson),
      'shotImagesJson': serializer.toJson<String>(shotImagesJson),
      'durationOverrideSec': serializer.toJson<double?>(durationOverrideSec),
      'imagePath': serializer.toJson<String?>(imagePath),
      'imageStatus': serializer.toJson<String>(imageStatus),
      'imageSource': serializer.toJson<String?>(imageSource),
      'audioPath': serializer.toJson<String?>(audioPath),
      'audioStatus': serializer.toJson<String>(audioStatus),
      'userAudio': serializer.toJson<bool>(userAudio),
      'audioDurationSec': serializer.toJson<double?>(audioDurationSec),
      'clipPath': serializer.toJson<String?>(clipPath),
      'clipStatus': serializer.toJson<String>(clipStatus),
      'aiClipPath': serializer.toJson<String?>(aiClipPath),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  Scene copyWith({
    String? id,
    String? projectId,
    int? position,
    String? narration,
    String? dialogueJson,
    String? visualPrompt,
    String? caption,
    String? shotsJson,
    String? charactersJson,
    String? shotImagesJson,
    Value<double?> durationOverrideSec = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    String? imageStatus,
    Value<String?> imageSource = const Value.absent(),
    Value<String?> audioPath = const Value.absent(),
    String? audioStatus,
    bool? userAudio,
    Value<double?> audioDurationSec = const Value.absent(),
    Value<String?> clipPath = const Value.absent(),
    String? clipStatus,
    Value<String?> aiClipPath = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => Scene(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    position: position ?? this.position,
    narration: narration ?? this.narration,
    dialogueJson: dialogueJson ?? this.dialogueJson,
    visualPrompt: visualPrompt ?? this.visualPrompt,
    caption: caption ?? this.caption,
    shotsJson: shotsJson ?? this.shotsJson,
    charactersJson: charactersJson ?? this.charactersJson,
    shotImagesJson: shotImagesJson ?? this.shotImagesJson,
    durationOverrideSec: durationOverrideSec.present
        ? durationOverrideSec.value
        : this.durationOverrideSec,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    imageStatus: imageStatus ?? this.imageStatus,
    imageSource: imageSource.present ? imageSource.value : this.imageSource,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    audioStatus: audioStatus ?? this.audioStatus,
    userAudio: userAudio ?? this.userAudio,
    audioDurationSec: audioDurationSec.present
        ? audioDurationSec.value
        : this.audioDurationSec,
    clipPath: clipPath.present ? clipPath.value : this.clipPath,
    clipStatus: clipStatus ?? this.clipStatus,
    aiClipPath: aiClipPath.present ? aiClipPath.value : this.aiClipPath,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  Scene copyWithCompanion(ScenesCompanion data) {
    return Scene(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      position: data.position.present ? data.position.value : this.position,
      narration: data.narration.present ? data.narration.value : this.narration,
      dialogueJson: data.dialogueJson.present
          ? data.dialogueJson.value
          : this.dialogueJson,
      visualPrompt: data.visualPrompt.present
          ? data.visualPrompt.value
          : this.visualPrompt,
      caption: data.caption.present ? data.caption.value : this.caption,
      shotsJson: data.shotsJson.present ? data.shotsJson.value : this.shotsJson,
      charactersJson: data.charactersJson.present
          ? data.charactersJson.value
          : this.charactersJson,
      shotImagesJson: data.shotImagesJson.present
          ? data.shotImagesJson.value
          : this.shotImagesJson,
      durationOverrideSec: data.durationOverrideSec.present
          ? data.durationOverrideSec.value
          : this.durationOverrideSec,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      imageStatus: data.imageStatus.present
          ? data.imageStatus.value
          : this.imageStatus,
      imageSource: data.imageSource.present
          ? data.imageSource.value
          : this.imageSource,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      audioStatus: data.audioStatus.present
          ? data.audioStatus.value
          : this.audioStatus,
      userAudio: data.userAudio.present ? data.userAudio.value : this.userAudio,
      audioDurationSec: data.audioDurationSec.present
          ? data.audioDurationSec.value
          : this.audioDurationSec,
      clipPath: data.clipPath.present ? data.clipPath.value : this.clipPath,
      clipStatus: data.clipStatus.present
          ? data.clipStatus.value
          : this.clipStatus,
      aiClipPath: data.aiClipPath.present
          ? data.aiClipPath.value
          : this.aiClipPath,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Scene(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('position: $position, ')
          ..write('narration: $narration, ')
          ..write('dialogueJson: $dialogueJson, ')
          ..write('visualPrompt: $visualPrompt, ')
          ..write('caption: $caption, ')
          ..write('shotsJson: $shotsJson, ')
          ..write('charactersJson: $charactersJson, ')
          ..write('shotImagesJson: $shotImagesJson, ')
          ..write('durationOverrideSec: $durationOverrideSec, ')
          ..write('imagePath: $imagePath, ')
          ..write('imageStatus: $imageStatus, ')
          ..write('imageSource: $imageSource, ')
          ..write('audioPath: $audioPath, ')
          ..write('audioStatus: $audioStatus, ')
          ..write('userAudio: $userAudio, ')
          ..write('audioDurationSec: $audioDurationSec, ')
          ..write('clipPath: $clipPath, ')
          ..write('clipStatus: $clipStatus, ')
          ..write('aiClipPath: $aiClipPath, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    projectId,
    position,
    narration,
    dialogueJson,
    visualPrompt,
    caption,
    shotsJson,
    charactersJson,
    shotImagesJson,
    durationOverrideSec,
    imagePath,
    imageStatus,
    imageSource,
    audioPath,
    audioStatus,
    userAudio,
    audioDurationSec,
    clipPath,
    clipStatus,
    aiClipPath,
    lastError,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Scene &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.position == this.position &&
          other.narration == this.narration &&
          other.dialogueJson == this.dialogueJson &&
          other.visualPrompt == this.visualPrompt &&
          other.caption == this.caption &&
          other.shotsJson == this.shotsJson &&
          other.charactersJson == this.charactersJson &&
          other.shotImagesJson == this.shotImagesJson &&
          other.durationOverrideSec == this.durationOverrideSec &&
          other.imagePath == this.imagePath &&
          other.imageStatus == this.imageStatus &&
          other.imageSource == this.imageSource &&
          other.audioPath == this.audioPath &&
          other.audioStatus == this.audioStatus &&
          other.userAudio == this.userAudio &&
          other.audioDurationSec == this.audioDurationSec &&
          other.clipPath == this.clipPath &&
          other.clipStatus == this.clipStatus &&
          other.aiClipPath == this.aiClipPath &&
          other.lastError == this.lastError);
}

class ScenesCompanion extends UpdateCompanion<Scene> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<int> position;
  final Value<String> narration;
  final Value<String> dialogueJson;
  final Value<String> visualPrompt;
  final Value<String> caption;
  final Value<String> shotsJson;
  final Value<String> charactersJson;
  final Value<String> shotImagesJson;
  final Value<double?> durationOverrideSec;
  final Value<String?> imagePath;
  final Value<String> imageStatus;
  final Value<String?> imageSource;
  final Value<String?> audioPath;
  final Value<String> audioStatus;
  final Value<bool> userAudio;
  final Value<double?> audioDurationSec;
  final Value<String?> clipPath;
  final Value<String> clipStatus;
  final Value<String?> aiClipPath;
  final Value<String?> lastError;
  final Value<int> rowid;
  const ScenesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.position = const Value.absent(),
    this.narration = const Value.absent(),
    this.dialogueJson = const Value.absent(),
    this.visualPrompt = const Value.absent(),
    this.caption = const Value.absent(),
    this.shotsJson = const Value.absent(),
    this.charactersJson = const Value.absent(),
    this.shotImagesJson = const Value.absent(),
    this.durationOverrideSec = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.imageStatus = const Value.absent(),
    this.imageSource = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.audioStatus = const Value.absent(),
    this.userAudio = const Value.absent(),
    this.audioDurationSec = const Value.absent(),
    this.clipPath = const Value.absent(),
    this.clipStatus = const Value.absent(),
    this.aiClipPath = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScenesCompanion.insert({
    required String id,
    required String projectId,
    required int position,
    required String narration,
    this.dialogueJson = const Value.absent(),
    this.visualPrompt = const Value.absent(),
    this.caption = const Value.absent(),
    this.shotsJson = const Value.absent(),
    this.charactersJson = const Value.absent(),
    this.shotImagesJson = const Value.absent(),
    this.durationOverrideSec = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.imageStatus = const Value.absent(),
    this.imageSource = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.audioStatus = const Value.absent(),
    this.userAudio = const Value.absent(),
    this.audioDurationSec = const Value.absent(),
    this.clipPath = const Value.absent(),
    this.clipStatus = const Value.absent(),
    this.aiClipPath = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       position = Value(position),
       narration = Value(narration);
  static Insertable<Scene> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<int>? position,
    Expression<String>? narration,
    Expression<String>? dialogueJson,
    Expression<String>? visualPrompt,
    Expression<String>? caption,
    Expression<String>? shotsJson,
    Expression<String>? charactersJson,
    Expression<String>? shotImagesJson,
    Expression<double>? durationOverrideSec,
    Expression<String>? imagePath,
    Expression<String>? imageStatus,
    Expression<String>? imageSource,
    Expression<String>? audioPath,
    Expression<String>? audioStatus,
    Expression<bool>? userAudio,
    Expression<double>? audioDurationSec,
    Expression<String>? clipPath,
    Expression<String>? clipStatus,
    Expression<String>? aiClipPath,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (position != null) 'position': position,
      if (narration != null) 'narration': narration,
      if (dialogueJson != null) 'dialogue_json': dialogueJson,
      if (visualPrompt != null) 'visual_prompt': visualPrompt,
      if (caption != null) 'caption': caption,
      if (shotsJson != null) 'shots_json': shotsJson,
      if (charactersJson != null) 'characters_json': charactersJson,
      if (shotImagesJson != null) 'shot_images_json': shotImagesJson,
      if (durationOverrideSec != null)
        'duration_override_sec': durationOverrideSec,
      if (imagePath != null) 'image_path': imagePath,
      if (imageStatus != null) 'image_status': imageStatus,
      if (imageSource != null) 'image_source': imageSource,
      if (audioPath != null) 'audio_path': audioPath,
      if (audioStatus != null) 'audio_status': audioStatus,
      if (userAudio != null) 'user_audio': userAudio,
      if (audioDurationSec != null) 'audio_duration_sec': audioDurationSec,
      if (clipPath != null) 'clip_path': clipPath,
      if (clipStatus != null) 'clip_status': clipStatus,
      if (aiClipPath != null) 'ai_clip_path': aiClipPath,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScenesCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<int>? position,
    Value<String>? narration,
    Value<String>? dialogueJson,
    Value<String>? visualPrompt,
    Value<String>? caption,
    Value<String>? shotsJson,
    Value<String>? charactersJson,
    Value<String>? shotImagesJson,
    Value<double?>? durationOverrideSec,
    Value<String?>? imagePath,
    Value<String>? imageStatus,
    Value<String?>? imageSource,
    Value<String?>? audioPath,
    Value<String>? audioStatus,
    Value<bool>? userAudio,
    Value<double?>? audioDurationSec,
    Value<String?>? clipPath,
    Value<String>? clipStatus,
    Value<String?>? aiClipPath,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return ScenesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      position: position ?? this.position,
      narration: narration ?? this.narration,
      dialogueJson: dialogueJson ?? this.dialogueJson,
      visualPrompt: visualPrompt ?? this.visualPrompt,
      caption: caption ?? this.caption,
      shotsJson: shotsJson ?? this.shotsJson,
      charactersJson: charactersJson ?? this.charactersJson,
      shotImagesJson: shotImagesJson ?? this.shotImagesJson,
      durationOverrideSec: durationOverrideSec ?? this.durationOverrideSec,
      imagePath: imagePath ?? this.imagePath,
      imageStatus: imageStatus ?? this.imageStatus,
      imageSource: imageSource ?? this.imageSource,
      audioPath: audioPath ?? this.audioPath,
      audioStatus: audioStatus ?? this.audioStatus,
      userAudio: userAudio ?? this.userAudio,
      audioDurationSec: audioDurationSec ?? this.audioDurationSec,
      clipPath: clipPath ?? this.clipPath,
      clipStatus: clipStatus ?? this.clipStatus,
      aiClipPath: aiClipPath ?? this.aiClipPath,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (narration.present) {
      map['narration'] = Variable<String>(narration.value);
    }
    if (dialogueJson.present) {
      map['dialogue_json'] = Variable<String>(dialogueJson.value);
    }
    if (visualPrompt.present) {
      map['visual_prompt'] = Variable<String>(visualPrompt.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (shotsJson.present) {
      map['shots_json'] = Variable<String>(shotsJson.value);
    }
    if (charactersJson.present) {
      map['characters_json'] = Variable<String>(charactersJson.value);
    }
    if (shotImagesJson.present) {
      map['shot_images_json'] = Variable<String>(shotImagesJson.value);
    }
    if (durationOverrideSec.present) {
      map['duration_override_sec'] = Variable<double>(
        durationOverrideSec.value,
      );
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (imageStatus.present) {
      map['image_status'] = Variable<String>(imageStatus.value);
    }
    if (imageSource.present) {
      map['image_source'] = Variable<String>(imageSource.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (audioStatus.present) {
      map['audio_status'] = Variable<String>(audioStatus.value);
    }
    if (userAudio.present) {
      map['user_audio'] = Variable<bool>(userAudio.value);
    }
    if (audioDurationSec.present) {
      map['audio_duration_sec'] = Variable<double>(audioDurationSec.value);
    }
    if (clipPath.present) {
      map['clip_path'] = Variable<String>(clipPath.value);
    }
    if (clipStatus.present) {
      map['clip_status'] = Variable<String>(clipStatus.value);
    }
    if (aiClipPath.present) {
      map['ai_clip_path'] = Variable<String>(aiClipPath.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScenesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('position: $position, ')
          ..write('narration: $narration, ')
          ..write('dialogueJson: $dialogueJson, ')
          ..write('visualPrompt: $visualPrompt, ')
          ..write('caption: $caption, ')
          ..write('shotsJson: $shotsJson, ')
          ..write('charactersJson: $charactersJson, ')
          ..write('shotImagesJson: $shotImagesJson, ')
          ..write('durationOverrideSec: $durationOverrideSec, ')
          ..write('imagePath: $imagePath, ')
          ..write('imageStatus: $imageStatus, ')
          ..write('imageSource: $imageSource, ')
          ..write('audioPath: $audioPath, ')
          ..write('audioStatus: $audioStatus, ')
          ..write('userAudio: $userAudio, ')
          ..write('audioDurationSec: $audioDurationSec, ')
          ..write('clipPath: $clipPath, ')
          ..write('clipStatus: $clipStatus, ')
          ..write('aiClipPath: $aiClipPath, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JobsTable extends Jobs with TableInfo<$JobsTable, Job> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<String> step = GeneratedColumn<String>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('images'),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    type,
    status,
    step,
    progress,
    message,
    error,
    attempts,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Job> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Job map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Job(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $JobsTable createAlias(String alias) {
    return $JobsTable(attachedDatabase, alias);
  }
}

class Job extends DataClass implements Insertable<Job> {
  final String id;
  final String projectId;

  /// 'render' | 'ai_video'
  final String type;

  /// 'queued' | 'running' | 'completed' | 'failed' | 'interrupted'
  final String status;

  /// 'images' | 'voice' | 'clips' | 'merge' | 'finish'
  final String step;
  final double progress;
  final String message;
  final String? error;
  final int attempts;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Job({
    required this.id,
    required this.projectId,
    required this.type,
    required this.status,
    required this.step,
    required this.progress,
    required this.message,
    this.error,
    required this.attempts,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    map['step'] = Variable<String>(step);
    map['progress'] = Variable<double>(progress);
    map['message'] = Variable<String>(message);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['attempts'] = Variable<int>(attempts);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  JobsCompanion toCompanion(bool nullToAbsent) {
    return JobsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      type: Value(type),
      status: Value(status),
      step: Value(step),
      progress: Value(progress),
      message: Value(message),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      attempts: Value(attempts),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Job.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Job(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      step: serializer.fromJson<String>(json['step']),
      progress: serializer.fromJson<double>(json['progress']),
      message: serializer.fromJson<String>(json['message']),
      error: serializer.fromJson<String?>(json['error']),
      attempts: serializer.fromJson<int>(json['attempts']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'step': serializer.toJson<String>(step),
      'progress': serializer.toJson<double>(progress),
      'message': serializer.toJson<String>(message),
      'error': serializer.toJson<String?>(error),
      'attempts': serializer.toJson<int>(attempts),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Job copyWith({
    String? id,
    String? projectId,
    String? type,
    String? status,
    String? step,
    double? progress,
    String? message,
    Value<String?> error = const Value.absent(),
    int? attempts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Job(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    type: type ?? this.type,
    status: status ?? this.status,
    step: step ?? this.step,
    progress: progress ?? this.progress,
    message: message ?? this.message,
    error: error.present ? error.value : this.error,
    attempts: attempts ?? this.attempts,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Job copyWithCompanion(JobsCompanion data) {
    return Job(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      step: data.step.present ? data.step.value : this.step,
      progress: data.progress.present ? data.progress.value : this.progress,
      message: data.message.present ? data.message.value : this.message,
      error: data.error.present ? data.error.value : this.error,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Job(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('step: $step, ')
          ..write('progress: $progress, ')
          ..write('message: $message, ')
          ..write('error: $error, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    type,
    status,
    step,
    progress,
    message,
    error,
    attempts,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Job &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.type == this.type &&
          other.status == this.status &&
          other.step == this.step &&
          other.progress == this.progress &&
          other.message == this.message &&
          other.error == this.error &&
          other.attempts == this.attempts &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class JobsCompanion extends UpdateCompanion<Job> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> type;
  final Value<String> status;
  final Value<String> step;
  final Value<double> progress;
  final Value<String> message;
  final Value<String?> error;
  final Value<int> attempts;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const JobsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.step = const Value.absent(),
    this.progress = const Value.absent(),
    this.message = const Value.absent(),
    this.error = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobsCompanion.insert({
    required String id,
    required String projectId,
    required String type,
    required String status,
    this.step = const Value.absent(),
    this.progress = const Value.absent(),
    this.message = const Value.absent(),
    this.error = const Value.absent(),
    this.attempts = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       type = Value(type),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Job> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? type,
    Expression<String>? status,
    Expression<String>? step,
    Expression<double>? progress,
    Expression<String>? message,
    Expression<String>? error,
    Expression<int>? attempts,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (step != null) 'step': step,
      if (progress != null) 'progress': progress,
      if (message != null) 'message': message,
      if (error != null) 'error': error,
      if (attempts != null) 'attempts': attempts,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? type,
    Value<String>? status,
    Value<String>? step,
    Value<double>? progress,
    Value<String>? message,
    Value<String?>? error,
    Value<int>? attempts,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return JobsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      type: type ?? this.type,
      status: status ?? this.status,
      step: step ?? this.step,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      error: error ?? this.error,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (step.present) {
      map['step'] = Variable<String>(step.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('JobsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('step: $step, ')
          ..write('progress: $progress, ')
          ..write('message: $message, ')
          ..write('error: $error, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PublishRecordsTable extends PublishRecords
    with TableInfo<$PublishRecordsTable, PublishRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PublishRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    platform,
    status,
    remoteId,
    url,
    visibility,
    message,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'publish_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PublishRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PublishRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PublishRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      ),
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PublishRecordsTable createAlias(String alias) {
    return $PublishRecordsTable(attachedDatabase, alias);
  }
}

class PublishRecord extends DataClass implements Insertable<PublishRecord> {
  final String id;
  final String projectId;

  /// 'youtube' | 'facebook' | 'instagram' | 'other'
  final String platform;

  /// 'manual' (user posted via share sheet) | 'uploading' | 'processing' | 'published' | 'failed'
  final String status;
  final String? remoteId;
  final String? url;
  final String? visibility;
  final String? message;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PublishRecord({
    required this.id,
    required this.projectId,
    required this.platform,
    required this.status,
    this.remoteId,
    this.url,
    this.visibility,
    this.message,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['platform'] = Variable<String>(platform);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || visibility != null) {
      map['visibility'] = Variable<String>(visibility);
    }
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PublishRecordsCompanion toCompanion(bool nullToAbsent) {
    return PublishRecordsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      platform: Value(platform),
      status: Value(status),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      visibility: visibility == null && nullToAbsent
          ? const Value.absent()
          : Value(visibility),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PublishRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PublishRecord(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      platform: serializer.fromJson<String>(json['platform']),
      status: serializer.fromJson<String>(json['status']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      url: serializer.fromJson<String?>(json['url']),
      visibility: serializer.fromJson<String?>(json['visibility']),
      message: serializer.fromJson<String?>(json['message']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'platform': serializer.toJson<String>(platform),
      'status': serializer.toJson<String>(status),
      'remoteId': serializer.toJson<String?>(remoteId),
      'url': serializer.toJson<String?>(url),
      'visibility': serializer.toJson<String?>(visibility),
      'message': serializer.toJson<String?>(message),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PublishRecord copyWith({
    String? id,
    String? projectId,
    String? platform,
    String? status,
    Value<String?> remoteId = const Value.absent(),
    Value<String?> url = const Value.absent(),
    Value<String?> visibility = const Value.absent(),
    Value<String?> message = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PublishRecord(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    platform: platform ?? this.platform,
    status: status ?? this.status,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    url: url.present ? url.value : this.url,
    visibility: visibility.present ? visibility.value : this.visibility,
    message: message.present ? message.value : this.message,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PublishRecord copyWithCompanion(PublishRecordsCompanion data) {
    return PublishRecord(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      platform: data.platform.present ? data.platform.value : this.platform,
      status: data.status.present ? data.status.value : this.status,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      url: data.url.present ? data.url.value : this.url,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      message: data.message.present ? data.message.value : this.message,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PublishRecord(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('platform: $platform, ')
          ..write('status: $status, ')
          ..write('remoteId: $remoteId, ')
          ..write('url: $url, ')
          ..write('visibility: $visibility, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    platform,
    status,
    remoteId,
    url,
    visibility,
    message,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PublishRecord &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.platform == this.platform &&
          other.status == this.status &&
          other.remoteId == this.remoteId &&
          other.url == this.url &&
          other.visibility == this.visibility &&
          other.message == this.message &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PublishRecordsCompanion extends UpdateCompanion<PublishRecord> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> platform;
  final Value<String> status;
  final Value<String?> remoteId;
  final Value<String?> url;
  final Value<String?> visibility;
  final Value<String?> message;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PublishRecordsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.platform = const Value.absent(),
    this.status = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.url = const Value.absent(),
    this.visibility = const Value.absent(),
    this.message = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PublishRecordsCompanion.insert({
    required String id,
    required String projectId,
    required String platform,
    required String status,
    this.remoteId = const Value.absent(),
    this.url = const Value.absent(),
    this.visibility = const Value.absent(),
    this.message = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       platform = Value(platform),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PublishRecord> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? platform,
    Expression<String>? status,
    Expression<String>? remoteId,
    Expression<String>? url,
    Expression<String>? visibility,
    Expression<String>? message,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (platform != null) 'platform': platform,
      if (status != null) 'status': status,
      if (remoteId != null) 'remote_id': remoteId,
      if (url != null) 'url': url,
      if (visibility != null) 'visibility': visibility,
      if (message != null) 'message': message,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PublishRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? platform,
    Value<String>? status,
    Value<String?>? remoteId,
    Value<String?>? url,
    Value<String?>? visibility,
    Value<String?>? message,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PublishRecordsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      platform: platform ?? this.platform,
      status: status ?? this.status,
      remoteId: remoteId ?? this.remoteId,
      url: url ?? this.url,
      visibility: visibility ?? this.visibility,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('PublishRecordsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('platform: $platform, ')
          ..write('status: $status, ')
          ..write('remoteId: $remoteId, ')
          ..write('url: $url, ')
          ..write('visibility: $visibility, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoriesTable stories = $StoriesTable(this);
  late final $EpisodesTable episodes = $EpisodesTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $ScenesTable scenes = $ScenesTable(this);
  late final $JobsTable jobs = $JobsTable(this);
  late final $PublishRecordsTable publishRecords = $PublishRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stories,
    episodes,
    projects,
    scenes,
    jobs,
    publishRecords,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'stories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('episodes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scenes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('jobs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('publish_records', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$StoriesTableCreateCompanionBuilder = StoriesCompanion Function({
  required String id,
  required String title,
  Value<String> language,
  Value<String> genre,
  Value<String> tone,
  Value<String> audience,
  Value<String> memoryJson,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$StoriesTableUpdateCompanionBuilder = StoriesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> language,
  Value<String> genre,
  Value<String> tone,
  Value<String> audience,
  Value<String> memoryJson,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$StoriesTableReferences
    extends BaseReferences<_$AppDatabase, $StoriesTable, Story> {
  $$StoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EpisodesTable, List<Episode>> _episodesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.episodes,
    aliasName: 'stories__id__episodes__story_id',
  );

  $$EpisodesTableProcessedTableManager get episodesRefs {
    final manager = $$EpisodesTableTableManager(
      $_db,
      $_db.episodes,
    ).filter((f) => f.storyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_episodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StoriesTableFilterComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memoryJson => $composableBuilder(
    column: $table.memoryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> episodesRefs(
    Expression<bool> Function($$EpisodesTableFilterComposer f) f,
  ) {
    final $$EpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.storyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableFilterComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tone => $composableBuilder(
    column: $table.tone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memoryJson => $composableBuilder(
    column: $table.memoryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoriesTable> {
  $$StoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get tone =>
      $composableBuilder(column: $table.tone, builder: (column) => column);

  GeneratedColumn<String> get audience =>
      $composableBuilder(column: $table.audience, builder: (column) => column);

  GeneratedColumn<String> get memoryJson => $composableBuilder(
    column: $table.memoryJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> episodesRefs<T extends Object>(
    Expression<T> Function($$EpisodesTableAnnotationComposer a) f,
  ) {
    final $$EpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.episodes,
      getReferencedColumn: (t) => t.storyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.episodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoriesTable,
          Story,
          $$StoriesTableFilterComposer,
          $$StoriesTableOrderingComposer,
          $$StoriesTableAnnotationComposer,
          $$StoriesTableCreateCompanionBuilder,
          $$StoriesTableUpdateCompanionBuilder,
          (Story, $$StoriesTableReferences),
          Story,
          PrefetchHooks Function({bool episodesRefs})
        > {
  $$StoriesTableTableManager(_$AppDatabase db, $StoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> genre = const Value.absent(),
                Value<String> tone = const Value.absent(),
                Value<String> audience = const Value.absent(),
                Value<String> memoryJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoriesCompanion(
                id: id,
                title: title,
                language: language,
                genre: genre,
                tone: tone,
                audience: audience,
                memoryJson: memoryJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> language = const Value.absent(),
                Value<String> genre = const Value.absent(),
                Value<String> tone = const Value.absent(),
                Value<String> audience = const Value.absent(),
                Value<String> memoryJson = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => StoriesCompanion.insert(
                id: id,
                title: title,
                language: language,
                genre: genre,
                tone: tone,
                audience: audience,
                memoryJson: memoryJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoriesTable, Story>(table),
                  $$StoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({episodesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (episodesRefs) db.episodes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (episodesRefs)
                    await $_getPrefetchedDataByColumns<
                      Story,
                      $StoriesTable,
                      Episode,
                      $EpisodesTable
                    >(
                      currentTable: table,
                      referencedTable: $$StoriesTableReferences
                          ._episodesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$StoriesTableReferences(db, table, p0).episodesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'story_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoriesTable,
      Story,
      $$StoriesTableFilterComposer,
      $$StoriesTableOrderingComposer,
      $$StoriesTableAnnotationComposer,
      $$StoriesTableCreateCompanionBuilder,
      $$StoriesTableUpdateCompanionBuilder,
      (Story, $$StoriesTableReferences),
      Story,
      PrefetchHooks Function({bool episodesRefs})
    >;
typedef $$EpisodesTableCreateCompanionBuilder = EpisodesCompanion Function({
  required String id,
  required String storyId,
  required int number,
  required String title,
  Value<String> summary,
  Value<String> userIdea,
  Value<String> status,
  Value<String?> projectId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$EpisodesTableUpdateCompanionBuilder = EpisodesCompanion Function({
  Value<String> id,
  Value<String> storyId,
  Value<int> number,
  Value<String> title,
  Value<String> summary,
  Value<String> userIdea,
  Value<String> status,
  Value<String?> projectId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$EpisodesTableReferences
    extends BaseReferences<_$AppDatabase, $EpisodesTable, Episode> {
  $$EpisodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoriesTable _storyIdTable(_$AppDatabase db) =>
      db.stories.createAlias('episodes__story_id__stories__id');

  $$StoriesTableProcessedTableManager get storyId {
    final $_column = $_itemColumn<String>('story_id')!;

    final manager = $$StoriesTableTableManager(
      $_db,
      $_db.stories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EpisodesTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userIdea => $composableBuilder(
    column: $table.userIdea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$StoriesTableFilterComposer get storyId {
    final $$StoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storyId,
      referencedTable: $db.stories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoriesTableFilterComposer(
            $db: $db,
            $table: $db.stories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodesTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userIdea => $composableBuilder(
    column: $table.userIdea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoriesTableOrderingComposer get storyId {
    final $$StoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storyId,
      referencedTable: $db.stories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoriesTableOrderingComposer(
            $db: $db,
            $table: $db.stories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodesTable> {
  $$EpisodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get userIdea =>
      $composableBuilder(column: $table.userIdea, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$StoriesTableAnnotationComposer get storyId {
    final $$StoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storyId,
      referencedTable: $db.stories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.stories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpisodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodesTable,
          Episode,
          $$EpisodesTableFilterComposer,
          $$EpisodesTableOrderingComposer,
          $$EpisodesTableAnnotationComposer,
          $$EpisodesTableCreateCompanionBuilder,
          $$EpisodesTableUpdateCompanionBuilder,
          (Episode, $$EpisodesTableReferences),
          Episode,
          PrefetchHooks Function({bool storyId})
        > {
  $$EpisodesTableTableManager(_$AppDatabase db, $EpisodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpisodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storyId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> userIdea = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodesCompanion(
                id: id,
                storyId: storyId,
                number: number,
                title: title,
                summary: summary,
                userIdea: userIdea,
                status: status,
                projectId: projectId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storyId,
                required int number,
                required String title,
                Value<String> summary = const Value.absent(),
                Value<String> userIdea = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EpisodesCompanion.insert(
                id: id,
                storyId: storyId,
                number: number,
                title: title,
                summary: summary,
                userIdea: userIdea,
                status: status,
                projectId: projectId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpisodesTable, Episode>(table),
                  $$EpisodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (storyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storyId,
                        referencedTable: $$EpisodesTableReferences
                            ._storyIdTable(db),
                        referencedColumn: $$EpisodesTableReferences
                            ._storyIdTable(db)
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
        ),
      );
}

typedef $$EpisodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodesTable,
      Episode,
      $$EpisodesTableFilterComposer,
      $$EpisodesTableOrderingComposer,
      $$EpisodesTableAnnotationComposer,
      $$EpisodesTableCreateCompanionBuilder,
      $$EpisodesTableUpdateCompanionBuilder,
      (Episode, $$EpisodesTableReferences),
      Episode,
      PrefetchHooks Function({bool storyId})
    >;
typedef $$ProjectsTableCreateCompanionBuilder = ProjectsCompanion Function({
  required String id,
  required String title,
  required String contentType,
  Value<String?> storyId,
  Value<String?> episodeId,
  Value<String> language,
  Value<String> userIdea,
  Value<String> optionsJson,
  required int targetDurationSec,
  Value<String> aspect,
  Value<int> quality,
  Value<String> status,
  Value<String?> scriptJson,
  Value<String> renderJson,
  Value<String?> videoKind,
  Value<String?> finalVideoPath,
  Value<String?> thumbnailPath,
  Value<String?> srtPath,
  Value<double?> finalDurationSec,
  Value<String?> metadataJson,
  Value<String?> lastError,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ProjectsTableUpdateCompanionBuilder = ProjectsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> contentType,
  Value<String?> storyId,
  Value<String?> episodeId,
  Value<String> language,
  Value<String> userIdea,
  Value<String> optionsJson,
  Value<int> targetDurationSec,
  Value<String> aspect,
  Value<int> quality,
  Value<String> status,
  Value<String?> scriptJson,
  Value<String> renderJson,
  Value<String?> videoKind,
  Value<String?> finalVideoPath,
  Value<String?> thumbnailPath,
  Value<String?> srtPath,
  Value<double?> finalDurationSec,
  Value<String?> metadataJson,
  Value<String?> lastError,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$ProjectsTableReferences
    extends BaseReferences<_$AppDatabase, $ProjectsTable, Project> {
  $$ProjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ScenesTable, List<Scene>> _scenesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.scenes,
    aliasName: 'projects__id__scenes__project_id',
  );

  $$ScenesTableProcessedTableManager get scenesRefs {
    final manager = $$ScenesTableTableManager(
      $_db,
      $_db.scenes,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_scenesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$JobsTable, List<Job>> _jobsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.jobs,
    aliasName: 'projects__id__jobs__project_id',
  );

  $$JobsTableProcessedTableManager get jobsRefs {
    final manager = $$JobsTableTableManager(
      $_db,
      $_db.jobs,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_jobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PublishRecordsTable, List<PublishRecord>>
  _publishRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.publishRecords,
    aliasName: 'projects__id__publish_records__project_id',
  );

  $$PublishRecordsTableProcessedTableManager get publishRecordsRefs {
    final manager = $$PublishRecordsTableTableManager(
      $_db,
      $_db.publishRecords,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_publishRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userIdea => $composableBuilder(
    column: $table.userIdea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aspect => $composableBuilder(
    column: $table.aspect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scriptJson => $composableBuilder(
    column: $table.scriptJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get renderJson => $composableBuilder(
    column: $table.renderJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoKind => $composableBuilder(
    column: $table.videoKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalVideoPath => $composableBuilder(
    column: $table.finalVideoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get srtPath => $composableBuilder(
    column: $table.srtPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get finalDurationSec => $composableBuilder(
    column: $table.finalDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> scenesRefs(
    Expression<bool> Function($$ScenesTableFilterComposer f) f,
  ) {
    final $$ScenesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scenes,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenesTableFilterComposer(
            $db: $db,
            $table: $db.scenes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> jobsRefs(
    Expression<bool> Function($$JobsTableFilterComposer f) f,
  ) {
    final $$JobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableFilterComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> publishRecordsRefs(
    Expression<bool> Function($$PublishRecordsTableFilterComposer f) f,
  ) {
    final $$PublishRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.publishRecords,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PublishRecordsTableFilterComposer(
            $db: $db,
            $table: $db.publishRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storyId => $composableBuilder(
    column: $table.storyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userIdea => $composableBuilder(
    column: $table.userIdea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aspect => $composableBuilder(
    column: $table.aspect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scriptJson => $composableBuilder(
    column: $table.scriptJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renderJson => $composableBuilder(
    column: $table.renderJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoKind => $composableBuilder(
    column: $table.videoKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalVideoPath => $composableBuilder(
    column: $table.finalVideoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get srtPath => $composableBuilder(
    column: $table.srtPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get finalDurationSec => $composableBuilder(
    column: $table.finalDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storyId =>
      $composableBuilder(column: $table.storyId, builder: (column) => column);

  GeneratedColumn<String> get episodeId =>
      $composableBuilder(column: $table.episodeId, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get userIdea =>
      $composableBuilder(column: $table.userIdea, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetDurationSec => $composableBuilder(
    column: $table.targetDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aspect =>
      $composableBuilder(column: $table.aspect, builder: (column) => column);

  GeneratedColumn<int> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get scriptJson => $composableBuilder(
    column: $table.scriptJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get renderJson => $composableBuilder(
    column: $table.renderJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoKind =>
      $composableBuilder(column: $table.videoKind, builder: (column) => column);

  GeneratedColumn<String> get finalVideoPath => $composableBuilder(
    column: $table.finalVideoPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get srtPath =>
      $composableBuilder(column: $table.srtPath, builder: (column) => column);

  GeneratedColumn<double> get finalDurationSec => $composableBuilder(
    column: $table.finalDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> scenesRefs<T extends Object>(
    Expression<T> Function($$ScenesTableAnnotationComposer a) f,
  ) {
    final $$ScenesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scenes,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScenesTableAnnotationComposer(
            $db: $db,
            $table: $db.scenes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> jobsRefs<T extends Object>(
    Expression<T> Function($$JobsTableAnnotationComposer a) f,
  ) {
    final $$JobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.jobs,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JobsTableAnnotationComposer(
            $db: $db,
            $table: $db.jobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> publishRecordsRefs<T extends Object>(
    Expression<T> Function($$PublishRecordsTableAnnotationComposer a) f,
  ) {
    final $$PublishRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.publishRecords,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PublishRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.publishRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectsTable,
          Project,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (Project, $$ProjectsTableReferences),
          Project,
          PrefetchHooks Function({
            bool scenesRefs,
            bool jobsRefs,
            bool publishRecordsRefs,
          })
        > {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<String?> storyId = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> userIdea = const Value.absent(),
                Value<String> optionsJson = const Value.absent(),
                Value<int> targetDurationSec = const Value.absent(),
                Value<String> aspect = const Value.absent(),
                Value<int> quality = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> scriptJson = const Value.absent(),
                Value<String> renderJson = const Value.absent(),
                Value<String?> videoKind = const Value.absent(),
                Value<String?> finalVideoPath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String?> srtPath = const Value.absent(),
                Value<double?> finalDurationSec = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                title: title,
                contentType: contentType,
                storyId: storyId,
                episodeId: episodeId,
                language: language,
                userIdea: userIdea,
                optionsJson: optionsJson,
                targetDurationSec: targetDurationSec,
                aspect: aspect,
                quality: quality,
                status: status,
                scriptJson: scriptJson,
                renderJson: renderJson,
                videoKind: videoKind,
                finalVideoPath: finalVideoPath,
                thumbnailPath: thumbnailPath,
                srtPath: srtPath,
                finalDurationSec: finalDurationSec,
                metadataJson: metadataJson,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String contentType,
                Value<String?> storyId = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> userIdea = const Value.absent(),
                Value<String> optionsJson = const Value.absent(),
                required int targetDurationSec,
                Value<String> aspect = const Value.absent(),
                Value<int> quality = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> scriptJson = const Value.absent(),
                Value<String> renderJson = const Value.absent(),
                Value<String?> videoKind = const Value.absent(),
                Value<String?> finalVideoPath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String?> srtPath = const Value.absent(),
                Value<double?> finalDurationSec = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                title: title,
                contentType: contentType,
                storyId: storyId,
                episodeId: episodeId,
                language: language,
                userIdea: userIdea,
                optionsJson: optionsJson,
                targetDurationSec: targetDurationSec,
                aspect: aspect,
                quality: quality,
                status: status,
                scriptJson: scriptJson,
                renderJson: renderJson,
                videoKind: videoKind,
                finalVideoPath: finalVideoPath,
                thumbnailPath: thumbnailPath,
                srtPath: srtPath,
                finalDurationSec: finalDurationSec,
                metadataJson: metadataJson,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjectsTable, Project>(table),
                  $$ProjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                scenesRefs = false,
                jobsRefs = false,
                publishRecordsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scenesRefs) db.scenes,
                    if (jobsRefs) db.jobs,
                    if (publishRecordsRefs) db.publishRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scenesRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Scene,
                          $ScenesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._scenesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).scenesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (jobsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          Job,
                          $JobsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._jobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(db, table, p0).jobsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (publishRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Project,
                          $ProjectsTable,
                          PublishRecord,
                          $PublishRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences
                              ._publishRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(
                                db,
                                table,
                                p0,
                              ).publishRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectsTable,
      Project,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (Project, $$ProjectsTableReferences),
      Project,
      PrefetchHooks Function({
        bool scenesRefs,
        bool jobsRefs,
        bool publishRecordsRefs,
      })
    >;
typedef $$ScenesTableCreateCompanionBuilder = ScenesCompanion Function({
  required String id,
  required String projectId,
  required int position,
  required String narration,
  Value<String> dialogueJson,
  Value<String> visualPrompt,
  Value<String> caption,
  Value<String> shotsJson,
  Value<String> charactersJson,
  Value<String> shotImagesJson,
  Value<double?> durationOverrideSec,
  Value<String?> imagePath,
  Value<String> imageStatus,
  Value<String?> imageSource,
  Value<String?> audioPath,
  Value<String> audioStatus,
  Value<bool> userAudio,
  Value<double?> audioDurationSec,
  Value<String?> clipPath,
  Value<String> clipStatus,
  Value<String?> aiClipPath,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$ScenesTableUpdateCompanionBuilder = ScenesCompanion Function({
  Value<String> id,
  Value<String> projectId,
  Value<int> position,
  Value<String> narration,
  Value<String> dialogueJson,
  Value<String> visualPrompt,
  Value<String> caption,
  Value<String> shotsJson,
  Value<String> charactersJson,
  Value<String> shotImagesJson,
  Value<double?> durationOverrideSec,
  Value<String?> imagePath,
  Value<String> imageStatus,
  Value<String?> imageSource,
  Value<String?> audioPath,
  Value<String> audioStatus,
  Value<bool> userAudio,
  Value<double?> audioDurationSec,
  Value<String?> clipPath,
  Value<String> clipStatus,
  Value<String?> aiClipPath,
  Value<String?> lastError,
  Value<int> rowid,
});

final class $$ScenesTableReferences
    extends BaseReferences<_$AppDatabase, $ScenesTable, Scene> {
  $$ScenesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('scenes__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScenesTableFilterComposer
    extends Composer<_$AppDatabase, $ScenesTable> {
  $$ScenesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get narration => $composableBuilder(
    column: $table.narration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dialogueJson => $composableBuilder(
    column: $table.dialogueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visualPrompt => $composableBuilder(
    column: $table.visualPrompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shotsJson => $composableBuilder(
    column: $table.shotsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get charactersJson => $composableBuilder(
    column: $table.charactersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shotImagesJson => $composableBuilder(
    column: $table.shotImagesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get durationOverrideSec => $composableBuilder(
    column: $table.durationOverrideSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageStatus => $composableBuilder(
    column: $table.imageStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageSource => $composableBuilder(
    column: $table.imageSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioStatus => $composableBuilder(
    column: $table.audioStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get userAudio => $composableBuilder(
    column: $table.userAudio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get audioDurationSec => $composableBuilder(
    column: $table.audioDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clipPath => $composableBuilder(
    column: $table.clipPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clipStatus => $composableBuilder(
    column: $table.clipStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiClipPath => $composableBuilder(
    column: $table.aiClipPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScenesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScenesTable> {
  $$ScenesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get narration => $composableBuilder(
    column: $table.narration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dialogueJson => $composableBuilder(
    column: $table.dialogueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visualPrompt => $composableBuilder(
    column: $table.visualPrompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shotsJson => $composableBuilder(
    column: $table.shotsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get charactersJson => $composableBuilder(
    column: $table.charactersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shotImagesJson => $composableBuilder(
    column: $table.shotImagesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get durationOverrideSec => $composableBuilder(
    column: $table.durationOverrideSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageStatus => $composableBuilder(
    column: $table.imageStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageSource => $composableBuilder(
    column: $table.imageSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioStatus => $composableBuilder(
    column: $table.audioStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get userAudio => $composableBuilder(
    column: $table.userAudio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get audioDurationSec => $composableBuilder(
    column: $table.audioDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clipPath => $composableBuilder(
    column: $table.clipPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clipStatus => $composableBuilder(
    column: $table.clipStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiClipPath => $composableBuilder(
    column: $table.aiClipPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScenesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScenesTable> {
  $$ScenesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get narration =>
      $composableBuilder(column: $table.narration, builder: (column) => column);

  GeneratedColumn<String> get dialogueJson => $composableBuilder(
    column: $table.dialogueJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visualPrompt => $composableBuilder(
    column: $table.visualPrompt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<String> get shotsJson =>
      $composableBuilder(column: $table.shotsJson, builder: (column) => column);

  GeneratedColumn<String> get charactersJson => $composableBuilder(
    column: $table.charactersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shotImagesJson => $composableBuilder(
    column: $table.shotImagesJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get durationOverrideSec => $composableBuilder(
    column: $table.durationOverrideSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get imageStatus => $composableBuilder(
    column: $table.imageStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageSource => $composableBuilder(
    column: $table.imageSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<String> get audioStatus => $composableBuilder(
    column: $table.audioStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get userAudio =>
      $composableBuilder(column: $table.userAudio, builder: (column) => column);

  GeneratedColumn<double> get audioDurationSec => $composableBuilder(
    column: $table.audioDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clipPath =>
      $composableBuilder(column: $table.clipPath, builder: (column) => column);

  GeneratedColumn<String> get clipStatus => $composableBuilder(
    column: $table.clipStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiClipPath => $composableBuilder(
    column: $table.aiClipPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScenesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScenesTable,
          Scene,
          $$ScenesTableFilterComposer,
          $$ScenesTableOrderingComposer,
          $$ScenesTableAnnotationComposer,
          $$ScenesTableCreateCompanionBuilder,
          $$ScenesTableUpdateCompanionBuilder,
          (Scene, $$ScenesTableReferences),
          Scene,
          PrefetchHooks Function({bool projectId})
        > {
  $$ScenesTableTableManager(_$AppDatabase db, $ScenesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScenesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScenesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScenesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> narration = const Value.absent(),
                Value<String> dialogueJson = const Value.absent(),
                Value<String> visualPrompt = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<String> shotsJson = const Value.absent(),
                Value<String> charactersJson = const Value.absent(),
                Value<String> shotImagesJson = const Value.absent(),
                Value<double?> durationOverrideSec = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String> imageStatus = const Value.absent(),
                Value<String?> imageSource = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String> audioStatus = const Value.absent(),
                Value<bool> userAudio = const Value.absent(),
                Value<double?> audioDurationSec = const Value.absent(),
                Value<String?> clipPath = const Value.absent(),
                Value<String> clipStatus = const Value.absent(),
                Value<String?> aiClipPath = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScenesCompanion(
                id: id,
                projectId: projectId,
                position: position,
                narration: narration,
                dialogueJson: dialogueJson,
                visualPrompt: visualPrompt,
                caption: caption,
                shotsJson: shotsJson,
                charactersJson: charactersJson,
                shotImagesJson: shotImagesJson,
                durationOverrideSec: durationOverrideSec,
                imagePath: imagePath,
                imageStatus: imageStatus,
                imageSource: imageSource,
                audioPath: audioPath,
                audioStatus: audioStatus,
                userAudio: userAudio,
                audioDurationSec: audioDurationSec,
                clipPath: clipPath,
                clipStatus: clipStatus,
                aiClipPath: aiClipPath,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required int position,
                required String narration,
                Value<String> dialogueJson = const Value.absent(),
                Value<String> visualPrompt = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<String> shotsJson = const Value.absent(),
                Value<String> charactersJson = const Value.absent(),
                Value<String> shotImagesJson = const Value.absent(),
                Value<double?> durationOverrideSec = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String> imageStatus = const Value.absent(),
                Value<String?> imageSource = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String> audioStatus = const Value.absent(),
                Value<bool> userAudio = const Value.absent(),
                Value<double?> audioDurationSec = const Value.absent(),
                Value<String?> clipPath = const Value.absent(),
                Value<String> clipStatus = const Value.absent(),
                Value<String?> aiClipPath = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScenesCompanion.insert(
                id: id,
                projectId: projectId,
                position: position,
                narration: narration,
                dialogueJson: dialogueJson,
                visualPrompt: visualPrompt,
                caption: caption,
                shotsJson: shotsJson,
                charactersJson: charactersJson,
                shotImagesJson: shotImagesJson,
                durationOverrideSec: durationOverrideSec,
                imagePath: imagePath,
                imageStatus: imageStatus,
                imageSource: imageSource,
                audioPath: audioPath,
                audioStatus: audioStatus,
                userAudio: userAudio,
                audioDurationSec: audioDurationSec,
                clipPath: clipPath,
                clipStatus: clipStatus,
                aiClipPath: aiClipPath,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScenesTable, Scene>(table),
                  $$ScenesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$ScenesTableReferences
                            ._projectIdTable(db),
                        referencedColumn: $$ScenesTableReferences
                            ._projectIdTable(db)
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
        ),
      );
}

typedef $$ScenesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScenesTable,
      Scene,
      $$ScenesTableFilterComposer,
      $$ScenesTableOrderingComposer,
      $$ScenesTableAnnotationComposer,
      $$ScenesTableCreateCompanionBuilder,
      $$ScenesTableUpdateCompanionBuilder,
      (Scene, $$ScenesTableReferences),
      Scene,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$JobsTableCreateCompanionBuilder = JobsCompanion Function({
  required String id,
  required String projectId,
  required String type,
  required String status,
  Value<String> step,
  Value<double> progress,
  Value<String> message,
  Value<String?> error,
  Value<int> attempts,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$JobsTableUpdateCompanionBuilder = JobsCompanion Function({
  Value<String> id,
  Value<String> projectId,
  Value<String> type,
  Value<String> status,
  Value<String> step,
  Value<double> progress,
  Value<String> message,
  Value<String?> error,
  Value<int> attempts,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$JobsTableReferences
    extends BaseReferences<_$AppDatabase, $JobsTable, Job> {
  $$JobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('jobs__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$JobsTableFilterComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableOrderingComposer extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JobsTable> {
  $$JobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobsTable,
          Job,
          $$JobsTableFilterComposer,
          $$JobsTableOrderingComposer,
          $$JobsTableAnnotationComposer,
          $$JobsTableCreateCompanionBuilder,
          $$JobsTableUpdateCompanionBuilder,
          (Job, $$JobsTableReferences),
          Job,
          PrefetchHooks Function({bool projectId})
        > {
  $$JobsTableTableManager(_$AppDatabase db, $JobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> step = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobsCompanion(
                id: id,
                projectId: projectId,
                type: type,
                status: status,
                step: step,
                progress: progress,
                message: message,
                error: error,
                attempts: attempts,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String type,
                required String status,
                Value<String> step = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => JobsCompanion.insert(
                id: id,
                projectId: projectId,
                type: type,
                status: status,
                step: step,
                progress: progress,
                message: message,
                error: error,
                attempts: attempts,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JobsTable, Job>(table),
                  $$JobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$JobsTableReferences._projectIdTable(
                          db,
                        ),
                        referencedColumn: $$JobsTableReferences
                            ._projectIdTable(db)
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
        ),
      );
}

typedef $$JobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobsTable,
      Job,
      $$JobsTableFilterComposer,
      $$JobsTableOrderingComposer,
      $$JobsTableAnnotationComposer,
      $$JobsTableCreateCompanionBuilder,
      $$JobsTableUpdateCompanionBuilder,
      (Job, $$JobsTableReferences),
      Job,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$PublishRecordsTableCreateCompanionBuilder =
    PublishRecordsCompanion Function({
      required String id,
      required String projectId,
      required String platform,
      required String status,
      Value<String?> remoteId,
      Value<String?> url,
      Value<String?> visibility,
      Value<String?> message,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PublishRecordsTableUpdateCompanionBuilder =
    PublishRecordsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> platform,
      Value<String> status,
      Value<String?> remoteId,
      Value<String?> url,
      Value<String?> visibility,
      Value<String?> message,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PublishRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $PublishRecordsTable, PublishRecord> {
  $$PublishRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('publish_records__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PublishRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PublishRecordsTable> {
  $$PublishRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PublishRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PublishRecordsTable> {
  $$PublishRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PublishRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PublishRecordsTable> {
  $$PublishRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PublishRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PublishRecordsTable,
          PublishRecord,
          $$PublishRecordsTableFilterComposer,
          $$PublishRecordsTableOrderingComposer,
          $$PublishRecordsTableAnnotationComposer,
          $$PublishRecordsTableCreateCompanionBuilder,
          $$PublishRecordsTableUpdateCompanionBuilder,
          (PublishRecord, $$PublishRecordsTableReferences),
          PublishRecord,
          PrefetchHooks Function({bool projectId})
        > {
  $$PublishRecordsTableTableManager(
    _$AppDatabase db,
    $PublishRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PublishRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PublishRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PublishRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> visibility = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PublishRecordsCompanion(
                id: id,
                projectId: projectId,
                platform: platform,
                status: status,
                remoteId: remoteId,
                url: url,
                visibility: visibility,
                message: message,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String platform,
                required String status,
                Value<String?> remoteId = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> visibility = const Value.absent(),
                Value<String?> message = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PublishRecordsCompanion.insert(
                id: id,
                projectId: projectId,
                platform: platform,
                status: status,
                remoteId: remoteId,
                url: url,
                visibility: visibility,
                message: message,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PublishRecordsTable, PublishRecord>(table),
                  $$PublishRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$PublishRecordsTableReferences
                            ._projectIdTable(db),
                        referencedColumn: $$PublishRecordsTableReferences
                            ._projectIdTable(db)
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
        ),
      );
}

typedef $$PublishRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PublishRecordsTable,
      PublishRecord,
      $$PublishRecordsTableFilterComposer,
      $$PublishRecordsTableOrderingComposer,
      $$PublishRecordsTableAnnotationComposer,
      $$PublishRecordsTableCreateCompanionBuilder,
      $$PublishRecordsTableUpdateCompanionBuilder,
      (PublishRecord, $$PublishRecordsTableReferences),
      PublishRecord,
      PrefetchHooks Function({bool projectId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoriesTableTableManager get stories =>
      $$StoriesTableTableManager(_db, _db.stories);
  $$EpisodesTableTableManager get episodes =>
      $$EpisodesTableTableManager(_db, _db.episodes);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$ScenesTableTableManager get scenes =>
      $$ScenesTableTableManager(_db, _db.scenes);
  $$JobsTableTableManager get jobs => $$JobsTableTableManager(_db, _db.jobs);
  $$PublishRecordsTableTableManager get publishRecords =>
      $$PublishRecordsTableTableManager(_db, _db.publishRecords);
}
