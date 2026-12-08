// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_db.dart';

// ignore_for_file: type=lint
class $PendingLogsTable extends PendingLogs
    with TableInfo<$PendingLogsTable, PendingLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<int> kcal = GeneratedColumn<int>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<int> carbs = GeneratedColumn<int>(
    'carbs',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMeta = const VerificationMeta('fat');
  @override
  late final GeneratedColumn<int> fat = GeneratedColumn<int>(
    'fat',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMeta = const VerificationMeta(
    'protein',
  );
  @override
  late final GeneratedColumn<int> protein = GeneratedColumn<int>(
    'protein',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    kind,
    photoPath,
    content,
    status,
    kcal,
    carbs,
    fat,
    protein,
    updatedAt,
    dirty,
    retryCount,
    serverId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['text']!, _contentMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('carbs')) {
      context.handle(
        _carbsMeta,
        carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta),
      );
    }
    if (data.containsKey('fat')) {
      context.handle(
        _fatMeta,
        fat.isAcceptableOrUnknown(data['fat']!, _fatMeta),
      );
    }
    if (data.containsKey('protein')) {
      context.handle(
        _proteinMeta,
        protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal'],
      ),
      carbs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carbs'],
      ),
      fat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fat'],
      ),
      protein: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
    );
  }

  @override
  $PendingLogsTable createAlias(String alias) {
    return $PendingLogsTable(attachedDatabase, alias);
  }
}

class PendingLog extends DataClass implements Insertable<PendingLog> {
  final String id;
  final String createdAt;
  final String kind;
  final String? photoPath;
  final String? content;
  final String status;
  final int? kcal;
  final int? carbs;
  final int? fat;
  final int? protein;
  final String updatedAt;
  final bool dirty;
  final int retryCount;
  final String? serverId;
  const PendingLog({
    required this.id,
    required this.createdAt,
    required this.kind,
    this.photoPath,
    this.content,
    required this.status,
    this.kcal,
    this.carbs,
    this.fat,
    this.protein,
    required this.updatedAt,
    required this.dirty,
    required this.retryCount,
    this.serverId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<String>(createdAt);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || content != null) {
      map['text'] = Variable<String>(content);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<int>(kcal);
    }
    if (!nullToAbsent || carbs != null) {
      map['carbs'] = Variable<int>(carbs);
    }
    if (!nullToAbsent || fat != null) {
      map['fat'] = Variable<int>(fat);
    }
    if (!nullToAbsent || protein != null) {
      map['protein'] = Variable<int>(protein);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    return map;
  }

  PendingLogsCompanion toCompanion(bool nullToAbsent) {
    return PendingLogsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      kind: Value(kind),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      status: Value(status),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      carbs: carbs == null && nullToAbsent
          ? const Value.absent()
          : Value(carbs),
      fat: fat == null && nullToAbsent ? const Value.absent() : Value(fat),
      protein: protein == null && nullToAbsent
          ? const Value.absent()
          : Value(protein),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
      retryCount: Value(retryCount),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
    );
  }

  factory PendingLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingLog(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      kind: serializer.fromJson<String>(json['kind']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      content: serializer.fromJson<String?>(json['content']),
      status: serializer.fromJson<String>(json['status']),
      kcal: serializer.fromJson<int?>(json['kcal']),
      carbs: serializer.fromJson<int?>(json['carbs']),
      fat: serializer.fromJson<int?>(json['fat']),
      protein: serializer.fromJson<int?>(json['protein']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      serverId: serializer.fromJson<String?>(json['serverId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<String>(createdAt),
      'kind': serializer.toJson<String>(kind),
      'photoPath': serializer.toJson<String?>(photoPath),
      'content': serializer.toJson<String?>(content),
      'status': serializer.toJson<String>(status),
      'kcal': serializer.toJson<int?>(kcal),
      'carbs': serializer.toJson<int?>(carbs),
      'fat': serializer.toJson<int?>(fat),
      'protein': serializer.toJson<int?>(protein),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
      'retryCount': serializer.toJson<int>(retryCount),
      'serverId': serializer.toJson<String?>(serverId),
    };
  }

  PendingLog copyWith({
    String? id,
    String? createdAt,
    String? kind,
    Value<String?> photoPath = const Value.absent(),
    Value<String?> content = const Value.absent(),
    String? status,
    Value<int?> kcal = const Value.absent(),
    Value<int?> carbs = const Value.absent(),
    Value<int?> fat = const Value.absent(),
    Value<int?> protein = const Value.absent(),
    String? updatedAt,
    bool? dirty,
    int? retryCount,
    Value<String?> serverId = const Value.absent(),
  }) => PendingLog(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    kind: kind ?? this.kind,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    content: content.present ? content.value : this.content,
    status: status ?? this.status,
    kcal: kcal.present ? kcal.value : this.kcal,
    carbs: carbs.present ? carbs.value : this.carbs,
    fat: fat.present ? fat.value : this.fat,
    protein: protein.present ? protein.value : this.protein,
    updatedAt: updatedAt ?? this.updatedAt,
    dirty: dirty ?? this.dirty,
    retryCount: retryCount ?? this.retryCount,
    serverId: serverId.present ? serverId.value : this.serverId,
  );
  PendingLog copyWithCompanion(PendingLogsCompanion data) {
    return PendingLog(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      content: data.content.present ? data.content.value : this.content,
      status: data.status.present ? data.status.value : this.status,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fat: data.fat.present ? data.fat.value : this.fat,
      protein: data.protein.present ? data.protein.value : this.protein,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingLog(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('kind: $kind, ')
          ..write('photoPath: $photoPath, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('kcal: $kcal, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('protein: $protein, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('retryCount: $retryCount, ')
          ..write('serverId: $serverId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    kind,
    photoPath,
    content,
    status,
    kcal,
    carbs,
    fat,
    protein,
    updatedAt,
    dirty,
    retryCount,
    serverId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingLog &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.kind == this.kind &&
          other.photoPath == this.photoPath &&
          other.content == this.content &&
          other.status == this.status &&
          other.kcal == this.kcal &&
          other.carbs == this.carbs &&
          other.fat == this.fat &&
          other.protein == this.protein &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty &&
          other.retryCount == this.retryCount &&
          other.serverId == this.serverId);
}

class PendingLogsCompanion extends UpdateCompanion<PendingLog> {
  final Value<String> id;
  final Value<String> createdAt;
  final Value<String> kind;
  final Value<String?> photoPath;
  final Value<String?> content;
  final Value<String> status;
  final Value<int?> kcal;
  final Value<int?> carbs;
  final Value<int?> fat;
  final Value<int?> protein;
  final Value<String> updatedAt;
  final Value<bool> dirty;
  final Value<int> retryCount;
  final Value<String?> serverId;
  final Value<int> rowid;
  const PendingLogsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.content = const Value.absent(),
    this.status = const Value.absent(),
    this.kcal = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.protein = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.serverId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingLogsCompanion.insert({
    required String id,
    required String createdAt,
    required String kind,
    this.photoPath = const Value.absent(),
    this.content = const Value.absent(),
    required String status,
    this.kcal = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fat = const Value.absent(),
    this.protein = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.serverId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       kind = Value(kind),
       status = Value(status);
  static Insertable<PendingLog> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? kind,
    Expression<String>? photoPath,
    Expression<String>? content,
    Expression<String>? status,
    Expression<int>? kcal,
    Expression<int>? carbs,
    Expression<int>? fat,
    Expression<int>? protein,
    Expression<String>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? retryCount,
    Expression<String>? serverId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (kind != null) 'kind': kind,
      if (photoPath != null) 'photo_path': photoPath,
      if (content != null) 'text': content,
      if (status != null) 'status': status,
      if (kcal != null) 'kcal': kcal,
      if (carbs != null) 'carbs': carbs,
      if (fat != null) 'fat': fat,
      if (protein != null) 'protein': protein,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (retryCount != null) 'retry_count': retryCount,
      if (serverId != null) 'server_id': serverId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? createdAt,
    Value<String>? kind,
    Value<String?>? photoPath,
    Value<String?>? content,
    Value<String>? status,
    Value<int?>? kcal,
    Value<int?>? carbs,
    Value<int?>? fat,
    Value<int?>? protein,
    Value<String>? updatedAt,
    Value<bool>? dirty,
    Value<int>? retryCount,
    Value<String?>? serverId,
    Value<int>? rowid,
  }) {
    return PendingLogsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      kind: kind ?? this.kind,
      photoPath: photoPath ?? this.photoPath,
      content: content ?? this.content,
      status: status ?? this.status,
      kcal: kcal ?? this.kcal,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      protein: protein ?? this.protein,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      retryCount: retryCount ?? this.retryCount,
      serverId: serverId ?? this.serverId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (content.present) {
      map['text'] = Variable<String>(content.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<int>(kcal.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<int>(carbs.value);
    }
    if (fat.present) {
      map['fat'] = Variable<int>(fat.value);
    }
    if (protein.present) {
      map['protein'] = Variable<int>(protein.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingLogsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('kind: $kind, ')
          ..write('photoPath: $photoPath, ')
          ..write('content: $content, ')
          ..write('status: $status, ')
          ..write('kcal: $kcal, ')
          ..write('carbs: $carbs, ')
          ..write('fat: $fat, ')
          ..write('protein: $protein, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('retryCount: $retryCount, ')
          ..write('serverId: $serverId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $PendingLogsTable pendingLogs = $PendingLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [pendingLogs];
}

typedef $$PendingLogsTableCreateCompanionBuilder =
    PendingLogsCompanion Function({
      required String id,
      required String createdAt,
      required String kind,
      Value<String?> photoPath,
      Value<String?> content,
      required String status,
      Value<int?> kcal,
      Value<int?> carbs,
      Value<int?> fat,
      Value<int?> protein,
      Value<String> updatedAt,
      Value<bool> dirty,
      Value<int> retryCount,
      Value<String?> serverId,
      Value<int> rowid,
    });
typedef $$PendingLogsTableUpdateCompanionBuilder =
    PendingLogsCompanion Function({
      Value<String> id,
      Value<String> createdAt,
      Value<String> kind,
      Value<String?> photoPath,
      Value<String?> content,
      Value<String> status,
      Value<int?> kcal,
      Value<int?> carbs,
      Value<int?> fat,
      Value<int?> protein,
      Value<String> updatedAt,
      Value<bool> dirty,
      Value<int> retryCount,
      Value<String?> serverId,
      Value<int> rowid,
    });

class $$PendingLogsTableFilterComposer
    extends Composer<_$AppDb, $PendingLogsTable> {
  $$PendingLogsTableFilterComposer({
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

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingLogsTableOrderingComposer
    extends Composer<_$AppDb, $PendingLogsTable> {
  $$PendingLogsTableOrderingComposer({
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

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbs => $composableBuilder(
    column: $table.carbs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fat => $composableBuilder(
    column: $table.fat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get protein => $composableBuilder(
    column: $table.protein,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingLogsTableAnnotationComposer
    extends Composer<_$AppDb, $PendingLogsTable> {
  $$PendingLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<int> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<int> get fat =>
      $composableBuilder(column: $table.fat, builder: (column) => column);

  GeneratedColumn<int> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);
}

class $$PendingLogsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $PendingLogsTable,
          PendingLog,
          $$PendingLogsTableFilterComposer,
          $$PendingLogsTableOrderingComposer,
          $$PendingLogsTableAnnotationComposer,
          $$PendingLogsTableCreateCompanionBuilder,
          $$PendingLogsTableUpdateCompanionBuilder,
          (PendingLog, BaseReferences<_$AppDb, $PendingLogsTable, PendingLog>),
          PendingLog,
          PrefetchHooks Function()
        > {
  $$PendingLogsTableTableManager(_$AppDb db, $PendingLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> kcal = const Value.absent(),
                Value<int?> carbs = const Value.absent(),
                Value<int?> fat = const Value.absent(),
                Value<int?> protein = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingLogsCompanion(
                id: id,
                createdAt: createdAt,
                kind: kind,
                photoPath: photoPath,
                content: content,
                status: status,
                kcal: kcal,
                carbs: carbs,
                fat: fat,
                protein: protein,
                updatedAt: updatedAt,
                dirty: dirty,
                retryCount: retryCount,
                serverId: serverId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String createdAt,
                required String kind,
                Value<String?> photoPath = const Value.absent(),
                Value<String?> content = const Value.absent(),
                required String status,
                Value<int?> kcal = const Value.absent(),
                Value<int?> carbs = const Value.absent(),
                Value<int?> fat = const Value.absent(),
                Value<int?> protein = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingLogsCompanion.insert(
                id: id,
                createdAt: createdAt,
                kind: kind,
                photoPath: photoPath,
                content: content,
                status: status,
                kcal: kcal,
                carbs: carbs,
                fat: fat,
                protein: protein,
                updatedAt: updatedAt,
                dirty: dirty,
                retryCount: retryCount,
                serverId: serverId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $PendingLogsTable,
      PendingLog,
      $$PendingLogsTableFilterComposer,
      $$PendingLogsTableOrderingComposer,
      $$PendingLogsTableAnnotationComposer,
      $$PendingLogsTableCreateCompanionBuilder,
      $$PendingLogsTableUpdateCompanionBuilder,
      (PendingLog, BaseReferences<_$AppDb, $PendingLogsTable, PendingLog>),
      PendingLog,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$PendingLogsTableTableManager get pendingLogs =>
      $$PendingLogsTableTableManager(_db, _db.pendingLogs);
}
