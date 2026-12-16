import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../services/stats_calculator.dart';
import '../theme/app_theme.dart';

/// Gráfico de barras interactivo de adherencia semanal/mensual con degradado neón (HU-20, RF-10).
class AdherenceBarChart extends StatelessWidget {
  final List<DailyAdherencePoint> puntos;
  final int diasPeriodo;

  const AdherenceBarChart({
    super.key,
    required this.puntos,
    required this.diasPeriodo,
  });

  LinearGradient _gradienteBarra(double porcentaje) {
    if (porcentaje >= 80) {
      return const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          Color(0xFF059669),
          Color(0xFF00E676),
          Color(0xFF39FF14),
        ],
      );
    }
    if (porcentaje >= 40) {
      return const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          Color(0xFF10B981),
          Color(0xFF34D399),
        ],
      );
    }
    return const LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        Color(0xFF6EE7B7),
        Color(0xFFA7F3D0),
      ],
    );
  }

  bool _mostrarEtiqueta30Dias(int index) {
    return index == 0 ||
        index == 5 ||
        index == 10 ||
        index == 15 ||
        index == 20 ||
        index == 25 ||
        index == puntos.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final esSemanal = diasPeriodo <= 7;
    final esOscuro = AppTheme.esOscuro(context);
    final Color gridColor =
        esOscuro ? AppTheme.bordeOscuroNeon : AppTheme.bordeSuave;
    final Color textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;
    final Color textoOsc =
        esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro;
    final Color backBarColor =
        esOscuro ? AppTheme.negroCarbon : AppTheme.arenaCalida;

    return LayoutBuilder(
      builder: (context, constraints) {
        final scrollHorizontal = !esSemanal && constraints.maxWidth < 460;
        final anchoBarra = esSemanal ? 18.0 : 10.0;

        final chart = BarChart(
          BarChartData(
            minY: 0,
            maxY: 100,
            alignment: BarChartAlignment.spaceAround,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 25,
              getDrawingHorizontalLine: (_) => FlLine(
                color: gridColor,
                strokeWidth: 1,
                dashArray: const [4, 4],
              ),
            ),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                tooltipBorderRadius: BorderRadius.circular(10),
                getTooltipColor: (_) => AppTheme.fondoObsidiana,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  if (groupIndex < 0 || groupIndex >= puntos.length) {
                    return null;
                  }
                  final p = puntos[groupIndex];
                  return BarTooltipItem(
                    '${p.fechaIso}\n${p.completados}/${p.programados} (${p.porcentaje.round()}%)',
                    const TextStyle(
                      color: AppTheme.neonVerde,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 50,
                  reservedSize: 36,
                  getTitlesWidget: (value, meta) {
                    if (value != 0 && value != 50 && value != 100) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      space: 6,
                      child: Text(
                        '${value.toInt()}%',
                        style: TextStyle(
                          fontSize: 11,
                          color: textoSec,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= puntos.length) {
                      return const SizedBox.shrink();
                    }
                    if (!esSemanal &&
                        !scrollHorizontal &&
                        !_mostrarEtiqueta30Dias(index)) {
                      return const SizedBox.shrink();
                    }
                    if (!esSemanal && scrollHorizontal && index % 3 != 0 && index != puntos.length - 1) {
                      return const SizedBox.shrink();
                    }
                    final punto = puntos[index];
                    final texto =
                        esSemanal ? punto.etiquetaDia : '${punto.fecha.day}';
                    final esHoy = index == puntos.length - 1;
                    return SideTitleWidget(
                      meta: meta,
                      space: 6,
                      child: Text(
                        texto,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: esHoy ? FontWeight.w800 : FontWeight.w600,
                          color: esHoy
                              ? (esOscuro
                                  ? AppTheme.neonVerde
                                  : const Color(0xFF047857))
                              : textoOsc,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: List.generate(puntos.length, (index) {
              final p = puntos[index];
              final pct = p.porcentaje.clamp(0.0, 100.0);
              final esHoy = index == puntos.length - 1;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: pct,
                    width: anchoBarra,
                    gradient: _gradienteBarra(pct),
                    borderSide: esHoy
                        ? const BorderSide(
                            color: AppTheme.neonMenta,
                            width: 1.4,
                          )
                        : BorderSide.none,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: 100,
                      color: backBarColor,
                    ),
                  ),
                ],
              );
            }),
          ),
        );

        if (scrollHorizontal) {
          final anchoContenido = math.max(
            constraints.maxWidth,
            puntos.length * 20.0,
          );
          return SizedBox(
            height: 190,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: anchoContenido,
                height: 190,
                child: chart,
              ),
            ),
          );
        }

        return SizedBox(height: 190, child: chart);
      },
    );
  }
}
