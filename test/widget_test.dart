import 'package:cerbero/ui/screens/base_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la pantalla base muestra el nombre de la app', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BaseScreen()));
    expect(find.text('Cerbero'), findsOneWidget);
  });
}
