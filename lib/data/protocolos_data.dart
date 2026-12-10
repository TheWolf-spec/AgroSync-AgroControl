import '../models/protocolo_card.dart';

/// Mazo fijo de 7 protocolos críticos de campo para operarios de Uriondo, Tarija.
const List<ProtocoloCard> protocolosUriondo = <ProtocoloCard>[
  ProtocoloCard(
    id: 'prot-brix-moscatel',
    categoria: CategoriaProtocolo.cosecha,
    pregunta:
        '¿Cuál es el rango óptimo de grados °Brix para cosechar uva Moscatel de Alejandría destinada a singani o vino aromático?',
    respuestaOficial:
        'Entre 20 °Brix y 22.5 °Brix, buscando equilibrio entre concentración de azúcar y acidez natural.',
    notaCampo:
        'Tomar muestra representativa de al menos 10 racimos de distintas hileras antes de autorizar la vendimia.',
  ),
  ProtocoloCard(
    id: 'prot-horario-cosecha',
    categoria: CategoriaProtocolo.cadenaFrio,
    pregunta:
        '¿En qué franja horaria debe realizarse la vendimia en Uriondo para evitar oxidación y fermentación prematura?',
    respuestaOficial:
        'Durante las primeras horas de la mañana (06:00 a 10:30), cuando la fruta mantiene baja temperatura.',
    notaCampo:
        'Mantener las cajas cosecheras a la sombra y trasladar a bodega en menos de 3 horas tras el corte.',
  ),
  ProtocoloCard(
    id: 'prot-cajas-capacidad',
    categoria: CategoriaProtocolo.sanidad,
    pregunta:
        '¿Cuál es el peso máximo recomendado por caja cosechera plástica para evitar aplastamiento del grano?',
    respuestaOficial:
        'Entre 18 kg y 20 kg por caja perforada y desinfectada, evitando apilar sin ventilación.',
    notaCampo:
        'El aplastamiento libera mosto en campo y acelera la proliferación de bacterias acéticas.',
  ),
  ProtocoloCard(
    id: 'prot-carencia-fito',
    categoria: CategoriaProtocolo.sanidad,
    pregunta:
        '¿Qué norma obligatoria debe verificarse antes de cosechar una parcela tratada con fungicidas?',
    respuestaOficial:
        'Respetar estrictamente el periodo de carencia indicado en la etiqueta (generalmente de 14 a 21 días según el producto).',
    notaCampo:
        'Registrar siempre la última fecha de aplicación en el cuaderno de campo para trazabilidad del lote.',
  ),
  ProtocoloCard(
    id: 'prot-helada-tardia',
    categoria: CategoriaProtocolo.clima,
    pregunta:
        '¿Qué acción preventiva se aplica ante alerta de helada tardía en brotación en el Valle Central de Tarija?',
    respuestaOficial:
        'Mantener el suelo húmedo y libre de maleza alta, y activar riego por aspersión o control térmico antes de descender a 0 °C.',
    notaCampo:
        'El suelo compacto y húmedo absorbe más calor diurno y lo libera durante la madrugada.',
  ),
  ProtocoloCard(
    id: 'prot-rechazo-lote',
    categoria: CategoriaProtocolo.cosecha,
    pregunta:
        '¿Bajo qué condición sanitaria debe marcarse un lote como "Observado" al llegar al acopio?',
    respuestaOficial:
        'Cuando supera el 5% de racimos con podredumbre (Botrytis), daño severo por granizo o presencia de cuerpos extraños.',
    notaCampo:
        'Separar el lote observado para selección manual en mesa antes de mezclarlo con fruta aprobada.',
  ),
  ProtocoloCard(
    id: 'prot-desinfeccion-tijeras',
    categoria: CategoriaProtocolo.sanidad,
    pregunta:
        '¿Qué procedimiento de higiene debe aplicarse a las tijeras de vendimia al cambiar de parcela o tras cortar racimos enfermos?',
    respuestaOficial:
        'Lavar y desinfectar las hojas con solución de hipoclorito de sodio diluido o alcohol al 70% antes de continuar la cosecha.',
    notaCampo:
        'Evita la transmisión mecánica de hongos (Botrytis u oídio) y la contaminación cruzada entre lotes sanos.',
  ),
];
