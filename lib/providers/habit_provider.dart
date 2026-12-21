import 'dart:async';
import 'package:flutter/foundation.dart';
import '../l10n/app_strings.dart';
import '../models/custom_category_model.dart';
import '../models/habit_model.dart';
import '../services/habit_service.dart';
import '../services/notification_service.dart';
import '../services/stats_calculator.dart';
import '../services/streak_calculator.dart';
import '../services/streak_milestone.dart';
import '../theme/app_theme.dart';

/// Estado de hábitos, check-in diario, rachas y estadísticas (HU-07 a HU-21).
class HabitProvider extends ChangeNotifier {
  final HabitService? _injectedHabitService;
  late final HabitService _habitService = _injectedHabitService ?? HabitService();
  final NotificationService _notificationService;

  StreamSubscription<List<HabitModel>>? _habitosSub;
  StreamSubscription<Map<String, bool>>? _logsHoySub;
  StreamSubscription<List<CustomCategoryModel>>? _categoriasSub;
  final StreamController<StreakMilestoneEvent> _hitosController =
      StreamController<StreakMilestoneEvent>.broadcast();

  String? _userId;
  List<HabitModel> _habitosActivos = [];
  List<CustomCategoryModel> _categoriasPersonalizadas = [];
  Map<String, bool> _logsHoy = {};
  final Set<String> _procesandoCheckIn = {};
  final Map<String, int> _ultimasRachas = {};
  final Set<String> _hitosCelebrados = {};
  bool _rachasInicializadas = false;
  String? _ultimaFechaSyncRachas;
  bool _soloHoy = true;
  String? _categoriaFiltro;
  bool _cargandoHabitos = false;
  bool _cargandoEstadisticas = false;
  int _diasEstadisticas = 7;
  PeriodStatsResult? _estadisticas;
  List<HabitModel> _todosLosHabitos = [];
  String? _error;

  HabitProvider({
    HabitService? habitService,
    NotificationService? notificationService,
  })  : _injectedHabitService = habitService,
        _notificationService =
            notificationService ?? NotificationService.instance;

  List<HabitModel> get habitosActivos => _habitosActivos;

  List<CustomCategoryModel> get categoriasPersonalizadas =>
      _categoriasPersonalizadas;

  /// Orden visual acordado: 5 principales → personalizadas del usuario → `Otro`.
  List<String> get categoriasDisponibles => [
        ...HabitModel.categoriasPrincipales,
        ..._categoriasPersonalizadas.map((c) => c.nombre),
        HabitModel.categoriaOtro,
      ];

  bool existeCategoria(String nombre) {
    final lower = nombre.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
    if (lower.isEmpty) return false;
    if (categoriasDisponibles.any((c) => c.toLowerCase() == lower)) {
      return true;
    }
    for (final code in AppStrings.idiomasSoportados) {
      final str = AppStrings.of(code);
      for (final canonica in HabitModel.categoriasValidas) {
        if (str.traducirCategoria(canonica).toLowerCase() == lower) {
          return true;
        }
      }
    }
    return false;
  }

  List<HabitModel> get habitosDeHoy {
    final diaHoy = DateTime.now().weekday;
    return _habitosActivos.where((h) => h.diasSemana.contains(diaHoy)).toList();
  }

  List<HabitModel> get habitosVisibles {
    final base = _soloHoy ? habitosDeHoy : _habitosActivos;
    if (_categoriaFiltro == null) return base;
    return base.where((h) => h.categoria == _categoriaFiltro).toList();
  }

  List<HabitModel> get habitosArchivados =>
      _todosLosHabitos.where((h) => !h.estadoActivo).toList();

  String? get categoriaFiltro => _categoriaFiltro;
  Map<String, bool> get logsHoy => _logsHoy;
  bool estaProcesandoCheckIn(String habitId) =>
      _procesandoCheckIn.contains(habitId);
  bool get soloHoy => _soloHoy;
  bool get cargandoHabitos => _cargandoHabitos;
  bool get cargandoEstadisticas => _cargandoEstadisticas;
  int get diasEstadisticas => _diasEstadisticas;
  PeriodStatsResult? get estadisticas => _estadisticas;
  List<HabitModel> get todosLosHabitos => _todosLosHabitos;
  String? get error => _error;
  Stream<StreakMilestoneEvent> get hitosEnVivo => _hitosController.stream;

  int get mejorRachaGlobal {
    int maxRacha = 0;
    for (final h in _habitosActivos) {
      if (h.mejorRacha > maxRacha) maxRacha = h.mejorRacha;
    }
    return maxRacha;
  }

  int get totalHoyCount => habitosDeHoy.length;

  int get completadosHoyCount =>
      habitosDeHoy.where((h) => _logsHoy[h.id] == true).length;

  double get porcentajeHoy =>
      totalHoyCount == 0 ? 0.0 : completadosHoyCount / totalHoyCount;

  bool existeHabitoConTitulo(String titulo, {String? excluirId}) {
    final normalizado = titulo.trim().toLowerCase();
    if (normalizado.isEmpty) return false;
    return _habitosActivos.any(
      (h) =>
          h.id != excluirId &&
          h.titulo.trim().toLowerCase() == normalizado,
    );
  }

  void vincularUsuario(String? userId) {
    if (userId == null) {
      limpiarEstado();
      return;
    }
    if (_userId == userId) return;

    _habitosSub?.cancel();
    _logsHoySub?.cancel();
    _categoriasSub?.cancel();

    _userId = userId;
    _cargandoHabitos = true;
    _categoriasPersonalizadas = [];
    AppTheme.sincronizarCategoriasPersonalizadas(const []);
    _ultimasRachas.clear();
    _hitosCelebrados.clear();
    _rachasInicializadas = false;
    _ultimaFechaSyncRachas = null;
    _error = null;
    notifyListeners();

    _categoriasSub = _habitService
        .obtenerCategoriasPersonalizadas(userId)
        .listen(
      (cats) {
        _categoriasPersonalizadas = cats;
        AppTheme.sincronizarCategoriasPersonalizadas(cats);
        notifyListeners();
      },
      onError: (_) {},
    );

    _habitosSub = _habitService.obtenerHabitosActivos(userId).listen(
      (habitos) {
        _procesarHitosRacha(habitos);
        _habitosActivos = habitos;
        _cargandoHabitos = false;
        final hoyStr = StreakCalculator.formatearFecha(DateTime.now());
        if (habitos.isNotEmpty && _ultimaFechaSyncRachas != hoyStr) {
          _ultimaFechaSyncRachas = hoyStr;
          unawaited(_sincronizarRachasVencidasSeguro(habitos));
        }
        unawaited(_sincronizarRecordatoriosSeguro());
        notifyListeners();
      },
      onError: (Object e) {
        _error = _limpiarError(e);
        _cargandoHabitos = false;
        notifyListeners();
      },
    );

    _logsHoySub = _habitService.obtenerLogsPorFecha(userId, DateTime.now()).listen(
      (logs) {
        _logsHoy = logs;
        unawaited(_sincronizarRecordatoriosSeguro());
        notifyListeners();
      },
      onError: (Object e) {
        _error = _limpiarError(e);
        notifyListeners();
      },
    );

    cargarEstadisticas(dias: _diasEstadisticas);
  }

  void _procesarHitosRacha(List<HabitModel> habitos) {
    if (!_rachasInicializadas) {
      for (final h in habitos) {
        _ultimasRachas[h.id] = h.rachaActual;
      }
      _rachasInicializadas = true;
      return;
    }

    for (final h in habitos) {
      final previa = _ultimasRachas[h.id] ?? 0;
      if (h.rachaActual > previa && StreakMilestone.esHito(h.rachaActual)) {
        final clave = '${h.id}_${h.rachaActual}';
        if (_hitosCelebrados.add(clave) && !_hitosController.isClosed) {
          _hitosController.add(
            StreakMilestoneEvent(
              habitId: h.id,
              titulo: h.titulo,
              racha: h.rachaActual,
              estilo: StreakMilestone.estiloParaRacha(h.rachaActual),
            ),
          );
        }
      }
      _ultimasRachas[h.id] = h.rachaActual;
    }
  }

  void cambiarFiltroSoloHoy(bool valor) {
    if (_soloHoy != valor) {
      _soloHoy = valor;
      notifyListeners();
    }
  }

  void cambiarFiltroCategoria(String? categoria) {
    final nueva =
        (categoria == null || _categoriaFiltro == categoria) ? null : categoria;
    if (_categoriaFiltro != nueva) {
      _categoriaFiltro = nueva;
      notifyListeners();
    }
  }

  Future<bool> crearHabito({
    required String titulo,
    String descripcion = '',
    required String categoria,
    required List<int> diasSemana,
    String? horaRecordatorio,
  }) async {
    final uid = _userId;
    if (uid == null) return false;

    if (existeHabitoConTitulo(titulo)) {
      _error = 'Ya tienes un hábito activo con ese título.';
      notifyListeners();
      return false;
    }

    _error = null;
    try {
      final nuevo = HabitModel(
        id: '',
        userId: uid,
        titulo: titulo.trim(),
        descripcion: descripcion.trim(),
        categoria: categoria,
        diasSemana: List<int>.from(diasSemana)..sort(),
        horaRecordatorio: horaRecordatorio,
        fechaCreacion: DateTime.now(),
      );
      HabitService.validarHabito(nuevo);
      await _habitService.crearHabito(nuevo);
      await _sincronizarRecordatoriosSeguro();
      await cargarEstadisticas(dias: _diasEstadisticas);
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarHabito(HabitModel habito) async {
    if (existeHabitoConTitulo(habito.titulo, excluirId: habito.id)) {
      _error = 'Ya tienes un hábito activo con ese título.';
      notifyListeners();
      return false;
    }

    _error = null;
    try {
      HabitService.validarHabito(habito);
      await _habitService.actualizarHabito(habito);
      await _sincronizarRecordatoriosSeguro();
      await cargarEstadisticas(dias: _diasEstadisticas);
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> archivarHabito(String habitId) async {
    _error = null;
    try {
      await _habitService.archivarHabito(habitId);
      await _sincronizarRecordatoriosSeguro();
      await cargarEstadisticas(dias: _diasEstadisticas);
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> restaurarHabito(HabitModel habito) async {
    if (existeHabitoConTitulo(habito.titulo, excluirId: habito.id)) {
      _error = 'Ya tienes un hábito activo con ese título.';
      notifyListeners();
      return false;
    }

    _error = null;
    try {
      await _habitService.restaurarHabito(habito.id);
      final reactivado = HabitModel(
        id: habito.id,
        userId: habito.userId,
        titulo: habito.titulo,
        descripcion: habito.descripcion,
        categoria: habito.categoria,
        diasSemana: habito.diasSemana,
        horaRecordatorio: habito.horaRecordatorio,
        rachaActual: habito.rachaActual,
        mejorRacha: habito.mejorRacha,
        estadoActivo: true,
        fechaCreacion: habito.fechaCreacion,
      );
      unawaited(_sincronizarRachasVencidasSeguro([reactivado]));
      await _sincronizarRecordatoriosSeguro();
      await cargarEstadisticas(dias: _diasEstadisticas);
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarHabito(String habitId) async {
    final uid = _userId;
    if (uid == null) return false;

    _error = null;
    try {
      await _habitService.eliminarHabito(habitId, userId: uid);
      _ultimasRachas.remove(habitId);
      await _sincronizarRecordatoriosSeguro();
      await cargarEstadisticas(dias: _diasEstadisticas);
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      notifyListeners();
      return false;
    }
  }

  Future<int> contarHabitosEnCategoria(String nombreCategoria) async {
    final uid = _userId;
    final lower = nombreCategoria.trim().toLowerCase();
    List<HabitModel> lista =
        _todosLosHabitos.isNotEmpty ? _todosLosHabitos : _habitosActivos;
    if (uid != null) {
      try {
        lista = await _habitService.obtenerTodosLosHabitos(uid);
        _todosLosHabitos = lista;
      } catch (_) {}
    }
    return lista
        .where((h) => h.categoria.trim().toLowerCase() == lower)
        .length;
  }

  Future<CustomCategoryModel?> crearCategoriaPersonalizada({
    required String nombre,
    required String iconoClave,
  }) async {
    final uid = _userId;
    if (uid == null) return null;

    if (_categoriasPersonalizadas.length >=
        CustomCategoryModel.maxCategoriasPorUsuario) {
      _error =
          'Puedes crear hasta ${CustomCategoryModel.maxCategoriasPorUsuario} categorías personalizadas.';
      notifyListeners();
      return null;
    }

    final normalizada = HabitModel.normalizarCategoria(nombre);
    if (existeCategoria(normalizada)) {
      _error = 'Esa categoría ya existe.';
      notifyListeners();
      return null;
    }

    final usados = _categoriasPersonalizadas.map((c) => c.colorIndex).toSet();
    int colorIndex = _categoriasPersonalizadas.length %
        CustomCategoryModel.coloresPrimarios.length;
    for (int i = 0; i < CustomCategoryModel.coloresPrimarios.length; i++) {
      if (!usados.contains(i)) {
        colorIndex = i;
        break;
      }
    }

    _error = null;
    try {
      final creada = await _habitService.crearCategoriaPersonalizada(
        userId: uid,
        nombre: normalizada,
        iconoClave: iconoClave,
        colorIndex: colorIndex,
      );
      if (!_categoriasPersonalizadas.any((c) => c.id == creada.id)) {
        _categoriasPersonalizadas = [..._categoriasPersonalizadas, creada];
        AppTheme.sincronizarCategoriasPersonalizadas(_categoriasPersonalizadas);
      }
      notifyListeners();
      return creada;
    } catch (e) {
      _error = _limpiarError(e);
      notifyListeners();
      return null;
    }
  }

  Future<int?> eliminarCategoriaPersonalizada(
    CustomCategoryModel categoria,
  ) async {
    final uid = _userId;
    if (uid == null) return null;

    _error = null;
    try {
      final movidos = await _habitService.eliminarCategoriaPersonalizada(
        userId: uid,
        categoria: categoria,
      );
      _categoriasPersonalizadas = _categoriasPersonalizadas
          .where((c) => c.id != categoria.id)
          .toList();
      AppTheme.sincronizarCategoriasPersonalizadas(_categoriasPersonalizadas);
      if (_categoriaFiltro != null &&
          _categoriaFiltro!.trim().toLowerCase() ==
              categoria.nombre.trim().toLowerCase()) {
        _categoriaFiltro = null;
      }
      await _sincronizarRecordatoriosSeguro();
      await cargarEstadisticas(dias: _diasEstadisticas);
      return movidos;
    } catch (e) {
      _error = _limpiarError(e);
      notifyListeners();
      return null;
    }
  }

  Future<void> toggleCheckIn(HabitModel habito) async {
    if (_procesandoCheckIn.contains(habito.id)) return;

    final previo = _logsHoy[habito.id] ?? false;
    final nuevoEstado = !previo;

    _procesandoCheckIn.add(habito.id);
    _logsHoy = Map<String, bool>.from(_logsHoy)..[habito.id] = nuevoEstado;
    _error = null;
    notifyListeners();

    try {
      await _habitService.registrarCheckIn(
        habito: habito,
        fecha: DateTime.now(),
        completado: nuevoEstado,
      );
      await cargarEstadisticas(dias: _diasEstadisticas);
    } catch (e) {
      _logsHoy = Map<String, bool>.from(_logsHoy)..[habito.id] = previo;
      _error = _limpiarError(e);
    } finally {
      _procesandoCheckIn.remove(habito.id);
      notifyListeners();
    }
  }

  Future<void> cargarEstadisticas({int? dias}) async {
    final uid = _userId;
    if (uid == null) return;

    final periodo = dias ?? _diasEstadisticas;
    _diasEstadisticas = periodo;
    _cargandoEstadisticas = true;
    notifyListeners();

    try {
      final hoy = DateTime.now();
      final hoySoloFecha = DateTime(hoy.year, hoy.month, hoy.day);
      final desde = DateTime(
        hoySoloFecha.year,
        hoySoloFecha.month,
        hoySoloFecha.day - (periodo - 1),
      );

      final resultados = await Future.wait([
        _habitService.obtenerTodosLosHabitos(uid),
        _habitService.obtenerLogsPorRango(uid, desde, hoySoloFecha),
      ]);

      final todos = resultados[0] as List<HabitModel>;
      final logs = resultados[1] as List<dynamic>;

      _todosLosHabitos = todos;
      _estadisticas = StatsCalculator.calcularPeriodo(
        dias: periodo,
        todosLosHabitos: todos,
        logsDelPeriodo: logs.cast(),
        referenciaHoy: hoySoloFecha,
      );
    } catch (e) {
      _error = _limpiarError(e);
    } finally {
      _cargandoEstadisticas = false;
      notifyListeners();
    }
  }

  void limpiarEstado() {
    _habitosSub?.cancel();
    _logsHoySub?.cancel();
    _categoriasSub?.cancel();
    _habitosSub = null;
    _logsHoySub = null;
    _categoriasSub = null;
    _userId = null;
    _habitosActivos = [];
    _categoriasPersonalizadas = [];
    AppTheme.sincronizarCategoriasPersonalizadas(const []);
    _logsHoy = {};
    _procesandoCheckIn.clear();
    _ultimasRachas.clear();
    _hitosCelebrados.clear();
    _rachasInicializadas = false;
    _ultimaFechaSyncRachas = null;
    _soloHoy = true;
    _categoriaFiltro = null;
    _cargandoHabitos = false;
    _cargandoEstadisticas = false;
    _diasEstadisticas = 7;
    _estadisticas = null;
    _todosLosHabitos = [];
    _error = null;
    unawaited(_cancelarRecordatoriosSeguro());
    notifyListeners();
  }

  Future<void> _sincronizarRecordatoriosSeguro() async {
    try {
      await _notificationService.sincronizarRecordatorios(
        _habitosActivos,
        logsHoy: _logsHoy,
      );
    } catch (_) {}
  }

  Future<void> _cancelarRecordatoriosSeguro() async {
    try {
      await _notificationService.cancelarTodos();
    } catch (_) {}
  }

  Future<void> _sincronizarRachasVencidasSeguro(
    List<HabitModel> habitos,
  ) async {
    try {
      await _habitService.sincronizarRachasVencidas(habitos);
    } catch (_) {}
  }

  String _limpiarError(Object e) {
    final texto = e.toString();
    return texto.startsWith('Exception: ') ? texto.substring(11) : texto;
  }

  @override
  void dispose() {
    _habitosSub?.cancel();
    _logsHoySub?.cancel();
    _categoriasSub?.cancel();
    if (!_hitosController.isClosed) {
      _hitosController.close();
    }
    super.dispose();
  }
}
