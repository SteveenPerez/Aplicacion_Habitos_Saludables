import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';

class _AvatarPreset {
  final String clave;
  final String etiqueta;
  final IconData icon;
  final Color color;

  const _AvatarPreset({
    required this.clave,
    required this.etiqueta,
    required this.icon,
    required this.color,
  });
}

/// Pantalla de Perfil interactiva: edición, hábitos activos, animación de racha, privacidad, acerca de y términos (HU-06, HU-17).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _nombreRegex =
      RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ'\-\s]+$");

  static const List<_AvatarPreset> _presets = [
    _AvatarPreset(
      clave: 'preset:leaf',
      etiqueta: 'Hoja',
      icon: Icons.eco_outlined,
      color: AppTheme.verdeBosque,
    ),
    _AvatarPreset(
      clave: 'preset:water',
      etiqueta: 'Agua',
      icon: Icons.water_drop_outlined,
      color: Color(0xFF0284C7),
    ),
    _AvatarPreset(
      clave: 'preset:run',
      etiqueta: 'Energía',
      icon: Icons.directions_run_rounded,
      color: AppTheme.esmeralda,
    ),
    _AvatarPreset(
      clave: 'preset:moon',
      etiqueta: 'Sueño',
      icon: Icons.bedtime_outlined,
      color: Color(0xFF4F46E5),
    ),
    _AvatarPreset(
      clave: 'preset:sun',
      etiqueta: 'Sol',
      icon: Icons.wb_sunny_outlined,
      color: AppTheme.ambar,
    ),
    _AvatarPreset(
      clave: 'preset:heart',
      etiqueta: 'Bienestar',
      icon: Icons.favorite_outline,
      color: Color(0xFFDC2626),
    ),
  ];

  static String _obtenerIniciales(String nombre) {
    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return 'U';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
  }

  static _AvatarPreset? _buscarPreset(String? fotoUrl) {
    if (fotoUrl == null) return null;
    for (final p in _presets) {
      if (p.clave == fotoUrl) return p;
    }
    return null;
  }

  static Widget _construirAvatar({
    required String nombre,
    required String? fotoUrl,
    double radius = 34,
  }) {
    final iniciales = _obtenerIniciales(nombre);
    final preset = _buscarPreset(fotoUrl);
    if (preset != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: preset.color,
        child: Icon(
          preset.icon,
          size: radius * 0.95,
          color: Colors.white,
        ),
      );
    }

    if (fotoUrl != null && fotoUrl.startsWith('https://')) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppTheme.verdeBosque,
        child: ClipOval(
          child: Image.network(
            fotoUrl,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Center(
              child: Text(
                iniciales,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: radius * 0.70,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.verdeBosque,
      child: Text(
        iniciales,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.70,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _mostrarDialogoEditarPerfil(
    BuildContext context,
    AuthProvider auth,
  ) async {
    final guardado = await showDialog<bool>(
      context: context,
      builder: (_) => _EditarPerfilDialog(auth: auth),
    );

    if (guardado == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado correctamente.')),
      );
    }
  }

  Future<void> _confirmarCerrarSesion(
    BuildContext context,
    AuthProvider auth,
    HabitProvider habitProvider,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('¿Cerrar sesión?'),
          content: const Text(
            'Tendrás que volver a ingresar tu correo y contraseña para acceder a tus hábitos.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sí, salir'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      habitProvider.limpiarEstado();
      await auth.cerrarSesion();
    }
  }

  Future<void> _mostrarDialogoHabitosActivos(
    BuildContext context,
    List<HabitModel> habitos,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Hábitos activos (${habitos.length})'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: habitos.isEmpty
                  ? const Text(
                      'Aún no tienes hábitos activos. Crea uno desde la pestaña Inicio.',
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: habitos.map((h) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.arenaCalida,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.bordeSuave),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppTheme.verdeSalvia,
                                  child: Icon(
                                    AppTheme.iconoCategoria(h.categoria),
                                    size: 18,
                                    color: AppTheme.verdeBosque,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.titulo,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      Text(
                                        '${h.categoria} • Racha actual: ${h.rachaActual} d • Mejor: ${h.mejorRacha} d',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textoSecundario,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _mostrarAnimacionMejorRacha(
    BuildContext context,
    HabitProvider habitProvider,
  ) async {
    final mejor = habitProvider.mejorRachaGlobal;
    HabitModel? destacado;
    for (final h in habitProvider.habitosActivos) {
      if (destacado == null || h.mejorRacha > destacado.mejorRacha) {
        destacado = h;
      }
    }

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Mejor racha',
      barrierColor: Colors.black.withValues(alpha: 0.52),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) {
        return _BestStreakOverlay(
          mejorRacha: mejor,
          habitoDestacado: destacado,
        );
      },
    );
  }

  Future<void> _mostrarDialogoPrivacidad(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Privacidad y Almacenamiento Seguro'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• Autenticación segura (RNF-03):\n'
                  'Tus credenciales se gestionan exclusivamente con Firebase Authentication; nunca se guardan contraseñas en texto plano.\n\n'
                  '• Aislamiento por propietario (RNF-02 / firestore.rules):\n'
                  'Cada lectura o escritura en users, habits y habit_logs valida que tu UID autenticado coincida con el propietario del documento.\n\n'
                  '• Modo offline y sincronización (RNF-05):\n'
                  'Cloud Firestore mantiene una caché local cifrada por el dispositivo para registrar check-ins sin conexión y sincronizar al reconectar.\n\n'
                  '• Comunicación cifrada:\n'
                  'Todo el tráfico viaja sobre canales HTTPS / TLS 1.2+.',
                  style: TextStyle(fontSize: 13.5, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _mostrarDialogoAcercaDe(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Acerca de la aplicación'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aplicación de Hábitos Saludables — v1.0 MVP\n\n'
                  '• Proyecto asignado: #23 (Nivel Avanzado)\n'
                  '• Programa: Tecnólogo en Análisis y Desarrollo de Software (ADSO) — SENA\n'
                  '• Ficha: 3407799\n'
                  '• Autor: Steveen Pérez Polania\n'
                  '• Stack tecnológico: Flutter (Dart), Material Design 3, Provider, fl_chart, Firebase Authentication y Cloud Firestore.',
                  style: TextStyle(fontSize: 13.5, height: 1.45),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _mostrarDialogoTerminos(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Términos y Condiciones'),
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
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final nombre = auth.usuario?.nombre.trim().isNotEmpty == true
        ? auth.usuario!.nombre.trim()
        : 'Usuario';
    final email = auth.usuario?.email ?? '';
    final fotoUrl = auth.usuario?.fotoUrl;

    final anchoPantalla = MediaQuery.sizeOf(context).width;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: anchoPantalla >= 900 ? 860 : 720,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn(
                  child: Text(
                    'Perfil',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delayMs: 50,
                  child: HoverGlowCard(
                    padding: const EdgeInsets.all(20),
                    onTap: () => _mostrarDialogoEditarPerfil(context, auth),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.superficieClara,
                        AppTheme.verdeSalvia.withValues(alpha: 0.45),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.neonVerde,
                                AppTheme.neonLima,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppTheme.neonVerde.withValues(alpha: 0.36),
                                blurRadius: 18,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: _construirAvatar(
                            nombre: nombre,
                            fotoUrl: fotoUrl,
                            radius: 34,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          nombre,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            email,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppTheme.textoSecundario),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppTheme.verdeSalvia,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Miembro Activo • Ritmo consciente',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.verdeBosque,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppTheme.bordeSuave),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 13,
                                    color: AppTheme.verdeBosque,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Editar perfil',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.verdeBosque,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delayMs: 90,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final textoGrande =
                          MediaQuery.textScalerOf(context).scale(14) > 17;
                      final usarWrap =
                          constraints.maxWidth < 340 || textoGrande;
                      final cartas = [
                        _MetricMiniCard(
                          icon: Icons.spa_outlined,
                          valor: '${habitProvider.habitosActivos.length}',
                          etiqueta: 'Hábitos activos',
                          onTap: () => _mostrarDialogoHabitosActivos(
                            context,
                            habitProvider.habitosActivos,
                          ),
                        ),
                        _MetricMiniCard(
                          icon: Icons.local_fire_department_outlined,
                          iconColor: AppTheme.ambar,
                          glowColor: AppTheme.ambar,
                          valor: '${habitProvider.mejorRachaGlobal} d',
                          etiqueta: 'Mejor racha',
                          onTap: () => _mostrarAnimacionMejorRacha(
                            context,
                            habitProvider,
                          ),
                        ),
                        const _MetricMiniCard(
                          icon: Icons.cloud_done_outlined,
                          iconColor: AppTheme.esmeralda,
                          valor: 'Offline',
                          etiqueta: 'Firestore activo',
                        ),
                      ];

                      if (usarWrap) {
                        final anchoItem = constraints.maxWidth >= 260
                            ? (constraints.maxWidth - 8) / 2
                            : constraints.maxWidth;
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: cartas
                              .map(
                                (c) => SizedBox(width: anchoItem, child: c),
                              )
                              .toList(),
                        );
                      }

                      return Row(
                        children: [
                          Expanded(child: cartas[0]),
                          const SizedBox(width: 8),
                          Expanded(child: cartas[1]),
                          const SizedBox(width: 8),
                          Expanded(child: cartas[2]),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delayMs: 130,
                  child: HoverGlowCard(
                    onTap: () => _mostrarDialogoPrivacidad(context),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: AppTheme.verdeBosque,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Privacidad y Almacenamiento Seguro',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tus hábitos y check-ins diarios se almacenan en Cloud Firestore con persistencia offline nativa y están protegidos mediante Firebase Authentication y reglas firestore.rules.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppTheme.textoSecundario),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right,
                          color: AppTheme.textoSecundario,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 160,
                  child: HoverGlowCard(
                    onTap: () => _mostrarDialogoAcercaDe(context),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppTheme.esmeralda,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Acerca de la aplicación (v1.0 MVP)',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Proyecto #23 — Aplicación de Hábitos Saludables (SENA ADSO, Ficha 3407799).',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppTheme.textoSecundario),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right,
                          color: AppTheme.textoSecundario,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 185,
                  child: HoverGlowCard(
                    onTap: () => _mostrarDialogoTerminos(context),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.description_outlined,
                          color: AppTheme.verdeBosque,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Términos y Condiciones',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Consulta las condiciones de uso, cuenta y manejo de tus datos.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppTheme.textoSecundario),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right,
                          color: AppTheme.textoSecundario,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                GlowButtonWrapper(
                  glowColor: const Color(0xFFEF4444),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFB91C1C),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () =>
                        _confirmarCerrarSesion(context, auth, habitProvider),
                    icon: const Icon(Icons.logout),
                    label: const Text(
                      'Cerrar Sesión',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricMiniCard extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final Color? glowColor;
  final String valor;
  final String etiqueta;
  final VoidCallback? onTap;

  const _MetricMiniCard({
    required this.icon,
    this.iconColor,
    this.glowColor,
    required this.valor,
    required this.etiqueta,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HoverGlowCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      glowColor: glowColor,
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 22, color: iconColor ?? AppTheme.verdeBosque),
          const SizedBox(height: 6),
          Text(
            valor,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textoOscuro,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  color: AppTheme.textoSecundario,
                ),
          ),
        ],
      ),
    );
  }
}

/// Overlay corto animado (~2.6s) para celebrar la mejor racha del usuario.
class _BestStreakOverlay extends StatefulWidget {
  final int mejorRacha;
  final HabitModel? habitoDestacado;

  const _BestStreakOverlay({
    required this.mejorRacha,
    required this.habitoDestacado,
  });

  @override
  State<_BestStreakOverlay> createState() => _BestStreakOverlayState();
}

class _BestStreakOverlayState extends State<_BestStreakOverlay> {
  Timer? _autoCloseTimer;

  @override
  void initState() {
    super.initState();
    _autoCloseTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) {
        Navigator.of(context).maybePop();
      }
    });
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dias = widget.mejorRacha;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.72, end: 1.0),
              duration: const Duration(milliseconds: 480),
              curve: Curves.elasticOut,
              builder: (context, scale, child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
                decoration: BoxDecoration(
                  color: AppTheme.superficieClara,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.ambar.withValues(alpha: 0.65),
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.ambar.withValues(alpha: 0.35),
                      blurRadius: 32,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppTheme.ambar.withValues(alpha: 0.35),
                            const Color(0xFFFEF3C7),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.ambar.withValues(alpha: 0.35),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppTheme.ambar,
                        size: 44,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: dias.toDouble()),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, valor, _) {
                        final count = valor.round();
                        return Text(
                          '$count ${count == 1 ? 'día' : 'días'}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textoOscuro,
                              ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tu mejor racha histórica',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.ambar,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dias > 0 && widget.habitoDestacado != null
                          ? 'Lograda con "${widget.habitoDestacado!.titulo}". ¡Sigue cultivando tu constancia!'
                          : 'Marca tus hábitos diarios en Inicio para comenzar a construir tu racha.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textoSecundario,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditarPerfilDialog extends StatefulWidget {
  final AuthProvider auth;

  const _EditarPerfilDialog({required this.auth});

  @override
  State<_EditarPerfilDialog> createState() => _EditarPerfilDialogState();
}

class _EditarPerfilDialogState extends State<_EditarPerfilDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _fotoUrlCtrl;

  String? _seleccionFoto;
  bool _guardando = false;
  String? _errorGuardar;

  @override
  void initState() {
    super.initState();
    final usuario = widget.auth.usuario;
    _nombreCtrl = TextEditingController(text: usuario?.nombre ?? '');
    _emailCtrl = TextEditingController(text: usuario?.email ?? '');
    final fotoInicial = usuario?.fotoUrl;
    final esUrlInicial =
        fotoInicial != null && fotoInicial.startsWith('https://');
    _fotoUrlCtrl = TextEditingController(text: esUrlInicial ? fotoInicial : '');
    _seleccionFoto = fotoInicial;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _fotoUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar perfil'),
      content: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ProfileScreen._construirAvatar(
                    nombre: _nombreCtrl.text.trim().isEmpty
                        ? 'Usuario'
                        : _nombreCtrl.text,
                    fotoUrl: _seleccionFoto,
                    radius: 34,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Foto / Avatar de bienestar',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textoSecundario,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      selected: _seleccionFoto == null,
                      label: const Text('Iniciales'),
                      selectedColor: AppTheme.verdeBosque,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _seleccionFoto == null
                            ? Colors.white
                            : AppTheme.textoOscuro,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _seleccionFoto = null;
                          _fotoUrlCtrl.clear();
                        });
                      },
                    ),
                    ...ProfileScreen._presets.map((p) {
                      final activo = _seleccionFoto == p.clave;
                      return ChoiceChip(
                        selected: activo,
                        avatar: Icon(
                          p.icon,
                          size: 16,
                          color: activo ? Colors.white : p.color,
                        ),
                        label: Text(p.etiqueta),
                        selectedColor: p.color,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: activo ? Colors.white : AppTheme.textoOscuro,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _seleccionFoto = p.clave;
                            _fotoUrlCtrl.clear();
                          });
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fotoUrlCtrl,
                  maxLength: 300,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL de foto de perfil (opcional)',
                    hintText: 'https://...',
                    counterText: '',
                    prefixIcon: Icon(Icons.link_outlined),
                  ),
                  onChanged: (valor) {
                    final t = valor.trim();
                    setState(() {
                      if (t.isNotEmpty) {
                        _seleccionFoto = t;
                      } else if (_seleccionFoto != null &&
                          !_seleccionFoto!.startsWith('preset:')) {
                        _seleccionFoto = null;
                      }
                    });
                  },
                  validator: (value) {
                    final t = value?.trim() ?? '';
                    if (t.isEmpty) return null;
                    if (!t.startsWith('https://')) {
                      return 'La URL debe empezar por https:// para ser segura.';
                    }
                    final uri = Uri.tryParse(t);
                    if (uri == null ||
                        !uri.hasAuthority ||
                        uri.host.trim().isEmpty ||
                        !uri.host.contains('.')) {
                      return 'Ingresa una URL HTTPS válida.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nombreCtrl,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                    counterText: '',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    final t = AuthService.normalizarNombre(value ?? '');
                    if (t.isEmpty) {
                      return 'Ingresa tu nombre completo.';
                    }
                    if (t.length < 3) {
                      return 'El nombre debe tener al menos 3 caracteres.';
                    }
                    if (!ProfileScreen._nombreRegex.hasMatch(t)) {
                      return 'El nombre solo puede contener letras y espacios.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (value) {
                    final t = value?.trim() ?? '';
                    if (t.isEmpty) {
                      return 'Ingresa tu correo electrónico.';
                    }
                    if (!ProfileScreen._emailRegex.hasMatch(t)) {
                      return 'El formato del correo no es válido.';
                    }
                    return null;
                  },
                ),
                if (_errorGuardar != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _errorGuardar!,
                      style: const TextStyle(
                        color: Color(0xFF991B1B),
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _guardando ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _guardando
              ? null
              : () async {
                  if (!(_formKey.currentState?.validate() ?? false)) {
                    return;
                  }
                  setState(() {
                    _guardando = true;
                    _errorGuardar = null;
                  });
                  final navigator = Navigator.of(context);
                  final ok = await widget.auth.actualizarPerfil(
                    nombre: AuthService.normalizarNombre(_nombreCtrl.text),
                    email: _emailCtrl.text.trim(),
                    fotoUrl: _seleccionFoto,
                  );
                  if (!mounted) return;
                  if (ok) {
                    navigator.pop(true);
                  } else {
                    setState(() {
                      _guardando = false;
                      _errorGuardar = widget.auth.error ??
                          'No se pudo actualizar el perfil.';
                    });
                  }
                },
          child: _guardando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }
}
