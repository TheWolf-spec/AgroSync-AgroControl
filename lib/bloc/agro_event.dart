import '../models/lote_uva.dart';
import '../models/protocolo_card.dart';

/// Eventos (Intents) que la UI despacha hacia AgroBloc.
/// Cubren CRUD SQLite, Active Recall y procesos concurrentes en segundo plano.
sealed class AgroEvent {
  const AgroEvent();
}

// --- Eventos CRUD de Lotes ---
final class CargarLotesEvent extends AgroEvent {
  const CargarLotesEvent();
}

final class AgregarLoteEvent extends AgroEvent {
  const AgregarLoteEvent(this.lote);
  final LoteUva lote;
}

final class EditarLoteEvent extends AgroEvent {
  const EditarLoteEvent(this.lote);
  final LoteUva lote;
}

final class EliminarLoteEvent extends AgroEvent {
  const EliminarLoteEvent(this.id);
  final int id;
}

final class CambiarBusquedaEvent extends AgroEvent {
  const CambiarBusquedaEvent(this.query);
  final String query;
}

final class CambiarFiltroVariedadEvent extends AgroEvent {
  const CambiarFiltroVariedadEvent(this.variedad);
  final String variedad;
}

final class LimpiarMensajesEvent extends AgroEvent {
  const LimpiarMensajesEvent();
}

// --- Eventos de Active Recall (Protocolos de Campo) ---
final class ActualizarIntentoRecallEvent extends AgroEvent {
  const ActualizarIntentoRecallEvent(this.texto);
  final String texto;
}

final class RevelarRespuestaRecallEvent extends AgroEvent {
  const RevelarRespuestaRecallEvent();
}

final class CalificarRecallEvent extends AgroEvent {
  const CalificarRecallEvent(this.calificacion);
  final CalificacionRecall calificacion;
}

final class ReiniciarRecallEvent extends AgroEvent {
  const ReiniciarRecallEvent();
}

final class RepasarOlvidadasRecallEvent extends AgroEvent {
  const RepasarOlvidadasRecallEvent();
}

// --- Eventos de Concurrencia, Isolates y Control de Errores (Act. 6) ---
final class IniciarProcesamientoMasivoEvent extends AgroEvent {
  const IniciarProcesamientoMasivoEvent({this.cantidad = 4000});
  final int cantidad;
}

final class CambiarSimulacionFalloRedEvent extends AgroEvent {
  const CambiarSimulacionFalloRedEvent(this.activo);
  final bool activo;
}

final class SincronizarRedEvent extends AgroEvent {
  const SincronizarRedEvent();
}

final class LimpiarErrorRedEvent extends AgroEvent {
  const LimpiarErrorRedEvent();
}

final class EliminarLotesSimuladosEvent extends AgroEvent {
  const EliminarLotesSimuladosEvent();
}