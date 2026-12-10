import '../models/lote_uva.dart';

/// Eventos (Intents) que la UI despacha hacia AgroBloc.
/// La interfaz nunca muta listas ni llama directamente a SQLite.
sealed class AgroEvent {
  const AgroEvent();
}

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