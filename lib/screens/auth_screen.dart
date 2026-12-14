import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

/// Pantalla de Inicio de Sesión, Registro y Recuperación de contraseña (HU-01, HU-03, HU-05).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _esRegistro = false;
  bool _ocultarPassword = true;

  @override
  void dispose() {
    _nombreController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _cambiarModo(bool registro) {
    if (_esRegistro == registro) return;
    context.read<AuthProvider>().limpiarError();
    _formKey.currentState?.reset();
    setState(() {
      _esRegistro = registro;
    });
  }

  Future<void> _enviarFormulario() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    if (_esRegistro) {
      await auth.registrar(
        nombre: _nombreController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } else {
      await auth.iniciarSesion(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  Future<void> _mostrarDialogoRecuperacion() async {
    final correoCtrl = TextEditingController(text: _emailController.text.trim());
    final dialogKey = GlobalKey<FormState>();
    final auth = context.read<AuthProvider>();

    final enviado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Recuperar contraseña'),
          content: Form(
            key: dialogKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Ingresa tu correo registrado para recibir el enlace de restablecimiento.',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: correoCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (value) {
                    final texto = value?.trim() ?? '';
                    if (texto.isEmpty) {
                      return 'Ingresa tu correo electrónico.';
                    }
                    if (!_emailRegex.hasMatch(texto)) {
                      return 'Ingresa un correo válido.';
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
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                if (!(dialogKey.currentState?.validate() ?? false)) return;
                final ok = await auth.recuperarPassword(correoCtrl.text.trim());
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(ok);
                }
              },
              child: const Text('Enviar correo'),
            ),
          ],
        );
      },
    );

    correoCtrl.dispose();

    if (enviado == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Si el correo existe, recibirás un enlace para restablecer tu contraseña.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: const BoxDecoration(
                        color: AppTheme.verdeSalvia,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.eco_outlined,
                        size: 34,
                        color: AppTheme.verdeBosque,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Hábitos Saludables',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textoOscuro,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Cultiva tu bienestar día a día',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textoSecundario,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.verdeSalvia,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModoPillButton(
                            etiqueta: 'Iniciar Sesión',
                            activo: !_esRegistro,
                            onTap: () => _cambiarModo(false),
                          ),
                        ),
                        Expanded(
                          child: _ModoPillButton(
                            etiqueta: 'Registrarse',
                            activo: _esRegistro,
                            onTap: () => _cambiarModo(true),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_esRegistro) ...[
                              TextFormField(
                                controller: _nombreController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre completo',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (value) {
                                  final texto = value?.trim() ?? '';
                                  if (texto.isEmpty) {
                                    return 'Ingresa tu nombre completo.';
                                  }
                                  if (texto.length < 2) {
                                    return 'El nombre debe tener al menos 2 caracteres.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Correo electrónico',
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                              validator: (value) {
                                final texto = value?.trim() ?? '';
                                if (texto.isEmpty) {
                                  return 'Ingresa tu correo electrónico.';
                                }
                                if (!_emailRegex.hasMatch(texto)) {
                                  return 'El formato del correo no es válido.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _ocultarPassword,
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _ocultarPassword = !_ocultarPassword;
                                    });
                                  },
                                  icon: Icon(
                                    _ocultarPassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                final texto = value ?? '';
                                if (texto.isEmpty) {
                                  return 'Ingresa tu contraseña.';
                                }
                                if (texto.length < 6) {
                                  return 'La contraseña debe tener al menos 6 caracteres.';
                                }
                                return null;
                              },
                            ),
                            if (!_esRegistro) ...[
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: auth.cargando
                                      ? null
                                      : _mostrarDialogoRecuperacion,
                                  child: const Text('¿Olvidaste tu contraseña?'),
                                ),
                              ),
                            ] else
                              const SizedBox(height: 16),
                            if (auth.error != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  auth.error!,
                                  style: const TextStyle(
                                    color: Color(0xFF991B1B),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            FilledButton(
                              onPressed: auth.cargando ? null : _enviarFormulario,
                              child: auth.cargando
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(_esRegistro ? 'Crear cuenta' : 'Iniciar Sesión'),
                            ),
                          ],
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
                        color: AppTheme.esmeralda,
                      ),
                      Text(
                        'Acceso seguro con Firebase Auth',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textoSecundario,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModoPillButton extends StatelessWidget {
  final String etiqueta;
  final bool activo;
  final VoidCallback onTap;

  const _ModoPillButton({
    required this.etiqueta,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: activo ? AppTheme.verdeBosque : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: activo ? Colors.white : AppTheme.textoSecundario,
            ),
          ),
        ),
      ),
    );
  }
}
