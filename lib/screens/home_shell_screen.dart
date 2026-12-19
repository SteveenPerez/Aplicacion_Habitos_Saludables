import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../services/streak_milestone.dart';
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
  StreamSubscription<StreakMilestoneEvent>? _hitoSub;
  StreakMilestoneEvent? _hitoActivo;
  bool _hitoSubIniciada = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hitoSubIniciada) {
      _hitoSubIniciada = true;
      _hitoSub = context.read<HabitProvider>().hitosEnVivo.listen((evento) {
        if (!mounted) return;
        setState(() => _hitoActivo = evento);
      });
    }
  }

  @override
  void dispose() {
    _hitoSub?.cancel();
    super.dispose();
  }

  void _seleccionarTab(int index) {
    setState(() => _indiceActual = index);
    if (index == 1) {
      context.read<HabitProvider>().cargarEstadisticas();
    }
  }

  void _abrirNuevoHabito(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const HabitFormScreen(),
      ),
    );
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

    return Stack(
      children: [
        Scaffold(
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
                      onNuevoHabito: () => _abrirNuevoHabito(context),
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
                    onPressed: () => _abrirNuevoHabito(context),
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
                    child: HoverGlowCard(
                      borderRadius: 28,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      glowColor: AppTheme.neonVerde,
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
        if (_hitoActivo != null)
          StreakMilestoneOverlay(
            key: ValueKey<String>(
              'hito_${_hitoActivo!.habitId}_${_hitoActivo!.racha}',
            ),
            evento: _hitoActivo!,
            t: t,
            onFinish: () {
              if (mounted) {
                setState(() => _hitoActivo = null);
              }
            },
          ),
      ],
    );
  }
}

class _GlassSideNavRail extends StatelessWidget {
  final int indiceActual;
  final ValueChanged<int> onSelect;
  final VoidCallback onNuevoHabito;
  final AppStrings t;

  const _GlassSideNavRail({
    required this.indiceActual,
    required this.onSelect,
    required this.onNuevoHabito,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
      child: SizedBox(
        width: 220,
        child: HoverGlowCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(16),
          glowColor: AppTheme.neonVerde,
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
                      style: TextStyle(
                        color: esOscuro ? Colors.white : AppTheme.textoOscuro,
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
              const SizedBox(height: 18),
              GlowButtonWrapper(
                glowColor: AppTheme.neonVerde,
                borderRadius: 16,
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: esOscuro
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.neonVerde,
                              Color(0xFF00C853),
                            ],
                          )
                        : const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF059669),
                              Color(0xFF00C853),
                            ],
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonVerde.withValues(alpha: 0.30),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onNuevoHabito,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 20,
                              color: esOscuro
                                  ? AppTheme.fondoObsidiana
                                  : Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                t.nuevoHabito,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: esOscuro
                                      ? AppTheme.fondoObsidiana
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                t.modoSincronizado,
                style: TextStyle(
                  fontSize: 11.5,
                  color: esOscuro
                      ? AppTheme.neonVerde.withValues(alpha: 0.8)
                      : AppTheme.esmeralda,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailNavTile extends StatefulWidget {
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
  State<_RailNavTile> createState() => _RailNavTileState();
}

class _RailNavTileState extends State<_RailNavTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final activo = widget.selected;
    final estaHover = _hover && !activo;

    final Color color;
    if (activo) {
      color = esOscuro ? AppTheme.neonVerde : Colors.white;
    } else if (estaHover) {
      color = esOscuro ? Colors.white : AppTheme.verdeBosque;
    } else {
      color = esOscuro ? const Color(0xFFA7F3D0) : AppTheme.textoSecundario;
    }

    final Gradient? gradiente;
    if (activo) {
      gradiente = esOscuro
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.neonVerde.withValues(alpha: 0.24),
                const Color(0xFF00C853).withValues(alpha: 0.16),
              ],
            )
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF059669),
                Color(0xFF00C853),
              ],
            );
    } else {
      gradiente = null;
    }

    final Color fondo = estaHover
        ? AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.10 : 0.14)
        : Colors.transparent;

    final Border borde;
    if (activo) {
      borde = Border.all(
        color: AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.65 : 0.70),
        width: 1.2,
      );
    } else if (estaHover) {
      borde = Border.all(
        color: AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.65 : 0.80),
        width: 1.2,
      );
    } else {
      borde = Border.all(color: Colors.transparent);
    }

    final List<BoxShadow> sombras;
    if (activo) {
      sombras = [
        BoxShadow(
          color: AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.22 : 0.34),
          blurRadius: esOscuro ? 12 : 14,
          offset: esOscuro ? Offset.zero : const Offset(0, 4),
        ),
      ];
    } else if (estaHover) {
      sombras = [
        BoxShadow(
          color: AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.22 : 0.26),
          blurRadius: 14,
        ),
      ];
    } else {
      sombras = const <BoxShadow>[];
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          hoverColor: Colors.transparent,
          splashColor: AppTheme.neonVerde.withValues(alpha: 0.16),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(estaHover ? 4.0 : 0.0, 0, 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: gradiente == null ? fondo : null,
              gradient: gradiente,
              borderRadius: BorderRadius.circular(16),
              border: borde,
              boxShadow: sombras,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: activo ? 3.5 : 0,
                  height: activo ? 20 : 0,
                  margin: EdgeInsets.only(right: activo ? 10 : 0),
                  decoration: BoxDecoration(
                    color: esOscuro
                        ? AppTheme.neonVerde
                        : Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Icon(
                  activo ? widget.selectedIcon : widget.icon,
                  color: color,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: activo
                          ? FontWeight.w700
                          : (estaHover ? FontWeight.w600 : FontWeight.w500),
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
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
    final esOscuro = AppTheme.esOscuro(context);
    final activo = widget.selected;
    final estaHover = _hover && !activo;

    final Color color;
    if (activo) {
      color = esOscuro ? AppTheme.neonVerde : Colors.white;
    } else if (estaHover) {
      color = esOscuro ? Colors.white : AppTheme.verdeBosque;
    } else {
      color = esOscuro ? const Color(0xFFA7F3D0) : AppTheme.textoSecundario;
    }

    final Gradient? gradiente;
    if (activo) {
      gradiente = esOscuro
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.neonVerde.withValues(alpha: 0.22),
                const Color(0xFF00C853).withValues(alpha: 0.14),
              ],
            )
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF059669),
                Color(0xFF00C853),
              ],
            );
    } else {
      gradiente = null;
    }

    final Color fondo = estaHover
        ? AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.10 : 0.14)
        : Colors.transparent;

    final Color colorBorde;
    if (activo) {
      colorBorde = AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.55 : 0.65);
    } else if (estaHover) {
      colorBorde = AppTheme.neonVerde.withValues(alpha: esOscuro ? 0.55 : 0.70);
    } else {
      colorBorde = Colors.transparent;
    }

    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            hoverColor: Colors.transparent,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                color: gradiente == null ? fondo : null,
                gradient: gradiente,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: colorBorde),
                boxShadow: activo
                    ? [
                        BoxShadow(
                          color: AppTheme.neonVerde
                              .withValues(alpha: esOscuro ? 0.18 : 0.28),
                          blurRadius: 10,
                        ),
                      ]
                    : const <BoxShadow>[],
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
