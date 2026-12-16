import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/habit_model.dart';
import '../services/habit_service.dart';
import '../services/notification_service.dart';
import '../services/stats_calculator.dart';

/// Estado de hábitos, check-in diario, rachas y estadísticas (HU-07 a HU-21).
class HabitProvider extends ChangeNotifier {
  final HabitService? _injectedHabitService;
  late final HabitService _habitService = _injectedHabitService ?? HabitService();
  final NotificationService _notificationService;

  StreamSubscription<List<HabitModel>>? _habitosSub;
  StreamSubscription<Map<String, bool>>? _logsHoySub;

  String? _userId;
  List<HabitModel> _habitosActivos = [];
  Map<String, bool> _logsHoy = {};
  final Set<String> _procesandoCheckIn = {};
  bool _soloHoy = true;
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

  List<HabitModel> get habitosDeHoy {
    final diaHoy = DateTime.now().weekday;
    return _habitosActivos.where((h) => h.diasSemana.contains(diaHoy)).toList();
  }

  List<HabitModel> get habitosVisibles => _soloHoy ? habitosDeHoy : _habitosActivos;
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

    _userId = userId;
    _cargandoHabitos = true;
    _error = null;
    notifyListeners();

    _habitosSub = _habitService.obtenerHabitosActivos(userId).listen(
      (habitos) {
        _habitosActivos = habitos;
        _cargandoHabitos = false;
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

  void cambiarFiltroSoloHoy(bool valor) {
    if (_soloHoy != valor) {
      _soloHoy = valor;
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
    _habitosSub = null;
    _logsHoySub = null;
    _userId = null;
    _habitosActivos = [];
    _logsHoy = {};
    _procesandoCheckIn.clear();
    _soloHoy = true;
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

  String _limpiarError(Object e) {
    final texto = e.toString();
    return texto.startsWith('Exception: ') ? texto.substring(11) : texto;
  }

  @override
  void dispose() {
    _habitosSub?.cancel();
    _logsHoySub?.cancel();
    super.dispose();
  }
}
