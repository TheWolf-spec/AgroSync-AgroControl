import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

/// Estados de sincronización Offline-First.
enum SyncStatus { synced, pendingInsert, pendingUpdate, pendingDelete }

/// Tabla local en Drift adaptada al dominio AgroControl (LoteUva)
/// con los 5 metadatos obligatorios de resiliencia.
@DataClassName('LoteUvaLocal')
class LotesUva extends Table {
  // Identidad Global (UUID generado offline)
  TextColumn get id => text()();
  TextColumn get remoteId => text().nullable()();

  // Atributos de negocio (AgroControl - Uriondo, Tarija)
  TextColumn get productor => text()();
  TextColumn get parcela => text()();
  TextColumn get variedad => text()();
  RealColumn get kilosCosechados => real()();
  RealColumn get gradosBrix => real()();
  TextColumn get estadoCalidad =>
      text().withDefault(const Constant('Aprobado'))();
  TextColumn get fechaRegistro => text()();

  // Metadatos de sincronización y LWW
  IntColumn get syncStatus => intEnum<SyncStatus>()();
  IntColumn get updatedAtMs => integer()(); // Epoch UTC en milisegundos
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [LotesUva])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  /// Flujo reactivo (SSOT): observa únicamente los registros activos (isDeleted == false).
  Stream<List<LoteUvaLocal>> watchLotesActivos() {
    return (select(lotesUva)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAtMs)]))
        .watch();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'agrocontrol_offline_drift.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}