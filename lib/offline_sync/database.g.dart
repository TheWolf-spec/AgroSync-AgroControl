// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $LotesUvaTable extends LotesUva
    with TableInfo<$LotesUvaTable, LoteUvaLocal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotesUvaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _productorMeta = const VerificationMeta(
    'productor',
  );
  @override
  late final GeneratedColumn<String> productor = GeneratedColumn<String>(
    'productor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parcelaMeta = const VerificationMeta(
    'parcela',
  );
  @override
  late final GeneratedColumn<String> parcela = GeneratedColumn<String>(
    'parcela',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variedadMeta = const VerificationMeta(
    'variedad',
  );
  @override
  late final GeneratedColumn<String> variedad = GeneratedColumn<String>(
    'variedad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kilosCosechadosMeta = const VerificationMeta(
    'kilosCosechados',
  );
  @override
  late final GeneratedColumn<double> kilosCosechados = GeneratedColumn<double>(
    'kilos_cosechados',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradosBrixMeta = const VerificationMeta(
    'gradosBrix',
  );
  @override
  late final GeneratedColumn<double> gradosBrix = GeneratedColumn<double>(
    'grados_brix',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoCalidadMeta = const VerificationMeta(
    'estadoCalidad',
  );
  @override
  late final GeneratedColumn<String> estadoCalidad = GeneratedColumn<String>(
    'estado_calidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Aprobado'),
  );
  static const VerificationMeta _fechaRegistroMeta = const VerificationMeta(
    'fechaRegistro',
  );
  @override
  late final GeneratedColumn<String> fechaRegistro = GeneratedColumn<String>(
    'fecha_registro',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, int> syncStatus =
      GeneratedColumn<int>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<SyncStatus>($LotesUvaTable.$convertersyncStatus);
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remoteId,
    productor,
    parcela,
    variedad,
    kilosCosechados,
    gradosBrix,
    estadoCalidad,
    fechaRegistro,
    syncStatus,
    updatedAtMs,
    isDeleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lotes_uva';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoteUvaLocal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    }
    if (data.containsKey('productor')) {
      context.handle(
        _productorMeta,
        productor.isAcceptableOrUnknown(data['productor']!, _productorMeta),
      );
    } else if (isInserting) {
      context.missing(_productorMeta);
    }
    if (data.containsKey('parcela')) {
      context.handle(
        _parcelaMeta,
        parcela.isAcceptableOrUnknown(data['parcela']!, _parcelaMeta),
      );
    } else if (isInserting) {
      context.missing(_parcelaMeta);
    }
    if (data.containsKey('variedad')) {
      context.handle(
        _variedadMeta,
        variedad.isAcceptableOrUnknown(data['variedad']!, _variedadMeta),
      );
    } else if (isInserting) {
      context.missing(_variedadMeta);
    }
    if (data.containsKey('kilos_cosechados')) {
      context.handle(
        _kilosCosechadosMeta,
        kilosCosechados.isAcceptableOrUnknown(
          data['kilos_cosechados']!,
          _kilosCosechadosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_kilosCosechadosMeta);
    }
    if (data.containsKey('grados_brix')) {
      context.handle(
        _gradosBrixMeta,
        gradosBrix.isAcceptableOrUnknown(data['grados_brix']!, _gradosBrixMeta),
      );
    } else if (isInserting) {
      context.missing(_gradosBrixMeta);
    }
    if (data.containsKey('estado_calidad')) {
      context.handle(
        _estadoCalidadMeta,
        estadoCalidad.isAcceptableOrUnknown(
          data['estado_calidad']!,
          _estadoCalidadMeta,
        ),
      );
    }
    if (data.containsKey('fecha_registro')) {
      context.handle(
        _fechaRegistroMeta,
        fechaRegistro.isAcceptableOrUnknown(
          data['fecha_registro']!,
          _fechaRegistroMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaRegistroMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoteUvaLocal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoteUvaLocal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      ),
      productor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}productor'],
      )!,
      parcela: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parcela'],
      )!,
      variedad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variedad'],
      )!,
      kilosCosechados: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kilos_cosechados'],
      )!,
      gradosBrix: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grados_brix'],
      )!,
      estadoCalidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado_calidad'],
      )!,
      fechaRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_registro'],
      )!,
      syncStatus: $LotesUvaTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
    );
  }

  @override
  $LotesUvaTable createAlias(String alias) {
    return $LotesUvaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, int, int> $convertersyncStatus =
      const EnumIndexConverter<SyncStatus>(SyncStatus.values);
}

class LoteUvaLocal extends DataClass implements Insertable<LoteUvaLocal> {
  final String id;
  final String? remoteId;
  final String productor;
  final String parcela;
  final String variedad;
  final double kilosCosechados;
  final double gradosBrix;
  final String estadoCalidad;
  final String fechaRegistro;
  final SyncStatus syncStatus;
  final int updatedAtMs;
  final bool isDeleted;
  const LoteUvaLocal({
    required this.id,
    this.remoteId,
    required this.productor,
    required this.parcela,
    required this.variedad,
    required this.kilosCosechados,
    required this.gradosBrix,
    required this.estadoCalidad,
    required this.fechaRegistro,
    required this.syncStatus,
    required this.updatedAtMs,
    required this.isDeleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<String>(remoteId);
    }
    map['productor'] = Variable<String>(productor);
    map['parcela'] = Variable<String>(parcela);
    map['variedad'] = Variable<String>(variedad);
    map['kilos_cosechados'] = Variable<double>(kilosCosechados);
    map['grados_brix'] = Variable<double>(gradosBrix);
    map['estado_calidad'] = Variable<String>(estadoCalidad);
    map['fecha_registro'] = Variable<String>(fechaRegistro);
    {
      map['sync_status'] = Variable<int>(
        $LotesUvaTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  LotesUvaCompanion toCompanion(bool nullToAbsent) {
    return LotesUvaCompanion(
      id: Value(id),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      productor: Value(productor),
      parcela: Value(parcela),
      variedad: Value(variedad),
      kilosCosechados: Value(kilosCosechados),
      gradosBrix: Value(gradosBrix),
      estadoCalidad: Value(estadoCalidad),
      fechaRegistro: Value(fechaRegistro),
      syncStatus: Value(syncStatus),
      updatedAtMs: Value(updatedAtMs),
      isDeleted: Value(isDeleted),
    );
  }

  factory LoteUvaLocal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoteUvaLocal(
      id: serializer.fromJson<String>(json['id']),
      remoteId: serializer.fromJson<String?>(json['remoteId']),
      productor: serializer.fromJson<String>(json['productor']),
      parcela: serializer.fromJson<String>(json['parcela']),
      variedad: serializer.fromJson<String>(json['variedad']),
      kilosCosechados: serializer.fromJson<double>(json['kilosCosechados']),
      gradosBrix: serializer.fromJson<double>(json['gradosBrix']),
      estadoCalidad: serializer.fromJson<String>(json['estadoCalidad']),
      fechaRegistro: serializer.fromJson<String>(json['fechaRegistro']),
      syncStatus: $LotesUvaTable.$convertersyncStatus.fromJson(
        serializer.fromJson<int>(json['syncStatus']),
      ),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'remoteId': serializer.toJson<String?>(remoteId),
      'productor': serializer.toJson<String>(productor),
      'parcela': serializer.toJson<String>(parcela),
      'variedad': serializer.toJson<String>(variedad),
      'kilosCosechados': serializer.toJson<double>(kilosCosechados),
      'gradosBrix': serializer.toJson<double>(gradosBrix),
      'estadoCalidad': serializer.toJson<String>(estadoCalidad),
      'fechaRegistro': serializer.toJson<String>(fechaRegistro),
      'syncStatus': serializer.toJson<int>(
        $LotesUvaTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  LoteUvaLocal copyWith({
    String? id,
    Value<String?> remoteId = const Value.absent(),
    String? productor,
    String? parcela,
    String? variedad,
    double? kilosCosechados,
    double? gradosBrix,
    String? estadoCalidad,
    String? fechaRegistro,
    SyncStatus? syncStatus,
    int? updatedAtMs,
    bool? isDeleted,
  }) => LoteUvaLocal(
    id: id ?? this.id,
    remoteId: remoteId.present ? remoteId.value : this.remoteId,
    productor: productor ?? this.productor,
    parcela: parcela ?? this.parcela,
    variedad: variedad ?? this.variedad,
    kilosCosechados: kilosCosechados ?? this.kilosCosechados,
    gradosBrix: gradosBrix ?? this.gradosBrix,
    estadoCalidad: estadoCalidad ?? this.estadoCalidad,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    isDeleted: isDeleted ?? this.isDeleted,
  );
  LoteUvaLocal copyWithCompanion(LotesUvaCompanion data) {
    return LoteUvaLocal(
      id: data.id.present ? data.id.value : this.id,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      productor: data.productor.present ? data.productor.value : this.productor,
      parcela: data.parcela.present ? data.parcela.value : this.parcela,
      variedad: data.variedad.present ? data.variedad.value : this.variedad,
      kilosCosechados: data.kilosCosechados.present
          ? data.kilosCosechados.value
          : this.kilosCosechados,
      gradosBrix: data.gradosBrix.present
          ? data.gradosBrix.value
          : this.gradosBrix,
      estadoCalidad: data.estadoCalidad.present
          ? data.estadoCalidad.value
          : this.estadoCalidad,
      fechaRegistro: data.fechaRegistro.present
          ? data.fechaRegistro.value
          : this.fechaRegistro,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoteUvaLocal(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('productor: $productor, ')
          ..write('parcela: $parcela, ')
          ..write('variedad: $variedad, ')
          ..write('kilosCosechados: $kilosCosechados, ')
          ..write('gradosBrix: $gradosBrix, ')
          ..write('estadoCalidad: $estadoCalidad, ')
          ..write('fechaRegistro: $fechaRegistro, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remoteId,
    productor,
    parcela,
    variedad,
    kilosCosechados,
    gradosBrix,
    estadoCalidad,
    fechaRegistro,
    syncStatus,
    updatedAtMs,
    isDeleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoteUvaLocal &&
          other.id == this.id &&
          other.remoteId == this.remoteId &&
          other.productor == this.productor &&
          other.parcela == this.parcela &&
          other.variedad == this.variedad &&
          other.kilosCosechados == this.kilosCosechados &&
          other.gradosBrix == this.gradosBrix &&
          other.estadoCalidad == this.estadoCalidad &&
          other.fechaRegistro == this.fechaRegistro &&
          other.syncStatus == this.syncStatus &&
          other.updatedAtMs == this.updatedAtMs &&
          other.isDeleted == this.isDeleted);
}

class LotesUvaCompanion extends UpdateCompanion<LoteUvaLocal> {
  final Value<String> id;
  final Value<String?> remoteId;
  final Value<String> productor;
  final Value<String> parcela;
  final Value<String> variedad;
  final Value<double> kilosCosechados;
  final Value<double> gradosBrix;
  final Value<String> estadoCalidad;
  final Value<String> fechaRegistro;
  final Value<SyncStatus> syncStatus;
  final Value<int> updatedAtMs;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const LotesUvaCompanion({
    this.id = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.productor = const Value.absent(),
    this.parcela = const Value.absent(),
    this.variedad = const Value.absent(),
    this.kilosCosechados = const Value.absent(),
    this.gradosBrix = const Value.absent(),
    this.estadoCalidad = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LotesUvaCompanion.insert({
    required String id,
    this.remoteId = const Value.absent(),
    required String productor,
    required String parcela,
    required String variedad,
    required double kilosCosechados,
    required double gradosBrix,
    this.estadoCalidad = const Value.absent(),
    required String fechaRegistro,
    required SyncStatus syncStatus,
    required int updatedAtMs,
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productor = Value(productor),
       parcela = Value(parcela),
       variedad = Value(variedad),
       kilosCosechados = Value(kilosCosechados),
       gradosBrix = Value(gradosBrix),
       fechaRegistro = Value(fechaRegistro),
       syncStatus = Value(syncStatus),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<LoteUvaLocal> custom({
    Expression<String>? id,
    Expression<String>? remoteId,
    Expression<String>? productor,
    Expression<String>? parcela,
    Expression<String>? variedad,
    Expression<double>? kilosCosechados,
    Expression<double>? gradosBrix,
    Expression<String>? estadoCalidad,
    Expression<String>? fechaRegistro,
    Expression<int>? syncStatus,
    Expression<int>? updatedAtMs,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remoteId != null) 'remote_id': remoteId,
      if (productor != null) 'productor': productor,
      if (parcela != null) 'parcela': parcela,
      if (variedad != null) 'variedad': variedad,
      if (kilosCosechados != null) 'kilos_cosechados': kilosCosechados,
      if (gradosBrix != null) 'grados_brix': gradosBrix,
      if (estadoCalidad != null) 'estado_calidad': estadoCalidad,
      if (fechaRegistro != null) 'fecha_registro': fechaRegistro,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LotesUvaCompanion copyWith({
    Value<String>? id,
    Value<String?>? remoteId,
    Value<String>? productor,
    Value<String>? parcela,
    Value<String>? variedad,
    Value<double>? kilosCosechados,
    Value<double>? gradosBrix,
    Value<String>? estadoCalidad,
    Value<String>? fechaRegistro,
    Value<SyncStatus>? syncStatus,
    Value<int>? updatedAtMs,
    Value<bool>? isDeleted,
    Value<int>? rowid,
  }) {
    return LotesUvaCompanion(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      productor: productor ?? this.productor,
      parcela: parcela ?? this.parcela,
      variedad: variedad ?? this.variedad,
      kilosCosechados: kilosCosechados ?? this.kilosCosechados,
      gradosBrix: gradosBrix ?? this.gradosBrix,
      estadoCalidad: estadoCalidad ?? this.estadoCalidad,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (productor.present) {
      map['productor'] = Variable<String>(productor.value);
    }
    if (parcela.present) {
      map['parcela'] = Variable<String>(parcela.value);
    }
    if (variedad.present) {
      map['variedad'] = Variable<String>(variedad.value);
    }
    if (kilosCosechados.present) {
      map['kilos_cosechados'] = Variable<double>(kilosCosechados.value);
    }
    if (gradosBrix.present) {
      map['grados_brix'] = Variable<double>(gradosBrix.value);
    }
    if (estadoCalidad.present) {
      map['estado_calidad'] = Variable<String>(estadoCalidad.value);
    }
    if (fechaRegistro.present) {
      map['fecha_registro'] = Variable<String>(fechaRegistro.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<int>(
        $LotesUvaTable.$convertersyncStatus.toSql(syncStatus.value),
      );
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotesUvaCompanion(')
          ..write('id: $id, ')
          ..write('remoteId: $remoteId, ')
          ..write('productor: $productor, ')
          ..write('parcela: $parcela, ')
          ..write('variedad: $variedad, ')
          ..write('kilosCosechados: $kilosCosechados, ')
          ..write('gradosBrix: $gradosBrix, ')
          ..write('estadoCalidad: $estadoCalidad, ')
          ..write('fechaRegistro: $fechaRegistro, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LotesUvaTable lotesUva = $LotesUvaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [lotesUva];
}

typedef $$LotesUvaTableCreateCompanionBuilder = LotesUvaCompanion Function({
  required String id,
  Value<String?> remoteId,
  required String productor,
  required String parcela,
  required String variedad,
  required double kilosCosechados,
  required double gradosBrix,
  Value<String> estadoCalidad,
  required String fechaRegistro,
  required SyncStatus syncStatus,
  required int updatedAtMs,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$LotesUvaTableUpdateCompanionBuilder = LotesUvaCompanion Function({
  Value<String> id,
  Value<String?> remoteId,
  Value<String> productor,
  Value<String> parcela,
  Value<String> variedad,
  Value<double> kilosCosechados,
  Value<double> gradosBrix,
  Value<String> estadoCalidad,
  Value<String> fechaRegistro,
  Value<SyncStatus> syncStatus,
  Value<int> updatedAtMs,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$LotesUvaTableFilterComposer
    extends Composer<_$AppDatabase, $LotesUvaTable> {
  $$LotesUvaTableFilterComposer({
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

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productor => $composableBuilder(
    column: $table.productor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parcela => $composableBuilder(
    column: $table.parcela,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variedad => $composableBuilder(
    column: $table.variedad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kilosCosechados => $composableBuilder(
    column: $table.kilosCosechados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gradosBrix => $composableBuilder(
    column: $table.gradosBrix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estadoCalidad => $composableBuilder(
    column: $table.estadoCalidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, int> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LotesUvaTableOrderingComposer
    extends Composer<_$AppDatabase, $LotesUvaTable> {
  $$LotesUvaTableOrderingComposer({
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

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productor => $composableBuilder(
    column: $table.productor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parcela => $composableBuilder(
    column: $table.parcela,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variedad => $composableBuilder(
    column: $table.variedad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kilosCosechados => $composableBuilder(
    column: $table.kilosCosechados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gradosBrix => $composableBuilder(
    column: $table.gradosBrix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estadoCalidad => $composableBuilder(
    column: $table.estadoCalidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LotesUvaTableAnnotationComposer
    extends Composer<_$AppDatabase, $LotesUvaTable> {
  $$LotesUvaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get productor =>
      $composableBuilder(column: $table.productor, builder: (column) => column);

  GeneratedColumn<String> get parcela =>
      $composableBuilder(column: $table.parcela, builder: (column) => column);

  GeneratedColumn<String> get variedad =>
      $composableBuilder(column: $table.variedad, builder: (column) => column);

  GeneratedColumn<double> get kilosCosechados => $composableBuilder(
    column: $table.kilosCosechados,
    builder: (column) => column,
  );

  GeneratedColumn<double> get gradosBrix => $composableBuilder(
    column: $table.gradosBrix,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estadoCalidad => $composableBuilder(
    column: $table.estadoCalidad,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SyncStatus, int> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);
}

class $$LotesUvaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LotesUvaTable,
          LoteUvaLocal,
          $$LotesUvaTableFilterComposer,
          $$LotesUvaTableOrderingComposer,
          $$LotesUvaTableAnnotationComposer,
          $$LotesUvaTableCreateCompanionBuilder,
          $$LotesUvaTableUpdateCompanionBuilder,
          (
            LoteUvaLocal,
            BaseReferences<_$AppDatabase, $LotesUvaTable, LoteUvaLocal>,
          ),
          LoteUvaLocal,
          PrefetchHooks Function()
        > {
  $$LotesUvaTableTableManager(_$AppDatabase db, $LotesUvaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LotesUvaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LotesUvaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LotesUvaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> remoteId = const Value.absent(),
                Value<String> productor = const Value.absent(),
                Value<String> parcela = const Value.absent(),
                Value<String> variedad = const Value.absent(),
                Value<double> kilosCosechados = const Value.absent(),
                Value<double> gradosBrix = const Value.absent(),
                Value<String> estadoCalidad = const Value.absent(),
                Value<String> fechaRegistro = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotesUvaCompanion(
                id: id,
                remoteId: remoteId,
                productor: productor,
                parcela: parcela,
                variedad: variedad,
                kilosCosechados: kilosCosechados,
                gradosBrix: gradosBrix,
                estadoCalidad: estadoCalidad,
                fechaRegistro: fechaRegistro,
                syncStatus: syncStatus,
                updatedAtMs: updatedAtMs,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> remoteId = const Value.absent(),
                required String productor,
                required String parcela,
                required String variedad,
                required double kilosCosechados,
                required double gradosBrix,
                Value<String> estadoCalidad = const Value.absent(),
                required String fechaRegistro,
                required SyncStatus syncStatus,
                required int updatedAtMs,
                Value<bool> isDeleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotesUvaCompanion.insert(
                id: id,
                remoteId: remoteId,
                productor: productor,
                parcela: parcela,
                variedad: variedad,
                kilosCosechados: kilosCosechados,
                gradosBrix: gradosBrix,
                estadoCalidad: estadoCalidad,
                fechaRegistro: fechaRegistro,
                syncStatus: syncStatus,
                updatedAtMs: updatedAtMs,
                isDeleted: isDeleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LotesUvaTable, LoteUvaLocal>(table),
                  BaseReferences<_$AppDatabase, $LotesUvaTable, LoteUvaLocal>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LotesUvaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LotesUvaTable,
      LoteUvaLocal,
      $$LotesUvaTableFilterComposer,
      $$LotesUvaTableOrderingComposer,
      $$LotesUvaTableAnnotationComposer,
      $$LotesUvaTableCreateCompanionBuilder,
      $$LotesUvaTableUpdateCompanionBuilder,
      (
        LoteUvaLocal,
        BaseReferences<_$AppDatabase, $LotesUvaTable, LoteUvaLocal>,
      ),
      LoteUvaLocal,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LotesUvaTableTableManager get lotesUva =>
      $$LotesUvaTableTableManager(_db, _db.lotesUva);
}
