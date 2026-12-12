// Aviso del jugador: "en la UFC se ven récords de NPC y de peleadores reales
// en negativo; eso no puede ser, no se ve nunca; que los echen a otras
// compañías y vengan otros". Y: "si me echan de la UFC, en otras compañías que
// no me emparejen con unrankeds; vengo de la UFC, merezco algo más".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

void main() {
  test('en la UFA no queda nadie con más derrotas que victorias, y la plantilla se repone', () {
    final mundo = generateDatabase();
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(4);
    int cortados = 0;
    for (int a = 0; a < 8; a++) {
      cortados += simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
              rng: rng, nivelesBase: base, ano: 2027 + a)
          .cortadosUfa
          .length;
      final negativos = mundo.where((f) => f.leagueTag == 'UFA' && f.losses > f.wins).map((f) => f.name);
      expect(negativos, isEmpty, reason: 'año ${2027 + a}');
    }
    expect(cortados, greaterThan(0), reason: 'alguien tenía que caer');
    final ufa = mundo.where((f) => f.leagueTag == 'UFA').length;
    expect(ufa, greaterThan(250), reason: '$ufa en la UFA');
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('quien viene de la UFC entra en otra liga con ranking', () {
    final yo = Fighter(
      name: 'Yo', nickname: '', age: 30, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 78, takedownDefense: 80, power: 80, cardio: 80, chin: 80,
      discipline: 80, injuryProneness: 80, fightIq: 80, charisma: 70,
    );
    final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    for (final r in ['W', 'L', 'L']) {
      yo.history.add(FightRecord(opponentName: 'X', result: r, method: 'DEC', round: 3, leagueName: ufa.name));
    }
    final m = Manager(name: 'P', currentFighter: yo)..initGlobalFighters(generateDatabase());
    League liga(String a) => availableLeagues.firstWhere((l) => l.acronym == a);
    expect(m.rangoDeEntradaPorTrayectoria(liga('PFC')), 8);
    expect(m.rangoDeEntradaPorTrayectoria(liga('ACL')), 5);
    expect(m.rangoDeEntradaPorTrayectoria(liga('OKT')), 3);
    expect(m.rangoDeEntradaPorTrayectoria(ufa), 99, reason: 'a la UFC se vuelve sin ranking');

    m.currentLeagueOffer = LeagueOffer(liga('PFC'), 3, 40000);
    m.acceptLeagueOffer();
    expect(m.currentFighter.rank, 8);

    final novato = Manager(name: 'P', currentFighter: Fighter(
      name: 'Otro', nickname: '', age: 22, weightClass: 'Lightweight (155 lbs)',
      striking: 60, grappling: 60, submissions: 60, takedownDefense: 60, power: 60, cardio: 60, chin: 60,
      discipline: 60, injuryProneness: 80, fightIq: 60, charisma: 50,
    ))..initGlobalFighters(generateDatabase());
    expect(novato.rangoDeEntradaPorTrayectoria(liga('WOW')), 99);
  });
}
