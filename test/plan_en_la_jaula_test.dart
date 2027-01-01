// Lo que marcas, tu peleador lo intenta aunque no lleve el ritmo.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';

Fighter _f(String nombre) => Fighter(
      name: nombre, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 75, grappling: 75, submissions: 75,
      takedownDefense: 75, power: 75, cardio: 75,
      chin: 75, discipline: 60, injuryProneness: 70,
      fightIq: 75, charisma: 60,
    )..wins = 16;

/// Muchas peleas con el mismo plan: lo que hace el de A por pelea.
({double intentos, double lanzados, double dePie, double suelo}) _mide(Tactic plan) {
  sembrarAzar(7);
  int intentos = 0, golpes = 0, dePie = 0, minutos = 0;
  const int n = 250;
  for (int i = 0; i < n; i++) {
    final e = FightEngine();
    final a = _f('A'), b = _f('B');
    int g = 0;
    while (!e.isFinished && g++ < 40) {
      e.playNextMinute(a, plan, b, Tactic.balanced);
      minutos++;
      if (e.currentState == FightState.standing) dePie++;
    }
    intentos += e.derribosIntentadosA;
    golpes += e.sigStrikesA;
  }
  sembrarAzar(null);
  return (intentos: intentos / minutos, lanzados: golpes / minutos, dePie: dePie / minutos, suelo: 1 - dePie / minutos);
}

void main() {
  test('con cada plan, tu peleador intenta lo suyo', () {
    final normal = _mide(Tactic.balanced);
    final derribo = _mide(Tactic.takedownHeavy);
    final presion = _mide(Tactic.seekKnockout);
    final distancia = _mide(Tactic.keepDistance);
    expect(derribo.intentos, greaterThan(normal.intentos * 1.5), reason: 'derribo: $derribo, normal: $normal');
    expect(presion.lanzados, greaterThan(normal.lanzados * 1.1), reason: 'presión: $presion, normal: $normal');
    expect(distancia.dePie, greaterThan(normal.dePie + 0.03), reason: 'distancia: $distancia, normal: $normal');
  });

  test('el plan llega a lo que se dibuja', () {
    final t = guionDelMinuto(
        n: 1,
        antes: CuentasDePelea(),
        despues: CuentasDePelea(),
        planes: const [Tactic.takedownHeavy, Tactic.keepDistance],
        semilla: 1);
    expect(t.planes, const [Tactic.takedownHeavy, Tactic.keepDistance]);
  });
}
