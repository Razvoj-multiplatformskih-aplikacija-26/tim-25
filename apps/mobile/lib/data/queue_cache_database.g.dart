// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'queue_cache_database.dart';

// ignore_for_file: type=lint
class $CachedQueuesTable extends CachedQueues
    with TableInfo<$CachedQueuesTable, CachedQueue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedQueuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _namespaceMeta = const VerificationMeta(
    'namespace',
  );
  @override
  late final GeneratedColumn<String> namespace = GeneratedColumn<String>(
    'namespace',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta(
    'refreshedAt',
  );
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    namespace,
    userId,
    payload,
    refreshedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_queues';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedQueue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('namespace')) {
      context.handle(
        _namespaceMeta,
        namespace.isAcceptableOrUnknown(data['namespace']!, _namespaceMeta),
      );
    } else if (isInserting) {
      context.missing(_namespaceMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(
        _refreshedAtMeta,
        refreshedAt.isAcceptableOrUnknown(
          data['refreshed_at']!,
          _refreshedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {namespace, userId};
  @override
  CachedQueue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedQueue(
      namespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}namespace'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      refreshedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refreshed_at'],
      )!,
    );
  }

  @override
  $CachedQueuesTable createAlias(String alias) {
    return $CachedQueuesTable(attachedDatabase, alias);
  }
}

class CachedQueue extends DataClass implements Insertable<CachedQueue> {
  final String namespace;
  final String userId;
  final String payload;
  final DateTime refreshedAt;
  const CachedQueue({
    required this.namespace,
    required this.userId,
    required this.payload,
    required this.refreshedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['namespace'] = Variable<String>(namespace);
    map['user_id'] = Variable<String>(userId);
    map['payload'] = Variable<String>(payload);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  CachedQueuesCompanion toCompanion(bool nullToAbsent) {
    return CachedQueuesCompanion(
      namespace: Value(namespace),
      userId: Value(userId),
      payload: Value(payload),
      refreshedAt: Value(refreshedAt),
    );
  }

  factory CachedQueue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedQueue(
      namespace: serializer.fromJson<String>(json['namespace']),
      userId: serializer.fromJson<String>(json['userId']),
      payload: serializer.fromJson<String>(json['payload']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'namespace': serializer.toJson<String>(namespace),
      'userId': serializer.toJson<String>(userId),
      'payload': serializer.toJson<String>(payload),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  CachedQueue copyWith({
    String? namespace,
    String? userId,
    String? payload,
    DateTime? refreshedAt,
  }) => CachedQueue(
    namespace: namespace ?? this.namespace,
    userId: userId ?? this.userId,
    payload: payload ?? this.payload,
    refreshedAt: refreshedAt ?? this.refreshedAt,
  );
  CachedQueue copyWithCompanion(CachedQueuesCompanion data) {
    return CachedQueue(
      namespace: data.namespace.present ? data.namespace.value : this.namespace,
      userId: data.userId.present ? data.userId.value : this.userId,
      payload: data.payload.present ? data.payload.value : this.payload,
      refreshedAt: data.refreshedAt.present
          ? data.refreshedAt.value
          : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedQueue(')
          ..write('namespace: $namespace, ')
          ..write('userId: $userId, ')
          ..write('payload: $payload, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(namespace, userId, payload, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedQueue &&
          other.namespace == this.namespace &&
          other.userId == this.userId &&
          other.payload == this.payload &&
          other.refreshedAt == this.refreshedAt);
}

class CachedQueuesCompanion extends UpdateCompanion<CachedQueue> {
  final Value<String> namespace;
  final Value<String> userId;
  final Value<String> payload;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const CachedQueuesCompanion({
    this.namespace = const Value.absent(),
    this.userId = const Value.absent(),
    this.payload = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedQueuesCompanion.insert({
    required String namespace,
    required String userId,
    required String payload,
    required DateTime refreshedAt,
    this.rowid = const Value.absent(),
  }) : namespace = Value(namespace),
       userId = Value(userId),
       payload = Value(payload),
       refreshedAt = Value(refreshedAt);
  static Insertable<CachedQueue> custom({
    Expression<String>? namespace,
    Expression<String>? userId,
    Expression<String>? payload,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (namespace != null) 'namespace': namespace,
      if (userId != null) 'user_id': userId,
      if (payload != null) 'payload': payload,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedQueuesCompanion copyWith({
    Value<String>? namespace,
    Value<String>? userId,
    Value<String>? payload,
    Value<DateTime>? refreshedAt,
    Value<int>? rowid,
  }) {
    return CachedQueuesCompanion(
      namespace: namespace ?? this.namespace,
      userId: userId ?? this.userId,
      payload: payload ?? this.payload,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (namespace.present) {
      map['namespace'] = Variable<String>(namespace.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedQueuesCompanion(')
          ..write('namespace: $namespace, ')
          ..write('userId: $userId, ')
          ..write('payload: $payload, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingCancellationsTable extends PendingCancellations
    with TableInfo<$PendingCancellationsTable, PendingCancellation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingCancellationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _namespaceMeta = const VerificationMeta(
    'namespace',
  );
  @override
  late final GeneratedColumn<String> namespace = GeneratedColumn<String>(
    'namespace',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationKeyMeta = const VerificationMeta(
    'operationKey',
  );
  @override
  late final GeneratedColumn<String> operationKey = GeneratedColumn<String>(
    'operation_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedRevisionMeta = const VerificationMeta(
    'expectedRevision',
  );
  @override
  late final GeneratedColumn<int> expectedRevision = GeneratedColumn<int>(
    'expected_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _retryAtMeta = const VerificationMeta(
    'retryAt',
  );
  @override
  late final GeneratedColumn<DateTime> retryAt = GeneratedColumn<DateTime>(
    'retry_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rejectionMeta = const VerificationMeta(
    'rejection',
  );
  @override
  late final GeneratedColumn<String> rejection = GeneratedColumn<String>(
    'rejection',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    namespace,
    userId,
    entryId,
    operationKey,
    expectedRevision,
    attempts,
    queuedAt,
    retryAt,
    rejection,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_cancellations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingCancellation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('namespace')) {
      context.handle(
        _namespaceMeta,
        namespace.isAcceptableOrUnknown(data['namespace']!, _namespaceMeta),
      );
    } else if (isInserting) {
      context.missing(_namespaceMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('operation_key')) {
      context.handle(
        _operationKeyMeta,
        operationKey.isAcceptableOrUnknown(
          data['operation_key']!,
          _operationKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationKeyMeta);
    }
    if (data.containsKey('expected_revision')) {
      context.handle(
        _expectedRevisionMeta,
        expectedRevision.isAcceptableOrUnknown(
          data['expected_revision']!,
          _expectedRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedRevisionMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    if (data.containsKey('retry_at')) {
      context.handle(
        _retryAtMeta,
        retryAt.isAcceptableOrUnknown(data['retry_at']!, _retryAtMeta),
      );
    } else if (isInserting) {
      context.missing(_retryAtMeta);
    }
    if (data.containsKey('rejection')) {
      context.handle(
        _rejectionMeta,
        rejection.isAcceptableOrUnknown(data['rejection']!, _rejectionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {namespace, userId, entryId};
  @override
  PendingCancellation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingCancellation(
      namespace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}namespace'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      operationKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_key'],
      )!,
      expectedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_revision'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
      retryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}retry_at'],
      )!,
      rejection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rejection'],
      ),
    );
  }

  @override
  $PendingCancellationsTable createAlias(String alias) {
    return $PendingCancellationsTable(attachedDatabase, alias);
  }
}

class PendingCancellation extends DataClass
    implements Insertable<PendingCancellation> {
  final String namespace;
  final String userId;
  final String entryId;
  final String operationKey;
  final int expectedRevision;
  final int attempts;
  final DateTime queuedAt;
  final DateTime retryAt;
  final String? rejection;
  const PendingCancellation({
    required this.namespace,
    required this.userId,
    required this.entryId,
    required this.operationKey,
    required this.expectedRevision,
    required this.attempts,
    required this.queuedAt,
    required this.retryAt,
    this.rejection,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['namespace'] = Variable<String>(namespace);
    map['user_id'] = Variable<String>(userId);
    map['entry_id'] = Variable<String>(entryId);
    map['operation_key'] = Variable<String>(operationKey);
    map['expected_revision'] = Variable<int>(expectedRevision);
    map['attempts'] = Variable<int>(attempts);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    map['retry_at'] = Variable<DateTime>(retryAt);
    if (!nullToAbsent || rejection != null) {
      map['rejection'] = Variable<String>(rejection);
    }
    return map;
  }

  PendingCancellationsCompanion toCompanion(bool nullToAbsent) {
    return PendingCancellationsCompanion(
      namespace: Value(namespace),
      userId: Value(userId),
      entryId: Value(entryId),
      operationKey: Value(operationKey),
      expectedRevision: Value(expectedRevision),
      attempts: Value(attempts),
      queuedAt: Value(queuedAt),
      retryAt: Value(retryAt),
      rejection: rejection == null && nullToAbsent
          ? const Value.absent()
          : Value(rejection),
    );
  }

  factory PendingCancellation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingCancellation(
      namespace: serializer.fromJson<String>(json['namespace']),
      userId: serializer.fromJson<String>(json['userId']),
      entryId: serializer.fromJson<String>(json['entryId']),
      operationKey: serializer.fromJson<String>(json['operationKey']),
      expectedRevision: serializer.fromJson<int>(json['expectedRevision']),
      attempts: serializer.fromJson<int>(json['attempts']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
      retryAt: serializer.fromJson<DateTime>(json['retryAt']),
      rejection: serializer.fromJson<String?>(json['rejection']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'namespace': serializer.toJson<String>(namespace),
      'userId': serializer.toJson<String>(userId),
      'entryId': serializer.toJson<String>(entryId),
      'operationKey': serializer.toJson<String>(operationKey),
      'expectedRevision': serializer.toJson<int>(expectedRevision),
      'attempts': serializer.toJson<int>(attempts),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
      'retryAt': serializer.toJson<DateTime>(retryAt),
      'rejection': serializer.toJson<String?>(rejection),
    };
  }

  PendingCancellation copyWith({
    String? namespace,
    String? userId,
    String? entryId,
    String? operationKey,
    int? expectedRevision,
    int? attempts,
    DateTime? queuedAt,
    DateTime? retryAt,
    Value<String?> rejection = const Value.absent(),
  }) => PendingCancellation(
    namespace: namespace ?? this.namespace,
    userId: userId ?? this.userId,
    entryId: entryId ?? this.entryId,
    operationKey: operationKey ?? this.operationKey,
    expectedRevision: expectedRevision ?? this.expectedRevision,
    attempts: attempts ?? this.attempts,
    queuedAt: queuedAt ?? this.queuedAt,
    retryAt: retryAt ?? this.retryAt,
    rejection: rejection.present ? rejection.value : this.rejection,
  );
  PendingCancellation copyWithCompanion(PendingCancellationsCompanion data) {
    return PendingCancellation(
      namespace: data.namespace.present ? data.namespace.value : this.namespace,
      userId: data.userId.present ? data.userId.value : this.userId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      operationKey: data.operationKey.present
          ? data.operationKey.value
          : this.operationKey,
      expectedRevision: data.expectedRevision.present
          ? data.expectedRevision.value
          : this.expectedRevision,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
      retryAt: data.retryAt.present ? data.retryAt.value : this.retryAt,
      rejection: data.rejection.present ? data.rejection.value : this.rejection,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingCancellation(')
          ..write('namespace: $namespace, ')
          ..write('userId: $userId, ')
          ..write('entryId: $entryId, ')
          ..write('operationKey: $operationKey, ')
          ..write('expectedRevision: $expectedRevision, ')
          ..write('attempts: $attempts, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('retryAt: $retryAt, ')
          ..write('rejection: $rejection')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    namespace,
    userId,
    entryId,
    operationKey,
    expectedRevision,
    attempts,
    queuedAt,
    retryAt,
    rejection,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingCancellation &&
          other.namespace == this.namespace &&
          other.userId == this.userId &&
          other.entryId == this.entryId &&
          other.operationKey == this.operationKey &&
          other.expectedRevision == this.expectedRevision &&
          other.attempts == this.attempts &&
          other.queuedAt == this.queuedAt &&
          other.retryAt == this.retryAt &&
          other.rejection == this.rejection);
}

class PendingCancellationsCompanion
    extends UpdateCompanion<PendingCancellation> {
  final Value<String> namespace;
  final Value<String> userId;
  final Value<String> entryId;
  final Value<String> operationKey;
  final Value<int> expectedRevision;
  final Value<int> attempts;
  final Value<DateTime> queuedAt;
  final Value<DateTime> retryAt;
  final Value<String?> rejection;
  final Value<int> rowid;
  const PendingCancellationsCompanion({
    this.namespace = const Value.absent(),
    this.userId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.operationKey = const Value.absent(),
    this.expectedRevision = const Value.absent(),
    this.attempts = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.retryAt = const Value.absent(),
    this.rejection = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingCancellationsCompanion.insert({
    required String namespace,
    required String userId,
    required String entryId,
    required String operationKey,
    required int expectedRevision,
    this.attempts = const Value.absent(),
    required DateTime queuedAt,
    required DateTime retryAt,
    this.rejection = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : namespace = Value(namespace),
       userId = Value(userId),
       entryId = Value(entryId),
       operationKey = Value(operationKey),
       expectedRevision = Value(expectedRevision),
       queuedAt = Value(queuedAt),
       retryAt = Value(retryAt);
  static Insertable<PendingCancellation> custom({
    Expression<String>? namespace,
    Expression<String>? userId,
    Expression<String>? entryId,
    Expression<String>? operationKey,
    Expression<int>? expectedRevision,
    Expression<int>? attempts,
    Expression<DateTime>? queuedAt,
    Expression<DateTime>? retryAt,
    Expression<String>? rejection,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (namespace != null) 'namespace': namespace,
      if (userId != null) 'user_id': userId,
      if (entryId != null) 'entry_id': entryId,
      if (operationKey != null) 'operation_key': operationKey,
      if (expectedRevision != null) 'expected_revision': expectedRevision,
      if (attempts != null) 'attempts': attempts,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (retryAt != null) 'retry_at': retryAt,
      if (rejection != null) 'rejection': rejection,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingCancellationsCompanion copyWith({
    Value<String>? namespace,
    Value<String>? userId,
    Value<String>? entryId,
    Value<String>? operationKey,
    Value<int>? expectedRevision,
    Value<int>? attempts,
    Value<DateTime>? queuedAt,
    Value<DateTime>? retryAt,
    Value<String?>? rejection,
    Value<int>? rowid,
  }) {
    return PendingCancellationsCompanion(
      namespace: namespace ?? this.namespace,
      userId: userId ?? this.userId,
      entryId: entryId ?? this.entryId,
      operationKey: operationKey ?? this.operationKey,
      expectedRevision: expectedRevision ?? this.expectedRevision,
      attempts: attempts ?? this.attempts,
      queuedAt: queuedAt ?? this.queuedAt,
      retryAt: retryAt ?? this.retryAt,
      rejection: rejection ?? this.rejection,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (namespace.present) {
      map['namespace'] = Variable<String>(namespace.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (operationKey.present) {
      map['operation_key'] = Variable<String>(operationKey.value);
    }
    if (expectedRevision.present) {
      map['expected_revision'] = Variable<int>(expectedRevision.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    if (retryAt.present) {
      map['retry_at'] = Variable<DateTime>(retryAt.value);
    }
    if (rejection.present) {
      map['rejection'] = Variable<String>(rejection.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingCancellationsCompanion(')
          ..write('namespace: $namespace, ')
          ..write('userId: $userId, ')
          ..write('entryId: $entryId, ')
          ..write('operationKey: $operationKey, ')
          ..write('expectedRevision: $expectedRevision, ')
          ..write('attempts: $attempts, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('retryAt: $retryAt, ')
          ..write('rejection: $rejection, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$QueueCacheDatabase extends GeneratedDatabase {
  _$QueueCacheDatabase(QueryExecutor e) : super(e);
  $QueueCacheDatabaseManager get managers => $QueueCacheDatabaseManager(this);
  late final $CachedQueuesTable cachedQueues = $CachedQueuesTable(this);
  late final $PendingCancellationsTable pendingCancellations =
      $PendingCancellationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedQueues,
    pendingCancellations,
  ];
}

typedef $$CachedQueuesTableCreateCompanionBuilder =
    CachedQueuesCompanion Function({
      required String namespace,
      required String userId,
      required String payload,
      required DateTime refreshedAt,
      Value<int> rowid,
    });
typedef $$CachedQueuesTableUpdateCompanionBuilder =
    CachedQueuesCompanion Function({
      Value<String> namespace,
      Value<String> userId,
      Value<String> payload,
      Value<DateTime> refreshedAt,
      Value<int> rowid,
    });

class $$CachedQueuesTableFilterComposer
    extends Composer<_$QueueCacheDatabase, $CachedQueuesTable> {
  $$CachedQueuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedQueuesTableOrderingComposer
    extends Composer<_$QueueCacheDatabase, $CachedQueuesTable> {
  $$CachedQueuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedQueuesTableAnnotationComposer
    extends Composer<_$QueueCacheDatabase, $CachedQueuesTable> {
  $$CachedQueuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get namespace =>
      $composableBuilder(column: $table.namespace, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => column,
  );
}

class $$CachedQueuesTableTableManager
    extends
        RootTableManager<
          _$QueueCacheDatabase,
          $CachedQueuesTable,
          CachedQueue,
          $$CachedQueuesTableFilterComposer,
          $$CachedQueuesTableOrderingComposer,
          $$CachedQueuesTableAnnotationComposer,
          $$CachedQueuesTableCreateCompanionBuilder,
          $$CachedQueuesTableUpdateCompanionBuilder,
          (
            CachedQueue,
            BaseReferences<
              _$QueueCacheDatabase,
              $CachedQueuesTable,
              CachedQueue
            >,
          ),
          CachedQueue,
          PrefetchHooks Function()
        > {
  $$CachedQueuesTableTableManager(
    _$QueueCacheDatabase db,
    $CachedQueuesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedQueuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedQueuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedQueuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> namespace = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> refreshedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedQueuesCompanion(
                namespace: namespace,
                userId: userId,
                payload: payload,
                refreshedAt: refreshedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String namespace,
                required String userId,
                required String payload,
                required DateTime refreshedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedQueuesCompanion.insert(
                namespace: namespace,
                userId: userId,
                payload: payload,
                refreshedAt: refreshedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedQueuesTable, CachedQueue>(table),
                  BaseReferences<
                    _$QueueCacheDatabase,
                    $CachedQueuesTable,
                    CachedQueue
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedQueuesTableProcessedTableManager =
    ProcessedTableManager<
      _$QueueCacheDatabase,
      $CachedQueuesTable,
      CachedQueue,
      $$CachedQueuesTableFilterComposer,
      $$CachedQueuesTableOrderingComposer,
      $$CachedQueuesTableAnnotationComposer,
      $$CachedQueuesTableCreateCompanionBuilder,
      $$CachedQueuesTableUpdateCompanionBuilder,
      (
        CachedQueue,
        BaseReferences<_$QueueCacheDatabase, $CachedQueuesTable, CachedQueue>,
      ),
      CachedQueue,
      PrefetchHooks Function()
    >;
typedef $$PendingCancellationsTableCreateCompanionBuilder =
    PendingCancellationsCompanion Function({
      required String namespace,
      required String userId,
      required String entryId,
      required String operationKey,
      required int expectedRevision,
      Value<int> attempts,
      required DateTime queuedAt,
      required DateTime retryAt,
      Value<String?> rejection,
      Value<int> rowid,
    });
typedef $$PendingCancellationsTableUpdateCompanionBuilder =
    PendingCancellationsCompanion Function({
      Value<String> namespace,
      Value<String> userId,
      Value<String> entryId,
      Value<String> operationKey,
      Value<int> expectedRevision,
      Value<int> attempts,
      Value<DateTime> queuedAt,
      Value<DateTime> retryAt,
      Value<String?> rejection,
      Value<int> rowid,
    });

class $$PendingCancellationsTableFilterComposer
    extends Composer<_$QueueCacheDatabase, $PendingCancellationsTable> {
  $$PendingCancellationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationKey => $composableBuilder(
    column: $table.operationKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedRevision => $composableBuilder(
    column: $table.expectedRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get retryAt => $composableBuilder(
    column: $table.retryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rejection => $composableBuilder(
    column: $table.rejection,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingCancellationsTableOrderingComposer
    extends Composer<_$QueueCacheDatabase, $PendingCancellationsTable> {
  $$PendingCancellationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get namespace => $composableBuilder(
    column: $table.namespace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationKey => $composableBuilder(
    column: $table.operationKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedRevision => $composableBuilder(
    column: $table.expectedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get retryAt => $composableBuilder(
    column: $table.retryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejection => $composableBuilder(
    column: $table.rejection,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingCancellationsTableAnnotationComposer
    extends Composer<_$QueueCacheDatabase, $PendingCancellationsTable> {
  $$PendingCancellationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get namespace =>
      $composableBuilder(column: $table.namespace, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get operationKey => $composableBuilder(
    column: $table.operationKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedRevision => $composableBuilder(
    column: $table.expectedRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get retryAt =>
      $composableBuilder(column: $table.retryAt, builder: (column) => column);

  GeneratedColumn<String> get rejection =>
      $composableBuilder(column: $table.rejection, builder: (column) => column);
}

class $$PendingCancellationsTableTableManager
    extends
        RootTableManager<
          _$QueueCacheDatabase,
          $PendingCancellationsTable,
          PendingCancellation,
          $$PendingCancellationsTableFilterComposer,
          $$PendingCancellationsTableOrderingComposer,
          $$PendingCancellationsTableAnnotationComposer,
          $$PendingCancellationsTableCreateCompanionBuilder,
          $$PendingCancellationsTableUpdateCompanionBuilder,
          (
            PendingCancellation,
            BaseReferences<
              _$QueueCacheDatabase,
              $PendingCancellationsTable,
              PendingCancellation
            >,
          ),
          PendingCancellation,
          PrefetchHooks Function()
        > {
  $$PendingCancellationsTableTableManager(
    _$QueueCacheDatabase db,
    $PendingCancellationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingCancellationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingCancellationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingCancellationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> namespace = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> operationKey = const Value.absent(),
                Value<int> expectedRevision = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
                Value<DateTime> retryAt = const Value.absent(),
                Value<String?> rejection = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingCancellationsCompanion(
                namespace: namespace,
                userId: userId,
                entryId: entryId,
                operationKey: operationKey,
                expectedRevision: expectedRevision,
                attempts: attempts,
                queuedAt: queuedAt,
                retryAt: retryAt,
                rejection: rejection,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String namespace,
                required String userId,
                required String entryId,
                required String operationKey,
                required int expectedRevision,
                Value<int> attempts = const Value.absent(),
                required DateTime queuedAt,
                required DateTime retryAt,
                Value<String?> rejection = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingCancellationsCompanion.insert(
                namespace: namespace,
                userId: userId,
                entryId: entryId,
                operationKey: operationKey,
                expectedRevision: expectedRevision,
                attempts: attempts,
                queuedAt: queuedAt,
                retryAt: retryAt,
                rejection: rejection,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingCancellationsTable, PendingCancellation>(
                    table,
                  ),
                  BaseReferences<
                    _$QueueCacheDatabase,
                    $PendingCancellationsTable,
                    PendingCancellation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingCancellationsTableProcessedTableManager =
    ProcessedTableManager<
      _$QueueCacheDatabase,
      $PendingCancellationsTable,
      PendingCancellation,
      $$PendingCancellationsTableFilterComposer,
      $$PendingCancellationsTableOrderingComposer,
      $$PendingCancellationsTableAnnotationComposer,
      $$PendingCancellationsTableCreateCompanionBuilder,
      $$PendingCancellationsTableUpdateCompanionBuilder,
      (
        PendingCancellation,
        BaseReferences<
          _$QueueCacheDatabase,
          $PendingCancellationsTable,
          PendingCancellation
        >,
      ),
      PendingCancellation,
      PrefetchHooks Function()
    >;

class $QueueCacheDatabaseManager {
  final _$QueueCacheDatabase _db;
  $QueueCacheDatabaseManager(this._db);
  $$CachedQueuesTableTableManager get cachedQueues =>
      $$CachedQueuesTableTableManager(_db, _db.cachedQueues);
  $$PendingCancellationsTableTableManager get pendingCancellations =>
      $$PendingCancellationsTableTableManager(_db, _db.pendingCancellations);
}
