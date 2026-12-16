import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import 'animated_ui.dart';

/// Tarjeta de progreso diario con anillo neón animado, i18n y modo oscuro (SRS Figura 4).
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
    final t = context.watch<SettingsProvider>().textos;
    final esOscuro = AppTheme.esOscuro(context);
    final valorClamped = porcentaje.clamp(0.0, 1.0);
    final porcentajeInt = (valorClamped * 100).round();
    final pendientes = total > completados ? total - completados : 0;
    final completo = total > 0 && pendientes == 0;

    final mensaje = t.mensajeProgreso(total, pendientes, completo);

    final List<Color> gradientColors;
    if (esOscuro) {
      gradientColors = completo
          ? const [Color(0xFF0B2418), Color(0xFF123624)]
          : const [AppTheme.superficieOscura, AppTheme.superficieOscuraElevada];
    } else {
      gradientColors = completo
          ? const [Color(0xFFF0FDF4), Color(0xFFDCFCE7)]
          : [
              AppTheme.superficieClara,
              AppTheme.verdeSalvia.withValues(alpha: 0.65),
            ];
    }

    return HoverGlowCard(
      glowColor: completo ? AppTheme.neonVerde : AppTheme.neonMenta,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradientColors,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _NeonProgressRing(
                progreso: valorClamped,
                porcentajeInt: porcentajeInt,
                completo: completo,
                esOscuro: esOscuro,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          t.progresoDeHoy,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: esOscuro
                                        ? AppTheme.textoSecundarioOscuro
                                        : AppTheme.textoSecundario,
                                  ),
                        ),
                        if (completo)
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.85, end: 1.0),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) {
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF00C853),
                                    Color(0xFF00E676),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.neonVerde
                                        .withValues(alpha: 0.35),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    size: 12,
                                    color: AppTheme.fondoObsidiana,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    t.completoBadge,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.fondoObsidiana,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.conteoHabitosHoy(completados, total),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: esOscuro
                                ? AppTheme.textoClaro
                                : AppTheme.textoOscuro,
                          ),
                    ),
                    if (total > 0 && !completo) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: esOscuro
                              ? AppTheme.neonVerde.withValues(alpha: 0.14)
                              : AppTheme.verdeSalvia,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          t.pendientesTexto(pendientes),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: esOscuro
                                ? AppTheme.neonVerde
                                : AppTheme.verdeBosque,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: esOscuro
                  ? AppTheme.negroCarbon.withValues(alpha: 0.72)
                  : Colors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: completo
                    ? AppTheme.neonMenta.withValues(alpha: 0.55)
                    : (esOscuro
                        ? AppTheme.bordeOscuroNeon
                        : AppTheme.bordeSuave.withValues(alpha: 0.7)),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  completo ? Icons.celebration_outlined : Icons.lightbulb_outline,
                  size: 16,
                  color: completo
                      ? (esOscuro ? AppTheme.neonVerde : const Color(0xFF059669))
                      : const Color(0xFFFBBF24),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mensaje,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: esOscuro
                              ? AppTheme.textoSecundarioOscuro
                              : AppTheme.textoSecundario,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonProgressRing extends StatelessWidget {
  final double progreso;
  final int porcentajeInt;
  final bool completo;
  final bool esOscuro;

  const _NeonProgressRing({
    required this.progreso,
    required this.porcentajeInt,
    required this.completo,
    required this.esOscuro,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 78,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progreso),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        builder: (context, valorAnimado, _) {
          return CustomPaint(
            painter: _NeonRingPainter(
              progress: valorAnimado,
              completo: completo,
              trackColor: esOscuro
                  ? AppTheme.superficieOscuraElevada
                  : AppTheme.verdeSalvia,
            ),
            child: Center(
              child: Text(
                '$porcentajeInt%',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: esOscuro
                      ? AppTheme.neonVerde
                      : (completo
                          ? const Color(0xFF047857)
                          : AppTheme.verdeBosque),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NeonRingPainter extends CustomPainter {
  final double progress;
  final bool completo;
  final Color trackColor;

  const _NeonRingPainter({
    required this.progress,
    required this.completo,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 8.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    const startAngle = -math.pi / 2;

    final glowPaint = Paint()
      ..color = (completo ? AppTheme.neonLima : AppTheme.neonVerde)
          .withValues(alpha: completo ? 0.42 : 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawArc(rect, startAngle, sweep, false, glowPaint);

    final gradient = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + 2 * math.pi,
      colors: const [
        Color(0xFF00C853),
        Color(0xFF00FF87),
        Color(0xFF39FF14),
        Color(0xFF00C853),
      ],
      transform: const GradientRotation(-math.pi / 2),
    );

    final arcPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _NeonRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.completo != completo ||
        oldDelegate.trackColor != trackColor;
  }
}
