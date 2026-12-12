// El minuto de descanso (lib/esquina.dart): qué sugiere la esquina, qué hace
// cada consejo y que dura un asalto.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String n, {int nivel = 72}) => Fighter(
      name: n, nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    )..rank = 99;

void main() {
  test('la esquina sugiere según cómo va la pelea', () {
    expect(consejoRecomendado(asaltosAFavor: 0, aguante: 30, quedan: 2), ConsejoDeEsquina.respira);
    expect(consejoRecomendado(asaltosAFavor: -1, aguante: 80, quedan: 2), ConsejoDeEsquina.presion);
    expect(consejoRecomendado(asaltosAFavor: 1, aguante: 80, quedan: 1), ConsejoDeEsquina.cuidado);
    expect(consejoRecomendado(asaltosAFavor: 0, aguante: 80, quedan: 2), ConsejoDeEsquina.ajuste);
  });

  test('una esquina mejor rinde más, y la del rival sale de su ranking', () {
    expect(efectoDelConsejo(ConsejoDeEsquina.respira, 1).aguante,
        greaterThan(efectoDelConsejo(ConsejoDeEsquina.respira, 0).aguante));
    expect(efectoDelConsejo(ConsejoDeEsquina.presion, 1).formaPropia,
        greaterThan(efectoDelConsejo(ConsejoDeEsquina.presion, 0).formaPropia));
    expect(efectoDelConsejo(ConsejoDeEsquina.cuidado, 1).formaRival, lessThan(1));
    expect(calidadDeEsquinaPorRango(0), greaterThan(calidadDeEsquinaPorRango(12)));
    expect(calidadDeEsquinaPorRango(99), 0);
    for (final c in ConsejoDeEsquina.values) {
      expect(fraseDelConsejo(c, Random(1)), isNotEmpty);
      expect(nombreDelConsejo(c), isNotEmpty);
    }
  });

  test('respira se nota al momento; presión gasta cada minuto; todo dura un asalto', () {
    late Fighter a, b;
    late FightEngine engine;
    // Una pelea que llegue al segundo asalto.
    for (int semilla = 1;; semilla++) {
      a = _f('A')..resetFightStatus();
      b = _f('B')..resetFightStatus();
      engine = FightEngine(rng: Random(semilla))..maxRounds = 3;
      for (int i = 0; i < 5 && !engine.isFinished; i++) {
        engine.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
      }
      if (!engine.isFinished) break;
    }
    expect(engine.currentRound, 2);
    a.currentStamina = 50;
    engine.aplicarConsejo(a, ConsejoDeEsquina.respira, 1, ladoA: true);
    expect(a.currentStamina, 53);
    expect(engine.consejoA, ConsejoDeEsquina.respira);
    engine.aplicarConsejo(b, ConsejoDeEsquina.presion, 1, ladoA: false);
    expect(engine.consejoB, ConsejoDeEsquina.presion);
    for (int i = 0; i < 5 && !engine.isFinished; i++) {
      engine.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
    }
    if (!engine.isFinished) {
      expect(engine.currentRound, 3);
      expect(engine.consejoA, isNull, reason: 'el consejo vale para un asalto');
      expect(engine.consejoB, isNull);
    }
  });

  test('el ajuste de la mejor esquina inclina una pelea igualada', () {
    int conConsejo = 0;
    int sinConsejo = 0;
    const int n = 500;
    for (int i = 0; i < n; i++) {
      for (final bool aconseja in [true, false]) {
        final a = _f('A')..resetFightStatus();
        final b = _f('B')..resetFightStatus();
        final engine = FightEngine(rng: Random(1000 + i))..maxRounds = 3;
        int asalto = 1;
        while (!engine.isFinished) {
          if (aconseja && engine.currentRound != asalto) {
            asalto = engine.currentRound;
            engine.aplicarConsejo(a, ConsejoDeEsquina.ajuste, 1, ladoA: true);
          }
          engine.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        }
        if (engine.wonBy(a)) aconseja ? conConsejo++ : sinConsejo++;
      }
    }
    // Un ajuste de la mejor esquina es poco, pero se tiene que notar.
    expect(conConsejo, greaterThan(sinConsejo));
  });
}
