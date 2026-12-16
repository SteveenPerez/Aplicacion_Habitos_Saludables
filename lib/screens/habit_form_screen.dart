import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';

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
  int? _diaHover;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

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
    final limpia = horaStr.trim().toUpperCase();
    final esAm = limpia.endsWith('AM');
    final esPm = limpia.endsWith('PM');
    final soloHora = (esAm || esPm)
        ? limpia.substring(0, limpia.length - 2).trim()
        : limpia;

    final partes = soloHora.split(':');
    int h = int.tryParse(partes[0]) ?? 8;
    final m = int.tryParse(partes[1]) ?? 0;

    if (esAm) {
      if (h == 12) h = 0;
    } else if (esPm) {
      if (h < 12) h += 12;
    }
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatearHora12(TimeOfDay hora) {
    final hora12 = hora.hourOfPeriod == 0 ? 12 : hora.hourOfPeriod;
    final hh = hora12.toString().padLeft(2, '0');
    final mm = hora.minute.toString().padLeft(2, '0');
    final periodo = hora.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hh:$mm $periodo';
  }

  Future<void> _seleccionarHora() async {
    final elegida = await showTimePicker(
      context: context,
      initialTime: _horaRecordatorio,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );
    if (elegida != null) {
      setState(() => _horaRecordatorio = elegida);
    }
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _autovalidateMode = AutovalidateMode.onUserInteraction;
    });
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
        _recordatorioActivo ? _formatearHora12(_horaRecordatorio) : null;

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
      body: OrganicGlowBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autovalidateMode,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(
                        child: HoverGlowCard(
                          color: AppTheme.verdeSalvia,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppTheme.neonVerde,
                                      Color(0xFF00C853),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.neonVerde
                                          .withValues(alpha: 0.38),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.spa_outlined,
                                  color: AppTheme.fondoObsidiana,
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
                                          ?.copyWith(
                                              fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      'Cada pequeño ritual florece con paciencia y constancia.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppTheme.textoSecundario,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeSlideIn(
                        delayMs: 50,
                        child: HoverGlowCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _tituloController,
                                maxLength: 50,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: const InputDecoration(
                                  labelText: 'Título del hábito',
                                  hintText: 'Ej. Tomar 2L de agua fresca',
                                ),
                                validator: (value) {
                                  final texto = value?.trim() ?? '';
                                  if (texto.isEmpty) {
                                    return 'El título del hábito es obligatorio.';
                                  }
                                  if (texto.length < 3) {
                                    return 'El título debe tener al menos 3 caracteres.';
                                  }
                                  if (context
                                      .read<HabitProvider>()
                                      .existeHabitoConTitulo(
                                        texto,
                                        excluirId: widget.habitoExistente?.id,
                                      )) {
                                    return 'Ya tienes un hábito activo con ese título.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _descripcionController,
                                maxLength: 200,
                                maxLines: 3,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: const InputDecoration(
                                  labelText: 'Descripción (opcional)',
                                  hintText: 'Detalles o meta diaria...',
                                  alignLabelWithHint: true,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Categoría',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children:
                                    HabitModel.categoriasValidas.map((cat) {
                                  final seleccionada = _categoria == cat;
                                  final colorCat = AppTheme.colorCategoria(cat);
                                  final fondoCat = AppTheme.fondoCategoria(cat);
                                  return ChoiceChip(
                                    selected: seleccionada,
                                    avatar: Icon(
                                      AppTheme.iconoCategoria(cat),
                                      size: 16,
                                      color: seleccionada
                                          ? Colors.white
                                          : colorCat,
                                    ),
                                    label: Text(cat),
                                    selectedColor: colorCat,
                                    backgroundColor: fondoCat.withValues(
                                      alpha: 0.55,
                                    ),
                                    side: BorderSide(
                                      color: seleccionada
                                          ? colorCat
                                          : colorCat.withValues(alpha: 0.28),
                                    ),
                                    labelStyle: TextStyle(
                                      color: seleccionada
                                          ? Colors.white
                                          : AppTheme.textoOscuro,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                    onSelected: (_) =>
                                        setState(() => _categoria = cat),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeSlideIn(
                        delayMs: 120,
                        child: HoverGlowCard(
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
                                        _diasSeleccionados = {
                                          1,
                                          2,
                                          3,
                                          4,
                                          5,
                                          6,
                                          7,
                                        };
                                        _mostrarErrorDias = false;
                                      });
                                    },
                                    child: const Text('Todos los días'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: _dias.map((entry) {
                                  final activo =
                                      _diasSeleccionados.contains(entry.key);
                                  final hover = _diaHover == entry.key;
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 2),
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        onEnter: (_) =>
                                            setState(() => _diaHover = entry.key),
                                        onExit: (_) =>
                                            setState(() => _diaHover = null),
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          onTap: () {
                                            setState(() {
                                              if (activo) {
                                                _diasSeleccionados
                                                    .remove(entry.key);
                                              } else {
                                                _diasSeleccionados
                                                    .add(entry.key);
                                              }
                                              if (_diasSeleccionados
                                                  .isNotEmpty) {
                                                _mostrarErrorDias = false;
                                              }
                                            });
                                          },
                                          child: AnimatedScale(
                                            scale: hover ? 1.10 : 1.0,
                                            duration: const Duration(
                                                milliseconds: 140),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 180),
                                              height: 38,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: activo
                                                    ? const LinearGradient(
                                                        begin:
                                                            Alignment.topLeft,
                                                        end: Alignment
                                                            .bottomRight,
                                                        colors: [
                                                          Color(0xFF00C853),
                                                          AppTheme.neonMenta,
                                                        ],
                                                      )
                                                    : null,
                                                color: activo
                                                    ? null
                                                    : (hover
                                                        ? AppTheme.verdeSalvia
                                                        : Colors.white),
                                                border: Border.all(
                                                  color: activo || hover
                                                      ? AppTheme.neonMenta
                                                      : AppTheme.bordeSuave,
                                                ),
                                                boxShadow: activo || hover
                                                    ? [
                                                        BoxShadow(
                                                          color: AppTheme
                                                              .neonVerde
                                                              .withValues(
                                                                  alpha: 0.35),
                                                          blurRadius: 10,
                                                        ),
                                                      ]
                                                    : const [],
                                              ),
                                              child: Text(
                                                entry.value,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: activo
                                                      ? AppTheme.fondoObsidiana
                                                      : AppTheme.textoOscuro,
                                                ),
                                              ),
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
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppTheme.textoSecundario),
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
                      FadeSlideIn(
                        delayMs: 150,
                        child: HoverGlowCard(
                          color: AppTheme.verdeSalvia,
                          padding: EdgeInsets.zero,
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
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Hora preferida:'),
                                      OutlinedButton.icon(
                                        onPressed: _seleccionarHora,
                                        icon: const Icon(Icons.access_time,
                                            size: 18),
                                        label: Text(
                                          _formatearHora12(_horaRecordatorio),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      GlowButtonWrapper(
                        child: FilledButton.icon(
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
                          label: Text(
                            _esEdicion ? 'Guardar Cambios' : 'Guardar Hábito',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
