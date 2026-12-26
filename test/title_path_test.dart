// El camino al cinturón es la promesa del juego: si se rompe, nada de lo
// demás importa. Estos tests lo cubren de punta a punta — escalar el ranking,
// recibir la oportunidad titular y que el título quede registrado.
//
// Nota para quien escriba sondas sobre esto: el emparejamiento mira
// `player.history.first.result` para saber cómo fue tu última pelea, y la UI
// inserta con `insert(0, ...)`, así que **la primera del historial es la más
// reciente**. Una sonda que use `add()` o que no ponga historial deja
// `lastRes` vacío, cae en otra rama y concluye —en falso— que el título es
// inalcanzable. Me pasó.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Fighter _crack(int nivel) => Fighter(
      name: 'Yo', nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel,
      takedownDefense: nivel, power: nivel, cardio: nivel,
      chin: nivel, discipline: 80,
      injuryProneness: 80, fightIq: nivel, charisma: 70,
    );

Manager _en(String acronimo, int nivel) {
  final liga = availableLeagues.firstWhere((l) => l.acronym == acronimo);
  return Manager(name: 'P', currentFighter: _crack(nivel))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = liga
    ..fightsLeftOnContract = 40
    ..currentContractPurse = liga.basePurse;
}

void _ganar(Manager m, Fighter rival) {
  m.currentFighter.wins++;
  m.currentFighter.history.insert(
      0,
      FightRecord(
          opponentName: rival.name, result: 'W', method: 'KO',
          round: 1, leagueName: m.currentLeague?.name ?? ''));
  m.checkAndUpdateChampion(true, rival);
  m.scheduledFight = null;
}

void main() {
  group('camino al título', () {
    test('ganando se escala el ranking hasta el cinturón', () {
      // Sembrado: sin ello, alguna vez salían 16 peleas y la prueba caía por
      // mala suerte.
      sembrarAzar(7);
      addTearDown(() => sembrarAzar(null));
      for (final ac in ['KSV', 'UFA']) {
        final m = _en(ac, 90);
        m.currentFighter.rank = 99;
        int peleas = 0;
        while (m.currentFighter.rank != 0 && peleas < 20) {
          int g = 0;
          while (m.currentOffer == null && g < 150) {
            m.pendingEvent = null;
            m.advanceWeek();
            g++;
          }
          final o = m.currentOffer;
          if (o == null) break;
          final rival = o.opponent;
          m.acceptOffer();
          _ganar(m, rival);
          peleas++;
        }
        expect(m.currentFighter.rank, 0,
            reason: '$ac: un peleador de nivel 90 que gana todo tiene que '
                'llegar a campeón; si no, la carrera no tiene meta');
        expect(peleas, lessThanOrEqualTo(15),
            reason: '$ac: y no puede costar una vida entera');
      }
    });

    test('el aspirante top 3 recibe la oportunidad titular', () {
      final m = _en('UFA', 88);
      m.currentFighter
        ..rank = 1
        ..wins = 18
        ..losses = 1;
      m.currentFighter.history.insert(
          0,
          FightRecord(
              opponentName: 'Alguien', result: 'W', method: 'KO',
              round: 2, leagueName: m.currentLeague!.name));

      int titulares = 0;
      for (int i = 0; i < 25; i++) {
        final p = _en('UFA', 88);
        p.currentFighter
          ..rank = 1
          ..wins = 18
          ..losses = 1;
        p.currentFighter.history.insert(
            0,
            FightRecord(
                opponentName: 'Alguien', result: 'W', method: 'KO',
                round: 2, leagueName: p.currentLeague!.name));
        int g = 0;
        while (p.currentOffer == null && g < 150) {
          p.pendingEvent = null;
          p.advanceWeek();
          g++;
        }
        if (p.currentOffer?.opponent.rank == 0) titulares++;
      }
      expect(titulares, greaterThan(5),
          reason: 'siendo el aspirante #1 y viniendo de ganar, la oportunidad '
              'titular tiene que llegar con frecuencia');
    });

    test('ganar el título lo registra y te pone campeón', () {
      final m = _en('UFA', 90);
      m.currentFighter..rank = 1..wins = 20;
      final campeon = _crack(88)
        ..name = 'El Campeón'
        ..rank = 0;
      final antes = m.currentFighter.titleWins;

      m.checkAndUpdateChampion(true, campeon);

      expect(m.currentFighter.titleWins, antes + 1);
      expect(m.currentFighter.rank, 0, reason: 'el cinturón es tuyo');
    });

    test('la AFL reparte cinturón: su aspirante #1 llega a pelearlo', () {
      // El jugador: "en AFL no sale campeón, sale 1, 2, 3...". La AFL real
      // corona campeones; aquí no tenía cinturón.
      final m = _en('AFL', 80);
      // Se llega a #1 como en la partida: ganándole al #1.
      final uno = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
      _ganar(m, uno);
      expect(m.currentFighter.rank, 1);
      int g = 0;
      while (m.currentOffer == null && g < 150) {
        m.pendingEvent = null;
        m.advanceWeek();
        g++;
      }
      expect(m.currentOffer?.opponent.rank, 0,
          reason: 'el #1 que viene de ganar opta al título');
      expect(m.esPeleaPorTitulo(m.currentOffer!.opponent), isTrue);
    });
  });
}
