import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Fondo orgánico con halos suaves de iluminación ambiental para Web y móvil.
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
        const ColoredBox(color: AppTheme.arenaCalida),
        Positioned(
          top: -90,
          right: -70,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.esmeralda.withValues(alpha: 0.14),
                    AppTheme.verdeSalvia.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -80,
          child: IgnorePointer(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.ambar.withValues(alpha: 0.10),
                    AppTheme.verdeSalvia.withValues(alpha: 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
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
            ? (widget.color ?? AppTheme.superficieClara)
            : null,
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: _hover
              ? halo.withValues(alpha: 0.55)
              : AppTheme.bordeSuave,
          width: _hover ? 1.3 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: _hover
                ? halo.withValues(alpha: 0.18)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: _hover ? 22 : 10,
            spreadRadius: _hover ? 1 : 0,
            offset: Offset(0, _hover ? 8 : 3),
          ),
          if (_hover)
            BoxShadow(
              color: AppTheme.verdeBosque.withValues(alpha: 0.06),
              blurRadius: 8,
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
      fondo = AppTheme.verdeBosque;
    } else if (_hover) {
      fondo = AppTheme.verdeBosque.withValues(alpha: 0.08);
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
                        color: AppTheme.verdeBosque.withValues(
                          alpha: _hover ? 0.32 : 0.20,
                        ),
                        blurRadius: _hover ? 14 : 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const [],
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: widget.activo
                    ? Colors.white
                    : (_hover ? AppTheme.verdeBosque : AppTheme.textoSecundario),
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
