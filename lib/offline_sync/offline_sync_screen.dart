import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import 'database.dart';
import 'sync_engine.dart';

class OfflineSyncScreen extends StatefulWidget {
  const OfflineSyncScreen({super.key, required this.db});

  final AppDatabase db;

  @override
  State<OfflineSyncScreen> createState() => _OfflineSyncScreenState();
}

class _OfflineSyncScreenState extends State<OfflineSyncScreen> {
  static const String _apiUrl = 'http://localhost:5050/api/sync';
  static const List<String> _variedades = [
    'Moscatel de Alejandría',
    'Cabernet Sauvignon',
    'Syrah',
    'Merlot',
    'Malbec',
    'Tannat',
  ];

  late final SyncEngine _syncEngine;
  final _uuid = const Uuid();

  bool _sincronizando = false;
  String? _mensajeEstado;
  bool _esError = false;

  @override
  void initState() {
    super.initState();
    _syncEngine = SyncEngine(widget.db, _apiUrl);
  }

  Future<void> _sincronizar() async {
    if (_sincronizando) return;
    setState(() {
      _sincronizando = true;
      _mensajeEstado = 'Sincronizando con Web API ($_apiUrl)...';
      _esError = false;
    });

    try {
      final resultado = await _syncEngine.synchronize(lastSyncMs: 0);
      if (!mounted) return;
      setState(() {
        _mensajeEstado = 'Sincronización exitosa — ${resultado.resumen}';
        _esError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeEstado =
            'Modo Offline: no se pudo conectar con la Web API. '
            'Tus datos siguen seguros en SQLite local.';
        _esError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _sincronizando = false);
      }
    }
  }

  Future<void> _mostrarFormulario({LoteUvaLocal? existente}) async {
    final productorCtrl =
        TextEditingController(text: existente?.productor ?? '');
    final parcelaCtrl = TextEditingController(text: existente?.parcela ?? '');
    final kilosCtrl = TextEditingController(
      text: existente != null ? existente.kilosCosechados.toString() : '',
    );
    final brixCtrl = TextEditingController(
      text: existente != null ? existente.gradosBrix.toString() : '21.5',
    );
    String variedad = existente?.variedad ?? _variedades.first;
    String calidad = existente?.estadoCalidad ?? 'Aprobado';

    final formKey = GlobalKey<FormState>();

    final guardado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existente == null
                ? 'Nuevo Lote de Uva (Offline)'
                : 'Editar Lote de Uva',
          ),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: productorCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Productor',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: parcelaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Parcela / Comunidad (Uriondo)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _variedades.contains(variedad)
                          ? variedad
                          : _variedades.first,
                      decoration: const InputDecoration(
                        labelText: 'Variedad',
                        border: OutlineInputBorder(),
                      ),
                      items: _variedades
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => variedad = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: kilosCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Kilos (kg)',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              if (n == null || n <= 0) return 'Mayor a 0';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: brixCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: '°Brix',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              if (n == null || n < 0 || n > 40) return '0–40';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: calidad,
                      decoration: const InputDecoration(
                        labelText: 'Estado de Calidad',
                        border: OutlineInputBorder(),
                      ),
                      items: const ['Aprobado', 'En revisión', 'Observado']
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => calidad = v);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Guardar en SQLite'),
            ),
          ],
        ),
      ),
    );

    if (guardado != true || !mounted) return;

    final ahoraMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final ahora = DateTime.now();
    final fechaStr =
        '${ahora.year}-${ahora.month.toString().padLeft(2, '0')}-${ahora.day.toString().padLeft(2, '0')} '
        '${ahora.hour.toString().padLeft(2, '0')}:${ahora.minute.toString().padLeft(2, '0')}';

    if (existente == null) {
      // CREATE OFFLINE con UUID local y syncStatus = pendingInsert
      await widget.db.into(widget.db.lotesUva).insert(
            LotesUvaCompanion.insert(
              id: _uuid.v4(),
              productor: productorCtrl.text.trim(),
              parcela: parcelaCtrl.text.trim(),
              variedad: variedad,
              kilosCosechados: double.parse(kilosCtrl.text.trim()),
              gradosBrix: double.parse(brixCtrl.text.trim()),
              estadoCalidad: drift.Value(calidad),
              fechaRegistro: fechaStr,
              syncStatus: SyncStatus.pendingInsert,
              updatedAtMs: ahoraMs,
              isDeleted: const drift.Value(false),
            ),
          );
    } else {
      // UPDATE OFFLINE manteniendo pendingInsert si nunca se sincronizó
      final nuevoEstado = existente.syncStatus == SyncStatus.pendingInsert
          ? SyncStatus.pendingInsert
          : SyncStatus.pendingUpdate;

      await (widget.db.update(widget.db.lotesUva)
            ..where((t) => t.id.equals(existente.id)))
          .write(
        LotesUvaCompanion(
          productor: drift.Value(productorCtrl.text.trim()),
          parcela: drift.Value(parcelaCtrl.text.trim()),
          variedad: drift.Value(variedad),
          kilosCosechados: drift.Value(double.parse(kilosCtrl.text.trim())),
          gradosBrix: drift.Value(double.parse(brixCtrl.text.trim())),
          estadoCalidad: drift.Value(calidad),
          syncStatus: drift.Value(nuevoEstado),
          updatedAtMs: drift.Value(ahoraMs),
        ),
      );
    }
  }

  /// Borrado lógico (Soft Delete): marca isDeleted = true y pendingDelete.
  Future<void> _eliminarLogico(LoteUvaLocal lote) async {
    final ahoraMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    await (widget.db.update(widget.db.lotesUva)
          ..where((t) => t.id.equals(lote.id)))
        .write(
      LotesUvaCompanion(
        isDeleted: const drift.Value(true),
        syncStatus: const drift.Value(SyncStatus.pendingDelete),
        updatedAtMs: drift.Value(ahoraMs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AgroControl — Offline-First (Drift + .NET)'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _sincronizando ? null : _sincronizar,
              icon: _sincronizando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sync),
              label: Text(
                _sincronizando ? 'Sincronizando...' : 'Sincronizar ahora',
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_mensajeEstado != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: _esError
                  ? colors.errorContainer
                  : colors.primaryContainer,
              child: Row(
                children: [
                  Icon(
                    _esError ? Icons.cloud_off : Icons.cloud_done,
                    color: _esError
                        ? colors.onErrorContainer
                        : colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _mensajeEstado!,
                      style: TextStyle(
                        color: _esError
                            ? colors.onErrorContainer
                            : colors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<List<LoteUvaLocal>>(
              stream: widget.db.watchLotesActivos(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final lotes = snapshot.data!;
                if (lotes.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay lotes activos en SQLite local.\n'
                      'Pulsa "+ Nuevo lote" para crear registros 100% offline.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 84),
                  itemCount: lotes.length,
                  itemBuilder: (context, index) {
                    final lote = lotes[index];
                    final sincronizado = lote.syncStatus == SyncStatus.synced;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${lote.productor} — ${lote.parcela}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Chip(
                                  avatar: Icon(
                                    sincronizado
                                        ? Icons.check_circle
                                        : Icons.schedule,
                                    size: 16,
                                    color: sincronizado
                                        ? Colors.green.shade800
                                        : Colors.orange.shade900,
                                  ),
                                  label: Text(
                                    sincronizado
                                        ? 'SINCRONIZADO'
                                        : 'PENDIENTE',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: sincronizado
                                          ? Colors.green.shade900
                                          : Colors.orange.shade900,
                                    ),
                                  ),
                                  backgroundColor: sincronizado
                                      ? Colors.green.shade100
                                      : Colors.orange.shade100,
                                  side: BorderSide.none,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Variedad: ${lote.variedad}  •  '
                              '${lote.kilosCosechados} kg  •  '
                              '${lote.gradosBrix} °Brix  •  '
                              'Calidad: ${lote.estadoCalidad}',
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'UUID: ${lote.id}  |  Epoch: ${lote.updatedAtMs}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: Colors.grey.shade700),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Copiar UUID para Swagger',
                                  icon: const Icon(Icons.copy, size: 18),
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: lote.id),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('UUID copiado'),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  tooltip: 'Editar lote',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _mostrarFormulario(existente: lote),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar (Soft Delete)',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _eliminarLogico(lote),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo lote'),
      ),
    );
  }
}