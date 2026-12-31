// El parón del médico: sin sorteo, según lo feo que esté el corte, el árbitro
// y lo que se le diga.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';

Fighter _f(String nombre) => Fighter(
      name: nombre, nickname: '', age: 27, weightClass: kLigero,
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 60, cardio: 80, chin: 90, discipline: 80, injuryProneness: 100, fightIq: 70, charisma: 70,
    );

/// Una pelea con el primer minuto jugado y sin cortes.
(FightEngine, Fighter, Fighter) _pelea() {
  for (int s = 1;; s++) {
    sembrarAzar(s);
    final yo = _f('Juan Prueba'), el = _f('Marco Ríos');
    final e = FightEngine()..maxRounds = 3;
    e.playNextMinute(yo, Tactic.balanced, el, Tactic.balanced);
    if (!e.isFinished && e.cutsA.isEmpty && e.cutsB.isEmpty) return (e, yo, el);
  }
}

void _corta(FightEngine e, Fighter yo, {int cortes = 2, double cabeza = 70}) {
  e.cutsA = ['nariz', 'ceja izquierda'].take(cortes).toList();
  e.isBleedingA = true;
  e.visionImpairedA = cortes > 1;
  yo.currentHeadHealth = cabeza;
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('solo para con un corte feo, y una vez', () {
    final (e, yo, el) = _pelea();
    expect(e.pideMedico(), isFalse);
    _corta(e, yo, cortes: 1, cabeza: 100);
    expect(e.pideMedico(), isFalse, reason: 'un rasguño no para nada');
    _corta(e, yo);
    expect(e.pideMedico(), isTrue);
    expect(e.miraElMedico(yo, el, insisto: true), isFalse);
    expect(e.pideMedico(), isFalse, reason: 'ya te ha mirado');
    expect(e.isFinished, isFalse);
    expect(e.cutsA.length, 2, reason: 'diciendo que ves bien, el corte sigue');
  });

  test('dejando que lo mire bien sales con un corte menos y más aire', () {
    final (e, yo, el) = _pelea();
    _corta(e, yo);
    yo.currentStamina = 50;
    expect(e.miraElMedico(yo, el, insisto: false), isFalse);
    expect(e.cutsA, ['nariz']);
    expect(e.visionImpairedA, isFalse);
    expect(yo.currentStamina, 58);
  });

  test('muy feo: mirándolo bien lo para; insistiendo, te deja', () {
    for (final (bool insisto, bool para) in const [(true, false), (false, true)]) {
      final (e, yo, el) = _pelea();
      _corta(e, yo, cabeza: 40);
      expect(e.gravedadDelCorte(), 100);
      expect(e.miraElMedico(yo, el, insisto: insisto), para, reason: 'insisto: $insisto');
      expect(e.isFinished, para);
      if (para) {
        expect(e.winMethod, 'TKO (Cortes)');
        expect(e.wonBy(el), isTrue);
      }
    }
  });
}
