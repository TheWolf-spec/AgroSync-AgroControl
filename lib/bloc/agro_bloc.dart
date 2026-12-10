import 'dart:async';

import '../data/lote_repository.dart';
import '../data/protocolos_data.dart';
import '../models/lote_uva.dart';
import '../models/protocolo_card.dart';
import '../models/recall_state.dart';
import 'agro_event.dart';
import 'agro_state.dart';

/// BLoC que ejecuta el ciclo cerrado UDF:
/// Evento -> Lógica / Repositorio SQLite -> Nuevo AgroState inmutable -> UI.
class AgroBloc {
  AgroBloc({LoteRepository? repository})
      : _repository = repository ?? LoteRepository();

  final LoteRepository _repository;
  final StreamController<AgroState> _controller =
      StreamController<AgroState>.broadcast();

  AgroState _state = const AgroState();

  AgroState get state => _state;
  Stream<AgroState> get stream => _controller.stream;

  void _emit(AgroState nuevoEstado) {
    _state = nuevoEstado;
    if (!_controller.isClosed) {
      _controller.add(nuevoEstado);
    }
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
      );
      _emit(
        _state.copyWith(
          lotes: lotes,
          cargando: false,
          limpiarMensajes: true,
        ).copyWith(mensajeExito: mensajeExito),
      );
    } catch (e) {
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
      _emit(
        _state.copyWith(cargando: false, limpiarMensajes: true).copyWith(
              mensajeError: 'Error al eliminar el lote: $e',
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
    await _controller.close();
  }
}