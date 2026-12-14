import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/adherence_bar_chart.dart';

/// Tablero de Progreso y Estadísticas (HU-18 a HU-21, RF-10, CU-04).
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final habitProvider = context.watch<HabitProvider>();
    final dias = habitProvider.diasEstadisticas;
    final stats = habitProvider.estadisticas;
    final habitosOrdenados = List<HabitModel>.from(habitProvider.habitosActivos)
      ..sort((a, b) => b.mejorRacha.compareTo(a.mejorRacha));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          'Progreso y Estadísticas',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.textoOscuro,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Resumen de adherencia y rachas',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textoSecundario,
              ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppTheme.verdeSalvia,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              Expanded(
                child: _PeriodoPill(
                  etiqueta: 'Últimos 7 días',
                  activo: dias == 7,
                  onTap: () => habitProvider.cargarEstadisticas(dias: 7),
                ),
              ),
              Expanded(
                child: _PeriodoPill(
                  etiqueta: 'Últimos 30 días',
                  activo: dias == 30,
                  onTap: () => habitProvider.cargarEstadisticas(dias: 30),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (habitProvider.cargandoEstadisticas && stats == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          _ResumenAdherenciaCard(
            esSemanal: dias == 7,
            porcentaje: stats?.porcentajeGlobal ?? 0.0,
            completados: stats?.totalCompletados ?? 0,
            programados: stats?.totalProgramados ?? 0,
            diasPerfectos: stats?.diasPerfectos ?? 0,
            promedioPorDia: stats?.promedioCompletadosPorDia ?? 0.0,
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Cumplimiento por día',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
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
                          const Icon(
                            Icons.bar_chart_outlined,
                            size: 38,
                            color: AppTheme.esmeralda,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Aún no tienes registros en este periodo',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Marca tus hábitos diarios en Inicio para ver tu gráfico de progreso.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textoSecundario,
                                    ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Mejores Rachas por Hábito',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.verdeSalvia,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${habitosOrdenados.length} activos',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.verdeBosque,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (habitosOrdenados.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Crea hábitos para comparar tus rachas.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textoSecundario,
                      ),
                ),
              ),
            )
          else
            ...habitosOrdenados.map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.verdeSalvia,
                          child: Icon(
                            AppTheme.iconoCategoria(h.categoria),
                            color: AppTheme.verdeBosque,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                h.titulo,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                h.categoria,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppTheme.textoSecundario),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    'Racha actual: ${h.rachaActual} días',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.ambar,
                                    ),
                                  ),
                                  Text(
                                    'Mejor racha: ${h.mejorRacha} días',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.verdeBosque,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _PeriodoPill extends StatelessWidget {
  final String etiqueta;
  final bool activo;
  final VoidCallback onTap;

  const _PeriodoPill({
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
              fontSize: 13,
              color: activo ? Colors.white : AppTheme.textoSecundario,
            ),
          ),
        ),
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

  const _ResumenAdherenciaCard({
    required this.esSemanal,
    required this.porcentaje,
    required this.completados,
    required this.programados,
    required this.diasPerfectos,
    required this.promedioPorDia,
  });

  @override
  Widget build(BuildContext context) {
    final pctInt = porcentaje.round().clamp(0, 100);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                        esSemanal ? 'Adherencia semanal' : 'Adherencia mensual',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textoSecundario,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$pctInt%',
                        style:
                            Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.verdeBosque,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$completados de $programados hábitos cumplidos',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textoSecundario,
                            ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: (porcentaje / 100).clamp(0.0, 1.0),
                        strokeWidth: 6,
                        color: AppTheme.verdeBosque,
                        backgroundColor: AppTheme.verdeSalvia,
                      ),
                      const Icon(
                        Icons.eco_outlined,
                        color: AppTheme.verdeBosque,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppTheme.bordeSuave),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  '$diasPerfectos días al 100%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textoOscuro,
                      ),
                ),
                Text(
                  'Promedio: ${promedioPorDia.toStringAsFixed(1)}/día',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textoSecundario,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
