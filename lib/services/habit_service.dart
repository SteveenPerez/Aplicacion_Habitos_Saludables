import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';
import 'streak_calculator.dart';

class HabitService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String formatearFecha(DateTime fecha) => StreakCalculator.formatearFecha(fecha);

  Future<String> crearHabito(HabitModel habito) async {
    if (habito.titulo.trim().isEmpty) {
      throw Exception('El titulo del habito es obligatorio.');
    }
    if (habito.diasSemana.isEmpty) {
      throw Exception('Debes seleccionar al menos un dia de la semana.');
    }
    if (!HabitModel.categoriasValidas.contains(habito.categoria)) {
      throw Exception('La categoria seleccionada no es valida.');
    }

    final docRef = await _db.collection('habits').add(habito.toMap());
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
    await _db.collection('habits').doc(habito.id).update({
      'titulo': habito.titulo.trim(),
      'descripcion': habito.descripcion.trim(),
      'categoria': habito.categoria,
      'diasSemana': habito.diasSemana,
      'horaRecordatorio': habito.horaRecordatorio,
    });
  }

  Future<void> archivarHabito(String habitId) async {
    await _db.collection('habits').doc(habitId).update({
      'estadoActivo': false,
    });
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
}
