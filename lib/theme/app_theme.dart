import 'package:material_ui/material_ui.dart';

/// Paleta orgánica Material Design 3 (SRS Sección 3.3.1).
class AppTheme {
  const AppTheme._();

  static const Color arenaCalida = Color(0xFFF3EFE6);
  static const Color verdeSalvia = Color(0xFFE6ECE7);
  static const Color verdeBosque = Color(0xFF1B4332);
  static const Color esmeralda = Color(0xFF2E7D5B);
  static const Color ambar = Color(0xFFD97706);
  static const Color superficieClara = Color(0xFFFAF8F4);
  static const Color textoOscuro = Color(0xFF162920);
  static const Color textoSecundario = Color(0xFF5A6B62);
  static const Color bordeSuave = Color(0xFFDCD8CE);

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: verdeBosque,
      brightness: Brightness.light,
    );

    final colorScheme = baseScheme.copyWith(
      primary: verdeBosque,
      onPrimary: Colors.white,
      secondary: esmeralda,
      onSecondary: Colors.white,
      tertiary: ambar,
      surface: superficieClara,
      onSurface: textoOscuro,
      surfaceContainerHighest: verdeSalvia,
      outline: bordeSuave,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0D281E),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0D281E),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: superficieClara,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: bordeSuave),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hoverColor: verdeSalvia.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: bordeSuave),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: bordeSuave),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: esmeralda, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return verdeBosque.withValues(alpha: 0.45);
            }
            if (states.contains(WidgetState.hovered)) {
              return esmeralda;
            }
            return verdeBosque;
          }),
          foregroundColor: const WidgetStatePropertyAll<Color>(Colors.white),
          minimumSize: const WidgetStatePropertyAll<Size>(Size.fromHeight(50)),
          elevation: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.hovered) ? 3 : 0;
          }),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll<double>(6),
        radius: const Radius.circular(8),
        interactive: true,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return Colors.white.withValues(alpha: 0.78);
          }
          return Colors.white.withValues(alpha: 0.42);
        }),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0B2118),
        indicatorColor: const Color(0xFF1E5641),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : const Color(0xFFA7F3D0),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? Colors.white : const Color(0xFFA7F3D0),
          );
        }),
      ),
    );
  }

  /// Icono Material asociado a cada categoría oficial de RF-04.
  static IconData iconoCategoria(String categoria) {
    switch (categoria) {
      case 'Hidratación':
        return Icons.water_drop_outlined;
      case 'Ejercicio':
        return Icons.directions_run_rounded;
      case 'Alimentación':
        return Icons.restaurant_outlined;
      case 'Sueño':
        return Icons.bedtime_outlined;
      case 'Bienestar Mental':
        return Icons.self_improvement_outlined;
      default:
        return Icons.spa_outlined;
    }
  }
}
