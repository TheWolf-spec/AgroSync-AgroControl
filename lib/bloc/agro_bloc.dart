import 'dart:async';

import '../data/lote_repository.dart';
import '../models/lote_uva.dart';
import 'agro_event.dart';
import 'agro_state.dart';

/// BLoC que ejecuta el ciclo cerrado UDF:
/// Evento -> Repositorio SQLite -> Nuevo AgroState inmutable -> UI.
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

  /// Único punto de entrada para las acciones de la UI.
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
              mensajeError: e.toString().replaceFirst('Invalid argument(s): ', ''),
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
              mensajeError: e.toString().replaceFirst('Invalid argument(s): ', ''),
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

  Future<void> dispose() async {
    await _controller.close();
  }
}