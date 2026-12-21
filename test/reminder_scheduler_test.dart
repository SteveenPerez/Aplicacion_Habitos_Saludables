import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/main.dart';
import 'package:habitos_saludable/models/custom_category_model.dart';
import 'package:habitos_saludable/models/habit_log_model.dart';
import 'package:habitos_saludable/models/habit_model.dart';
import 'package:habitos_saludable/providers/auth_provider.dart';
import 'package:habitos_saludable/providers/habit_provider.dart';
import 'package:habitos_saludable/providers/settings_provider.dart';
import 'package:habitos_saludable/services/habit_service.dart';
import 'package:habitos_saludable/services/notification_service.dart';
import 'package:habitos_saludable/services/reminder_scheduler.dart';
import 'package:habitos_saludable/services/streak_calculator.dart';
import 'package:material_ui/material_ui.dart';

class _SpyNotificationService extends NotificationService {
  _SpyNotificationService() : super(modoPrueba: true);

  int syncCalls = 0;
  int cancelCalls = 0;
  List<HabitModel> ultimaLista = const [];

  @override
  Future<void> sincronizarRecordatorios(
    List<HabitModel> habitos, {
    Map<String, bool> logsHoy = const {},
  }) async {
    syncCalls++;
    ultimaLista = List<HabitModel>.from(habitos);
    await super.sincronizarRecordatorios(habitos, logsHoy: logsHoy);
  }

  @override
  Future<void> cancelarTodos() async {
    cancelCalls++;
    await super.cancelarTodos();
  }
}

class _FakeHabitServiceSync implements HabitService {
  final StreamController<void> _ctrl = StreamController<void>.broadcast();
  final List<HabitModel> _habitos = [];
  int _seq = 0;

  @override
  String formatearFecha(DateTime fecha) => StreakCalculator.formatearFecha(fecha);

  @override
  Future<String> crearHabito(HabitModel habito) async {
    HabitService.validarHabito(habito);
    _seq++;
    final id = 'hab_$_seq';
    _habitos.add(
      HabitModel(
        id: id,
        userId: habito.userId,
        titulo: habito.titulo,
        descripcion: habito.descripcion,
        categoria: habito.categoria,
        diasSemana: habito.diasSemana,
        horaRecordatorio: habito.horaRecordatorio,
        fechaCreacion: habito.fechaCreacion,
      ),
    );
    _ctrl.add(null);
    return id;
  }

  @override
  Stream<List<HabitModel>> obtenerHabitosActivos(String userId) {
    List<HabitModel> snap() =>
        _habitos.where((h) => h.userId == userId && h.estadoActivo).toList();
    return Stream<List<HabitModel>>.multi((controller) {
      controller.add(snap());
      final sub = _ctrl.stream.listen((_) {
        if (!controller.isClosed) controller.add(snap());
      });
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Stream<List<HabitModel>> obtenerHabitosDeHoy(String userId) =>
      obtenerHabitosActivos(userId);

  @override
  Future<void> actualizarHabito(HabitModel habito) async {
    HabitService.validarHabito(habito);
    final idx = _habitos.indexWhere((h) => h.id == habito.id);
    if (idx != -1) _habitos[idx] = habito;
    _ctrl.add(null);
  }

  @override
  Future<void> archivarHabito(String habitId) async {
    final idx = _habitos.indexWhere((h) => h.id == habitId);
    if (idx != -1) {
      final h = _habitos[idx];
      _habitos[idx] = HabitModel(
        id: h.id,
        userId: h.userId,
        titulo: h.titulo,
        categoria: h.categoria,
        diasSemana: h.diasSemana,
        horaRecordatorio: h.horaRecordatorio,
        estadoActivo: false,
        fechaCreacion: h.fechaCreacion,
      );
    }
    _ctrl.add(null);
  }

  @override
  Future<void> eliminarHabito(
    String habitId, {
    required String userId,
  }) async {
    _habitos.removeWhere((h) => h.id == habitId && h.userId == userId);
    _ctrl.add(null);
  }

  @override
  Future<void> restaurarHabito(String habitId) async {
    final idx = _habitos.indexWhere((h) => h.id == habitId);
    if (idx != -1) {
      final h = _habitos[idx];
      _habitos[idx] = HabitModel(
        id: h.id,
        userId: h.userId,
        titulo: h.titulo,
        categoria: h.categoria,
        diasSemana: h.diasSemana,
        horaRecordatorio: h.horaRecordatorio,
        estadoActivo: true,
        fechaCreacion: h.fechaCreacion,
      );
    }
    _ctrl.add(null);
  }

  @override
  Stream<List<CustomCategoryModel>> obtenerCategoriasPersonalizadas(
    String userId,
  ) =>
      Stream.value(const []);

  @override
  Future<CustomCategoryModel> crearCategoriaPersonalizada({
    required String userId,
    required String nombre,
    required String iconoClave,
    required int colorIndex,
  }) async {
    return CustomCategoryModel(
      id: 'cat_1',
      userId: userId,
      nombre: nombre,
      iconoClave: iconoClave,
      colorIndex: colorIndex,
      fechaCreacion: DateTime.now(),
    );
  }

  @override
  Future<int> eliminarCategoriaPersonalizada({
    required String userId,
    required CustomCategoryModel categoria,
  }) async =>
      0;

  @override
  Stream<Map<String, bool>> obtenerLogsPorFecha(String userId, DateTime fecha) =>
      Stream.value(const {});

  @override
  Future<void> registrarCheckIn({
    required HabitModel habito,
    required DateTime fecha,
    required bool completado,
  }) async {}

  @override
  Future<List<HabitModel>> obtenerTodosLosHabitos(String userId) async =>
      List<HabitModel>.from(_habitos);

  @override
  Future<List<HabitLogModel>> obtenerLogsPorRango(
    String userId,
    DateTime desde,
    DateTime hasta,
  ) async =>
      const [];

  @override
  Future<void> sincronizarRachasVencidas(
    List<HabitModel> habitos, {
    DateTime? referenciaHoy,
  }) async {}
}

void main() {
  HabitModel crearHabito({
    String id = 'hab_1',
    String titulo = 'Tomar agua',
    List<int> diasSemana = const [1, 3, 5],
    String? hora = '08:30 AM',
    bool activo = true,
  }) {
    return HabitModel(
      id: id,
      userId: 'u1',
      titulo: titulo,
      categoria: 'Hidratación',
      diasSemana: diasSemana,
      horaRecordatorio: hora,
      estadoActivo: activo,
      fechaCreacion: DateTime(2026, 12, 16),
    );
  }

  group('ReminderScheduler.parsearHora', () {
    test('interpreta formato 12h AM/PM y 24h correctamente', () {
      expect(ReminderScheduler.parsearHora('08:00 AM'), (hour: 8, minute: 0));
      expect(ReminderScheduler.parsearHora('12:00 AM'), (hour: 0, minute: 0));
      expect(ReminderScheduler.parsearHora('12:30 PM'), (hour: 12, minute: 30));
      expect(ReminderScheduler.parsearHora('07:45 PM'), (hour: 19, minute: 45));
      expect(ReminderScheduler.parsearHora('21:15'), (hour: 21, minute: 15));
    });

    test('retorna null para horas invalidas o vacias', () {
      expect(ReminderScheduler.parsearHora(null), isNull);
      expect(ReminderScheduler.parsearHora(''), isNull);
      expect(ReminderScheduler.parsearHora('13:00 PM'), isNull);
      expect(ReminderScheduler.parsearHora('25:00'), isNull);
      expect(ReminderScheduler.parsearHora('08:99 AM'), isNull);
    });
  });

  group('ReminderScheduler.proximaOcurrencia', () {
    test('retorna mismo dia si aun no pasa la hora o siguiente dia programado', () {
      // Miercoles 16 Dic 2026 (weekday == 3)
      final refAntes = DateTime(2026, 12, 16, 7, 0);
      final proxHoy = ReminderScheduler.proximaOcurrencia(
        diasSemana: const [1, 3, 5],
        horaRecordatorio: '08:30 AM',
        referencia: refAntes,
      );
      expect(proxHoy, DateTime(2026, 12, 16, 8, 30));

      // Ya paso las 08:30 AM del miercoles -> salta al viernes 18 (weekday == 5)
      final refDespues = DateTime(2026, 12, 16, 9, 0);
      final proxViernes = ReminderScheduler.proximaOcurrencia(
        diasSemana: const [1, 3, 5],
        horaRecordatorio: '08:30 AM',
        referencia: refDespues,
      );
      expect(proxViernes, DateTime(2026, 12, 18, 8, 30));

      // Sabado 19 -> salta al lunes 21 (weekday == 1)
      final refSabado = DateTime(2026, 12, 19, 10, 0);
      final proxLunes = ReminderScheduler.proximaOcurrencia(
        diasSemana: const [1, 3, 5],
        horaRecordatorio: '08:30 AM',
        referencia: refSabado,
      );
      expect(proxLunes, DateTime(2026, 12, 21, 8, 30));
    });

    test('retorna null si no hay dias o no hay hora', () {
      expect(
        ReminderScheduler.proximaOcurrencia(
          diasSemana: const [],
          horaRecordatorio: '08:00 AM',
        ),
        isNull,
      );
      expect(
        ReminderScheduler.proximaOcurrencia(
          diasSemana: const [1, 2],
          horaRecordatorio: null,
        ),
        isNull,
      );
    });
  });

  group('ReminderScheduler.debeDispararAhora y notificationId', () {
    test('dispara solo cuando coincide dia/hora, esta activo y no completado ni repetido', () {
      final habito = crearHabito(diasSemana: const [3], hora: '04:15 PM');
      final miercolesHora = DateTime(2026, 12, 16, 16, 15);
      final disparados = <String>{};

      expect(
        ReminderScheduler.debeDispararAhora(
          habito: habito,
          ahora: miercolesHora,
          yaCompletadoHoy: false,
          disparados: disparados,
        ),
        isTrue,
      );

      // Si ya fue completado hoy no dispara
      expect(
        ReminderScheduler.debeDispararAhora(
          habito: habito,
          ahora: miercolesHora,
          yaCompletadoHoy: true,
          disparados: disparados,
        ),
        isFalse,
      );

      // Si ya disparo en este minuto no repite
      disparados.add(ReminderScheduler.claveDisparo(habito.id, miercolesHora));
      expect(
        ReminderScheduler.debeDispararAhora(
          habito: habito,
          ahora: miercolesHora,
          yaCompletadoHoy: false,
          disparados: disparados,
        ),
        isFalse,
      );

      // En dia no programado no dispara
      expect(
        ReminderScheduler.debeDispararAhora(
          habito: habito,
          ahora: DateTime(2026, 12, 17, 16, 15),
          yaCompletadoHoy: false,
          disparados: {},
        ),
        isFalse,
      );

      // Si esta archivado no dispara
      expect(
        ReminderScheduler.debeDispararAhora(
          habito: crearHabito(diasSemana: const [3], hora: '04:15 PM', activo: false),
          ahora: miercolesHora,
          yaCompletadoHoy: false,
          disparados: {},
        ),
        isFalse,
      );
    });

    test('notificationId genera enteros positivos unicos por habito y dia', () {
      final id1 = ReminderScheduler.notificationId('hab_a', 1);
      final id2 = ReminderScheduler.notificationId('hab_a', 2);
      final id3 = ReminderScheduler.notificationId('hab_b', 1);

      expect(id1, greaterThan(0));
      expect(id1, equals(ReminderScheduler.notificationId('hab_a', 1)));
      expect(id1, isNot(equals(id2)));
      expect(id1, isNot(equals(id3)));
    });
  });

  group('NotificationService e integracion con HabitProvider', () {
    test('verificarRecordatoriosEn emite evento exactamente una vez por minuto', () async {
      final service = NotificationService(modoPrueba: true);
      addTearDown(service.dispose);

      final eventos = <HabitReminderEvent>[];
      final sub = service.recordatoriosEnVivo.listen(eventos.add);
      addTearDown(sub.cancel);

      final habito = crearHabito(diasSemana: const [3], hora: '08:00 AM');
      await service.sincronizarRecordatorios([habito]);

      final momento = DateTime(2026, 12, 16, 8, 0);
      service.verificarRecordatoriosEn(momento);
      service.verificarRecordatoriosEn(momento); // segundo chequeo en el mismo minuto
      await Future<void>.delayed(Duration.zero);

      expect(eventos.length, 1);
      expect(eventos.first.titulo, 'Tomar agua');
    });

    test('HabitProvider sincroniza recordatorios al crear, actualizar, archivar y limpiar', () async {
      final spy = _SpyNotificationService();
      addTearDown(spy.dispose);
      final provider = HabitProvider(
        habitService: _FakeHabitServiceSync(),
        notificationService: spy,
      );
      addTearDown(provider.dispose);

      provider.vincularUsuario('u1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final syncInicial = spy.syncCalls;

      await provider.crearHabito(
        titulo: 'Tomar 2L de agua',
        categoria: 'Hidratación',
        diasSemana: const [1, 2, 3],
        horaRecordatorio: '09:00 AM',
      );
      expect(spy.syncCalls, greaterThan(syncInicial));

      final creado = provider.habitosActivos.first;
      await provider.actualizarHabito(
        HabitModel(
          id: creado.id,
          userId: creado.userId,
          titulo: 'Tomar 2.5L de agua',
          categoria: creado.categoria,
          diasSemana: creado.diasSemana,
          horaRecordatorio: '10:00 AM',
          fechaCreacion: creado.fechaCreacion,
        ),
      );
      expect(spy.ultimaLista.first.horaRecordatorio, '10:00 AM');

      await provider.archivarHabito(creado.id);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(spy.ultimaLista, isEmpty);

      provider.limpiarEstado();
      expect(spy.cancelCalls, 1);
    });

    testWidgets(
        'GlobalReminderToastHost muestra tarjeta rectangular inferior derecha con hora y permite cerrarla',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        HabitosSaludablesApp(
          authProvider: AuthProvider(escucharSesion: false),
          habitProvider: HabitProvider(),
          settingsProvider: SettingsProvider(cargarGuardado: false),
        ),
      );
      await tester.pumpAndSettle();

      await NotificationService.instance.mostrarNotificacionPrueba(
        titulo: 'Hábitos Saludables',
        cuerpo: '⏰ ¡Es hora de tu hábito: Tomar 2L de agua!',
        tituloHabito: 'Tomar 2L de agua',
        categoria: 'Hidratación',
        hora: '08:00 AM',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('RECORDATORIO'), findsOneWidget);
      expect(find.text('Tomar 2L de agua'), findsOneWidget);
      expect(find.text('08:00 AM'), findsOneWidget);
      expect(find.text('Hidratación'), findsOneWidget);

      // Cerrar manualmente con la X
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('RECORDATORIO'), findsNothing);

      // Disparar otra y verificar autocierre limpio tras 6s
      await NotificationService.instance.mostrarNotificacionPrueba(
        titulo: 'Hábitos Saludables',
        cuerpo: '⏰ ¡Es hora de tu hábito: Meditar!',
        tituloHabito: 'Meditar',
        categoria: 'Bienestar Mental',
        hora: '09:00 PM',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.text('Meditar'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Meditar'), findsNothing);
    });
  });
}
