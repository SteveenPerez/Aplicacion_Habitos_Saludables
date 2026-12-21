import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/models/habit_log_model.dart';
import 'package:habitos_saludable/models/habit_model.dart';
import 'package:habitos_saludable/models/user_model.dart';

void main() {
  group('Modelos de datos', () {
    test('HabitModel.categoriasValidas incluye las 5 categorias de RF-04 y Otro', () {
      expect(
        HabitModel.categoriasValidas,
        const [
          'Hidratación',
          'Ejercicio',
          'Alimentación',
          'Sueño',
          'Bienestar Mental',
          'Otro',
        ],
      );
    });

    test('HabitModel serializa y deserializa conservando valores por defecto', () {
      final fecha = DateTime(2026, 12, 7, 10, 30);
      final habito = HabitModel(
        id: 'hab_01',
        userId: 'usr_01',
        titulo: 'Tomar 2L de agua',
        categoria: 'Hidratación',
        diasSemana: const [1, 3, 5],
        fechaCreacion: fecha,
      );

      final map = habito.toMap();
      final reconstruido = HabitModel.fromMap(map, 'hab_01');

      expect(reconstruido.id, 'hab_01');
      expect(reconstruido.userId, 'usr_01');
      expect(reconstruido.titulo, 'Tomar 2L de agua');
      expect(reconstruido.categoria, 'Hidratación');
      expect(reconstruido.diasSemana, [1, 3, 5]);
      expect(reconstruido.rachaActual, 0);
      expect(reconstruido.mejorRacha, 0);
      expect(reconstruido.estadoActivo, isTrue);
      expect(reconstruido.fechaCreacion, fecha);
    });

    test('HabitLogModel serializa timestampRegistro y soporta legado fechaRegistro', () {
      final fecha = DateTime(2026, 12, 14, 8, 0);
      final log = HabitLogModel(
        id: 'hab_01_2026-12-14',
        habitId: 'hab_01',
        userId: 'usr_01',
        fecha: '2026-12-14',
        completado: true,
        timestampRegistro: fecha,
      );

      final map = log.toMap();
      expect(map.containsKey('timestampRegistro'), isTrue);
      expect(map.containsKey('fechaRegistro'), isFalse);

      final desdeActual = HabitLogModel.fromMap(map, log.id);
      expect(desdeActual.timestampRegistro, fecha);

      final mapaLegado = {
        'habitId': 'hab_01',
        'userId': 'usr_01',
        'fecha': '2026-12-14',
        'completado': true,
        'fechaRegistro': Timestamp.fromDate(fecha),
      };
      final desdeLegado = HabitLogModel.fromMap(mapaLegado, log.id);
      expect(desdeLegado.timestampRegistro, fecha);
    });

    test('UserModel serializa y deserializa campos correctamente', () {
      final fecha = DateTime(2026, 12, 7, 9, 0);
      final usuario = UserModel(
        uid: 'usr_123',
        nombre: 'Steveen Perez',
        email: 'steveen@ejemplo.com',
        fechaCreacion: fecha,
      );

      final map = usuario.toMap();
      final reconstruido = UserModel.fromMap(map);

      expect(reconstruido.uid, 'usr_123');
      expect(reconstruido.nombre, 'Steveen Perez');
      expect(reconstruido.email, 'steveen@ejemplo.com');
      expect(reconstruido.fechaCreacion, fecha);
    });
  });
}
