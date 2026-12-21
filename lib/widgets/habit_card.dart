import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/settings_provider.dart';
import '../services/streak_milestone.dart';
import '../theme/app_theme.dart';
import 'animated_ui.dart';

/// Tarjeta individual de hábito con acento por categoría, háptica, sin tachado y modo oscuro (HU-09 a HU-16).
class HabitCard extends StatefulWidget {
  final HabitModel habito;
  final bool completado;
  final bool aplicaHoy;
  final bool mostrarDias;
  final VoidCallback? onToggleCheckIn;
  final VoidCallback onEditar;
  final VoidCallback onArchivar;
  final VoidCallback? onEliminar;

  const HabitCard({
    super.key,
    required this.habito,
    required this.completado,
    required this.aplicaHoy,
    required this.mostrarDias,
    required this.onToggleCheckIn,
    required this.onEditar,
    required this.onArchivar,
    this.onEliminar,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> {
  bool _hoverCheck = false;

  String _textoFrecuencia(List<String> letras, String todosLosDias) {
    if (widget.habito.diasSemana.length == 7) {
      return todosLosDias;
    }
    final ordenados = List<int>.from(widget.habito.diasSemana)..sort();
    return ordenados
        .map((d) => (d >= 1 && d <= 7) ? letras[d - 1] : '$d')
        .join(' · ');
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
    final t = context.watch<SettingsProvider>().textos;
    final esOscuro = AppTheme.esOscuro(context);
    final habito = widget.habito;
    final completado = widget.completado;
    final aplicaHoy = widget.aplicaHoy;
    final marcadoHoy = completado && aplicaHoy;
    final colorCat = AppTheme.colorCategoria(habito.categoria);
    final fondoCat = AppTheme.fondoCategoria(habito.categoria);
    final estiloRacha = StreakMilestone.estiloParaRacha(habito.rachaActual);

    final Color textoPrincipal =
        esOscuro ? AppTheme.textoClaro : AppTheme.textoOscuro;
    final Color textoSec =
        esOscuro ? AppTheme.textoSecundarioOscuro : AppTheme.textoSecundario;

    return HoverGlowCard(
      padding: EdgeInsets.zero,
      gradient: marcadoHoy
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: esOscuro
                  ? const [Color(0xFF0A2419), Color(0xFF0F3223)]
                  : const [Color(0xFFECFDF5), Color(0xFFDCFCE7)],
            )
          : null,
      glowColor: marcadoHoy ? AppTheme.neonVerde : colorCat,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: marcadoHoy ? AppTheme.neonVerde : colorCat,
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
                    color: esOscuro
                        ? colorCat.withValues(alpha: 0.22)
                        : fondoCat,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colorCat.withValues(alpha: esOscuro ? 0.55 : 0.28),
                    ),
                  ),
                  child: Icon(
                    AppTheme.iconoCategoria(habito.categoria),
                    color: esOscuro ? Colors.white : colorCat,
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
                                  color: textoPrincipal,
                                ),
                      ),
                      if (habito.descripcion.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          habito.descripcion,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: textoSec,
                                  ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (marcadoHoy)
                            _InfoPill(
                              backgroundColor: esOscuro
                                  ? AppTheme.neonVerde.withValues(alpha: 0.18)
                                  : const Color(0xFFD1FAE5),
                              foregroundColor: esOscuro
                                  ? AppTheme.neonVerde
                                  : const Color(0xFF047857),
                              icon: Icons.verified_rounded,
                              iconColor: esOscuro
                                  ? AppTheme.neonVerde
                                  : const Color(0xFF059669),
                              label: t.completadoBadge,
                            ),
                          _InfoPill(
                            backgroundColor: esOscuro
                                ? colorCat.withValues(alpha: 0.22)
                                : fondoCat,
                            foregroundColor: esOscuro
                                ? Colors.white
                                : colorCat,
                            label: t.traducirCategoria(habito.categoria),
                          ),
                          _InfoPill(
                            backgroundColor: esOscuro
                                ? estiloRacha.primario.withValues(alpha: 0.22)
                                : estiloRacha.fondoClaro,
                            foregroundColor: esOscuro
                                ? estiloRacha.textoOscuro
                                : estiloRacha.textoClaro,
                            icon: Icons.local_fire_department,
                            iconColor: estiloRacha.primario,
                            label: t.etiquetaRacha(habito.rachaActual),
                          ),
                          _InfoPill(
                            backgroundColor: esOscuro
                                ? const Color(0xFF7C3AED).withValues(alpha: 0.22)
                                : const Color(0xFFEDE9FE),
                            foregroundColor: esOscuro
                                ? const Color(0xFFDDD6FE)
                                : const Color(0xFF5B21B6),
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
                                color: textoSec,
                                text: _textoFrecuencia(
                                  t.letrasDias,
                                  t.todosLosDias,
                                ),
                              ),
                            if (habito.horaRecordatorio != null)
                              _SubtleMeta(
                                icon: Icons.notifications_none_outlined,
                                color: textoSec,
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
                              ? t.desmarcarHabitoTooltip
                              : t.marcarHabitoTooltip,
                          child: Semantics(
                            button: true,
                            checked: completado,
                            label:
                                '${habito.titulo}: ${completado ? t.desmarcarHabitoTooltip : t.marcarHabitoTooltip}',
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
                                            AppTheme.neonVerde,
                                          ],
                                        )
                                      : null,
                                  color: completado
                                      ? null
                                      : (_hoverCheck
                                          ? (esOscuro
                                              ? AppTheme.superficieOscuraElevada
                                              : AppTheme.verdeSalvia)
                                          : (esOscuro
                                              ? AppTheme.negroCarbon
                                              : Colors.white)),
                                  border: Border.all(
                                    color: completado || _hoverCheck
                                        ? AppTheme.neonVerde
                                        : (esOscuro
                                            ? AppTheme.bordeOscuroNeon
                                            : AppTheme.bordeSuave),
                                    width: 1.8,
                                  ),
                                  boxShadow: completado || _hoverCheck
                                      ? [
                                          BoxShadow(
                                            color: AppTheme.neonVerde
                                                .withValues(alpha: 0.45),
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
                                              ? AppTheme.neonMenta
                                              : Colors.transparent,
                                          size: 19,
                                        ),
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
                          color: esOscuro
                              ? AppTheme.superficieOscuraElevada
                              : AppTheme.arenaCalida,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: esOscuro
                                ? AppTheme.bordeOscuroNeon
                                : AppTheme.bordeSuave,
                          ),
                        ),
                        child: Text(
                          t.noTocaHoy,
                          style: TextStyle(
                            fontSize: 11,
                            color: textoSec,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    PopupMenuButton<String>(
                      tooltip: t.opcionesHabitoTooltip,
                      icon: Icon(
                        Icons.more_horiz,
                        color: textoSec,
                      ),
                      onSelected: (opcion) {
                        if (opcion == 'editar') {
                          widget.onEditar();
                        } else if (opcion == 'archivar') {
                          widget.onArchivar();
                        } else if (opcion == 'eliminar') {
                          widget.onEliminar?.call();
                        }
                      },
                      itemBuilder: (_) {
                        final colorEliminar = esOscuro
                            ? const Color(0xFFF87171)
                            : const Color(0xFFDC2626);
                        return [
                          PopupMenuItem(
                            value: 'editar',
                            child: Row(
                              children: [
                                const Icon(Icons.edit_outlined, size: 18),
                                const SizedBox(width: 8),
                                Text(t.editar),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'archivar',
                            child: Row(
                              children: [
                                const Icon(Icons.archive_outlined, size: 18),
                                const SizedBox(width: 8),
                                Text(t.archivar),
                              ],
                            ),
                          ),
                          if (widget.onEliminar != null)
                            PopupMenuItem(
                              value: 'eliminar',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: colorEliminar,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    t.eliminar,
                                    style: TextStyle(
                                      color: colorEliminar,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ];
                      },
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
  final Color color;
  final String text;

  const _SubtleMeta({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontSize: 11.5,
                ),
          ),
        ),
      ],
    );
  }
}
