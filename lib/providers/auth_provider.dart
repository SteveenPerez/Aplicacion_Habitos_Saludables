import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Estado de autenticación y perfil del usuario (HU-01 a HU-06).
class AuthProvider extends ChangeNotifier {
  final AuthService? _injectedAuthService;
  late final AuthService _authService = _injectedAuthService ?? AuthService();

  StreamSubscription<String?>? _authSub;

  UserModel? _usuario;
  String? _uid;
  bool _inicializado = false;
  bool _cargando = false;
  String? _error;

  AuthProvider({
    AuthService? authService,
    bool escucharSesion = true,
  }) : _injectedAuthService = authService {
    if (escucharSesion) {
      _iniciarEscuchaSesion();
    } else {
      _inicializado = true;
    }
  }

  UserModel? get usuario => _usuario;
  String? get uid => _uid;
  bool get inicializado => _inicializado;
  bool get cargando => _cargando;
  String? get error => _error;
  bool get estaAutenticado => _uid != null;

  void _iniciarEscuchaSesion() {
    _authSub = _authService.authUidChanges.listen((nuevoUid) async {
      _uid = nuevoUid;
      if (nuevoUid == null) {
        _usuario = null;
        _inicializado = true;
        notifyListeners();
        return;
      }

      try {
        _usuario = await _authService.obtenerPerfilUsuario(nuevoUid);
      } catch (_) {
        // Conserva la sesión activa aunque no haya conexión en modo offline.
      }
      _inicializado = true;
      notifyListeners();
    });
  }

  Future<void> sincronizarIdioma(String codigoIdioma) =>
      _authService.configurarIdioma(codigoIdioma);

  Future<bool> registrar({
    required String nombre,
    required String email,
    required String password,
    String? codigoIdioma,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final nuevoUsuario = await _authService.registrarUsuario(
        nombre: nombre,
        email: email,
        password: password,
        codigoIdioma: codigoIdioma,
      );
      _usuario = nuevoUsuario;
      _uid = nuevoUsuario.uid;
      _inicializado = true;
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> iniciarSesion({
    required String email,
    required String password,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final perfil = await _authService.iniciarSesion(
        email: email,
        password: password,
      );
      _uid = _authService.currentUid ?? perfil?.uid;
      _usuario = perfil;
      _inicializado = true;
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> recuperarPassword(
    String email, {
    String? codigoIdioma,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.enviarRecuperacionPassword(
        email,
        codigoIdioma: codigoIdioma,
      );
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.cerrarSesion();
      _usuario = null;
      _uid = null;
    } catch (e) {
      _error = _limpiarError(e);
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> actualizarPerfil({
    required String nombre,
    required String email,
    String? fotoUrl,
    String? codigoIdioma,
  }) async {
    final currentUid = _uid;
    if (currentUid == null) return false;

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final actualizado = await _authService.actualizarPerfil(
        uid: currentUid,
        nombre: nombre,
        email: email,
        fotoUrl: fotoUrl,
        codigoIdioma: codigoIdioma,
      );
      _usuario = actualizado;
      return true;
    } catch (e) {
      _error = _limpiarError(e);
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void limpiarError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  String _limpiarError(Object e) {
    final texto = e.toString();
    return texto.startsWith('Exception: ') ? texto.substring(11) : texto;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
