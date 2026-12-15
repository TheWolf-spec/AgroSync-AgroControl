import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import 'database.dart';

typedef JsonMap = Map<String, dynamic>;

/// Resumen de cada ciclo de sincronización PUSH + PULL.
class SyncResult {
  const SyncResult({
    required this.enviadosPush,
    required this.insertadosServidor,
    required this.actualizadosServidor,
    required this.conflictosServidorGana,
    required this.recibidosPull,
  });

  final int enviadosPush;
  final int insertadosServidor;
  final int actualizadosServidor;
  final int conflictosServidorGana;
  final int recibidosPull;

  String get resumen =>
      'PUSH: $enviadosPush enviados '
      '(+$insertadosServidor nuevos, ~$actualizadosServidor act., '
      '$conflictosServidorGana LWW servidor) | '
      'PULL: $recibidosPull recibidos';
}

/// Motor de sincronización Offline-First:
/// - Ejecuta llamadas HTTP FUERA de las transacciones SQLite.
/// - Envuelve escrituras por lotes en `db.transaction()`.
/// - Aplica Last-Write-Wins (LWW) por `updatedAtMs` (Epoch UTC) y Soft Delete.
class SyncEngine {
  SyncEngine(this.db, this.baseUrl);

  final AppDatabase db;
  final String baseUrl;

  Future<SyncResult> synchronize({int lastSyncMs = 0}) async {
    int enviadosPush = 0;
    int insSrv = 0;
    int actSrv = 0;
    int lwwSrv = 0;

    // 1. PUSH: Obtener registros pendientes locales (insert, update, delete)
    final pending = await (db.select(db.lotesUva)
          ..where((t) => t.syncStatus.equalsValue(SyncStatus.synced).not()))
        .get();

    if (pending.isNotEmpty) {
      enviadosPush = pending.length;

      // Enviar JSON por HTTP POST a "$baseUrl/push" (FUERA de db.transaction)
      final pushResponse = await _sendPushBatch(pending);
      insSrv = (pushResponse['insertados'] as num?)?.toInt() ?? 0;
      actSrv = (pushResponse['actualizados'] as num?)?.toInt() ?? 0;
      lwwSrv = (pushResponse['conflictosServidorGana'] as num?)?.toInt() ?? 0;

      // Actualizar estado local en transacción atómica
      await db.transaction(() async {
        for (final item in pending) {
          if (item.isDeleted) {
            await (db.delete(db.lotesUva)..where((t) => t.id.equals(item.id)))
                .go();
          } else {
            await (db.update(db.lotesUva)..where((t) => t.id.equals(item.id)))
                .write(
              LotesUvaCompanion(
                remoteId: Value(item.id),
                syncStatus: const Value(SyncStatus.synced),
              ),
            );
          }
        }
      });
    }

    // 2. PULL: Descargar cambios desde Windows (FUERA de db.transaction)
    final remoteList = await _fetchRemoteChanges(lastSyncMs);

    // Aplicar cambios remotos en transacción atómica respetando LWW y Soft Delete
    await db.transaction(() async {
      for (final remote in remoteList) {
        final remoteId = remote['id'] as String;
        final remoteUpdatedAtMs = (remote['updatedAtMs'] as num).toInt();
        final remoteIsDeleted = remote['isDeleted'] as bool? ?? false;

        final local = await (db.select(db.lotesUva)
              ..where((t) => t.id.equals(remoteId)))
            .getSingleOrNull();

        if (remoteIsDeleted) {
          await (db.delete(db.lotesUva)..where((t) => t.id.equals(remoteId)))
              .go();
        } else if (local == null ||
            local.syncStatus == SyncStatus.synced ||
            remoteUpdatedAtMs > local.updatedAtMs) {
          await db.into(db.lotesUva).insertOnConflictUpdate(
                LotesUvaCompanion.insert(
                  id: remoteId,
                  remoteId: Value(remoteId),
                  productor: remote['productor'] as String? ?? '',
                  parcela: remote['parcela'] as String? ?? '',
                  variedad:
                      remote['variedad'] as String? ?? 'Moscatel de Alejandría',
                  kilosCosechados:
                      (remote['kilosCosechados'] as num?)?.toDouble() ?? 0.0,
                  gradosBrix: (remote['gradosBrix'] as num?)?.toDouble() ?? 0.0,
                  estadoCalidad: Value(
                    remote['estadoCalidad'] as String? ?? 'Aprobado',
                  ),
                  fechaRegistro: remote['fechaRegistro'] as String? ?? '',
                  syncStatus: SyncStatus.synced,
                  updatedAtMs: remoteUpdatedAtMs,
                  isDeleted: const Value(false),
                ),
              );
        }
      }
    });

    return SyncResult(
      enviadosPush: enviadosPush,
      insertadosServidor: insSrv,
      actualizadosServidor: actSrv,
      conflictosServidorGana: lwwSrv,
      recibidosPull: remoteList.length,
    );
  }

  Future<JsonMap> _sendPushBatch(List<LoteUvaLocal> items) async {
    final uri = Uri.parse('$baseUrl/push');
    final body = items
        .map(
          (item) => {
            'id': item.id,
            'productor': item.productor,
            'parcela': item.parcela,
            'variedad': item.variedad,
            'kilosCosechados': item.kilosCosechados,
            'gradosBrix': item.gradosBrix,
            'estadoCalidad': item.estadoCalidad,
            'fechaRegistro': item.fechaRegistro,
            'updatedAtMs': item.updatedAtMs,
            'isDeleted': item.isDeleted,
          },
        )
        .toList();

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 5));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Error HTTP ${response.statusCode} en PUSH: ${response.body}',
      );
    }

    return jsonDecode(response.body) as JsonMap;
  }

  Future<List<JsonMap>> _fetchRemoteChanges(int sinceMs) async {
    final uri = Uri.parse('$baseUrl/pull?since=$sinceMs');
    final response = await http.get(uri).timeout(const Duration(seconds: 5));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Error HTTP ${response.statusCode} en PULL: ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded.cast<JsonMap>();
  }
}