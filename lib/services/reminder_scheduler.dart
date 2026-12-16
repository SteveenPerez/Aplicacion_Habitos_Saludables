import '../models/habit_model.dart';

/// Lógica pura para programar y evaluar recordatorios de hábitos por día y hora.
class ReminderScheduler {
  const ReminderScheduler._();

  /// Convierte `"08:00 AM"`, `"07:30 PM"` o `"19:30"` en hora (0..23) y minuto (0..59).
  static ({int hour, int minute})? parsearHora(String? horaStr) {
    if (horaStr == null) return null;
    final limpia = horaStr.trim().toUpperCase();
    if (limpia.isEmpty || !limpia.contains(':')) return null;

    final esAm = limpia.endsWith('AM');
    final esPm = limpia.endsWith('PM');
    final soloHora = (esAm || esPm)
        ? limpia.substring(0, limpia.length - 2).trim()
        : limpia;

    final partes = soloHora.split(':');
    if (partes.length != 2) return null;

    final hRaw = int.tryParse(partes[0].trim());
    final mRaw = int.tryParse(partes[1].trim());
    if (hRaw == null || mRaw == null) return null;
    if (mRaw < 0 || mRaw > 59) return null;

    int hour = hRaw;
    if (esAm || esPm) {
      if (hour < 1 || hour > 12) return null;
      if (esAm && hour == 12) {
        hour = 0;
      } else if (esPm && hour < 12) {
        hour += 12;
      }
    } else {
      if (hour < 0 || hour > 23) return null;
    }

    return (hour: hour, minute: mRaw);
  }

  /// Genera un ID positivo determinístico de 31 bits por `(habitId, weekday)`.
  static int notificationId(String habitId, int weekday) {
    int hash = 2166136261;
    for (final unit in '$habitId#$weekday'.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7FFFFFFF;
    }
    return hash == 0 ? weekday : hash;
  }

  /// Calcula la próxima fecha/hora local en que debe dispararse el recordatorio.
  static DateTime? proximaOcurrencia({
    required List<int> diasSemana,
    required String? horaRecordatorio,
    DateTime? referencia,
  }) {
    final parsed = parsearHora(horaRecordatorio);
    if (parsed == null) return null;

    final diasValidos = diasSemana.where((d) => d >= 1 && d <= 7).toSet();
    if (diasValidos.isEmpty) return null;

    final ahora = referencia ?? DateTime.now();
    for (int offset = 0; offset <= 7; offset++) {
      final candidatoDia = DateTime(
        ahora.year,
        ahora.month,
        ahora.day + offset,
        parsed.hour,
        parsed.minute,
      );
      if (!diasValidos.contains(candidatoDia.weekday)) continue;
      if (candidatoDia.isAfter(ahora)) {
        return candidatoDia;
      }
    }
    return null;
  }

  /// Clave única por hábito y minuto (`{habitId}_{YYYY-MM-DD}_{HH}:{mm}`) para evitar duplicados.
  static String claveDisparo(String habitId, DateTime momento) {
    final y = momento.year.toString().padLeft(4, '0');
    final m = momento.month.toString().padLeft(2, '0');
    final d = momento.day.toString().padLeft(2, '0');
    final hh = momento.hour.toString().padLeft(2, '0');
    final mm = momento.minute.toString().padLeft(2, '0');
    return '${habitId}_$y-$m-${d}_$hh:$mm';
  }

  /// Determina si un hábito debe disparar su recordatorio en el minuto actual.
  static bool debeDispararAhora({
    required HabitModel habito,
    required DateTime ahora,
    required bool yaCompletadoHoy,
    required Set<String> disparados,
  }) {
    if (!habito.estadoActivo || yaCompletadoHoy) return false;
    if (!habito.diasSemana.contains(ahora.weekday)) return false;

    final parsed = parsearHora(habito.horaRecordatorio);
    if (parsed == null) return false;

    if (ahora.hour != parsed.hour || ahora.minute != parsed.minute) {
      return false;
    }

    final clave = claveDisparo(habito.id, ahora);
    return !disparados.contains(clave);
  }
}
