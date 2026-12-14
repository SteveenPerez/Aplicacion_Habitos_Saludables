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

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _fechaLegibleHoy().toUpperCase(),
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: const Color(0xFFA7F3D0),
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
                  child: Row(
                    children: [
                      ChoiceChip(
                        selected: habitProvider.soloHoy,
                        avatar: Icon(
                          Icons.today_outlined,
                          size: 16,
                          color: habitProvider.soloHoy
                              ? Colors.white
                              : AppTheme.verdeBosque,
                        ),
                        label: const Text('Hoy'),
                        selectedColor: const Color(0xFF10B981),
                        backgroundColor: Colors.white.withValues(alpha: 0.92),
                        labelStyle: TextStyle(
                          color: habitProvider.soloHoy
                              ? Colors.white
                              : AppTheme.textoOscuro,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            habitProvider.cambiarFiltroSoloHoy(true),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        selected: !habitProvider.soloHoy,
                        avatar: Icon(
                          Icons.view_list_outlined,
                          size: 16,
                          color: !habitProvider.soloHoy
                              ? Colors.white
                              : AppTheme.verdeBosque,
                        ),
                        label: const Text('Todos'),
                        selectedColor: const Color(0xFF10B981),
                        backgroundColor: Colors.white.withValues(alpha: 0.92),
                        labelStyle: TextStyle(
                          color: !habitProvider.soloHoy
                              ? Colors.white
                              : AppTheme.textoOscuro,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) =>
                            habitProvider.cambiarFiltroSoloHoy(false),
                      ),
                    ],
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
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (visibles.isEmpty)
                  FadeSlideIn(
                    delayMs: 120,
                    child: HoverGlowCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.eco_outlined,
                            size: 40,
                            color: AppTheme.esmeralda,
                          ),
                          const SizedBox(height: 10),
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
                            'Usa el botón + para crear un nuevo hábito saludable.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textoSecundario,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...List.generate(visibles.length, (index) {
                    final habito = visibles[index];
                    final aplicaHoy = habito.diasSemana.contains(diaHoy);
                    final completado =
                        habitProvider.logsHoy[habito.id] == true;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FadeSlideIn(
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
                                builder: (_) =>
                                    HabitFormScreen(habitoExistente: habito),
                              ),
                            );
                          },
                          onArchivar: () => _confirmarArchivado(
                            context,
                            habitProvider,
                            habito,
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
