import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  static final RegExp _presetRegex = RegExp(r'^preset:[a-z]+$');
  static const int maxFotoDataUriLength = 70000;
  static const int maxFotoBytes = 52000;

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

  /// Verifica firma binaria (magic bytes) de imágenes JPEG, PNG o WEBP.
  static String? detectarMimeImagen(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 && // R
        bytes[1] == 0x49 && // I
        bytes[2] == 0x46 && // F
        bytes[3] == 0x46 && // F
        bytes[8] == 0x57 && // W
        bytes[9] == 0x45 && // E
        bytes[10] == 0x42 && // B
        bytes[11] == 0x50) {
      // P
      return 'image/webp';
    }
    return null;
  }

  /// Valida bytes reales de imagen, controla tamaño (~50 KB) y genera Data URI Base64.
  static String codificarImagenBase64(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw Exception('La imagen seleccionada está vacía.');
    }
    if (bytes.length > maxFotoBytes) {
      throw Exception(
        'La imagen es demasiado pesada. Elige una foto más ligera (máx. 50 KB tras compresión).',
      );
    }
    final mime = detectarMimeImagen(bytes);
    if (mime == null) {
      throw Exception('Solo se permiten imágenes válidas en formato JPG, PNG o WEBP.');
    }
    final uri = 'data:$mime;base64,${base64Encode(bytes)}';
    if (uri.length > maxFotoDataUriLength) {
      throw Exception('La imagen codificada supera el límite permitido.');
    }
    return uri;
  }

  /// Valida y normaliza fotoUrl: solo permite null, `preset:<nombre>` o Data URI de imagen Base64 válido.
  static String? validarFotoUrl(String? fotoUrl) {
    if (fotoUrl == null) return null;
    final limpia = fotoUrl.trim();
    if (limpia.isEmpty) return null;

    if (limpia.length <= 40 && _presetRegex.hasMatch(limpia)) {
      return limpia;
    }

    if (limpia.length > maxFotoDataUriLength) {
      throw Exception('La imagen seleccionada supera el tamaño máximo permitido.');
    }

    const prefijosPermitidos = [
      'data:image/jpeg;base64,',
      'data:image/jpg;base64,',
      'data:image/png;base64,',
      'data:image/webp;base64,',
    ];

    String? prefijoEncontrado;
    for (final p in prefijosPermitidos) {
      if (limpia.startsWith(p)) {
        prefijoEncontrado = p;
        break;
      }
    }

    if (prefijoEncontrado == null) {
      throw Exception(
        'Solo se permiten avatares predefinidos o imágenes subidas en JPG, PNG o WEBP.',
      );
    }

    final b64 = limpia.substring(prefijoEncontrado.length);
    if (b64.isEmpty) {
      throw Exception('La imagen codificada está vacía.');
    }

    late final Uint8List bytes;
    try {
      bytes = base64Decode(b64);
    } catch (_) {
      throw Exception('Los datos de la imagen no son válidos.');
    }

    if (bytes.isEmpty || bytes.length > maxFotoBytes) {
      throw Exception('El tamaño de la imagen excede el límite permitido.');
    }
    if (detectarMimeImagen(bytes) == null) {
      throw Exception('El archivo no corresponde a una imagen JPG, PNG o WEBP válida.');
    }

    return limpia;
  }

  /// Extrae bytes de una foto Base64 válida para mostrarla en UI sin excepciones.
  static Uint8List? decodificarImagenBase64(String? fotoUrl) {
    if (fotoUrl == null || !fotoUrl.startsWith('data:image/')) return null;
    final commaIdx = fotoUrl.indexOf(',');
    if (commaIdx <= 0 || commaIdx >= fotoUrl.length - 1) return null;
    try {
      final bytes = base64Decode(fotoUrl.substring(commaIdx + 1));
      if (bytes.isEmpty) return null;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> obtenerPerfilUsuario(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<void> configurarIdioma(String codigoIdioma) async {
    try {
      await _auth.setLanguageCode(codigoIdioma);
    } catch (_) {}
  }

  Future<UserModel> registrarUsuario({
    required String nombre,
    required String email,
    required String password,
    String? codigoIdioma,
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

      // Sincroniza el idioma del correo de verificación y envía sin bloquear el perfil.
      try {
        if (codigoIdioma != null) {
          await configurarIdioma(codigoIdioma);
        }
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

  Future<void> enviarRecuperacionPassword(
    String email, {
    String? codigoIdioma,
  }) async {
    try {
      if (codigoIdioma != null) {
        await configurarIdioma(codigoIdioma);
      }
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
    String? codigoIdioma,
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
        if (fotoLimpia == null) {
          await user.updatePhotoURL(null);
        }
        if (emailLimpio.isNotEmpty && user.email != emailLimpio) {
          if (codigoIdioma != null) {
            await configurarIdioma(codigoIdioma);
          }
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
        return 'Este correo ya está registrado.';
      case 'invalid-email':
        return 'El formato del correo electrónico no es válido.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'too-many-requests':
        return 'Demasiados intentos fallidos. Intenta más tarde.';
      case 'requires-recent-login':
        return 'Por seguridad, vuelve a iniciar sesión antes de cambiar tu correo electrónico.';
      default:
        return 'Error de autenticación ($code).';
    }
  }
}
