import 'package:cloud_firestore/cloud_firestore.dart';

class HabitModel {
  static const String categoriaOtro = 'Otro';

  static const List<String> categoriasPrincipales = [
    'Hidratación',
    'Ejercicio',
    'Alimentación',
    'Sueño',
    'Bienestar Mental',
  ];

  static const List<String> categoriasValidas = [
    'Hidratación',
    'Ejercicio',
    'Alimentación',
    'Sueño',
    'Bienestar Mental',
    categoriaOtro,
  ];

  static final RegExp _categoriaCharsRegex = RegExp(
    r"^[a-zA-Z0-9áéíóúÁÉÍÓÚàèìòùÀÈÌÒÙâêîôûÂÊÎÔÛãõÃÕäëïöüÄËÏÖÜçÇñÑ&/\-\s]+$",
  );
  static final RegExp _letraRegex = RegExp(
    r"[a-zA-ZáéíóúÁÉÍÓÚàèìòùÀÈÌÒÙâêîôûÂÊÎÔÛãõÃÕäëïöüÄËÏÖÜçÇñÑ]",
  );

  /// Recorta espacios, conserva el nombre canónico en las predeterminadas y capitaliza las personalizadas.
  static String normalizarCategoria(String raw) {
    final limpia = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpia.isEmpty) return limpia;
    final lower = limpia.toLowerCase();
    for (final canonica in categoriasValidas) {
      if (canonica.toLowerCase() == lower) return canonica;
    }
    return limpia[0].toUpperCase() + limpia.substring(1);
  }

  /// Valida que la categoría sea segura (3–25 caracteres permitidos y al menos 2 letras).
  static bool esCategoriaValida(String raw) {
    final limpia = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (limpia.length < 3 || limpia.length > 25) return false;
    if (!_categoriaCharsRegex.hasMatch(limpia)) return false;
    return _letraRegex.allMatches(limpia).length >= 2;
  }

  final String id;
  final String userId;
  final String titulo;
  final String descripcion;
  final String categoria;
  final List<int> diasSemana; // 1 = Lunes ... 7 = Domingo
  final String? horaRecordatorio;
  final int rachaActual;
  final int mejorRacha;
  final bool estadoActivo;
  final DateTime fechaCreacion;

  HabitModel({
    required this.id,
    required this.userId,
    required this.titulo,
    this.descripcion = '',
    required this.categoria,
    required this.diasSemana,
    this.horaRecordatorio,
    this.rachaActual = 0,
    this.mejorRacha = 0,
    this.estadoActivo = true,
    required this.fechaCreacion,
  });

  factory HabitModel.fromMap(Map<String, dynamic> map, String documentId) {
    return HabitModel(
      id: documentId,
      userId: map['userId'] ?? '',
      titulo: map['titulo'] ?? '',
      descripcion: map['descripcion'] ?? '',
      categoria: map['categoria'] ?? categoriasValidas.first,
      diasSemana: List<int>.from(map['diasSemana'] ?? [1, 2, 3, 4, 5, 6, 7]),
      horaRecordatorio: map['horaRecordatorio'],
      rachaActual: map['rachaActual'] ?? 0,
      mejorRacha: map['mejorRacha'] ?? 0,
      estadoActivo: map['estadoActivo'] ?? true,
      fechaCreacion: (map['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'titulo': titulo,
      'descripcion': descripcion,
      'categoria': categoria,
      'diasSemana': diasSemana,
      'horaRecordatorio': horaRecordatorio,
      'rachaActual': rachaActual,
      'mejorRacha': mejorRacha,
      'estadoActivo': estadoActivo,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }
}