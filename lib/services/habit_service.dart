import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/habit_log_model.dart';
import '../models/habit_model.dart';

class HabitService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final DateFormat _formatoFecha = DateFormat('yyyy-MM-dd');

  String formatearFecha(DateTime fecha) => _formatoFecha.format(fecha);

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
    DateTime? fechaMasAntigua;

    for (final doc in query.docs) {
      final data = doc.data();
      if (data['completado'] == true) {
        final fStr = data['fecha'] as String;
        fechasCompletadas.add(fStr);
        final parsed = DateTime.tryParse(fStr);
        if (parsed != null &&
            (fechaMasAntigua == null || parsed.isBefore(fechaMasAntigua))) {
          fechaMasAntigua = parsed;
        }
      }
    }

    final hoy = DateTime.now();
    final hoySoloFecha = DateTime(hoy.year, hoy.month, hoy.day);

    int rachaActual = 0;
    DateTime cursor = hoySoloFecha;
    for (int i = 0; i < 365; i++) {
      if (habito.diasSemana.contains(cursor.weekday)) {
        final str = formatearFecha(cursor);
        if (fechasCompletadas.contains(str)) {
          rachaActual++;
        } else if (cursor != hoySoloFecha) {
          break;
        }
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }

    int mejorRacha = rachaActual;
    if (fechaMasAntigua != null) {
      int rachaTemp = 0;
      DateTime iter = DateTime(
        fechaMasAntigua.year,
        fechaMasAntigua.month,
        fechaMasAntigua.day,
      );
      while (!iter.isAfter(hoySoloFecha)) {
        if (habito.diasSemana.contains(iter.weekday)) {
          if (fechasCompletadas.contains(formatearFecha(iter))) {
            rachaTemp++;
            if (rachaTemp > mejorRacha) mejorRacha = rachaTemp;
          } else {
            rachaTemp = 0;
          }
        }
        iter = iter.add(const Duration(days: 1));
      }
    }

    await _db.collection('habits').doc(habito.id).update({
      'rachaActual': rachaActual,
      'mejorRacha': mejorRacha,
    });
  }
}
