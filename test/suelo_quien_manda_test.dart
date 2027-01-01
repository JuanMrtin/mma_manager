// En la lona, quien está encima sigue encima hasta que algo lo cambia. El motor
// sorteaba la iniciativa cada minuto, también tumbados: el de abajo aparecía
// arriba sin haber hecho nada y luego se contaba una reversión del de arriba.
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

  test('en la lona solo cambia quién está encima con una reversión', () {
    int minutosAbajo = 0, vueltas = 0;
    for (int semilla = 0; semilla < 200; semilla++) {
      sembrarAzar(semilla);
      final FightEngine e = FightEngine();
      final Fighter a = _f('Uno'), b = _f('Dos');
      for (int i = 0; i < 60 && !e.isFinished; i++) {
        final bool estaba = _abajo(e.currentState);
        final bool mandaA = e.aHasInitiative;
        final String frase = e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        if (!estaba || !_abajo(e.currentState)) continue;
        minutosAbajo++;
        if (e.aHasInitiative != mandaA) {
          vueltas++;
          expect(frase, contains('REVERSIÓN'), reason: 'semilla $semilla');
        }
      }
    }
    expect(minutosAbajo, greaterThan(100));
    expect(vueltas, greaterThan(0));
  });
}
