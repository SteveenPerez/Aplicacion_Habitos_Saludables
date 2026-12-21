import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../services/notification_service.dart';
import '../services/web_notification_bridge.dart';

/// Preferencias visuales e idioma persistidas localmente (modo oscuro e i18n).
class SettingsProvider extends ChangeNotifier {
  static const String _keyModoOscuro = 'app_modo_oscuro';
  static const String _keyIdioma = 'app_codigo_idioma';

  bool _modoOscuro;
  String _codigoIdioma;

  SettingsProvider({
    bool modoOscuroInicial = false,
    String idiomaInicial = 'es',
    bool cargarGuardado = true,
  })  : _modoOscuro = modoOscuroInicial,
        _codigoIdioma =
            AppStrings.idiomasSoportados.contains(idiomaInicial)
                ? idiomaInicial
                : 'es' {
    if (cargarGuardado) {
      _cargarPreferencias();
    }
  }

  bool get modoOscuro => _modoOscuro;
  String get codigoIdioma => _codigoIdioma;
  AppStrings get textos => AppStrings.of(_codigoIdioma);

  Future<void> _cargarPreferencias() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final oscuro = prefs.getBool(_keyModoOscuro);
      final idioma = prefs.getString(_keyIdioma);
      bool cambio = false;

      if (oscuro != null && oscuro != _modoOscuro) {
        _modoOscuro = oscuro;
        cambio = true;
      }
      if (idioma != null &&
          AppStrings.idiomasSoportados.contains(idioma) &&
          idioma != _codigoIdioma) {
        _codigoIdioma = idioma;
        setWebDocumentLang(idioma);
        NotificationService.instance.configurarIdioma(idioma);
        cambio = true;
      } else {
        setWebDocumentLang(_codigoIdioma);
        NotificationService.instance.configurarIdioma(_codigoIdioma);
      }
      if (cambio) {
        notifyListeners();
      }
    } catch (_) {
      // En entornos sin plugin (ej. pruebas unitarias) conservamos valores por defecto.
    }
  }

  Future<void> setModoOscuro(bool valor) async {
    if (_modoOscuro == valor) return;
    _modoOscuro = valor;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyModoOscuro, valor);
    } catch (_) {}
  }

  Future<void> setIdioma(String codigo) async {
    if (!AppStrings.idiomasSoportados.contains(codigo) ||
        _codigoIdioma == codigo) {
      return;
    }
    _codigoIdioma = codigo;
    setWebDocumentLang(codigo);
    NotificationService.instance.configurarIdioma(codigo);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyIdioma, codigo);
    } catch (_) {}
  }
}
