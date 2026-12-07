import 'package:cloud_firestore/cloud_firestore.dart';

class HabitLogModel {
  final String id; // Formato deterministico: {habitId}_{YYYY-MM-DD}
  final String habitId;
  final String userId;
  final String fecha; // YYYY-MM-DD
  final bool completado;
  final DateTime fechaRegistro;

  HabitLogModel({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.fecha,
    required this.completado,
    required this.fechaRegistro,
  });

  factory HabitLogModel.fromMap(Map<String, dynamic> map, String documentId) {
    return HabitLogModel(
      id: documentId,
      habitId: map['habitId'] ?? '',
      userId: map['userId'] ?? '',
      fecha: map['fecha'] ?? '',
      completado: map['completado'] ?? false,
      fechaRegistro: (map['fechaRegistro'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'habitId': habitId,
      'userId': userId,
      'fecha': fecha,
      'completado': completado,
      'fechaRegistro': Timestamp.fromDate(fechaRegistro),
    };
  }
}