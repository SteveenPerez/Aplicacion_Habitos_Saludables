import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/main.dart';

void main() {
  testWidgets('Verifica carga inicial de HabitosSaludablesApp', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitosSaludablesApp());

    expect(find.text('Validacion en Vivo - Backend Sprint 2'), findsOneWidget);
    expect(find.text('Correo de prueba'), findsOneWidget);
    expect(find.text('Contrasena de prueba (min. 6 caracteres)'), findsOneWidget);
    expect(find.text('Ejecutar Prueba Auth + CRUD + Rachas'), findsOneWidget);
  });

  testWidgets('Valida campos vacios antes de invocar Firebase', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitosSaludablesApp());

    await tester.tap(find.text('Ejecutar Prueba Auth + CRUD + Rachas'));
    await tester.pump();

    expect(
      find.text('Ingresa un correo valido y una contrasena de al menos 6 caracteres.'),
      findsOneWidget,
    );
  });
}
