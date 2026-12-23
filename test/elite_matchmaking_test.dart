// Aviso del jugador: "una vez asentado entre los primeros, llegó un punto en
// que ganaba casi todo pero me emparejaban con unrankeds. Si sigo ganando, que
// me sigan enfrentando contra buenos."
//
// La causa: `_selectContextualOpponent` borraba de la lista, para siempre, a
// todo el que hubieras pisado. En una división de ~30 peleadores el top 15 se
// agotaba en pocos años, y además un clasificado sin rival en su banda caía en
// la lógica de los que no tienen ranking.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

import 'apoyo/mundo.dart';

const _peso = 'Lightweight (155 lbs)';

Fighter _crack(int rank) => Fighter(
      name: 'Yo', nickname: '', age: 30, weightClass: _peso,
      striking: 92, grappling: 92, submissions: 90, takedownDefense: 92,
      power: 90, cardio: 92, chin: 92, discipline: 90,
      injuryProneness: 85, fightIq: 92, charisma: 80,
    )
      ..rank = rank
      ..wins = 20
      ..losses = 2;

Manager _en(String liga, int rank) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _crack(rank))
    ..initGlobalFighters(mundoDe({_peso, 'Featherweight (145 lbs)', 'Welterweight (170 lbs)'}))
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 200
    ..contractSize = 200
    ..currentContractPurse = l.basePurse
    ..money = 900000;
  m.currentLeagueOffer = null;
  return m;
}

/// Espera la siguiente oferta y la gana por la vía real de la partida.
Fighter? _siguienteRival(Manager m) {
  int g = 0;
  while (m.currentOffer == null && g++ < 400) {
    m.pendingEvent = null;
    m.injuredWeeks = 0;
    // Una historia sin contestar vuelve a preguntar en cada avance.
    m.historias.abiertas.clear();
    m.advanceWeek();
  }
  // Una superpelea es contra el campeón de otra promotora: no es lo que se
  // mide aquí. Se dice que no (no tiene castigo) y se espera la siguiente.
  if (m.currentOffer?.superpelea == true) {
    m.declineOffer();
    return _siguienteRival(m);
  }
  final o = m.currentOffer;
  if (o == null) return null;
  m.acceptOffer();
  return o.opponent;
}

void _ganar(Manager m, Fighter rival) {
  m.resolveProfessionalFight(
    opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC',
    round: 5, finalPurse: 10000, originalContractSize: 200,
  );
  m.pendingEvent = null;
}

void main() {
  test('un campeón que gana siempre sigue pegándose con el top 5', () {
    final m = _en('UFA', 1);
    final campeon = m
        .getLeagueRanking(m.currentLeague!)
        .firstWhere((f) => f.rank == 0);
    _ganar(m, campeon);
    expect(m.currentFighter.rank, 0);

    int peleas = 0;
    while (peleas < 40) {
      final rival = _siguienteRival(m);
      expect(rival, isNotNull, reason: 'pelea $peleas: siempre tiene que haber rival');
      final puesto = m
          .getLeagueRanking(m.currentLeague!)
          .firstWhere((f) => f.name == rival!.name, orElse: () => rival!)
          .rank;
      expect(puesto, inInclusiveRange(1, 15),
          reason: 'pelea $peleas: un campeón con $peleas defensas no pelea '
              'contra ${rival!.name} (sin ranking)');
      _ganar(m, rival);
      peleas++;
    }
    expect(m.currentFighter.titleDefenses, 40);
  });

  test('un top 5 que sigue ganando no vuelve a ver un unranked', () {
    for (final liga in ['UFA', 'KSV', 'PFC']) {
      final m = _en(liga, 12);
      int peleas = 0;
      while (peleas < 30) {
        final rival = _siguienteRival(m);
        expect(rival, isNotNull, reason: '$liga, pelea $peleas');
        final rivalReal = m
            .getLeagueRanking(m.currentLeague!)
            .firstWhere((f) => f.name == rival!.name, orElse: () => rival!);
        if (m.currentFighter.rank <= 10) {
          expect(rivalReal.rank, lessThanOrEqualTo(15),
              reason: '$liga, pelea $peleas: siendo '
                  '#${m.currentFighter.rank} le han dado a un no clasificado');
        }
        _ganar(m, rival!);
        peleas++;
      }
    }
  });

  // Ni tampoco cuando la oferta es en el peso de al lado (un 8% de las veces).
  for (int semilla = 1; semilla <= 8; semilla++) {
    test('no se repite rival en peleas consecutivas (semilla $semilla)', () {
      sembrarAzar(semilla);
      addTearDown(() => sembrarAzar(null));
      final m = _en('UFA', 5);
      final ultimos = <String>[];
      for (int i = 0; i < 40; i++) {
        final rival = _siguienteRival(m);
        expect(rival, isNotNull);
        expect(ultimos.take(3), isNot(contains(rival!.name)),
            reason: 'pelea $i: revancha inmediata contra ${rival.name}');
        ultimos.insert(0, rival.name);
        _ganar(m, rival);
      }
    });
  }

  test('tras 40 peleas ya ha habido revanchas: eso es la élite', () {
    final m = _en('UFA', 5);
    final vistos = <String>{};
    int revanchas = 0;
    for (int i = 0; i < 40; i++) {
      final rival = _siguienteRival(m);
      if (!vistos.add(rival!.name)) revanchas++;
      _ganar(m, rival);
    }
    expect(revanchas, greaterThan(5),
        reason: 'sin revanchas se agota el top 15 y vuelve el fallo');
  });

  test('un debutante sin ranking sigue sin repetir rival', () {
    final m = _en('UFA', 99)
      ..currentFighter.wins = 0
      ..currentFighter.losses = 0;
    final vistos = <String>{};
    for (int i = 0; i < 6; i++) {
      final rival = _siguienteRival(m);
      if (m.currentFighter.rank > 15) {
        expect(vistos.add(rival!.name), isTrue,
            reason: 'pelea $i: repite ${rival.name} siendo un recién llegado');
      }
      _ganar(m, rival!);
    }
  });

  test('nadie del top 10 cae a sin ranking por una derrota', () {
    // Un sin ranking que ganaba a un #2 se quedaba con su puesto, y el #2 pasaba
    // a sin ranking. Era el origen de los rivales "unranked" de la élite.
    final m = _en('UFA', 3);
    final liga = m.currentLeague!;
    for (int i = 0; i < 540; i++) {
      final antes = {for (final f in m.getLeagueRanking(liga)) f.name: f.rank};
      final int ano = m.year;
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
      if (m.year != ano) continue; // el reajuste anual sí mueve el ranking
      for (final f in m.getLeagueRanking(liga)) {
        final int? antesRank = antes[f.name];
        if (antesRank == null || antesRank < 1 || antesRank > 10) continue;
        // Con tres seguidas sí se sale del top 15 (`_hundirAlQuePierde`).
        if (f.history.length >= 3 && f.history.take(3).every((r) => r.result == 'L')) continue;
        expect(f.rank, lessThanOrEqualTo(15),
            reason: '${f.name} era #$antesRank y ha caído a ${f.rank} en un solo avance');
      }
    }
  });

  test('el rival firmado no pelea ni pierde su puesto antes de la fecha', () {
    final m = _en('UFA', 3);
    final liga = m.currentLeague!;
    final rival = m.getLeagueRanking(liga).firstWhere((f) => f.rank == 8);
    final int v = rival.wins, d = rival.losses;
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year + 3, 1000);

    for (int i = 0; i < 360; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
      expect(rival.rank, lessThanOrEqualTo(15), reason: 'avance $i: ${rival.rank}');
    }
    expect(rival.wins, v, reason: 'está en su campamento');
    expect(rival.losses, d, reason: 'está en su campamento');
  });

  test('la pelea por el título firmada no se juega antes con otro', () {
    final m = _en('UFA', 1);
    final liga = m.currentLeague!;
    final campeon = m.getLeagueRanking(liga).firstWhere((f) => f.rank == 0);
    m.scheduledFight = ScheduledFight(campeon, m.week, m.month, m.year + 2, 1000);

    for (int i = 0; i < 300; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    expect(campeon.rank, 0, reason: 'sigue siendo el campeón al que vas a retar');
  });
}
