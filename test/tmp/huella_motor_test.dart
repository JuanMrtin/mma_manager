import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String n, int v) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: v, grappling: 144 - v, submissions: v, takedownDefense: 70,
      power: v, cardio: 72, chin: 72, discipline: 70, injuryProneness: 75, fightIq: 72, charisma: 60);

void main() {
  test('huella', () {
    final b = StringBuffer();
    for (int i = 0; i < 300; i++) {
      final x = _f('A', 60 + i % 30), y = _f('B', 85 - i % 25);
      final e = FightEngine(rng: Random(i))..maxRounds = i % 2 == 0 ? 3 : 5;
      x.resetFightStatus();
      y.resetFightStatus();
      while (!e.isFinished) {
        e.playNextMinute(x, Tactic.values[i % Tactic.values.length], y, Tactic.balanced);
      }
      b.write('${e.winMethod}${e.asaltoFinal}${e.sigStrikesA}-${e.sigStrikesB}${e.takedownsA}${e.knockdownsB}${e.judgeScoresA}|');
    }
    // ignore: avoid_print
    print('HUELLA ${b.toString().hashCode} ${b.length}');
  });
}
