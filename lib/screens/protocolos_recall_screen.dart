import 'package:material_ui/material_ui.dart';

import '../bloc/agro_event.dart';
import '../models/protocolo_card.dart';
import '../models/recall_state.dart';

/// Pantalla declarativa de Active Recall para protocolos de campo en Uriondo.
/// Lee el estado desde AgroState.recall y despacha eventos UDF hacia AgroBloc.
class ProtocolosRecallScreen extends StatefulWidget {
  const ProtocolosRecallScreen({
    super.key,
    required this.recall,
    required this.onEvent,
  });

  final RecallState recall;
  final void Function(AgroEvent event) onEvent;

  @override
  State<ProtocolosRecallScreen> createState() => _ProtocolosRecallScreenState();
}

class _ProtocolosRecallScreenState extends State<ProtocolosRecallScreen> {
  late final TextEditingController _respuestaCtrl;

  @override
  void initState() {
    super.initState();
    _respuestaCtrl = TextEditingController(text: widget.recall.intentoActual);
  }

  @override
  void didUpdateWidget(covariant ProtocolosRecallScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_respuestaCtrl.text != widget.recall.intentoActual) {
      _respuestaCtrl.value = TextEditingValue(
        text: widget.recall.intentoActual,
        selection:
            TextSelection.collapsed(offset: widget.recall.intentoActual.length),
      );
    }
  }

  @override
  void dispose() {
    _respuestaCtrl.dispose();
    super.dispose();
  }

  void _revelar() {
    if (!widget.recall.puedeComprobar) return;
    FocusScope.of(context).unfocus();
    widget.onEvent(const RevelarRespuestaRecallEvent());
  }

  @override
  Widget build(BuildContext context) {
    final recall = widget.recall;

    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: recall.fase == FaseRecall.finalizado
                ? _ResumenRecallCard(
                    recall: recall,
                    onReiniciar: () =>
                        widget.onEvent(const ReiniciarRecallEvent()),
                    onRepasarOlvidadas: () =>
                        widget.onEvent(const RepasarOlvidadasRecallEvent()),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProgresoRecallHeader(recall: recall),
                      const SizedBox(height: 16),
                      _TarjetaProtocolo(
                        recall: recall,
                        controller: _respuestaCtrl,
                        onCambiarTexto: (texto) => widget.onEvent(
                          ActualizarIntentoRecallEvent(texto),
                        ),
                        onComprobar: _revelar,
                        onCalificar: (calif) => widget.onEvent(
                          CalificarRecallEvent(calif),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _ProgresoRecallHeader extends StatelessWidget {
  const _ProgresoRecallHeader({required this.recall});

  final RecallState recall;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final actual = recall.indiceActual + 1;
    final progreso =
        recall.totalTarjetas == 0 ? 0.0 : actual / recall.totalTarjetas;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Protocolo $actual / ${recall.totalTarjetas}',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: progreso,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _ContadorChip(
              texto: 'Olvidado: ${recall.totalOlvidado}',
              fondo: colors.errorContainer,
              colorTexto: colors.onErrorContainer,
            ),
            _ContadorChip(
              texto: 'Bien: ${recall.totalBien}',
              fondo: colors.secondaryContainer,
              colorTexto: colors.onSecondaryContainer,
            ),
            _ContadorChip(
              texto: 'Fácil: ${recall.totalFacil}',
              fondo: colors.primaryContainer,
              colorTexto: colors.onPrimaryContainer,
            ),
          ],
        ),
      ],
    );
  }
}

class _TarjetaProtocolo extends StatelessWidget {
  const _TarjetaProtocolo({
    required this.recall,
    required this.controller,
    required this.onCambiarTexto,
    required this.onComprobar,
    required this.onCalificar,
  });

  final RecallState recall;
  final TextEditingController controller;
  final ValueChanged<String> onCambiarTexto;
  final VoidCallback onComprobar;
  final ValueChanged<CalificacionRecall> onCalificar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tarjeta = recall.tarjetaActual;
    final esRevelado = recall.fase == FaseRecall.revelado;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  tarjeta.categoria.etiqueta,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tarjeta.pregunta,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              readOnly: esRevelado,
              minLines: 2,
              maxLines: 4,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Escribe lo que recuerdas del protocolo',
                hintText: 'Evoca el valor o acción antes de revelar...',
                border: OutlineInputBorder(),
              ),
              onChanged: onCambiarTexto,
              onSubmitted: (_) => onComprobar(),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: recall.puedeComprobar ? onComprobar : null,
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Comprobar / Revelar'),
            ),
            if (esRevelado) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              _BloqueComparacion(
                titulo: 'Tu respuesta',
                contenido: recall.intentoActual.trim(),
                icono: Icons.edit_note,
                fondo: colors.surfaceContainerHighest,
                colorTexto: colors.onSurface,
              ),
              const SizedBox(height: 10),
              _BloqueComparacion(
                titulo: 'Protocolo oficial (Uriondo)',
                contenido: tarjeta.respuestaOficial,
                icono: Icons.verified_outlined,
                fondo: colors.primaryContainer,
                colorTexto: colors.onPrimaryContainer,
              ),
              const SizedBox(height: 10),
              _BloqueComparacion(
                titulo: 'Nota de campo',
                contenido: tarjeta.notaCampo,
                icono: Icons.tips_and_updates_outlined,
                fondo: colors.secondaryContainer,
                colorTexto: colors.onSecondaryContainer,
              ),
              const SizedBox(height: 16),
              Text(
                '¿Qué tan bien recordaste este protocolo?',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                    ),
                    onPressed: () => onCalificar(CalificacionRecall.olvidado),
                    child: const Text('Olvidado'),
                  ),
                  FilledButton.tonal(
                    onPressed: () => onCalificar(CalificacionRecall.bien),
                    child: const Text('Bien'),
                  ),
                  FilledButton(
                    onPressed: () => onCalificar(CalificacionRecall.facil),
                    child: const Text('Fácil'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResumenRecallCard extends StatelessWidget {
  const _ResumenRecallCard({
    required this.recall,
    required this.onReiniciar,
    required this.onRepasarOlvidadas,
  });

  final RecallState recall;
  final VoidCallback onReiniciar;
  final VoidCallback onRepasarOlvidadas;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.emoji_events_outlined, size: 48, color: colors.primary),
            const SizedBox(height: 10),
            Text(
              '¡Verificación completada!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Dominaste el ${recall.porcentajeRecordado}% de ${recall.totalTarjetas} protocolos.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _CajaMetrica(
                    valor: '${recall.totalOlvidado}',
                    etiqueta: 'Olvidado',
                    fondo: colors.errorContainer,
                    colorTexto: colors.onErrorContainer,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CajaMetrica(
                    valor: '${recall.totalBien}',
                    etiqueta: 'Bien',
                    fondo: colors.secondaryContainer,
                    colorTexto: colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CajaMetrica(
                    valor: '${recall.totalFacil}',
                    etiqueta: 'Fácil',
                    fondo: colors.primaryContainer,
                    colorTexto: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onReiniciar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reiniciar todos los protocolos'),
            ),
            if (recall.totalOlvidado > 0) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: onRepasarOlvidadas,
                icon: const Icon(Icons.replay),
                label: Text(
                  'Repasar solo olvidadas (${recall.totalOlvidado})',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContadorChip extends StatelessWidget {
  const _ContadorChip({
    required this.texto,
    required this.fondo,
    required this.colorTexto,
  });

  final String texto;
  final Color fondo;
  final Color colorTexto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorTexto,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _BloqueComparacion extends StatelessWidget {
  const _BloqueComparacion({
    required this.titulo,
    required this.contenido,
    required this.icono,
    required this.fondo,
    required this.colorTexto,
  });

  final String titulo;
  final String contenido;
  final IconData icono;
  final Color fondo;
  final Color colorTexto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: 16, color: colorTexto),
              const SizedBox(width: 6),
              Text(
                titulo,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorTexto,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            contenido,
            style: theme.textTheme.bodyMedium?.copyWith(color: colorTexto),
          ),
        ],
      ),
    );
  }
}

class _CajaMetrica extends StatelessWidget {
  const _CajaMetrica({
    required this.valor,
    required this.etiqueta,
    required this.fondo,
    required this.colorTexto,
  });

  final String valor;
  final String etiqueta;
  final Color fondo;
  final Color colorTexto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colorTexto,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            etiqueta,
            style: theme.textTheme.labelMedium?.copyWith(color: colorTexto),
          ),
        ],
      ),
    );
  }
}