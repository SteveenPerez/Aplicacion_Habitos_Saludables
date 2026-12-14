import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/habit_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Persistencia local activa para modo offline (RNF-05, HU-17).
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const HabitosSaludablesApp());
}

class HabitosSaludablesApp extends StatelessWidget {
  final AuthProvider? authProvider;
  final HabitProvider? habitProvider;

  const HabitosSaludablesApp({
    super.key,
    this.authProvider,
    this.habitProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (authProvider != null)
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider!)
        else
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider(),
          ),
        if (habitProvider != null)
          ChangeNotifierProvider<HabitProvider>.value(value: habitProvider!)
        else
          ChangeNotifierProvider<HabitProvider>(
            create: (_) => HabitProvider(),
          ),
      ],
      child: MaterialApp(
        title: 'Hábitos Saludables',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  String? _ultimoUidVinculado;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.uid != _ultimoUidVinculado) {
      final nuevoUid = auth.uid;
      _ultimoUidVinculado = nuevoUid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<HabitProvider>().vincularUsuario(nuevoUid);
      });
    }

    if (!auth.inicializado) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.estaAutenticado) {
      return const HomeShellScreen();
    }

    return const AuthScreen();
  }
}
