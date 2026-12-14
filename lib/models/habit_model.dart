import 'package:cloud_firestore/cloud_firestore.dart';

class HabitModel {
  static const List<String> categoriasValidas = [
    'Hidratación',
    'Ejercicio',
    'Alimentación',
    'Sueño',
    'Bienestar Mental',
  ];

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