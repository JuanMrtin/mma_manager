import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  setUpAll(fuentesDeVerdad);
  for (final p in [PlanDePelea.derribo, PlanDePelea.ritmo]) {
    testWidgets('foto del plan ${p.name}', (t) async {
      sembrarAzar(11);
      t.view.physicalSize = const Size(1080, 2340);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          builder: enmarcada,
          home: FightScreen(playerFighter: _f('Juan Prueba'), opponentFighter: _f('Marco Rival'), plan: p, trabajoDelPlan: 1)));
      await t.pump(const Duration(milliseconds: 500));
      await t.tap(find.text('QUE SUENE LA CAMPANA'));
      await t.pump(const Duration(seconds: 2));
      await foto(t, 'orden', '${p.name}_1_empieza');
      for (int i = 0; i < 5; i++) {
        final b = find.text('AVANZAR');
        if (b.evaluate().isEmpty) break;
        await t.tap(b, warnIfMissed: false);
        for (int k = 0; k < 12; k++) {
          await t.pump(const Duration(milliseconds: 500));
        }
      }
      await foto(t, 'orden', '${p.name}_2_tras_el_asalto');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    });
  }
}
