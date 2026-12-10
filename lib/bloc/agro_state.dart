import '../models/lote_uva.dart';
import '../models/recall_state.dart';

/// Única fuente de verdad inmutable para toda la app (CRUD + Active Recall).
final class AgroState {
  const AgroState({
    this.lotes = const [],
    this.cargando = false,
    this.queryBusqueda = '',
    this.variedadFiltro = 'Todas',
    this.mensajeError,
    this.mensajeExito,
    this.recall = const RecallState(),
  });

  final List<LoteUva> lotes;
  final bool cargando;
  final String queryBusqueda;
  final String variedadFiltro;
  final String? mensajeError;
  final String? mensajeExito;
  final RecallState recall;

  double get totalKilos =>
      lotes.fold(0.0, (acum, lote) => acum + lote.kilosCosechados);

  int get pendientesSync =>
      lotes.where((lote) => lote.estadoSync == 'PENDIENTE').length;

  AgroState copyWith({
    List<LoteUva>? lotes,
    bool? cargando,
    String? queryBusqueda,
    String? variedadFiltro,
    String? mensajeError,
    String? mensajeExito,
    bool limpiarMensajes = false,
    RecallState? recall,
  }) {
    return AgroState(
      lotes: lotes ?? this.lotes,
      cargando: cargando ?? this.cargando,
      queryBusqueda: queryBusqueda ?? this.queryBusqueda,
      variedadFiltro: variedadFiltro ?? this.variedadFiltro,
      mensajeError:
          limpiarMensajes ? null : (mensajeError ?? this.mensajeError),
      mensajeExito:
          limpiarMensajes ? null : (mensajeExito ?? this.mensajeExito),
      recall: recall ?? this.recall,
    );
  }
}