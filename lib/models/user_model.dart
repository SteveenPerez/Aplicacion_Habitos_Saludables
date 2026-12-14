import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String nombre;
  final String email;
  final String? fotoUrl;
  final DateTime fechaCreacion;

  UserModel({
    required this.uid,
    required this.nombre,
    required this.email,
    this.fotoUrl,
    required this.fechaCreacion,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      nombre: map['nombre'] ?? '',
      email: map['email'] ?? '',
      fotoUrl: map['fotoUrl'] as String?,
      fechaCreacion:
          (map['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nombre': nombre,
      'email': email,
      'fotoUrl': fotoUrl,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }
}
