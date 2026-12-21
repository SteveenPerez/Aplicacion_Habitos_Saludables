import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/habit_model.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../services/streak_milestone.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_summary_card.dart';
import 'habit_form_screen.dart';

/// Pantalla principal: checklist diario, filtro Hoy/Todos y rachas (HU-09 a HU-16).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _confirmarArchivado(
    BuildContext context,
    HabitProvider habitProvider,
    HabitModel habito,
    AppStrings t,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.confirmarArchivarTitulo),
          content: Text(t.confirmarArchivarContenido(habito.titulo)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancelar),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.archivar),
            ),
          ],
        );
      },
    );

    if (confirmar == true && context.mounted) {
      final ok = await habitProvider.archivarHabito(habito.id);
      if (context.mounted) {
        GlobalReminderToastHost.mostrarAviso(
          badge: ok ? t.toastArchivadoBadge : t.toastErrorBadge,
          titulo: ok ? t.habitoArchivado : t.toastErrorTitulo,
          mensaje: ok
              ? habito.titulo
              : t.traducirErrorHabito(habitProvider.error ?? t.errorArchivar),
          icon: ok ? Icons.archive_rounded : Icons.error_outline_rounded,
          acento: ok ? AppTheme.neonVerde : const Color(0xFFEF4444),
          duracion: const Duration(seconds: 4),
        );
      }
    }
  }

  Future<void> _confirmarEliminacion(
    BuildContext context,
    HabitProvider habitProvider,
    HabitModel habito,
    AppStrings t,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(t.confirmarEliminarTitulo),
          content: Text(t.confirmarEliminarContenido(habito.titulo)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.cancelar),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.eliminar),
            ),
          ],
        );
      },
    );

    if (confirmar == true && context.mounted) {
      final ok = await habitProvider.eliminarHabito(habito.id);
      if (context.mounted) {
        GlobalReminderToastHost.mostrarAviso(
          badge: ok ? t.toastEliminadoBadge : t.toastErrorBadge,
          titulo: ok ? t.habitoEliminado : t.toastErrorTitulo,
          mensaje: ok
              ? habito.titulo
              : t.traducirErrorHabito(habitProvider.error ?? t.errorEliminar),
          icon: ok ? Icons.delete_outline_rounded : Icons.error_outline_rounded,
          acento: ok ? const Color(0xFFF59E0B) : const Color(0xFFEF4444),
          duracion: const Duration(seconds: 4),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final t = context.watch<SettingsProvider>().textos;
    final esOscuro = AppTheme.esOscuro(context);

    final nombre = auth.usuario?.nombre.trim().isNotEmpty == true
        ? auth.usuario!.nombre.trim().split(' ').first
        : t.usuarioPorDefecto;

    final visibles = habitProvider.habitosVisibles;
    final ahora = DateTime.now();
    final diaHoy = ahora.weekday;
    final mejorRacha = habitProvider.mejorRachaGlobal;
    final estiloMejorRacha = StreakMilestone.estiloParaRacha(mejorRacha);
    final colorBadgeRacha =
        mejorRacha > 0 ? estiloMejorRacha.primario : AppTheme.neonVerde;
    final colorIconoRacha =
        mejorRacha > 0 ? estiloMejorRacha.secundario : AppTheme.neonVerde;

    return LayoutBuilder(
      builder: (context, constraints) {
        final usarDosColumnas = constraints.maxWidth >= 680;
        final anchoMaximo = constraints.maxWidth >= 700 ? 960.0 : 720.0;

        Widget buildCard(int index) {
          final habito = visibles[index];
          final aplicaHoy = habito.diasSemana.contains(diaHoy);
          final completado = habitProvider.logsHoy[habito.id] == true;
          return FadeSlideIn(
            delayMs: (index * 45).clamp(0, 225),
            child: HabitCard(
              habito: habito,
              completado: completado,
              aplicaHoy: aplicaHoy,
              mostrarDias: !habitProvider.soloHoy,
              onToggleCheckIn: aplicaHoy
                  ? () => habitProvider.toggleCheckIn(habito)
                  : null,
              onEditar: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HabitFormScreen(habitoExistente: habito),
                  ),
                );
              },
              onArchivar: () => _confirmarArchivado(
                context,
                habitProvider,
                habito,
                t,
              ),
              onEliminar: () => _confirmarEliminacion(
                context,
                habitProvider,
                habito,
                t,
              ),
            ),
          );
        }

        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: anchoMaximo),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeSlideIn(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${t.saludoHora(ahora.hour).toUpperCase()} · ${t.formatearFechaHoy(ahora).toUpperCase()}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: AppTheme.neonVerde,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  t.holaUsuario(nombre),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colorBadgeRacha.withValues(alpha: 0.62),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colorBadgeRacha.withValues(alpha: 0.28),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  mejorRacha > 0
                                      ? Icons.local_fire_department_rounded
                                      : Icons.bolt_rounded,
                                  size: 16,
                                  color: colorIconoRacha,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${mejorRacha}d',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeSlideIn(
                      delayMs: 50,
                      child: ProgressSummaryCard(
                        completados: habitProvider.completadosHoyCount,
                        total: habitProvider.totalHoyCount,
                        porcentaje: habitProvider.porcentajeHoy,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeSlideIn(
                      delayMs: 90,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppTheme.neonVerde.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: HoverPillButton(
                                etiqueta: t.filtroHoy,
                                activo: habitProvider.soloHoy,
                                onTap: () =>
                                    habitProvider.cambiarFiltroSoloHoy(true),
                              ),
                            ),
                            Expanded(
                              child: HoverPillButton(
                                etiqueta: t.filtroTodos,
                                activo: !habitProvider.soloHoy,
                                onTap: () =>
                                    habitProvider.cambiarFiltroSoloHoy(false),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (habitProvider.habitosActivos.isNotEmpty) ...[
                      FadeSlideIn(
                        delayMs: 110,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _CategoryFilterChip(
                                key: const ValueKey<String>('cat_filter_all'),
                                icon: Icons.grid_view_rounded,
                                label: t.todasCategorias,
                                color: esOscuro
                                    ? AppTheme.neonVerde
                                    : AppTheme.verdeBosque,
                                active: habitProvider.categoriaFiltro == null,
                                onTap: () =>
                                    habitProvider.cambiarFiltroCategoria(null),
                              ),
                              ...habitProvider.categoriasDisponibles.map((cat) {
                                return Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: _CategoryFilterChip(
                                    key: ValueKey<String>('cat_filter_$cat'),
                                    icon: AppTheme.iconoCategoria(cat),
                                    label: t.traducirCategoria(cat),
                                    color: AppTheme.colorCategoria(cat),
                                    active:
                                        habitProvider.categoriaFiltro == cat,
                                    onTap: () => habitProvider
                                        .cambiarFiltroCategoria(cat),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (habitProvider.error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          t.traducirErrorHabito(habitProvider.error!),
                          style: const TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                    if (habitProvider.cargandoHabitos &&
                        habitProvider.habitosActivos.isEmpty)
                      const HabitListSkeleton()
                    else if (visibles.isEmpty)
                      FadeSlideIn(
                        delayMs: 120,
                        child: HoverGlowCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: esOscuro
                                      ? AppTheme.superficieOscuraElevada
                                      : AppTheme.verdeSalvia,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        AppTheme.neonMenta.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Icon(
                                  Icons.eco_outlined,
                                  size: 30,
                                  color: esOscuro
                                      ? AppTheme.neonVerde
                                      : AppTheme.verdeBosque,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                (habitProvider.categoriaFiltro != null &&
                                        habitProvider.habitosActivos.isNotEmpty)
                                    ? t.vacioCategoria(
                                        t.traducirCategoria(
                                          habitProvider.categoriaFiltro!,
                                        ),
                                      )
                                    : (habitProvider.soloHoy
                                        ? t.vacioHoy
                                        : t.vacioTodos),
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: esOscuro
                                          ? AppTheme.textoClaro
                                          : AppTheme.textoOscuro,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                (habitProvider.categoriaFiltro != null &&
                                        habitProvider.habitosActivos.isNotEmpty)
                                    ? t.vacioCategoriaSub
                                    : t.vacioSubtitulo,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: esOscuro
                                          ? AppTheme.textoSecundarioOscuro
                                          : AppTheme.textoSecundario,
                                    ),
                              ),
                              const SizedBox(height: 16),
                              GlowButtonWrapper(
                                child: (habitProvider.categoriaFiltro != null &&
                                        habitProvider.habitosActivos.isNotEmpty)
                                    ? FilledButton.icon(
                                        onPressed: () => habitProvider
                                            .cambiarFiltroCategoria(null),
                                        icon: const Icon(
                                          Icons.filter_alt_off_rounded,
                                          size: 18,
                                        ),
                                        label: Text(t.verTodasCategorias),
                                      )
                                    : FilledButton.icon(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const HabitFormScreen(),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.auto_awesome,
                                          size: 18,
                                        ),
                                        label: Text(t.crearPrimerHabito),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (usarDosColumnas)
                      ...List.generate((visibles.length / 2).ceil(),
                          (filaIndex) {
                        final i1 = filaIndex * 2;
                        final i2 = i1 + 1;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: buildCard(i1)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: i2 < visibles.length
                                    ? buildCard(i2)
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        );
                      })
                    else
                      ...List.generate(visibles.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: buildCard(index),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryFilterChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  const _CategoryFilterChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  @override
  State<_CategoryFilterChip> createState() => _CategoryFilterChipState();
}

class _CategoryFilterChipState extends State<_CategoryFilterChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final active = widget.active;
    final iluminado = active || _hover;
    final Color fg = active
        ? (widget.color.computeLuminance() > 0.55
            ? AppTheme.fondoObsidiana
            : Colors.white)
        : (esOscuro ? Colors.white.withValues(alpha: 0.90) : Colors.white);

    final Color bg = active
        ? widget.color
        : (_hover
            ? widget.color.withValues(alpha: 0.24)
            : Colors.white.withValues(alpha: esOscuro ? 0.08 : 0.12));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: iluminado
                  ? widget.color.withValues(alpha: active ? 0.95 : 0.72)
                  : Colors.white.withValues(alpha: 0.24),
              width: active ? 1.3 : 1.0,
            ),
            boxShadow: iluminado
                ? [
                    BoxShadow(
                      color: widget.color.withValues(alpha: active ? 0.42 : 0.24),
                      blurRadius: active ? 12 : 8,
                    ),
                  ]
                : const [],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.icon,
                      size: 15,
                      color: active ? fg : widget.color,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                        color: fg,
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
