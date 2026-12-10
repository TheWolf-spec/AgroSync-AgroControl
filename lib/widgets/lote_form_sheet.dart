import 'package:material_ui/material_ui.dart';

import '../models/lote_uva.dart';

/// Formulario modal para crear o editar un LoteUva.
/// Valida entradas y retorna el objeto LoteUva sin tocar la BD directamente.
class LoteFormSheet extends StatefulWidget {
  const LoteFormSheet({super.key, this.loteInicial});

  final LoteUva? loteInicial;

  @override
  State<LoteFormSheet> createState() => _LoteFormSheetState();
}

class _LoteFormSheetState extends State<LoteFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _productorCtrl;
  late final TextEditingController _parcelaCtrl;
  late final TextEditingController _kilosCtrl;
  late final TextEditingController _brixCtrl;

  late String _variedad;
  late String _estadoCalidad;

  bool get _esEdicion => widget.loteInicial != null;

  @override
  void initState() {
    super.initState();
    final inicial = widget.loteInicial;
    _productorCtrl = TextEditingController(text: inicial?.productor ?? '');
    _parcelaCtrl = TextEditingController(text: inicial?.parcela ?? '');
    _kilosCtrl = TextEditingController(
      text: inicial != null ? inicial.kilosCosechados.toString() : '',
    );
    _brixCtrl = TextEditingController(
      text: inicial != null ? inicial.gradosBrix.toString() : '',
    );
    _variedad = inicial?.variedad ?? LoteUva.variedadesComunes.first;
    _estadoCalidad = inicial?.estadoCalidad ?? LoteUva.estadosCalidad.first;
  }

  @override
  void dispose() {
    _productorCtrl.dispose();
    _parcelaCtrl.dispose();
    _kilosCtrl.dispose();
    _brixCtrl.dispose();
    super.dispose();
  }

  String _fechaActualFormateada() {
    final now = DateTime.now();
    final mes = now.month.toString().padLeft(2, '0');
    final dia = now.day.toString().padLeft(2, '0');
    final hora = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    return '${now.year}-$mes-$dia $hora:$min';
  }

  double? _parseNumero(String texto) {
    return double.tryParse(texto.trim().replaceAll(',', '.'));
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final lote = LoteUva(
      id: widget.loteInicial?.id,
      productor: _productorCtrl.text.trim(),
      parcela: _parcelaCtrl.text.trim(),
      variedad: _variedad,
      kilosCosechados: _parseNumero(_kilosCtrl.text)!,
      gradosBrix: _parseNumero(_brixCtrl.text)!,
      estadoCalidad: _estadoCalidad,
      estadoSync: 'PENDIENTE',
      fechaRegistro:
          widget.loteInicial?.fechaRegistro ?? _fechaActualFormateada(),
    );

    Navigator.of(context).pop(lote);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _esEdicion
                    ? 'Editar Lote #${widget.loteInicial!.id}'
                    : 'Registrar Lote de Cosecha',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _productorCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Productor',
                  hintText: 'Ej. Juan Carlos Méndez',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el nombre del productor';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _parcelaCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Parcela / Comunidad (Uriondo)',
                  hintText: 'Ej. Calamuchita - Lote Norte',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa la parcela o comunidad';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _variedad,
                decoration: const InputDecoration(
                  labelText: 'Variedad de uva',
                  border: OutlineInputBorder(),
                ),
                items: LoteUva.variedadesComunes
                    .map(
                      (v) => DropdownMenuItem(value: v, child: Text(v)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _variedad = value);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _kilosCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Kilos (kg)',
                        hintText: 'Ej. 450.5',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final n = _parseNumero(value ?? '');
                        if (n == null || n <= 0) {
                          return 'Mayor a 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _brixCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Grados °Brix',
                        hintText: 'Ej. 21.5',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final n = _parseNumero(value ?? '');
                        if (n == null || n < 0 || n > 40) {
                          return 'Entre 0 y 40';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _estadoCalidad,
                decoration: const InputDecoration(
                  labelText: 'Estado de calidad',
                  border: OutlineInputBorder(),
                ),
                items: LoteUva.estadosCalidad
                    .map(
                      (e) => DropdownMenuItem(value: e, child: Text(e)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _estadoCalidad = value);
                },
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _guardar,
                icon: Icon(_esEdicion ? Icons.save_outlined : Icons.add),
                label: Text(_esEdicion ? 'Guardar cambios' : 'Guardar lote'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}