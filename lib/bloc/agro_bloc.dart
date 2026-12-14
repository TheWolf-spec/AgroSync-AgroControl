import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import '../data/lote_repository.dart';
import '../data/protocolos_data.dart';
import '../models/lote_uva.dart';
import '../models/protocolo_card.dart';
import '../models/recall_state.dart';
import '../services/lote_isolate_processor.dart';
import 'agro_event.dart';
import 'agro_state.dart';

/// BLoC que ejecuta el ciclo cerrado UDF y gestiona concurrencia segura:
/// - E/S asíncrona en SQLite (Future + Batch)
/// - CPU paralela en Isolate.run()
/// - Flujo reactivo continuo vía StreamController
/// - Control resiliente de errores y ciclo de vida
class AgroBloc {
  AgroBloc({
    LoteRepository? repository,
    NetworkSyncService? networkService,
  })  : _repository = repository ?? LoteRepository(),
        _networkService = networkService ?? const NetworkSyncService();

  final LoteRepository _repository;
  final NetworkSyncService _networkService;
  final StreamController<AgroState> _controller =
      StreamController<AgroState>.broadcast();

  AgroState _state = const AgroState();

  AgroState get state => _state;
  Stream<AgroState> get stream => _controller.stream;

  void _emit(AgroState nuevoEstado) {
    if (_controller.isClosed) return;
    _state = nuevoEstado;
    _controller.add(nuevoEstado);
  }

  /// Único punto de entrada para las acciones de toda la aplicación.
  void dispatch(AgroEvent event) {
    switch (event) {
      case CargarLotesEvent():
        _cargarLotes();
      case AgregarLoteEvent(:final lote):
        _agregarLote(lote);
      case EditarLoteEvent(:final lote):
        _editarLote(lote);
      case EliminarLoteEvent(:final id):
        _eliminarLote(id);
      case CambiarBusquedaEvent(:final query):
        _emit(_state.copyWith(queryBusqueda: query, limpiarMensajes: true));
        _cargarLotes(mostrarSpinner: false);
      case CambiarFiltroVariedadEvent(:final variedad):
        _emit(_state.copyWith(variedadFiltro: variedad, limpiarMensajes: true));
        _cargarLotes(mostrarSpinner: false);
      case LimpiarMensajesEvent():
        _emit(_state.copyWith(limpiarMensajes: true));
      case ActualizarIntentoRecallEvent(:final texto):
        _actualizarIntentoRecall(texto);
      case RevelarRespuestaRecallEvent():
        _revelarRespuestaRecall();
      case CalificarRecallEvent(:final calificacion):
        _calificarRecall(calificacion);
      case ReiniciarRecallEvent():
        _emit(_state.copyWith(recall: RecallState.inicial(protocolosUriondo)));
      case RepasarOlvidadasRecallEvent():
        _repasarOlvidadasRecall();
      case IniciarProcesamientoMasivoEvent(:final cantidad):
        _procesarLotesMasivos(cantidad);
      case CambiarSimulacionFalloRedEvent(:final activo):
        _emit(
          _state.copyWith(
            simularFalloRed: activo,
            limpiarErrorRed: !activo,
          ),
        );
      case SincronizarRedEvent():
        _sincronizarRed();
      case LimpiarErrorRedEvent():
        _emit(_state.copyWith(limpiarErrorRed: true));
      case EliminarLotesSimuladosEvent():
        _eliminarLotesSimulados();
    }
  }

  Future<void> _cargarLotes({
    bool mostrarSpinner = true,
    String? mensajeExito,
  }) async {
    if (mostrarSpinner) {
      _emit(_state.copyWith(cargando: true, limpiarMensajes: true));
    }
    try {
      final lotes = await _repository.obtenerLotes(
        query: _state.queryBusqueda,
        variedad: _state.variedadFiltro,
        limit: 200,
      );
      final resumen = await _repository.obtenerResumen(
        query: _state.queryBusqueda,
        variedad: _state.variedadFiltro,
      );
      if (_controller.isClosed) return;
      _emit(
        _state.copyWith(
          lotes: lotes,
          totalLotesBd: resumen.totalLotes,
          totalKilosBd: resumen.totalKilos,
          pendientesSyncBd: resumen.pendientesSync,
          cargando: false,
          limpiarMensajes: true,
        ).copyWith(mensajeExito: mensajeExito),
      );
    } catch (e) {
      if (_controller.isClosed) return;
      _emit(
        _state.copyWith(
          cargando: false,
          limpiarMensajes: true,
        ).copyWith(mensajeError: 'Error al leer la base de datos: $e'),
      );
    }
  }

  Future<void> _agregarLote(LoteUva lote) async {
    _emit(_state.copyWith(cargando: true, limpiarMensajes: true));
    try {
      await _repository.crearLote(lote);
      await _cargarLotes(
        mostrarSpinner: false,
        mensajeExito: 'Lote registrado localmente (PENDIENTE de sincronización).',
      );
    } catch (e) {
      if (_controller.isClosed) return;
      _emit(
        _state.copyWith(cargando: false, limpiarMensajes: true).copyWith(
              mensajeError:
                  e.toString().replaceFirst('Invalid argument(s): ', ''),
            ),
      );
    }
  }

  Future<void> _editarLote(LoteUva lote) async {
    _emit(_state.copyWith(cargando: true, limpiarMensajes: true));
    try {
      await _repository.actualizarLote(lote);
      await _cargarLotes(
        mostrarSpinner: false,
        mensajeExito: 'Lote #${lote.id} actualizado correctamente.',
      );
    } catch (e) {
      if (_controller.isClosed) return;
      _emit(
        _state.copyWith(cargando: false, limpiarMensajes: true).copyWith(
              mensajeError:
                  e.toString().replaceFirst('Invalid argument(s): ', ''),
            ),
      );
    }
  }

  Future<void> _eliminarLote(int id) async {
    _emit(_state.copyWith(cargando: true, limpiarMensajes: true));
    try {
      await _repository.eliminarLote(id);
      await _cargarLotes(
        mostrarSpinner: false,
        mensajeExito: 'Lote #$id eliminado de SQLite.',
      );
    } catch (e) {
      if (_controller.isClosed) return;
      _emit(
        _state.copyWith(cargando: false, limpiarMensajes: true).copyWith(
              mensajeError: 'Error al eliminar el lote: $e',
            ),
      );
    }
  }

  /// Fase 1 (CPU): Isolate.run() genera y valida 4.000 lotes aislando corruptos.
  /// Fase 2 (E/S): Inserción progresiva por bloques Batch en SQLite actualizando Stream.
  Future<void> _procesarLotesMasivos(int cantidad) async {
    if (_state.procesandoMasivo) return;

    debugPrint('[AgroControl] Iniciando carga masiva de $cantidad lotes...');
    _emit(
      _state.copyWith(
        procesandoMasivo: true,
        progresoMasivo: 0.05,
        etapaMasivo: 'Fase 1 (Isolate CPU): generando y validando $cantidad lotes...',
        limpiarMensajes: true,
        limpiarReporteCorruptos: true,
      ),
    );

    try {
      // Ejecución paralela real en un núcleo separado (sin congelar Main Isolate)
      final resultado = await Isolate.run(
        () => generarYValidarLotesEnIsolate(cantidad),
      );
      if (_controller.isClosed) return;

      debugPrint(
        '[Isolate] Completado en ${resultado.duracionMs} ms -> '
        '${resultado.lotesValidos.length} válidos, '
        '${resultado.totalDescartados} corruptos aislados.',
      );

      final validos = resultado.lotesValidos;
      const tamanoBloque = 200;
      final totalBloques = (validos.length / tamanoBloque).ceil();

      for (var b = 0; b < totalBloques; b++) {
        if (_controller.isClosed) return;

        final inicio = b * tamanoBloque;
        final fin = (inicio + tamanoBloque).clamp(0, validos.length);
        final bloque = validos.sublist(inicio, fin);

        await _repository.insertarLotesEnBloque(bloque);
        // Pausa controlada para observar actualización reactiva (4-5 s totales)
        await Future<void>.delayed(const Duration(milliseconds: 220));
        if (_controller.isClosed) return;

        final lotesActualizados = await _repository.obtenerLotes(
          query: _state.queryBusqueda,
          variedad: _state.variedadFiltro,
          limit: 200,
        );
        final resumen = await _repository.obtenerResumen(
          query: _state.queryBusqueda,
          variedad: _state.variedadFiltro,
        );
        if (_controller.isClosed) return;

        final progreso = 0.1 + (0.9 * ((b + 1) / totalBloques));
        _emit(
          _state.copyWith(
            lotes: lotesActualizados,
            totalLotesBd: resumen.totalLotes,
            totalKilosBd: resumen.totalKilos,
            pendientesSyncBd: resumen.pendientesSync,
            progresoMasivo: progreso,
            etapaMasivo:
                'Fase 2 (Batch SQLite): bloque ${b + 1}/$totalBloques ($fin / ${validos.length} válidos)',
          ),
        );
      }

      if (_controller.isClosed) return;
      debugPrint(
        '[BatchSQLite] Procesamiento masivo finalizado sin bloqueos de UI.',
      );
      _emit(
        _state.copyWith(
          procesandoMasivo: false,
          progresoMasivo: 1.0,
          etapaMasivo: 'Carga masiva completada',
          ultimoReporteCorruptos: resultado.resumenTexto,
          mensajeExito:
              '${validos.length} lotes guardados (${resultado.totalDescartados} corruptos aislados).',
        ),
      );
    } catch (e) {
      if (_controller.isClosed) return;
      debugPrint('[ErrorControlado] Fallo en procesamiento masivo: $e');
      _emit(
        _state.copyWith(
          procesandoMasivo: false,
          progresoMasivo: 0.0,
          etapaMasivo: '',
          mensajeError: 'Error controlado en procesamiento masivo: $e',
        ),
      );
    }
  }

  /// Control de fallo de red / TimeoutException / SocketException con reintento.
  Future<void> _sincronizarRed() async {
    if (_state.sincronizandoRed) return;

    if (_state.pendientesSyncBd == 0) {
      _emit(
        _state.copyWith(
          limpiarErrorRed: true,
          limpiarMensajes: true,
        ).copyWith(mensajeExito: 'No existen lotes pendientes de sincronizar.'),
      );
      return;
    }

    _emit(
      _state.copyWith(
        sincronizandoRed: true,
        limpiarErrorRed: true,
        limpiarMensajes: true,
      ),
    );

    try {
      await _networkService.sincronizarPendientes(
        cantidadPendientes: _state.pendientesSyncBd,
        simularFalloRed: _state.simularFalloRed,
      );
      final actualizados = await _repository.marcarPendientesSincronizados();
      if (_controller.isClosed) return;

      await _cargarLotes(
        mostrarSpinner: false,
        mensajeExito: '$actualizados lotes sincronizados con éxito.',
      );
    } on TimeoutException catch (e) {
      if (_controller.isClosed) return;
      debugPrint('[Red] TimeoutException capturada: ${e.message}');
      _emit(
        _state.copyWith(
          errorRed:
              'TimeoutException: ${e.message ?? "Tiempo de espera agotado."} '
              'Tus ${_state.pendientesSyncBd} lotes siguen seguros en SQLite.',
        ),
      );
    } on SocketException catch (e) {
      if (_controller.isClosed) return;
      debugPrint('[Red] SocketException capturada: ${e.message}');
      _emit(
        _state.copyWith(
          errorRed:
              'SocketException: ${e.message} '
              'Tus datos permanecen protegidos localmente.',
        ),
      );
    } catch (e) {
      if (_controller.isClosed) return;
      debugPrint('[Red] Excepción controlada: $e');
      _emit(
        _state.copyWith(
          errorRed: 'Error de red controlado: $e',
        ),
      );
    } finally {
      if (!_controller.isClosed) {
        _emit(_state.copyWith(sincronizandoRed: false));
      }
    }
  }

  Future<void> _eliminarLotesSimulados() async {
    _emit(_state.copyWith(cargando: true, limpiarMensajes: true));
    try {
      final eliminados = await _repository.eliminarLotesSimulados();
      await _cargarLotes(
        mostrarSpinner: false,
        mensajeExito: 'Se eliminaron $eliminados lotes de simulación [SIM].',
      );
    } catch (e) {
      if (_controller.isClosed) return;
      _emit(
        _state.copyWith(cargando: false, limpiarMensajes: true).copyWith(
              mensajeError: 'Error al limpiar lotes simulados: $e',
            ),
      );
    }
  }

  void _actualizarIntentoRecall(String texto) {
    if (_state.recall.fase != FaseRecall.respondiendo) return;
    _emit(
      _state.copyWith(
        recall: _state.recall.copyWith(intentoActual: texto),
      ),
    );
  }

  void _revelarRespuestaRecall() {
    if (!_state.recall.puedeComprobar) return;
    _emit(
      _state.copyWith(
        recall: _state.recall.copyWith(fase: FaseRecall.revelado),
      ),
    );
  }

  void _calificarRecall(CalificacionRecall calificacion) {
    final recall = _state.recall;
    if (recall.fase != FaseRecall.revelado) return;

    final nuevasCalificaciones =
        Map<String, CalificacionRecall>.from(recall.calificaciones)
          ..[recall.tarjetaActual.id] = calificacion;
    final inmutables =
        Map<String, CalificacionRecall>.unmodifiable(nuevasCalificaciones);

    final esUltima = recall.indiceActual >= recall.totalTarjetas - 1;
    if (esUltima) {
      _emit(
        _state.copyWith(
          recall: recall.copyWith(
            calificaciones: inmutables,
            fase: FaseRecall.finalizado,
            intentoActual: '',
          ),
        ),
      );
    } else {
      _emit(
        _state.copyWith(
          recall: recall.copyWith(
            calificaciones: inmutables,
            indiceActual: recall.indiceActual + 1,
            fase: FaseRecall.respondiendo,
            intentoActual: '',
          ),
        ),
      );
    }
  }

  void _repasarOlvidadasRecall() {
    final olvidadas = _state.recall.tarjetasOlvidadas;
    if (olvidadas.isEmpty) return;
    _emit(_state.copyWith(recall: RecallState.inicial(olvidadas)));
  }

  Future<void> dispose() async {
    debugPrint('[CicloVida] AgroBloc.dispose(): cerrando StreamController.');
    await _controller.close();
  }
}