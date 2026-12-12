// La tercera tanda: reglas de cada promotora, plan de pelea, cuotas, puja,
// libra por libra, cirugía, escándalos, carrera de entrenador y campeonato
// nacional.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/favoritos.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/lesion_pelea.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/nacional.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/reglas.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _peso = 'Lightweight (155 lbs)';

Fighter _f(String n, {int nivel = 72, int rank = 8, int edad = 27}) => Fighter(
      name: n, nickname: '', age: edad, weightClass: _peso,
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    )
      ..rank = rank
      ..wins = 8
      ..losses = 2;

Manager _en(String liga, {int rank = 8, int nivel = 72}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _f('Yo', rank: rank, nivel: nivel))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 4
    ..contractSize = 4
    ..currentContractPurse = l.basePurse
    ..money = 200000;
  m.currentLeagueOffer = null;
  return m;
}

int _ganaA(int n, void Function(FightEngine e) preparar, {Tactic b = Tactic.balanced}) {
  int g = 0;
  for (int i = 0; i < n; i++) {
    // Sin ranking: la esquina del rival sale de su puesto, y la de A no está.
    final a = _f('A', rank: 99), x = _f('B', rank: 99);
    final e = FightEngine(rng: Random(i))..maxRounds = 3;
    preparar(e);
    a.resetFightStatus();
    x.resetFightStatus();
    while (!e.isFinished) {
      e.playNextMinute(a, Tactic.balanced, x, b);
    }
    if (e.wonBy(a)) g++;
  }
  return g;
}

void main() {
  group('reglas de cada promotora', () {
    test('ONI pesa por hidratación y sube el límite; Rizen pelea en ring', () {
      expect(reglasDe('ONI').hidratacion, isTrue);
      expect(reglasDe('RIZ').ring, isTrue);
      expect(reglasDe('UFA').unificadas, isTrue);
      final m = _en('ONI');
      m.scheduledFight = ScheduledFight(_f('R'), m.week + 5, m.month, m.year, 1000);
      expect(m.pesajePorHidratacion, isTrue);
      final m2 = _en('UFA');
      m2.scheduledFight = ScheduledFight(_f('R'), m2.week + 5, m2.month, m2.year, 1000);
      expect(m.limiteDeLaPelea, greaterThan(m2.limiteDeLaPelea));
    });

    test('las reglas propias no rompen el equilibrio entre dos iguales', () {
      final normal = _ganaA(500, (e) {});
      final asiatica = _ganaA(500, (e) => e.reglas = reglasDe('ONI'));
      final japonesa = _ganaA(500, (e) => e.reglas = reglasDe('RIZ'));
      for (final g in [normal, asiatica, japonesa]) {
        expect(g / 500, inInclusiveRange(0.42, 0.58));
      }
    });

    test('con rodillazos al suelo, buscar el derribo sale más caro', () {
      final unificadas = _ganaA(600, (e) {}, b: Tactic.takedownHeavy);
      final conRodillas = _ganaA(600, (e) => e.reglas = reglasDe('ONI'), b: Tactic.takedownHeavy);
      expect(conRodillas, greaterThanOrEqualTo(unificadas - 15),
          reason: 'el que lucha contra A no debe salir ganando con las rodillas permitidas');
    });
  });

  group('plan de pelea', () {
    test('atacar su punto débil ayuda; su punto fuerte, resta; y hace falta trabajarlo', () {
      final rival = _f('R')
        ..takedownDefense = 50
        ..chin = 90;
      final yo = _f('Yo')..grappling = 80;
      expect(acierto(PlanDePelea.derribo, rival), 1);
      expect(acierto(PlanDePelea.barbilla, rival), -1);
      expect(efectoDelPlan(PlanDePelea.derribo, yo, rival, kAvancesParaElPlan), greaterThan(0.03));
      expect(efectoDelPlan(PlanDePelea.barbilla, yo, rival, kAvancesParaElPlan), lessThan(0));
      expect(efectoDelPlan(PlanDePelea.derribo, yo, rival, 1),
          lessThan(efectoDelPlan(PlanDePelea.derribo, yo, rival, kAvancesParaElPlan)));
    });

    test('el plan elegido corre con el campamento y se nota en la forma', () {
      final m = _en('AFL');
      final rival = _f('R')..takedownDefense = 45;
      m.scheduledFight = ScheduledFight(rival, m.week + 10, m.month, m.year, 1000);
      final double antes = m.castigoFormaJugador;
      m.elegirPlan(PlanDePelea.derribo);
      for (int i = 0; i < kAvancesParaElPlan; i++) {
        m.pendingEvent = null;
        m.advanceWeek();
      }
      expect(m.scheduledFight?.avancesConPlan, greaterThanOrEqualTo(kAvancesParaElPlan));
      expect(m.castigoFormaJugador, lessThan(antes), reason: 'el castigo negativo es premio');
    });
  });

  group('el favorito', () {
    test('iguales, pelea igualada; el mejor es favorito', () {
      expect(probabilidadDeGanar(_f('A'), _f('B')), closeTo(0.5, 0.01));
      final p = probabilidadDeGanar(_f('A', nivel: 80), _f('B', nivel: 72));
      expect(p, greaterThan(0.85));
      expect(comoTeVen(0.5), 'Pelea igualada');
      expect(comoTeVen(p), anyOf('Eres gran favorito', 'Eres muy favorito'));
      expect(esTapado(0.2), isTrue);
      expect(esGranFavorito(0.8), isTrue);
    });

    test('ganar de tapado da reputación', () {
      final m = _en('AFL', nivel: 60);
      final rival = _f('R', nivel: 80, rank: 2);
      final int rep = m.bonusReputation;
      m.resolveProfessionalFight(
          opponent: rival, playerWon: true, isDraw: false, winMethod: 'KO', round: 1,
          finalPurse: 1000, originalContractSize: 4, saludCabeza: 90);
      expect(m.bonusReputation, greaterThan(rep));
    });
  });

  group('puja entre promotoras', () {
    test('elegir otra, rechazar una y la palanca de la mesa', () {
      final m = _en('AFL');
      final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
      final pfc = availableLeagues.firstWhere((l) => l.acronym == 'PFC');
      final oni = availableLeagues.firstWhere((l) => l.acronym == 'ONI');
      m.currentLeagueOffer = LeagueOffer(pfc, 3, 20000, otras: [LeagueOffer(ufa, 2, 30000), LeagueOffer(oni, 3, 18000)]);
      final motivos = m.palancaPara(m.currentLeagueOffer!).motivos.map((e) => e.$1);
      expect(motivos, contains('Otra promotora te paga más'));
      m.elegirOfertaDeLiga(0);
      expect(m.currentLeagueOffer!.league.acronym, 'UFA');
      expect(m.currentLeagueOffer!.otras.map((o) => o.league.acronym), containsAll(['PFC', 'ONI']));
      m.declineLeagueOffer();
      expect(m.currentLeagueOffer, isNotNull, reason: 'decir que no a una deja la siguiente');
      expect(m.currentLeagueOffer!.league.acronym, isNot('UFA'));
    });
  });

  group('libra por libra', () {
    test('diez, ordenados, y un campeón de la UFA de nivel entra', () {
      final m = _en('UFA', rank: 0, nivel: 95);
      final lista = m.rankingLibraPorLibra();
      expect(lista.length, 10);
      for (int i = 1; i < lista.length; i++) {
        expect(lista[i - 1].$2, greaterThanOrEqualTo(lista[i].$2));
      }
      expect(m.puestoP4P, isNotNull);
    });
  });

  group('operarse o no', () {
    test('la mano rota pide decidir; operarse alarga la baja y no deja secuela', () {
      final m = _en('AFL');
      m.lesionarseEnLaPelea(const LesionDePelea(ZonaLesionPelea.mano, 1), rng: Random(1));
      expect(m.pendingEvent?.title, contains('quirófano'));
      final int baja = m.injuredWeeks;
      final int secuelas = m.currentFighter.chronicInjuries.length;
      m.resolveEvent(optionA: true);
      expect(m.injuredWeeks, greaterThan(baja));
      expect(m.currentFighter.chronicInjuries.length, secuelas);
    });

    test('una lesión crónica se puede operar', () {
      final m = _en('AFL');
      m.currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.rodilla, InjurySeverity.moderada));
      m.operarCronica(0);
      expect(m.currentFighter.chronicInjuries, isEmpty);
      expect(m.injuredWeeks, greaterThan(10));
    });
  });

  test('escándalos: la vida social y la poca disciplina los traen', () {
    final m = _en('AFL');
    final double base = m.probEscandalo;
    m.lifestyle = LifestyleChoice.socialLife;
    m.currentFighter.discipline = 30;
    expect(m.probEscandalo, greaterThan(base * 5));
    m.lifestyle = LifestyleChoice.isolated;
    m.currentFighter.discipline = 85;
    expect(m.probEscandalo, lessThan(base));
  });

  group('carrera de entrenador', () {
    test('al retirarte llevas a una promesa: el juego sigue con ella, y lo tuyo se queda', () {
      final m = _en('AFL');
      m.currentFighter.striking = 92;
      m.retire('Se retira', voluntaria: true);
      final List<Fighter> candidatos = m.candidatosAPupiloAhora(rng: Random(1));
      expect(candidatos, isNotEmpty);
      final Fighter pupilo = candidatos.first;
      final int dinero = m.money;
      m.empezarComoEntrenador(pupilo);
      expect(m.isRetired, isFalse);
      expect(identical(m.currentFighter, pupilo), isTrue);
      expect(m.entrenador?.nombre, 'Yo');
      expect(m.entrenador?.especialidad, 'Golpeo');
      expect(m.money, dinero, reason: 'tu dinero sigue siendo tuyo');
      expect(m.delMundo(pupilo.name), anyOf(isNull, same(pupilo)), reason: 'no está dos veces en el mundo');
      expect(m.entrenador!.bonusPara(kJab), greaterThan(m.entrenador!.bonusPara(kEstrang)));
      m.pendingEvent = null;
      m.advanceWeek();
      expect(m.isRetired, isFalse);
    });

    test('la confianza, las peleas dirigidas y el final de la etapa', () {
      final m = _en('AFL');
      m.retire('Se retira', voluntaria: true);
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(2)).first);
      final CarreraDeEntrenador e = m.entrenador!;
      final int conf = e.confianza;
      m.resolveProfessionalFight(
          opponent: _f('Rival', rank: 5), playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
          finalPurse: 1000, originalContractSize: 4, saludCabeza: 90);
      expect(e.victorias, 1);
      expect(e.confianza, greaterThan(conf));
      m.retire('Se retira el pupilo', voluntaria: true);
      expect(e.sinPupilo, isTrue);
      expect(e.historial.length, 1);
      expect(e.historial.first.victorias, 1);
      // Y se puede seguir con otro.
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(3)).first);
      expect(e.sinPupilo, isFalse);
      expect(m.isRetired, isFalse);
    });

    test('se guarda y se carga', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final m = _en('AFL');
      m.retire('Se retira', voluntaria: true);
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(4)).first);
      m.entrenador!.campeones.add('Alguien');
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.entrenador?.nombre, 'Yo');
      expect(c.entrenador?.pupilo, m.currentFighter.name);
      expect(c.entrenador?.campeones, contains('Alguien'));
      expect(c.currentFighter.name, m.currentFighter.name);
    });
  });

  test('no hay campeonatos nacionales profesionales: en septiembre no invita nadie', () {
    final m = _en('AFL', nivel: 80);
    m.month = 9;
    m.week = 1;
    for (int i = 0; i < 14; i++) {
      expect(m.pendingEvent?.title.startsWith('Campeonato de') == true, isFalse);
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(m.nacional, isNull);
  });

  test('el de una partida guardada a medias se termina: semifinal, final y título', () {
    final m = _en('AFL', nivel: 80);
    final rivales = m.mundo.where((f) => f.weightClass == m.currentFighter.weightClass && f.name != m.currentFighter.name).take(3).toList();
    m.nacional = CampeonatoNacional(
        ano: m.year, pais: 'España', peso: m.currentFighter.weightClass,
        rivalSemifinal: rivales[2].name, otroA: rivales[0].name, otroB: rivales[1].name);
    m.scheduledFight = ScheduledFight(rivales[2], m.week, m.month, m.year, 1500)..nacional = true;
    final int victorias = m.currentFighter.wins;
    m.resolverPeleaNacional(gano: true, empate: false, metodo: 'DEC', asalto: 3, rival: m.scheduledFight!.opponent);
    expect(m.nacional?.fase, 1);
    expect(m.scheduledFight?.nacional, isTrue);
    final int dinero = m.money;
    m.resolverPeleaNacional(gano: true, empate: false, metodo: 'KO', asalto: 1, rival: m.scheduledFight!.opponent);
    expect(m.currentFighter.wins, victorias + 2, reason: 'son peleas oficiales');
    expect(m.nacional, isNull);
    expect(m.palmares.map((p) => p.titulo), contains('Campeón de España'));
    expect(m.money, greaterThan(dinero + premioNacional(m.currentLeague!.basePurse) - 2000));
  });
}
