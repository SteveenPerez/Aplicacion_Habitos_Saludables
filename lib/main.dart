import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'firebase_options.dart';
import 'models/habit_model.dart';
import 'services/auth_service.dart';
import 'services/habit_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const HabitosSaludablesApp());
}

class HabitosSaludablesApp extends StatelessWidget {
  const HabitosSaludablesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habitos Saludables - QA Sprint 2',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF10B981)),
        useMaterial3: true,
      ),
      home: const PruebaBackendScreen(),
    );
  }
}

class PruebaBackendScreen extends StatefulWidget {
  const PruebaBackendScreen({super.key});

  @override
  State<PruebaBackendScreen> createState() => _PruebaBackendScreenState();
}

class _PruebaBackendScreenState extends State<PruebaBackendScreen> {
  late final AuthService _authService = AuthService();
  late final HabitService _habitService = HabitService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final List<String> _logs = [];
  bool _ejecutando = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _agregarLog(String mensaje) {
    setState(() => _logs.add(mensaje));
  }

  Future<void> _ejecutarPruebaEnVivo() async {
    final emailPrueba = _emailController.text.trim();
    final passPrueba = _passwordController.text;

    if (emailPrueba.isEmpty || passPrueba.length < 6) {
      setState(() {
        _logs
          ..clear()
          ..add('Ingresa un correo valido y una contrasena de al menos 6 caracteres.');
      });
      return;
    }

    setState(() {
      _ejecutando = true;
      _logs.clear();
    });

    try {
      _agregarLog('1. Autenticando usuario en Firebase Auth + Firestore (users)...');
      String uid;
      try {
        final usuario = await _authService.registrarUsuario(
          nombre: 'Usuario Prueba QA',
          email: emailPrueba,
          password: passPrueba,
        );
        uid = usuario.uid;
        _agregarLog('   OK -> Usuario creado. UID: $uid');
      } catch (e) {
        if (e.toString().contains('ya esta registrado')) {
          await _authService.iniciarSesion(email: emailPrueba, password: passPrueba);
          uid = _authService.currentUser!.uid;
          _agregarLog('   OK -> Sesion iniciada con usuario existente. UID: $uid');
        } else {
          rethrow;
        }
      }

      _agregarLog('2. Creando habito en Firestore (habits)...');
      final fechaHoy = DateTime.now();
      final nuevoHabito = HabitModel(
        id: '',
        userId: uid,
        titulo: 'Beber 2L de agua',
        descripcion: 'Prueba de integracion Sprint 2',
        categoria: HabitModel.categoriasValidas.first,
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: fechaHoy,
      );

      final habitId = await _habitService.crearHabito(nuevoHabito);
      _agregarLog('   OK -> Habito creado. ID: $habitId');

      _agregarLog('3. Registrando check-in y recalculando racha (habit_logs)...');
      final habitoCreado = HabitModel(
        id: habitId,
        userId: uid,
        titulo: nuevoHabito.titulo,
        descripcion: nuevoHabito.descripcion,
        categoria: nuevoHabito.categoria,
        diasSemana: nuevoHabito.diasSemana,
        fechaCreacion: fechaHoy,
      );

      await _habitService.registrarCheckIn(
        habito: habitoCreado,
        fecha: fechaHoy,
        completado: true,
      );

      final docActualizado = await FirebaseFirestore.instance
          .collection('habits')
          .doc(habitId)
          .get();
      final data = docActualizado.data()!;
      _agregarLog(
        '   OK -> Check-in guardado. rachaActual: ${data['rachaActual']}, mejorRacha: ${data['mejorRacha']}',
      );
      _agregarLog('PRUEBA COMPLETADA: Revisa las 3 colecciones en Firebase Console.');
    } catch (e) {
      _agregarLog('ERROR EN PRUEBA: $e');
    } finally {
      if (mounted) setState(() => _ejecutando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Validacion en Vivo - Backend Sprint 2')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo de prueba',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contrasena de prueba (min. 6 caracteres)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _ejecutando ? null : _ejecutarPruebaEnVivo,
              icon: const Icon(Icons.play_arrow),
              label: Text(_ejecutando ? 'Ejecutando...' : 'Ejecutar Prueba Auth + CRUD + Rachas'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  itemCount: _logs.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      _logs[i],
                      style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
