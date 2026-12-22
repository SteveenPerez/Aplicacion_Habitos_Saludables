import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/models/custom_category_model.dart';
import 'package:habitos_saludable/models/habit_model.dart';
import 'package:habitos_saludable/services/auth_service.dart';
import 'package:habitos_saludable/services/habit_service.dart';

void main() {
  // PNG 1x1 válido mínimo (firma 89 50 4E 47 0D 0A 1A 0A)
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

    test('acepta Otro y categorias personalizadas validas, rechaza invalidas', () {
      expect(
        () => HabitService.validarHabito(crearBase(categoria: 'Otro')),
        returnsNormally,
      );
      expect(
        () => HabitService.validarHabito(crearBase(categoria: 'Higiene dental')),
        returnsNormally,
      );
      expect(
        () => HabitService.validarHabito(crearBase(categoria: '')),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(categoria: 'ab')),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(categoria: 'a' * 26)),
        throwsException,
      );
      expect(
        () => HabitService.validarHabito(crearBase(categoria: 'Mala<script>')),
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

  group('AuthService.validarFotoUrl, codificarImagenBase64 y normalizarNombre', () {
    test('normaliza espacios multiples en nombre', () {
      expect(
        AuthService.normalizarNombre('  Steveen   Pérez   Polania  '),
        'Steveen Pérez Polania',
      );
    });

    test('acepta null, vacio, preset y PNG/JPEG Base64 validos', () {
      expect(AuthService.validarFotoUrl(null), isNull);
      expect(AuthService.validarFotoUrl('   '), isNull);
      expect(AuthService.validarFotoUrl('preset:leaf'), 'preset:leaf');

      final dataUriPng = AuthService.codificarImagenBase64(validPngBytes);
      expect(dataUriPng.startsWith('data:image/png;base64,'), isTrue);
      expect(AuthService.validarFotoUrl(dataUriPng), dataUriPng);
      expect(AuthService.decodificarImagenBase64(dataUriPng), isNotNull);

      final jpegBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);
      final dataUriJpeg = AuthService.codificarImagenBase64(jpegBytes);
      expect(dataUriJpeg.startsWith('data:image/jpeg;base64,'), isTrue);
      expect(AuthService.validarFotoUrl(dataUriJpeg), dataUriJpeg);
    });

    test('rechaza URLs externas, SVG, bytes falsos y tamano excesivo', () {
      expect(
        () => AuthService.validarFotoUrl('http://inseguro.com/avatar.png'),
        throwsException,
      );
      expect(
        () => AuthService.validarFotoUrl('https://ejemplo.com/avatar.png'),
        throwsException,
      );
      expect(
        () => AuthService.validarFotoUrl(
          'data:image/svg+xml;base64,${base64Encode(utf8.encode('<svg></svg>'))}',
        ),
        throwsException,
      );

      final bytesFalsos = Uint8List.fromList(utf8.encode('not-an-image'));
      expect(
        () => AuthService.codificarImagenBase64(bytesFalsos),
        throwsException,
      );
      expect(
        () => AuthService.validarFotoUrl(
          'data:image/png;base64,${base64Encode(bytesFalsos)}',
        ),
        throwsException,
      );

      final bytesGrandes = Uint8List(60000);
      bytesGrandes[0] = 0xFF;
      bytesGrandes[1] = 0xD8;
      bytesGrandes[2] = 0xFF;
      expect(
        () => AuthService.codificarImagenBase64(bytesGrandes),
        throwsException,
      );
    });
  });

  group('CustomCategoryModel.sugerirIcono', () {
    test('detecta palabras clave en 4 idiomas sin tildes y mantiene 84 iconos (3 paginas 7x4)', () {
      expect(CustomCategoryModel.catalogoIconos.length, 84);
      expect(
        CustomCategoryModel.catalogoIconos.map((e) => e.clave).toSet().length,
        84,
      );
      expect(CustomCategoryModel.catalogoIconos.first.clave, 'sparkle');

      expect(CustomCategoryModel.sugerirIcono('Sacar al perro'), 'pets');
      expect(CustomCategoryModel.sugerirIcono('Higiene dental'), 'dental');
      expect(CustomCategoryModel.sugerirIcono('Ahorro mensual'), 'finance');
      expect(CustomCategoryModel.sugerirIcono('Vitaminas'), 'pill');
      expect(CustomCategoryModel.sugerirIcono('Read books'), 'book');
      expect(CustomCategoryModel.sugerirIcono('Estudiar'), 'book');
      expect(CustomCategoryModel.sugerirIcono('Inglés'), 'language');
      expect(CustomCategoryModel.sugerirIcono('Programar'), 'code');
      expect(CustomCategoryModel.sugerirIcono('Fútbol'), 'soccer');
      expect(CustomCategoryModel.sugerirIcono('Podcast'), 'podcast');
      expect(CustomCategoryModel.sugerirIcono('Reciclar'), 'trash');
      expect(CustomCategoryModel.sugerirIcono('Viaje a la playa'), 'travel');
      expect(CustomCategoryModel.sugerirIcono('Cuidado de la PIEL'), 'skincare');
      expect(CustomCategoryModel.sugerirIcono('xyzqw'), isNull);
      expect(CustomCategoryModel.sugerirIcono(''), isNull);

      expect(CustomCategoryModel.paginaDeIcono('pets'), 0);
      expect(CustomCategoryModel.paginaDeIcono('code'), 1);
      expect(CustomCategoryModel.paginaDeIcono('podcast'), 2);
    });
  });
}
