// Las piezas de realismo que se añadieron después de la comisión: dónde se
// pelea y el viaje (lib/sede.dart), la cabeza (lib/mente.dart), las peleas con
// poco aviso y los compañeros de gimnasio (lib/equipo.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/equipo.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/judges.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mente.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/sede.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String nombre, {int nivel = 70, int rank = 10}) => Fighter(
      name: nombre, nickname: '', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    )..rank = rank;

Manager _enContrato({String liga = 'AFL', int rank = 10}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _f('Yo', rank: rank))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 3
    ..currentContractPurse = l.basePurse
    ..money = 50000;
  m.currentLeagueOffer = null;
  return m;
}

/// Victorias de A en [n] peleas iguales con el motor ajustado por [preparar].
int _victoriasDeA(int n, void Function(FightEngine e, Fighter a, Fighter b) preparar) {
  int gana = 0;
  for (int i = 0; i < n; i++) {
    final a = _f('A');
    final b = _f('B');
    final e = FightEngine(rng: Random(i))..maxRounds = 3;
    preparar(e, a, b);
    a.resetFightStatus();
    b.resetFightStatus();
    while (!e.isFinished) {
      e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
    }
    if (e.wonBy(a)) gana++;
  }
  return gana;
}

void main() {
  group('dónde se pelea', () {
    test('una liga regional pelea en su región; la UFA, por el mundo', () {
      final rng = Random(3);
      for (int i = 0; i < 50; i++) {
        expect(sedePara('AFL', 'España', rng).pais, 'España');
        expect(sedePara('SHO', 'Japón', rng).pais, 'Japón');
      }
      final paises = {for (int i = 0; i < 300; i++) sedePara('UFA', 'EE.UU.', rng).pais};
      expect(paises.length, greaterThan(5), reason: 'la UFA va de gira');
    });

    test('jet lag y altitud: llegar pronto lo arregla casi todo', () {
      const vegas = Sede('Las Vegas', 'EE.UU.', -8);
      const mexico = Sede('Ciudad de México', 'México', -6, 2240);
      const madrid = Sede('Madrid', 'España', 1);
      expect(viajeQueSeNota(madrid, 'España'), isFalse);
      expect(efectoDelViaje(vegas, 'España', llegadaPronto: false).cardio, greaterThan(0));
      expect(efectoDelViaje(vegas, 'España', llegadaPronto: true).nada, isTrue);
      final justo = efectoDelViaje(mexico, 'España', llegadaPronto: false);
      final pronto = efectoDelViaje(mexico, 'España', llegadaPronto: true);
      expect(pronto.cardio, greaterThan(0), reason: 'diez días no bastan para la altitud');
      expect(pronto.cardio, lessThan(justo.cardio));
    });

    test('el viaje se paga en la jaula y se devuelve al terminar', () {
      final m = _enContrato(liga: 'UFA');
      final int cardio = m.currentFighter.cardio;
      // Un corte duro puede acabar en el hospital y sin pelea: entonces se
      // vuelve a firmar y a pesar.
      for (int i = 0; i < 10 && m.pesaje == null; i++) {
        m.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m.week, m.month, m.year, 10000,
            sede: const Sede('Las Vegas', 'EE.UU.', -8));
        m.attemptWeightCut(0);
      }
      expect(m.pesaje, isNotNull);
      expect(m.currentFighter.cardio, lessThan(cardio), reason: 'nueve horas de diferencia sin llegar pronto');
      m.clearWeightCutEffects();
      expect(m.currentFighter.cardio, cardio);
    });

    test('decidir el viaje: llegar pronto cuesta dinero', () {
      final m = _enContrato(liga: 'UFA');
      m.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m.week + 5, m.month, m.year, 10000,
          sede: const Sede('Denver', 'EE.UU.', -7, 1609));
      expect(m.viajePorDecidir, isTrue);
      final dinero = m.money;
      m.decidirViaje(pronto: true);
      expect(m.money, dinero - m.costeDeLlegarPronto);
      expect(m.viajePorDecidir, isFalse);
    });

    test('llegar antes solo se ofrece con diez días o más por delante', () {
      // Aviso del jugador: "que lo ponga cuando quedan diez días o más, no
      // cuando quedan dos; ahí ya no da tiempo".
      final m = _enContrato(liga: 'UFA');
      bool conAvances(int n) {
        m.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m.week + n, m.month, m.year, 10000,
            sede: const Sede('Denver', 'EE.UU.', -7, 1609));
        return m.viajePorDecidir;
      }
      expect(conAvances(1), isFalse, reason: 'a dos días');
      expect(conAvances(4), isFalse, reason: 'a ocho días');
      expect(conAvances(5), isTrue, reason: 'a diez días');
      expect(conAvances(10), isTrue, reason: 'a veinte días');
      expect(conAvances(14), isFalse, reason: 'a casi un mes aún no toca');
      // Lo mismo para irse de campamento fuera.
      m.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m.week + 4, m.month, m.year, 10000);
      expect(m.puedeIrseDeCampamento, isFalse);
    });

    test('en casa de una liga regional, su peleador tiene al público', () {
      final m = _enContrato(liga: 'SHO');
      final rival = _f('Local')..leagueTag = 'SHO';
      m.scheduledFight = ScheduledFight(rival, m.week + 5, m.month, m.year, 3000,
          sede: const Sede('Tokio', 'Japón', 9));
      expect(m.localiaDeLaPelea, -1);
      m.scheduledFight!.sede = const Sede('Madrid', 'España', 1);
      expect(m.localiaDeLaPelea, 1);
    });

    test('el público se nota, pero no decide peleas', () {
      final neutral = _victoriasDeA(400, (e, a, b) {});
      final enCasa = _victoriasDeA(400, (e, a, b) => e.localia = 1);
      expect(enCasa, greaterThan(neutral));
      expect(enCasa - neutral, lessThan(60), reason: 'un empujón, no una ventaja de nivel');
    });

    test('los jueces solo se dejan llevar en los asaltos igualados', () {
      const juez = Juez(nombre: 'X', perfil: '', error: 0);
      LadoAsalto lado(double dano) => LadoAsalto(
          dano: dano, golpes: 10, derribos: 0, caidas: 0, sumisiones: 0, control: 0, presion: 0,
          ultimoMinuto: 0, minutos: 2);
      final igualado = ResumenAsalto(numero: 1, a: lado(20), b: lado(21));
      final claro = ResumenAsalto(numero: 1, a: lado(10), b: lado(60));
      expect(juez.puntuar(igualado, Random(1)).$1, lessThanOrEqualTo(juez.puntuar(igualado, Random(1), sesgo: 1).$1));
      expect(juez.puntuar(claro, Random(1), sesgo: 1).$1, 9, reason: 'el público no le da un asalto claro');
    });
  });

  group('la cabeza', () {
    test('un KO deja dudas; ganar las quita', () {
      final m = _enContrato();
      m.resolveProfessionalFight(
        opponent: _f('Rival', rank: 5), playerWon: false, isDraw: false,
        winMethod: 'KO', round: 1, finalPurse: 1000, originalContractSize: 3, saludCabeza: 5,
      );
      final int tras = m.currentFighter.dudas;
      expect(tras, greaterThanOrEqualTo(40));
      m.resolveProfessionalFight(
        opponent: _f('Otro', rank: 8), playerWon: true, isDraw: false,
        winMethod: 'DEC', round: 3, finalPurse: 1000, originalContractSize: 3, saludCabeza: 90,
      );
      expect(m.currentFighter.dudas, lessThan(tras ~/ 2 + 2));
    });

    test('las dudas restan en la jaula', () {
      final limpio = _victoriasDeA(400, (e, a, b) {});
      final conDudas = _victoriasDeA(400, (e, a, b) => a.dudas = 50);
      expect(conDudas, lessThan(limpio));
    });

    test('el psicólogo las baja, y no se puede ir cada día', () {
      final m = _enContrato();
      m.currentFighter.dudas = 40;
      m.sesionConPsicologo();
      expect(m.currentFighter.dudas, 40 - kAlivioDeSesion);
      m.sesionConPsicologo();
      expect(m.currentFighter.dudas, 40 - kAlivioDeSesion, reason: 'hay que esperar entre sesiones');
      expect(m.avancesParaPsicologo, greaterThan(0));
    });

    test('las dudas de un rival se leen de su historial', () {
      final r = _f('R');
      r.history.insert(0, FightRecord(opponentName: 'X', result: 'L', method: 'KO', round: 1, leagueName: 'AFL', ano: 2026, mes: 10));
      expect(dudasPorHistorial(r, 2026, 11), greaterThan(20));
      expect(dudasPorHistorial(r, 2028, 1), 0, reason: 'un año después ya no queda nada');
    });
  });

  group('poco aviso', () {
    test('la oferta de última hora llega marcada, y la pelea firmada también', () {
      final m = _enContrato();
      m.weeksSinceLastFight = 30;
      final FightOffer? o = m.ofertaDeUltimaHora(Random(2));
      expect(o, isNotNull);
      expect(o!.pocoAviso, isTrue);
      expect(o.sede, isNotNull);
      m.firmarUltimaHora(o);
      expect(m.scheduledFight!.pocoAviso, isTrue);
      expect(m.castigoFormaJugador, greaterThan(0));
    });

    test('un sustituto que entra tarde llega sin campamento', () {
      final m = _enContrato();
      m.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m.week + 4, m.month, m.year, 1000);
      m.cambiarRival(_f('Sustituto', rank: 12));
      expect(m.scheduledFight!.rivalSinCampamento, isTrue);
      expect(m.castigoFormaRival, greaterThan(0));
    });

    test('aceptar con días de aviso deja contenta a la promotora, ganes o pierdas', () {
      final m = _enContrato();
      m.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m.week, m.month, m.year, 1000, pocoAviso: true);
      final antes = m.promoterSatisfaction;
      m.resolveProfessionalFight(
        opponent: m.scheduledFight!.opponent, playerWon: false, isDraw: false,
        winMethod: 'DEC', round: 3, finalPurse: 1000, originalContractSize: 3, saludCabeza: 80,
      );
      // Perder baja la satisfacción; el agradecimiento lo compensa en parte.
      final m2 = _enContrato();
      m2.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m2.week, m2.month, m2.year, 1000);
      m2.resolveProfessionalFight(
        opponent: m2.scheduledFight!.opponent, playerWon: false, isDraw: false,
        winMethod: 'DEC', round: 3, finalPurse: 1000, originalContractSize: 3, saludCabeza: 80,
      );
      expect(m.promoterSatisfaction, greaterThan(m2.promoterSatisfaction));
      expect(antes, isNonZero);
    });
  });

  group('el equipo', () {
    test('cada gimnasio tiene su gente, y el mismo gimnasio, la misma', () {
      final m = _enContrato();
      m.advanceWeek();
      expect(m.companeros, isNotEmpty);
      final List<String> primeros = List.of(m.companeros);
      final m2 = _enContrato();
      m2.advanceWeek();
      expect(m2.companeros, primeros, reason: 'el equipo sale del nombre del gimnasio');
      m.currentGym = availableGyms.firstWhere((g) => g.tier == GymTier.elite);
      m.pendingEvent = null;
      m.advanceWeek();
      expect(m.companeros, isNot(primeros), reason: 'gimnasio nuevo, gente nueva');
    });

    test('los compañeros son sparrings gratis con el techo del gimnasio', () {
      final m = _enContrato();
      m.advanceWeek();
      final sp = m.sparringsDelEquipo;
      expect(sp, isNotEmpty);
      expect(sp.every((p) => p.cost == 0), isTrue);
      expect(sp.every((p) => p.qualityLevel <= techoDeSparring(m.currentGym!.tier)), isTrue);
      expect(identical(sp, m.sparringsDelEquipo), isTrue, reason: 'la selección de la pantalla no se pierde');
    });

    test('rechazar a un compañero no se castiga; aceptarlo rompe el equipo', () {
      final m = _enContrato();
      m.advanceWeek();
      final Fighter companero = m.equipo.first;
      m.currentOffer = FightOffer(companero, m.week + 10, m.month, m.year, 1000);
      final rechazos = m.rejectedFights;
      m.declineOffer();
      expect(m.rejectedFights, rechazos);
      m.currentOffer = FightOffer(companero, m.week + 10, m.month, m.year, 1000);
      m.acceptOffer();
      expect(m.esCompanero(companero.name), isFalse);
      expect(m.rivals, contains(companero.name));
    });
  });

  test('todo lo nuevo sobrevive a cerrar la app', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _enContrato();
    m.advanceWeek();
    m.currentFighter.dudas = 33;
    m.paisDelJugador = 'Japón';
    m.scheduledFight = ScheduledFight(_f('Rival', rank: 5), m.week + 5, m.month, m.year, 1000,
        sede: const Sede('Ciudad de México', 'México', -6, 2240), pocoAviso: true)
      ..rivalSinCampamento = true
      ..llegadaPronto = true;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.currentFighter.dudas, 33);
    expect(c.paisDelJugador, 'Japón');
    expect(c.companeros, m.companeros);
    final sf = c.scheduledFight!;
    expect(sf.sede?.ciudad, 'Ciudad de México');
    expect(sf.sede?.altitud, 2240);
    expect(sf.pocoAviso, isTrue);
    expect(sf.rivalSinCampamento, isTrue);
    expect(sf.llegadaPronto, isTrue);
  });
}
