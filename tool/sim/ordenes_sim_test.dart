// Medida, no test: qué pasa de verdad con cada orden (y con cada plan de
// campamento) según lo mejor o peor que seas que el rival. PELEAS por variable
// de entorno.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/plan_de_pelea.dart';

Fighter _f(String nombre, int nivel) => Fighter(
      name: nombre, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel,
      takedownDefense: nivel, power: nivel, cardio: nivel,
      chin: nivel, discipline: 60, injuryProneness: 70,
      fightIq: nivel, charisma: 60,
    )..wins = 16;

void _mide(String que, int yo, int el, Tactic orden, PlanDePelea? plan, int n) {
  sembrarAzar(11);
  int intentos = 0, derribos = 0, golpes = 0, llaves = 0, gana = 0, ko = 0, sub = 0, minutos = 0, dePie = 0, caidas = 0;
  double aireSuyo = 0;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final a = _f('A', yo), b = _f('B', el);
    if (plan != null) e.ponerPlan(plan, deA: true, trabajo: 1);
    int g = 0;
    while (!e.isFinished && g++ < 40) {
      e.playNextMinute(a, orden, b, e.decidirTactica(b, a, esLadoA: false));
      minutos++;
      if (e.currentState == FightState.standing) dePie++;
      aireSuyo += b.currentStamina;
    }
    intentos += e.derribosIntentadosA;
    derribos += e.takedownsA;
    golpes += e.sigStrikesA;
    llaves += e.subAttemptsA;
    caidas += e.knockdownsA;
    if (e.fightWinner == a) {
      gana++;
      if (isKoMethod(e.winMethod)) ko++;
      if (e.winMethod.contains('Sumis') || e.winMethod.contains('SUB') || e.winMethod.contains('Sub')) sub++;
    }
  }
  sembrarAzar(null);
  String r(num x) => (x / n).toStringAsFixed(2);
  print('ORD| ${que.padRight(22)} ${yo}v$el  gana ${(gana * 100 / n).toStringAsFixed(0)}%  ko ${(ko * 100 / n).toStringAsFixed(0)}%  sub ${(sub * 100 / n).toStringAsFixed(0)}%'
      '  derribos ${r(derribos)}/${r(intentos)}  golpes ${r(golpes)}  llaves ${r(llaves)}  caidas ${r(caidas)}'
      '  dePie ${(dePie * 100 / minutos).toStringAsFixed(0)}%  aireRival ${(aireSuyo / minutos).toStringAsFixed(0)}');
}

void main() {
  test('las órdenes y el plan', () {
    final int n = int.parse(Platform.environment['PELEAS'] ?? '1500');
    for (final (int yo, int el) in const [(66, 80), (75, 75), (84, 70)]) {
      for (final Tactic t in Tactic.values) {
        _mide(t.name, yo, el, t, null, n);
      }
      for (final PlanDePelea p in PlanDePelea.values) {
        _mide('plan ${p.name}', yo, el, Tactic.balanced, p, n);
        if (tacticaDelPlan(p) != Tactic.balanced) _mide('plan ${p.name}+orden', yo, el, tacticaDelPlan(p), p, n);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 30)));
}
