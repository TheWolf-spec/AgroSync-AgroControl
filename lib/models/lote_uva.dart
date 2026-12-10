/// Entidad principal agroindustrial para la gestión y trazabilidad
/// de cosecha de uva en Uriondo, Tarija (modelo inmutable offline-first).
final class LoteUva {
  const LoteUva({
    this.id,
    required this.productor,
    required this.parcela,
    required this.variedad,
    required this.kilosCosechados,
    required this.gradosBrix,
    required this.estadoCalidad,
    this.estadoSync = 'PENDIENTE',
    required this.fechaRegistro,
  });

  final int? id;
  final String productor;
  final String parcela;
  final String variedad;
  final double kilosCosechados;
  final double gradosBrix;
  final String estadoCalidad;
  final String estadoSync;
  final String fechaRegistro;

  static const List<String> variedadesComunes = [
    'Moscatel de Alejandría',
    'Syrah',
    'Cabernet Sauvignon',
    'Malbec',
    'Tannat',
    'Merlot'
  ];

  static const List<String> estadosCalidad = [
    'Aprobado',
    'En revisión',
    'Observado',
  ];

  LoteUva copyWith({
    int? id,
    String? productor,
    String? parcela,
    String? variedad,
    double? kilosCosechados,
    double? gradosBrix,
    String? estadoCalidad,
    String? estadoSync,
    String? fechaRegistro,
  }) {
    return LoteUva(
      id: id ?? this.id,
      productor: productor ?? this.productor,
      parcela: parcela ?? this.parcela,
      variedad: variedad ?? this.variedad,
      kilosCosechados: kilosCosechados ?? this.kilosCosechados,
      gradosBrix: gradosBrix ?? this.gradosBrix,
      estadoCalidad: estadoCalidad ?? this.estadoCalidad,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'productor': productor,
      'parcela': parcela,
      'variedad': variedad,
      'kilos_cosechados': kilosCosechados,
      'grados_brix': gradosBrix,
      'estado_calidad': estadoCalidad,
      'estado_sync': estadoSync,
      'fecha_registro': fechaRegistro,
    };
  }

  factory LoteUva.fromMap(Map<String, Object?> map) {
    return LoteUva(
      id: map['id'] as int?,
      productor: map['productor'] as String,
      parcela: map['parcela'] as String,
      variedad: map['variedad'] as String,
      kilosCosechados: (map['kilos_cosechados'] as num).toDouble(),
      gradosBrix: (map['grados_brix'] as num).toDouble(),
      estadoCalidad: map['estado_calidad'] as String,
      estadoSync: map['estado_sync'] as String? ?? 'PENDIENTE',
      fechaRegistro: map['fecha_registro'] as String,
    );
  }
}
