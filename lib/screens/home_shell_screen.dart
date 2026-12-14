import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';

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
    final auth = context.watch<AuthProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final nombre = auth.usuario?.nombre.isNotEmpty == true
        ? auth.usuario!.nombre
        : 'Usuario';

    final pantallas = <Widget>[
      _InicioPlaceholder(nombre: nombre, habitProvider: habitProvider),
      const _EstadisticasPlaceholder(),
      _PerfilPlaceholder(
        nombre: nombre,
        email: auth.usuario?.email ?? '',
        onCerrarSesion: () async {
          habitProvider.limpiarEstado();
          await auth.cerrarSesion();
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pantallas[_indiceActual]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (index) {
          setState(() => _indiceActual = index);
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

class _InicioPlaceholder extends StatelessWidget {
  final String nombre;
  final HabitProvider habitProvider;

  const _InicioPlaceholder({
    required this.nombre,
    required this.habitProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hola, $nombre',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Hábitos activos cargados: ${habitProvider.habitosActivos.length}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EstadisticasPlaceholder extends StatelessWidget {
  const _EstadisticasPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Tablero de Estadísticas (en construcción - Bloque 4)'),
    );
  }
}

class _PerfilPlaceholder extends StatelessWidget {
  final String nombre;
  final String email;
  final Future<void> Function() onCerrarSesion;

  const _PerfilPlaceholder({
    required this.nombre,
    required this.email,
    required this.onCerrarSesion,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.verdeBosque,
                    child: Text(
                      nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    nombre,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (email.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textoSecundario,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onCerrarSesion,
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }
}
