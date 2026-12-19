import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';
import '../services/streak_milestone.dart';
import '../theme/app_theme.dart';

/// Fondo cyber-botánico vibrante en verde neón sobre obsidiana profunda.
class OrganicGlowBackground extends StatelessWidget {
  final Widget child;

  const OrganicGlowBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF020C08),
                Color(0xFF041B11),
                Color(0xFF06291A),
                Color(0xFF020A07),
              ],
              stops: [0.0, 0.34, 0.70, 1.0],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 400.0;
            final alto = constraints.maxHeight.isFinite
                ? constraints.maxHeight
                : 700.0;
            final base = math.max(ancho, alto);

            return IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Foco principal verde neón eléctrico arriba a la derecha
                  Positioned(
                    top: -base * 0.16,
                    right: -base * 0.12,
                    child: Container(
                      width: base * 0.72,
                      height: base * 0.72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF00FF87).withValues(alpha: 0.42),
                            const Color(0xFF00E676).withValues(alpha: 0.18),
                            const Color(0xFF059669).withValues(alpha: 0.06),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.36, 0.68, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Foco verde lima neón abajo a la izquierda
                  Positioned(
                    bottom: -base * 0.18,
                    left: -base * 0.14,
                    child: Container(
                      width: base * 0.74,
                      height: base * 0.74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF39FF14).withValues(alpha: 0.26),
                            const Color(0xFF00FF87).withValues(alpha: 0.14),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.44, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Foco cyber-menta central lateral
                  Positioned(
                    top: alto * 0.34,
                    left: -base * 0.22,
                    child: Container(
                      width: base * 0.56,
                      height: base * 0.56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF00F5A0).withValues(alpha: 0.24),
                            const Color(0xFF10B981).withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.52, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Destello inferior derecho para equilibrar la composición
                  Positioned(
                    bottom: alto * 0.12,
                    right: -base * 0.18,
                    child: Container(
                      width: base * 0.46,
                      height: base * 0.46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF00FF87).withValues(alpha: 0.20),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: CustomPaint(
                      size: Size(ancho, alto),
                      painter: _NeonCyberBotanicalPainter(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        child,
      ],
    );
  }
}

class _NeonCyberBotanicalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Matriz sutil de puntos neón que aporta textura moderna sin distraer
    final dotPaint = Paint()..style = PaintingStyle.fill;
    const spacing = 36.0;
    for (double x = 18; x < w; x += spacing) {
      for (double y = 18; y < h; y += spacing) {
        final distCenter = ((x / math.max(w, 1) - 0.5).abs() +
                (y / math.max(h, 1) - 0.5).abs())
            .clamp(0.0, 1.0);
        final alpha = (0.04 + (1 - distCenter) * 0.08).clamp(0.03, 0.12);
        dotPaint.color = const Color(0xFF00FF87).withValues(alpha: alpha);
        canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
      }
    }

    // Ondas translúcidas oscuras y neón en los extremos
    final waveTop = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.18)
      ..cubicTo(
        w * 0.70,
        h * 0.26,
        w * 0.36,
        h * 0.05,
        0,
        h * 0.19,
      )
      ..close();
    canvas.drawPath(
      waveTop,
      Paint()
        ..color = const Color(0xFF00FF87).withValues(alpha: 0.07)
        ..style = PaintingStyle.fill,
    );

    final waveBottom = Path()
      ..moveTo(0, h * 0.84)
      ..cubicTo(
        w * 0.30,
        h * 0.74,
        w * 0.64,
        h * 0.94,
        w,
        h * 0.78,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      waveBottom,
      Paint()
        ..color = const Color(0xFF010805).withValues(alpha: 0.55)
        ..style = PaintingStyle.fill,
    );

    // Cintas energéticas neón en doble pase (halo difuminado + núcleo brillante)
    void drawNeonRibbon(Path path, Color glowColor, Color coreColor,
        double coreWidth) {
      final glowPaint = Paint()
        ..color = glowColor.withValues(alpha: 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = coreWidth * 4.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
      canvas.drawPath(path, glowPaint);

      final corePaint = Paint()
        ..color = coreColor.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = coreWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, corePaint);
    }

    final ribbonTop = Path()
      ..moveTo(-w * 0.06, h * 0.22)
      ..cubicTo(
        w * 0.28,
        h * 0.09,
        w * 0.66,
        h * 0.31,
        w * 1.06,
        h * 0.13,
      );
    drawNeonRibbon(
      ribbonTop,
      const Color(0xFF00FF87),
      const Color(0xFFB9FFDA),
      1.6,
    );

    final ribbonMid = Path()
      ..moveTo(-w * 0.06, h * 0.54)
      ..cubicTo(
        w * 0.32,
        h * 0.45,
        w * 0.68,
        h * 0.63,
        w * 1.06,
        h * 0.48,
      );
    drawNeonRibbon(
      ribbonMid,
      const Color(0xFF00E676),
      const Color(0xFF7CFFB2),
      1.1,
    );

    final ribbonBottom = Path()
      ..moveTo(-w * 0.06, h * 0.79)
      ..cubicTo(
        w * 0.35,
        h * 0.90,
        w * 0.70,
        h * 0.69,
        w * 1.06,
        h * 0.83,
      );
    drawNeonRibbon(
      ribbonBottom,
      const Color(0xFF39FF14),
      const Color(0xFFA7FFEB),
      1.5,
    );

    // Orbes luminosos bokeh
    void drawNeonOrb(Offset center, double r, Color color) {
      canvas.drawCircle(
        center,
        r * 2.8,
        Paint()
          ..color = color.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawCircle(
        center,
        r * 1.4,
        Paint()..color = color.withValues(alpha: 0.30),
      );
      canvas.drawCircle(
        center,
        r * 0.65,
        Paint()..color = const Color(0xFFE6FFF2).withValues(alpha: 0.85),
      );
    }

    drawNeonOrb(Offset(w * 0.12, h * 0.16), 5.5, const Color(0xFF00FF87));
    drawNeonOrb(Offset(w * 0.88, h * 0.24), 7.5, const Color(0xFF39FF14));
    drawNeonOrb(Offset(w * 0.16, h * 0.73), 6.5, const Color(0xFF00F5A0));
    drawNeonOrb(Offset(w * 0.84, h * 0.84), 4.5, const Color(0xFF00FF87));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Entrada suave con desvanecimiento y desplazamiento vertical finito.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 12,
  });

  @override
  Widget build(BuildContext context) {
    final totalMs = 280 + delayMs.clamp(0, 400);
    final startFrac = delayMs == 0 ? 0.0 : (delayMs / totalMs).clamp(0.0, 0.7);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(startFrac, 1.0, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, valor, child) {
        return Opacity(
          opacity: valor,
          child: Transform.translate(
            offset: Offset(0, (1 - valor) * offsetY),
            child: child,
          ),
        );
      },
    );
  }
}

/// Tarjeta interactiva con elevación, escala sutil e iluminación neón al pasar el cursor.
class HoverGlowCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final Color? glowColor;
  final VoidCallback? onTap;
  final double borderRadius;

  const HoverGlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.gradient,
    this.glowColor,
    this.onTap,
    this.borderRadius = 18,
  });

  @override
  State<HoverGlowCard> createState() => _HoverGlowCardState();
}

class _HoverGlowCardState extends State<HoverGlowCard> {
  bool _hover = false;
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final halo = widget.glowColor ?? AppTheme.neonVerde;
    final escala = _presionado ? 0.992 : (_hover ? 1.01 : 1.0);
    final colorDefecto = esOscuro
        ? AppTheme.superficieOscura.withValues(alpha: 0.94)
        : Colors.white.withValues(alpha: 0.97);
    final bordeDefecto = esOscuro
        ? AppTheme.neonVerde.withValues(alpha: 0.28)
        : Colors.white.withValues(alpha: 0.76);

    final Widget contenido = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: widget.gradient == null ? (widget.color ?? colorDefecto) : null,
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: _hover
              ? AppTheme.neonVerde.withValues(alpha: 0.90)
              : bordeDefecto,
          width: _hover ? 1.6 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: _hover
                ? halo.withValues(alpha: 0.36)
                : Colors.black.withValues(alpha: 0.28),
            blurRadius: _hover ? 28 : 18,
            spreadRadius: _hover ? 1.5 : 0,
            offset: Offset(0, _hover ? 10 : 6),
          ),
          if (_hover)
            BoxShadow(
              color: AppTheme.neonVerde.withValues(alpha: 0.20),
              blurRadius: 14,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        clipBehavior: Clip.antiAlias,
        child: widget.onTap != null
            ? InkWell(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                onTap: widget.onTap,
                onTapDown: (_) => setState(() => _presionado = true),
                onTapUp: (_) => setState(() => _presionado = false),
                onTapCancel: () => setState(() => _presionado = false),
                child: Padding(
                  padding: widget.padding,
                  child: widget.child,
                ),
              )
            : Padding(
                padding: widget.padding,
                child: widget.child,
              ),
      ),
    );

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _presionado = false;
      }),
      child: AnimatedScale(
        scale: escala,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: contenido,
      ),
    );
  }
}

/// Envoltorio luminoso con escala al pasar el cursor o pulsar botones principales.
class GlowButtonWrapper extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double borderRadius;

  const GlowButtonWrapper({
    super.key,
    required this.child,
    this.glowColor = AppTheme.neonVerde,
    this.borderRadius = 14,
  });

  @override
  State<GlowButtonWrapper> createState() => _GlowButtonWrapperState();
}

class _GlowButtonWrapperState extends State<GlowButtonWrapper> {
  bool _hover = false;
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    final escala = _presionado ? 0.985 : (_hover ? 1.015 : 1.0);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _presionado = false;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _presionado = true),
        onPointerUp: (_) => setState(() => _presionado = false),
        onPointerCancel: (_) => setState(() => _presionado = false),
        child: AnimatedScale(
          scale: escala,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: [
                BoxShadow(
                  color: widget.glowColor.withValues(alpha: _hover ? 0.42 : 0.16),
                  blurRadius: _hover ? 22 : 12,
                  spreadRadius: _hover ? 1 : 0,
                  offset: Offset(0, _hover ? 6 : 3),
                ),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Botón tipo píldora con transición suave e iluminación neón al pasar el cursor.
class HoverPillButton extends StatefulWidget {
  final String etiqueta;
  final bool activo;
  final VoidCallback onTap;

  const HoverPillButton({
    super.key,
    required this.etiqueta,
    required this.activo,
    required this.onTap,
  });

  @override
  State<HoverPillButton> createState() => _HoverPillButtonState();
}

class _HoverPillButtonState extends State<HoverPillButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final Color fondo;
    if (widget.activo) {
      fondo = esOscuro ? AppTheme.neonVerde : Colors.white;
    } else if (_hover) {
      fondo = AppTheme.neonVerde.withValues(alpha: 0.16);
    } else {
      fondo = Colors.transparent;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(24),
              boxShadow: widget.activo
                  ? [
                      BoxShadow(
                        color: AppTheme.neonVerde.withValues(
                          alpha: _hover ? 0.48 : 0.28,
                        ),
                        blurRadius: _hover ? 18 : 12,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const [],
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: widget.activo
                    ? AppTheme.fondoObsidiana
                    : (_hover ? Colors.white : const Color(0xFFD1FAE5)),
              ),
              child: Text(
                widget.etiqueta,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Esqueleto de carga elegante y finito para listas de hábitos.
class HabitListSkeleton extends StatelessWidget {
  const HabitListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.35, end: 0.90),
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
      builder: (context, opacidad, _) {
        return Opacity(
          opacity: opacidad,
          child: Column(
            children: List.generate(3, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.neonVerde.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.neonVerde.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 14,
                            width: index == 1 ? 140 : 180,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 10,
                            width: 110,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.neonVerde.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Overlay breve y saltable al iniciar sesión que saluda al usuario por su nombre en 3 idiomas.
class WelcomeGreetingOverlay extends StatefulWidget {
  final String nombre;
  final String hintToca;
  final VoidCallback onFinish;

  const WelcomeGreetingOverlay({
    super.key,
    required this.nombre,
    required this.hintToca,
    required this.onFinish,
  });

  @override
  State<WelcomeGreetingOverlay> createState() => _WelcomeGreetingOverlayState();
}

class _WelcomeGreetingOverlayState extends State<WelcomeGreetingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _cerrado = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _finalizar();
      }
    });
    _controller.forward();
  }

  void _finalizar() {
    if (_cerrado) return;
    _cerrado = true;
    widget.onFinish();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finalizar,
      child: Material(
        color: Colors.transparent,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;

            final double opacidadGlobal;
            if (t < 0.12) {
              opacidadGlobal = (t / 0.12).clamp(0.0, 1.0);
            } else if (t > 0.88) {
              opacidadGlobal = ((1.0 - t) / 0.12).clamp(0.0, 1.0);
            } else {
              opacidadGlobal = 1.0;
            }

            final int paso;
            if (t < 0.34) {
              paso = 0;
            } else if (t < 0.67) {
              paso = 1;
            } else {
              paso = 2;
            }

            final String saludo;
            final String idioma;
            switch (paso) {
              case 1:
                saludo = 'Hello, ${widget.nombre}!';
                idioma = 'English';
                break;
              case 2:
                saludo = 'Bonjour, ${widget.nombre}!';
                idioma = 'Français';
                break;
              case 0:
              default:
                saludo = '¡Hola, ${widget.nombre}!';
                idioma = 'Español';
            }

            return Opacity(
              opacity: opacidadGlobal,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  color: const Color(0xFF020C08).withValues(alpha: 0.86),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 30,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF071A12).withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppTheme.neonVerde.withValues(alpha: 0.55),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonVerde.withValues(alpha: 0.30),
                            blurRadius: 36,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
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
                                  color:
                                      AppTheme.neonVerde.withValues(alpha: 0.50),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.eco_outlined,
                              size: 34,
                              color: AppTheme.fondoObsidiana,
                            ),
                          ),
                          const SizedBox(height: 18),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Column(
                              key: ValueKey<int>(paso),
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.neonVerde
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppTheme.neonVerde
                                          .withValues(alpha: 0.40),
                                    ),
                                  ),
                                  child: Text(
                                    idioma,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.neonVerde,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  saludo,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: t,
                              minHeight: 4,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.12),
                              color: AppTheme.neonVerde,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.hintToca,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Evento genérico de aviso rectangular neón mostrado en la esquina inferior derecha.
class AppToastEvent {
  final String badge;
  final String titulo;
  final String mensaje;
  final String? detalle;
  final IconData detalleIcon;
  final IconData icon;
  final Color acento;
  final Duration duracion;

  const AppToastEvent({
    required this.badge,
    required this.titulo,
    required this.mensaje,
    this.detalle,
    this.detalleIcon = Icons.alternate_email_rounded,
    this.icon = Icons.check_circle_rounded,
    this.acento = AppTheme.neonVerde,
    this.duracion = const Duration(seconds: 6),
  });
}

/// Contenedor global que muestra avisos rectangulares neón en la esquina inferior derecha.
class GlobalReminderToastHost extends StatefulWidget {
  final Widget child;

  static final StreamController<AppToastEvent> _avisosController =
      StreamController<AppToastEvent>.broadcast();

  static void mostrarAviso({
    required String badge,
    required String titulo,
    required String mensaje,
    String? detalle,
    IconData detalleIcon = Icons.alternate_email_rounded,
    IconData icon = Icons.check_circle_rounded,
    Color acento = AppTheme.neonVerde,
    Duration duracion = const Duration(seconds: 6),
  }) {
    if (_avisosController.isClosed) return;
    _avisosController.add(
      AppToastEvent(
        badge: badge,
        titulo: titulo,
        mensaje: mensaje,
        detalle: detalle,
        detalleIcon: detalleIcon,
        icon: icon,
        acento: acento,
        duracion: duracion,
      ),
    );
  }

  const GlobalReminderToastHost({
    super.key,
    required this.child,
  });

  @override
  State<GlobalReminderToastHost> createState() =>
      _GlobalReminderToastHostState();
}

class _GlobalReminderToastHostState extends State<GlobalReminderToastHost> {
  StreamSubscription<HabitReminderEvent>? _sub;
  StreamSubscription<AppToastEvent>? _avisoSub;
  HabitReminderEvent? _eventoActual;
  AppToastEvent? _avisoActual;
  int _toastKey = 0;

  @override
  void initState() {
    super.initState();
    _sub = NotificationService.instance.recordatoriosEnVivo.listen((evento) {
      if (!mounted) return;
      setState(() {
        _eventoActual = evento;
        _avisoActual = null;
        _toastKey++;
      });
    });
    _avisoSub = GlobalReminderToastHost._avisosController.stream.listen((aviso) {
      if (!mounted) return;
      setState(() {
        _avisoActual = aviso;
        _eventoActual = null;
        _toastKey++;
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _avisoSub?.cancel();
    super.dispose();
  }

  void _cerrarToast() {
    if (!mounted) return;
    setState(() {
      _eventoActual = null;
      _avisoActual = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    final esAngosto = ancho < 420;
    final mostrarToast = _eventoActual != null || _avisoActual != null;

    return Stack(
      children: [
        widget.child,
        if (mostrarToast)
          Positioned(
            right: 16,
            bottom: 20,
            left: esAngosto ? 16 : null,
            child: SafeArea(
              top: false,
              left: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Material(
                  type: MaterialType.transparency,
                  child: _avisoActual != null
                      ? _AppToastCard(
                          key: ValueKey<int>(_toastKey),
                          aviso: _avisoActual!,
                          onDismiss: _cerrarToast,
                        )
                      : _ReminderToastCard(
                          key: ValueKey<int>(_toastKey),
                          evento: _eventoActual!,
                          onDismiss: _cerrarToast,
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AppToastCard extends StatefulWidget {
  final AppToastEvent aviso;
  final VoidCallback onDismiss;

  const _AppToastCard({
    super.key,
    required this.aviso,
    required this.onDismiss,
  });

  @override
  State<_AppToastCard> createState() => _AppToastCardState();
}

class _AppToastCardState extends State<_AppToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _cerrado = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.aviso.duracion,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _cerrar();
      }
    });
    _controller.forward();
  }

  void _cerrar() {
    if (_cerrado) return;
    _cerrado = true;
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aviso = widget.aviso;
    final acento = aviso.acento;
    final esVerde = acento == AppTheme.neonVerde;
    final tieneDetalle =
        aviso.detalle != null && aviso.detalle!.trim().isNotEmpty;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final v = _controller.value;
        final double opacidad;
        final double offsetY;
        if (v < 0.06) {
          final p = Curves.easeOutCubic.transform((v / 0.06).clamp(0.0, 1.0));
          opacidad = p;
          offsetY = (1 - p) * 24;
        } else if (v > 0.94) {
          final p = ((1.0 - v) / 0.06).clamp(0.0, 1.0);
          opacidad = p;
          offsetY = (1 - p) * 16;
        } else {
          opacidad = 1.0;
          offsetY = 0.0;
        }

        return Opacity(
          opacity: opacidad,
          child: Transform.translate(
            offset: Offset(0, offsetY),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF071C13).withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: acento.withValues(alpha: 0.80),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: acento.withValues(alpha: 0.34),
                        blurRadius: 28,
                        spreadRadius: 1,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: esVerde
                                    ? const [
                                        AppTheme.neonVerde,
                                        Color(0xFF00C853),
                                      ]
                                    : [
                                        const Color(0xFFF87171),
                                        acento,
                                      ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: acento.withValues(alpha: 0.48),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: Icon(
                              aviso.icon,
                              color: esVerde
                                  ? AppTheme.fondoObsidiana
                                  : Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: acento.withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color:
                                                acento.withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Text(
                                          aviso.badge,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.6,
                                            color: acento,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: _cerrar,
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: Color(0xFFA7F3D0),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  aviso.titulo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  aviso.mensaje,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: Colors.white.withValues(alpha: 0.80),
                                  ),
                                ),
                                if (tieneDetalle) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          aviso.detalleIcon,
                                          size: 12,
                                          color: const Color(0xFFD1FAE5),
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            aviso.detalle!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFFD1FAE5),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (1.0 - v).clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          color: acento,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReminderToastCard extends StatefulWidget {
  final HabitReminderEvent evento;
  final VoidCallback onDismiss;

  const _ReminderToastCard({
    super.key,
    required this.evento,
    required this.onDismiss,
  });

  @override
  State<_ReminderToastCard> createState() => _ReminderToastCardState();
}

class _ReminderToastCardState extends State<_ReminderToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _cerrado = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _cerrar();
      }
    });
    _controller.forward();
  }

  void _cerrar() {
    if (_cerrado) return;
    _cerrado = true;
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<SettingsProvider>().textos;
    final evento = widget.evento;
    final tieneCategoria = HabitModelCheck.esCategoriaConocida(evento.categoria);
    final colorCat = tieneCategoria
        ? AppTheme.colorCategoria(evento.categoria)
        : AppTheme.neonVerde;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final v = _controller.value;
        final double opacidad;
        final double offsetY;
        if (v < 0.06) {
          final p = Curves.easeOutCubic.transform((v / 0.06).clamp(0.0, 1.0));
          opacidad = p;
          offsetY = (1 - p) * 24;
        } else if (v > 0.94) {
          final p = ((1.0 - v) / 0.06).clamp(0.0, 1.0);
          opacidad = p;
          offsetY = (1 - p) * 16;
        } else {
          opacidad = 1.0;
          offsetY = 0.0;
        }

        return Opacity(
          opacity: opacidad,
          child: Transform.translate(
            offset: Offset(0, offsetY),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF071C13).withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.neonVerde.withValues(alpha: 0.80),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonVerde.withValues(alpha: 0.34),
                        blurRadius: 28,
                        spreadRadius: 1,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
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
                                      .withValues(alpha: 0.48),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.notifications_active_rounded,
                              color: AppTheme.fondoObsidiana,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.neonVerde
                                                  .withValues(alpha: 0.16),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: AppTheme.neonVerde
                                                    .withValues(alpha: 0.45),
                                              ),
                                            ),
                                            child: Text(
                                              t.recordatorioBadge,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.6,
                                                color: AppTheme.neonVerde,
                                              ),
                                            ),
                                          ),
                                          if (evento.hora.isNotEmpty)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withValues(alpha: 0.10),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.schedule_rounded,
                                                    size: 11,
                                                    color: Color(0xFFD1FAE5),
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    evento.hora,
                                                    style: const TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Color(0xFFD1FAE5),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: _cerrar,
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: Color(0xFFA7F3D0),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  evento.titulo,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  t.recordatorioTarjetaSub,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                                if (tieneCategoria) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        AppTheme.iconoCategoria(
                                            evento.categoria),
                                        size: 13,
                                        color: colorCat,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        t.traducirCategoria(evento.categoria),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFA7F3D0),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (1.0 - v).clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          color: AppTheme.neonVerde,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Celebración breve tipo TikTok al alcanzar un hito de racha (10, 100, 200, 300...).
class StreakMilestoneOverlay extends StatefulWidget {
  final StreakMilestoneEvent evento;
  final AppStrings t;
  final VoidCallback onFinish;

  const StreakMilestoneOverlay({
    super.key,
    required this.evento,
    required this.t,
    required this.onFinish,
  });

  @override
  State<StreakMilestoneOverlay> createState() => _StreakMilestoneOverlayState();
}

class _StreakMilestoneOverlayState extends State<StreakMilestoneOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _cerrado = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _cerrar();
        }
      })
      ..forward();
  }

  void _cerrar() {
    if (_cerrado) return;
    _cerrado = true;
    _ctrl.stop();
    widget.onFinish();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = AppTheme.esOscuro(context);
    final estilo = widget.evento.estilo;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final v = _ctrl.value;
        final opacidad = v < 0.10
            ? (v / 0.10)
            : (v > 0.85 ? ((1.0 - v) / 0.15).clamp(0.0, 1.0) : 1.0);
        final popT = (v / 0.22).clamp(0.0, 1.0);
        final escala = 0.78 + 0.22 * Curves.elasticOut.transform(popT);
        final burstT = (v / 0.55).clamp(0.0, 1.0);
        final countT = Curves.easeOutCubic.transform((v / 0.42).clamp(0.0, 1.0));
        final numeroVisible = (widget.evento.racha * countT)
            .round()
            .clamp(1, widget.evento.racha);

        return Positioned.fill(
          child: Opacity(
            opacity: opacidad,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _cerrar,
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.46),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Transform.scale(
                      scale: escala,
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 330),
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                          decoration: BoxDecoration(
                            color: esOscuro
                                ? AppTheme.superficieOscura
                                : Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: estilo.primario.withValues(alpha: 0.85),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: estilo.primario.withValues(alpha: 0.42),
                                blurRadius: 34,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 120,
                                height: 108,
                                child: CustomPaint(
                                  painter: _StreakBurstPainter(
                                    progreso: burstT,
                                    primario: estilo.primario,
                                    secundario: estilo.secundario,
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 74,
                                      height: 74,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            estilo.primario,
                                            estilo.secundario,
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: estilo.primario
                                                .withValues(alpha: 0.48),
                                            blurRadius: 18,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.local_fire_department_rounded,
                                        color: Colors.white,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.t.hitoRachaTitulo,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                  color: estilo.primario,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.t.hitoRachaDias(numeroVisible),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: esOscuro
                                      ? AppTheme.textoClaro
                                      : AppTheme.textoOscuro,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.evento.titulo,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: esOscuro
                                      ? AppTheme.textoSecundarioOscuro
                                      : AppTheme.textoSecundario,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.t.tocaParaContinuar,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: esOscuro
                                      ? AppTheme.textoSecundarioOscuro
                                          .withValues(alpha: 0.85)
                                      : AppTheme.textoSecundario
                                          .withValues(alpha: 0.85),
                                ),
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
          ),
        );
      },
    );
  }
}

class _StreakBurstPainter extends CustomPainter {
  final double progreso;
  final Color primario;
  final Color secundario;

  const _StreakBurstPainter({
    required this.progreso,
    required this.primario,
    required this.secundario,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progreso <= 0 || progreso >= 1) return;
    final centro = Offset(size.width / 2, size.height / 2);
    final alpha = (1.0 - progreso).clamp(0.0, 1.0);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * (1.0 - progreso * 0.5)
      ..color = primario.withValues(alpha: alpha * 0.65);
    canvas.drawCircle(centro, 28 + progreso * 34, ringPaint);

    const particulas = 12;
    for (int i = 0; i < particulas; i++) {
      final angulo = (i / particulas) * math.pi * 2;
      final distancia = 32 + Curves.easeOutCubic.transform(progreso) * 28;
      final p = Offset(
        centro.dx + math.cos(angulo) * distancia,
        centro.dy + math.sin(angulo) * distancia,
      );
      final radio = (1.0 - progreso * 0.65) * (i.isEven ? 4.0 : 2.8);
      final paint = Paint()
        ..color = (i.isEven ? primario : secundario).withValues(alpha: alpha);
      canvas.drawCircle(p, radio, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StreakBurstPainter oldDelegate) {
    return oldDelegate.progreso != progreso ||
        oldDelegate.primario != primario ||
        oldDelegate.secundario != secundario;
  }
}

class HabitModelCheck {
  static bool esCategoriaConocida(String categoria) {
    return categoria == 'Hidratación' ||
        categoria == 'Ejercicio' ||
        categoria == 'Alimentación' ||
        categoria == 'Sueño' ||
        categoria == 'Bienestar Mental';
  }
}
