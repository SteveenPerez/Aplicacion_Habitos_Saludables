import 'dart:async';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/habit_model.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/streak_milestone.dart';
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

/// Pantalla de Perfil interactiva: foto local, modo oscuro, idioma, hábitos activos y seguridad (HU-06, HU-17).
class ProfileScreen extends StatelessWidget {
  /// Permite simular la selección de archivo desde pruebas automatizadas.
  static Future<Uint8List?> Function()? testImagePickerOverride;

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

    final bytesLocales = AuthService.decodificarImagenBase64(fotoUrl);
    if (bytesLocales != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppTheme.verdeBosque,
        child: ClipOval(
          child: Image.memory(
            bytesLocales,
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
    AppStrings t,
  ) async {
    final guardado = await showDialog<bool>(
      context: context,
      builder: (_) => _EditarPerfilDialog(auth: auth),
    );

    if (guardado == true && context.mounted) {
      GlobalReminderToastHost.mostrarAviso(
        badge: t.toastPerfilBadge,
        titulo: t.editarPerfil,
        mensaje: t.perfilActualizado,
        icon: Icons.verified_user_rounded,
        duracion: const Duration(seconds: 4),
      );
    }
  }

  Future<void> _confirmarCerrarSesion(
    BuildContext context,
    AuthProvider auth,
    HabitProvider habitProvider,
    AppStrings t,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.confirmarSalirTitulo),
          content: Text(t.confirmarSalirContenido),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancelar),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.siSalir),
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
    AppStrings t,
  ) async {
    final esOscuro = AppTheme.esOscuro(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('${t.habitosActivos} (${habitos.length})'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: habitos.isEmpty
                  ? Text(t.vacioTodos)
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: habitos.map((h) {
                        final colorCat = AppTheme.colorCategoria(h.categoria);
                        final fondoCat = AppTheme.fondoCategoria(h.categoria);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: esOscuro
                                  ? AppTheme.negroCarbon
                                  : AppTheme.arenaCalida,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: esOscuro
                                    ? AppTheme.bordeOscuroNeon
                                    : AppTheme.bordeSuave,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: esOscuro
                                      ? colorCat.withValues(alpha: 0.22)
                                      : fondoCat,
                                  child: Icon(
                                    AppTheme.iconoCategoria(h.categoria),
                                    size: 18,
                                    color: esOscuro ? Colors.white : colorCat,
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
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          color: esOscuro
                                              ? AppTheme.textoClaro
                                              : AppTheme.textoOscuro,
                                        ),
                                      ),
                                      Text(
                                        '${t.traducirCategoria(h.categoria)} • ${h.rachaActual} d / ${h.mejorRacha} d',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: esOscuro
                                              ? AppTheme.textoSecundarioOscuro
                                              : AppTheme.textoSecundario,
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
              child: Text(t.cerrar),
            ),
          ],
        );
      },
    );
  }

  Future<void> _mostrarAnimacionMejorRacha(
    BuildContext context,
    HabitProvider habitProvider,
    AppStrings t,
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
      barrierLabel: t.mejorRacha,
      barrierColor: Colors.black.withValues(alpha: 0.52),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) {
        return _BestStreakOverlay(
          mejorRacha: mejor,
          habitoDestacado: destacado,
          t: t,
        );
      },
    );
  }

  Future<void> _mostrarDialogoPrivacidad(
    BuildContext context,
    AppStrings t,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.privacidadTitulo),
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
              child: Text(t.entendido),
            ),
          ],
        );
      },
    );
  }

  Future<void> _mostrarDialogoAcercaDe(
    BuildContext context,
    AppStrings t,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.acercaDeTitulo),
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
              child: Text(t.cerrar),
            ),
          ],
        );
      },
    );
  }

  Future<void> _mostrarDialogoTerminos(
    BuildContext context,
    AppStrings t,
  ) async {
    await showDialog<void>(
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
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(t.entendido),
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
    final settings = context.watch<SettingsProvider>();
    final t = settings.textos;
    final esOscuro = AppTheme.esOscuro(context);

    final nombre = auth.usuario?.nombre.trim().isNotEmpty == true
        ? auth.usuario!.nombre.trim()
        : t.usuarioPorDefecto;
    final email = auth.usuario?.email ?? '';
    final fotoUrl = auth.usuario?.fotoUrl;
    final anchoPantalla = MediaQuery.sizeOf(context).width;

    final Color textoOsc =
        esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro;
    final Color textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;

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
                    t.navPerfil,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delayMs: 50,
                  child: Semantics(
                    button: true,
                    label: '${t.editarPerfil}: $nombre',
                    child: HoverGlowCard(
                      padding: const EdgeInsets.all(20),
                      onTap: () => _mostrarDialogoEditarPerfil(context, auth, t),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: esOscuro
                            ? const [
                                AppTheme.superficieOscura,
                                AppTheme.superficieOscuraElevada,
                              ]
                            : const [
                                Colors.white,
                                Color(0xFFECFDF5),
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
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: textoOsc,
                              ),
                        ),
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            email,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: textoSec),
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
                                color: esOscuro
                                    ? AppTheme.neonVerde.withValues(alpha: 0.14)
                                    : AppTheme.verdeSalvia,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                t.miembroActivo,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: esOscuro
                                      ? AppTheme.neonVerde
                                      : AppTheme.verdeBosque,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: esOscuro
                                    ? AppTheme.negroCarbon
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: esOscuro
                                      ? AppTheme.bordeOscuroNeon
                                      : AppTheme.bordeSuave,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 13,
                                    color: esOscuro
                                        ? AppTheme.neonVerde
                                        : AppTheme.verdeBosque,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    t.editarPerfil,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: esOscuro
                                          ? AppTheme.neonVerde
                                          : AppTheme.verdeBosque,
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
                      final estiloMejorRacha = StreakMilestone.estiloParaRacha(
                        habitProvider.mejorRachaGlobal,
                      );
                      final colorRacha = habitProvider.mejorRachaGlobal > 0
                          ? estiloMejorRacha.primario
                          : AppTheme.ambar;
                      final cartas = [
                        _MetricMiniCard(
                          icon: Icons.spa_outlined,
                          valor: '${habitProvider.habitosActivos.length}',
                          etiqueta: t.habitosActivos,
                          onTap: () => _mostrarDialogoHabitosActivos(
                            context,
                            habitProvider.habitosActivos,
                            t,
                          ),
                        ),
                        _MetricMiniCard(
                          icon: Icons.local_fire_department_outlined,
                          iconColor: colorRacha,
                          glowColor: colorRacha,
                          valor: '${habitProvider.mejorRachaGlobal} d',
                          etiqueta: t.mejorRacha,
                          onTap: () => _mostrarAnimacionMejorRacha(
                            context,
                            habitProvider,
                            t,
                          ),
                        ),
                        _MetricMiniCard(
                          icon: Icons.cloud_done_outlined,
                          iconColor: esOscuro
                              ? AppTheme.neonMenta
                              : AppTheme.esmeralda,
                          valor: t.offlineLabel,
                          etiqueta: t.firestoreActivo,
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
                  delayMs: 110,
                  child: HoverGlowCard(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    glowColor: AppTheme.neonVerde,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: esOscuro
                                  ? AppTheme.neonVerde
                                  : AppTheme.verdeBosque,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t.aparienciaEIdioma,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: textoOsc,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            t.modoOscuroTitulo,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: textoOsc,
                            ),
                          ),
                          value: settings.modoOscuro,
                          activeThumbColor: AppTheme.neonVerde,
                          onChanged: (valor) => settings.setModoOscuro(valor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.idiomaLabel,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: textoSec,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: AppStrings.idiomasSoportados.map((code) {
                            final activo = settings.codigoIdioma == code;
                            return ChoiceChip(
                              selected: activo,
                              label: Text(AppStrings.nombresIdiomas[code]!),
                              checkmarkColor: esOscuro
                                  ? AppTheme.fondoObsidiana
                                  : Colors.white,
                              selectedColor: esOscuro
                                  ? AppTheme.neonVerde
                                  : AppTheme.verdeBosque,
                              backgroundColor: esOscuro
                                  ? AppTheme.negroCarbon
                                  : Colors.white,
                              side: BorderSide(
                                color: activo
                                    ? AppTheme.neonVerde
                                    : (esOscuro
                                        ? AppTheme.bordeOscuroNeon
                                        : AppTheme.bordeSuave),
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: activo
                                    ? (esOscuro
                                        ? AppTheme.fondoObsidiana
                                        : Colors.white)
                                    : textoOsc,
                              ),
                              onSelected: (_) {
                                settings.setIdioma(code);
                                context
                                    .read<AuthProvider>()
                                    .sincronizarIdioma(code);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          color: esOscuro
                              ? AppTheme.bordeOscuroNeon
                              : AppTheme.bordeSuave,
                        ),
                        const SizedBox(height: 10),
                        _ReminderPermissionBadge(t: t),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 130,
                  child: HoverGlowCard(
                    onTap: () => _mostrarDialogoPrivacidad(context, t),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: esOscuro
                              ? AppTheme.neonVerde
                              : AppTheme.verdeBosque,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.privacidadTitulo,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: textoOsc,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.privacidadSubtitulo,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: textoSec),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.chevron_right,
                          color: textoSec,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 160,
                  child: HoverGlowCard(
                    onTap: () => _mostrarDialogoAcercaDe(context, t),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: esOscuro
                              ? AppTheme.neonMenta
                              : AppTheme.esmeralda,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.acercaDeTitulo,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: textoOsc,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.acercaDeSubtitulo,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: textoSec),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.chevron_right,
                          color: textoSec,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 185,
                  child: HoverGlowCard(
                    onTap: () => _mostrarDialogoTerminos(context, t),
                    child: Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          color: esOscuro
                              ? AppTheme.neonVerde
                              : AppTheme.verdeBosque,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.terminosYCondiciones,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: textoOsc,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.terminosSubtitulo,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: textoSec),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.chevron_right,
                          color: textoSec,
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
                      backgroundColor: esOscuro
                          ? AppTheme.superficieOscura
                          : Colors.white,
                      foregroundColor: esOscuro
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFB91C1C),
                      side: BorderSide(
                        color: esOscuro
                            ? const Color(0xFFEF4444).withValues(alpha: 0.55)
                            : const Color(0xFFFCA5A5),
                      ),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () =>
                        _confirmarCerrarSesion(context, auth, habitProvider, t),
                    icon: const Icon(Icons.logout),
                    label: Text(
                      t.cerrarSesion,
                      style: const TextStyle(fontWeight: FontWeight.w600),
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
    final esOscuro = AppTheme.esOscuro(context);
    return Semantics(
      button: onTap != null,
      label: '$etiqueta: $valor',
      child: HoverGlowCard(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        glowColor: glowColor,
        onTap: onTap,
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: iconColor ??
                  (esOscuro ? AppTheme.neonVerde : AppTheme.verdeBosque),
            ),
            const SizedBox(height: 6),
            Text(
              valor,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              etiqueta,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: esOscuro
                        ? AppTheme.textoSecundarioOscuro
                        : AppTheme.textoSecundario,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Overlay corto animado (~2.6s) para celebrar la mejor racha del usuario.
class _BestStreakOverlay extends StatefulWidget {
  final int mejorRacha;
  final HabitModel? habitoDestacado;
  final AppStrings t;

  const _BestStreakOverlay({
    required this.mejorRacha,
    required this.habitoDestacado,
    required this.t,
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
    final esOscuro = AppTheme.esOscuro(context);
    final estilo = StreakMilestone.estiloParaRacha(dias);
    final colorHito = dias > 0 ? estilo.primario : AppTheme.ambar;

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
                  color: esOscuro
                      ? AppTheme.superficieOscura
                      : AppTheme.superficieClara,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: colorHito.withValues(alpha: 0.75),
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorHito.withValues(alpha: 0.35),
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
                            colorHito.withValues(alpha: 0.35),
                            esOscuro
                                ? AppTheme.negroCarbon
                                : estilo.fondoClaro,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorHito.withValues(alpha: 0.35),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        color: colorHito,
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
                          widget.t.etiquetaRacha(count),
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: esOscuro
                                    ? AppTheme.textoClaro
                                    : AppTheme.textoOscuro,
                              ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.t.tuMejorRachaHistorica,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorHito,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dias > 0 && widget.habitoDestacado != null
                          ? '"${widget.habitoDestacado!.titulo}"'
                          : widget.t.sinRegistrosSub,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: esOscuro
                                ? AppTheme.textoSecundarioOscuro
                                : AppTheme.textoSecundario,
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

  String? _seleccionFoto;
  bool _guardando = false;
  bool _cargandoFoto = false;
  String? _errorGuardar;

  @override
  void initState() {
    super.initState();
    final usuario = widget.auth.usuario;
    _nombreCtrl = TextEditingController(text: usuario?.nombre ?? '');
    _emailCtrl = TextEditingController(text: usuario?.email ?? '');
    _seleccionFoto = usuario?.fotoUrl;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFotoDispositivo(AppStrings t) async {
    setState(() {
      _cargandoFoto = true;
      _errorGuardar = null;
    });

    try {
      Uint8List? bytes;
      if (ProfileScreen.testImagePickerOverride != null) {
        bytes = await ProfileScreen.testImagePickerOverride!();
      } else {
        final picker = ImagePicker();
        final archivo = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 256,
          maxHeight: 256,
          imageQuality: 72,
        );
        if (archivo != null) {
          bytes = await archivo.readAsBytes();
        }
      }

      if (!mounted) return;
      if (bytes == null) {
        setState(() => _cargandoFoto = false);
        return;
      }

      final codificada = AuthService.codificarImagenBase64(bytes);
      setState(() {
        _seleccionFoto = codificada;
        _cargandoFoto = false;
      });
    } catch (e) {
      if (!mounted) return;
      final texto = e.toString();
      setState(() {
        _cargandoFoto = false;
        _errorGuardar =
            texto.startsWith('Exception: ') ? texto.substring(11) : t.errCargarFoto;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<SettingsProvider>().textos;
    final esOscuro = AppTheme.esOscuro(context);
    final tieneFotoSubida =
        _seleccionFoto != null && _seleccionFoto!.startsWith('data:image/');

    return AlertDialog(
      title: Text(t.editarPerfil),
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
                        ? t.usuarioPorDefecto
                        : _nombreCtrl.text,
                    fotoUrl: _seleccionFoto,
                    radius: 34,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  t.fotoAvatarTitulo,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: esOscuro
                            ? AppTheme.textoSecundarioOscuro
                            : AppTheme.textoSecundario,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _cargandoFoto || _guardando
                          ? null
                          : () => _seleccionarFotoDispositivo(t),
                      icon: _cargandoFoto
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(t.subirFoto),
                    ),
                    if (tieneFotoSubida)
                      TextButton.icon(
                        onPressed: _guardando
                            ? null
                            : () => setState(() => _seleccionFoto = null),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text(t.quitarFoto),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      selected: _seleccionFoto == null,
                      label: Text(t.inicialesLabel),
                      selectedColor: esOscuro
                          ? AppTheme.neonVerde
                          : AppTheme.verdeBosque,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _seleccionFoto == null
                            ? (esOscuro
                                ? AppTheme.fondoObsidiana
                                : Colors.white)
                            : (esOscuro
                                ? AppTheme.textoClaro
                                : AppTheme.textoOscuro),
                      ),
                      onSelected: (_) {
                        setState(() {
                          _seleccionFoto = null;
                          _errorGuardar = null;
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
                          color: activo
                              ? Colors.white
                              : (esOscuro
                                  ? AppTheme.textoClaro
                                  : AppTheme.textoOscuro),
                        ),
                        onSelected: (_) {
                          setState(() {
                            _seleccionFoto = p.clave;
                            _errorGuardar = null;
                          });
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nombreCtrl,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: t.nombreCompleto,
                    counterText: '',
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    final texto = AuthService.normalizarNombre(value ?? '');
                    if (texto.isEmpty) {
                      return t.errNombreVacio;
                    }
                    if (texto.length < 3) {
                      return t.errNombreCorto;
                    }
                    if (!ProfileScreen._nombreRegex.hasMatch(texto)) {
                      return t.errNombreCaracteres;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: t.correoElectronico,
                    prefixIcon: const Icon(Icons.mail_outline),
                  ),
                  validator: (value) {
                    final texto = value?.trim() ?? '';
                    if (texto.isEmpty) {
                      return t.errEmailVacio;
                    }
                    if (!ProfileScreen._emailRegex.hasMatch(texto)) {
                      return t.errEmailInvalido;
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
          child: Text(t.cancelar),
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
                  final codigoIdioma =
                      context.read<SettingsProvider>().codigoIdioma;
                  final ok = await widget.auth.actualizarPerfil(
                    nombre: AuthService.normalizarNombre(_nombreCtrl.text),
                    email: _emailCtrl.text.trim(),
                    fotoUrl: _seleccionFoto,
                    codigoIdioma: codigoIdioma,
                  );
                  if (!mounted) return;
                  if (ok) {
                    navigator.pop(true);
                  } else {
                    setState(() {
                      _guardando = false;
                      _errorGuardar = t.traducirErrorAuth(
                        widget.auth.error ?? t.errActualizarPerfil,
                      );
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
              : Text(t.guardar),
        ),
      ],
    );
  }
}

/// Insignia compacta en Perfil que muestra el estado real de los permisos de recordatorio.
class _ReminderPermissionBadge extends StatefulWidget {
  final AppStrings t;

  const _ReminderPermissionBadge({required this.t});

  @override
  State<_ReminderPermissionBadge> createState() =>
      _ReminderPermissionBadgeState();
}

class _ReminderPermissionBadgeState extends State<_ReminderPermissionBadge> {
  NotificationPermissionStatus? _estado;
  bool _solicitando = false;

  @override
  void initState() {
    super.initState();
    _cargarEstado();
  }

  Future<void> _cargarEstado() async {
    final estado = await NotificationService.instance.obtenerEstadoPermisos();
    if (!mounted) return;
    setState(() => _estado = estado);
  }

  Future<void> _solicitarPermiso() async {
    if (_solicitando) return;
    setState(() => _solicitando = true);
    await NotificationService.instance.solicitarPermisos();
    await _cargarEstado();
    if (!mounted) return;
    setState(() => _solicitando = false);
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final t = widget.t;
    final estado = _estado ?? NotificationPermissionStatus.pending;

    final Color colorAcento;
    final IconData icono;
    final String textoEstado;

    switch (estado) {
      case NotificationPermissionStatus.granted:
        colorAcento = esOscuro ? AppTheme.neonVerde : AppTheme.esmeralda;
        icono = Icons.notifications_active_outlined;
        textoEstado = t.recordatoriosActivosEstado;
        break;
      case NotificationPermissionStatus.pending:
        colorAcento = AppTheme.ambar;
        icono = Icons.notifications_paused_outlined;
        textoEstado = t.recordatoriosPendientesEstado;
        break;
      case NotificationPermissionStatus.denied:
        colorAcento = esOscuro
            ? const Color(0xFFFCA5A5)
            : const Color(0xFFDC2626);
        icono = Icons.notifications_off_outlined;
        textoEstado = t.recordatoriosBloqueadosEstado;
        break;
      case NotificationPermissionStatus.unsupported:
        colorAcento =
            esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;
        icono = Icons.notifications_none_outlined;
        textoEstado = t.recordatoriosNoSoportadosEstado;
        break;
    }

    final textoOsc = esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro;
    final textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: esOscuro
            ? AppTheme.negroCarbon
            : colorAcento.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorAcento.withValues(alpha: esOscuro ? 0.35 : 0.28),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorAcento,
            ),
          ),
          const SizedBox(width: 8),
          Icon(icono, size: 18, color: colorAcento),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${t.recordatoriosEstadoTitulo} • $textoEstado',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: textoOsc,
                  ),
                ),
                if (estado == NotificationPermissionStatus.denied) ...[
                  const SizedBox(height: 2),
                  Text(
                    t.recordatoriosBloqueadosAyuda,
                    style: TextStyle(fontSize: 11.5, color: textoSec),
                  ),
                ],
              ],
            ),
          ),
          if (estado == NotificationPermissionStatus.pending) ...[
            const SizedBox(width: 8),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor:
                    esOscuro ? AppTheme.neonVerde : AppTheme.verdeBosque,
                backgroundColor: colorAcento.withValues(alpha: 0.16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _solicitando ? null : _solicitarPermiso,
              child: Text(
                t.activarNotificacionesBtn,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
