import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Importamos nuestro main.dart
import 'package:mma_manager/main.dart';

void main() {
  testWidgets('Carga inicial de la app', (WidgetTester tester) async {
    // Construimos nuestra app y disparamos un frame.
    // ¡Aquí está la solución! Cambiamos MyApp() por MMAManagerApp()
    await tester.pumpWidget(const MMAManagerApp());

    // Como hemos cambiado toda la interfaz, dejamos un test vacío 
    // simplemente para que el archivo compile sin errores.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}