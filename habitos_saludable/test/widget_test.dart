import 'package:flutter_test/flutter_test.dart';
import 'package:habitos_saludable/main.dart';

void main() {
  testWidgets('Verifica carga inicial de HabitosSaludablesApp', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitosSaludablesApp());
    expect(find.text('Backend Firebase conectado correctamente'), findsOneWidget);
  });
}