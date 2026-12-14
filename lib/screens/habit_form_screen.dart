import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';

/// Formulario para crear o editar un hábito saludable (HU-07, HU-08, HU-11, HU-22).
class HabitFormScreen extends StatefulWidget {
  final HabitModel? habitoExistente;

  const HabitFormScreen({
    super.key,
    this.habitoExistente,
  });

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  static const List<MapEntry<int, String>> _dias = [
    MapEntry(1, 'L'),
    MapEntry(2, 'M'),
    MapEntry(3, 'X'),
    MapEntry(4, 'J'),
    MapEntry(5, 'V'),
    MapEntry(6, 'S'),
    MapEntry(7, 'D'),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _descripcionController;

  late String _categoria;
  late Set<int> _diasSeleccionados;
  late bool _recordatorioActivo;
  late TimeOfDay _horaRecordatorio;

  bool _guardando = false;
  bool _mostrarErrorDias = false;

  bool get _esEdicion => widget.habitoExistente != null;

  @override
  void initState() {
    super.initState();
    final existente = widget.habitoExistente;
    _tituloController = TextEditingController(text: existente?.titulo ?? '');
    _descripcionController =
        TextEditingController(text: existente?.descripcion ?? '');
    _categoria = existente != null &&
            HabitModel.categoriasValidas.contains(existente.categoria)
        ? existente.categoria
        : HabitModel.categoriasValidas.first;
    _diasSeleccionados = existente != null
        ? Set<int>.from(existente.diasSemana)
        : {1, 2, 3, 4, 5, 6, 7};
    _recordatorioActivo = existente?.horaRecordatorio != null;
    _horaRecordatorio = _parsearHora(existente?.horaRecordatorio);
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  TimeOfDay _parsearHora(String? horaStr) {
    if (horaStr == null || !horaStr.contains(':')) {
      return const TimeOfDay(hour: 8, minute: 0);
    }
    final partes = horaStr.split(':');
    final h = int.tryParse(partes[0]) ?? 8;
    final m = int.tryParse(partes[1]) ?? 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatearHora24(TimeOfDay hora) {
    final hh = hora.hour.toString().padLeft(2, '0');
    final mm = hora.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _seleccionarHora() async {
    final elegida = await showTimePicker(
      context: context,
      initialTime: _horaRecordatorio,
    );
    if (elegida != null) {
      setState(() => _horaRecordatorio = elegida);
    }
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    final formValido = _formKey.currentState?.validate() ?? false;
    final diasValidos = _diasSeleccionados.isNotEmpty;

    setState(() {
      _mostrarErrorDias = !diasValidos;
    });

    if (!formValido || !diasValidos) return;

    setState(() => _guardando = true);

    final habitProvider = context.read<HabitProvider>();
    final diasOrdenados = _diasSeleccionados.toList()..sort();
    final horaGuardar =
        _recordatorioActivo ? _formatearHora24(_horaRecordatorio) : null;

    bool ok;
    if (_esEdicion) {
      final base = widget.habitoExistente!;
      final actualizado = HabitModel(
        id: base.id,
        userId: base.userId,
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        categoria: _categoria,
        diasSemana: diasOrdenados,
        horaRecordatorio: horaGuardar,
        rachaActual: base.rachaActual,
        mejorRacha: base.mejorRacha,
        estadoActivo: base.estadoActivo,
        fechaCreacion: base.fechaCreacion,
      );
      ok = await habitProvider.actualizarHabito(actualizado);
    } else {
      ok = await habitProvider.crearHabito(
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        categoria: _categoria,
        diasSemana: diasOrdenados,
        horaRecordatorio: horaGuardar,
      );
    }

    if (!mounted) return;
    setState(() => _guardando = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Hábito actualizado correctamente.'
                : 'Hábito creado correctamente.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            habitProvider.error ?? 'No se pudo guardar el hábito.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalDias = _diasSeleccionados.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar Hábito' : 'Nuevo Hábito'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: AppTheme.verdeSalvia,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppTheme.verdeBosque,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.spa_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cultiva tu bienestar',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                'Cada pequeño ritual florece con paciencia y constancia.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppTheme.textoSecundario),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tituloController,
                  maxLength: 50,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Título del hábito',
                    hintText: 'Ej. Tomar 2L de agua fresca',
                  ),
                  validator: (value) {
                    if ((value?.trim() ?? '').isEmpty) {
                      return 'El título del hábito es obligatorio.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descripcionController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (opcional)',
                    hintText: 'Detalles o meta diaria...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Categoría',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HabitModel.categoriasValidas.map((cat) {
                    final seleccionada = _categoria == cat;
                    return ChoiceChip(
                      selected: seleccionada,
                      avatar: Icon(
                        AppTheme.iconoCategoria(cat),
                        size: 16,
                        color: seleccionada ? Colors.white : AppTheme.verdeBosque,
                      ),
                      label: Text(cat),
                      selectedColor: AppTheme.verdeBosque,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: seleccionada ? Colors.white : AppTheme.textoOscuro,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                      onSelected: (_) => setState(() => _categoria = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              'Frecuencia semanal',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _diasSeleccionados = {1, 2, 3, 4, 5, 6, 7};
                                  _mostrarErrorDias = false;
                                });
                              },
                              child: const Text('Todos los días'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: _dias.map((entry) {
                            final activo = _diasSeleccionados.contains(entry.key);
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () {
                                    setState(() {
                                      if (activo) {
                                        _diasSeleccionados.remove(entry.key);
                                      } else {
                                        _diasSeleccionados.add(entry.key);
                                      }
                                      if (_diasSeleccionados.isNotEmpty) {
                                        _mostrarErrorDias = false;
                                      }
                                    });
                                  },
                                  child: Container(
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: activo
                                          ? AppTheme.verdeBosque
                                          : Colors.white,
                                      border: Border.all(
                                        color: activo
                                            ? AppTheme.verdeBosque
                                            : AppTheme.bordeSuave,
                                      ),
                                    ),
                                    child: Text(
                                      entry.value,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: activo
                                            ? Colors.white
                                            : AppTheme.textoOscuro,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$totalDias ${totalDias == 1 ? 'día seleccionado' : 'días seleccionados'} por semana',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textoSecundario,
                              ),
                        ),
                        if (_mostrarErrorDias) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Debes seleccionar al menos un día de la semana.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFB91C1C),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  color: AppTheme.verdeSalvia,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(
                          'Recordatorio diario',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Hora preferida de aviso en días programados',
                        ),
                        value: _recordatorioActivo,
                        activeThumbColor: AppTheme.verdeBosque,
                        onChanged: (valor) {
                          setState(() => _recordatorioActivo = valor);
                        },
                      ),
                      if (_recordatorioActivo)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Hora preferida:'),
                              OutlinedButton.icon(
                                onPressed: _seleccionarHora,
                                icon: const Icon(Icons.access_time, size: 18),
                                label: Text(_formatearHora24(_horaRecordatorio)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _guardando ? null : _guardar,
                  icon: _guardando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(_esEdicion ? 'Guardar Cambios' : 'Guardar Hábito'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
