// `Manager.resolveProfessionalFight` es lo que de verdad convierte el
// resultado de una pelea en carrera: dinero, récord, ranking, daño, contrato.
// Vivía dentro de `home_screen.dart` y por eso no tenía ni un test; estos
// cubren lo que se rompería sin avisar.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Fighter _peleador({int rank = 10, int nivel = 70}) => Fighter(
      name: 'Yo', nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel,
      takedownDefense: nivel, power: nivel, cardio: nivel,
      chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 65,
    )..rank = rank;

Manager _enContrato({int peleas = 3, String liga = 'AFL', int rank = 10}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _peleador(rank: rank))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = peleas
    ..contractSize = peleas
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null; // el constructor deja puesta la oferta IMMAF
  return m;
}

Fighter _rival({int rank = 5}) => Fighter(
      name: 'Rival', nickname: '', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    )..rank = rank;

void main() {
  group('resolver una pelea profesional', () {
    test('ganar paga la bolsa y descuenta una pelea del contrato', () {
      final m = _enContrato(peleas: 3);
      final dinero = m.money;

      m.resolveProfessionalFight(
        opponent: _rival(), playerWon: true, isDraw: false,
        winMethod: 'KO', round: 1, finalPurse: 5000,
        originalContractSize: 3,
      );

      expect(m.money, greaterThanOrEqualTo(dinero + 5000 - 2000),
          reason: 'la bolsa tiene que entrar (menos gastos del avance)');
      expect(m.fightsLeftOnContract, 2,
          reason: 'si el contrato no baja, la carrera se queda congelada en '
              'la misma liga para siempre');
    });

    test('ganar suma victoria, KO, racha y roba el ranking del rival', () {
      final m = _enContrato(rank: 10);
      final rival = _rival(rank: 4);

      m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false,
        winMethod: 'KO', round: 2, finalPurse: 3000,
        originalContractSize: 3,
      );

      expect(m.currentFighter.wins, 1);
      expect(m.currentFighter.kos, 1);
      expect(m.currentFighter.winStreak, 1);
      expect(m.currentFighter.rank, 4,
          reason: 'ganar a alguien mejor clasificado da su puesto');
      expect(rival.rank, 5,
          reason: 'y el rival baja un puesto, no se va a tu antiguo lugar: un '
              '#4 no cae al #10 por perder con un aspirante');
    });

    test('perder por KO rompe la racha y deja daño permanente', () {
      final m = _enContrato();
      m.currentFighter.winStreak = 4;
      final barbilla = m.currentFighter.maxChin;

      m.resolveProfessionalFight(
        opponent: _rival(), playerWon: false, isDraw: false,
        winMethod: 'KO', round: 1, finalPurse: 2000,
        originalContractSize: 3,
      );

      expect(m.currentFighter.losses, 1);
      expect(m.currentFighter.winStreak, 0);
      expect(m.currentFighter.maxChin, lessThan(barbilla),
          reason: 'un KO encajado tiene que costar barbilla de por vida');
    });

    test('el empate no cuenta como victoria ni como derrota', () {
      final m = _enContrato();
      m.currentFighter.winStreak = 3;

      m.resolveProfessionalFight(
        opponent: _rival(), playerWon: false, isDraw: true,
        winMethod: 'DRAW', round: 3, finalPurse: 2000,
        originalContractSize: 3,
      );

      expect(m.currentFighter.draws, 1);
      expect(m.currentFighter.wins, 0);
      expect(m.currentFighter.losses, 0);
      expect(m.currentFighter.winStreak, 0);
    });

    test('la pelea queda la primera del historial', () {
      final m = _enContrato();
      m.resolveProfessionalFight(
        opponent: _rival(), playerWon: true, isDraw: false,
        winMethod: 'SUB', round: 2, finalPurse: 2000,
        originalContractSize: 3,
      );
      m.resolveProfessionalFight(
        opponent: _rival()..name = 'Segundo', playerWon: true, isDraw: false,
        winMethod: 'KO', round: 1, finalPurse: 2000,
        originalContractSize: 3,
      );

      expect(m.currentFighter.history.first.opponentName, 'Segundo',
          reason: 'la UI y el emparejamiento leen history.first como la más '
              'reciente');
    });

    test('agotar el contrato dispara la renovación y te deja libre', () {
      final m = _enContrato(peleas: 1);

      m.resolveProfessionalFight(
        opponent: _rival(), playerWon: true, isDraw: false,
        winMethod: 'KO', round: 1, finalPurse: 2000,
        originalContractSize: 1,
      );

      expect(m.fightsLeftOnContract, 0);
      expect(m.currentLeague == null || m.currentLeagueOffer != null, isTrue,
          reason: 'al acabar el contrato tiene que haber renovación sobre la '
              'mesa o quedar en agencia libre; si no, la carrera se atasca');
    });

    test('una carrera simulada sí sale de la liga de entrada', () {
      // Esto era imposible antes de la extracción: el contrato solo se
      // descontaba en la UI, así que en headless nunca caducaba y el peleador
      // moría de viejo en la AFL.
      final m = _enContrato(peleas: 2);
      final ligas = <String>{'AFL'};

      for (int i = 0; i < 60; i++) {
        if (m.currentLeagueOffer != null) {
          final of = m.currentLeagueOffer!;
          if (of.league.acronym == 'IMAF' ||
              (of.isRenewal && m.currentFighter.wins >= 5)) {
            m.declineLeagueOffer();
          } else {
            m.acceptLeagueOffer();
            ligas.add(of.league.acronym);
          }
        }
        if (m.currentLeague != null && m.fightsLeftOnContract > 0) {
          // Sube de nivel a la vez que gana: si no, ninguna liga mejor le
          // ficharía y el test mediría otra cosa.
          final f = m.currentFighter;
          f.striking = (f.striking + 1).clamp(0, 99);
          f.grappling = (f.grappling + 1).clamp(0, 99);
          f.cardio = (f.cardio + 1).clamp(0, 99);
          f.power = (f.power + 1).clamp(0, 99);
          f.fightIq = (f.fightIq + 1).clamp(0, 99);
          m.resolveProfessionalFight(
            opponent: _rival(rank: 99), playerWon: true, isDraw: false,
            winMethod: 'KO', round: 1, finalPurse: 4000,
            originalContractSize: 2,
          );
        } else {
          m.pendingEvent = null;
          m.advanceWeek();
        }
      }

      expect(ligas.length, greaterThan(1),
          reason: 'ganándolo todo y mejorando, alguien mejor que la AFL tiene '
              'que ficharle: firmadas $ligas');
    });
  });
}
