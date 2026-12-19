import 'package:material_ui/material_ui.dart';

/// Paleta progresiva asignada a un nivel de racha (estilo hitos de TikTok).
class StreakTierStyle {
  final Color primario;
  final Color secundario;
  final Color fondoClaro;
  final Color textoClaro;
  final Color textoOscuro;
  final int nivel;

  const StreakTierStyle({
    required this.primario,
    required this.secundario,
    required this.fondoClaro,
    required this.textoClaro,
    required this.textoOscuro,
    required this.nivel,
  });
}

/// Evento emitido cuando un hábito alcanza un hito de racha (10, 100, 200, 300...).
class StreakMilestoneEvent {
  final String habitId;
  final String titulo;
  final int racha;
  final StreakTierStyle estilo;

  const StreakMilestoneEvent({
    required this.habitId,
    required this.titulo,
    required this.racha,
    required this.estilo,
  });
}

/// Define los hitos de celebración y los colores evolutivos según la racha.
class StreakMilestone {
  const StreakMilestone._();

  static const List<StreakTierStyle> _paletasCentena = [
    // 100 - 199: Magenta / Fucsia
    StreakTierStyle(
      primario: Color(0xFFEC4899),
      secundario: Color(0xFFD946EF),
      fondoClaro: Color(0xFFFCE7F3),
      textoClaro: Color(0xFF9D174D),
      textoOscuro: Color(0xFFF9A8D4),
      nivel: 3,
    ),
    // 200 - 299: Púrpura eléctrico
    StreakTierStyle(
      primario: Color(0xFF8B5CF6),
      secundario: Color(0xFF6366F1),
      fondoClaro: Color(0xFFEDE9FE),
      textoClaro: Color(0xFF5B21B6),
      textoOscuro: Color(0xFFC4B5FD),
      nivel: 4,
    ),
    // 300 - 399: Cian / Azul glacial
    StreakTierStyle(
      primario: Color(0xFF06B6D4),
      secundario: Color(0xFF3B82F6),
      fondoClaro: Color(0xFFCFFAFE),
      textoClaro: Color(0xFF155E75),
      textoOscuro: Color(0xFF67E8F9),
      nivel: 5,
    ),
    // 400 - 499: Esmeralda neón
    StreakTierStyle(
      primario: Color(0xFF00C853),
      secundario: Color(0xFF00FF87),
      fondoClaro: Color(0xFFD1FAE5),
      textoClaro: Color(0xFF065F46),
      textoOscuro: Color(0xFF6EE7B7),
      nivel: 6,
    ),
    // 500 - 599: Dorado legendario
    StreakTierStyle(
      primario: Color(0xFFEAB308),
      secundario: Color(0xFFF97316),
      fondoClaro: Color(0xFFFEF9C3),
      textoClaro: Color(0xFF854D0E),
      textoOscuro: Color(0xFFFDE047),
      nivel: 7,
    ),
  ];

  /// Verdadero en 10 y en cada centena (100, 200, 300, 400...).
  static bool esHito(int racha) =>
      racha == 10 || (racha >= 100 && racha % 100 == 0);

  /// Devuelve el color correspondiente al tramo actual de la racha.
  static StreakTierStyle estiloParaRacha(int racha) {
    if (racha <= 0) {
      return const StreakTierStyle(
        primario: Color(0xFFD97706),
        secundario: Color(0xFFF59E0B),
        fondoClaro: Color(0xFFFEF3C7),
        textoClaro: Color(0xFF92400E),
        textoOscuro: Color(0xFFFCD34D),
        nivel: 0,
      );
    }
    if (racha < 10) {
      return const StreakTierStyle(
        primario: Color(0xFFF59E0B),
        secundario: Color(0xFFFB923C),
        fondoClaro: Color(0xFFFEF3C7),
        textoClaro: Color(0xFF92400E),
        textoOscuro: Color(0xFFFCD34D),
        nivel: 1,
      );
    }
    if (racha < 100) {
      return const StreakTierStyle(
        primario: Color(0xFFFF4D4F),
        secundario: Color(0xFFFF7A45),
        fondoClaro: Color(0xFFFFE4E6),
        textoClaro: Color(0xFFBE123C),
        textoOscuro: Color(0xFFFDA4AF),
        nivel: 2,
      );
    }

    final indice = (racha - 100) ~/ 100;
    final base = _paletasCentena[indice % _paletasCentena.length];
    return StreakTierStyle(
      primario: base.primario,
      secundario: base.secundario,
      fondoClaro: base.fondoClaro,
      textoClaro: base.textoClaro,
      textoOscuro: base.textoOscuro,
      nivel: 3 + indice,
    );
  }
}
