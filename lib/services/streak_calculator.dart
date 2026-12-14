/// Resultado inmutable del calculo de rachas de un habito.
class StreakResult {
  final int rachaActual;
  final int mejorRacha;

  const StreakResult({
    required this.rachaActual,
    required this.mejorRacha,
  });
}

/// Motor puro de calculo de rachas consecutivas (RSK-02, HU-14, HU-15, HU-16).
class StreakCalculator {
  const StreakCalculator._();

  /// Formatea una fecha como `YYYY-MM-DD` sin depender de paquetes externos.
  static String formatearFecha(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '$anio-$mes-$dia';
  }

  /// Calcula [rachaActual] y [mejorRacha] considerando solo los dias en [diasSemana].
  static StreakResult calcular({
    required List<int> diasSemana,
    required Set<String> fechasCompletadas,
    DateTime? referenciaHoy,
  }) {
    if (diasSemana.isEmpty || fechasCompletadas.isEmpty) {
      return const StreakResult(rachaActual: 0, mejorRacha: 0);
    }

    final hoy = referenciaHoy ?? DateTime.now();
    final hoySoloFecha = DateTime(hoy.year, hoy.month, hoy.day);

    DateTime? fechaMasAntigua;
    for (final fStr in fechasCompletadas) {
      final parsed = DateTime.tryParse(fStr);
      if (parsed != null) {
        final soloFecha = DateTime(parsed.year, parsed.month, parsed.day);
        if (fechaMasAntigua == null || soloFecha.isBefore(fechaMasAntigua)) {
          fechaMasAntigua = soloFecha;
        }
      }
    }

    final maxDias = fechaMasAntigua != null
        ? (hoySoloFecha.difference(fechaMasAntigua).inDays + 1).clamp(365, 3650)
        : 365;

    int rachaActual = 0;
    DateTime cursor = hoySoloFecha;
    for (int i = 0; i < maxDias; i++) {
      if (diasSemana.contains(cursor.weekday)) {
        final str = formatearFecha(cursor);
        if (fechasCompletadas.contains(str)) {
          rachaActual++;
        } else if (cursor != hoySoloFecha) {
          break;
        }
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    int mejorRacha = rachaActual;
    if (fechaMasAntigua != null) {
      int rachaTemp = 0;
      DateTime iter = fechaMasAntigua;
      while (!iter.isAfter(hoySoloFecha)) {
        if (diasSemana.contains(iter.weekday)) {
          if (fechasCompletadas.contains(formatearFecha(iter))) {
            rachaTemp++;
            if (rachaTemp > mejorRacha) {
              mejorRacha = rachaTemp;
            }
          } else {
            rachaTemp = 0;
          }
        }
        iter = DateTime(iter.year, iter.month, iter.day + 1);
      }
    }

    return StreakResult(
      rachaActual: rachaActual,
      mejorRacha: mejorRacha,
    );
  }
}
