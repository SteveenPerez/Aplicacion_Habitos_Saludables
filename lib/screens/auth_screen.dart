import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show TextInput;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';

/// Pantalla de Inicio de Sesión, Registro y Recuperación de contraseña (HU-01, HU-03, HU-05).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _nombreRegex =
      RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ'\-\s]+$");
  static final RegExp _tieneLetraRegex = RegExp(r'[A-Za-z]');
  static final RegExp _tieneNumeroRegex = RegExp(r'[0-9]');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _esRegistro = false;
  bool _ocultarPassword = true;
  bool _ocultarConfirmPassword = true;
  bool _aceptaTerminos = false;
  bool _mostrarErrorTerminos = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    TextInput.finishAutofillContext(shouldSave: false);
    _nombreController.clear();
    _emailController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _cambiarModo(bool registro) {
    if (_esRegistro == registro) return;
    context.read<AuthProvider>().limpiarError();
    TextInput.finishAutofillContext(shouldSave: false);
    _formKey.currentState?.reset();
    _nombreController.clear();
    _emailController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
    setState(() {
      _esRegistro = registro;
      _aceptaTerminos = false;
      _mostrarErrorTerminos = false;
      _autovalidateMode = AutovalidateMode.disabled;
    });
  }

  Future<void> _enviarFormulario() async {
    FocusScope.of(context).unfocus();
    TextInput.finishAutofillContext(shouldSave: false);
    setState(() {
      _autovalidateMode = AutovalidateMode.onUserInteraction;
      if (_esRegistro) {
        _mostrarErrorTerminos = !_aceptaTerminos;
      }
    });

    final formValido = _formKey.currentState?.validate() ?? false;
    if (!formValido) return;
    if (_esRegistro && !_aceptaTerminos) return;

    final auth = context.read<AuthProvider>();
    final codigoIdioma = context.read<SettingsProvider>().codigoIdioma;
    if (_esRegistro) {
      await auth.registrar(
        nombre: AuthService.normalizarNombre(_nombreController.text),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        codigoIdioma: codigoIdioma,
      );
    } else {
      await auth.iniciarSesion(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  Future<void> _mostrarDialogoTerminos(AppStrings t) async {
    final acepto = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.terminosYCondiciones),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. Uso de la aplicación\n'
                  'Hábitos Saludables es una herramienta personal de seguimiento diario. La información registrada tiene fines organizativos y de bienestar, y no sustituye asesoría médica o profesional.\n\n'
                  '2. Cuenta y seguridad\n'
                  'Eres responsable de mantener la confidencialidad de tu correo y contraseña (mínimo 6 caracteres). Tus credenciales se gestionan mediante Firebase Authentication.\n\n'
                  '3. Privacidad y datos\n'
                  'Tus hábitos y registros diarios se almacenan de forma privada en Cloud Firestore bajo reglas de aislamiento por propietario (firestore.rules). Al archivar un hábito se conserva tu historial estadístico.',
                  style: TextStyle(fontSize: 13.5, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cerrar),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.aceptar),
            ),
          ],
        );
      },
    );

    if (acepto == true && mounted) {
      setState(() {
        _aceptaTerminos = true;
        _mostrarErrorTerminos = false;
      });
    }
  }

  Future<void> _mostrarDialogoRecuperacion(AppStrings t) async {
    final correoCtrl = TextEditingController(text: _emailController.text.trim());
    final dialogKey = GlobalKey<FormState>();
    final auth = context.read<AuthProvider>();
    final codigoIdioma = context.read<SettingsProvider>().codigoIdioma;

    final enviado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        Future<void> enviarRecuperacion() async {
          if (!(dialogKey.currentState?.validate() ?? false)) return;
          final ok = await auth.recuperarPassword(
            correoCtrl.text.trim(),
            codigoIdioma: codigoIdioma,
          );
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop(ok);
          }
        }

        return AlertDialog(
          title: Text(t.recuperarContrasena),
          content: Form(
            key: dialogKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.recuperarDescripcion),
                const SizedBox(height: 12),
                TextFormField(
                  controller: correoCtrl,
                  keyboardType:
                      kIsWeb ? TextInputType.text : TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => enviarRecuperacion(),
                  autocorrect: false,
                  enableSuggestions: false,
                  enableIMEPersonalizedLearning: false,
                  autofillHints: null,
                  decoration: InputDecoration(
                    labelText: t.correoElectronico,
                    prefixIcon: const Icon(Icons.mail_outline),
                  ),
                  validator: (value) {
                    final texto = value?.trim() ?? '';
                    if (texto.isEmpty) {
                      return t.errEmailVacio;
                    }
                    if (!_emailRegex.hasMatch(texto)) {
                      return t.errEmailInvalido;
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancelar),
            ),
            FilledButton(
              onPressed: enviarRecuperacion,
              child: Text(t.enviarCorreo),
            ),
          ],
        );
      },
    );

    final correoDestino = correoCtrl.text.trim();
    correoCtrl.dispose();

    if (enviado == true && mounted) {
      GlobalReminderToastHost.mostrarAviso(
        badge: t.correoEnviadoBadge,
        titulo: t.correoEnviadoTitulo,
        mensaje: t.correoEnviadoMsg,
        detalle: correoDestino,
        icon: Icons.mark_email_read_rounded,
      );
    }
  }

  bool _hoverEmblema = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final t = context.watch<SettingsProvider>().textos;
    final esOscuro = AppTheme.esOscuro(context);

    return Scaffold(
      body: OrganicGlowBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0, constraints.maxHeight - 48),
                    minWidth: double.infinity,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FadeSlideIn(
                            child: Center(
                              child: MouseRegion(
                                onEnter: (_) =>
                                    setState(() => _hoverEmblema = true),
                                onExit: (_) =>
                                    setState(() => _hoverEmblema = false),
                                child: AnimatedScale(
                                  scale: _hoverEmblema ? 1.08 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: 74,
                                    height: 74,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppTheme.neonVerde
                                              .withValues(alpha: 0.22),
                                          AppTheme.neonLima
                                              .withValues(alpha: 0.14),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: AppTheme.neonVerde
                                            .withValues(alpha: 0.85),
                                        width: 1.8,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.neonVerde.withValues(
                                            alpha: _hoverEmblema ? 0.62 : 0.36,
                                          ),
                                          blurRadius: _hoverEmblema ? 30 : 18,
                                          spreadRadius: _hoverEmblema ? 3 : 0.5,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.eco_outlined,
                                      size: 36,
                                      color: AppTheme.neonVerde,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          FadeSlideIn(
                            delayMs: 50,
                            child: Column(
                              children: [
                                Text(
                                  t.appTitle,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  t.appSubtitle,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppTheme.neonVerde,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          FadeSlideIn(
                            delayMs: 100,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: AppTheme.neonVerde
                                      .withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: HoverPillButton(
                                      etiqueta: t.iniciarSesion,
                                      activo: !_esRegistro,
                                      onTap: () => _cambiarModo(false),
                                    ),
                                  ),
                                  Expanded(
                                    child: HoverPillButton(
                                      etiqueta: t.registrarse,
                                      activo: _esRegistro,
                                      onTap: () => _cambiarModo(true),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FadeSlideIn(
                            delayMs: 140,
                            child: HoverGlowCard(
                              padding: const EdgeInsets.all(20),
                              child: AnimatedSize(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: Form(
                                  key: _formKey,
                                  autovalidateMode: _autovalidateMode,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (_esRegistro) ...[
                                        TextFormField(
                                          key: const ValueKey<String>(
                                            'reg_nombre',
                                          ),
                                          controller: _nombreController,
                                          maxLength: 60,
                                          textInputAction: TextInputAction.next,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          enableSuggestions: false,
                                          enableIMEPersonalizedLearning: false,
                                          autofillHints: null,
                                          decoration: InputDecoration(
                                            labelText: t.nombreCompleto,
                                            counterText: '',
                                            prefixIcon:
                                                const Icon(Icons.person_outline),
                                          ),
                                          validator: (value) {
                                            final texto =
                                                AuthService.normalizarNombre(
                                              value ?? '',
                                            );
                                            if (texto.isEmpty) {
                                              return t.errNombreVacio;
                                            }
                                            if (texto.length < 3) {
                                              return t.errNombreCorto;
                                            }
                                            if (!_nombreRegex.hasMatch(texto)) {
                                              return t.errNombreCaracteres;
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 14),
                                      ],
                                      TextFormField(
                                        key: ValueKey<String>(
                                          _esRegistro
                                              ? 'reg_email'
                                              : 'login_email',
                                        ),
                                        controller: _emailController,
                                        keyboardType: kIsWeb
                                            ? TextInputType.text
                                            : TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autocorrect: false,
                                        enableSuggestions: false,
                                        enableIMEPersonalizedLearning: false,
                                        autofillHints: null,
                                        decoration: InputDecoration(
                                          labelText: t.correoElectronico,
                                          prefixIcon:
                                              const Icon(Icons.mail_outline),
                                        ),
                                        validator: (value) {
                                          final texto = value?.trim() ?? '';
                                          if (texto.isEmpty) {
                                            return t.errEmailVacio;
                                          }
                                          if (!_emailRegex.hasMatch(texto)) {
                                            return t.errEmailInvalido;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 14),
                                      TextFormField(
                                        key: ValueKey<String>(
                                          _esRegistro
                                              ? 'reg_password'
                                              : 'login_password',
                                        ),
                                        controller: _passwordController,
                                        obscureText: _ocultarPassword,
                                        textInputAction: _esRegistro
                                            ? TextInputAction.next
                                            : TextInputAction.done,
                                        onFieldSubmitted: (_) {
                                          if (!_esRegistro && !auth.cargando) {
                                            _enviarFormulario();
                                          }
                                        },
                                        autocorrect: false,
                                        enableSuggestions: false,
                                        enableIMEPersonalizedLearning: false,
                                        autofillHints: null,
                                        onChanged: _esRegistro
                                            ? (_) => setState(() {})
                                            : null,
                                        decoration: InputDecoration(
                                          labelText: t.contrasena,
                                          helperText: _esRegistro
                                              ? t.reglaContrasena
                                              : null,
                                          helperMaxLines: 2,
                                          prefixIcon:
                                              const Icon(Icons.lock_outline),
                                          suffixIcon: IconButton(
                                            onPressed: () {
                                              setState(() {
                                                _ocultarPassword =
                                                    !_ocultarPassword;
                                              });
                                            },
                                            icon: Icon(
                                              _ocultarPassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                      .visibility_off_outlined,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          final texto = value ?? '';
                                          if (texto.isEmpty) {
                                            return t.errPasswordVacio;
                                          }
                                          if (texto.contains(' ')) {
                                            return t.errPasswordEspacios;
                                          }
                                          if (texto.length < 6) {
                                            return t.errPasswordCorto;
                                          }
                                          if (_esRegistro &&
                                              (!_tieneLetraRegex
                                                      .hasMatch(texto) ||
                                                  !_tieneNumeroRegex
                                                      .hasMatch(texto))) {
                                            return t.errPasswordLetraNumero;
                                          }
                                          return null;
                                        },
                                      ),
                                      if (_esRegistro) ...[
                                        if (_passwordController
                                            .text.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          _PasswordStrengthIndicator(
                                            password: _passwordController.text,
                                            t: t,
                                          ),
                                        ],
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          key: const ValueKey<String>(
                                            'reg_confirm_password',
                                          ),
                                          controller: _confirmPasswordController,
                                          obscureText: _ocultarConfirmPassword,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) {
                                            if (!auth.cargando) {
                                              _enviarFormulario();
                                            }
                                          },
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          enableIMEPersonalizedLearning: false,
                                          autofillHints: null,
                                          decoration: InputDecoration(
                                            labelText: t.confirmarContrasena,
                                            prefixIcon: const Icon(
                                                Icons.lock_reset_outlined),
                                            suffixIcon: IconButton(
                                              onPressed: () {
                                                setState(() {
                                                  _ocultarConfirmPassword =
                                                      !_ocultarConfirmPassword;
                                                });
                                              },
                                              icon: Icon(
                                                _ocultarConfirmPassword
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                        .visibility_off_outlined,
                                              ),
                                            ),
                                          ),
                                          validator: (value) {
                                            final texto = value ?? '';
                                            if (texto.isEmpty) {
                                              return t.errConfirmarVacio;
                                            }
                                            if (texto !=
                                                _passwordController.text) {
                                              return t.errPasswordsNoCoinciden;
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Checkbox(
                                              value: _aceptaTerminos,
                                              activeColor: esOscuro
                                                  ? AppTheme.neonVerde
                                                  : AppTheme.verdeBosque,
                                              onChanged: (valor) {
                                                setState(() {
                                                  _aceptaTerminos =
                                                      valor ?? false;
                                                  if (_aceptaTerminos) {
                                                    _mostrarErrorTerminos =
                                                        false;
                                                  }
                                                });
                                              },
                                            ),
                                            Expanded(
                                              child: Wrap(
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  Text(
                                                    t.aceptoLos,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  InkWell(
                                                    onTap: () =>
                                                        _mostrarDialogoTerminos(
                                                            t),
                                                    child: Text(
                                                      t.terminosYCondiciones,
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: esOscuro
                                                            ? AppTheme.neonVerde
                                                            : AppTheme
                                                                .verdeBosque,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (_mostrarErrorTerminos) ...[
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 12, bottom: 8),
                                            child: Text(
                                              t.debesAceptarTerminos,
                                              style: const TextStyle(
                                                color: Color(0xFFEF4444),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ] else
                                          const SizedBox(height: 8),
                                      ] else ...[
                                        const SizedBox(height: 4),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed: auth.cargando
                                                ? null
                                                : () =>
                                                    _mostrarDialogoRecuperacion(
                                                        t),
                                            child: Text(t.olvidasteContrasena),
                                          ),
                                        ),
                                      ],
                                      if (auth.error != null) ...[
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFEE2E2),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            t.traducirErrorAuth(auth.error!),
                                            style: const TextStyle(
                                              color: Color(0xFF991B1B),
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                      GlowButtonWrapper(
                                        child: FilledButton(
                                          onPressed: auth.cargando
                                              ? null
                                              : _enviarFormulario,
                                          child: auth.cargando
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2.2,
                                                    color: Colors.white,
                                                  ),
                                                )
                                              : Text(
                                                  _esRegistro
                                                      ? t.crearCuenta
                                                      : t.iniciarSesion,
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 16,
                                color: Color(0xFF6EE7B7),
                              ),
                              Text(
                                t.accesoSeguroFirebase,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: const Color(0xFFD1FAE5),
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PasswordStrengthIndicator extends StatelessWidget {
  final String password;
  final AppStrings t;

  const _PasswordStrengthIndicator({
    required this.password,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    int puntos = 0;
    if (password.length >= 6) puntos++;
    if (password.length >= 10) puntos++;
    if (RegExp(r'[A-Za-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password)) {
      puntos++;
    }
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[^A-Za-z0-9\s]').hasMatch(password)) {
      puntos++;
    }

    final String etiqueta;
    final Color color;
    final double progreso;
    if (puntos <= 1) {
      etiqueta = t.seguridadDebil;
      color = const Color(0xFFEF4444);
      progreso = 0.33;
    } else if (puntos <= 2) {
      etiqueta = t.seguridadMedia;
      color = AppTheme.ambar;
      progreso = 0.66;
    } else {
      etiqueta = t.seguridadFuerte;
      color = AppTheme.neonMenta;
      progreso = 1.0;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progreso,
            minHeight: 5,
            backgroundColor: AppTheme.verdeSalvia,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          etiqueta,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
