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
  static const int iconosPorPagina = 28; // Cuadrícula 7x4 (3 páginas = 84 íconos)

  static const List<CategoryIconOption> catalogoIconos = [
    // Página 1 (28 íconos)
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
    CategoryIconOption(clave: 'shower', icon: Icons.shower_outlined),
    CategoryIconOption(clave: 'water', icon: Icons.water_drop_outlined),
    CategoryIconOption(clave: 'sleep', icon: Icons.bedtime_outlined),
    CategoryIconOption(
      clave: 'meditation',
      icon: Icons.self_improvement_outlined,
    ),

    // Página 2 (28 íconos)
    CategoryIconOption(clave: 'run', icon: Icons.directions_run_rounded),
    CategoryIconOption(clave: 'walk', icon: Icons.directions_walk_rounded),
    CategoryIconOption(clave: 'swim', icon: Icons.pool_rounded),
    CategoryIconOption(clave: 'soccer', icon: Icons.sports_soccer_rounded),
    CategoryIconOption(
      clave: 'basketball',
      icon: Icons.sports_basketball_rounded,
    ),
    CategoryIconOption(clave: 'tennis', icon: Icons.sports_tennis_rounded),
    CategoryIconOption(clave: 'hiking', icon: Icons.hiking_rounded),
    CategoryIconOption(clave: 'medical', icon: Icons.medical_services_outlined),
    CategoryIconOption(clave: 'eyes', icon: Icons.visibility_outlined),
    CategoryIconOption(clave: 'apple', icon: Icons.local_florist_outlined),
    CategoryIconOption(clave: 'school', icon: Icons.school_outlined),
    CategoryIconOption(clave: 'language', icon: Icons.translate_rounded),
    CategoryIconOption(clave: 'code', icon: Icons.code_rounded),
    CategoryIconOption(clave: 'science', icon: Icons.science_outlined),
    CategoryIconOption(clave: 'math', icon: Icons.calculate_outlined),
    CategoryIconOption(clave: 'write', icon: Icons.edit_note_rounded),
    CategoryIconOption(clave: 'calendar', icon: Icons.event_note_outlined),
    CategoryIconOption(clave: 'checklist', icon: Icons.checklist_rounded),
    CategoryIconOption(clave: 'target', icon: Icons.track_changes_rounded),
    CategoryIconOption(clave: 'rocket', icon: Icons.rocket_launch_outlined),
    CategoryIconOption(clave: 'bulb', icon: Icons.lightbulb_outlined),
    CategoryIconOption(clave: 'briefcase', icon: Icons.work_outline_rounded),
    CategoryIconOption(
      clave: 'wallet',
      icon: Icons.account_balance_wallet_outlined,
    ),
    CategoryIconOption(clave: 'chart', icon: Icons.trending_up_rounded),
    CategoryIconOption(clave: 'bank', icon: Icons.account_balance_outlined),
    CategoryIconOption(clave: 'alarm', icon: Icons.alarm_rounded),
    CategoryIconOption(clave: 'phone_off', icon: Icons.phonelink_off_rounded),
    CategoryIconOption(clave: 'mail', icon: Icons.mail_outline_rounded),

    // Página 3 (28 íconos)
    CategoryIconOption(clave: 'camera', icon: Icons.photo_camera_outlined),
    CategoryIconOption(clave: 'video', icon: Icons.videocam_outlined),
    CategoryIconOption(clave: 'podcast', icon: Icons.podcasts_rounded),
    CategoryIconOption(clave: 'headphones', icon: Icons.headphones_rounded),
    CategoryIconOption(clave: 'movie', icon: Icons.movie_outlined),
    CategoryIconOption(clave: 'gaming', icon: Icons.sports_esports_outlined),
    CategoryIconOption(clave: 'chess', icon: Icons.extension_outlined),
    CategoryIconOption(clave: 'brush', icon: Icons.brush_outlined),
    CategoryIconOption(clave: 'bed', icon: Icons.bed_outlined),
    CategoryIconOption(
      clave: 'laundry',
      icon: Icons.local_laundry_service_outlined,
    ),
    CategoryIconOption(clave: 'kitchen', icon: Icons.kitchen_outlined),
    CategoryIconOption(clave: 'trash', icon: Icons.recycling_outlined),
    CategoryIconOption(clave: 'tools', icon: Icons.build_outlined),
    CategoryIconOption(clave: 'car', icon: Icons.directions_car_outlined),
    CategoryIconOption(clave: 'bus', icon: Icons.directions_bus_outlined),
    CategoryIconOption(clave: 'beach', icon: Icons.beach_access_rounded),
    CategoryIconOption(clave: 'camping', icon: Icons.forest_outlined),
    CategoryIconOption(clave: 'weather', icon: Icons.cloud_outlined),
    CategoryIconOption(clave: 'gift', icon: Icons.card_giftcard_outlined),
    CategoryIconOption(
      clave: 'volunteer',
      icon: Icons.volunteer_activism_outlined,
    ),
    CategoryIconOption(clave: 'chat', icon: Icons.forum_outlined),
    CategoryIconOption(clave: 'baby', icon: Icons.child_care_rounded),
    CategoryIconOption(clave: 'church', icon: Icons.auto_stories_outlined),
    CategoryIconOption(
      clave: 'candle',
      icon: Icons.local_fire_department_outlined,
    ),
    CategoryIconOption(clave: 'diamond', icon: Icons.diamond_outlined),
    CategoryIconOption(clave: 'key', icon: Icons.vpn_key_outlined),
    CategoryIconOption(clave: 'compass', icon: Icons.explore_outlined),
    CategoryIconOption(clave: 'flag', icon: Icons.flag_outlined),
  ];

  /// Índice de página (0..2) en la que se encuentra un ícono según su clave.
  static int paginaDeIcono(String clave) {
    final idx = catalogoIconos.indexWhere((e) => e.clave == clave);
    if (idx < 0) return 0;
    return idx ~/ iconosPorPagina;
  }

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

  /// Palabras clave por ícono (orden = prioridad, más específico primero, sin tildes, es/en/pt/fr).
  static const Map<String, List<String>> _palabrasClave = {
    'pets': [
      'perro', 'perros', 'gato', 'gatos', 'mascota', 'cachorro', 'veterinar',
      'pasear al', 'dog', 'cat', 'pet', 'pets', 'puppy', 'vet', 'cao', 'chien',
      'animal',
    ],
    'baby': [
      'bebe', 'bebes', 'nino', 'ninos', 'crianza', 'lactancia', 'panal', 'baby',
      'toddler', 'newborn', 'bebe', 'crianca', 'enfant', 'nourrisson',
    ],
    'shower': [
      'ducha', 'bano', 'banar', 'banarse', 'agua fria', 'shower', 'bath',
      'banho', 'douche', 'bain',
    ],
    'dental': [
      'dental', 'diente', 'dientes', 'cepill', 'hilo dental', 'bucal', 'oral',
      'higiene', 'aseo', 'tooth', 'teeth', 'brush', 'floss', 'hygiene', 'dente',
      'escova', 'dent', 'brosse',
    ],
    'skincare': [
      'piel', 'skincare', 'skin', 'crema', 'facial', 'rostro', 'cara', 'belleza',
      'maquillaje', 'protector solar', 'beauty', 'pele', 'beleza', 'peau',
      'beaute', 'soin',
    ],
    'eyes': [
      'ojos', 'vista', 'ocular', 'gafas', 'lentes', 'parpad', 'eyes', 'vision',
      'olhos', 'yeux', 'vue',
    ],
    'medical': [
      'medico', 'doctor', 'cita medica', 'consulta', 'terapia', 'fisioterap',
      'chequeo', 'hospital', 'clinica', 'medical', 'doctor', 'checkup',
      'therapy', 'medecin', 'therapie',
    ],
    'pill': [
      'vitamin', 'medic', 'pastill', 'suplement', 'pill', 'pildora', 'remedio',
      'salud', 'health', 'saude', 'sante', 'comprim', 'farmac',
    ],
    'phone_off': [
      'sin celular', 'sin pantallas', 'desconectar', 'digital detox', 'no phone',
      'screen free', 'offline', 'sem telas', 'sans ecran', 'desintox',
    ],
    'sleep': [
      'dormir', 'sueno', 'siesta', 'descans', 'acostar', 'sleep', 'nap', 'rest',
      'sono', 'dormir', 'sommeil',
    ],
    'meditation': [
      'medit', 'yoga', 'respirac', 'mindful', 'calma', 'pilates', 'estir',
      'stretch', 'breathe', 'medite', 'respir',
    ],
    'water': [
      'agua', 'hidrat', 'vaso', 'litro', 'water', 'hydrate', 'eau', 'bebe agua',
    ],
    'soccer': [
      'futbol', 'soccer', 'football', 'futsal', 'pelota', 'balon', 'futebol',
      'foot',
    ],
    'basketball': ['basquet', 'baloncesto', 'basketball', 'basket', 'basquete'],
    'tennis': [
      'tenis', 'padel', 'tennis', 'ping pong', 'badminton', 'raqueta',
    ],
    'swim': ['nadar', 'natacion', 'piscina', 'alberca', 'swim', 'pool', 'natac'],
    'hiking': [
      'senderis', 'montana', 'trekking', 'hiking', 'trail', 'trilha',
      'randonnee', 'escalad',
    ],
    'run': [
      'correr', 'trotar', 'maraton', 'running', 'jog', 'sprint', 'corrida',
      'courir', 'course',
    ],
    'walk': [
      'caminar', 'paseo', 'pasos', 'walk', 'steps', 'caminhad', 'marcher',
    ],
    'bike': ['bici', 'cicl', 'pedal', 'bike', 'cycl', 'velo'],
    'fitness': [
      'gimnasio', 'gym', 'pesas', 'entren', 'muscul', 'fuerza', 'cardio',
      'deporte', 'ejercicio', 'workout', 'train', 'weight', 'academia',
      'treino', 'sport',
    ],
    'code': [
      'program', 'codigo', 'code', 'coding', 'dev', 'software', 'python',
      'flutter', 'dart', 'javascript', 'algoritm',
    ],
    'language': [
      'ingles', 'frances', 'portugues', 'aleman', 'italiano', 'idioma',
      'idiomas', 'duolingo', 'english', 'spanish', 'french', 'language',
      'langue', 'vocabular',
    ],
    'science': [
      'ciencia', 'quimica', 'fisica', 'biologia', 'laborator', 'science',
      'chemistry', 'physics', 'biology', 'chimie',
    ],
    'math': [
      'matematic', 'calculo', 'estadistic', 'algebra', 'contabil', 'math',
      'calculus', 'accounting', 'contab',
    ],
    'school': [
      'universidad', 'colegio', 'escuela', 'clase', 'clases', 'curso', 'sena',
      'examen', 'parcial', 'tesis', 'diplomad', 'school', 'college', 'class',
      'exam', 'faculdade', 'aula', 'ecole', 'cours',
    ],
    'write': [
      'escribir', 'diario', 'journal', 'notas', 'apuntes', 'redact', 'write',
      'writing', 'diary', 'notes', 'escrever', 'ecrire',
    ],
    'book': [
      'leer', 'libro', 'lectura', 'estudi', 'tarea', 'aprend', 'read', 'book',
      'study', 'learn', 'ler', 'livro', 'estud', 'lire', 'livre', 'etud',
      'apprend',
    ],
    'wallet': [
      'billetera', 'cartera', 'presupuesto', 'gasto', 'gastos', 'cuenta',
      'wallet', 'budget', 'expense', 'carte', 'despesa', 'depense',
    ],
    'chart': [
      'invers', 'bolsa', 'trading', 'accion', 'crecim', 'metric', 'ventas',
      'invest', 'stocks', 'growth', 'sales', 'croissance',
    ],
    'bank': [
      'banco', 'credito', 'deuda', 'impuesto', 'factura', 'bank', 'debt',
      'loan', 'tax', 'banque', 'dette',
    ],
    'finance': [
      'ahorr', 'finanz', 'dinero', 'plata', 'salario', 'ingreso', 'save',
      'saving', 'money', 'financ', 'poupa', 'dinheiro', 'argent', 'econom',
      'epargn',
    ],
    'briefcase': [
      'empleo', 'entrevista', 'reunion', 'negocio', 'empresa', 'emprend',
      'business', 'meeting', 'career', 'negoci', 'entreprise', 'reunion',
    ],
    'mail': [
      'correo', 'email', 'bandeja', 'responder', 'mensaje', 'inbox', 'reply',
      'mail', 'courriel',
    ],
    'work': [
      'trabaj', 'oficina', 'proyecto', 'computador', 'laptop', 'work', 'office',
      'job', 'trabalh', 'travail', 'bureau',
    ],
    'calendar': [
      'agenda', 'calendario', 'planificar', 'planear', 'evento', 'cita',
      'calendar', 'plan', 'planner', 'agenda', 'calendrier',
    ],
    'checklist': [
      'tarea', 'tareas', 'pendiente', 'lista', 'checklist', 'todo', 'to do',
      'organiz', 'rutina diaria', 'tasks', 'tache',
    ],
    'target': [
      'enfoque', 'concentr', 'foco', 'objetivo', 'precision', 'focus', 'target',
      'objecti', 'foco',
    ],
    'rocket': [
      'lanzar', 'empezar', 'arranc', 'avanz', 'productiv', 'rocket', 'launch',
      'boost', 'produtiv', 'productif',
    ],
    'bulb': [
      'idea', 'ideas', 'creativ', 'innov', 'brainstorm', 'inspir', 'idee',
    ],
    'alarm': [
      'alarma', 'despertador', 'madrugar', 'puntual', 'alarm', 'wake up',
      'early', 'acordar', 'reveil',
    ],
    'timer': [
      'tiempo', 'pomodoro', 'horario', 'reloj', 'temporiz', 'minuto', 'time',
      'clock', 'schedule', 'tempo', 'horaire', 'temps',
    ],
    'bed': [
      'cama', 'tender', 'tendida', 'sabana', 'dormitor', 'bed', 'make bed',
      'lit',
    ],
    'laundry': [
      'ropa', 'lavar', 'lavander', 'doblar', 'planchar', 'laundry', 'clothes',
      'fold', 'iron', 'rouparia', 'lessive', 'linge',
    ],
    'kitchen': [
      'cocina', 'nevera', 'platos', 'trastes', 'despensa', 'kitchen', 'dishes',
      'fridge', 'cozinha', 'cuisine', 'vaisselle',
    ],
    'trash': [
      'recicl', 'basura', 'compost', 'eco', 'ecolog', 'sostenib', 'recycle',
      'trash', 'zero waste', 'lixo', 'dechet',
    ],
    'tools': [
      'reparar', 'arreglar', 'herramient', 'mantenim', 'bricolaje', 'repair',
      'fix', 'tools', 'maintenance', 'ferramenta', 'outil', 'repar',
    ],
    'home': [
      'limpi', 'casa', 'hogar', 'ordenar', 'cuarto', 'habitacion', 'barrer',
      'clean', 'house', 'home', 'tidy', 'limpa', 'arrum', 'menage', 'maison',
      'ranger', 'nettoy',
    ],
    'car': [
      'carro', 'auto', 'coche', 'manejar', 'conduc', 'gasolina', 'car', 'drive',
      'voiture', 'carro',
    ],
    'bus': [
      'bus', 'autobus', 'transporte', 'metro', 'tren', 'train', 'subway',
      'onibus', 'transporte',
    ],
    'travel': [
      'viaj', 'vacacion', 'turismo', 'vuelo', 'aeropuerto', 'travel', 'trip',
      'flight', 'vacation', 'viag', 'voyage', 'vacances',
    ],
    'beach': [
      'playa', 'mar', 'costa', 'bronce', 'beach', 'sea', 'ocean', 'praia',
      'plage', 'mer',
    ],
    'camping': [
      'camping', 'acampar', 'bosque', 'selva', 'montan', 'camp', 'forest',
      'woods', 'floresta', 'foret',
    ],
    'shopping': [
      'compra', 'mercado', 'supermercado', 'tienda', 'shopping', 'groceries',
      'buy', 'store', 'courses', 'achat',
    ],
    'cooking': [
      'cocin', 'receta', 'almuerz', 'cena', 'comida', 'meal', 'cook', 'recipe',
      'cozinh', 'receita', 'recette',
    ],
    'apple': [
      'fruta', 'verdura', 'vegetal', 'ensalad', 'nutric', 'dieta', 'fruit',
      'veggie', 'salad', 'nutrition', 'legume',
    ],
    'coffee': [
      'cafe', 'infusion', 'desayun', 'matcha', 'coffee', 'tea', 'breakfast',
      'cha',
    ],
    'camera': [
      'foto', 'fotograf', 'camara', 'album', 'photo', 'camera', 'picture',
    ],
    'video': [
      'video', 'grabar', 'editar video', 'youtube', 'tiktok', 'vlog', 'film',
      'record',
    ],
    'podcast': ['podcast', 'radio', 'audio', 'programa audio', 'episod'],
    'headphones': [
      'audifon', 'auricular', 'escuchar', 'playlist', 'headphones', 'listen',
      'fones', 'ecouter',
    ],
    'movie': [
      'pelicul', 'cine', 'serie', 'netflix', 'documental', 'movie', 'cinema',
      'film', 'series',
    ],
    'gaming': [
      'juego', 'videojueg', 'jugar', 'gaming', 'game', 'console', 'chess',
      'jogos', 'jeu',
    ],
    'chess': [
      'ajedrez', 'rompecab', 'puzzle', 'crucigram', 'sudoku', 'mente', 'logic',
      'brain', 'xadrez', 'echecs',
    ],
    'music': [
      'music', 'musica', 'cantar', 'guitarra', 'piano', 'instrument', 'sing',
      'guitar', 'canto', 'musique', 'chant',
    ],
    'brush': [
      'pincel', 'acuarel', 'oleo', 'ilustr', 'caligraf', 'sketch', 'paint',
      'brush', 'pinceau',
    ],
    'art': [
      'arte', 'dibuj', 'pint', 'diseno', 'manualidad', 'art', 'draw', 'design',
      'craft', 'desenh', 'dessin', 'peint',
    ],
    'nature': [
      'planta', 'jardin', 'regar', 'naturaleza', 'arbol', 'parque', 'plant',
      'garden', 'nature', 'tree', 'park', 'jardim', 'natureza', 'arbre',
    ],
    'weather': [
      'clima', 'lluvia', 'nube', 'aire libre', 'weather', 'cloud', 'rain',
      'outdoors', 'nuage', 'pluie',
    ],
    'gift': [
      'regalo', 'sorpresa', 'cumple', 'celebr', 'detalle', 'gift', 'present',
      'birthday', 'presente', 'cadeau',
    ],
    'volunteer': [
      'voluntari', 'ayudar', 'donar', 'servicio', 'comunidad', 'volunteer',
      'help', 'donate', 'charity', 'ajudar', 'aider', 'benevol',
    ],
    'chat': [
      'llamar', 'hablar', 'charla', 'convers', 'social', 'mensaje', 'call',
      'chat', 'talk', 'falar', 'parler',
    ],
    'family': [
      'familia', 'hijo', 'hijos', 'padre', 'madre', 'mama', 'papa', 'abuel',
      'pareja', 'amigo', 'family', 'kids', 'parent', 'friend', 'famille',
      'ami', 'filhos', 'amig',
    ],
    'church': [
      'fe', 'orar', 'oracion', 'iglesia', 'biblia', 'espiritual', 'devocional',
      'pray', 'faith', 'bible', 'church', 'fe', 'oracao', 'priere', 'foi',
    ],
    'candle': [
      'racha', 'energia', 'pasion', 'motivac', 'intenc', 'vela', 'fire',
      'flame', 'passion', 'fogo', 'feu',
    ],
    'diamond': [
      'lujo', 'calidad', 'excelen', 'premium', 'valor', 'diamond', 'value',
      'diamant',
    ],
    'key': [
      'llave', 'habito clave', 'acceso', 'secreto', 'key', 'unlock', 'chave',
      'cle',
    ],
    'compass': [
      'explorar', 'aventura', 'rumbo', 'direccion', 'proposito', 'explore',
      'compass', 'adventure', 'bussola', 'boussole',
    ],
    'flag': [
      'bandera', 'hito', 'milestone', 'logro', 'etapa', 'checkpoint', 'flag',
      'drapeau', 'bandeira',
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
      'manana', 'despertar', 'rutina', 'sol', 'morning', 'wake', 'routine',
      'sunrise', 'manha', 'matin',
    ],
    'star': [
      'meta', 'metas', 'objetivo', 'reto', 'desafio', 'premio', 'goal',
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
