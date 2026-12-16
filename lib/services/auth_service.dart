import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  static final RegExp _presetRegex = RegExp(r'^preset:[a-z]+$');

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<String?> get authUidChanges =>
      _auth.authStateChanges().map((user) => user?.uid);
  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  static String normalizarNombre(String nombre) {
    return nombre.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Valida y normaliza fotoUrl: solo permite null, `preset:<nombre>` o `https://...` válido.
  static String? validarFotoUrl(String? fotoUrl) {
    if (fotoUrl == null) return null;
    final limpia = fotoUrl.trim();
    if (limpia.isEmpty) return null;
    if (limpia.length > 300) {
      throw Exception('La URL de la foto no puede superar los 300 caracteres.');
    }
    if (_presetRegex.hasMatch(limpia)) return limpia;

    final uri = Uri.tryParse(limpia);
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        !uri.hasAuthority ||
        uri.host.trim().isEmpty ||
        !uri.host.contains('.')) {
      throw Exception('La URL de la foto debe iniciar por https:// y ser válida.');
    }
    return limpia;
  }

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
    final nombreNormalizado = normalizarNombre(nombre);
    final emailLimpio = email.trim();

    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: emailLimpio,
        password: password,
      );

      final user = credencial.user!;
      final uid = user.uid;
      await user.updateDisplayName(nombreNormalizado);

      // Envia correo de verificacion sin bloquear la creacion del perfil.
      try {
        await user.sendEmailVerification();
      } catch (_) {}

      final nuevoUsuario = UserModel(
        uid: uid,
        nombre: nombreNormalizado,
        email: emailLimpio,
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
    final nombreLimpio = normalizarNombre(nombre);
    if (nombreLimpio.length < 3 || nombreLimpio.length > 60) {
      throw Exception('El nombre debe tener entre 3 y 60 caracteres.');
    }

    final emailLimpio = email.trim();
    final fotoLimpia = validarFotoUrl(fotoUrl);

    try {
      final user = _auth.currentUser;
      String emailParaGuardar = emailLimpio;
      if (user != null) {
        await user.updateDisplayName(nombreLimpio);
        if (fotoLimpia == null || fotoLimpia.startsWith('https://')) {
          await user.updatePhotoURL(fotoLimpia);
        }
        if (emailLimpio.isNotEmpty && user.email != emailLimpio) {
          // No silenciamos errores de seguridad (ej. requires-recent-login) para evitar desincronización.
          await user.verifyBeforeUpdateEmail(emailLimpio);
          emailParaGuardar = user.email ?? emailLimpio;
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
        email: emailParaGuardar,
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
      case 'requires-recent-login':
        return 'Por seguridad, vuelve a iniciar sesión antes de cambiar tu correo electrónico.';
      default:
        return 'Error de autenticacion ($code).';
    }
  }
}
