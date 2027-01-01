import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/theme/app_theme.dart';

import 'apoyo/capturas.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 78, grappling: 76, submissions: 74, takedownDefense: 76,
      power: 76, cardio: 78, chin: 78, discipline: 65,
      injuryProneness: 90, fightIq: 76, charisma: 60,
    );

Future<void> _corre(WidgetTester t, int n) async {
  for (int k = 0; k < n; k++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(fuentesDeVerdad);
  testWidgets('foto del plan con la pelea vista entera', (t) async {
    // Como en el juego: de salida, la pelea entera en 2D.
    AppPrefs.peleaEn2D = true;
    AppPrefs.soloTexto = false;
    sembrarAzar(11);
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        builder: enmarcada,
        home: FightScreen(playerFighter: _f('Juan Prueba'), opponentFighter: _f('Marco Rival'), plan: PlanDePelea.ritmo, trabajoDelPlan: 1)));
    await _corre(t, 5);
    await t.tap(find.text('QUE SUENE LA CAMPANA'));
    await _corre(t, 30);
    await foto(t, 'orden', '1_vestuario');
    for (int i = 0; i < 5; i++) {
      final b = find.text('AVANZAR');
      if (b.evaluate().isEmpty) break;
      await t.tap(b, warnIfMissed: false);
      if (i == 1) {
        await _corre(t, 25);
        await foto(t, 'orden', '2_peleando');
        await _corre(t, 20);
        await foto(t, 'orden', '3_peleando');
      }
      await _corre(t, 400);
    }
    await foto(t, 'orden', '4_descanso');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  });
}
