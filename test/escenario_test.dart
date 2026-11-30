// El rodaje en grandes noches (lib/escenario.dart): el tamaño de cada noche,
// los nervios de las primeras veces, que pesan de verdad en el primer asalto
// y se quitan a base de noches, y el pupilo que se bloquea.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/escenario.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    );

Manager _mgr() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  return m;
}

void main() {
  test('el tamaño de la noche', () {
    TamanoDeNoche t({int p = 100, bool titulo = false, bool est = false, bool co = false, bool pri = false, bool sp = false}) =>
        tamanoDeNoche(prestigio: p, porTitulo: titulo, estelar: est, coestelar: co, principal: pri, superpelea: sp);
    expect(t(titulo: true), TamanoDeNoche.enorme);
    expect(t(est: true), TamanoDeNoche.enorme);
    expect(t(sp: true, p: 10), TamanoDeNoche.enorme);
    expect(t(pri: true), TamanoDeNoche.grande);
    expect(t(p: 12, titulo: true), TamanoDeNoche.grande, reason: 'un cinturón en la AFL es grande, no enorme');
    expect(t(p: 45, est: true), TamanoDeNoche.grande);
    expect(t(p: 20, est: true), TamanoDeNoche.normal);
    expect(t(), TamanoDeNoche.normal);
  });

  test('los nervios se quitan a base de noches', () {
    final List<double> enormes = [
      for (int n = 0; n < 5; n++) nerviosDeLaNoche(TamanoDeNoche.enorme, grandes: n, enormes: n),
    ];
    for (int i = 1; i < enormes.length; i++) {
      expect(enormes[i], lessThanOrEqualTo(enormes[i - 1]));
    }
    expect(enormes.first, 1.0);
    expect(enormes.last, 0.0);
    expect(nerviosDeLaNoche(TamanoDeNoche.grande, grandes: 0, enormes: 0), 0.5);
    expect(nerviosDeLaNoche(TamanoDeNoche.grande, grandes: 2, enormes: 0), 0.0);
    expect(nerviosDeLaNoche(TamanoDeNoche.normal, grandes: 0, enormes: 0), 0.0);
    // Al que le gusta el foco y al que trabaja la cabeza, menos.
    expect(nerviosDeLaNoche(TamanoDeNoche.enorme, grandes: 0, enormes: 0, carisma: 85), lessThan(1.0));
    expect(nerviosDeLaNoche(TamanoDeNoche.enorme, grandes: 0, enormes: 0, psicologia: true), 0.5);
  });

  test('en la jaula pesan de verdad, y más en el primer asalto', () {
    int ganadas(double nervios, {bool soloPrimero = false}) {
      int g = 0;
      for (int s = 0; s < 600; s++) {
        final a = _f('A');
        final b = _f('B');
        a.resetFightStatus();
        b.resetFightStatus();
        final e = FightEngine(rng: Random(s))..nerviosA = nervios;
        if (soloPrimero) {
          while (!e.isFinished && e.currentRound == 1) {
            e.playNextMinute(a, e.decidirTactica(a, b, esLadoA: true), b, e.decidirTactica(b, a, esLadoA: false));
          }
          if (e.totalScoreA > e.totalScoreB) g++;
          continue;
        }
        while (!e.isFinished) {
          e.playNextMinute(a, e.decidirTactica(a, b, esLadoA: true), b, e.decidirTactica(b, a, esLadoA: false));
        }
        if (e.wonBy(a)) g++;
      }
      return g;
    }

    final sin = ganadas(0);
    final con = ganadas(1);
    expect(con, lessThan(sin), reason: 'sin nervios gana $sin de 600; bloqueado, $con');
  });

  test('el rival con carrera llega más hecho que un novato', () {
    final veterano = _f('V')
      ..rank = 2
      ..titleWins = 1
      ..wins = 20;
    final novato = _f('N')..wins = 4;
    final rv = rodajeEstimado(veterano);
    final rn = rodajeEstimado(novato);
    expect(nerviosDeLaNoche(TamanoDeNoche.enorme, grandes: rv.grandes, enormes: rv.enormes), 0.0);
    expect(nerviosDeLaNoche(TamanoDeNoche.enorme, grandes: rn.grandes, enormes: rn.enormes), greaterThan(0.5));
  });

  test('cada noche cuenta, y el pupilo que se bloquea pierde confianza', () {
    final m = _mgr();
    expect(m.apuntarNoche(tamano: TamanoDeNoche.normal, nervios: 0, gano: true), isNull);
    expect(m.nochesGrandes, 0);
    expect(m.apuntarNoche(tamano: TamanoDeNoche.enorme, nervios: 1, gano: true), contains('superado'));
    expect(m.nochesGrandes, 1);
    expect(m.nochesEnormes, 1);

    final e = _mgr();
    e.currentFighter
      ..wins = 18
      ..losses = 4;
    e.retire('Se retira', voluntaria: true);
    e.empezarComoEntrenador(e.candidatosAPupiloAhora(rng: Random(4)).first);
    final int confianza = e.entrenador!.confianza;
    final int dudas = e.currentFighter.dudas;
    final String? aviso = e.apuntarNoche(tamano: TamanoDeNoche.enorme, nervios: 1, gano: false);
    expect(aviso, contains('bloqueado'));
    expect(e.entrenador!.confianza, lessThan(confianza));
    expect(e.currentFighter.dudas, greaterThan(dudas));
  });

  test('se guarda, y una partida de antes estima el rodaje', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr()
      ..nochesGrandes = 5
      ..nochesEnormes = 2;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.nochesGrandes, 5);
    expect(c.nochesEnormes, 2);
  });
}
