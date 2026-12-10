import '../models/lote_uva.dart';

/// Única fuente de verdad inmutable para el ciclo UDF (UI = f(Estado)).
final class AgroState {
  const AgroState({
    this.lotes = const [],
    this.cargando = false,
    this.queryBusqueda = '',
    this.variedadFiltro = 'Todas',
    this.mensajeError,
    this.mensajeExito,
  });

  final List<LoteUva> lotes;
  final bool cargando;
  final String queryBusqueda;
  final String variedadFiltro;
  final String? mensajeError;
  final String? mensajeExito;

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
    );
  }
}