import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/models/habit_log_model.dart';
import 'package:habitos_saludable/models/habit_model.dart';
import 'package:habitos_saludable/services/stats_calculator.dart';

void main() {
  group('StatsCalculator', () {
    test('HU-18: calcula adherencia semanal de 7 dias correctamente', () {
      final hoy = DateTime(2026, 12, 14);
      final habito = HabitModel(
        id: 'hab_1',
        userId: 'usr_1',
        titulo: 'Tomar agua',
        categoria: 'Hidratación',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime(2026, 12, 1),
      );

      final logs = [
        '2026-12-08',
        '2026-12-09',
        '2026-12-10',
        '2026-12-12',
        '2026-12-14',
      ]
          .map(
            (f) => HabitLogModel(
              id: 'hab_1_$f',
              habitId: 'hab_1',
              userId: 'usr_1',
              fecha: f,
              completado: true,
              timestampRegistro: hoy,
            ),
          )
          .toList();

      final stats = StatsCalculator.calcularPeriodo(
        dias: 7,
        todosLosHabitos: [habito],
        logsDelPeriodo: logs,
        referenciaHoy: hoy,
      );

      expect(stats.diasPeriodo, 7);
      expect(stats.puntosDiarios.length, 7);
      expect(stats.totalCompletados, 5);
      expect(stats.totalProgramados, 7);
      expect(stats.diasPerfectos, 5);
      expect(stats.porcentajeGlobal, closeTo(71.43, 0.1));
      expect(stats.tieneRegistros, isTrue);
    });

    test('HU-19 / CA-03: incluye historial de habito archivado en periodo de 30 dias', () {
      final hoy = DateTime(2026, 12, 14);
      final habitoArchivado = HabitModel(
        id: 'hab_arch',
        userId: 'usr_1',
        titulo: 'Caminar 20 min',
        categoria: 'Ejercicio',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        estadoActivo: false,
        fechaCreacion: DateTime(2026, 11, 15),
      );

      final logs = List.generate(10, (i) {
        final d = DateTime(2026, 12, 1 + i);
        final fechaStr =
            '2026-12-${d.day.toString().padLeft(2, '0')}';
        return HabitLogModel(
          id: 'hab_arch_$fechaStr',
          habitId: 'hab_arch',
          userId: 'usr_1',
          fecha: fechaStr,
          completado: true,
          timestampRegistro: d,
        );
      });

      final stats = StatsCalculator.calcularPeriodo(
        dias: 30,
        todosLosHabitos: [habitoArchivado],
        logsDelPeriodo: logs,
        referenciaHoy: hoy,
      );

      expect(stats.diasPeriodo, 30);
      expect(stats.totalCompletados, 10);
      expect(stats.totalProgramados, 26);
      expect(stats.porcentajeGlobal, closeTo(38.46, 0.1));
      expect(stats.tieneRegistros, isTrue);
    });

    test('CU-04 3a: retorna tieneRegistros false cuando no hay cumplimientos', () {
      final hoy = DateTime(2026, 12, 14);
      final habito = HabitModel(
        id: 'hab_1',
        userId: 'usr_1',
        titulo: 'Meditar',
        categoria: 'Bienestar Mental',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime(2026, 12, 1),
      );

      final stats = StatsCalculator.calcularPeriodo(
        dias: 7,
        todosLosHabitos: [habito],
        logsDelPeriodo: const [],
        referenciaHoy: hoy,
      );

      expect(stats.tieneRegistros, isFalse);
      expect(stats.totalCompletados, 0);
      expect(stats.porcentajeGlobal, 0.0);
    });

    test('cuenta solo dias programados segun diasSemana en el periodo', () {
      // Lunes 2026-12-14: ultimos 7 dias son Mar 8..Lun 14 -> incluye Mie 9 y Lun 14
      final hoy = DateTime(2026, 12, 14);
      final habito = HabitModel(
        id: 'hab_lw',
        userId: 'usr_1',
        titulo: 'Leer',
        categoria: 'Bienestar Mental',
        diasSemana: const [1, 3],
        fechaCreacion: DateTime(2026, 12, 1),
      );

      final stats = StatsCalculator.calcularPeriodo(
        dias: 7,
        todosLosHabitos: [habito],
        logsDelPeriodo: [
          HabitLogModel(
            id: 'hab_lw_2026-12-14',
            habitId: 'hab_lw',
            userId: 'usr_1',
            fecha: '2026-12-14',
            completado: true,
            timestampRegistro: hoy,
          ),
        ],
        referenciaHoy: hoy,
      );

      expect(stats.totalProgramados, 2);
      expect(stats.totalCompletados, 1);
      expect(stats.porcentajeGlobal, 50.0);
    });
  });
}
