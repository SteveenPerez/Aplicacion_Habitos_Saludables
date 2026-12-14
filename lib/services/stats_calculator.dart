import '../models/habit_log_model.dart';
import '../models/habit_model.dart';
import 'streak_calculator.dart';

/// Punto diario de adherencia para el tablero estadístico (RF-10, HU-18, HU-19).
class DailyAdherencePoint {
  final DateTime fecha;
  final String fechaIso;
  final String etiquetaDia;
  final int completados;
  final int programados;

  const DailyAdherencePoint({
    required this.fecha,
    required this.fechaIso,
    required this.etiquetaDia,
    required this.completados,
    required this.programados,
  });

  double get porcentaje =>
      programados == 0 ? 0.0 : (completados / programados) * 100;
}

/// Resultado agregado de cumplimiento para un periodo de 7 o 30 días.
class PeriodStatsResult {
  final int diasPeriodo;
  final int totalCompletados;
  final int totalProgramados;
  final int diasPerfectos;
  final double promedioCompletadosPorDia;
  final List<DailyAdherencePoint> puntosDiarios;

  const PeriodStatsResult({
    required this.diasPeriodo,
    required this.totalCompletados,
    required this.totalProgramados,
    required this.diasPerfectos,
    required this.promedioCompletadosPorDia,
    required this.puntosDiarios,
  });

  double get porcentajeGlobal =>
      totalProgramados == 0 ? 0.0 : (totalCompletados / totalProgramados) * 100;

  bool get tieneRegistros => totalCompletados > 0;
}

/// Calculadora pura de métricas de cumplimiento semanal y mensual (HU-18, HU-19).
class StatsCalculator {
  const StatsCalculator._();

  static const List<String> _letrasDia = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  static PeriodStatsResult calcularPeriodo({
    required int dias,
    required List<HabitModel> todosLosHabitos,
    required List<HabitLogModel> logsDelPeriodo,
    DateTime? referenciaHoy,
  }) {
    final ref = referenciaHoy ?? DateTime.now();
    final hoy = DateTime(ref.year, ref.month, ref.day);
    final inicio = DateTime(hoy.year, hoy.month, hoy.day - (dias - 1));

    final completadosKey = <String>{};
    final ultimoLogPorHabito = <String, DateTime>{};

    for (final log in logsDelPeriodo) {
      if (log.completado) {
        completadosKey.add('${log.habitId}|${log.fecha}');
      }
      final parsed = DateTime.tryParse(log.fecha);
      if (parsed != null) {
        final soloFecha = DateTime(parsed.year, parsed.month, parsed.day);
        final previo = ultimoLogPorHabito[log.habitId];
        if (previo == null || soloFecha.isAfter(previo)) {
          ultimoLogPorHabito[log.habitId] = soloFecha;
        }
      }
    }

    int totalCompletados = 0;
    int totalProgramados = 0;
    int diasPerfectos = 0;
    final puntos = <DailyAdherencePoint>[];

    DateTime cursor = inicio;
    while (!cursor.isAfter(hoy)) {
      final fechaIso = StreakCalculator.formatearFecha(cursor);
      int programadosDia = 0;
      int completadosDia = 0;

      for (final habito in todosLosHabitos) {
        final creacion = DateTime(
          habito.fechaCreacion.year,
          habito.fechaCreacion.month,
          habito.fechaCreacion.day,
        );
        final estaCompletado = completadosKey.contains('${habito.id}|$fechaIso');
        final esDiaProgramado = habito.diasSemana.contains(cursor.weekday);

        final bool cuentaComoProgramado;
        if (habito.estadoActivo) {
          cuentaComoProgramado =
              (esDiaProgramado && !cursor.isBefore(creacion)) || estaCompletado;
        } else {
          final ultimoLog = ultimoLogPorHabito[habito.id];
          cuentaComoProgramado = estaCompletado ||
              (esDiaProgramado &&
                  !cursor.isBefore(creacion) &&
                  ultimoLog != null &&
                  !cursor.isAfter(ultimoLog));
        }

        if (cuentaComoProgramado) {
          programadosDia++;
          if (estaCompletado) {
            completadosDia++;
          }
        }
      }

      totalCompletados += completadosDia;
      totalProgramados += programadosDia;
      if (programadosDia > 0 && completadosDia == programadosDia) {
        diasPerfectos++;
      }

      puntos.add(
        DailyAdherencePoint(
          fecha: cursor,
          fechaIso: fechaIso,
          etiquetaDia: _letrasDia[cursor.weekday - 1],
          completados: completadosDia,
          programados: programadosDia,
        ),
      );

      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }

    final promedio = dias == 0 ? 0.0 : totalCompletados / dias;

    return PeriodStatsResult(
      diasPeriodo: dias,
      totalCompletados: totalCompletados,
      totalProgramados: totalProgramados,
      diasPerfectos: diasPerfectos,
      promedioCompletadosPorDia: promedio,
      puntosDiarios: puntos,
    );
  }
}
