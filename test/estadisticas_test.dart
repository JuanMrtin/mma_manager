// Estadísticas oficiales (lib/estadisticas.dart): que salgan en cifras de MMA
// real, que se guarden con la pelea y que la carrera las sume bien.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String n, {int golpeo = 72}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: golpeo, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 70,
      injuryProneness: 75, fightIq: 72, charisma: 60,
    );

void main() {
  test('precisión de golpeo y de derribo en cifras de verdad', () {
    int g = 0, gl = 0, d = 0, di = 0;
    for (int i = 0; i < 400; i++) {
      final a = _f('A'), b = _f('B');
      final e = FightEngine(rng: Random(i))..maxRounds = 3;
      a.resetFightStatus();
      b.resetFightStatus();
      while (!e.isFinished) {
        e.playNextMinute(a, Tactic.balanced, b, Tactic.takedownHeavy);
      }
      final s = e.estadisticasDe(a);
      g += s.golpes + s.golpesRival;
      gl += s.golpesLanzados + s.golpesLanzadosRival;
      d += s.derribos + s.derribosRival;
      di += s.derribosIntentados + s.derribosIntentadosRival;
      expect(s.golpesLanzados, greaterThanOrEqualTo(s.golpes));
      expect(s.derribosIntentados, greaterThanOrEqualTo(s.derribos));
    }
    expect(g / gl, inInclusiveRange(0.38, 0.55), reason: 'la media de la UFC ronda el 45%');
    expect(d / di, inInclusiveRange(0.25, 0.65));
  });

  test('quien pega mejor es más preciso', () {
    final e = FightEngine(rng: Random(1))..maxRounds = 3;
    final a = _f('A', golpeo: 90), b = _f('B', golpeo: 55);
    a.resetFightStatus();
    b.resetFightStatus();
    while (!e.isFinished) {
      e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
    }
    final s = e.estadisticasDe(a);
    if (s.golpes > 0 && s.golpesRival > 0) {
      expect(s.golpes / s.golpesLanzados, greaterThan(s.golpesRival / s.golpesLanzadosRival));
    }
    expect(e.estadisticasDe(b).golpes, s.golpesRival, reason: 'desde el otro lado, al revés');
  });

  test('se guardan y la carrera las suma', () {
    const s = EstadisticasPelea(
      golpes: 40, golpesLanzados: 90, derribos: 2, derribosIntentados: 5, caidas: 1, sumisiones: 1,
      controlSeg: 180, golpesRival: 30, golpesLanzadosRival: 100, derribosRival: 0,
      derribosIntentadosRival: 4, caidasRival: 0, sumisionesRival: 0, controlSegRival: 0,
    );
    final t = EstadisticasPelea.fromJson(s.toJson())!;
    expect(t.golpesLanzados, 90);
    expect(t.derribosIntentadosRival, 4);
    final c = EstadisticasCarrera.de([(s, 900), (s, 900)]);
    expect(c.precisionGolpeo, 44);
    expect(c.defensaGolpeo, 70);
    expect(c.defensaDerribo, 100);
    expect(c.golpesPorMinuto, closeTo(80 / 30, 0.01));
    expect(textoControl(185), '3:05');
  });
}
