// Aviso del jugador: "no es normal que el número 3 de la UFC tenga récord de
// 4-1". En la UFC de verdad el top 5 lo ocupa gente con diez victorias o más.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

const _lw = 'Lightweight (155 lbs)';

Manager _enLaUfa({required int v, required int d, int rank = 99}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 24, weightClass: _lw,
    striking: 85, grappling: 85, submissions: 84, takedownDefense: 85, power: 85, cardio: 85, chin: 85,
    discipline: 80, injuryProneness: 85, fightIq: 85, charisma: 70,
  )
    ..wins = v
    ..losses = d
    ..rank = rank;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 4;
  m.getLeagueRanking(m.currentLeague!);
  yo.rank = rank;
  return m;
}

void main() {
  test('los umbrales dejan en su sitio a los reales de la UFA de hoy', () {
    final base = generateDatabase();
    for (final f in base.where((f) => f.leagueTag == 'UFA' && f.rank >= 1 && f.rank <= 15)) {
      expect(f.rank, greaterThanOrEqualTo(mejorPuestoEnLaUfa(f.wins)), reason: '${f.name} ${f.wins}-${f.losses} #${f.rank}');
    }
  });

  test('un 4-1 que gana al #3 no se pone el #3: entra en el #11', () {
    final m = _enLaUfa(v: 4, d: 1);
    final tercero = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 3);
    m.checkAndUpdateChampion(true, tercero);
    expect(m.currentFighter.rank, 11);
  });

  test('un 12-2 que debuta en la UFA ganando al #1 tampoco es el #1: le falta recorrido allí', () {
    final m = _enLaUfa(v: 12, d: 2);
    final uno = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
    m.checkAndUpdateChampion(true, uno);
    expect(m.currentFighter.rank, 11);
  });

  test('quien ya está arriba por otro camino sigue subiendo', () {
    // Subió de categoría con su cinturón y entró en el #2, sin peleas en la
    // nueva: ganar al #1 le hace #1.
    final m = _enLaUfa(v: 20, d: 1, rank: 2);
    final uno = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
    m.checkAndUpdateChampion(true, uno);
    expect(m.currentFighter.rank, 1);
  });

  test('con recorrido, sí se queda el puesto del que gana', () {
    final m = _enLaUfa(v: 15, d: 2, rank: 6);
    for (int i = 0; i < 4; i++) {
      m.currentFighter.history.add(FightRecord(
          opponentName: 'X', result: 'W', method: 'DEC', round: 3, leagueName: m.currentLeague!.name));
    }
    final tercero = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 3);
    m.checkAndUpdateChampion(true, tercero);
    expect(m.currentFighter.rank, 3);
  });

  test('tras cinco años de mundo, en el top 5 de la UFA nadie baja de diez victorias', () {
    final mundo = generateDatabase();
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(11);
    for (int a = 0; a < 5; a++) {
      simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base, ano: 2027 + a);
    }
    final raros = mundo.where((f) => f.leagueTag == 'UFA' && f.rank >= 1 && f.rank <= 5 && f.wins < 10);
    expect(raros.map((f) => '${f.name} ${f.wins}-${f.losses} #${f.rank}'), isEmpty);
  });
}
