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
    CategoryIconOption(clave: 'travel', icon: Icons.flight_takeoff_rounded),
    CategoryIconOption(clave: 'shopping', icon: Icons.shopping_bag_outlined),
    CategoryIconOption(clave: 'cooking', icon: Icons.restaurant_menu_rounded),
    CategoryIconOption(clave: 'skincare', icon: Icons.spa_outlined),
  ];

  /// Normaliza un texto: minúsculas, sin tildes/diacríticos y solo alfanuméricos.
  static String normalizarTexto(String raw) {
    var s = raw.toLowerCase();
    const reemplazos = {
      'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a', 'ã': 'a',
      'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
      'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
      'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o', 'õ': 'o',
      'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
      'ñ': 'n', 'ç': 'c',
    };
    reemplazos.forEach((k, v) => s = s.replaceAll(k, v));
    s = s.replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
    return s.trim();
  }

  /// Palabras clave por ícono (orden de inserción = prioridad, sin tildes, es/en/pt/fr).
  static const Map<String, List<String>> _palabrasClave = {
    'pets': [
      'perro', 'perros', 'gato', 'gatos', 'mascota', 'cachorro', 'veterinar',
      'pasear al', 'dog', 'cat', 'pet', 'pets', 'puppy', 'vet', 'cao', 'chien',
      'animal',
    ],
    'dental': [
      'dental', 'diente', 'cepill', 'hilo dental', 'higiene', 'aseo', 'ducha',
      'tooth', 'teeth', 'brush', 'floss', 'hygiene', 'dente', 'escova', 'dent',
      'brosse',
    ],
    'skincare': [
      'piel', 'skincare', 'skin', 'crema', 'facial', 'cara', 'belleza',
      'maquillaje', 'protector solar', 'beauty', 'pele', 'beleza', 'peau',
      'beaute', 'soin',
    ],
    'pill': [
      'vitamin', 'medic', 'pastill', 'suplement', 'pill', 'pildora', 'remedio',
      'salud', 'health', 'saude', 'sante', 'comprim', 'farmac',
    ],
    'finance': [
      'ahorr', 'finanz', 'dinero', 'gasto', 'presupuesto', 'plata', 'inversion',
      'deuda', 'save', 'saving', 'money', 'budget', 'financ', 'invest', 'poupa',
      'dinheiro', 'argent', 'econom', 'epargn',
    ],
    'book': [
      'leer', 'libro', 'lectura', 'estudi', 'ingles', 'idioma', 'clase',
      'universidad', 'colegio', 'tarea', 'curso', 'aprend', 'read', 'book',
      'study', 'learn', 'english', 'language', 'ler', 'livro', 'estud', 'lire',
      'livre', 'etud', 'apprend', 'langue',
    ],
    'work': [
      'trabaj', 'oficina', 'proyecto', 'programa', 'codigo', 'computador',
      'laptop', 'work', 'office', 'code', 'job', 'trabalh', 'travail', 'bureau',
    ],
    'home': [
      'limpi', 'casa', 'hogar', 'ordenar', 'cuarto', 'habitacion', 'lavar',
      'barrer', 'clean', 'house', 'home', 'tidy', 'laundry', 'limpa', 'arrum',
      'menage', 'maison', 'ranger', 'nettoy',
    ],
    'travel': [
      'viaj', 'vacacion', 'turismo', 'vuelo', 'travel', 'trip', 'flight',
      'vacation', 'viag', 'voyage', 'vacances',
    ],
    'shopping': [
      'compra', 'mercado', 'supermercado', 'shopping', 'groceries', 'buy',
      'store', 'courses', 'achat',
    ],
    'cooking': [
      'cocin', 'receta', 'comida casera', 'cook', 'recipe', 'meal prep',
      'cozinh', 'receita', 'cuisin', 'recette',
    ],
    'bike': ['bici', 'cicl', 'pedal', 'bike', 'cycl', 'velo'],
    'fitness': [
      'gimnasio', 'gym', 'pesas', 'entren', 'muscul', 'fuerza', 'cardio',
      'deporte', 'workout', 'train', 'weight', 'academia', 'treino', 'sport',
    ],
    'music': [
      'music', 'musica', 'cantar', 'guitarra', 'piano', 'instrument', 'sing',
      'guitar', 'canto', 'musique', 'chant',
    ],
    'art': [
      'arte', 'dibuj', 'pint', 'diseno', 'manualidad', 'art', 'draw', 'paint',
      'design', 'craft', 'desenh', 'dessin', 'peint',
    ],
    'family': [
      'familia', 'hijo', 'hijos', 'padre', 'madre', 'mama', 'papa', 'abuel',
      'pareja', 'amigo', 'family', 'kids', 'parent', 'friend', 'famille',
      'enfant', 'ami', 'filhos', 'amig',
    ],
    'coffee': ['cafe', 'infusion', 'desayun', 'coffee', 'tea', 'breakfast', 'cha'],
    'nature': [
      'planta', 'jardin', 'regar', 'naturaleza', 'arbol', 'parque', 'plant',
      'garden', 'nature', 'tree', 'park', 'jardim', 'natureza', 'arbre',
    ],
    'timer': [
      'tiempo', 'pomodoro', 'puntual', 'horario', 'reloj', 'temporiz', 'minuto',
      'time', 'clock', 'schedule', 'tempo', 'horaire', 'temps',
    ],
    'heart': [
      'amor', 'gratitud', 'agradec', 'cuidado personal', 'autocuidado', 'love',
      'gratitude', 'self care', 'selfcare', 'gratid', 'amour',
    ],
    'shield': [
      'seguridad', 'proteger', 'privacidad', 'contrasena', 'safety', 'security',
      'protect', 'seguranca', 'securite',
    ],
    'sun': [
      'manana', 'madrugar', 'despertar', 'rutina', 'sol', 'morning', 'wake',
      'routine', 'sunrise', 'acordar', 'manha', 'matin', 'reveil',
    ],
    'star': [
      'meta', 'metas', 'objetivo', 'logro', 'reto', 'desafio', 'goal',
      'achieve', 'challenge', 'defi',
    ],
  };

  /// Sugiere la clave del ícono más afín según el texto ingresado, o `null` si no coincide.
  static String? sugerirIcono(String texto) {
    final norm = normalizarTexto(texto);
    if (norm.isEmpty) return null;
    final palabras = norm.split(' ');
    final conEspacios = ' $norm ';

    for (final entry in _palabrasClave.entries) {
      for (final kw in entry.value) {
        if (kw.contains(' ')) {
          if (conEspacios.contains(' $kw')) return entry.key;
        } else if (kw.length <= 3) {
          if (palabras.contains(kw)) return entry.key;
        } else {
          if (palabras.any((p) => p.startsWith(kw))) return entry.key;
        }
      }
    }
    return null;
  }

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
