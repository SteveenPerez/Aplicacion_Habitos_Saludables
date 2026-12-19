import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/l10n/app_strings.dart';
import 'package:habitos_saludable/services/streak_milestone.dart';
import 'package:habitos_saludable/widgets/animated_ui.dart';
import 'package:material_ui/material_ui.dart';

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
}
