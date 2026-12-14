import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/services/streak_calculator.dart';

void main() {
  group('StreakCalculator', () {
    test('retorna ceros cuando no existen registros completados', () {
      final resultado = StreakCalculator.calcular(
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechasCompletadas: const {},
        referenciaHoy: DateTime(2026, 12, 14),
      );

      expect(resultado.rachaActual, 0);
      expect(resultado.mejorRacha, 0);
    });

    test('CA-04: incrementa rachaActual y mejorRacha en habito diario continuo', () {
      final resultado = StreakCalculator.calcular(
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechasCompletadas: const {
          '2026-12-11',
          '2026-12-12',
          '2026-12-13',
          '2026-12-14',
        },
        referenciaHoy: DateTime(2026, 12, 14),
      );

      expect(resultado.rachaActual, 4);
      expect(resultado.mejorRacha, 4);
    });

    test('HU-15 Escenario 1: mantiene racha respetando dias programados [1, 3]', () {
      // 2026-12-09 (Mie), 2026-12-14 (Lun), 2026-12-16 (Mie)
      final resultado = StreakCalculator.calcular(
        diasSemana: const [1, 3],
        fechasCompletadas: const {
          '2026-12-09',
          '2026-12-14',
          '2026-12-16',
        },
        referenciaHoy: DateTime(2026, 12, 16),
      );

      expect(resultado.rachaActual, 3);
      expect(resultado.mejorRacha, 3);
    });

    test('HU-15 Escenario 2: reinicia rachaActual a 1 tras interrupcion', () {
      final resultado = StreakCalculator.calcular(
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechasCompletadas: const {
          '2026-12-10',
          '2026-12-11',
          '2026-12-12',
          // 2026-12-13 omitido
          '2026-12-14',
        },
        referenciaHoy: DateTime(2026, 12, 14),
      );

      expect(resultado.rachaActual, 1);
      expect(resultado.mejorRacha, 3);
    });

    test('HU-16: preserva mejorRacha historica de 8 dias cuando rachaActual cae a 1', () {
      final resultado = StreakCalculator.calcular(
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechasCompletadas: const {
          '2026-12-01',
          '2026-12-02',
          '2026-12-03',
          '2026-12-04',
          '2026-12-05',
          '2026-12-06',
          '2026-12-07',
          '2026-12-08',
          // interrupcion del 09 al 13
          '2026-12-14',
        },
        referenciaHoy: DateTime(2026, 12, 14),
      );

      expect(resultado.rachaActual, 1);
      expect(resultado.mejorRacha, 8);
    });

    test('HU-14: desmarcar el dia actual revierte rachaActual al valor hasta ayer', () {
      final resultado = StreakCalculator.calcular(
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechasCompletadas: const {
          '2026-12-11',
          '2026-12-12',
          '2026-12-13',
          // 2026-12-14 desmarcado
        },
        referenciaHoy: DateTime(2026, 12, 14),
      );

      expect(resultado.rachaActual, 3);
      expect(resultado.mejorRacha, 3);
    });
  });
}
