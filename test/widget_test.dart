import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/main.dart';
import 'package:habitos_saludable/providers/auth_provider.dart';
import 'package:habitos_saludable/providers/habit_provider.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget construirAppPrueba() {
    return HabitosSaludablesApp(
      authProvider: AuthProvider(escucharSesion: false),
      habitProvider: HabitProvider(),
    );
  }

  testWidgets('Renderiza AuthScreen inicialmente sin sesión activa',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    expect(find.text('Hábitos Saludables'), findsOneWidget);
    expect(find.text('Iniciar Sesión'), findsNWidgets(2));
    expect(find.text('Registrarse'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
  });

  testWidgets('Valida campos vacíos en AuthScreen antes de llamar Firebase',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar Sesión'));
    await tester.pump();

    expect(find.text('Ingresa tu correo electrónico.'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña.'), findsOneWidget);
  });

  testWidgets('Cambia a modo registro y abre diálogo de recuperación',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    await tester.tap(find.text('Registrarse'));
    await tester.pump();

    expect(find.text('Nombre completo'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Crear cuenta'), findsOneWidget);

    await tester.tap(find.text('Iniciar Sesión').first);
    await tester.pump();

    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.pumpAndSettle();

    expect(find.text('Recuperar contraseña'), findsOneWidget);
  });
}
