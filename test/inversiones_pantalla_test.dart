// La app Inversiones: se abre desde el móvil de peleador y sigue en el de los
// negocios cuando dejas de pelear.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/inversiones_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/theme/app_theme.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

Future<void> _esperar(WidgetTester t, [int n = 8]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(fuentesDeVerdad);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('se ve lo tuyo, se invierte en un negocio y se compra parte de una promotora', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final m = carreraConDinero();
    final League barata = m.rankingDePopularidad.last;
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, builder: enmarcada, home: InversionesScreen(manager: m)));
    await _esperar(t);
    expect(find.text('Todavía no has invertido.'), findsOneWidget);

    await t.tap(find.byKey(const Key('inversiones_negocios')));
    await _esperar(t);
    await foto(t, 'inversiones', 'negocios');
    await t.tap(find.byKey(const Key('invertir_0')));
    await _esperar(t);
    expect(m.activeInvestments, hasLength(1));

    await t.tap(find.byKey(const Key('inversiones_promotoras')));
    await _esperar(t, 20);
    final boton = find.byKey(Key('socio_${barata.acronym}'));
    await t.scrollUntilVisible(boton, 300, scrollable: find.byType(Scrollable).last);
    await _esperar(t);
    await foto(t, 'inversiones', 'promotoras');
    await t.tap(boton);
    await _esperar(t);
    await t.tap(find.byKey(const Key('siDeInversiones')));
    await _esperar(t);
    expect(m.participaciones.single.liga, barata.acronym);

    // La promotora despega: tu parte vale más y rinde más.
    m.promotorasDelMundo.casas[barata.acronym]!.publico = 70;
    await t.tap(find.byKey(const Key('inversiones_tuyas')));
    await _esperar(t, 20);
    expect(find.byKey(Key('parte_${barata.acronym}')), findsOneWidget);
    await foto(t, 'inversiones', 'tuyas');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
