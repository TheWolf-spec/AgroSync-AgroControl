import '../data/protocolos_data.dart';
import 'protocolo_card.dart';

/// Estado inmutable del módulo Active Recall integrado dentro de AgroState.
final class RecallState {
  const RecallState({
    this.mazo = protocolosUriondo,
    this.indiceActual = 0,
    this.fase = FaseRecall.respondiendo,
    this.intentoActual = '',
    this.calificaciones = const {},
  });

  factory RecallState.inicial(List<ProtocoloCard> mazo) {
    return RecallState(mazo: mazo);
  }

  final List<ProtocoloCard> mazo;
  final int indiceActual;
  final FaseRecall fase;
  final String intentoActual;
  final Map<String, CalificacionRecall> calificaciones;

  int get totalTarjetas => mazo.length;

  ProtocoloCard get tarjetaActual =>
      mazo[indiceActual.clamp(0, mazo.length - 1)];

  bool get puedeComprobar =>
      fase == FaseRecall.respondiendo && intentoActual.trim().isNotEmpty;

  int get totalOlvidado => calificaciones.values
      .where((c) => c == CalificacionRecall.olvidado)
      .length;

  int get totalBien =>
      calificaciones.values.where((c) => c == CalificacionRecall.bien).length;

  int get totalFacil =>
      calificaciones.values.where((c) => c == CalificacionRecall.facil).length;

  List<ProtocoloCard> get tarjetasOlvidadas => mazo
      .where((t) => calificaciones[t.id] == CalificacionRecall.olvidado)
      .toList(growable: false);

  int get porcentajeRecordado {
    if (totalTarjetas == 0) return 0;
    return (((totalBien + totalFacil) / totalTarjetas) * 100).round();
  }

  RecallState copyWith({
    List<ProtocoloCard>? mazo,
    int? indiceActual,
    FaseRecall? fase,
    String? intentoActual,
    Map<String, CalificacionRecall>? calificaciones,
  }) {
    return RecallState(
      mazo: mazo ?? this.mazo,
      indiceActual: indiceActual ?? this.indiceActual,
      fase: fase ?? this.fase,
      intentoActual: intentoActual ?? this.intentoActual,
      calificaciones: calificaciones ?? this.calificaciones,
    );
  }
}