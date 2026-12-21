import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/custom_category_model.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';
import 'streak_calculator.dart';

class HabitService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String formatearFecha(DateTime fecha) => StreakCalculator.formatearFecha(fecha);

  /// Valida invariantes de negocio de un hábito antes de crearlo o actualizarlo.
  static void validarHabito(HabitModel habito) {
    final titulo = habito.titulo.trim();
    final descripcion = habito.descripcion.trim();

    if (titulo.isEmpty) {
      throw Exception('El título del hábito es obligatorio.');
    }
    if (titulo.length < 3) {
      throw Exception('El título debe tener al menos 3 caracteres.');
    }
    if (titulo.length > 50) {
      throw Exception('El título no puede superar los 50 caracteres.');
    }
    if (descripcion.length > 200) {
      throw Exception('La descripción no puede superar los 200 caracteres.');
    }
    if (habito.diasSemana.isEmpty) {
      throw Exception('Debes seleccionar al menos un día de la semana.');
    }
    final diasUnicos = habito.diasSemana.toSet();
    if (diasUnicos.length != habito.diasSemana.length ||
        diasUnicos.any((d) => d < 1 || d > 7)) {
      throw Exception('Los días de la semana seleccionados no son válidos.');
    }
    if (!HabitModel.esCategoriaValida(habito.categoria)) {
      throw Exception('La categoría seleccionada no es válida.');
    }
  }

  Future<String> crearHabito(HabitModel habito) async {
    validarHabito(habito);

    final limpio = HabitModel(
      id: habito.id,
      userId: habito.userId,
      titulo: habito.titulo.trim(),
      descripcion: habito.descripcion.trim(),
      categoria: HabitModel.normalizarCategoria(habito.categoria),
      diasSemana: List<int>.from(habito.diasSemana)..sort(),
      horaRecordatorio: habito.horaRecordatorio,
      rachaActual: habito.rachaActual,
      mejorRacha: habito.mejorRacha,
      estadoActivo: habito.estadoActivo,
      fechaCreacion: habito.fechaCreacion,
    );

    final docRef = await _db.collection('habits').add(limpio.toMap());
    return docRef.id;
  }

  Stream<List<HabitModel>> obtenerHabitosActivos(String userId) {
    return _db
        .collection('habits')
        .where('userId', isEqualTo: userId)
        .where('estadoActivo', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => HabitModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<HabitModel>> obtenerHabitosDeHoy(String userId) {
    final diaHoy = DateTime.now().weekday;
    return obtenerHabitosActivos(userId).map((habitos) =>
        habitos.where((h) => h.diasSemana.contains(diaHoy)).toList());
  }

  Future<void> actualizarHabito(HabitModel habito) async {
    validarHabito(habito);

    await _db.collection('habits').doc(habito.id).update({
      'titulo': habito.titulo.trim(),
      'descripcion': habito.descripcion.trim(),
      'categoria': HabitModel.normalizarCategoria(habito.categoria),
      'diasSemana': List<int>.from(habito.diasSemana)..sort(),
      'horaRecordatorio': habito.horaRecordatorio,
    });
  }

  Future<void> archivarHabito(String habitId) async {
    await _db.collection('habits').doc(habitId).update({
      'estadoActivo': false,
    });
  }

  Future<void> restaurarHabito(String habitId) async {
    await _db.collection('habits').doc(habitId).update({
      'estadoActivo': true,
    });
  }

  /// Elimina permanentemente un hábito y todos sus registros diarios en lotes de hasta 400.
  Future<void> eliminarHabito(
    String habitId, {
    required String userId,
  }) async {
    final logsSnap = await _db
        .collection('habit_logs')
        .where('userId', isEqualTo: userId)
        .where('habitId', isEqualTo: habitId)
        .get();

    const maxOps = 400;
    final refs = logsSnap.docs.map((doc) => doc.reference).toList();

    for (int i = 0; i < refs.length; i += maxOps) {
      final batch = _db.batch();
      final fin = (i + maxOps < refs.length) ? i + maxOps : refs.length;
      for (int j = i; j < fin; j++) {
        batch.delete(refs[j]);
      }
      await batch.commit();
    }

    await _db.collection('habits').doc(habitId).delete();
  }

  /// Escucha en tiempo real las categorías personalizadas del usuario.
  Stream<List<CustomCategoryModel>> obtenerCategoriasPersonalizadas(
    String userId,
  ) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('custom_categories')
        .snapshots()
        .map((snapshot) {
      final lista = snapshot.docs
          .map((doc) => CustomCategoryModel.fromMap(doc.data(), doc.id))
          .toList()
        ..sort((a, b) => a.fechaCreacion.compareTo(b.fechaCreacion));
      return lista;
    });
  }

  /// Crea una nueva categoría personalizada bajo `users/{userId}/custom_categories`.
  Future<CustomCategoryModel> crearCategoriaPersonalizada({
    required String userId,
    required String nombre,
    required String iconoClave,
    required int colorIndex,
  }) async {
    final normalizada = HabitModel.normalizarCategoria(nombre);
    if (normalizada.isEmpty) {
      throw Exception('Ingresa un nombre para la categoría.');
    }
    if (!HabitModel.esCategoriaValida(normalizada)) {
      throw Exception(
        'Usa solo letras, números y espacios (mínimo 2 letras).',
      );
    }
    if (HabitModel.categoriasValidas
        .any((c) => c.toLowerCase() == normalizada.toLowerCase())) {
      throw Exception('Esa categoría ya existe.');
    }

    final nueva = CustomCategoryModel(
      id: '',
      userId: userId,
      nombre: normalizada,
      iconoClave: iconoClave,
      colorIndex: colorIndex,
      fechaCreacion: DateTime.now(),
    );

    final ref = await _db
        .collection('users')
        .doc(userId)
        .collection('custom_categories')
        .add(nueva.toMap());

    return CustomCategoryModel(
      id: ref.id,
      userId: nueva.userId,
      nombre: nueva.nombre,
      iconoClave: nueva.iconoClave,
      colorIndex: nueva.colorIndex,
      fechaCreacion: nueva.fechaCreacion,
    );
  }

  /// Elimina una categoría personalizada y reasigna sus hábitos a `Otro` sin afectar rachas ni historial.
  Future<int> eliminarCategoriaPersonalizada({
    required String userId,
    required CustomCategoryModel categoria,
  }) async {
    final todos = await obtenerTodosLosHabitos(userId);
    final lower = categoria.nombre.trim().toLowerCase();
    final afectados = todos
        .where((h) => h.categoria.trim().toLowerCase() == lower)
        .toList();

    const maxOps = 400;
    for (int i = 0; i < afectados.length; i += maxOps) {
      final batch = _db.batch();
      final fin =
          (i + maxOps < afectados.length) ? i + maxOps : afectados.length;
      for (int j = i; j < fin; j++) {
        batch.update(
          _db.collection('habits').doc(afectados[j].id),
          {'categoria': HabitModel.categoriaOtro},
        );
      }
      await batch.commit();
    }

    await _db
        .collection('users')
        .doc(userId)
        .collection('custom_categories')
        .doc(categoria.id)
        .delete();

    return afectados.length;
  }

  Stream<Map<String, bool>> obtenerLogsPorFecha(String userId, DateTime fecha) {
    final fechaStr = formatearFecha(fecha);
    return _db
        .collection('habit_logs')
        .where('userId', isEqualTo: userId)
        .where('fecha', isEqualTo: fechaStr)
        .snapshots()
        .map((snapshot) {
      final mapa = <String, bool>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        mapa[data['habitId'] as String] = (data['completado'] as bool?) ?? false;
      }
      return mapa;
    });
  }

  Future<void> registrarCheckIn({
    required HabitModel habito,
    required DateTime fecha,
    required bool completado,
  }) async {
    final fechaStr = formatearFecha(fecha);
    final logId = '${habito.id}_$fechaStr';

    final log = HabitLogModel(
      id: logId,
      habitId: habito.id,
      userId: habito.userId,
      fecha: fechaStr,
      completado: completado,
      timestampRegistro: DateTime.now(),
    );

    await _db.collection('habit_logs').doc(logId).set(log.toMap());
    await _recalcularRachas(habito);
  }

  Future<void> _recalcularRachas(HabitModel habito) async {
    final query = await _db
        .collection('habit_logs')
        .where('userId', isEqualTo: habito.userId)
        .where('habitId', isEqualTo: habito.id)
        .get();

    final fechasCompletadas = <String>{};
    for (final doc in query.docs) {
      final data = doc.data();
      if (data['completado'] == true && data['fecha'] is String) {
        fechasCompletadas.add(data['fecha'] as String);
      }
    }

    final resultado = StreakCalculator.calcular(
      diasSemana: habito.diasSemana,
      fechasCompletadas: fechasCompletadas,
    );

    await _db.collection('habits').doc(habito.id).update({
      'rachaActual': resultado.rachaActual,
      'mejorRacha': resultado.mejorRacha,
    });
  }

  /// Consulta todos los hábitos del usuario, incluidos los archivados (HU-19).
  Future<List<HabitModel>> obtenerTodosLosHabitos(String userId) async {
    final snapshot = await _db
        .collection('habits')
        .where('userId', isEqualTo: userId)
        .get();
    return snapshot.docs
        .map((doc) => HabitModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Consulta los logs de cumplimiento en un rango de fechas acotado (RNF-07).
  Future<List<HabitLogModel>> obtenerLogsPorRango(
    String userId,
    DateTime desde,
    DateTime hasta,
  ) async {
    final snapshot = await _db
        .collection('habit_logs')
        .where('userId', isEqualTo: userId)
        .where('fecha', isGreaterThanOrEqualTo: formatearFecha(desde))
        .where('fecha', isLessThanOrEqualTo: formatearFecha(hasta))
        .get();
    return snapshot.docs
        .map((doc) => HabitLogModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Verifica al abrir la app si algún hábito con racha > 0 perdió su racha por días programados incumplidos.
  Future<void> sincronizarRachasVencidas(
    List<HabitModel> habitos, {
    DateTime? referenciaHoy,
  }) async {
    for (final habito in habitos) {
      if (!habito.estadoActivo || habito.rachaActual <= 0) continue;

      final query = await _db
          .collection('habit_logs')
          .where('userId', isEqualTo: habito.userId)
          .where('habitId', isEqualTo: habito.id)
          .get();

      final fechasCompletadas = <String>{};
      for (final doc in query.docs) {
        final data = doc.data();
        if (data['completado'] == true && data['fecha'] is String) {
          fechasCompletadas.add(data['fecha'] as String);
        }
      }

      final resultado = StreakCalculator.calcular(
        diasSemana: habito.diasSemana,
        fechasCompletadas: fechasCompletadas,
        referenciaHoy: referenciaHoy,
      );

      final nuevaMejor = resultado.mejorRacha > habito.mejorRacha
          ? resultado.mejorRacha
          : habito.mejorRacha;

      if (resultado.rachaActual != habito.rachaActual ||
          nuevaMejor != habito.mejorRacha) {
        await _db.collection('habits').doc(habito.id).update({
          'rachaActual': resultado.rachaActual,
          'mejorRacha': nuevaMejor,
        });
      }
    }
  }
}
