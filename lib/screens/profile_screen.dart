import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';

/// Pantalla de Perfil de Usuario, estado offline y cierre de sesión (HU-06, HU-17).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _obtenerIniciales(String nombre) {
    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return 'U';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final nombre = auth.usuario?.nombre.trim().isNotEmpty == true
        ? auth.usuario!.nombre.trim()
        : 'Usuario';
    final email = auth.usuario?.email ?? '';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn(
                  child: Text(
                    'Perfil',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textoOscuro,
                        ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delayMs: 50,
                  child: HoverGlowCard(
                    padding: const EdgeInsets.all(20),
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
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppTheme.esmeralda.withValues(alpha: 0.28),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 34,
                            backgroundColor: AppTheme.verdeBosque,
                            child: Text(
                              _obtenerIniciales(nombre),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delayMs: 90,
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricMiniCard(
                          icon: Icons.spa_outlined,
                          valor: '${habitProvider.habitosActivos.length}',
                          etiqueta: 'Hábitos activos',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricMiniCard(
                          icon: Icons.local_fire_department_outlined,
                          iconColor: AppTheme.ambar,
                          valor: '${habitProvider.mejorRachaGlobal} d',
                          etiqueta: 'Mejor racha',
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: _MetricMiniCard(
                          icon: Icons.cloud_done_outlined,
                          iconColor: AppTheme.esmeralda,
                          valor: 'Offline',
                          etiqueta: 'Firestore activo',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delayMs: 130,
                  child: HoverGlowCard(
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
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delayMs: 160,
                  child: HoverGlowCard(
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
                    onPressed: () async {
                      habitProvider.limpiarEstado();
                      await auth.cerrarSesion();
                    },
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
  final String valor;
  final String etiqueta;

  const _MetricMiniCard({
    required this.icon,
    this.iconColor,
    required this.valor,
    required this.etiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return HoverGlowCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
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
