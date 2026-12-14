import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'animated_ui.dart';

/// Tarjeta de progreso diario del checklist con barra animada y brillo al completar (SRS Figura 4).
class ProgressSummaryCard extends StatelessWidget {
  final int completados;
  final int total;
  final double porcentaje;

  const ProgressSummaryCard({
    super.key,
    required this.completados,
    required this.total,
    required this.porcentaje,
  });

  @override
  Widget build(BuildContext context) {
    final valorClamped = porcentaje.clamp(0.0, 1.0);
    final porcentajeInt = (valorClamped * 100).round();
    final pendientes = total > completados ? total - completados : 0;
    final completo = total > 0 && pendientes == 0;

    final String mensaje;
    if (total == 0) {
      mensaje = 'Crea o programa un hábito para comenzar tu día.';
    } else if (completo) {
      mensaje = '¡Día perfecto! Completaste todos tus hábitos programados.';
    } else if (pendientes == 1) {
      mensaje = '¡Casi listo! Solo falta 1 hábito para completar tu día.';
    } else {
      mensaje = 'Avanza paso a paso: te quedan $pendientes hábitos hoy.';
    }

    return HoverGlowCard(
      glowColor: completo ? AppTheme.esmeralda : AppTheme.verdeBosque,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppTheme.superficieClara,
          AppTheme.verdeSalvia.withValues(alpha: completo ? 0.85 : 0.45),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppTheme.verdeBosque,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Progreso de hoy',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: completo ? AppTheme.verdeBosque : AppTheme.verdeSalvia,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: completo
                      ? [
                          BoxShadow(
                            color: AppTheme.esmeralda.withValues(alpha: 0.32),
                            blurRadius: 10,
                          ),
                        ]
                      : const [],
                ),
                child: Text(
                  '$porcentajeInt%',
                  style: TextStyle(
                    color: completo ? Colors.white : AppTheme.verdeBosque,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '$completados de $total hábitos',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textoOscuro,
                    ),
              ),
              if (total > 0)
                Text(
                  '$pendientes pendiente${pendientes == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textoSecundario,
                      ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: valorClamped),
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            builder: (context, valorAnimado, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: valorAnimado,
                  minHeight: 10,
                  color: completo ? AppTheme.esmeralda : AppTheme.verdeBosque,
                  backgroundColor: AppTheme.verdeSalvia,
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                size: 16,
                color: AppTheme.ambar,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  mensaje,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textoSecundario,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
