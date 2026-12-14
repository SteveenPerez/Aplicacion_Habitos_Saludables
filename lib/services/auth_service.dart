import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<String?> get authUidChanges =>
      _auth.authStateChanges().map((user) => user?.uid);
  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  Future<UserModel?> obtenerPerfilUsuario(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<UserModel> registrarUsuario({
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credencial.user!.uid;
      await credencial.user!.updateDisplayName(nombre.trim());

      final nuevoUsuario = UserModel(
        uid: uid,
        nombre: nombre.trim(),
        email: email.trim(),
        fechaCreacion: DateTime.now(),
      );

      await _db.collection('users').doc(uid).set(nuevoUsuario.toMap());
      return nuevoUsuario;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapearErrorAuth(e.code));
    }
  }

  Future<UserModel?> iniciarSesion({
    required String email,
    required String password,
  }) async {
    try {
      final credencial = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credencial.user!.uid;
      final doc = await _db.collection('users').doc(uid).get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapearErrorAuth(e.code));
    }
  }

  Future<void> enviarRecuperacionPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapearErrorAuth(e.code));
    }
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  Future<UserModel> actualizarPerfil({
    required String uid,
    required String nombre,
    required String email,
    String? fotoUrl,
  }) async {
    final nombreLimpio = nombre.trim();
    final emailLimpio = email.trim();
    final fotoLimpia =
        (fotoUrl == null || fotoUrl.trim().isEmpty) ? null : fotoUrl.trim();

    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(nombreLimpio);
        if (fotoLimpia == null ||
            fotoLimpia.startsWith('http://') ||
            fotoLimpia.startsWith('https://')) {
          await user.updatePhotoURL(fotoLimpia);
        }
        if (emailLimpio.isNotEmpty && user.email != emailLimpio) {
          try {
            await user.verifyBeforeUpdateEmail(emailLimpio);
          } on FirebaseAuthException {
            // Si Firebase exige reautenticación reciente, mantenemos sincronizado el perfil en Firestore.
          }
        }
      }

      DateTime fechaCreacion = DateTime.now();
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        fechaCreacion =
            (doc.data()!['fechaCreacion'] as Timestamp?)?.toDate() ??
                fechaCreacion;
      }

      final actualizado = UserModel(
        uid: uid,
        nombre: nombreLimpio,
        email: emailLimpio,
        fotoUrl: fotoLimpia,
        fechaCreacion: fechaCreacion,
      );

      await _db
          .collection('users')
          .doc(uid)
          .set(actualizado.toMap(), SetOptions(merge: true));
      return actualizado;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapearErrorAuth(e.code));
    }
  }

  String _mapearErrorAuth(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Este correo ya esta registrado.';
      case 'invalid-email':
        return 'El formato del correo electronico no es valido.';
      case 'weak-password':
        return 'La contrasena debe tener al menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contrasena incorrectos.';
      case 'too-many-requests':
        return 'Demasiados intentos fallidos. Intenta mas tarde.';
      default:
        return 'Error de autenticacion ($code).';
    }
  }
}