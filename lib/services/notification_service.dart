import 'dart:async';
import 'dart:ui' show Color;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_strings.dart';
import '../models/habit_model.dart';
import 'reminder_scheduler.dart';
import 'web_notification_bridge.dart';

/// Evento emitido cuando un recordatorio de hábito se dispara en tiempo real.
class HabitReminderEvent {
  final String habitId;
  final String titulo;
  final String categoria;
  final String hora;

  const HabitReminderEvent({
    required this.habitId,
    required this.titulo,
    required this.categoria,
    required this.hora,
  });
}

/// Estado actual del permiso de notificaciones del navegador o dispositivo.
enum NotificationPermissionStatus { granted, pending, denied, unsupported }

/// Servicio unificado de recordatorios programados para Android y Web.
class NotificationService {
  NotificationService({this.modoPrueba = false});

  static final NotificationService instance = NotificationService();

  static const String _channelId = 'habitos_recordatorios';

  final bool modoPrueba;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<HabitReminderEvent> _recordatoriosController =
      StreamController<HabitReminderEvent>.broadcast();

  String _codigoIdioma = 'es';
  bool _inicializado = false;
  bool _tzInicializado = false;
  Timer? _webTimer;
  List<HabitModel> _habitosActivos = const [];
  Map<String, bool> _logsHoy = const {};
  final Set<String> _disparados = {};

  /// Sincroniza el idioma usado en las notificaciones locales y del navegador.
  void configurarIdioma(String codigo) {
    if (AppStrings.idiomasSoportados.contains(codigo)) {
      _codigoIdioma = codigo;
    }
  }

  Stream<HabitReminderEvent> get recordatoriosEnVivo =>
      _recordatoriosController.stream;

  bool get _esAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> inicializar() async {
    if (_inicializado) return;
    _configurarZonaHorariaLocal();

    if (!modoPrueba && _esAndroid) {
      try {
        const initAndroid =
            AndroidInitializationSettings('@mipmap/ic_launcher');
        const initSettings = InitializationSettings(android: initAndroid);
        await _plugin.initialize(initSettings);

        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final t = AppStrings.of(_codigoIdioma);
        await androidPlugin?.createNotificationChannel(
          AndroidNotificationChannel(
            _channelId,
            t.notifCanalNombre,
            description: t.notifCanalDescripcion,
            importance: Importance.high,
          ),
        );
      } catch (_) {}
    }

    if (!modoPrueba && kIsWeb) {
      _webTimer?.cancel();
      _webTimer = Timer.periodic(
        const Duration(seconds: 20),
        (_) => verificarRecordatoriosEn(DateTime.now()),
      );
    }

    _inicializado = true;
  }

  void _configurarZonaHorariaLocal() {
    if (_tzInicializado) return;
    tzdata.initializeTimeZones();
    _tzInicializado = true;

    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    const preferidas = [
      'America/Bogota',
      'America/Mexico_City',
      'America/Lima',
      'America/Santiago',
      'America/Argentina/Buenos_Aires',
      'America/New_York',
      'Europe/Madrid',
    ];

    for (final nombre in preferidas) {
      final loc = tz.timeZoneDatabase.locations[nombre];
      if (loc != null && loc.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(loc);
        return;
      }
    }

    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(loc);
        return;
      }
    }
  }

  Future<bool> solicitarPermisos() async {
    if (modoPrueba) return true;

    if (kIsWeb) {
      return requestWebNotificationPermission();
    }

    if (_esAndroid) {
      try {
        await inicializar();
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final permitido =
            await androidPlugin?.requestNotificationsPermission() ?? true;
        try {
          await androidPlugin?.requestExactAlarmsPermission();
        } catch (_) {}
        return permitido;
      } catch (_) {
        return false;
      }
    }

    return true;
  }

  /// Consulta en tiempo real si los avisos del sistema están activos, pendientes o bloqueados.
  Future<NotificationPermissionStatus> obtenerEstadoPermisos() async {
    if (modoPrueba) return NotificationPermissionStatus.granted;

    if (kIsWeb) {
      switch (getWebNotificationPermissionStatus()) {
        case 'granted':
          return NotificationPermissionStatus.granted;
        case 'denied':
          return NotificationPermissionStatus.denied;
        case 'default':
          return NotificationPermissionStatus.pending;
        default:
          return NotificationPermissionStatus.unsupported;
      }
    }

    if (_esAndroid) {
      try {
        await inicializar();
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final enabled = await androidPlugin?.areNotificationsEnabled();
        if (enabled == true) return NotificationPermissionStatus.granted;
        if (enabled == false) return NotificationPermissionStatus.pending;
        return NotificationPermissionStatus.granted;
      } catch (_) {
        return NotificationPermissionStatus.granted;
      }
    }

    return NotificationPermissionStatus.granted;
  }

  Future<void> sincronizarRecordatorios(
    List<HabitModel> habitos, {
    Map<String, bool> logsHoy = const {},
  }) async {
    _habitosActivos = List<HabitModel>.from(habitos);
    _logsHoy = Map<String, bool>.from(logsHoy);

    if (modoPrueba || !_esAndroid) return;
    if (!_initializedSafe()) {
      await inicializar();
    }

    try {
      await _plugin.cancelAll();
    } catch (_) {
      return;
    }

    final t = AppStrings.of(_codigoIdioma);
    for (final habito in _habitosActivos) {
      if (!habito.estadoActivo) continue;
      final parsed = ReminderScheduler.parsearHora(habito.horaRecordatorio);
      if (parsed == null) continue;

      final mensaje = t.horaDeTuHabito(habito.titulo);
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          t.notifCanalNombre,
          channelDescription: t.notifCanalDescripcion,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF00FF87),
          playSound: true,
          enableVibration: true,
          styleInformation: BigTextStyleInformation(
            mensaje,
            contentTitle:
                '${t.appTitle} • ${t.traducirCategoria(habito.categoria)}',
            summaryText: habito.horaRecordatorio ?? t.recordatorioDiario,
          ),
        ),
      );

      for (final dia in habito.diasSemana) {
        if (dia < 1 || dia > 7) continue;
        final id = ReminderScheduler.notificationId(habito.id, dia);
        final fechaTz = _proximaInstanciaZona(dia, parsed.hour, parsed.minute);

        try {
          await _plugin.zonedSchedule(
            id,
            t.appTitle,
            mensaje,
            fechaTz,
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
            payload: habito.id,
          );
        } catch (_) {
          // Si el dispositivo restringe alarmas exactas, programa con modo inexacto.
          try {
            await _plugin.zonedSchedule(
              id,
              t.appTitle,
              mensaje,
              fechaTz,
              details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
              payload: habito.id,
            );
          } catch (_) {}
        }
      }
    }
  }

  tz.TZDateTime _proximaInstanciaZona(int weekday, int hour, int minute) {
    final ahora = tz.TZDateTime.now(tz.local);
    var candidato = tz.TZDateTime(
      tz.local,
      ahora.year,
      ahora.month,
      ahora.day,
      hour,
      minute,
    );
    while (candidato.weekday != weekday || !candidato.isAfter(ahora)) {
      candidato = candidato.add(const Duration(days: 1));
    }
    return candidato;
  }

  /// Evalúa recordatorios pendientes para un instante dado (usado en Web y pruebas).
  void verificarRecordatoriosEn(DateTime ahora) {
    for (final habito in _habitosActivos) {
      final yaCompletado = _logsHoy[habito.id] == true;
      if (!ReminderScheduler.debeDispararAhora(
        habito: habito,
        ahora: ahora,
        yaCompletadoHoy: yaCompletado,
        disparados: _disparados,
      )) {
        continue;
      }

      _disparados.add(ReminderScheduler.claveDisparo(habito.id, ahora));

      if (kIsWeb && !modoPrueba) {
        final t = AppStrings.of(_codigoIdioma);
        showWebNotification(
          title: t.appTitle,
          body: t.horaDeTuHabito(habito.titulo),
        );
      }

      if (!_recordatoriosController.isClosed) {
        _recordatoriosController.add(
          HabitReminderEvent(
            habitId: habito.id,
            titulo: habito.titulo,
            categoria: habito.categoria,
            hora: habito.horaRecordatorio ?? '',
          ),
        );
      }
    }
  }

  Future<bool> mostrarNotificacionPrueba({
    required String titulo,
    required String cuerpo,
    String? tituloHabito,
    String? categoria,
    String hora = '',
  }) async {
    bool enviadoSistema = false;

    if (!modoPrueba && _esAndroid) {
      try {
        await inicializar();
        await solicitarPermisos();
        final t = AppStrings.of(_codigoIdioma);
        final androidDetails = AndroidNotificationDetails(
          _channelId,
          t.notifCanalNombre,
          channelDescription: t.notifCanalDescripcion,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF00FF87),
          playSound: true,
          enableVibration: true,
          styleInformation: BigTextStyleInformation(
            cuerpo,
            contentTitle: titulo,
            summaryText: hora.isNotEmpty ? hora : t.recordatorioDiario,
          ),
        );
        await _plugin.show(
          999999,
          titulo,
          cuerpo,
          NotificationDetails(android: androidDetails),
        );
        enviadoSistema = true;
      } catch (_) {}
    } else if (!modoPrueba && kIsWeb) {
      final permitido = await requestWebNotificationPermission();
      if (permitido) {
        enviadoSistema = showWebNotification(title: titulo, body: cuerpo);
      }
    }

    if (!_recordatoriosController.isClosed) {
      _recordatoriosController.add(
        HabitReminderEvent(
          habitId: 'test',
          titulo: tituloHabito ?? cuerpo,
          categoria: categoria ?? 'Recordatorio',
          hora: hora,
        ),
      );
    }

    return enviadoSistema;
  }

  Future<void> cancelarTodos() async {
    _habitosActivos = const [];
    _logsHoy = const {};
    _disparados.clear();
    if (modoPrueba || !_esAndroid || !_inicializado) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  bool _initializedSafe() => _inicializado;

  void dispose() {
    _webTimer?.cancel();
    _webTimer = null;
    if (!_recordatoriosController.isClosed) {
      _recordatoriosController.close();
    }
  }
}
