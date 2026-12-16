import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/models/habit_model.dart';
import 'package:habitos_saludable/services/auth_service.dart';
import 'package:habitos_saludable/services/habit_service.dart';

void main() {
  HabitModel crearBase({
    String titulo = 'Tomar 2L de agua',
    String descripcion = 'Hidratación constante',
    String categoria = 'Hidratación',
    List<int> diasSemana = const [1, 2, 3, 4, 5],
  }) {
    return HabitModel(
      id: 'h1',
      userId: 'u1',
      titulo: titulo,
      descripcion: descripcion,
      categoria: categoria,
      diasSemana: diasSemana,
      fechaCreacion: DateTime(2026, 12, 16),
    );
  }

  group('HabitService.validarHabito', () {
    test('acepta habito valido', () {
      expect(() => HabitService.validarHabito(crearBase()), returnsNormally);
    });

    test('rechaza titulo vacio o menor a 3 caracteres', () {
      expect(
        () => HabitService.validarHabito(crearBase(titulo: '   ')),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(titulo: 'ab')),
        throwsException,
      );
    });

    test('rechaza titulo mayor a 50 caracteres y descripcion mayor a 200', () {
      expect(
        () => HabitService.validarHabito(crearBase(titulo: 'a' * 51)),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(descripcion: 'd' * 201)),
        throwsException,
      );
    });

    test('rechaza categoria invalida, dias vacios, fuera de rango o duplicados', () {
      expect(
        () => HabitService.validarHabito(crearBase(categoria: 'Otro')),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(diasSemana: const [])),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(diasSemana: const [0, 2])),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(diasSemana: const [1, 8])),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(diasSemana: const [1, 1, 2])),
        throwsException,
      );
    });
  });

  group('AuthService.validarFotoUrl y normalizarNombre', () {
    test('normaliza espacios multiples en nombre', () {
      expect(
        AuthService.normalizarNombre('  Steveen   Pérez   Polania  '),
        'Steveen Pérez Polania',
      );
    });

    test('acepta null, vacio, preset y URL https valida; rechaza http e invalidas', () {
      expect(AuthService.validarFotoUrl(null), isNull);
      expect(AuthService.validarFotoUrl('   '), isNull);
      expect(AuthService.validarFotoUrl('preset:leaf'), 'preset:leaf');
      expect(
        AuthService.validarFotoUrl('https://ejemplo.com/avatar.png'),
        'https://ejemplo.com/avatar.png',
      );

      expect(
        () => AuthService.validarFotoUrl('http://inseguro.com/avatar.png'),
        throwsException,
      );
      expect(
        () => AuthService.validarFotoUrl('https://sinpunto/foto'),
        throwsException,
      );
      expect(
        () => AuthService.validarFotoUrl('https://ejemplo.com/${'a' * 300}'),
        throwsException,
      );
    });
  });
}
