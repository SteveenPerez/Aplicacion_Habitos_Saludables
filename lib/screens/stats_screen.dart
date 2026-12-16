import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../services/stats_calculator.dart';
import '../theme/app_theme.dart';
import '../widgets/adherence_bar_chart.dart';
import '../widgets/animated_ui.dart';

/// Tablero de Progreso y Estadísticas con i18n y modo oscuro (HU-18 a HU-21, RF-10, CU-04).
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final t = context.watch<SettingsProvider>().textos;
    final esOscuro = AppTheme.esOscuro(context);
    final dias = habitProvider.diasEstadisticas;
    final stats = habitProvider.estadisticas;
    final habitosOrdenados = List<HabitModel>.from(habitProvider.habitosActivos)
      ..sort((a, b) => b.mejorRacha.compareTo(a.mejorRacha));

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
              maxWidth: anchoPantalla >= 900 ? 960 : 720,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.progresoYEstadisticas,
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
                        t.resumenEstadisticas,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.neonVerde,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delayMs: 50,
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
                            etiqueta: t.ultimos7Dias,
                            activo: dias == 7,
                            onTap: () =>
                                habitProvider.cargarEstadisticas(dias: 7),
                          ),
                        ),
                        Expanded(
                          child: HoverPillButton(
                            etiqueta: t.ultimos30Dias,
                            activo: dias == 30,
                            onTap: () =>
                                habitProvider.cargarEstadisticas(dias: 30),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (habitProvider.cargandoEstadisticas && stats == null)
                  const HabitListSkeleton()
                else ...[
                  FadeSlideIn(
                    delayMs: 90,
                    child: _ResumenAdherenciaCard(
                      esSemanal: dias == 7,
                      porcentaje: stats?.porcentajeGlobal ?? 0.0,
                      completados: stats?.totalCompletados ?? 0,
                      programados: stats?.totalProgramados ?? 0,
                      diasPerfectos: stats?.diasPerfectos ?? 0,
                      promedioPorDia: stats?.promedioCompletadosPorDia ?? 0.0,
                      t: t,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    delayMs: 130,
                    child: HoverGlowCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            t.cumplimientoPorDia,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: textoOsc,
                                ),
                          ),
                          const SizedBox(height: 14),
                          if (stats != null && stats.tieneRegistros)
                            AdherenceBarChart(
                              puntos: stats.puntosDiarios,
                              diasPeriodo: dias,
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.bar_chart_outlined,
                                    size: 38,
                                    color: esOscuro
                                        ? AppTheme.neonVerde
                                        : AppTheme.esmeralda,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    t.sinRegistrosPeriodo,
                                    textAlign: TextAlign.center,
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
                                    t.sinRegistrosSub,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: textoSec),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (stats != null && stats.tieneRegistros) ...[
                    const SizedBox(height: 14),
                    FadeSlideIn(
                      delayMs: 160,
                      child: _ConsistencyHeatmapCard(
                        puntos: stats.puntosDiarios,
                        diasPeriodo: dias,
                        t: t,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.mejoresRachasTitulo,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.neonVerde.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.neonVerde.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          t.activosConteo(habitosOrdenados.length),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.neonVerde,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (habitosOrdenados.isEmpty)
                    HoverGlowCard(
                      child: Text(
                        t.creaHabitosComparar,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: textoSec),
                      ),
                    )
                  else
                    ...List.generate(habitosOrdenados.length, (index) {
                      final h = habitosOrdenados[index];
                      final colorCat = AppTheme.colorCategoria(h.categoria);
                      final fondoCat = AppTheme.fondoCategoria(h.categoria);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: FadeSlideIn(
                          delayMs: (index * 45).clamp(0, 225),
                          child: HoverGlowCard(
                            padding: const EdgeInsets.all(14),
                            glowColor: colorCat,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: esOscuro
                                      ? colorCat.withValues(alpha: 0.22)
                                      : fondoCat,
                                  child: Icon(
                                    AppTheme.iconoCategoria(h.categoria),
                                    color: esOscuro ? Colors.white : colorCat,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.titulo,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: textoOsc,
                                            ),
                                      ),
                                      Text(
                                        t.traducirCategoria(h.categoria),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: esOscuro
                                                  ? Colors.white70
                                                  : colorCat,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 4,
                                        children: [
                                          Text(
                                            t.rachaActualStat(h.rachaActual),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: esOscuro
                                                  ? const Color(0xFFFBBF24)
                                                  : AppTheme.ambar,
                                            ),
                                          ),
                                          Text(
                                            t.mejorRachaStat(h.mejorRacha),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: esOscuro
                                                  ? AppTheme.neonVerde
                                                  : AppTheme.verdeBosque,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (index < 3) ...[
                                  const SizedBox(width: 8),
                                  _PodiumBadge(posicion: index + 1),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConsistencyHeatmapCard extends StatelessWidget {
  final List<DailyAdherencePoint> puntos;
  final int diasPeriodo;
  final AppStrings t;

  const _ConsistencyHeatmapCard({
    required this.puntos,
    required this.diasPeriodo,
    required this.t,
  });

  Color _colorCelda(double pct, bool esOscuro) {
    if (pct <= 0) {
      return esOscuro ? AppTheme.negroCarbon : AppTheme.arenaCalida;
    }
    if (pct < 40) {
      return esOscuro ? const Color(0xFF064E3B) : const Color(0xFFA7F3D0);
    }
    if (pct < 75) {
      return esOscuro ? const Color(0xFF059669) : const Color(0xFF34D399);
    }
    if (pct < 100) return AppTheme.neonMenta;
    return AppTheme.neonLima;
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final Color textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;

    return HoverGlowCard(
      padding: const EdgeInsets.all(14),
      glowColor: AppTheme.neonVerde,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                t.mapaConsistencia(diasPeriodo),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: esOscuro
                          ? AppTheme.textoClaro
                          : AppTheme.textoOscuro,
                    ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t.menos,
                    style: TextStyle(fontSize: 10.5, color: textoSec),
                  ),
                  const SizedBox(width: 4),
                  _LegendDot(
                    color:
                        esOscuro ? AppTheme.negroCarbon : AppTheme.arenaCalida,
                  ),
                  _LegendDot(
                    color: esOscuro
                        ? const Color(0xFF064E3B)
                        : const Color(0xFFA7F3D0),
                  ),
                  _LegendDot(
                    color: esOscuro
                        ? const Color(0xFF059669)
                        : const Color(0xFF34D399),
                  ),
                  const _LegendDot(color: AppTheme.neonMenta),
                  const _LegendDot(color: AppTheme.neonLima),
                  const SizedBox(width: 4),
                  Text(
                    t.mas,
                    style: TextStyle(fontSize: 10.5, color: textoSec),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: List.generate(puntos.length, (index) {
              final p = puntos[index];
              final pct = p.porcentaje.clamp(0.0, 100.0);
              final esHoy = index == puntos.length - 1;
              return Tooltip(
                message:
                    '${p.fechaIso}: ${p.completados}/${p.programados} (${pct.round()}%)',
                child: Container(
                  width: diasPeriodo <= 7 ? 24 : 18,
                  height: diasPeriodo <= 7 ? 24 : 18,
                  decoration: BoxDecoration(
                    color: _colorCelda(pct, esOscuro),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: esHoy
                          ? (esOscuro
                              ? AppTheme.neonVerde
                              : AppTheme.verdeBosque)
                          : (esOscuro
                              ? AppTheme.bordeOscuroNeon
                              : AppTheme.bordeSuave.withValues(alpha: 0.7)),
                      width: esHoy ? 1.6 : 0.7,
                    ),
                    boxShadow: pct >= 100
                        ? [
                            BoxShadow(
                              color: AppTheme.neonVerde.withValues(alpha: 0.35),
                              blurRadius: 6,
                            ),
                          ]
                        : const [],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;

  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2.5),
        border: Border.all(color: AppTheme.bordeSuave, width: 0.5),
      ),
    );
  }
}

class _PodiumBadge extends StatelessWidget {
  final int posicion;

  const _PodiumBadge({required this.posicion});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final Color fondo;
    switch (posicion) {
      case 1:
        color = const Color(0xFFB45309);
        fondo = const Color(0xFFFEF3C7);
        break;
      case 2:
        color = const Color(0xFF475569);
        fondo = const Color(0xFFF1F5F9);
        break;
      default:
        color = const Color(0xFF9A3412);
        fondo = const Color(0xFFFFEDD5);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium, size: 14, color: color),
          const SizedBox(width: 2),
          Text(
            '#$posicion',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumenAdherenciaCard extends StatelessWidget {
  final bool esSemanal;
  final double porcentaje;
  final int completados;
  final int programados;
  final int diasPerfectos;
  final double promedioPorDia;
  final AppStrings t;

  const _ResumenAdherenciaCard({
    required this.esSemanal,
    required this.porcentaje,
    required this.completados,
    required this.programados,
    required this.diasPerfectos,
    required this.promedioPorDia,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final pctInt = porcentaje.round().clamp(0, 100);
    final valorRing = (porcentaje / 100).clamp(0.0, 1.0);

    final Color textoOsc =
        esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro;
    final Color textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;

    return HoverGlowCard(
      glowColor: AppTheme.neonVerde,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: esOscuro
            ? const [
                AppTheme.superficieOscura,
                AppTheme.superficieOscuraElevada,
              ]
            : [
                AppTheme.superficieClara,
                AppTheme.verdeSalvia.withValues(alpha: 0.55),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      esSemanal ? t.adherenciaSemanal : t.adherenciaMensual,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: textoSec,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$pctInt%',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: esOscuro
                                    ? AppTheme.neonVerde
                                    : AppTheme.verdeBosque,
                              ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.habitosCumplidos(completados, programados),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: textoSec),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 64,
                height: 64,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: valorRing),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (context, valorAnimado, _) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: valorAnimado,
                          strokeWidth: 6.5,
                          color: AppTheme.neonMenta,
                          backgroundColor: esOscuro
                              ? AppTheme.negroCarbon
                              : AppTheme.verdeSalvia,
                        ),
                        Icon(
                          Icons.eco_outlined,
                          color: esOscuro
                              ? AppTheme.neonVerde
                              : AppTheme.verdeBosque,
                          size: 22,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: esOscuro ? AppTheme.bordeOscuroNeon : AppTheme.bordeSuave,
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                t.diasPerfectosTexto(diasPerfectos),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: textoOsc,
                    ),
              ),
              Text(
                t.promedioDiaTexto(promedioPorDia),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: textoSec,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
