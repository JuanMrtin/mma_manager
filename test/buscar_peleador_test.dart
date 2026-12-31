// Buscar a cualquiera desde Ranking, abrir su ficha y compararle. Con
// CAPTURAS=1 deja las fotos en build/capturas/buscar/.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/widgets/buscar_peleador_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

Future<void> _esperar(WidgetTester t, [int n = 10]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  setUpAll(fuentesDeVerdad);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.setTutorialVisto(true);
    Tutorial.instancia.saltar();
  });

  testWidgets('se busca, se abre la ficha y se compara', (t) async {
    t.view.physicalSize = const Size(1080, 1920);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final m = carreraConDinero();
    m.currentFighter
      ..wins = 6
      ..losses = 1
      ..kos = 4;
    final Fighter rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.name != m.currentFighter.name && f.rank == 1);
    final Fighter otro = m.mundo.firstWhere((f) => f.name != rival.name && f.name != m.currentFighter.name && m.ligaDeUn(f) != null);
    m.currentFighter.history.insert(
        0, FightRecord(opponentName: rival.name, result: 'W', method: 'DEC', round: 3, leagueName: 'AFL', ano: 2026, mes: 3));

    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: enmarcada, home: HomeScreen(manager: m)));
    await _esperar(t);

    Future<void> toca(Finder f) async {
      await t.ensureVisible(f);
      await _esperar(t, 2);
      await t.tap(f);
      await _esperar(t);
    }

    await toca(find.text('RANKING').last);
    await toca(find.byKey(const Key('buscarPeleador')));
    expect(find.byType(BuscarPeleador), findsOneWidget);
    // Sin escribir nada, tus rivales.
    expect(find.byKey(ValueKey('peleador-${rival.name}')), findsOneWidget);
    await foto(t, 'buscar', '01_sin_escribir');

    await t.enterText(find.byKey(const Key('campoDePeleador')), otro.name.split(' ').last);
    await _esperar(t);
    await foto(t, 'buscar', '02_escrito');
    await t.enterText(find.byKey(const Key('campoDePeleador')), 'zzzzqqq');
    await _esperar(t);
    expect(find.text('Nadie con ese nombre.'), findsOneWidget);

    await t.enterText(find.byKey(const Key('campoDePeleador')), rival.name);
    await _esperar(t);
    await toca(find.byKey(ValueKey('peleador-${rival.name}')));
    await foto(t, 'buscar', '03_ficha');
    expect(t.takeException(), isNull);

    await t.scrollUntilVisible(find.byKey(const Key('compararConmigo')), 300, scrollable: find.byType(Scrollable).last);
    await toca(find.byKey(const Key('compararConmigo')));
    expect(find.text('COMPARADOR'), findsOneWidget);
    await foto(t, 'buscar', '04_comparador');
    expect(t.takeException(), isNull);

    await t.scrollUntilVisible(find.byKey(const Key('compararConOtro')), 300, scrollable: find.byType(Scrollable).last);
    await toca(find.byKey(const Key('compararConOtro')));
    await t.enterText(find.byKey(const Key('campoDePeleador')), otro.name);
    await _esperar(t);
    await toca(find.byKey(ValueKey('peleador-${otro.name}')));
    expect(find.text('COMPARADOR'), findsOneWidget);
    await foto(t, 'buscar', '05_dos_cualesquiera');
    expect(t.takeException(), isNull);
  });
}
