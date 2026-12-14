import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import 'habit_form_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';

/// Contenedor principal con navegación inferior Material Design 3 (SRS 3.3.1).
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _indiceActual = 0;

  @override
  Widget build(BuildContext context) {
    const pantallas = <Widget>[
      HomeScreen(),
      StatsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: pantallas[_indiceActual]),
      floatingActionButton: _indiceActual == 0
          ? FloatingActionButton(
              backgroundColor: AppTheme.verdeBosque,
              foregroundColor: Colors.white,
              tooltip: 'Nuevo hábito',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HabitFormScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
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
