// En la lona, quien está encima no se cambia a cada momento. El motor sorteaba
// la iniciativa cada minuto también tumbados, y el de arriba era uno u otro a
// cara o cruz.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 55, grappling: 85, submissions: 60,
      takedownDefense: 55, power: 40, cardio: 80,
      chin: 90, discipline: 60, injuryProneness: 90,
      fightIq: 75, charisma: 60,
    );

bool _abajo(FightState s) => s != FightState.standing && s != FightState.clinch;

void main() {
  tearDown(() => sembrarAzar(null));

  test('en la lona cuesta quitarle el sitio al de encima', () {
    int minutosAbajo = 0, vueltas = 0;
    for (int semilla = 0; semilla < 200; semilla++) {
      sembrarAzar(semilla);
      final FightEngine e = FightEngine();
      final Fighter a = _f('Uno'), b = _f('Dos');
      for (int i = 0; i < 60 && !e.isFinished; i++) {
        final bool estaba = _abajo(e.currentState);
        final bool mandaA = e.aHasInitiative;
        e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        if (!estaba || !_abajo(e.currentState)) continue;
        minutosAbajo++;
        if (e.aHasInitiative != mandaA) vueltas++;
      }
    }
    expect(minutosAbajo, greaterThan(100));
    expect(vueltas / minutosAbajo, inExclusiveRange(0.05, 0.40));
  });
}
