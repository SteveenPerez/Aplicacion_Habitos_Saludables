import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/habit_model.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_summary_card.dart';
import 'habit_form_screen.dart';

/// Pantalla principal: checklist diario, filtro Hoy/Todos y rachas (HU-09 a HU-16).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> _diasSemana = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  static const List<String> _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String _saludoSegunHora() {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'Buenos días';
    if (hora < 18) return 'Buenas tardes';
    return 'Buenas noches';
  }

  String _fechaLegibleHoy() {
    final ahora = DateTime.now();
    final dia = _diasSemana[ahora.weekday - 1];
    final mes = _meses[ahora.month - 1];
    return '$dia, ${ahora.day} de $mes';
  }

  Future<void> _confirmarArchivado(
    BuildContext context,
    HabitProvider habitProvider,
    HabitModel habito,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('¿Archivar hábito?'),
          content: Text(
            'El hábito "${habito.titulo}" desaparecerá de tu lista diaria, pero su historial de cumplimiento se conservará en tus estadísticas.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Archivar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true && context.mounted) {
      final ok = await habitProvider.archivarHabito(habito.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Hábito archivado.'
                  : (habitProvider.error ?? 'No se pudo archivar el hábito.'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final nombre = auth.usuario?.nombre.trim().isNotEmpty == true
        ? auth.usuario!.nombre.trim().split(' ').first
        : 'Usuario';

    final visibles = habitProvider.habitosVisibles;
    final diaHoy = DateTime.now().weekday;
    final mejorRacha = habitProvider.mejorRachaGlobal;

    return LayoutBuilder(
      builder: (context, constraints) {
        final usarDosColumnas = constraints.maxWidth >= 680;
        final anchoMaximo = constraints.maxWidth >= 700 ? 960.0 : 720.0;

        Widget buildCard(int index) {
          final habito = visibles[index];
          final aplicaHoy = habito.diasSemana.contains(diaHoy);
          final completado = habitProvider.logsHoy[habito.id] == true;
          return FadeSlideIn(
            delayMs: (index * 45).clamp(0, 225),
            child: HabitCard(
              habito: habito,
              completado: completado,
              aplicaHoy: aplicaHoy,
              mostrarDias: !habitProvider.soloHoy,
              onToggleCheckIn: aplicaHoy
                  ? () => habitProvider.toggleCheckIn(habito)
                  : null,
              onEditar: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HabitFormScreen(habitoExistente: habito),
                  ),
                );
              },
              onArchivar: () => _confirmarArchivado(
                context,
                habitProvider,
                habito,
              ),
            ),
          );
        }

        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: anchoMaximo),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_saludoSegunHora().toUpperCase()} · ${_fechaLegibleHoy().toUpperCase()}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppTheme.neonVerde,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Hola, $nombre',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: (mejorRacha > 0
                                    ? AppTheme.ambar
                                    : AppTheme.neonVerde)
                                .withValues(alpha: 0.55),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (mejorRacha > 0
                                      ? AppTheme.ambar
                                      : AppTheme.neonVerde)
                                  .withValues(alpha: 0.22),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              mejorRacha > 0
                                  ? Icons.local_fire_department_rounded
                                  : Icons.bolt_rounded,
                              size: 16,
                              color: mejorRacha > 0
                                  ? const Color(0xFFFBBF24)
                                  : AppTheme.neonVerde,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${mejorRacha}d',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delayMs: 50,
                  child: ProgressSummaryCard(
                    completados: habitProvider.completadosHoyCount,
                    total: habitProvider.totalHoyCount,
                    porcentaje: habitProvider.porcentajeHoy,
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delayMs: 90,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: AppTheme.neonVerde.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: HoverPillButton(
                            etiqueta: 'Hoy',
                            activo: habitProvider.soloHoy,
                            onTap: () => habitProvider.cambiarFiltroSoloHoy(true),
                          ),
                        ),
                        Expanded(
                          child: HoverPillButton(
                            etiqueta: 'Todos',
                            activo: !habitProvider.soloHoy,
                            onTap: () =>
                                habitProvider.cambiarFiltroSoloHoy(false),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (habitProvider.error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      habitProvider.error!,
                      style: const TextStyle(
                        color: Color(0xFF991B1B),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                if (habitProvider.cargandoHabitos &&
                    habitProvider.habitosActivos.isEmpty)
                  const HabitListSkeleton()
                else if (visibles.isEmpty)
                  FadeSlideIn(
                    delayMs: 120,
                    child: HoverGlowCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppTheme.verdeSalvia,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.neonMenta.withValues(alpha: 0.45),
                              ),
                            ),
                            child: const Icon(
                              Icons.eco_outlined,
                              size: 30,
                              color: AppTheme.verdeBosque,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            habitProvider.soloHoy
                                ? 'No tienes hábitos programados para hoy'
                                : 'Aún no tienes hábitos activos',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Usa el botón + o empieza ahora mismo con un nuevo hábito saludable.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textoSecundario,
                                    ),
                          ),
                          const SizedBox(height: 16),
                          GlowButtonWrapper(
                            child: FilledButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const HabitFormScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.auto_awesome, size: 18),
                              label: const Text('Crear mi primer hábito'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (usarDosColumnas)
                  ...List.generate((visibles.length / 2).ceil(), (filaIndex) {
                    final i1 = filaIndex * 2;
                    final i2 = i1 + 1;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: buildCard(i1)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: i2 < visibles.length
                                ? buildCard(i2)
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    );
                  })
                else
                  ...List.generate(visibles.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: buildCard(index),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
      },
    );
  }
}
