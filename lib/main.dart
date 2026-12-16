import 'dart:ui' show PlatformDispatcher;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'widgets/animated_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error');
    return true;
  };

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Persistencia local activa para modo offline (protegida en incógnito o multipestaña).
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } catch (_) {}

  await NotificationService.instance.inicializar();

  runApp(const HabitosSaludablesApp());
}

class HabitosSaludablesApp extends StatelessWidget {
  final AuthProvider? authProvider;
  final HabitProvider? habitProvider;
  final SettingsProvider? settingsProvider;

  const HabitosSaludablesApp({
    super.key,
    this.authProvider,
    this.habitProvider,
    this.settingsProvider,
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
        if (settingsProvider != null)
          ChangeNotifierProvider<SettingsProvider>.value(
            value: settingsProvider!,
          )
        else
          ChangeNotifierProvider<SettingsProvider>(
            create: (_) => SettingsProvider(),
          ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: settings.textos.appTitle,
            debugShowCheckedModeBanner: false,
            locale: Locale(settings.codigoIdioma),
            supportedLocales: const [
              Locale('es'),
              Locale('en'),
              Locale('pt'),
              Locale('fr'),
            ],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.modoOscuro ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) {
              return GlobalReminderToastHost(
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const _AuthGate(),
          );
        },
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
  bool _estabaAutenticado = false;
  bool _mostrarBienvenida = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();

    if (auth.uid != _ultimoUidVinculado) {
      final nuevoUid = auth.uid;
      _ultimoUidVinculado = nuevoUid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<HabitProvider>().vincularUsuario(nuevoUid);
      });
    }

    if (!auth.inicializado) {
      return Scaffold(
        body: OrganicGlowBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppTheme.neonVerde, Color(0xFF00C853)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonVerde.withValues(alpha: 0.45),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    size: 34,
                    color: AppTheme.fondoObsidiana,
                  ),
                ),
                const SizedBox(height: 18),
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    color: AppTheme.neonVerde,
                    strokeWidth: 2.8,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (auth.estaAutenticado) {
      if (!_estabaAutenticado) {
        _estabaAutenticado = true;
        _mostrarBienvenida = true;
      }

      final nombreCompleto = auth.usuario?.nombre.trim() ?? '';
      final primerNombre = nombreCompleto.isNotEmpty
          ? nombreCompleto.split(RegExp(r'\s+')).first
          : settings.textos.usuarioPorDefecto;

      return Stack(
        children: [
          const HomeShellScreen(),
          if (_mostrarBienvenida)
            WelcomeGreetingOverlay(
              nombre: primerNombre,
              hintToca: settings.textos.tocaParaContinuar,
              onFinish: () {
                if (mounted) {
                  setState(() => _mostrarBienvenida = false);
                }
              },
            ),
        ],
      );
    }

    _estabaAutenticado = false;
    _mostrarBienvenida = false;
    return const AuthScreen();
  }
}
