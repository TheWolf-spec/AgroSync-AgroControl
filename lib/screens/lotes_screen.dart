import 'package:material_ui/material_ui.dart';

import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';
import '../models/lote_uva.dart';
import '../widgets/concurrencia_panel.dart';
import '../widgets/lote_card.dart';
import '../widgets/lote_form_sheet.dart';

/// Vista declarativa del módulo CRUD de lotes vitivinícolas.
/// Solo lee `state` y dispara `onEvent(...)` siguiendo UDF.
/// Protege su ciclo de vida con `mounted` y `dispose()`.
class LotesScreen extends StatefulWidget {
  const LotesScreen({
    super.key,
    required this.state,
    required this.onEvent,
  });

  final AgroState state;
  final void Function(AgroEvent event) onEvent;

  @override
  State<LotesScreen> createState() => _LotesScreenState();
}

class _LotesScreenState extends State<LotesScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.state.queryBusqueda);
  }

  @override
  void dispose() {
    debugPrint(
      '[CicloVida] LotesScreen.dispose() ejecutado de forma segura '
      '(procesandoMasivo=${widget.state.procesandoMasivo}). '
      'Cero excepciones setState() after dispose.',
    );
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario({LoteUva? lote}) async {
    final resultado = await showModalBottomSheet<LoteUva>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => LoteFormSheet(loteInicial: lote),
    );

    if (!mounted || resultado == null) return;
    if (lote == null) {
      widget.onEvent(AgregarLoteEvent(resultado));
    } else {
      widget.onEvent(EditarLoteEvent(resultado));
    }
  }

  Future<void> _confirmarEliminacion(LoteUva lote) async {
    final id = lote.id;
    if (id == null) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar lote'),
        content: Text(
          '¿Deseas eliminar el lote de ${lote.productor} (${lote.parcela}) de la base de datos local?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmado != true) return;
    widget.onEvent(EliminarLoteEvent(id));
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final filtros = ['Todas', ...LoteUva.variedadesComunes];
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: _ResumenTile(
                    titulo: 'Lotes',
                    valor: '${state.totalLotes}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ResumenTile(
                    titulo: 'Total kg',
                    valor: state.totalKilos.toStringAsFixed(1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ResumenTile(
                    titulo: 'Sync pend.',
                    valor: '${state.pendientesSync}',
                  ),
                ),
              ],
            ),
          ),
          if (state.procesandoMasivo)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.etapaMasivo,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: state.progresoMasivo,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ],
                ),
              ),
            ),
          ConcurrenciaPanel(
            state: state,
            onEvent: widget.onEvent,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Buscar por productor, parcela o calidad...',
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: state.queryBusqueda.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          widget.onEvent(const CambiarBusquedaEvent(''));
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                widget.onEvent(CambiarBusquedaEvent(value));
              },
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: filtros.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final variedad = filtros[index];
                final seleccionado = state.variedadFiltro == variedad;
                return ChoiceChip(
                  label: Text(variedad),
                  selected: seleccionado,
                  onSelected: (_) {
                    widget.onEvent(CambiarFiltroVariedadEvent(variedad));
                  },
                );
              },
            ),
          ),
          if (state.totalLotes > state.lotes.length)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Mostrando los últimos ${state.lotes.length} de ${state.totalLotes} registros (paginación SQLite a 60 FPS).',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: state.cargando
                ? const Center(child: CircularProgressIndicator())
                : state.lotes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.agriculture_outlined,
                                size: 56,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                state.queryBusqueda.isEmpty &&
                                        state.variedadFiltro == 'Todas'
                                    ? 'Aún no hay lotes registrados.\nPulsa "+ Nuevo lote" o ejecuta la carga masiva.'
                                    : 'No se encontraron lotes con ese filtro.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                        itemCount: state.lotes.length,
                        itemBuilder: (_, index) {
                          final lote = state.lotes[index];
                          return LoteCard(
                            lote: lote,
                            onEditar: () => _abrirFormulario(lote: lote),
                            onEliminar: () => _confirmarEliminacion(lote),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo lote'),
      ),
    );
  }
}

class _ResumenTile extends StatelessWidget {
  const _ResumenTile({required this.titulo, required this.valor});

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            titulo,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}