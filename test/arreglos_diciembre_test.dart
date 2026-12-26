// Lo que pidió el jugador el 2 de diciembre de 2026: el torneo aparte del
// ranking y fuera si rechazas, sin campeonatos nacionales profesionales, la AFL
// que no te deja eternamente sin ranking, el viaje según donde vives, las bajas
// de una vez y el buzón.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/base.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/grand_prix.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/sede.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _peso = 'Lightweight (155 lbs)';

Manager _en(String liga, {int rank = 8}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(
    name: 'P',
    currentFighter: Fighter(
      name: 'Yo', nickname: '', age: 26, weightClass: _peso,
      striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
      power: 75, cardio: 75, chin: 75, discipline: 70,
      injuryProneness: 75, fightIq: 75, charisma: 60,
    )
      ..rank = rank
      ..wins = 6
      ..losses = 1,
  )
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 6
    ..contractSize = 6
    ..currentContractPurse = l.basePurse
    ..money = 100000;
  m.currentLeagueOffer = null;
  return m;
}

/// Un torneo con el jugador en el cuadro.
GrandPrix _torneo(Manager m) {
  final otros = m.getLeagueRanking(m.currentLeague!).where((x) => x.weightClass == _peso && x.rank >= 1).take(7);
  return m.granPrix = GrandPrix(liga: 'PFC', peso: _peso, ano: m.year, cuadro: sembrar(['Yo', ...otros.map((x) => x.name)]));
}

void _ganar(Manager m, Fighter rival) => m.resolveProfessionalFight(
    opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
    finalPurse: 20000, originalContractSize: 6);

void main() {
  // Con semilla: sin ella, el ranking a veces se recoloca solo y la prueba
  // del torneo fallaba de vez en cuando.
  setUp(() {
    sembrarAzar(3);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  group('el torneo', () {
    test('ganar una pelea del torneo no mueve el ranking', () {
      final m = _en('PFC', rank: 15);
      final gp = _torneo(m);
      final Fighter rival = m.delMundo(gp.rivalDe('Yo')!)!;
      expect(rival.rank, lessThan(15), reason: 'ganarle, fuera del torneo, te subiría');
      m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 20000)..granPrix = true;
      _ganar(m, rival);
      expect(m.currentFighter.rank, greaterThanOrEqualTo(15), reason: 'el torneo va aparte: no sube');
      expect(m.currentFighter.history.first.result, 'W', reason: 'sí cuenta en el récord');
      expect(m.enGrandPrix, isTrue);
    });

    test('rechazar la pelea del cuadro te deja fuera, y no llega otra', () {
      final m = _en('PFC');
      final gp = _torneo(m);
      m.currentOffer = FightOffer(m.delMundo(gp.rivalDe('Yo')!)!, m.week, m.month, m.year, 20000)..granPrix = true;
      m.declineOffer();
      expect(m.enGrandPrix, isFalse);
      expect(gp.vivos.contains('Yo'), isFalse);
      m.weeksSinceLastFight = 40;
      for (int i = 0; i < 30; i++) {
        m.pendingEvent = null;
        m.advanceWeek();
        expect(m.currentOffer?.granPrix == true, isFalse, reason: 'fuera del torneo, sin peleas del torneo');
        m.currentOffer = null;
      }
    });

    test('si la pelea firmada del cuadro se cae, quedas fuera', () {
      final m = _en('PFC');
      final gp = _torneo(m);
      m.currentOffer = FightOffer(m.delMundo(gp.rivalDe('Yo')!)!, m.week + 6, m.month, m.year, 20000)..granPrix = true;
      m.acceptOffer();
      expect(gp.firmada, isTrue);
      m.scheduledFight = null; // una lesión, el peso...
      m.pendingEvent = null;
      m.advanceWeek();
      expect(m.enGrandPrix, isFalse);
      expect(gp.vivos.contains('Yo'), isFalse);
    });
  });

  test('no hay campeonatos nacionales profesionales en todo un año', () {
    final m = _en('AFL', rank: 99);
    for (int i = 0; i < 180; i++) {
      expect(m.pendingEvent?.title.startsWith('Campeonato de') == true, isFalse);
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    expect(m.nacional, isNull);
  });

  group('la AFL', () {
    void historial(Manager m, int victorias) {
      for (int i = 0; i < victorias; i++) {
        m.currentFighter.history.add(FightRecord(
            opponentName: 'Nadie $i', result: 'W', method: 'DEC', round: 3, leagueName: m.currentLeague!.name));
      }
    }

    test('con tres victorias sin ranking, el rival ya es del top 15', () {
      final m = _en('AFL', rank: 99);
      historial(m, 3);
      m.weeksSinceLastFight = 40;
      for (int i = 0; i < 60 && m.currentOffer == null; i++) {
        m.pendingEvent = null;
        m.advanceWeek();
      }
      final Fighter? rival = m.currentOffer?.opponent;
      expect(rival, isNotNull);
      expect(rival!.rank, inInclusiveRange(1, 15));
    });

    test('tres victorias contra quien no tiene ranking te meten en el top 15', () {
      final m = _en('AFL', rank: 99);
      historial(m, 2);
      final Fighter sinPuesto =
          m.getLeagueRanking(m.currentLeague!).firstWhere((x) => x.weightClass == _peso && x.rank == 99);
      m.scheduledFight = ScheduledFight(sinPuesto, m.week, m.month, m.year, 800);
      _ganar(m, sinPuesto);
      expect(m.currentFighter.rank, 15);
      final ranking = m.getLeagueRanking(m.currentLeague!).where((x) => x.rank == 15);
      expect(ranking.length, 1, reason: 'sin dos #15');
    });
  });

  test('el viaje se piensa desde donde vives', () {
    final m = _en('UFA');
    m.paisDelJugador = 'España';
    final Fighter rival = m.mundo.firstWhere((f) => f.weightClass == _peso && f.name != 'Yo');
    // A doce avances: dentro de la ventana para decidirlo.
    void firmar() {
      int w = m.week, mo = m.month, y = m.year;
      for (int i = 0; i < 8; i++) {
        w++;
        if (w > 15) {
          w = 1;
          mo++;
          if (mo > 12) {
            mo = 1;
            y++;
          }
        }
      }
      m.scheduledFight = ScheduledFight(rival, w, mo, y, 20000, sede: Sede('Las Vegas', 'EE.UU.', husoDe('EE.UU.')));
    }

    firmar();
    expect(m.viajePorDecidir, isTrue, reason: 'de España a Las Vegas hay jet lag');
    m.scheduledFight = null;
    expect(m.mudarseA(kBases.firstWhere((b) => b.id == 'lasvegas')), contains('Las Vegas'));
    firmar();
    expect(m.viajePorDecidir, isFalse, reason: 'viviendo en Las Vegas, la pelea es en casa');
  });

  group('el buzón', () {
    test('se guarda, no repite el último y se lee', () async {
      final m = _en('UFA');
      m.alBuzon('Prensa', 'Yo gana por KO.', tipo: 'prensa');
      m.alBuzon('Prensa', 'Yo gana por KO.', tipo: 'prensa');
      m.alBuzon('Récords de UFA', 'Récord de UFA: más KO (5).', tipo: 'record');
      expect(m.buzon.length, 2);
      expect(m.buzonSinLeer, 2);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.buzon.map((x) => x.tipo), ['record', 'prensa']);
      expect(c.buzonSinLeer, 2);
      c.leerElBuzon();
      expect(c.buzonSinLeer, 0);
    });

    test('tiene tope', () {
      final m = _en('UFA');
      for (int i = 0; i < 120; i++) {
        m.alBuzon('Prensa', 'Noticia $i');
      }
      expect(m.buzon.length, lessThanOrEqualTo(80));
      expect(m.buzon.first.texto, 'Noticia 119');
    });
  });
}
