import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../services/stats_calculator.dart';
import '../theme/app_theme.dart';

/// Gráfico de barras interactivo de adherencia semanal/mensual con fl_chart (HU-20, RF-10).
class AdherenceBarChart extends StatelessWidget {
  final List<DailyAdherencePoint> puntos;
  final int diasPeriodo;

  const AdherenceBarChart({
    super.key,
    required this.puntos,
    required this.diasPeriodo,
  });

  Color _colorBarra(double porcentaje) {
    if (porcentaje >= 80) return AppTheme.verdeBosque;
    if (porcentaje >= 40) return AppTheme.esmeralda;
    return const Color(0xFF95B8A6);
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
    final anchoBarra = esSemanal ? 18.0 : 6.0;

    return SizedBox(
      height: 190,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: 100,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 25,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppTheme.bordeSuave,
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              tooltipBorderRadius: BorderRadius.circular(10),
              getTooltipColor: (_) => AppTheme.verdeBosque,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                if (groupIndex < 0 || groupIndex >= puntos.length) return null;
                final p = puntos[groupIndex];
                return BarTooltipItem(
                  '${p.fechaIso}\n${p.completados}/${p.programados} (${p.porcentaje.round()}%)',
                  const TextStyle(
                    color: Colors.white,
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
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textoSecundario,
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
                  if (!esSemanal && !_mostrarEtiqueta30Dias(index)) {
                    return const SizedBox.shrink();
                  }
                  final punto = puntos[index];
                  final texto =
                      esSemanal ? punto.etiquetaDia : '${punto.fecha.day}';
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(
                      texto,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textoOscuro,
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
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: pct,
                  width: anchoBarra,
                  color: _colorBarra(pct),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: 100,
                    color: AppTheme.arenaCalida,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
