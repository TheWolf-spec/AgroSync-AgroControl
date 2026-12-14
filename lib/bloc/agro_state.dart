import '../models/lote_uva.dart';
import '../models/recall_state.dart';

/// Única fuente de verdad inmutable para toda la app
/// (CRUD SQLite + Active Recall + Concurrencia/Errores).
final class AgroState {
  const AgroState({
    this.lotes = const [],
    this.totalLotesBd = 0,
    this.totalKilosBd = 0.0,
    this.pendientesSyncBd = 0,
    this.cargando = false,
    this.queryBusqueda = '',
    this.variedadFiltro = 'Todas',
    this.mensajeError,
    this.mensajeExito,
    this.recall = const RecallState(),
    this.procesandoMasivo = false,
    this.progresoMasivo = 0.0,
    this.etapaMasivo = '',
    this.ultimoReporteCorruptos,
    this.simularFalloRed = true,
    this.sincronizandoRed = false,
    this.errorRed,
  });

  final List<LoteUva> lotes;
  final int totalLotesBd;
  final double totalKilosBd;
  final int pendientesSyncBd;
  final bool cargando;
  final String queryBusqueda;
  final String variedadFiltro;
  final String? mensajeError;
  final String? mensajeExito;
  final RecallState recall;

  // Estado reactivo de procesamiento masivo y control de errores
  final bool procesandoMasivo;
  final double progresoMasivo;
  final String etapaMasivo;
  final String? ultimoReporteCorruptos;
  final bool simularFalloRed;
  final bool sincronizandoRed;
  final String? errorRed;

  int get totalLotes => totalLotesBd;
  double get totalKilos => totalKilosBd;
  int get pendientesSync => pendientesSyncBd;

  AgroState copyWith({
    List<LoteUva>? lotes,
    int? totalLotesBd,
    double? totalKilosBd,
    int? pendientesSyncBd,
    bool? cargando,
    String? queryBusqueda,
    String? variedadFiltro,
    String? mensajeError,
    String? mensajeExito,
    bool limpiarMensajes = false,
    RecallState? recall,
    bool? procesandoMasivo,
    double? progresoMasivo,
    String? etapaMasivo,
    String? ultimoReporteCorruptos,
    bool limpiarReporteCorruptos = false,
    bool? simularFalloRed,
    bool? sincronizandoRed,
    String? errorRed,
    bool limpiarErrorRed = false,
  }) {
    return AgroState(
      lotes: lotes ?? this.lotes,
      totalLotesBd: totalLotesBd ?? this.totalLotesBd,
      totalKilosBd: totalKilosBd ?? this.totalKilosBd,
      pendientesSyncBd: pendientesSyncBd ?? this.pendientesSyncBd,
      cargando: cargando ?? this.cargando,
      queryBusqueda: queryBusqueda ?? this.queryBusqueda,
      variedadFiltro: variedadFiltro ?? this.variedadFiltro,
      mensajeError:
          limpiarMensajes ? null : (mensajeError ?? this.mensajeError),
      mensajeExito:
          limpiarMensajes ? null : (mensajeExito ?? this.mensajeExito),
      recall: recall ?? this.recall,
      procesandoMasivo: procesandoMasivo ?? this.procesandoMasivo,
      progresoMasivo: progresoMasivo ?? this.progresoMasivo,
      etapaMasivo: etapaMasivo ?? this.etapaMasivo,
      ultimoReporteCorruptos: limpiarReporteCorruptos
          ? null
          : (ultimoReporteCorruptos ?? this.ultimoReporteCorruptos),
      simularFalloRed: simularFalloRed ?? this.simularFalloRed,
      sincronizandoRed: sincronizandoRed ?? this.sincronizandoRed,
      errorRed: limpiarErrorRed ? null : (errorRed ?? this.errorRed),
    );
  }
}