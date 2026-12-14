import 'dart:async';
import 'dart:io';

import '../models/lote_uva.dart';

/// Resultado inmutable devuelto por el Isolate de CPU tras generar y validar
/// miles de registros agroindustriales aislando los datos corruptos.
final class ResultadoProcesamientoIsolate {
  const ResultadoProcesamientoIsolate({
    required this.totalGenerados,
    required this.lotesValidos,
    required this.descartadosKilosInvalidos,
    required this.descartadosProductorVacio,
    required this.descartadosBrixFueraRango,
    required this.duracionMs,
    required this.kilosValidosTotales,
  });

  final int totalGenerados;
  final List<LoteUva> lotesValidos;
  final int descartadosKilosInvalidos;
  final int descartadosProductorVacio;
  final int descartadosBrixFueraRango;
  final int duracionMs;
  final double kilosValidosTotales;

  int get totalDescartados =>
      descartadosKilosInvalidos +
      descartadosProductorVacio +
      descartadosBrixFueraRango;

  String get resumenTexto =>
      'Válidos guardados: ${lotesValidos.length} | '
      'Corruptos aislados: $totalDescartados '
      '(Kilos <= 0: $descartadosKilosInvalidos, '
      'Productor vacío: $descartadosProductorVacio, '
      '°Brix inválido: $descartadosBrixFueraRango) | '
      'Tiempo Isolate CPU: $duracionMs ms';
}

/// Función pura de nivel superior ejecutada en un hilo paralelo real
/// mediante `Isolate.run()` sin bloquear el Main Isolate.
ResultadoProcesamientoIsolate generarYValidarLotesEnIsolate(int cantidad) {
  final cronometro = Stopwatch()..start();

  const comunidades = <String>[
    'Calamuchita',
    'El Valle de la Concepción',
    'La Compañía',
    'Muturayo',
    'Chocloca',
    'Juntas',
  ];
  const productores = <String>[
    'Juan Carlos Méndez',
    'María Elena Torrez',
    'Roberto Aramayo',
    'Carmen Rosa Farfán',
    'Wilfredo Castellanos',
    'Lucía Vacaflor',
  ];
  const variedades = LoteUva.variedadesComunes;

  final now = DateTime.now();
  final mes = now.month.toString().padLeft(2, '0');
  final dia = now.day.toString().padLeft(2, '0');
  final hora = now.hour.toString().padLeft(2, '0');
  final min = now.minute.toString().padLeft(2, '0');
  final fechaBase = '${now.year}-$mes-$dia $hora:$min';

  final validos = <LoteUva>[];
  var kilosInvalidos = 0;
  var productorVacio = 0;
  var brixInvalido = 0;
  var sumaKilos = 0.0;

  for (var i = 1; i <= cantidad; i++) {
    // Inyección controlada de registros corruptos (~3% del lote)
    var productor = '${productores[i % productores.length]} #$i';
    var kilos = ((i * 19) % 420) + 45.5;
    var brix = 18.0 + ((i * 7) % 65) / 10.0;

    if (i % 99 == 0) {
      kilos = -12.5; // Dato corrupto: peso negativo
    } else if (i % 99 == 33) {
      productor = '   '; // Dato corrupto: productor vacío
    } else if (i % 99 == 66) {
      brix = 52.4; // Dato corrupto: °Brix fuera de rango 0..40
    }

    // Validación y aislamiento dentro del Isolate (sin detener el lote)
    if (productor.trim().isEmpty) {
      productorVacio++;
      continue;
    }
    if (kilos <= 0) {
      kilosInvalidos++;
      continue;
    }
    if (brix < 0 || brix > 40) {
      brixInvalido++;
      continue;
    }

    // Cálculo intensivo ligero para simular clasificación en campo
    final indiceCalidad = (brix * 0.7) + ((kilos % 50) * 0.04);
    final estadoCalidad = indiceCalidad >= 15.0
        ? 'Aprobado'
        : (indiceCalidad >= 13.8 ? 'En revisión' : 'Observado');

    sumaKilos += kilos;
    validos.add(
      LoteUva(
        productor: productor,
        parcela: '[SIM] ${comunidades[i % comunidades.length]} - Sec. ${(i % 8) + 1}',
        variedad: variedades[i % variedades.length],
        kilosCosechados: double.parse(kilos.toStringAsFixed(1)),
        gradosBrix: double.parse(brix.toStringAsFixed(1)),
        estadoCalidad: estadoCalidad,
        estadoSync: 'PENDIENTE',
        fechaRegistro: fechaBase,
      ),
    );
  }

  cronometro.stop();
  return ResultadoProcesamientoIsolate(
    totalGenerados: cantidad,
    lotesValidos: validos,
    descartadosKilosInvalidos: kilosInvalidos,
    descartadosProductorVacio: productorVacio,
    descartadosBrixFueraRango: brixInvalido,
    duracionMs: cronometro.elapsedMilliseconds,
    kilosValidosTotales: sumaKilos,
  );
}

/// Servicio que simula sincronización remota con control estricto de timeouts
/// y fallos de conectividad rural (TimeoutException / SocketException).
class NetworkSyncService {
  const NetworkSyncService();

  Future<void> sincronizarPendientes({
    required int cantidadPendientes,
    required bool simularFalloRed,
    bool forzarSinSenal = false,
  }) async {
    if (cantidadPendientes == 0) {
      return;
    }

    if (simularFalloRed && forzarSinSenal) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      throw const SocketException(
        'Sin cobertura móvil en parcela de Uriondo (host inalcanzable).',
      );
    }

    // Si simularFalloRed está activo, la petición tarda 4s y el timeout (2s) la corta.
    final demora = simularFalloRed
        ? const Duration(seconds: 4)
        : const Duration(milliseconds: 1100);

    await Future<void>.delayed(demora).timeout(
      const Duration(seconds: 2),
      onTimeout: () => throw TimeoutException(
        'Red lenta en campo: se superó el límite de 2 segundos.',
        const Duration(seconds: 2),
      ),
    );
  }
}