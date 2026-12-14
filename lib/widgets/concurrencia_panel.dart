import 'package:material_ui/material_ui.dart';

import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';

/// Panel desplegable integrado en Lotes CRUD para ejecutar y verificar:
/// 1) Procesamiento masivo en Isolate.run() + Batch SQLite progresivo
/// 2) Simulación de fallo de red / TimeoutException con botón Reintentar
/// 3) Aislamiento de datos corruptos y limpieza de registros simulados
class ConcurrenciaPanel extends StatelessWidget {
  const ConcurrenciaPanel({
    super.key,
    required this.state,
    required this.onEvent,
  });

  final AgroState state;
  final void Function(AgroEvent event) onEvent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: false,
          leading: Icon(
            Icons.speed_outlined,
            color: state.errorRed != null ? colors.error : colors.primary,
          ),
          title: Text(
            'Concurrencia, Isolates y Control de Errores',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            state.procesandoMasivo
                ? state.etapaMasivo
                : 'Pruebas de estrés (4.000 lotes), timeout y datos corruptos',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: state.procesandoMasivo
                      ? null
                      : () => onEvent(
                            const IniciarProcesamientoMasivoEvent(
                              cantidad: 4000,
                            ),
                          ),
                  icon: state.procesandoMasivo
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.memory_outlined),
                  label: Text(
                    state.procesandoMasivo
                        ? 'Procesando lote masivo...'
                        : 'Simular Procesamiento Masivo (4.000 lotes)',
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Simular fallo / timeout de red'),
                  subtitle: const Text(
                    'Fuerza TimeoutException (2s) al intentar sincronizar',
                  ),
                  value: state.simularFalloRed,
                  onChanged: state.sincronizandoRed
                      ? null
                      : (activo) =>
                          onEvent(CambiarSimulacionFalloRedEvent(activo)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: state.sincronizandoRed ||
                                state.procesandoMasivo
                            ? null
                            : () => onEvent(const SincronizarRedEvent()),
                        icon: state.sincronizandoRed
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.cloud_upload_outlined),
                        label: const Text('Sincronizar red'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: state.procesandoMasivo
                          ? null
                          : () => onEvent(const EliminarLotesSimuladosEvent()),
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: const Text('Limpiar [SIM]'),
                    ),
                  ],
                ),
                if (state.errorRed != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.wifi_off_rounded,
                              color: colors.onErrorContainer,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Error de conectividad controlado',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colors.onErrorContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.errorRed!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  onEvent(const LimpiarErrorRedEvent()),
                              child: Text(
                                'Descartar',
                                style: TextStyle(
                                  color: colors.onErrorContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.error,
                                foregroundColor: colors.onError,
                              ),
                              onPressed: state.sincronizandoRed
                                  ? null
                                  : () => onEvent(const SincronizarRedEvent()),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                if (state.ultimoReporteCorruptos != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: colors.onTertiaryContainer,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Aislamiento de datos corruptos (Isolate)',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colors.onTertiaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                state.ultimoReporteCorruptos!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onTertiaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}