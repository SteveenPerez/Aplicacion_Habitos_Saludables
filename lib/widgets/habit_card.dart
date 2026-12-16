import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/habit_model.dart';
import '../theme/app_theme.dart';
import 'animated_ui.dart';

/// Tarjeta individual de hábito con acento por categoría, háptica y check-in neón (HU-09 a HU-16).
class HabitCard extends StatefulWidget {
  final HabitModel habito;
  final bool completado;
  final bool aplicaHoy;
  final bool mostrarDias;
  final VoidCallback? onToggleCheckIn;
  final VoidCallback onEditar;
  final VoidCallback onArchivar;

  const HabitCard({
    super.key,
    required this.habito,
    required this.completado,
    required this.aplicaHoy,
    required this.mostrarDias,
    required this.onToggleCheckIn,
    required this.onEditar,
    required this.onArchivar,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> {
  static const Map<int, String> _letrasDias = {
    1: 'L',
    2: 'M',
    3: 'X',
    4: 'J',
    5: 'V',
    6: 'S',
    7: 'D',
  };

  bool _hoverCheck = false;

  String _textoFrecuencia() {
    if (widget.habito.diasSemana.length == 7) {
      return 'Todos los días';
    }
    final ordenados = List<int>.from(widget.habito.diasSemana)..sort();
    return ordenados.map((d) => _letrasDias[d] ?? '$d').join(' · ');
  }

  String _formatearHoraLegible(String hora) {
    final upper = hora.trim().toUpperCase();
    if (upper.endsWith('AM') || upper.endsWith('PM')) {
      return hora.trim();
    }
    if (!hora.contains(':')) return hora;
    final partes = hora.split(':');
    final h24 = int.tryParse(partes[0]);
    final m = int.tryParse(partes[1]);
    if (h24 == null || m == null) return hora;
    final periodo = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $periodo';
  }

  void _manejarTapCheckIn() {
    if (widget.onToggleCheckIn == null) return;
    HapticFeedback.lightImpact();
    widget.onToggleCheckIn!();
  }

  @override
  Widget build(BuildContext context) {
    final habito = widget.habito;
    final completado = widget.completado;
    final aplicaHoy = widget.aplicaHoy;
    final marcadoHoy = completado && aplicaHoy;
    final colorCat = AppTheme.colorCategoria(habito.categoria);
    final fondoCat = AppTheme.fondoCategoria(habito.categoria);

    return HoverGlowCard(
      padding: EdgeInsets.zero,
      color: marcadoHoy ? const Color(0xFFECFDF5) : null,
      glowColor: marcadoHoy ? AppTheme.neonMenta : colorCat,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: marcadoHoy ? AppTheme.neonMenta : colorCat,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(18),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: fondoCat,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colorCat.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Icon(
                    AppTheme.iconoCategoria(habito.categoria),
                    color: colorCat,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habito.titulo,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  decoration: marcadoHoy
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: marcadoHoy
                                      ? AppTheme.textoSecundario
                                      : AppTheme.textoOscuro,
                                ),
                      ),
                      if (habito.descripcion.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          habito.descripcion,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.textoSecundario,
                                  ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _InfoPill(
                            backgroundColor: fondoCat,
                            foregroundColor: colorCat,
                            label: habito.categoria,
                          ),
                          _InfoPill(
                            backgroundColor: const Color(0xFFFEF3C7),
                            foregroundColor: const Color(0xFF92400E),
                            icon: Icons.local_fire_department,
                            iconColor: AppTheme.ambar,
                            label:
                                '${habito.rachaActual} ${habito.rachaActual == 1 ? 'día' : 'días'}',
                          ),
                          _InfoPill(
                            backgroundColor: const Color(0xFFEDE9FE),
                            foregroundColor: const Color(0xFF5B21B6),
                            icon: Icons.emoji_events_outlined,
                            label: '${habito.mejorRacha}',
                          ),
                        ],
                      ),
                      if (widget.mostrarDias ||
                          habito.horaRecordatorio != null) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            if (widget.mostrarDias)
                              _SubtleMeta(
                                icon: Icons.calendar_today_outlined,
                                text: _textoFrecuencia(),
                              ),
                            if (habito.horaRecordatorio != null)
                              _SubtleMeta(
                                icon: Icons.notifications_none_outlined,
                                text: _formatearHoraLegible(
                                  habito.horaRecordatorio!,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (aplicaHoy)
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hoverCheck = true),
                        onExit: (_) => setState(() => _hoverCheck = false),
                        child: Tooltip(
                          message: completado
                              ? 'Desmarcar hábito'
                              : 'Marcar hábito',
                          child: InkWell(
                            onTap: _manejarTapCheckIn,
                            borderRadius: BorderRadius.circular(22),
                            child: AnimatedScale(
                              scale: _hoverCheck ? 1.12 : 1.0,
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOutCubic,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: completado
                                      ? const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFF00C853),
                                            Color(0xFF00E676),
                                          ],
                                        )
                                      : null,
                                  color: completado
                                      ? null
                                      : (_hoverCheck
                                          ? AppTheme.verdeSalvia
                                          : Colors.white),
                                  border: Border.all(
                                    color: completado || _hoverCheck
                                        ? AppTheme.neonMenta
                                        : AppTheme.bordeSuave,
                                    width: 1.8,
                                  ),
                                  boxShadow: completado || _hoverCheck
                                      ? [
                                          BoxShadow(
                                            color: AppTheme.neonVerde
                                                .withValues(alpha: 0.42),
                                            blurRadius: 14,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : const [],
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 160),
                                  child: completado
                                      ? const Icon(
                                          Icons.check_rounded,
                                          key: ValueKey<bool>(true),
                                          color: AppTheme.fondoObsidiana,
                                          size: 22,
                                        )
                                      : Icon(
                                          Icons.check_rounded,
                                          key: const ValueKey<bool>(false),
                                          color: _hoverCheck
                                              ? const Color(0xFF059669)
                                              : Colors.transparent,
                                          size: 19,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.arenaCalida,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.bordeSuave),
                        ),
                        child: const Text(
                          'No toca hoy',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textoSecundario,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    PopupMenuButton<String>(
                      tooltip: 'Opciones del hábito',
                      icon: const Icon(
                        Icons.more_horiz,
                        color: AppTheme.textoSecundario,
                      ),
                      onSelected: (opcion) {
                        if (opcion == 'editar') {
                          widget.onEditar();
                        } else if (opcion == 'archivar') {
                          widget.onArchivar();
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'editar',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('Editar'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'archivar',
                          child: Row(
                            children: [
                              Icon(Icons.archive_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('Archivar'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final Color? iconColor;
  final String label;

  const _InfoPill({
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: iconColor ?? foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubtleMeta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SubtleMeta({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textoSecundario),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textoSecundario,
                  fontSize: 11.5,
                ),
          ),
        ),
      ],
    );
  }
}
