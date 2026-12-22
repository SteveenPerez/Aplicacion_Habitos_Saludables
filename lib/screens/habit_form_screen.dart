import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/custom_category_model.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';

/// Formulario para crear o editar un hábito saludable con sugerencias rápidas (HU-07, HU-08, HU-11, HU-22).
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _descripcionController;

  late String _categoria;
  late Set<int> _diasSeleccionados;
  late bool _recordatorioActivo;
  late TimeOfDay _horaRecordatorio;

  late final String _tituloInicial;
  late final String _descripcionInicial;
  late final String _categoriaInicial;
  late final Set<int> _diasIniciales;
  late final bool _recordatorioInicial;
  late final TimeOfDay _horaInicial;

  bool _guardando = false;
  bool _permitirSalida = false;
  bool _sucio = false;
  bool _mostrarErrorDias = false;
  int? _diaHover;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  bool get _esEdicion => widget.habitoExistente != null;

  bool get _tieneCambiosSinGuardar {
    if (_tituloController.text.trim() != _tituloInicial) return true;
    if (_descripcionController.text.trim() != _descripcionInicial) return true;
    if (_categoria != _categoriaInicial) return true;
    if (_diasSeleccionados.length != _diasIniciales.length ||
        !_diasSeleccionados.containsAll(_diasIniciales)) {
      return true;
    }
    if (_recordatorioActivo != _recordatorioInicial) return true;
    if (_recordatorioActivo &&
        (_horaRecordatorio.hour != _horaInicial.hour ||
            _horaRecordatorio.minute != _horaInicial.minute)) {
      return true;
    }
    return false;
  }

  void _onTextoCambio() {
    final ahoraSucio = _tieneCambiosSinGuardar;
    if (ahoraSucio != _sucio && mounted) {
      setState(() => _sucio = ahoraSucio);
    }
  }

  @override
  void initState() {
    super.initState();
    final existente = widget.habitoExistente;
    _tituloController = TextEditingController(text: existente?.titulo ?? '');
    _descripcionController =
        TextEditingController(text: existente?.descripcion ?? '');
    _categoria = existente != null &&
            HabitModel.esCategoriaValida(existente.categoria)
        ? existente.categoria
        : HabitModel.categoriasValidas.first;
    _diasSeleccionados = existente != null
        ? Set<int>.from(existente.diasSemana)
        : <int>{};
    _recordatorioActivo = existente?.horaRecordatorio != null;
    _horaRecordatorio = _parsearHora(existente?.horaRecordatorio);

    _tituloInicial = _tituloController.text.trim();
    _descripcionInicial = _descripcionController.text.trim();
    _categoriaInicial = _categoria;
    _diasIniciales = Set<int>.from(_diasSeleccionados);
    _recordatorioInicial = _recordatorioActivo;
    _horaInicial = _horaRecordatorio;

    _tituloController.addListener(_onTextoCambio);
    _descripcionController.addListener(_onTextoCambio);
  }

  @override
  void dispose() {
    _tituloController.removeListener(_onTextoCambio);
    _descripcionController.removeListener(_onTextoCambio);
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

  Future<void> _seleccionarHora(AppStrings t) async {
    final elegida = await showTimePicker(
      context: context,
      initialTime: _horaRecordatorio,
      helpText: t.seleccionarHora,
      cancelText: t.cancelar,
      confirmText: t.aceptar,
      hourLabelText: t.horaLabel,
      minuteLabelText: t.minutoLabel,
      builder: (pickerContext, child) {
        return Localizations.override(
          context: pickerContext,
          locale: const Locale('en'),
          child: MediaQuery(
            data: MediaQuery.of(pickerContext)
                .copyWith(alwaysUse24HourFormat: false),
            child: child!,
          ),
        );
      },
    );
    if (elegida != null) {
      setState(() => _horaRecordatorio = elegida);
    }
  }

  void _aplicarSugerencia(HabitSuggestion sugerencia) {
    setState(() {
      _tituloController.text = sugerencia.titulo;
      _descripcionController.text = sugerencia.descripcion;
      _categoria = sugerencia.categoria;
      _diasSeleccionados = Set<int>.from(sugerencia.diasSemana);
      _mostrarErrorDias = false;
    });
  }

  Future<void> _guardar(AppStrings t) async {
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
      setState(() => _permitirSalida = true);
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastListoBadge,
        titulo: _esEdicion ? t.habitoActualizado : t.habitoCreado,
        mensaje: _tituloController.text.trim(),
        icon: Icons.check_circle_rounded,
        duracion: const Duration(seconds: 4),
      );
      Navigator.of(context).pop(true);
    } else {
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastErrorBadge,
        titulo: t.toastErrorTitulo,
        mensaje: t.traducirErrorHabito(
          habitProvider.error ?? t.errGuardarHabito,
        ),
        icon: Icons.error_outline_rounded,
        acento: const Color(0xFFEF4444),
        duracion: const Duration(seconds: 4),
      );
    }
  }

  Future<void> _confirmarYEliminar(AppStrings t) async {
    final existente = widget.habitoExistente;
    if (existente == null || _guardando) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.confirmarEliminarTitulo),
          content: Text(t.confirmarEliminarContenido(existente.titulo)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancelar),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.eliminar),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() => _guardando = true);
    final habitProvider = context.read<HabitProvider>();
    final ok = await habitProvider.eliminarHabito(existente.id);
    if (!mounted) return;
    setState(() => _guardando = false);

    if (ok) {
      setState(() => _permitirSalida = true);
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastEliminadoBadge,
        titulo: t.habitoEliminado,
        mensaje: existente.titulo,
        icon: Icons.delete_outline_rounded,
        acento: const Color(0xFFF59E0B),
        duracion: const Duration(seconds: 4),
      );
      Navigator.of(context).pop(true);
    } else {
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastErrorBadge,
        titulo: t.toastErrorTitulo,
        mensaje: t.traducirErrorHabito(
          habitProvider.error ?? t.errorEliminar,
        ),
        icon: Icons.error_outline_rounded,
        acento: const Color(0xFFEF4444),
        duracion: const Duration(seconds: 4),
      );
    }
  }

  Future<bool> _confirmarDescartarCambios(AppStrings t) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.descartarCambiosTitulo),
          content: Text(t.descartarCambiosContenido),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.seguirEditando),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.descartar),
            ),
          ],
        );
      },
    );
    return resultado ?? false;
  }

  Future<void> _mostrarDialogoCrearCategoria(AppStrings t) async {
    final habitProvider = context.read<HabitProvider>();
    if (habitProvider.categoriasPersonalizadas.length >=
        CustomCategoryModel.maxCategoriasPorUsuario) {
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastErrorBadge,
        titulo: t.toastErrorTitulo,
        mensaje: t.errMaxCategorias(CustomCategoryModel.maxCategoriasPorUsuario),
        icon: Icons.info_outline_rounded,
        acento: const Color(0xFFF59E0B),
        duracion: const Duration(seconds: 4),
      );
      return;
    }

    final creada = await showDialog<CustomCategoryModel>(
      context: context,
      builder: (_) => _CrearCategoriaDialog(habitProvider: habitProvider),
    );

    if (creada != null && mounted) {
      setState(() => _categoria = creada.nombre);
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastCategoriaBadge,
        titulo: t.categoriaCreadaTitulo,
        mensaje: creada.nombre,
        icon: CustomCategoryModel.iconoPorClave(creada.iconoClave),
        duracion: const Duration(seconds: 4),
      );
    }
  }

  Future<void> _confirmarEliminarCategoria(
    CustomCategoryModel cat,
    AppStrings t,
  ) async {
    final habitProvider = context.read<HabitProvider>();
    final afectados = await habitProvider.contarHabitosEnCategoria(cat.nombre);
    if (!mounted) return;

    final otroLabel = t.traducirCategoria(HabitModel.categoriaOtro);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.confirmarEliminarCategoriaTitulo(cat.nombre)),
          content: Text(
            afectados > 0
                ? t.confirmarEliminarCategoriaConHabitos(
                    cat.nombre,
                    afectados,
                    otroLabel,
                  )
                : t.confirmarEliminarCategoriaVacia,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancelar),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                afectados > 0
                    ? t.eliminarYMoverAOtro(otroLabel)
                    : t.eliminar,
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    final movidos = await habitProvider.eliminarCategoriaPersonalizada(cat);
    if (!mounted) return;

    if (movidos != null) {
      if (_categoria.trim().toLowerCase() == cat.nombre.trim().toLowerCase()) {
        setState(() => _categoria = HabitModel.categoriaOtro);
      }
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastCategoriaBadge,
        titulo: t.categoriaEliminadaVacia(cat.nombre),
        mensaje: movidos > 0
            ? t.categoriaEliminadaMovidos(cat.nombre, movidos, otroLabel)
            : t.confirmarEliminarCategoriaVacia,
        icon: Icons.delete_outline_rounded,
        acento: movidos > 0 ? const Color(0xFFF59E0B) : AppTheme.neonVerde,
        duracion: const Duration(seconds: 5),
      );
    } else {
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastErrorBadge,
        titulo: t.toastErrorTitulo,
        mensaje: t.traducirErrorHabito(
          habitProvider.error ?? t.errorEliminar,
        ),
        icon: Icons.error_outline_rounded,
        acento: const Color(0xFFEF4444),
        duracion: const Duration(seconds: 4),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<SettingsProvider>().textos;
    final habitProvider = context.watch<HabitProvider>();
    final esOscuro = AppTheme.esOscuro(context);
    final totalDias = _diasSeleccionados.length;
    final letras = t.letrasDias;

    final sugerenciasDisponibles = _esEdicion
        ? const <HabitSuggestion>[]
        : t.sugerenciasHabitos
            .where((s) => !habitProvider.existeHabitoConTitulo(s.titulo))
            .toList();

    final Color textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;
    final Color textoOsc =
        esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro;

    return PopScope(
      canPop: _permitirSalida || _guardando || !_tieneCambiosSinGuardar,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final confirmar = await _confirmarDescartarCambios(t);
        if (confirmar && mounted) {
          setState(() => _permitirSalida = true);
          navigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _esEdicion ? t.editarHabitoTitulo : t.nuevoHabitoTitulo,
          ),
          actions: [
            if (_esEdicion)
              IconButton(
                tooltip: t.eliminarHabito,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFF87171),
                ),
                onPressed: _guardando ? null : () => _confirmarYEliminar(t),
              ),
          ],
        ),
      body: OrganicGlowBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autovalidateMode,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FadeSlideIn(
                        child: HoverGlowCard(
                          color: esOscuro
                              ? AppTheme.superficieOscuraElevada
                              : AppTheme.verdeSalvia,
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
                                      t.cultivaBienestar,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: textoOsc,
                                          ),
                                    ),
                                    Text(
                                      t.cultivaSubtitulo,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: textoSec),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (sugerenciasDisponibles.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        FadeSlideIn(
                          delayMs: 30,
                          child: HoverGlowCard(
                            padding: const EdgeInsets.all(14),
                            glowColor: AppTheme.neonVerde,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.auto_awesome,
                                      size: 18,
                                      color: esOscuro
                                          ? AppTheme.neonVerde
                                          : AppTheme.esmeralda,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        t.sugerenciasRapidasTitulo,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: textoOsc,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  t.sugerenciasRapidasSubtitulo,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: textoSec),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: sugerenciasDisponibles.map((sug) {
                                    final colorCat =
                                        AppTheme.colorCategoria(sug.categoria);
                                    final fondoCat =
                                        AppTheme.fondoCategoria(sug.categoria);
                                    final seleccionado = _tituloController.text
                                            .trim()
                                            .toLowerCase() ==
                                        sug.titulo.trim().toLowerCase();
                                    return ActionChip(
                                      avatar: Icon(
                                        AppTheme.iconoCategoria(sug.categoria),
                                        size: 16,
                                        color: esOscuro
                                            ? AppTheme.neonVerde
                                            : colorCat,
                                      ),
                                      label: Text(sug.titulo),
                                      backgroundColor: seleccionado
                                          ? (esOscuro
                                              ? AppTheme.neonVerde
                                                  .withValues(alpha: 0.22)
                                              : fondoCat)
                                          : (esOscuro
                                              ? AppTheme.negroCarbon
                                              : fondoCat.withValues(
                                                  alpha: 0.55)),
                                      side: BorderSide(
                                        color: seleccionado
                                            ? AppTheme.neonVerde
                                            : colorCat.withValues(alpha: 0.40),
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: textoOsc,
                                      ),
                                      onPressed: () => _aplicarSugerencia(sug),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
                                decoration: InputDecoration(
                                  labelText: t.tituloHabitoLabel,
                                  hintText: t.tituloHabitoHint,
                                ),
                                validator: (value) {
                                  final texto = value?.trim() ?? '';
                                  if (texto.isEmpty) {
                                    return t.errTituloObligatorio;
                                  }
                                  if (texto.length < 3) {
                                    return t.errTituloCorto;
                                  }
                                  if (context
                                      .read<HabitProvider>()
                                      .existeHabitoConTitulo(
                                        texto,
                                        excluirId: widget.habitoExistente?.id,
                                      )) {
                                    return t.errTituloDuplicado;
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
                                decoration: InputDecoration(
                                  labelText: t.descripcionOpcionalLabel,
                                  hintText: t.descripcionOpcionalHint,
                                  alignLabelWithHint: true,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                t.categoriaLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: textoOsc,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  ...habitProvider.categoriasDisponibles
                                      .map((cat) {
                                    final seleccionada = _categoria == cat;
                                    final colorCat =
                                        AppTheme.colorCategoria(cat);
                                    final fondoCat =
                                        AppTheme.fondoCategoria(cat);
                                    CustomCategoryModel? customMatch;
                                    for (final c in habitProvider
                                        .categoriasPersonalizadas) {
                                      if (c.nombre == cat) {
                                        customMatch = c;
                                        break;
                                      }
                                    }

                                    if (customMatch != null) {
                                      final customCat = customMatch;
                                      return InputChip(
                                        key: ValueKey<String>(
                                          'custom_cat_${customCat.nombre}',
                                        ),
                                        showCheckmark: false,
                                        selected: seleccionada,
                                        avatar: Icon(
                                          AppTheme.iconoCategoria(cat),
                                          size: 16,
                                          color: seleccionada
                                              ? Colors.white
                                              : (esOscuro
                                                  ? Colors.white70
                                                  : colorCat),
                                        ),
                                        label: Text(customCat.nombre),
                                        selectedColor: colorCat,
                                        backgroundColor: esOscuro
                                            ? AppTheme.negroCarbon
                                            : fondoCat.withValues(alpha: 0.55),
                                        side: BorderSide(
                                          color: seleccionada
                                              ? colorCat
                                              : colorCat.withValues(
                                                  alpha: 0.35,
                                                ),
                                        ),
                                        labelStyle: TextStyle(
                                          color: seleccionada
                                              ? Colors.white
                                              : textoOsc,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.5,
                                        ),
                                        deleteIcon: Icon(
                                          Icons.close_rounded,
                                          size: 15,
                                          color: seleccionada
                                              ? Colors.white
                                              : textoSec,
                                        ),
                                        deleteButtonTooltipMessage:
                                            t.eliminarCategoriaTooltip,
                                        onSelected: (_) =>
                                            setState(() => _categoria = cat),
                                        onDeleted: () =>
                                            _confirmarEliminarCategoria(
                                          customCat,
                                          t,
                                        ),
                                      );
                                    }

                                    return ChoiceChip(
                                      showCheckmark: false,
                                      selected: seleccionada,
                                      avatar: Icon(
                                        AppTheme.iconoCategoria(cat),
                                        size: 16,
                                        color: seleccionada
                                            ? Colors.white
                                            : (esOscuro
                                                ? Colors.white70
                                                : colorCat),
                                      ),
                                      label: Text(t.traducirCategoria(cat)),
                                      selectedColor: colorCat,
                                      backgroundColor: esOscuro
                                          ? AppTheme.negroCarbon
                                          : fondoCat.withValues(alpha: 0.55),
                                      side: BorderSide(
                                        color: seleccionada
                                            ? colorCat
                                            : colorCat.withValues(alpha: 0.35),
                                      ),
                                      labelStyle: TextStyle(
                                        color: seleccionada
                                            ? Colors.white
                                            : textoOsc,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12.5,
                                      ),
                                      onSelected: (_) =>
                                          setState(() => _categoria = cat),
                                    );
                                  }),
                                  ActionChip(
                                    key: const ValueKey<String>(
                                      'btn_nueva_categoria',
                                    ),
                                    avatar: Icon(
                                      Icons.add_circle_outline_rounded,
                                      size: 16,
                                      color: esOscuro
                                          ? AppTheme.neonVerde
                                          : AppTheme.verdeBosque,
                                    ),
                                    label: Text(t.nuevaCategoriaBtn),
                                    backgroundColor: esOscuro
                                        ? AppTheme.negroCarbon
                                        : AppTheme.verdeSalvia
                                            .withValues(alpha: 0.65),
                                    side: BorderSide(
                                      color: (esOscuro
                                              ? AppTheme.neonVerde
                                              : AppTheme.esmeralda)
                                          .withValues(alpha: 0.55),
                                      width: 1.1,
                                    ),
                                    labelStyle: TextStyle(
                                      color: esOscuro
                                          ? AppTheme.neonVerde
                                          : AppTheme.verdeBosque,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                    onPressed: () =>
                                        _mostrarDialogoCrearCategoria(t),
                                  ),
                                ],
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
                                    t.frecuenciaSemanal,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: textoOsc,
                                        ),
                                  ),
                                  _TodosLosDiasButton(
                                    label: t.todosLosDias,
                                    todosActivos:
                                        _diasSeleccionados.length == 7,
                                    onTap: () {
                                      setState(() {
                                        if (_diasSeleccionados.length == 7) {
                                          _diasSeleccionados = <int>{};
                                        } else {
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
                                        }
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(7, (idx) {
                                  final diaNum = idx + 1;
                                  final activo =
                                      _diasSeleccionados.contains(diaNum);
                                  final hover = _diaHover == diaNum;
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 2),
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        onEnter: (_) =>
                                            setState(() => _diaHover = diaNum),
                                        onExit: (_) =>
                                            setState(() => _diaHover = null),
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          onTap: () {
                                            setState(() {
                                              if (activo) {
                                                _diasSeleccionados
                                                    .remove(diaNum);
                                              } else {
                                                _diasSeleccionados.add(diaNum);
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
                                                        ? (esOscuro
                                                            ? AppTheme
                                                                .superficieOscuraElevada
                                                            : AppTheme
                                                                .verdeSalvia)
                                                        : (esOscuro
                                                            ? AppTheme
                                                                .negroCarbon
                                                            : Colors.white)),
                                                border: Border.all(
                                                  color: activo || hover
                                                      ? AppTheme.neonMenta
                                                      : (esOscuro
                                                          ? AppTheme
                                                              .bordeOscuroNeon
                                                          : AppTheme
                                                              .bordeSuave),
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
                                                letras[idx],
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: activo
                                                      ? AppTheme.fondoObsidiana
                                                      : textoOsc,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                t.diasSeleccionadosTexto(totalDias),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: textoSec),
                              ),
                              if (_mostrarErrorDias) ...[
                                const SizedBox(height: 6),
                                Text(
                                  t.errDiasVacio,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFEF4444),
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
                          color: esOscuro
                              ? AppTheme.superficieOscuraElevada
                              : AppTheme.verdeSalvia,
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              SwitchListTile(
                                title: Text(
                                  t.recordatorioDiario,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: textoOsc,
                                  ),
                                ),
                                subtitle: Text(
                                  t.recordatorioSubtitulo,
                                  style: TextStyle(color: textoSec),
                                ),
                                value: _recordatorioActivo,
                                activeThumbColor: esOscuro
                                    ? AppTheme.neonVerde
                                    : AppTheme.verdeBosque,
                                onChanged: (valor) {
                                  setState(() => _recordatorioActivo = valor);
                                  if (valor) {
                                    NotificationService.instance
                                        .solicitarPermisos();
                                  }
                                },
                              ),
                              if (_recordatorioActivo)
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Wrap(
                                        alignment:
                                            WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          Text(
                                            t.horaPreferida,
                                            style: TextStyle(color: textoOsc),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () =>
                                                _seleccionarHora(t),
                                            icon: const Icon(Icons.access_time,
                                                size: 18),
                                            label: Text(
                                              _formatearHora12(
                                                  _horaRecordatorio),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        alignment:
                                            WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          Text(
                                            t.recordatorioActivoInfo(
                                              _formatearHora12(
                                                  _horaRecordatorio),
                                            ),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: textoSec,
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: () async {
                                              final tituloHab = _tituloController
                                                      .text
                                                      .trim()
                                                      .isNotEmpty
                                                  ? _tituloController.text
                                                      .trim()
                                                  : t.nuevoHabito;
                                              final horaTexto =
                                                  _formatearHora12(
                                                      _horaRecordatorio);
                                              await NotificationService.instance
                                                  .mostrarNotificacionPrueba(
                                                titulo: t.appTitle,
                                                cuerpo: t.horaDeTuHabito(
                                                    tituloHab),
                                                tituloHabito: tituloHab,
                                                categoria: _categoria,
                                                hora: horaTexto,
                                              );
                                            },
                                            icon: const Icon(
                                              Icons
                                                  .notifications_active_outlined,
                                              size: 16,
                                            ),
                                            label: Text(t.probarAviso),
                                          ),
                                        ],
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
                          onPressed: _guardando ? null : () => _guardar(t),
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
                            _esEdicion ? t.guardarCambios : t.guardarHabito,
                          ),
                        ),
                      ),
                      if (_esEdicion) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            foregroundColor: esOscuro
                                ? const Color(0xFFF87171)
                                : const Color(0xFFDC2626),
                            side: BorderSide(
                              color: (esOscuro
                                      ? const Color(0xFFF87171)
                                      : const Color(0xFFDC2626))
                                  .withValues(alpha: 0.55),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed:
                              _guardando ? null : () => _confirmarYEliminar(t),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text(t.eliminarHabito),
                        ),
                      ],
                    ],
                  ),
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

/// Botón redondeado verde con animación e iluminación neón al pasar el cursor.
class _TodosLosDiasButton extends StatefulWidget {
  final String label;
  final bool todosActivos;
  final VoidCallback onTap;

  const _TodosLosDiasButton({
    required this.label,
    required this.todosActivos,
    required this.onTap,
  });

  @override
  State<_TodosLosDiasButton> createState() => _TodosLosDiasButtonState();
}

class _TodosLosDiasButtonState extends State<_TodosLosDiasButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final fg = esOscuro ? AppTheme.fondoObsidiana : Colors.white;
    final iluminado = _hover || widget.todosActivos;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: esOscuro
                  ? const [AppTheme.neonVerde, Color(0xFF00C853)]
                  : const [Color(0xFF059669), Color(0xFF00C853)],
            ),
            border: Border.all(
              color: AppTheme.neonVerde.withValues(alpha: iluminado ? 0.90 : 0.45),
              width: _hover ? 1.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.neonVerde.withValues(
                  alpha: _hover ? 0.55 : (widget.todosActivos ? 0.36 : 0.24),
                ),
                blurRadius: _hover ? 18 : 11,
                spreadRadius: _hover ? 1.2 : 0,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.done_all_rounded, size: 15, color: fg),
                    const SizedBox(width: 5),
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Diálogo para crear una categoría personalizada eligiendo nombre y 1 de 20 íconos.
class _CrearCategoriaDialog extends StatefulWidget {
  final HabitProvider habitProvider;

  const _CrearCategoriaDialog({required this.habitProvider});

  @override
  State<_CrearCategoriaDialog> createState() => _CrearCategoriaDialogState();
}

class _CrearCategoriaDialogState extends State<_CrearCategoriaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  String _iconoSeleccionado = CustomCategoryModel.catalogoIconos.first.clave;
  bool _iconoManual = false;
  bool _iconoAuto = false;
  int _paginaIconos = 0;
  bool _guardando = false;
  String? _errorGuardar;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar(AppStrings t) async {
    if (_guardando) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _guardando = true;
      _errorGuardar = null;
    });

    final navigator = Navigator.of(context);
    final creada = await widget.habitProvider.crearCategoriaPersonalizada(
      nombre: _nombreCtrl.text,
      iconoClave: _iconoSeleccionado,
    );

    if (!mounted) return;
    if (creada != null) {
      navigator.pop(creada);
    } else {
      setState(() {
        _guardando = false;
        _errorGuardar = t.traducirErrorHabito(
          widget.habitProvider.error ?? t.errCategoriaDuplicada,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<SettingsProvider>().textos;
    final esOscuro = AppTheme.esOscuro(context);
    final textoOsc = esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro;
    final textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;

    return AlertDialog(
      title: Text(t.crearCategoriaTitulo),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nombreCtrl,
                  autofocus: true,
                  maxLength: 25,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _guardar(t),
                  onChanged: (valor) {
                    if (_iconoManual) return;
                    final sug = CustomCategoryModel.sugerirIcono(valor);
                    setState(() {
                      _iconoSeleccionado =
                          sug ?? CustomCategoryModel.catalogoIconos.first.clave;
                      _iconoAuto = sug != null;
                      if (sug != null) {
                        _paginaIconos = CustomCategoryModel.paginaDeIcono(sug);
                      }
                    });
                  },
                  decoration: InputDecoration(
                    labelText: t.nombreCategoriaLabel,
                    hintText: t.nombreCategoriaHint,
                    prefixIcon: Icon(
                      CustomCategoryModel.iconoPorClave(_iconoSeleccionado),
                    ),
                  ),
                  validator: (value) {
                    final texto = (value ?? '')
                        .trim()
                        .replaceAll(RegExp(r'\s+'), ' ');
                    if (texto.isEmpty) return t.errCategoriaVacia;
                    if (texto.length < 3 || texto.length > 25) {
                      return t.errCategoriaLongitud;
                    }
                    if (!HabitModel.esCategoriaValida(texto)) {
                      return t.errCategoriaCaracteres;
                    }
                    if (widget.habitProvider.existeCategoria(texto)) {
                      return t.errCategoriaDuplicada;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: Row(
                    key: ValueKey<bool>(_iconoAuto),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: _iconoAuto
                              ? (esOscuro
                                  ? AppTheme.neonVerde
                                  : AppTheme.esmeralda)
                              : textoSec,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _iconoAuto
                              ? t.iconoSugeridoAuto
                              : t.iconoSugerenciaHint,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                _iconoAuto ? FontWeight.w600 : FontWeight.w400,
                            color: _iconoAuto
                                ? (esOscuro
                                    ? AppTheme.neonVerde
                                    : AppTheme.esmeralda)
                                : textoSec,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  t.eligeIconoLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: textoSec,
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (_) {
                    const porPagina = CustomCategoryModel.iconosPorPagina;
                    final todos = CustomCategoryModel.catalogoIconos;
                    final totalPaginas = (todos.length / porPagina).ceil();
                    final paginaSegura = _paginaIconos.clamp(0, totalPaginas - 1);
                    final inicio = paginaSegura * porPagina;
                    final fin = (inicio + porPagina).clamp(0, todos.length);
                    final itemsPagina = todos.sublist(inicio, fin);
                    final colorActivo =
                        esOscuro ? AppTheme.neonVerde : AppTheme.verdeBosque;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 160),
                          child: Column(
                            key: ValueKey<int>(paginaSegura),
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(4, (fila) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: fila < 3 ? 8 : 0,
                                ),
                                child: Row(
                                  children: List.generate(7, (col) {
                                    final idx = fila * 7 + col;
                                    final child = idx < itemsPagina.length
                                        ? (() {
                                            final opt = itemsPagina[idx];
                                            final activo =
                                                _iconoSeleccionado == opt.clave;
                                            return InkWell(
                                              key: ValueKey<String>(
                                                'icon_opt_${opt.clave}',
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              onTap: () => setState(() {
                                                _iconoSeleccionado = opt.clave;
                                                _iconoManual = true;
                                                _iconoAuto = false;
                                              }),
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 150,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: activo
                                                      ? colorActivo
                                                      : (esOscuro
                                                          ? AppTheme.negroCarbon
                                                          : AppTheme.verdeSalvia
                                                              .withValues(
                                                              alpha: 0.6,
                                                            )),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: activo
                                                        ? AppTheme.neonVerde
                                                        : (esOscuro
                                                            ? AppTheme
                                                                .bordeOscuroNeon
                                                            : AppTheme
                                                                .bordeSuave),
                                                    width: activo ? 1.6 : 1.0,
                                                  ),
                                                  boxShadow: activo
                                                      ? [
                                                          BoxShadow(
                                                            color: AppTheme
                                                                .neonVerde
                                                                .withValues(
                                                              alpha: 0.35,
                                                            ),
                                                            blurRadius: 8,
                                                          ),
                                                        ]
                                                      : const [],
                                                ),
                                                child: Icon(
                                                  opt.icon,
                                                  size: 19,
                                                  color: activo
                                                      ? (esOscuro
                                                          ? AppTheme
                                                              .fondoObsidiana
                                                          : Colors.white)
                                                      : textoOsc,
                                                ),
                                              ),
                                            );
                                          })()
                                        : const SizedBox.shrink();

                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: col < 6 ? 8 : 0,
                                        ),
                                        child: AspectRatio(
                                          aspectRatio: 1,
                                          child: child,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              key: const ValueKey<String>('icon_page_prev'),
                              tooltip: t.paginaAnteriorTooltip,
                              visualDensity: VisualDensity.compact,
                              iconSize: 20,
                              onPressed: paginaSegura > 0
                                  ? () => setState(
                                        () => _paginaIconos = paginaSegura - 1,
                                      )
                                  : null,
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            const SizedBox(width: 4),
                            ...List.generate(totalPaginas, (pIdx) {
                              final esActual = pIdx == paginaSegura;
                              return InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () =>
                                    setState(() => _paginaIconos = pIdx),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 6,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    width: esActual ? 18 : 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: esActual
                                          ? (esOscuro
                                              ? AppTheme.neonVerde
                                              : AppTheme.verdeBosque)
                                          : textoSec.withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 8),
                            Text(
                              '${paginaSegura + 1} / $totalPaginas',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: textoSec,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              key: const ValueKey<String>('icon_page_next'),
                              tooltip: t.paginaSiguienteTooltip,
                              visualDensity: VisualDensity.compact,
                              iconSize: 20,
                              onPressed: paginaSegura < totalPaginas - 1
                                  ? () => setState(
                                        () => _paginaIconos = paginaSegura + 1,
                                      )
                                  : null,
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                if (_errorGuardar != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _errorGuardar!,
                      style: const TextStyle(
                        color: Color(0xFF991B1B),
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardando ? null : () => Navigator.of(context).pop(),
          child: Text(t.cancelar),
        ),
        FilledButton(
          onPressed: _guardando ? null : () => _guardar(t),
          child: _guardando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(t.crearBtn),
        ),
      ],
    );
  }
}
