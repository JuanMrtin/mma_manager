// Tres avisos del jugador con la misma raíz:
//
//   · "Muchas veces soy campeón y aparezco como contendiente uno y el anterior
//     u otro como campeón."
//   · "Gané al campeón y al mes como que me quitaron el cinturón sin pelear."
//   · "Hay veces que gano y me lo marca como derrota."
//
// Había dos verdades sobre quién es campeón: el registro `leagueChampions` y
// `rank == 0`. `resolveProfessionalFight` intercambiaba los rangos ANTES de
// llamar a `checkAndUpdateChampion`, así que al comprobar el título el rival ya
// no tenía rango 0 y el cambio de campeón nunca se registraba.
//
// Los tests anteriores llamaban directamente a `checkAndUpdateChampion` y por
// eso no lo veían. Estos pasan SIEMPRE por `resolveProfessionalFight`, que es
// el camino de la partida real.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

const _peso = 'Lightweight (155 lbs)';

Fighter _yo({int rank = 1, int nivel = 84}) => Fighter(
      name: 'Yo', nickname: '', age: 28, weightClass: _peso,
      striking: nivel, grappling: nivel, submissions: nivel,
      takedownDefense: nivel, power: nivel, cardio: nivel, chin: nivel,
      discipline: 80, injuryProneness: 80, fightIq: nivel, charisma: 70,
    )
      ..rank = rank
      ..wins = 12
      ..losses = 1;

Manager _en(String liga, {int rank = 1}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _yo(rank: rank))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 8
    ..contractSize = 8
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

/// El campeón actual de la división, como objeto del ranking.
Fighter _campeon(Manager m) => m
    .getLeagueRanking(m.currentLeague!)
    .firstWhere((f) => f.rank == 0);

void _pelea(Manager m, Fighter rival, {required bool gana, String metodo = 'KO'}) {
  m.resolveProfessionalFight(
    opponent: rival, playerWon: gana, isDraw: false, winMethod: metodo,
    round: 2, finalPurse: 5000, originalContractSize: 8,
  );
}

void _sinTitulosDobles(Manager m) {
  final ranking = m.getLeagueRanking(m.currentLeague!);
  final coronas = ranking.where((f) => f.rank == 0).toList();
  expect(coronas, hasLength(1),
      reason: 'una división tiene UN campeón: '
          '${coronas.map((f) => f.name).toList()}');
  expect(m.getChampion(m.currentLeague!.acronym, _peso)!.fighterName,
      coronas.first.name,
      reason: 'el registro y el ranking tienen que decir lo mismo');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la AFL tiene un campeón, el mismo en el registro y en el ranking', () {
    final m = _en('AFL', rank: 5);
    final ranking = m.getLeagueRanking(m.currentLeague!);
    final coronas = ranking.where((f) => f.rank == 0).toList();
    expect(coronas, hasLength(1));
    expect(m.getChampion('AFL', _peso)!.fighterName, coronas.single.name);
    expect(m.esPeleaPorTitulo(coronas.single), isTrue);
  });

  test('una liga sin cinturón no tiene campeón ni peleas por el título', () {
    final m = _en('AFL', rank: 5);
    final contender = availableLeagues.firstWhere((l) => l.acronym == 'DWC');
    expect(Manager.ligaTieneTitulo(contender), isFalse);
    expect(m.getChampion('DWC', _peso), isNull);
    expect(m.getChampion('HDH', _peso), isNull);
  });

  group('ganar el título', () {
    test('te convierte en campeón en TODAS partes', () {
      final m = _en('UFA');
      final antiguo = _campeon(m);

      _pelea(m, antiguo, gana: true);

      expect(m.currentFighter.rank, 0);
      expect(m.getChampion('UFA', _peso)!.fighterName, 'Yo',
          reason: 'esto es lo que nunca se registraba');
      expect(m.currentFighter.titleWins, 1);
      expect(m.currentFighter.titleDefenses, 0,
          reason: 'ganar el cinturón no es defenderlo');

      final ranking = m.getLeagueRanking(m.currentLeague!);
      expect(ranking.first.name, 'Yo', reason: 'el campeón encabeza el ranking');
      expect(antiguo.rank, 1, reason: 'el excampeón baja al #1');
      _sinTitulosDobles(m);
    });

    test('nadie te lo quita sin pelear, por muchos meses que pasen', () {
      final m = _en('UFA');
      _pelea(m, _campeon(m), gana: true);

      for (int i = 0; i < 400; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
        expect(m.currentFighter.rank, 0,
            reason: 'avance $i: el cinturón no se pierde solo');
        expect(m.getChampion('UFA', _peso)!.fighterName, 'Yo',
            reason: 'avance $i: el registro no puede cambiar de manos');
      }
      _sinTitulosDobles(m);
    });

    test('sobrevive a guardar y cargar con el rival de la pelea firmada', () async {
      final m = _en('UFA');
      final campeon = _campeon(m);
      m.scheduledFight = ScheduledFight(campeon, 4, 6, 2030, 5000);

      // Se recarga ANTES de la pelea: el rival pasa a ser una copia.
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      c.fightsLeftOnContract = 8;
      final copia = c.scheduledFight!.opponent;

      _pelea(c, copia, gana: true);

      expect(c.currentFighter.rank, 0);
      expect(c.getChampion('UFA', _peso)!.fighterName, 'Yo');
      _sinTitulosDobles(c);
    });
  });

  group('perder el título', () {
    test('lo pierdes ante quien te ganó, y bajas al #1', () {
      final m = _en('UFA');
      _pelea(m, _campeon(m), gana: true);

      final aspirante = m
          .getLeagueRanking(m.currentLeague!)
          .firstWhere((f) => f.rank == 2);
      _pelea(m, aspirante, gana: false);

      expect(m.currentFighter.rank, 1);
      expect(aspirante.rank, 0, reason: 'el que te gana es el nuevo campeón');
      expect(m.getChampion('UFA', _peso)!.fighterName, aspirante.name);
      _sinTitulosDobles(m);
    });

    test('un empate no te lo quita', () {
      final m = _en('UFA');
      _pelea(m, _campeon(m), gana: true);
      final aspirante = m
          .getLeagueRanking(m.currentLeague!)
          .firstWhere((f) => f.rank == 2);

      m.resolveProfessionalFight(
        opponent: aspirante, playerWon: false, isDraw: true, winMethod: 'DRAW',
        round: 5, finalPurse: 5000, originalContractSize: 8,
      );

      expect(m.currentFighter.rank, 0, reason: 'el campeón retiene en empate');
      expect(m.currentFighter.history.first.result, 'D');
      expect(m.currentFighter.losses, 1, reason: 'un empate no es una derrota');
      _sinTitulosDobles(m);
    });
  });

  group('peleas simuladas entre NPCs', () {
    test('nunca te tocan el récord ni el ranking por detrás', () {
      // Se elegía al aspirante entre todo el ranking, incluido el jugador: si
      // estabas en el top 5 podías acumular derrotas sin haber peleado.
      final m = _en('UFA', rank: 2);
      final f = m.currentFighter;

      for (int i = 0; i < 1500; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
        expect(f.losses, 1, reason: 'avance $i: derrota fantasma');
        expect(f.wins, 12, reason: 'avance $i: victoria fantasma');
        expect(f.rank, isNot(0), reason: 'avance $i: cinturón regalado');
      }
    });

    test('la corona de NPCs sigue siendo única tras años de simulación', () {
      final m = _en('UFA', rank: 8);
      for (int i = 0; i < 900; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      _sinTitulosDobles(m);
    });
  });

  group('renovar contrato', () {
    test('el campeón no pierde el título mientras firma la renovación', () {
      final m = _en('UFA')
        ..fightsLeftOnContract = 1
        ..contractSize = 3;
      _pelea(m, _campeon(m), gana: true);
      expect(m.currentLeagueOffer?.isRenewal, isTrue,
          reason: 'se acabó el contrato: toca renovar');

      // Los días que tarda en firmar corre el calendario.
      for (int i = 0; i < 300; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.currentFighter.rank, 0);
      expect(m.getChampion('UFA', _peso)!.fighterName, 'Yo');

      m.acceptLeagueOffer();
      expect(m.currentFighter.rank, 0, reason: 'renovar conserva el cinturón');
      _sinTitulosDobles(m);
    });

    test('rechazar la renovación sí deja el título vacante', () {
      final m = _en('UFA')
        ..fightsLeftOnContract = 1
        ..contractSize = 3;
      _pelea(m, _campeon(m), gana: true);

      m.declineLeagueOffer();
      m.pendingEvent = null;
      m.advanceWeek();

      expect(m.currentFighter.rank, 99);
      expect(m.getChampion('UFA', _peso)!.fighterName, isNot('Yo'));
    });
  });

  group('cambiar de promotora', () {
    test('el cinturón se queda en la liga y no te acompaña', () {
      final m = _en('KSV');
      _pelea(m, _campeon(m), gana: true);
      expect(m.getChampion('KSV', _peso)!.fighterName, 'Yo');

      m.currentLeagueOffer = LeagueOffer(
          availableLeagues.firstWhere((l) => l.acronym == 'UFA'), 4, 50000);
      m.acceptLeagueOffer();

      expect(m.currentFighter.rank, 99, reason: 'en la UFA empiezas de cero');
      expect(m.getChampion('KSV', _peso)!.fighterName, isNot('Yo'),
          reason: 'el título que dejas queda vacante y pasa a otro');
      expect(m.getChampion('UFA', _peso)!.fighterName, isNot('Yo'));
      _sinTitulosDobles(m);
    });
  });

  group('el resultado es uno solo', () {
    Fighter f(String n) => _yo()..name = n;

    test('el marcador en vivo nunca contradice el veredicto', () {
      int decisiones = 0;
      for (int i = 0; i < 3000; i++) {
        final a = f('A')..wins = 0;
        final b = f('B')..wins = 0;
        a.resetFightStatus();
        b.resetFightStatus();
        final e = FightEngine();
        while (!e.isFinished) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        }
        if (e.winMethod != 'DEC' && e.winMethod != 'DRAW') continue;
        decisiones++;
        if (e.isDraw) {
          expect(e.liveScoreA, e.liveScoreB,
              reason: 'si el veredicto es empate, el marcador también');
        } else if (e.wonBy(a)) {
          expect(e.liveScoreA, greaterThan(e.liveScoreB));
        } else {
          expect(e.liveScoreB, greaterThan(e.liveScoreA));
        }
      }
      expect(decisiones, greaterThan(500));
    });

    test('toda pelea terminada tiene ganador o es empate declarado', () {
      for (int i = 0; i < 4000; i++) {
        final a = f('A');
        final b = f('B');
        a.resetFightStatus();
        b.resetFightStatus();
        final e = FightEngine();
        final t = Tactic.values;
        while (!e.isFinished) {
          e.playNextMinute(a, t[i % 4], b, t[(i ~/ 4) % 4]);
          expect(e.fightWinner == null || e.isFinished, isTrue,
              reason: 'un ganador asignado cierra la pelea en el acto');
        }
        expect(e.wonBy(a) || e.wonBy(b) || e.isDraw, isTrue);
        expect(e.isDraw, e.winMethod == 'DRAW' || e.winMethod == 'NC');
      }
    });
  });

  group('secuelas', () {
    test('perder por KO cuesta 5 de barbilla, no 10', () {
      final m = _en('UFA');
      final f = m.currentFighter;
      final barbilla = f.maxChin;
      final rival = m
          .getLeagueRanking(m.currentLeague!)
          .firstWhere((x) => x.rank == 3);

      _pelea(m, rival, gana: false, metodo: 'KO');

      expect(barbilla - f.maxChin, 5);
    });

    test('una parada por cortes no deja daño cerebral', () {
      final m = _en('UFA');
      final f = m.currentFighter;
      final barbilla = f.maxChin;
      final rival = m
          .getLeagueRanking(m.currentLeague!)
          .firstWhere((x) => x.rank == 3);

      _pelea(m, rival, gana: false, metodo: 'TKO (Cortes)');

      expect(f.maxChin, barbilla);
    });
  });

  group('racha de derrotas', () {
    test('cuenta desde la última pelea, no desde la primera', () {
      final m = _en('UFA');
      final f = m.currentFighter;
      FightRecord r(String res) => FightRecord(
          opponentName: 'X', result: res, method: 'DEC', round: 3,
          leagueName: 'L');

      // Más reciente primero: perdió el debut y lleva dos victorias.
      f.history = [r('W'), r('W'), r('L')];
      expect(m.currentLoseStreak, 0,
          reason: 'quien viene ganando no está en crisis');

      f.history = [r('L'), r('L'), r('W'), r('L')];
      expect(m.currentLoseStreak, 2);
    });
  });
}
