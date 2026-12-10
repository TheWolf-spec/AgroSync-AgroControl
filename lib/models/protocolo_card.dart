/// Categorías técnicas de protocolos vitivinícolas en Uriondo, Tarija.
enum CategoriaProtocolo {
  cosecha('Cosecha y Brix'),
  cadenaFrio('Cadena de Frío'),
  sanidad('Sanidad e Inocuidad'),
  clima('Gestión de Heladas');

  const CategoriaProtocolo(this.etiqueta);
  final String etiqueta;
}

/// Autoevaluación del operario tras comparar su recuerdo con el protocolo.
enum CalificacionRecall {
  olvidado('Olvidado'),
  bien('Bien'),
  facil('Fácil');

  const CalificacionRecall(this.etiqueta);
  final String etiqueta;
}

/// Fase actual de la sesión de Active Recall.
enum FaseRecall {
  respondiendo,
  revelado,
  finalizado,
}

/// Tarjeta inmutable de protocolo de campo para verificación por Active Recall.
final class ProtocoloCard {
  const ProtocoloCard({
    required this.id,
    required this.categoria,
    required this.pregunta,
    required this.respuestaOficial,
    required this.notaCampo,
  });

  final String id;
  final CategoriaProtocolo categoria;
  final String pregunta;
  final String respuestaOficial;
  final String notaCampo;
}