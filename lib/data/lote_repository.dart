import '../models/lote_uva.dart';
import 'agro_database.dart';

/// Repositorio local que encapsula las 4 operaciones CRUD y consultas filtradas
/// sobre la tabla SQLite `lotes_uva`.
class LoteRepository {
  LoteRepository({AgroDatabase? database})
      : _database = database ?? AgroDatabase.instance;

  final AgroDatabase _database;

  /// Validación de dominio antes de persistir en SQLite.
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

  /// READ: Lista los lotes con soporte de búsqueda por texto y filtro por variedad.
  Future<List<LoteUva>> obtenerLotes({
    String query = '',
    String variedad = 'Todas',
  }) async {
    final db = await _database.database;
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

    final rows = await db.query(
      AgroDatabase.tableLotes,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'id DESC',
    );

    return rows.map(LoteUva.fromMap).toList(growable: false);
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

  /// DELETE: Elimina un lote por su clave primaria.
  Future<int> eliminarLote(int id) async {
    final db = await _database.database;
    return db.delete(
      AgroDatabase.tableLotes,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}