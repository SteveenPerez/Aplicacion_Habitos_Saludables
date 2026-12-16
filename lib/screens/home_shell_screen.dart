import 'dart:async';
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';
import 'habit_form_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';

/// Contenedor principal responsivo con barra flotante en móvil/tablet y rail lateral en escritorio (SRS 3.3.1).
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _indiceActual = 0;
  bool _hoverFab = false;
  StreamSubscription<HabitReminderEvent>? _recordatorioSub;

  @override
  void initState() {
    super.initState();
    _recordatorioSub =
        NotificationService.instance.recordatoriosEnVivo.listen((evento) {
      if (!mounted) return;
      final t = context.read<SettingsProvider>().textos;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          content: Row(
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: AppTheme.neonVerde,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.horaDeTuHabito(evento.titulo)),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _recordatorioSub?.cancel();
    super.dispose();
  }

  void _seleccionarTab(int index) {
    setState(() => _indiceActual = index);
    if (index == 1) {
      context.read<HabitProvider>().cargarEstadisticas();
    }
  }

  @override
  Widget build(BuildContext context) {
    const pantallas = <Widget>[
      HomeScreen(),
      StatsScreen(),
      ProfileScreen(),
    ];

    final t = context.watch<SettingsProvider>().textos;
    final size = MediaQuery.sizeOf(context);
    final tecladoAbierto = MediaQuery.viewInsetsOf(context).bottom > 0;
    final esEscritorio = size.width >= 1024;
    final esLandscapeCompacto = size.height < 480;

    final contenidoPrincipal = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey<int>(_indiceActual),
        child: pantallas[_indiceActual],
      ),
    );

    return Scaffold(
      extendBody: !esEscritorio,
      body: OrganicGlowBackground(
        child: SafeArea(
          bottom: esEscritorio,
          child: esEscritorio
              ? Row(
                  children: [
                    _GlassSideNavRail(
                      indiceActual: _indiceActual,
                      onSelect: _seleccionarTab,
                      t: t,
                    ),
                    Expanded(child: contenidoPrincipal),
                  ],
                )
              : contenidoPrincipal,
        ),
      ),
      floatingActionButton: _indiceActual == 0
          ? MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hoverFab = true),
              onExit: (_) => setState(() => _hoverFab = false),
              child: AnimatedScale(
                scale: _hoverFab ? 1.09 : 1.0,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.neonVerde,
                        Color(0xFF00C853),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonVerde
                            .withValues(alpha: _hoverFab ? 0.65 : 0.42),
                        blurRadius: _hoverFab ? 26 : 16,
                        spreadRadius: _hoverFab ? 2.5 : 0.5,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    backgroundColor: Colors.transparent,
                    foregroundColor: AppTheme.fondoObsidiana,
                    tooltip: t.nuevoHabito,
                    elevation: 0,
                    hoverElevation: 0,
                    focusElevation: 0,
                    highlightElevation: 0,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HabitFormScreen(),
                        ),
                      );
                    },
                    child: const Icon(Icons.add, size: 28),
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: (esEscritorio || tecladoAbierto)
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  esLandscapeCompacto ? 6 : 12,
                ),
                child: Center(
                  heightFactor: 1.0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF051A11)
                                .withValues(alpha: 0.84),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppTheme.neonVerde.withValues(alpha: 0.28),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.40),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              _GlassNavItem(
                                icon: Icons.home_outlined,
                                selectedIcon: Icons.home_rounded,
                                label: t.navInicio,
                                selected: _indiceActual == 0,
                                onTap: () => _seleccionarTab(0),
                              ),
                              _GlassNavItem(
                                icon: Icons.bar_chart_outlined,
                                selectedIcon: Icons.bar_chart_rounded,
                                label: t.navEstadisticas,
                                selected: _indiceActual == 1,
                                onTap: () => _seleccionarTab(1),
                              ),
                              _GlassNavItem(
                                icon: Icons.person_outline,
                                selectedIcon: Icons.person_rounded,
                                label: t.navPerfil,
                                selected: _indiceActual == 2,
                                onTap: () => _seleccionarTab(2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _GlassSideNavRail extends StatelessWidget {
  final int indiceActual;
  final ValueChanged<int> onSelect;
  final AppStrings t;

  const _GlassSideNavRail({
    required this.indiceActual,
    required this.onSelect,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
      child: SizedBox(
        width: 220,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF051A11).withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppTheme.neonVerde.withValues(alpha: 0.28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              AppTheme.neonVerde,
                              Color(0xFF00C853),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.neonVerde.withValues(alpha: 0.35),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.eco_outlined,
                          color: AppTheme.fondoObsidiana,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.navRailBrand,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _RailNavTile(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    label: t.navInicio,
                    selected: indiceActual == 0,
                    onTap: () => onSelect(0),
                  ),
                  const SizedBox(height: 8),
                  _RailNavTile(
                    icon: Icons.bar_chart_outlined,
                    selectedIcon: Icons.bar_chart_rounded,
                    label: t.navEstadisticas,
                    selected: indiceActual == 1,
                    onTap: () => onSelect(1),
                  ),
                  const SizedBox(height: 8),
                  _RailNavTile(
                    icon: Icons.person_outline,
                    selectedIcon: Icons.person_rounded,
                    label: t.navPerfil,
                    selected: indiceActual == 2,
                    onTap: () => onSelect(2),
                  ),
                  const Spacer(),
                  Text(
                    t.modoSincronizado,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.neonVerde.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                    ),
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

class _RailNavTile extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RailNavTile({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.neonVerde : const Color(0xFFA7F3D0);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.neonVerde.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppTheme.neonVerde.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(selected ? selectedIcon : icon, color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatefulWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GlassNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_GlassNavItem> createState() => _GlassNavItemState();
}

class _GlassNavItemState extends State<_GlassNavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final activo = widget.selected;
    final color = activo
        ? AppTheme.neonVerde
        : (_hover ? Colors.white : const Color(0xFFA7F3D0));

    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                color: activo
                    ? AppTheme.neonVerde.withValues(alpha: 0.16)
                    : (_hover
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.transparent),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: activo
                      ? AppTheme.neonVerde.withValues(alpha: 0.35)
                      : Colors.transparent,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    activo ? widget.selectedIcon : widget.icon,
                    color: color,
                    size: 22,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                      color: color,
                    ),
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
