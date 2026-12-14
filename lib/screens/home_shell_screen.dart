import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_ui.dart';
import 'habit_form_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';

/// Contenedor principal con navegación inferior Material Design 3 y transiciones suaves (SRS 3.3.1).
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _indiceActual = 0;
  bool _hoverFab = false;

  @override
  Widget build(BuildContext context) {
    const pantallas = <Widget>[
      HomeScreen(),
      StatsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: OrganicGlowBackground(
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey<int>(_indiceActual),
              child: pantallas[_indiceActual],
            ),
          ),
        ),
      ),
      floatingActionButton: _indiceActual == 0
          ? MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hoverFab = true),
              onExit: (_) => setState(() => _hoverFab = false),
              child: AnimatedScale(
                scale: _hoverFab ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.esmeralda
                            .withValues(alpha: _hoverFab ? 0.42 : 0.20),
                        blurRadius: _hoverFab ? 22 : 12,
                        spreadRadius: _hoverFab ? 1 : 0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    backgroundColor:
                        _hoverFab ? AppTheme.esmeralda : AppTheme.verdeBosque,
                    foregroundColor: Colors.white,
                    tooltip: 'Nuevo hábito',
                    elevation: 0,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HabitFormScreen(),
                        ),
                      );
                    },
                    child: const Icon(Icons.add),
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (index) {
          setState(() => _indiceActual = index);
          if (index == 1) {
            context.read<HabitProvider>().cargarEstadisticas();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Estadísticas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
