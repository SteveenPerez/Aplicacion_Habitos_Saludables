import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/l10n/app_strings.dart';
import 'package:habitos_saludable/models/custom_category_model.dart';
import 'package:habitos_saludable/models/habit_log_model.dart';
import 'package:habitos_saludable/models/habit_model.dart';
import 'package:habitos_saludable/providers/habit_provider.dart';
import 'package:habitos_saludable/services/habit_service.dart';
import 'package:habitos_saludable/services/notification_service.dart';
import 'package:habitos_saludable/services/streak_calculator.dart';
import 'package:habitos_saludable/services/streak_milestone.dart';
import 'package:habitos_saludable/widgets/animated_ui.dart';
import 'package:material_ui/material_ui.dart';

class _SpyHabitServiceSync implements HabitService {
  final StreamController<List<HabitModel>> _habitosCtrl =
      StreamController<List<HabitModel>>.broadcast();
  int syncCalls = 0;

  void emit(List<HabitModel> habitos) => _habitosCtrl.add(habitos);

  @override
  Future<void> sincronizarRachasVencidas(
    List<HabitModel> habitos, {
    DateTime? referenciaHoy,
  }) async {
    syncCalls++;
  }

  @override
  Stream<List<HabitModel>> obtenerHabitosActivos(String userId) =>
      _habitosCtrl.stream;

  @override
  Stream<Map<String, bool>> obtenerLogsPorFecha(
          String userId, DateTime fecha) =>
      const Stream<Map<String, bool>>.empty();

  @override
  Future<List<HabitModel>> obtenerTodosLosHabitos(String userId) async =>
      const [];

  @override
  Future<List<HabitLogModel>> obtenerLogsPorRango(
          String userId, DateTime desde, DateTime hasta) async =>
      const [];

  @override
  String formatearFecha(DateTime fecha) =>
      StreakCalculator.formatearFecha(fecha);

  @override
  Future<String> crearHabito(HabitModel habito) async => 'id';

  @override
  Future<void> actualizarHabito(HabitModel habito) async {}

  @override
  Future<void> archivarHabito(String habitId) async {}

  @override
  Future<void> eliminarHabito(
    String habitId, {
    required String userId,
  }) async {}

  @override
  Future<void> restaurarHabito(String habitId) async {}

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
  Stream<List<HabitModel>> obtenerHabitosDeHoy(String userId) =>
      _habitosCtrl.stream;

  @override
  Future<void> registrarCheckIn({
    required HabitModel habito,
    required DateTime fecha,
    required bool completado,
  }) async {}

  void dispose() => _habitosCtrl.close();
}

void main() {
  test('StreakMilestone.esHito detecta 10 y multiplos de 100 desde 100', () {
    for (final hito in [10, 100, 200, 300, 400, 500, 1000]) {
      expect(StreakMilestone.esHito(hito), isTrue, reason: 'racha=$hito');
    }
    for (final noHito in [0, 1, 9, 11, 50, 99, 101, 150]) {
      expect(StreakMilestone.esHito(noHito), isFalse, reason: 'racha=$noHito');
    }
  });

  test('StreakMilestone.estiloParaRacha cambia de color por tramo', () {
    final estilos = [
      StreakMilestone.estiloParaRacha(5),
      StreakMilestone.estiloParaRacha(10),
      StreakMilestone.estiloParaRacha(100),
      StreakMilestone.estiloParaRacha(200),
      StreakMilestone.estiloParaRacha(300),
      StreakMilestone.estiloParaRacha(400),
      StreakMilestone.estiloParaRacha(500),
    ];

    final coloresPrimarios = estilos.map((e) => e.primario).toSet();
    final niveles = estilos.map((e) => e.nivel).toList();

    expect(coloresPrimarios.length, estilos.length);
    expect(niveles, [1, 2, 3, 4, 5, 6, 7]);
  });

  testWidgets('StreakMilestoneOverlay celebra hitos 10 y 100 y cierra limpio',
      (tester) async {
    for (final racha in [10, 100]) {
      bool cerrado = false;
      final evento = StreakMilestoneEvent(
        habitId: 'h1',
        titulo: 'Tomar agua',
        racha: racha,
        estilo: StreakMilestone.estiloParaRacha(racha),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                StreakMilestoneOverlay(
                  key: ValueKey<int>(racha),
                  evento: evento,
                  t: AppStrings.of('es'),
                  onFinish: () => cerrado = true,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('¡Hito de racha!'), findsOneWidget);
      expect(find.text('$racha días seguidos'), findsOneWidget);
      expect(find.text('Tomar agua'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(cerrado, isTrue);
    }
  });

  test('Habito solo viernes pierde racha el sabado tras fallar viernes', () {
    final fechasCompletadas = {'2026-12-04', '2026-12-11'};

    // Jueves 17 (antes del viernes 18): sigue viva la racha de 2 viernes.
    final antes = StreakCalculator.calcular(
      diasSemana: const [5],
      fechasCompletadas: fechasCompletadas,
      referenciaHoy: DateTime(2026, 12, 17),
    );
    expect(antes.rachaActual, 2);
    expect(antes.mejorRacha, 2);

    // Sabado 19 (despues de fallar el viernes 18): racha actual baja a 0 y preserva mejor racha.
    final despues = StreakCalculator.calcular(
      diasSemana: const [5],
      fechasCompletadas: fechasCompletadas,
      referenciaHoy: DateTime(2026, 12, 19),
    );
    expect(despues.rachaActual, 0);
    expect(despues.mejorRacha, 2);
  });

  test('HabitProvider sincroniza rachas vencidas una vez por dia al cargar',
      () async {
    final fake = _SpyHabitServiceSync();
    final notif = NotificationService(modoPrueba: true);
    addTearDown(fake.dispose);
    addTearDown(notif.dispose);

    final provider = HabitProvider(
      habitService: fake,
      notificationService: notif,
    );
    addTearDown(provider.dispose);

    provider.vincularUsuario('u1');
    final h = HabitModel(
      id: 'h1',
      userId: 'u1',
      titulo: 'Correr',
      categoria: 'Ejercicio',
      diasSemana: const [5],
      rachaActual: 2,
      mejorRacha: 2,
      fechaCreacion: DateTime(2026, 12, 1),
    );

    fake.emit([h]);
    await Future<void>.delayed(Duration.zero);
    fake.emit([h]);
    await Future<void>.delayed(Duration.zero);

    expect(fake.syncCalls, 1);
  });
}
