// Con la pelea entera en 2D (como sale de serie), el plan y el parte de cada
// asalto se ven encima del dibujo, también en un móvil bajo.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/theme/app_theme.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 78, grappling: 76, submissions: 74, takedownDefense: 76,
      power: 76, cardio: 78, chin: 99, discipline: 65,
      injuryProneness: 90, fightIq: 76, charisma: 60,
    );

Future<void> _corre(WidgetTester t, int n) async {
  for (int k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  testWidgets('el parte se ve en 2D en un móvil bajo', (t) async {
    final bool antes = AppPrefs.peleaEn2D;
    AppPrefs.peleaEn2D = true;
    addTearDown(() => AppPrefs.peleaEn2D = antes);
    sembrarAzar(11);
    t.view.physicalSize = const Size(720, 1280);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        theme: AppTheme.theme,
        home: FightScreen(playerFighter: _f('Juan Prueba'), opponentFighter: _f('Marco Rival'), plan: PlanDePelea.barbilla, trabajoDelPlan: 1)));
    await _corre(t, 4);
    await t.tap(find.text('QUE SUENE LA CAMPANA'));
    await _corre(t, 12);
    expect(find.byKey(const Key('parteDelAsalto')), findsOneWidget, reason: 'el plan, antes de salir');
    for (int i = 0; i < 5; i++) {
      await t.tap(find.text('AVANZAR'), warnIfMissed: false);
      await _corre(t, 160);
    }
    expect(find.byKey(const Key('parteDelAsalto')), findsOneWidget, reason: 'el parte, en el descanso');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });
}
