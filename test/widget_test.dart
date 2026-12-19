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
    expect(find.text('Confirmar contraseña'), findsOneWidget);
    expect(find.text('Términos y Condiciones'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Crear cuenta'), findsOneWidget);

    await tester.tap(find.text('Iniciar Sesión').first);
    await tester.pump();

    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.pumpAndSettle();

    expect(find.text('Recuperar contraseña'), findsOneWidget);
  });

  testWidgets(
      'Valida contraseña mínima de 6 caracteres, coincidencia y términos en registro',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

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
      '12345',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirmar contraseña'),
      '123456',
    );

    final btnCrear = find.widgetWithText(FilledButton, 'Crear cuenta');
    await tester.ensureVisible(btnCrear);
    await tester.pumpAndSettle();
    await tester.tap(btnCrear);
    await tester.pumpAndSettle();

    expect(
      find.text('La contraseña debe tener al menos 6 caracteres.'),
      findsOneWidget,
    );
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
    expect(
      find.text('Debes aceptar los Términos y Condiciones para registrarte.'),
      findsOneWidget,
    );
  });

  testWidgets('Permite leer y aceptar Términos y Condiciones desde el modal',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();

    final linkTerminos = find.text('Términos y Condiciones');
    await tester.ensureVisible(linkTerminos);
    await tester.pumpAndSettle();
    await tester.tap(linkTerminos);
    await tester.pumpAndSettle();

    expect(find.textContaining('1. Uso de la aplicación'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Aceptar'));
    await tester.pumpAndSettle();

    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
  });

  testWidgets('Limpia la contraseña al cambiar de Iniciar Sesión a Registrarse',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'MiClaveAnterior1',
    );

    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();

    final campoPassRegistro = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Contraseña'),
    );
    expect(campoPassRegistro.controller?.text, isEmpty);
  });

  testWidgets(
      'Desactiva autorrelleno de credenciales en Iniciar Sesión y Registrarse',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    expect(find.byType(AutofillGroup), findsNothing);
    final camposLogin = tester.widgetList<EditableText>(
      find.byType(EditableText),
    );
    expect(camposLogin.length, 2);
    for (final editable in camposLogin) {
      expect(editable.autofillHints, isNull);
      expect(editable.autocorrect, isFalse);
      expect(editable.enableSuggestions, isFalse);
      expect(editable.enableIMEPersonalizedLearning, isFalse);
    }

    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();

    expect(find.byType(AutofillGroup), findsNothing);
    final camposRegistro = tester.widgetList<EditableText>(
      find.byType(EditableText),
    );
    expect(camposRegistro.length, 4);
    for (final editable in camposRegistro) {
      expect(editable.autofillHints, isNull);
      expect(editable.enableSuggestions, isFalse);
      expect(editable.enableIMEPersonalizedLearning, isFalse);
    }
  });

  testWidgets('Muestra indicador de fortaleza de contraseña en registro',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    await tester.tap(find.text('Registrarse'));
    await tester.pumpAndSettle();

    final campoPass = find.widgetWithText(TextFormField, 'Contraseña');
    await tester.enterText(campoPass, '1234');
    await tester.pump();
    expect(find.text('Seguridad: Débil'), findsOneWidget);

    await tester.enterText(campoPass, 'Clave123');
    await tester.pump();
    expect(find.text('Seguridad: Media'), findsOneWidget);

    await tester.enterText(campoPass, 'ClaveSegura123!');
    await tester.pump();
    expect(find.text('Seguridad: Fuerte'), findsOneWidget);
  });

  testWidgets('Presionar Enter en contraseña envía el formulario de login',
      (WidgetTester tester) async {
    await tester.pumpWidget(construirAppPrueba());

    final campoPass = find.byKey(const ValueKey<String>('login_password'));
    await tester.enterText(campoPass, 'Clave123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Ingresa tu correo electrónico.'), findsOneWidget);
  });
}
