import 'package:material_ui/material_ui.dart';
import '../models/habit_model.dart';
import '../theme/app_theme.dart';

/// Tarjeta individual de hábito con check-in diario, rachas y acciones (HU-09 a HU-16).
class HabitCard extends StatelessWidget {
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

  static const Map<int, String> _letrasDias = {
    1: 'L',
    2: 'M',
    3: 'X',
    4: 'J',
    5: 'V',
    6: 'S',
    7: 'D',
  };

  String _textoFrecuencia() {
    if (habito.diasSemana.length == 7) {
      return 'Todos los días';
    }
    final ordenados = List<int>.from(habito.diasSemana)..sort();
    return ordenados.map((d) => _letrasDias[d] ?? '$d').join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _InfoPill(
                        backgroundColor: AppTheme.verdeSalvia,
                        foregroundColor: AppTheme.verdeBosque,
                        icon: AppTheme.iconoCategoria(habito.categoria),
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
                  const SizedBox(height: 8),
                  Text(
                    habito.titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: completado && aplicaHoy
                              ? TextDecoration.lineThrough
                              : null,
                          color: completado && aplicaHoy
                              ? AppTheme.textoSecundario
                              : AppTheme.textoOscuro,
                        ),
                  ),
                  if (habito.descripcion.trim().isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      habito.descripcion,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textoSecundario,
                          ),
                    ),
                  ],
                  if (mostrarDias || habito.horaRecordatorio != null) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (mostrarDias)
                          _SubtleMeta(
                            icon: Icons.calendar_today_outlined,
                            text: _textoFrecuencia(),
                          ),
                        if (habito.horaRecordatorio != null)
                          _SubtleMeta(
                            icon: Icons.notifications_none_outlined,
                            text: habito.horaRecordatorio!,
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
                  Tooltip(
                    message: completado ? 'Desmarcar hábito' : 'Marcar hábito',
                    child: InkWell(
                      onTap: onToggleCheckIn,
                      borderRadius: BorderRadius.circular(22),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: completado ? AppTheme.verdeBosque : Colors.white,
                          border: Border.all(
                            color: completado
                                ? AppTheme.verdeBosque
                                : AppTheme.bordeSuave,
                            width: 1.8,
                          ),
                        ),
                        child: completado
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : const SizedBox.shrink(),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                      onEditar();
                    } else if (opcion == 'archivar') {
                      onArchivar();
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
    );
  }
}

class _InfoPill extends StatelessWidget {
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;
  final Color? iconColor;
  final String label;

  const _InfoPill({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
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
          Icon(icon, size: 13, color: iconColor ?? foregroundColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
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
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textoSecundario,
                fontSize: 11.5,
              ),
        ),
      ],
    );
  }
}
