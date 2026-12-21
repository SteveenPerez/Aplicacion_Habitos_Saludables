import 'package:material_ui/material_ui.dart';
import '../models/custom_category_model.dart';

/// Paleta orgánica + acentos neón y Modo Oscuro Material Design 3 (SRS Sección 3.3.1).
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

  // Tokens neón de alto impacto visual
  static const Color fondoObsidiana = Color(0xFF03110B);
  static const Color superficieGlass = Color(0xFF072116);
  static const Color neonVerde = Color(0xFF00FF87);
  static const Color neonLima = Color(0xFF39FF14);
  static const Color neonMenta = Color(0xFF00E676);

  // Tokens Modo Oscuro (Negro profundo + Verde Neón)
  static const Color negroCarbon = Color(0xFF070E0B);
  static const Color superficieOscura = Color(0xFF0D1712);
  static const Color superficieOscuraElevada = Color(0xFF13221B);
  static const Color textoClaro = Color(0xFFECFDF5);
  static const Color textoSecundarioOscuro = Color(0xFF94B8A8);
  static const Color bordeOscuroNeon = Color(0xFF1F4B36);

  static bool esOscuro(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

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
      fontFamily: 'Poppins',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: fondoObsidiana,
      appBarTheme: const AppBarTheme(
        backgroundColor: fondoObsidiana,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: superficieClara,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: bordeSuave),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: superficieClara,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: neonVerde.withValues(alpha: 0.35), width: 1.2),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textoOscuro,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          color: textoSecundario,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: superficieGlass,
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: neonVerde.withValues(alpha: 0.55)),
        ),
        elevation: 8,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: superficieClara,
        hourMinuteShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        dayPeriodShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        dialHandColor: neonMenta,
        dialBackgroundColor: verdeSalvia,
        hourMinuteColor: verdeSalvia,
        hourMinuteTextColor: verdeBosque,
        dayPeriodColor: verdeSalvia,
        dayPeriodTextColor: verdeBosque,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: neonVerde.withValues(alpha: 0.35)),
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
          borderSide: const BorderSide(color: neonMenta, width: 2.0),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return verdeBosque.withValues(alpha: 0.45);
            }
            if (states.contains(WidgetState.hovered)) {
              return const Color(0xFF00C853);
            }
            return verdeBosque;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) {
              return fondoObsidiana;
            }
            return Colors.white;
          }),
          minimumSize: const WidgetStatePropertyAll<Size>(Size.fromHeight(50)),
          elevation: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.hovered) ? 4 : 0;
          }),
          shadowColor: WidgetStatePropertyAll<Color>(
            neonVerde.withValues(alpha: 0.45),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(
              fontFamily: 'Poppins',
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
            return neonVerde.withValues(alpha: 0.85);
          }
          return neonVerde.withValues(alpha: 0.40);
        }),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: superficieGlass,
        indicatorColor: neonVerde.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? neonVerde : const Color(0xFFA7F3D0),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? neonVerde : const Color(0xFFA7F3D0),
          );
        }),
      ),
    );
  }

  /// Tema oscuro en negro carbón y verde neón de alto contraste.
  static ThemeData get darkTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: neonMenta,
      brightness: Brightness.dark,
    );

    final colorScheme = baseScheme.copyWith(
      primary: neonVerde,
      onPrimary: fondoObsidiana,
      secondary: neonMenta,
      onSecondary: fondoObsidiana,
      tertiary: const Color(0xFFFBBF24),
      surface: superficieOscura,
      onSurface: textoClaro,
      surfaceContainerHighest: superficieOscuraElevada,
      outline: bordeOscuroNeon,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Poppins',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF020806),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF020806),
        foregroundColor: textoClaro,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: textoClaro,
        ),
      ),
      cardTheme: CardThemeData(
        color: superficieOscura,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: neonVerde.withValues(alpha: 0.24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: superficieOscura,
        surfaceTintColor: Colors.transparent,
        elevation: 20,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: neonVerde.withValues(alpha: 0.45), width: 1.2),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textoClaro,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          color: textoSecundarioOscuro,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: negroCarbon,
        contentTextStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: textoClaro,
          fontWeight: FontWeight.w500,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: neonVerde.withValues(alpha: 0.65)),
        ),
        elevation: 10,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: superficieOscura,
        dialHandColor: neonVerde,
        dialBackgroundColor: negroCarbon,
        hourMinuteColor: superficieOscuraElevada,
        hourMinuteTextColor: neonVerde,
        dayPeriodColor: superficieOscuraElevada,
        dayPeriodTextColor: neonVerde,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: neonVerde.withValues(alpha: 0.45)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: negroCarbon,
        hoverColor: superficieOscuraElevada,
        labelStyle: const TextStyle(color: textoSecundarioOscuro),
        hintStyle: TextStyle(color: textoSecundarioOscuro.withValues(alpha: 0.7)),
        prefixIconColor: neonMenta,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: bordeOscuroNeon),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: bordeOscuroNeon),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: neonVerde, width: 2.0),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return neonMenta.withValues(alpha: 0.35);
            }
            if (states.contains(WidgetState.hovered)) {
              return neonVerde;
            }
            return neonMenta;
          }),
          foregroundColor: const WidgetStatePropertyAll<Color>(fondoObsidiana),
          minimumSize: const WidgetStatePropertyAll<Size>(Size.fromHeight(50)),
          elevation: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.hovered) ? 6 : 2;
          }),
          shadowColor: WidgetStatePropertyAll<Color>(
            neonVerde.withValues(alpha: 0.50),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: neonVerde,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: neonVerde,
          side: BorderSide(color: neonVerde.withValues(alpha: 0.45)),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll<double>(6),
        radius: const Radius.circular(8),
        interactive: true,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return neonVerde.withValues(alpha: 0.90);
          }
          return neonVerde.withValues(alpha: 0.45);
        }),
      ),
    );
  }

  // Registro reactivo en memoria de categorías personalizadas del usuario.
  static final Map<String, CustomCategoryModel> _categoriasCustom = {};

  static void sincronizarCategoriasPersonalizadas(
    List<CustomCategoryModel> lista,
  ) {
    _categoriasCustom
      ..clear()
      ..addEntries(lista.map((c) => MapEntry(c.nombre, c)));
  }

  static int _colorIndexDeterministico(String categoria) {
    int sum = 0;
    for (final unit in categoria.toLowerCase().codeUnits) {
      sum += unit;
    }
    return sum % CustomCategoryModel.coloresPrimarios.length;
  }

  /// Icono Material asociado a cada categoría oficial (RF-04), Otro o personalizada.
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
      case 'Otro':
        return Icons.auto_awesome_outlined;
      default:
        final custom = _categoriasCustom[categoria];
        if (custom != null) {
          return CustomCategoryModel.iconoPorClave(custom.iconoClave);
        }
        return Icons.label_outline_rounded;
    }
  }

  /// Color principal distintivo por categoría oficial, Otro o personalizada.
  static Color colorCategoria(String categoria) {
    switch (categoria) {
      case 'Hidratación':
        return const Color(0xFF0284C7);
      case 'Ejercicio':
        return const Color(0xFFEA580C);
      case 'Alimentación':
        return const Color(0xFF059669);
      case 'Sueño':
        return const Color(0xFF4F46E5);
      case 'Bienestar Mental':
        return const Color(0xFF9333EA);
      case 'Otro':
        return const Color(0xFF0D9488);
      default:
        final custom = _categoriasCustom[categoria];
        final idx = custom?.colorIndex ?? _colorIndexDeterministico(categoria);
        return CustomCategoryModel.colorPorIndice(idx);
    }
  }

  /// Color de fondo suave para badges e íconos por categoría oficial, Otro o personalizada.
  static Color fondoCategoria(String categoria) {
    switch (categoria) {
      case 'Hidratación':
        return const Color(0xFFE0F2FE);
      case 'Ejercicio':
        return const Color(0xFFFFEDD5);
      case 'Alimentación':
        return const Color(0xFFD1FAE5);
      case 'Sueño':
        return const Color(0xFFE0E7FF);
      case 'Bienestar Mental':
        return const Color(0xFFF3E8FF);
      case 'Otro':
        return const Color(0xFFCCFBF1);
      default:
        final custom = _categoriasCustom[categoria];
        final idx = custom?.colorIndex ?? _colorIndexDeterministico(categoria);
        return CustomCategoryModel.fondoPorIndice(idx);
    }
  }
}
