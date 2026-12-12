// Némesis con memoria (lib/nemesis.dart): el calor sube con las peleas, las
// ruedas de prensa y los encontronazos; se enfría solo; vende la pelea y la
// hace más guerra; entrenando, la rivalidad es entre gimnasios; se guarda.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/nemesis.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _mgr() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = 100000;
  m.currentLeagueOffer = null;
  return m;
}

void main() {
  test('los nombres del calor y lo que vende', () {
    expect(nombreDelCalor(0), 'Sin historia');
    expect(nombreDelCalor(20), 'Cuentas pendientes');
    expect(nombreDelCalor(40), 'Rivalidad');
    expect(nombreDelCalor(60), 'Némesis');
    expect(nombreDelCalor(90), 'Odio declarado');
    expect(bonusDeBolsaPorCalor(100), 30);
    expect(bonusDeBolsaPorCalor(0), 0);
    expect(intensidadPorCalor(30), 0);
    expect(intensidadPorCalor(100), 1);
  });

  test('una pelea cualquiera no crea rivalidad; una guerra sí, y la revancha la hace némesis', () {
    final m = _mgr();
    final r = _f('Rival');
    m.calentarTrasLaPelea(rival: r, finalizacion: false, polemica: false, titulo: false);
    expect(m.calorCon('Rival'), 0, reason: 'una decisión limpia contra un desconocido no deja cuentas');
    m.calentarTrasLaPelea(rival: r, finalizacion: true, polemica: false, titulo: false);
    expect(m.calorCon('Rival'), kCalorPorPelea + kCalorPorFinal);
    expect(m.nemesis, isNull);
    final aviso = m.calentarTrasLaPelea(rival: r, finalizacion: false, polemica: true, titulo: true);
    expect(m.calorCon('Rival'), greaterThanOrEqualTo(kCalorDeNemesis));
    expect(aviso, contains('némesis'));
    expect(m.nemesis, 'Rival');
  });

  test('la prensa y los encontronazos la avivan; sin nada, se enfría', () {
    final m = _mgr();
    m.calentar('Rival', 60);
    final ev = m.eventoDeEncontronazo('Rival');
    ev.onOptionA(m);
    expect(m.calorCon('Rival'), 60 + kCalorPorEncontronazo);
    ev.onOptionB(m);
    expect(m.calorCon('Rival'), 65);
    // Este mes ya se avivó: no se enfría.
    m.debugMesDeLasRivalidades();
    expect(m.calorCon('Rival'), greaterThanOrEqualTo(65));
    final int antes = m.calorCon('Rival');
    m.pendingEvent = null;
    // Meses sin nada (los cruces en redes pueden subirla un poco, pero baja).
    for (int i = 0; i < 24; i++) {
      m.debugMesDeLasRivalidades();
      m.pendingEvent = null;
    }
    expect(m.calorCon('Rival'), lessThan(antes));
  });

  test('el calor vende la pelea', () {
    final m = _mgr();
    final r = _f('Rival');
    expect(m.rivalMatchPurseBonus(r), 0);
    m.calentar('Rival', 80);
    expect(m.rivalMatchPurseBonus(r), 24);
  });

  test('con odio la pelea es más guerra: más finales', () {
    int finales(double intensidad) {
      int n = 0;
      for (int s = 0; s < 500; s++) {
        final a = _f('A');
        final b = _f('B');
        a.resetFightStatus();
        b.resetFightStatus();
        final e = FightEngine(rng: Random(s))..intensidad = intensidad;
        while (!e.isFinished) {
          e.playNextMinute(a, e.decidirTactica(a, b, esLadoA: true), b, e.decidirTactica(b, a, esLadoA: false));
        }
        if (isFinishMethod(e.winMethod)) n++;
      }
      return n;
    }

    final sin = finales(0);
    final con = finales(1);
    expect(con, greaterThan(sin), reason: 'sin odio $sin finales de 500; con odio, $con');
  });

  test('se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr();
    m.calentar('Rival', 55);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.calorCon('Rival'), 55);
    expect(c.nemesis, 'Rival');
  });
}
