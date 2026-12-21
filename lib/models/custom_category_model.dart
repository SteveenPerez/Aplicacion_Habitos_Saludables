import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Opción vectorial disponible al crear una categoría personalizada.
class CategoryIconOption {
  final String clave;
  final IconData icon;

  const CategoryIconOption({
    required this.clave,
    required this.icon,
  });
}

/// Categoría personalizada creada por el usuario (`users/{uid}/custom_categories/{id}`).
class CustomCategoryModel {
  static const int maxCategoriasPorUsuario = 8;

  static const List<CategoryIconOption> catalogoIconos = [
    CategoryIconOption(clave: 'sparkle', icon: Icons.auto_awesome_outlined),
    CategoryIconOption(
      clave: 'dental',
      icon: Icons.sentiment_satisfied_alt_rounded,
    ),
    CategoryIconOption(clave: 'pill', icon: Icons.medication_outlined),
    CategoryIconOption(clave: 'book', icon: Icons.menu_book_rounded),
    CategoryIconOption(clave: 'work', icon: Icons.laptop_mac_rounded),
    CategoryIconOption(clave: 'finance', icon: Icons.savings_outlined),
    CategoryIconOption(clave: 'home', icon: Icons.cleaning_services_outlined),
    CategoryIconOption(clave: 'sun', icon: Icons.wb_sunny_outlined),
    CategoryIconOption(clave: 'bike', icon: Icons.pedal_bike_rounded),
    CategoryIconOption(clave: 'fitness', icon: Icons.fitness_center_rounded),
    CategoryIconOption(clave: 'music', icon: Icons.music_note_rounded),
    CategoryIconOption(clave: 'art', icon: Icons.palette_outlined),
    CategoryIconOption(clave: 'pets', icon: Icons.pets_rounded),
    CategoryIconOption(clave: 'family', icon: Icons.diversity_3_rounded),
    CategoryIconOption(
      clave: 'coffee',
      icon: Icons.emoji_food_beverage_outlined,
    ),
    CategoryIconOption(clave: 'nature', icon: Icons.park_outlined),
    CategoryIconOption(clave: 'timer', icon: Icons.timer_outlined),
    CategoryIconOption(clave: 'heart', icon: Icons.favorite_border_rounded),
    CategoryIconOption(clave: 'shield', icon: Icons.verified_user_outlined),
    CategoryIconOption(clave: 'star', icon: Icons.emoji_events_outlined),
  ];

  static const List<Color> coloresPrimarios = [
    Color(0xFF0891B2), // 0: Cian
    Color(0xFFDB2777), // 1: Fucsia
    Color(0xFF16A34A), // 2: Lima Esmeralda
    Color(0xFFD97706), // 3: Ámbar Dorado
    Color(0xFFE11D48), // 4: Coral
    Color(0xFF7C3AED), // 5: Violeta
    Color(0xFF2563EB), // 6: Azul Real
    Color(0xFF059669), // 7: Jade
  ];

  static const List<Color> coloresFondoClaro = [
    Color(0xFFCFFAFE),
    Color(0xFFFCE7F3),
    Color(0xFFDCFCE7),
    Color(0xFFFEF3C7),
    Color(0xFFFFE4E6),
    Color(0xFFEDE9FE),
    Color(0xFFDBEAFE),
    Color(0xFFD1FAE5),
  ];

  final String id;
  final String userId;
  final String nombre;
  final String iconoClave;
  final int colorIndex;
  final DateTime fechaCreacion;

  const CustomCategoryModel({
    required this.id,
    required this.userId,
    required this.nombre,
    required this.iconoClave,
    required this.colorIndex,
    required this.fechaCreacion,
  });

  static IconData iconoPorClave(String clave) {
    for (final opt in catalogoIconos) {
      if (opt.clave == clave) return opt.icon;
    }
    return Icons.label_outline_rounded;
  }

  static Color colorPorIndice(int index) {
    final safe = index.abs() % coloresPrimarios.length;
    return coloresPrimarios[safe];
  }

  static Color fondoPorIndice(int index) {
    final safe = index.abs() % coloresFondoClaro.length;
    return coloresFondoClaro[safe];
  }

  factory CustomCategoryModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return CustomCategoryModel(
      id: documentId,
      userId: (map['userId'] as String?) ?? '',
      nombre: (map['nombre'] as String?) ?? '',
      iconoClave: (map['iconoClave'] as String?) ?? 'sparkle',
      colorIndex: (map['colorIndex'] as num?)?.toInt() ?? 0,
      fechaCreacion:
          (map['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'nombre': nombre,
      'iconoClave': iconoClave,
      'colorIndex': colorIndex,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }
}
