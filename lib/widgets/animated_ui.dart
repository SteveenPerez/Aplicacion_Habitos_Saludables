import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Fondo orgánico profundo en tonos bosque esmeralda con halos aurora y ondas vectoriales.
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
                Color(0xFF0B231A),
                Color(0xFF154131),
                Color(0xFF1F5A43),
                Color(0xFF0E2C21),
              ],
              stops: [0.0, 0.38, 0.72, 1.0],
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
                  Positioned(
                    top: -base * 0.14,
                    right: -base * 0.10,
                    child: Container(
                      width: base * 0.65,
                      height: base * 0.65,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF34D399).withValues(alpha: 0.34),
                            const Color(0xFF10B981).withValues(alpha: 0.14),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -base * 0.16,
                    left: -base * 0.12,
                    child: Container(
                      width: base * 0.68,
                      height: base * 0.68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFF59E0B).withValues(alpha: 0.26),
                            const Color(0xFFD97706).withValues(alpha: 0.10),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: alto * 0.30,
                    left: -base * 0.20,
                    child: Container(
                      width: base * 0.52,
                      height: base * 0.52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF2E7D5B).withValues(alpha: 0.30),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: CustomPaint(
                      size: Size(ancho, alto),
                      painter: _OrganicBotanicalPainter(),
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

class _OrganicBotanicalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillBottom = Paint()
      ..color = const Color(0xFF071711).withValues(alpha: 0.38)
      ..style = PaintingStyle.fill;

    final waveBottom = Path()
      ..moveTo(0, h * 0.83)
      ..cubicTo(
        w * 0.28,
        h * 0.76,
        w * 0.62,
        h * 0.94,
        w,
        h * 0.79,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(waveBottom, fillBottom);

    final fillTop = Paint()
      ..color = const Color(0xFF34D399).withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final waveTop = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.17)
      ..cubicTo(
        w * 0.72,
        h * 0.24,
        w * 0.38,
        h * 0.06,
        0,
        h * 0.18,
      )
      ..close();
    canvas.drawPath(waveTop, fillTop);

    final contour1 = Paint()
      ..color = const Color(0xFF34D399).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final path1 = Path()
      ..moveTo(-w * 0.05, h * 0.22)
      ..cubicTo(
        w * 0.30,
        h * 0.11,
        w * 0.68,
        h * 0.30,
        w * 1.05,
        h * 0.15,
      );
    canvas.drawPath(path1, contour1);

    final contour2 = Paint()
      ..color = const Color(0xFF6EE7B7).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final path2 = Path()
      ..moveTo(-w * 0.05, h * 0.78)
      ..cubicTo(
        w * 0.35,
        h * 0.88,
        w * 0.70,
        h * 0.70,
        w * 1.05,
        h * 0.83,
      );
    canvas.drawPath(path2, contour2);

    void drawOrb(Offset center, double r, Color c) {
      canvas.drawCircle(
        center,
        r * 2.1,
        Paint()..color = c.withValues(alpha: 0.12),
      );
      canvas.drawCircle(
        center,
        r,
        Paint()..color = c.withValues(alpha: 0.34),
      );
    }

    drawOrb(Offset(w * 0.14, h * 0.16), 6, const Color(0xFF6EE7B7));
    drawOrb(Offset(w * 0.86, h * 0.28), 9, const Color(0xFF34D399));
    drawOrb(Offset(w * 0.18, h * 0.74), 8, const Color(0xFFFBBF24));
    drawOrb(Offset(w * 0.82, h * 0.84), 5, const Color(0xFFF59E0B));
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

/// Tarjeta interactiva con elevación, escala sutil e iluminación al pasar el cursor.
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
    final halo = widget.glowColor ?? AppTheme.esmeralda;
    final escala = _presionado ? 0.992 : (_hover ? 1.01 : 1.0);

    Widget contenido = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: widget.gradient == null
            ? (widget.color ?? Colors.white.withValues(alpha: 0.96))
            : null,
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: _hover
              ? const Color(0xFF34D399).withValues(alpha: 0.80)
              : Colors.white.withValues(alpha: 0.72),
          width: _hover ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: _hover
                ? halo.withValues(alpha: 0.34)
                : Colors.black.withValues(alpha: 0.22),
            blurRadius: _hover ? 28 : 18,
            spreadRadius: _hover ? 1.5 : 0,
            offset: Offset(0, _hover ? 10 : 6),
          ),
          if (_hover)
            BoxShadow(
              color: const Color(0xFF6EE7B7).withValues(alpha: 0.18),
              blurRadius: 12,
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
    this.glowColor = AppTheme.esmeralda,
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
                  color: widget.glowColor.withValues(alpha: _hover ? 0.34 : 0.14),
                  blurRadius: _hover ? 20 : 10,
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

/// Botón tipo píldora con transición suave e iluminación al pasar el cursor.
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
    final Color fondo;
    if (widget.activo) {
      fondo = Colors.white;
    } else if (_hover) {
      fondo = Colors.white.withValues(alpha: 0.14);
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
                        color: const Color(0xFF34D399).withValues(
                          alpha: _hover ? 0.36 : 0.22,
                        ),
                        blurRadius: _hover ? 16 : 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const [],
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: widget.activo
                    ? AppTheme.verdeBosque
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
