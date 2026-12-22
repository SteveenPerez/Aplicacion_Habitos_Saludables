import 'dart:async';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/main.dart';
import 'package:habitos_saludable/models/custom_category_model.dart';
import 'package:habitos_saludable/models/habit_log_model.dart';
import 'package:habitos_saludable/models/habit_model.dart';
import 'package:habitos_saludable/models/user_model.dart';
import 'package:habitos_saludable/providers/auth_provider.dart';
import 'package:habitos_saludable/providers/habit_provider.dart';
import 'package:habitos_saludable/providers/settings_provider.dart';
import 'package:habitos_saludable/screens/profile_screen.dart';
import 'package:habitos_saludable/services/auth_service.dart';
import 'package:habitos_saludable/services/habit_service.dart';
import 'package:habitos_saludable/services/streak_calculator.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthService implements AuthService {
  final StreamController<String?> _uidController =
      StreamController<String?>.broadcast();
  UserModel? _perfilActual;

  @override
  Stream<User?> get authStateChanges => const Stream<User?>.empty();

  @override
  Stream<String?> get authUidChanges => _uidController.stream;

  @override
  User? get currentUser => null;

  @override
  String? get currentUid => _perfilActual?.uid;

  @override
  Future<UserModel?> obtenerPerfilUsuario(String uid) async {
    return _perfilActual?.uid == uid ? _perfilActual : null;
  }

  @override
  Future<void> configurarIdioma(String codigoIdioma) async {}

  @override
  Future<UserModel> registrarUsuario({
    required String nombre,
    required String email,
    required String password,
    String? codigoIdioma,
  }) async {
    _perfilActual = UserModel(
      uid: 'uid_prueba_1',
      nombre: nombre,
      email: email,
      fechaCreacion: DateTime.now(),
    );
    _uidController.add(_perfilActual!.uid);
    return _perfilActual!;
  }

  @override
  Future<UserModel?> iniciarSesion({
    required String email,
    required String password,
  }) async {
    _perfilActual = UserModel(
      uid: 'uid_prueba_1',
      nombre: 'Steveen Pérez',
      email: email,
      fechaCreacion: DateTime.now(),
    );
    _uidController.add(_perfilActual!.uid);
    return _perfilActual;
  }

  @override
  Future<void> enviarRecuperacionPassword(
    String email, {
    String? codigoIdioma,
  }) async {}

  @override
  Future<void> cerrarSesion() async {
    _perfilActual = null;
    _uidController.add(null);
  }

  @override
  Future<UserModel> actualizarPerfil({
    required String uid,
    required String nombre,
    required String email,
    String? fotoUrl,
    String? codigoIdioma,
  }) async {
    _perfilActual = UserModel(
      uid: uid,
      nombre: nombre,
      email: email,
      fotoUrl: fotoUrl,
      fechaCreacion: _perfilActual?.fechaCreacion ?? DateTime.now(),
    );
    return _perfilActual!;
  }
}

class _FakeHabitService implements HabitService {
  final StreamController<void> _cambiosController =
      StreamController<void>.broadcast();
  final List<HabitModel> _habitos = [];
  final List<CustomCategoryModel> _categoriasCustom = [];
  final Map<String, HabitLogModel> _logs = {};
  int _seq = 0;
  int _catSeq = 0;

  void _notificarCambios() {
    if (!_cambiosController.isClosed) {
      _cambiosController.add(null);
    }
  }

  @override
  String formatearFecha(DateTime fecha) => StreakCalculator.formatearFecha(fecha);

  @override
  Future<String> crearHabito(HabitModel habito) async {
    if (habito.titulo.trim().isEmpty) {
      throw Exception('El titulo del habito es obligatorio.');
    }
    if (habito.diasSemana.isEmpty) {
      throw Exception('Debes seleccionar al menos un dia de la semana.');
    }
    if (!HabitModel.esCategoriaValida(habito.categoria)) {
      throw Exception('La categoria seleccionada no es valida.');
    }

    _seq++;
    final id = 'hab_$_seq';
    _habitos.add(
      HabitModel(
        id: id,
        userId: habito.userId,
        titulo: habito.titulo,
        descripcion: habito.descripcion,
        categoria: habito.categoria,
        diasSemana: List<int>.from(habito.diasSemana),
        horaRecordatorio: habito.horaRecordatorio,
        rachaActual: 0,
        mejorRacha: 0,
        estadoActivo: true,
        fechaCreacion: habito.fechaCreacion,
      ),
    );
    _notificarCambios();
    return id;
  }

  @override
  Stream<List<HabitModel>> obtenerHabitosActivos(String userId) {
    List<HabitModel> snapshot() => _habitos
        .where((h) => h.userId == userId && h.estadoActivo)
        .toList();

    return Stream<List<HabitModel>>.multi((controller) {
      controller.add(snapshot());
      final sub = _cambiosController.stream.listen((_) {
        if (!controller.isClosed) controller.add(snapshot());
      });
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Stream<List<HabitModel>> obtenerHabitosDeHoy(String userId) {
    final diaHoy = DateTime.now().weekday;
    return obtenerHabitosActivos(userId).map(
      (habitos) => habitos.where((h) => h.diasSemana.contains(diaHoy)).toList(),
    );
  }

  @override
  Future<void> actualizarHabito(HabitModel habito) async {
    final idx = _habitos.indexWhere((h) => h.id == habito.id);
    if (idx != -1) {
      final actual = _habitos[idx];
      _habitos[idx] = HabitModel(
        id: actual.id,
        userId: actual.userId,
        titulo: habito.titulo.trim(),
        descripcion: habito.descripcion.trim(),
        categoria: habito.categoria,
        diasSemana: List<int>.from(habito.diasSemana),
        horaRecordatorio: habito.horaRecordatorio,
        rachaActual: actual.rachaActual,
        mejorRacha: actual.mejorRacha,
        estadoActivo: actual.estadoActivo,
        fechaCreacion: actual.fechaCreacion,
      );
      _notificarCambios();
    }
  }

  @override
  Future<void> archivarHabito(String habitId) async {
    final idx = _habitos.indexWhere((h) => h.id == habitId);
    if (idx != -1) {
      final h = _habitos[idx];
      _habitos[idx] = HabitModel(
        id: h.id,
        userId: h.userId,
        titulo: h.titulo,
        descripcion: h.descripcion,
        categoria: h.categoria,
        diasSemana: h.diasSemana,
        horaRecordatorio: h.horaRecordatorio,
        rachaActual: h.rachaActual,
        mejorRacha: h.mejorRacha,
        estadoActivo: false,
        fechaCreacion: h.fechaCreacion,
      );
      _notificarCambios();
    }
  }

  @override
  Future<void> eliminarHabito(
    String habitId, {
    required String userId,
  }) async {
    _habitos.removeWhere((h) => h.id == habitId && h.userId == userId);
    _logs.removeWhere((_, l) => l.habitId == habitId && l.userId == userId);
    _notificarCambios();
  }

  @override
  Future<void> restaurarHabito(String habitId) async {
    final idx = _habitos.indexWhere((h) => h.id == habitId);
    if (idx != -1) {
      final h = _habitos[idx];
      _habitos[idx] = HabitModel(
        id: h.id,
        userId: h.userId,
        titulo: h.titulo,
        descripcion: h.descripcion,
        categoria: h.categoria,
        diasSemana: h.diasSemana,
        horaRecordatorio: h.horaRecordatorio,
        rachaActual: h.rachaActual,
        mejorRacha: h.mejorRacha,
        estadoActivo: true,
        fechaCreacion: h.fechaCreacion,
      );
      _notificarCambios();
    }
  }

  @override
  Stream<List<CustomCategoryModel>> obtenerCategoriasPersonalizadas(
    String userId,
  ) {
    List<CustomCategoryModel> snap() => _categoriasCustom
        .where((c) => c.userId == userId)
        .toList();

    return Stream<List<CustomCategoryModel>>.multi((controller) {
      controller.add(snap());
      final sub = _cambiosController.stream.listen((_) {
        if (!controller.isClosed) controller.add(snap());
      });
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<CustomCategoryModel> crearCategoriaPersonalizada({
    required String userId,
    required String nombre,
    required String iconoClave,
    required int colorIndex,
  }) async {
    _catSeq++;
    final normalizada = HabitModel.normalizarCategoria(nombre);
    final creada = CustomCategoryModel(
      id: 'cat_$_catSeq',
      userId: userId,
      nombre: normalizada,
      iconoClave: iconoClave,
      colorIndex: colorIndex,
      fechaCreacion: DateTime.now(),
    );
    _categoriasCustom.add(creada);
    _notificarCambios();
    return creada;
  }

  @override
  Future<int> eliminarCategoriaPersonalizada({
    required String userId,
    required CustomCategoryModel categoria,
  }) async {
    final lower = categoria.nombre.trim().toLowerCase();
    int movidos = 0;
    for (int i = 0; i < _habitos.length; i++) {
      final h = _habitos[i];
      if (h.userId == userId && h.categoria.trim().toLowerCase() == lower) {
        _habitos[i] = HabitModel(
          id: h.id,
          userId: h.userId,
          titulo: h.titulo,
          descripcion: h.descripcion,
          categoria: HabitModel.categoriaOtro,
          diasSemana: h.diasSemana,
          horaRecordatorio: h.horaRecordatorio,
          rachaActual: h.rachaActual,
          mejorRacha: h.mejorRacha,
          estadoActivo: h.estadoActivo,
          fechaCreacion: h.fechaCreacion,
        );
        movidos++;
      }
    }
    _categoriasCustom.removeWhere((c) => c.id == categoria.id);
    _notificarCambios();
    return movidos;
  }

  @override
  Stream<Map<String, bool>> obtenerLogsPorFecha(
      String userId, DateTime fecha) {
    final fechaStr = formatearFecha(fecha);
    Map<String, bool> snapshot() {
      final mapa = <String, bool>{};
      for (final log in _logs.values) {
        if (log.userId == userId && log.fecha == fechaStr) {
          mapa[log.habitId] = log.completado;
        }
      }
      return mapa;
    }

    return Stream<Map<String, bool>>.multi((controller) {
      controller.add(snapshot());
      final sub = _cambiosController.stream.listen((_) {
        if (!controller.isClosed) controller.add(snapshot());
      });
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<void> registrarCheckIn({
    required HabitModel habito,
    required DateTime fecha,
    required bool completado,
  }) async {
    final fechaStr = formatearFecha(fecha);
    final logId = '${habito.id}_$fechaStr';

    _logs[logId] = HabitLogModel(
      id: logId,
      habitId: habito.id,
      userId: habito.userId,
      fecha: fechaStr,
      completado: completado,
      timestampRegistro: DateTime.now(),
    );

    final fechasCompletadas = _logs.values
        .where((l) =>
            l.userId == habito.userId &&
            l.habitId == habito.id &&
            l.completado)
        .map((l) => l.fecha)
        .toSet();

    final resultado = StreakCalculator.calcular(
      diasSemana: habito.diasSemana,
      fechasCompletadas: fechasCompletadas,
    );

    final idx = _habitos.indexWhere((h) => h.id == habito.id);
    if (idx != -1) {
      final h = _habitos[idx];
      _habitos[idx] = HabitModel(
        id: h.id,
        userId: h.userId,
        titulo: h.titulo,
        descripcion: h.descripcion,
        categoria: h.categoria,
        diasSemana: h.diasSemana,
        horaRecordatorio: h.horaRecordatorio,
        rachaActual: resultado.rachaActual,
        mejorRacha: resultado.mejorRacha,
        estadoActivo: h.estadoActivo,
        fechaCreacion: h.fechaCreacion,
      );
    }

    _notificarCambios();
  }

  @override
  Future<List<HabitModel>> obtenerTodosLosHabitos(String userId) async {
    return _habitos.where((h) => h.userId == userId).toList();
  }

  @override
  Future<List<HabitLogModel>> obtenerLogsPorRango(
    String userId,
    DateTime desde,
    DateTime hasta,
  ) async {
    final desdeStr = formatearFecha(desde);
    final hastaStr = formatearFecha(hasta);
    return _logs.values
        .where((l) =>
            l.userId == userId &&
            l.fecha.compareTo(desdeStr) >= 0 &&
            l.fecha.compareTo(hastaStr) <= 0)
        .toList();
  }

  @override
  Future<void> sincronizarRachasVencidas(
    List<HabitModel> habitos, {
    DateTime? referenciaHoy,
  }) async {}
}

void main() {
  testWidgets(
      'Flujo E2E: Registro -> CRUD -> Check-in/Racha -> Estadisticas -> Archivado -> Perfil',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: false),
        habitProvider: HabitProvider(habitService: fakeHabit),
      ),
    );

    // 1. Registro en AuthScreen
    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre completo'),
      'Steveen Pérez',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'steveen@ejemplo.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'Clave1234',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirmar contraseña'),
      'Clave1234',
    );

    final checkboxTerminos = find.byType(Checkbox);
    await tester.ensureVisible(checkboxTerminos);
    await tester.pumpAndSettle();
    await tester.tap(checkboxTerminos);
    await tester.pumpAndSettle();

    final btnCrearCuenta = find.widgetWithText(FilledButton, 'Crear cuenta');
    await tester.ensureVisible(btnCrearCuenta);
    await tester.pumpAndSettle();
    await tester.tap(btnCrearCuenta);
    await tester.pumpAndSettle();

    expect(find.text('Hola, Steveen'), findsOneWidget);

    // 2. Abrir HabitFormScreen y validar campo obligatorio
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo Hábito'), findsOneWidget);

    final btnGuardar = find.widgetWithText(FilledButton, 'Guardar Hábito');
    await tester.ensureVisible(btnGuardar);
    await tester.pumpAndSettle();
    await tester.tap(btnGuardar);
    await tester.pumpAndSettle();
    expect(find.text('El título del hábito es obligatorio.'), findsOneWidget);

    // 3. Crear habito valido
    final campoTitulo = find.widgetWithText(TextFormField, 'Título del hábito');
    await tester.ensureVisible(campoTitulo);
    await tester.pumpAndSettle();
    await tester.enterText(campoTitulo, 'Tomar 2L de agua');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Descripción (opcional)'),
      'Meta diaria',
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    final btnTodosDias1 = find.text('Todos los días');
    await tester.ensureVisible(btnTodosDias1);
    await tester.pumpAndSettle();
    await tester.tap(btnTodosDias1);
    await tester.pumpAndSettle();
    await tester.ensureVisible(btnGuardar);
    await tester.pumpAndSettle();
    await tester.tap(btnGuardar);
    await tester.pumpAndSettle();

    expect(find.text('Tomar 2L de agua'), findsOneWidget);
    expect(find.text('0 de 1 hábitos'), findsOneWidget);

    // Esperar cierre del SnackBar antes de abrir otra ruta
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // 4. Check-in diario y verificacion de racha (sin tachado, con insignia Completado)
    await tester.tap(find.byTooltip('Marcar hábito'));
    await tester.pumpAndSettle();

    expect(find.text('1 de 1 hábitos'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('1 día'), findsOneWidget);
    expect(find.text('Completado'), findsOneWidget);
    final tituloCompletado = tester.widget<Text>(find.text('Tomar 2L de agua'));
    expect(tituloCompletado.style?.decoration, isNot(TextDecoration.lineThrough));

    // 5. Editar habito preservando racha (HU-11)
    await tester.tap(find.byTooltip('Opciones del hábito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título del hábito'),
      'Tomar 2.5L de agua',
    );
    final btnActualizar = find.widgetWithText(FilledButton, 'Guardar Cambios');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(btnActualizar);
    await tester.pumpAndSettle();
    await tester.tap(btnActualizar);
    await tester.pumpAndSettle();

    expect(find.text('Tomar 2.5L de agua'), findsOneWidget);
    expect(find.text('1 día'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // 6. Tablero de Estadisticas con fl_chart (7 y 30 dias)
    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();

    expect(find.text('Progreso y Estadísticas'), findsOneWidget);
    expect(find.text('Adherencia semanal'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);

    await tester.tap(find.text('Últimos 30 días'));
    await tester.pumpAndSettle();
    expect(find.text('Adherencia mensual'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Mejores Rachas por Hábito'), findsOneWidget);

    // 7. Regresar a Inicio, archivar habito y comprobar preservacion en estadisticas
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Opciones del hábito'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archivar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Archivar hábito?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Archivar'));
    await tester.pumpAndSettle();

    expect(find.text('Tomar 2.5L de agua'), findsNothing);
    expect(find.text('No tienes hábitos programados para hoy'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.byType(BarChart), findsOneWidget);

    // 8. Perfil y cierre de sesion (HU-06)
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Steveen Pérez'), findsOneWidget);
    expect(find.text('steveen@ejemplo.com'), findsOneWidget);
    expect(find.text('Firestore activo'), findsOneWidget);
    expect(find.textContaining('SQLite'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Términos y Condiciones'), findsOneWidget);

    final btnSalir = find.text('Cerrar Sesión');
    await tester.ensureVisible(btnSalir);
    await tester.pumpAndSettle();
    await tester.tap(btnSalir);
    await tester.pumpAndSettle();

    expect(find.text('¿Cerrar sesión?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sí, salir'));
    await tester.pumpAndSettle();

    expect(find.text('Hábitos Saludables'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Iniciar Sesión'), findsOneWidget);
  });

  testWidgets('RNF-04: todas las pantallas renderizan sin overflow en 360x640 dp',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: false),
        habitProvider: HabitProvider(habitService: fakeHabit),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hábitos Saludables'), findsOneWidget);

    // Verificar formulario de registro sin overflow en 360x640
    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();
    expect(find.text('Términos y Condiciones'), findsOneWidget);
    await tester.tap(find.text('Iniciar Sesión').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'steveen@ejemplo.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'Clave1234',
    );
    final btnLogin = find.widgetWithText(FilledButton, 'Iniciar Sesión');
    await tester.ensureVisible(btnLogin);
    await tester.pumpAndSettle();
    await tester.tap(btnLogin);
    await tester.pumpAndSettle();

    // Crear un habito en 360x640
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título del hábito'),
      'Correr 20 minutos',
    );
    final btnGuardar = find.widgetWithText(FilledButton, 'Guardar Hábito');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    final btnTodosDiasRnf = find.text('Todos los días');
    await tester.ensureVisible(btnTodosDiasRnf);
    await tester.pumpAndSettle();
    await tester.tap(btnTodosDiasRnf);
    await tester.pumpAndSettle();
    await tester.ensureVisible(btnGuardar);
    await tester.pumpAndSettle();
    await tester.tap(btnGuardar);
    await tester.pumpAndSettle();
    // Esperar a que desaparezca el SnackBar para que el FAB no cubra la tarjeta en 360x640
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final btnCheckIn = find.byTooltip('Marcar hábito');
    await tester.ensureVisible(btnCheckIn);
    await tester.pumpAndSettle();
    await tester.tap(btnCheckIn);
    await tester.pumpAndSettle();
    expect(find.text('Correr 20 minutos'), findsOneWidget);

    // Estadisticas en 360x640
    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.byType(BarChart), findsOneWidget);

    // Perfil en 360x640
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Privacidad y Almacenamiento Seguro'), findsOneWidget);
  });

  testWidgets(
      'Perfil interactivo: editar perfil, ver habitos activos, animacion racha y modales',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();

    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    final habId = await fakeHabit.crearHabito(
      HabitModel(
        id: '',
        userId: 'uid_prueba_1',
        titulo: 'Tomar 2L de agua',
        categoria: 'Hidratación',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
    );
    await fakeHabit.registrarCheckIn(
      habito: HabitModel(
        id: habId,
        userId: 'uid_prueba_1',
        titulo: 'Tomar 2L de agua',
        categoria: 'Hidratación',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
      fecha: DateTime.now(),
      completado: true,
    );

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: true),
        habitProvider: HabitProvider(habitService: fakeHabit),
      ),
    );
    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    // 1. Editar perfil
    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Editar perfil'), findsNWidgets(2));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre completo'),
      'Steveen Actualizado',
    );
    await tester.tap(find.text('Agua'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Steveen Actualizado'), findsOneWidget);

    // 2. Habitos activos modal
    await tester.tap(find.text('Hábitos activos'));
    await tester.pumpAndSettle();
    expect(find.text('Hábitos activos (1)'), findsOneWidget);
    expect(find.text('Tomar 2L de agua'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar'));
    await tester.pumpAndSettle();

    // 3. Animacion corta de mejor racha (se cierra sola en ~2.6s)
    await tester.tap(find.text('Mejor racha'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tu mejor racha histórica'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Tu mejor racha histórica'), findsNothing);

    // 4. Privacidad, Acerca de y Terminos y Condiciones
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();

    final cardPrivacidad = find.text('Privacidad y Almacenamiento Seguro');
    await tester.ensureVisible(cardPrivacidad);
    await tester.pumpAndSettle();
    await tester.tap(cardPrivacidad);
    await tester.pumpAndSettle();
    expect(find.textContaining('Autenticación segura'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Entendido'));
    await tester.pumpAndSettle();

    final cardAcercaDe = find.text('Acerca de la aplicación (v1.0 MVP)');
    await tester.ensureVisible(cardAcercaDe);
    await tester.pumpAndSettle();
    await tester.tap(cardAcercaDe);
    await tester.pumpAndSettle();
    expect(find.textContaining('Ficha: 3407799'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar'));
    await tester.pumpAndSettle();

    final cardTerminos = find.text('Términos y Condiciones');
    await tester.ensureVisible(cardTerminos);
    await tester.pumpAndSettle();
    await tester.tap(cardTerminos);
    await tester.pumpAndSettle();
    expect(find.textContaining('1. Uso de la aplicación'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Entendido'));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Seguridad y validaciones: cancelar cierre de sesion, titulo corto/duplicado y URL http rechazada',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();

    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await fakeHabit.crearHabito(
      HabitModel(
        id: '',
        userId: 'uid_prueba_1',
        titulo: 'Tomar 2L de agua',
        categoria: 'Hidratación',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
    );

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: true),
        habitProvider: HabitProvider(habitService: fakeHabit),
      ),
    );
    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await tester.pumpAndSettle();

    // 1. Validar titulo corto (< 3) y duplicado en HabitFormScreen
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final campoTitulo = find.widgetWithText(TextFormField, 'Título del hábito');
    await tester.enterText(campoTitulo, 'ab');
    final btnGuardar = find.widgetWithText(FilledButton, 'Guardar Hábito');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(btnGuardar);
    await tester.pumpAndSettle();
    await tester.tap(btnGuardar);
    await tester.pumpAndSettle();
    expect(
      find.text('El título debe tener al menos 3 caracteres.'),
      findsOneWidget,
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    await tester.enterText(campoTitulo, '  tomar 2l de agua  ');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    final btnTodosDias2 = find.text('Todos los días');
    await tester.ensureVisible(btnTodosDias2);
    await tester.pumpAndSettle();
    await tester.tap(btnTodosDias2);
    await tester.pumpAndSettle();
    await tester.ensureVisible(btnGuardar);
    await tester.pumpAndSettle();
    await tester.tap(btnGuardar);
    await tester.pump(const Duration(milliseconds: 350));
    expect(
      find.text('Ya tienes un hábito activo con ese título.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar cambios?'), findsOneWidget);
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();

    // 2. Validar rechazo de archivo invalido y subida valida en Editar Perfil (100% gratis Base64)
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();

    addTearDown(() => ProfileScreen.testImagePickerOverride = null);
    ProfileScreen.testImagePickerOverride = () async =>
        Uint8List.fromList([0x01, 0x02, 0x03, 0x04]);

    await tester.tap(find.text('Subir foto'));
    await tester.pumpAndSettle();
    expect(
      find.text('Solo se permiten imágenes válidas en formato JPG, PNG o WEBP.'),
      findsOneWidget,
    );

    final validPngBytes = Uint8List.fromList([
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
      0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
      0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
      0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
      0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
      0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
      0x42, 0x60, 0x82,
    ]);
    ProfileScreen.testImagePickerOverride = () async => validPngBytes;
    await tester.tap(find.text('Subir foto'));
    await tester.pumpAndSettle();
    expect(find.text('Quitar foto'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Perfil actualizado correctamente.'), findsOneWidget);

    await tester.pumpAndSettle();

    // 3. Cancelar cierre de sesion mantiene al usuario en Perfil, confirmar lo saca
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    final btnSalir = find.text('Cerrar Sesión');
    await tester.ensureVisible(btnSalir);
    await tester.pumpAndSettle();
    await tester.tap(btnSalir);
    await tester.pumpAndSettle();

    expect(find.text('¿Cerrar sesión?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Steveen Pérez'), findsOneWidget);

    await tester.tap(btnSalir);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sí, salir'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Iniciar Sesión'), findsOneWidget);
  });

  testWidgets(
      'Responsivo: escritorio 1280x800 usa rail lateral y 2 columnas; movil 360x640 con texto 1.4x sin overflow',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();

    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await fakeHabit.crearHabito(
      HabitModel(
        id: '',
        userId: 'uid_prueba_1',
        titulo: 'Tomar 2L de agua',
        categoria: 'Hidratación',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
    );
    await fakeHabit.crearHabito(
      HabitModel(
        id: '',
        userId: 'uid_prueba_1',
        titulo: 'Caminar 30 minutos',
        categoria: 'Ejercicio',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
    );

    // 1. Desktop 1280x800
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: true),
        habitProvider: HabitProvider(habitService: fakeHabit),
      ),
    );
    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await tester.pumpAndSettle();

    expect(find.text('Modo sincronizado'), findsOneWidget);
    expect(find.text('Tomar 2L de agua'), findsOneWidget);
    expect(find.text('Caminar 30 minutos'), findsOneWidget);

    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.text('Progreso y Estadísticas'), findsOneWidget);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Steveen Pérez'), findsOneWidget);

    // 2. Movil compacto 360x640 con escala de texto accesible 1.4x
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.4),
        ),
        child: HabitosSaludablesApp(
          authProvider: AuthProvider(authService: fakeAuth, escucharSesion: true),
          habitProvider: HabitProvider(habitService: fakeHabit),
        ),
      ),
    );
    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await tester.pumpAndSettle();

    expect(find.text('Modo sincronizado'), findsNothing);
    expect(find.text('Tomar 2L de agua'), findsOneWidget);

    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.text('Progreso y Estadísticas'), findsOneWidget);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Privacidad y Almacenamiento Seguro'), findsOneWidget);
  });

  testWidgets(
      'Nuevas funciones: saludo en 3 idiomas, sugerencias rapidas, modo oscuro e idioma',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();
    final settings = SettingsProvider(cargarGuardado: false);

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: false),
        habitProvider: HabitProvider(habitService: fakeHabit),
        settingsProvider: settings,
      ),
    );

    // 1. Iniciar sesion y verificar saludo animado con nombre en 3 idiomas
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'steveen@ejemplo.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'Clave1234',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar Sesión'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('¡Hola, Steveen!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Hello, Steveen!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Bonjour, Steveen!'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Hola, Steveen'), findsOneWidget);

    // 2. Sugerencias rapidas en HabitFormScreen
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Sugerencias rápidas'), findsOneWidget);

    final sugMeditar = find.text('Meditar 10 minutos');
    await tester.ensureVisible(sugMeditar);
    await tester.pumpAndSettle();
    await tester.tap(sugMeditar);
    await tester.pumpAndSettle();

    final btnGuardar = find.widgetWithText(FilledButton, 'Guardar Hábito');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(btnGuardar);
    await tester.pumpAndSettle();
    await tester.tap(btnGuardar);
    await tester.pumpAndSettle();
    expect(find.text('Meditar 10 minutos'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Al abrir Nuevo Habito de nuevo, 'Meditar 10 minutos' ya no aparece como sugerencia
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Meditar 10 minutos'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar cambios?'), findsNothing);

    // 3. Modo oscuro y selector de idioma en Perfil
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    final switchModoOscuro = find.byType(Switch);
    await tester.ensureVisible(switchModoOscuro);
    await tester.pumpAndSettle();
    await tester.tap(switchModoOscuro);
    await tester.pumpAndSettle();
    expect(settings.modoOscuro, isTrue);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Language'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);

    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text('Aparência e Idioma'), findsOneWidget);

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text('Apparence et Langue'), findsOneWidget);

    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    expect(find.text('Apariencia e Idioma'), findsOneWidget);
  });

  testWidgets(
      'Eliminar habito desde menu, mapa de consistencia interactivo y modales traducidos',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();
    final settings = SettingsProvider(cargarGuardado: false);

    final habId = await fakeHabit.crearHabito(
      HabitModel(
        id: '',
        userId: 'uid_prueba_1',
        titulo: 'Leer 20 minutos',
        categoria: 'Bienestar Mental',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
    );
    await fakeHabit.registrarCheckIn(
      habito: HabitModel(
        id: habId,
        userId: 'uid_prueba_1',
        titulo: 'Leer 20 minutos',
        categoria: 'Bienestar Mental',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
      fecha: DateTime.now(),
      completado: true,
    );

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: true),
        habitProvider: HabitProvider(habitService: fakeHabit),
        settingsProvider: settings,
      ),
    );
    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await tester.pumpAndSettle();

    // 1. Verificar mapa de consistencia interactivo en Estadisticas
    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.text('Toca un día para ver su detalle'), findsOneWidget);
    expect(find.textContaining('¡100% cumplido!'), findsOneWidget);

    final ayer = DateTime.now().subtract(const Duration(days: 1));
    final celdaAyer = find.text('${ayer.day}').first;
    await tester.ensureVisible(celdaAyer);
    await tester.pumpAndSettle();
    await tester.tap(celdaAyer);
    await tester.pumpAndSettle();
    expect(find.text('Sin hábitos programados este día'), findsOneWidget);

    // 2. Cambiar a English y verificar modal de Privacidad traducido
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    final chipEnglish = find.text('English');
    await tester.ensureVisible(chipEnglish);
    await tester.pumpAndSettle();
    await tester.tap(chipEnglish);
    await tester.pumpAndSettle();

    final cardPrivacidad = find.text('Privacy & Secure Storage');
    await tester.ensureVisible(cardPrivacidad);
    await tester.pumpAndSettle();
    await tester.tap(cardPrivacidad);
    await tester.pumpAndSettle();
    expect(find.textContaining('Secure authentication (RNF-03)'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Got it'));
    await tester.pumpAndSettle();

    // Volver a Español y regresar a Inicio
    final chipEs = find.text('Español');
    await tester.ensureVisible(chipEs);
    await tester.pumpAndSettle();
    await tester.tap(chipEs);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Leer 20 minutos'), findsOneWidget);

    // 3. Eliminar habito desde el menu de HabitCard
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar hábito?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Leer 20 minutos'), findsOneWidget); // visible en el toast
    expect(find.text('ELIMINADO'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Leer 20 minutos'), findsNothing);
  });

  testWidgets(
      'Filtro por categoria en Inicio y restaurar habito archivado desde Perfil',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();

    await fakeHabit.crearHabito(
      HabitModel(
        id: '',
        userId: 'uid_prueba_1',
        titulo: 'Tomar agua al despertar',
        categoria: 'Hidratación',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
    );
    await fakeHabit.crearHabito(
      HabitModel(
        id: '',
        userId: 'uid_prueba_1',
        titulo: 'Salir a trotar',
        categoria: 'Ejercicio',
        diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        fechaCreacion: DateTime.now(),
      ),
    );

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: true),
        habitProvider: HabitProvider(habitService: fakeHabit),
        settingsProvider: SettingsProvider(cargarGuardado: false),
      ),
    );
    await fakeAuth.iniciarSesion(
      email: 'steveen@ejemplo.com',
      password: 'Clave1234',
    );
    await tester.pumpAndSettle();

    expect(find.text('Tomar agua al despertar'), findsOneWidget);
    expect(find.text('Salir a trotar'), findsOneWidget);

    // 1. Filtrar por Ejercicio
    final chipEjercicio =
        find.byKey(const ValueKey<String>('cat_filter_Ejercicio'));
    await tester.ensureVisible(chipEjercicio);
    await tester.pumpAndSettle();
    await tester.tap(chipEjercicio);
    await tester.pumpAndSettle();
    expect(find.text('Salir a trotar'), findsOneWidget);
    expect(find.text('Tomar agua al despertar'), findsNothing);

    // 2. Filtrar por categoria vacia (Sueño) y volver con el boton Ver todas las categorías
    final chipSueno = find.byKey(const ValueKey<String>('cat_filter_Sueño'));
    await tester.ensureVisible(chipSueno);
    await tester.pumpAndSettle();
    await tester.tap(chipSueno);
    await tester.pumpAndSettle();
    expect(find.text('Ver todas las categorías'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver todas las categorías'));
    await tester.pumpAndSettle();
    expect(find.text('Tomar agua al despertar'), findsOneWidget);
    expect(find.text('Salir a trotar'), findsOneWidget);

    // 3. Archivar 'Salir a trotar', restaurarlo desde Perfil -> Hábitos archivados
    await tester.tap(find.byIcon(Icons.more_horiz).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archivar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Archivar'));
    await tester.pumpAndSettle();
    expect(find.text('Salir a trotar'), findsNothing);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    final cardArchivados = find.text('Hábitos archivados');
    await tester.ensureVisible(cardArchivados);
    await tester.pumpAndSettle();
    await tester.tap(cardArchivados);
    await tester.pumpAndSettle();

    expect(find.text('Hábitos archivados (1)'), findsOneWidget);
    expect(find.text('Salir a trotar'), findsOneWidget);

    await tester.tap(find.text('Restaurar'));
    await tester.pumpAndSettle();
    expect(find.text('Hábitos archivados (0)'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Salir a trotar'), findsOneWidget);
  });

  testWidgets(
      'Categorias personalizadas: crear con icono, filtrar, eliminar y mover habitos a Otro conservando racha',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();
    final fakeHabit = _FakeHabitService();

    await tester.pumpWidget(
      HabitosSaludablesApp(
        authProvider: AuthProvider(authService: fakeAuth, escucharSesion: false),
        habitProvider: HabitProvider(habitService: fakeHabit),
        settingsProvider: SettingsProvider(cargarGuardado: false),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo electrónico'),
      'steveen@ejemplo.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'Clave1234',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar Sesión'));
    await tester.pumpAndSettle();

    // 1. Abrir Nuevo Hábito y crear categoría 'Higiene dental' con ícono dental
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final btnNuevaCat =
        find.byKey(const ValueKey<String>('btn_nueva_categoria'));
    await tester.ensureVisible(btnNuevaCat);
    await tester.pumpAndSettle();
    await tester.tap(btnNuevaCat);
    await tester.pumpAndSettle();

    expect(find.text('1 / 3'), findsOneWidget);
    final btnNext = find.byKey(const ValueKey<String>('icon_page_next'));
    await tester.ensureVisible(btnNext);
    await tester.pumpAndSettle();
    await tester.tap(btnNext);
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre de la categoría'),
      'higiene dental',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(
      find.textContaining('Ícono sugerido automáticamente'),
      findsOneWidget,
    );
    final iconDental = find.byKey(const ValueKey<String>('icon_opt_dental'));
    await tester.ensureVisible(iconDental);
    await tester.tap(iconDental);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Crear'));
    await tester.pumpAndSettle();
    expect(find.text('Higiene dental'), findsOneWidget);

    // 2. Crear hábito 'Usar hilo dental' en esa categoría personalizada
    final campoTitulo = find.widgetWithText(TextFormField, 'Título del hábito');
    await tester.ensureVisible(campoTitulo);
    await tester.pumpAndSettle();
    await tester.enterText(campoTitulo, 'Usar hilo dental');

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -450),
    );
    await tester.pumpAndSettle();
    final btnTodosDias = find.text('Todos los días');
    await tester.ensureVisible(btnTodosDias);
    await tester.pumpAndSettle();
    await tester.tap(btnTodosDias);
    await tester.pumpAndSettle();

    final btnGuardar = find.widgetWithText(FilledButton, 'Guardar Hábito');
    await tester.ensureVisible(btnGuardar);
    await tester.pumpAndSettle();
    await tester.tap(btnGuardar);
    await tester.pumpAndSettle();

    expect(find.text('Usar hilo dental'), findsOneWidget);

    // 3. Marcar check-in (racha 1 día) y filtrar en Inicio por Higiene dental
    await tester.tap(find.byTooltip('Marcar hábito'));
    await tester.pumpAndSettle();
    expect(find.text('1 día'), findsOneWidget);

    final chipFiltroCustom =
        find.byKey(const ValueKey<String>('cat_filter_Higiene dental'));
    await tester.ensureVisible(chipFiltroCustom);
    await tester.pumpAndSettle();
    await tester.tap(chipFiltroCustom);
    await tester.pumpAndSettle();
    expect(find.text('Usar hilo dental'), findsOneWidget);

    // 4. Eliminar categoría personalizada desde Nuevo Hábito y verificar doble aviso + paso a Otro
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final chipCustom =
        find.byKey(const ValueKey<String>('custom_cat_Higiene dental'));
    await tester.ensureVisible(chipCustom);
    await tester.pumpAndSettle();

    final btnBorrarChip = find.descendant(
      of: chipCustom,
      matching: find.byIcon(Icons.close_rounded),
    );
    await tester.tap(btnBorrarChip);
    await tester.pumpAndSettle();

    expect(find.text('¿Eliminar categoría "Higiene dental"?'), findsOneWidget);
    expect(
      find.textContaining('pasará automáticamente a la categoría "Otro"'),
      findsOneWidget,
    );

    await tester.tap(
      find.widgetWithText(FilledButton, 'Eliminar y mover a Otro'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('CATEGORÍA'), findsOneWidget);
    expect(
      find.textContaining('1 hábito pasó a "Otro"'),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 5. Verificar que el hábito sigue activo, ahora en 'Otro' y con su racha de 1 día intacta
    expect(find.text('Usar hilo dental'), findsOneWidget);
    expect(find.text('1 día'), findsOneWidget);

    final chipOtro = find.byKey(const ValueKey<String>('cat_filter_Otro'));
    await tester.ensureVisible(chipOtro);
    await tester.pumpAndSettle();
    await tester.tap(chipOtro);
    await tester.pumpAndSettle();
    expect(find.text('Usar hilo dental'), findsOneWidget);
  });
}
