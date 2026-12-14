import '../models/lote_uva.dart';
import 'agro_database.dart';

/// Totales agregados calculados directamente en SQLite para mantener
/// 60 FPS incluso con miles de lotes almacenados.
final class ResumenLotes {
  const ResumenLotes({
    required this.totalLotes,
    required this.totalKilos,
    required this.pendientesSync,
  });

  final int totalLotes;
  final double totalKilos;
  final int pendientesSync;
}

/// Repositorio local que encapsula las 4 operaciones CRUD, transacciones Batch
/// asíncronas y consultas filtradas sobre la tabla SQLite `lotes_uva`.
class LoteRepository {
  LoteRepository({AgroDatabase? database})
      : _database = database ?? AgroDatabase.instance;

  final AgroDatabase _database;

  void _validarLote(LoteUva lote) {
    if (lote.productor.trim().isEmpty) {
      throw ArgumentError('El nombre del productor es obligatorio.');
    }
    if (lote.parcela.trim().isEmpty) {
      throw ArgumentError('La parcela o comunidad es obligatoria.');
    }
    if (lote.kilosCosechados <= 0) {
      throw ArgumentError('Los kilos cosechados deben ser mayores a 0.');
    }
    if (lote.gradosBrix < 0 || lote.gradosBrix > 40) {
      throw ArgumentError('Los grados Brix deben estar entre 0 y 40.');
    }
  }

  ({String? where, List<Object?>? args}) _construirFiltros({
    required String query,
    required String variedad,
  }) {
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    final texto = query.trim().toLowerCase();
    if (texto.isNotEmpty) {
      whereClauses.add(
        '(LOWER(productor) LIKE ? OR LOWER(parcela) LIKE ? OR LOWER(estado_calidad) LIKE ?)',
      );
      final patron = '%$texto%';
      whereArgs.addAll([patron, patron, patron]);
    }

    if (variedad != 'Todas') {
      whereClauses.add('variedad = ?');
      whereArgs.add(variedad);
    }

    return (
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      args: whereArgs.isEmpty ? null : whereArgs,
    );
  }

  /// CREATE: Inserta un nuevo lote con estadoSync = 'PENDIENTE'.
  Future<LoteUva> crearLote(LoteUva lote) async {
    _validarLote(lote);
    final db = await _database.database;
    final lotePendiente = lote.copyWith(
      productor: lote.productor.trim(),
      parcela: lote.parcela.trim(),
      estadoSync: 'PENDIENTE',
    );
    final nuevoId = await db.insert(
      AgroDatabase.tableLotes,
      lotePendiente.toMap(),
    );
    return lotePendiente.copyWith(id: nuevoId);
  }

  /// CREATE EN LOTE (Batch): Inserta un bloque completo dentro de una única
  /// transacción asíncrona de SQLite para evitar bloqueos de E/S.
  Future<void> insertarLotesEnBloque(List<LoteUva> bloque) async {
    if (bloque.isEmpty) return;
    final db = await _database.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final lote in bloque) {
        batch.insert(AgroDatabase.tableLotes, lote.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  /// READ: Lista los lotes filtrados con límite opcional para mantener UI fluida.
  Future<List<LoteUva>> obtenerLotes({
    String query = '',
    String variedad = 'Todas',
    int? limit = 200,
  }) async {
    final db = await _database.database;
    final filtros = _construirFiltros(query: query, variedad: variedad);

    final rows = await db.query(
      AgroDatabase.tableLotes,
      where: filtros.where,
      whereArgs: filtros.args,
      orderBy: 'id DESC',
      limit: limit,
    );

    return rows.map(LoteUva.fromMap).toList(growable: false);
  }

  /// READ AGREGADO: Calcula conteo total, kilos y pendientes directamente en SQL.
  Future<ResumenLotes> obtenerResumen({
    String query = '',
    String variedad = 'Todas',
  }) async {
    final db = await _database.database;
    final filtros = _construirFiltros(query: query, variedad: variedad);
    final whereSql = filtros.where == null ? '' : 'WHERE ${filtros.where}';

    final rows = await db.rawQuery('''
      SELECT
        COUNT(*) AS total_lotes,
        COALESCE(SUM(kilos_cosechados), 0.0) AS total_kilos,
        COALESCE(SUM(CASE WHEN estado_sync = 'PENDIENTE' THEN 1 ELSE 0 END), 0) AS pendientes_sync
      FROM ${AgroDatabase.tableLotes}
      $whereSql
    ''', filtros.args);

    final row = rows.first;
    return ResumenLotes(
      totalLotes: (row['total_lotes'] as num?)?.toInt() ?? 0,
      totalKilos: (row['total_kilos'] as num?)?.toDouble() ?? 0.0,
      pendientesSync: (row['pendientes_sync'] as num?)?.toInt() ?? 0,
    );
  }

  /// UPDATE: Actualiza un lote existente y marca estadoSync = 'PENDIENTE'.
  Future<int> actualizarLote(LoteUva lote) async {
    if (lote.id == null) {
      throw ArgumentError('No se puede actualizar un lote sin ID.');
    }
    _validarLote(lote);
    final db = await _database.database;
    final actualizado = lote.copyWith(
      productor: lote.productor.trim(),
      parcela: lote.parcela.trim(),
      estadoSync: 'PENDIENTE',
    );
    return db.update(
      AgroDatabase.tableLotes,
      actualizado.toMap(),
      where: 'id = ?',
      whereArgs: [lote.id],
    );
  }

  /// UPDATE MASIVO: Marca todos los lotes pendientes como SINCRONIZADO tras éxito de red.
  Future<int> marcarPendientesSincronizados() async {
    final db = await _database.database;
    return db.update(
      AgroDatabase.tableLotes,
      {'estado_sync': 'SINCRONIZADO'},
      where: 'estado_sync = ?',
      whereArgs: ['PENDIENTE'],
    );
  }

  /// DELETE: Elimina un lote por su clave primaria.
  Future<int> eliminarLote(int id) async {
    final db = await _database.database;
    return db.delete(
      AgroDatabase.tableLotes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// DELETE DE SIMULACIÓN: Borra únicamente los registros generados por prueba de estrés.
  Future<int> eliminarLotesSimulados() async {
    final db = await _database.database;
    return db.delete(
      AgroDatabase.tableLotes,
      where: 'parcela LIKE ?',
      whereArgs: ['[SIM]%'],
    );
  }
}