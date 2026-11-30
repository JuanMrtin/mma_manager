// Los torneos de grappling (lib/grappling.dart): el nivel que te toca, que el
// mejor grappler gane más medallas, lo que deja (dinero, fama, llaves), que no
// toca el récord de MMA, el establo en modo entrenador y el guardado.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/grappling.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int suelo = 70}) => Fighter(
      name: n, nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: suelo, submissions: suelo, takedownDefense: suelo,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _mgr({int suelo = 70}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo', suelo: suelo))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.currentFighter.potentialCap = 95;
  return m;
}

void main() {
  test('el torneo que toca, por el nivel en el suelo', () {
    expect(torneoPara(_f('a', suelo: 55)).nivel, NivelDeTorneo.open);
    expect(torneoPara(_f('b', suelo: 70)).nivel, NivelDeTorneo.nacional);
    expect(torneoPara(_f('c', suelo: 85)).nivel, NivelDeTorneo.mundial);
    expect(kTorneosDeGrappling.last.porInvitacion, isTrue);
  });

  test('el mejor en el suelo gana más medallas', () {
    int oros(int suelo) {
      int n = 0;
      for (int s = 0; s < 300; s++) {
        int k = 0;
        final r = disputarTorneo(kTorneosDeGrappling[1], _f('x', suelo: suelo), Random(s), nombres: () => 'R${k++}');
        if (r.medalla == Medalla.oro) n++;
        expect(r.combates.length, inInclusiveRange(1, 4));
        expect(r.combates.where((c) => !c.gano).length, lessThanOrEqualTo(1));
      }
      return n;
    }

    final flojo = oros(62);
    final fuerte = oros(80);
    expect(fuerte, greaterThan(flojo * 3), reason: 'oros: $flojo con 62 en el suelo, $fuerte con 80');
  });

  test('competir: dinero, cansancio, llaves y no toca el récord', () {
    final m = _mgr(suelo: 72);
    final int victorias = m.currentFighter.wins;
    final int dinero = m.money;
    final String texto = m.competirEnGrappling(rng: Random(7));
    expect(texto, contains(':'));
    expect(m.currentFighter.wins, victorias, reason: 'no cuenta en el récord de MMA');
    expect(m.fatigue, greaterThan(0));
    expect(m.money, isNot(dinero), reason: 'inscripción o premio');
    expect(m.cabeUnTorneoDeGrappling, isFalse, reason: 'uno cada tres meses');
  });

  test('el evento sale sin pelea encima y no con la pelea al lado', () {
    final m = _mgr();
    expect([for (int s = 0; s < 20; s++) crearEvento('torneoGrappling', m, Random(s))].any((e) => e != null), isTrue);
    final Fighter rival = m.mundo.firstWhere((f) => f.leagueTag == 'UFA');
    m.scheduledFight = ScheduledFight(rival, m.week + 3, m.month, m.year, 50000);
    expect(crearEvento('torneoGrappling', m, Random(1)), isNull);
  });

  test('en modo entrenador compite también el establo', () {
    final m = _mgr();
    m.currentFighter
      ..wins = 18
      ..losses = 4;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(2)).first);
    m.advanceWeek();
    m.pendingEvent = null;
    final String texto = m.competirEnGrappling(rng: Random(3));
    if (m.equipo.isNotEmpty) expect(texto, contains('Tu establo'));
  });

  test('las medallas se guardan', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr(suelo: 90);
    for (int s = 0; m.medallasDeGrappling.isEmpty && s < 20; s++) {
      m.ultimoTorneoDeGrappling = -99;
      m.competirEnGrappling(rng: Random(s));
    }
    expect(m.medallasDeGrappling, isNotEmpty);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.medallasDeGrappling, m.medallasDeGrappling);
    expect(c.ultimoTorneoDeGrappling, m.ultimoTorneoDeGrappling);
  });
}
