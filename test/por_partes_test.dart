// Lo que se construye por partes (lib/widgets/por_partes.dart): al abrir, solo
// lo que se ve; con la página quieta, el resto, sin que falte nada.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/widgets/por_partes.dart';

void main() {
  int hechas = 0;
  setUp(() => hechas = 0);

  List<Widget> filas(int n) => [
        for (int i = 0; i < n; i++)
          Builder(builder: (_) {
            hechas++;
            return SizedBox(height: 100, child: Text('fila $i'));
          }),
      ];

  Widget app(Widget w) => MaterialApp(home: Scaffold(body: w));

  testWidgets('una lista abre con lo que se ve y prepara lo de debajo', (t) async {
    await t.pumpWidget(app(ListaPorPartes(hasta: 700, children: filas(40))));
    // 600 de alto: seis filas, y ni una más de las que asoman.
    expect(hechas, lessThanOrEqualTo(7));
    await t.pumpAndSettle();
    expect(hechas, inInclusiveRange(13, 14), reason: '700 más por debajo, cada fila una sola vez');
    // Y se llega hasta el final.
    await t.scrollUntilVisible(find.text('fila 39'), 400);
    expect(find.text('fila 39'), findsOneWidget);
  });

  testWidgets('mientras entra la pantalla no se prepara nada de más', (t) async {
    await t.pumpWidget(app(Builder(
        builder: (c) => TextButton(
            onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(
                builder: (_) => Scaffold(body: ListaPorPartes(hasta: 700, children: filas(40))))),
            child: const Text('abrir')))));
    await t.tap(find.text('abrir'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(hechas, lessThanOrEqualTo(7));
    await t.pumpAndSettle();
    expect(hechas, greaterThanOrEqualTo(13));
  });

  testWidgets('otra página en el mismo sitio vuelve a empezar', (t) async {
    await t.pumpWidget(app(ListaPorPartes(clave: const PageStorageKey('a'), children: filas(40))));
    await t.pumpAndSettle();
    hechas = 0;
    await t.pumpWidget(app(ListaPorPartes(clave: const PageStorageKey('b'), children: filas(40))));
    expect(hechas, lessThanOrEqualTo(7));
    expect(find.byKey(const PageStorageKey('b')), findsOneWidget);
    await t.pumpAndSettle();
    expect(hechas, greaterThanOrEqualTo(13));
  });

  testWidgets('una columna por partes acaba con todos sus hijos', (t) async {
    await t.pumpWidget(app(SingleChildScrollView(child: ColumnaPorPartes(alAbrir: 3, children: filas(20)))));
    expect(find.byType(Text), findsNWidgets(3));
    await t.pumpAndSettle();
    expect(find.byType(Text), findsNWidgets(20));
    // Si llegan más, también.
    await t.pumpWidget(app(SingleChildScrollView(child: ColumnaPorPartes(alAbrir: 3, children: filas(25)))));
    await t.pumpAndSettle();
    expect(find.byType(Text), findsNWidgets(25));
  });
}
