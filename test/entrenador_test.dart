// El modo entrenador a fondo (lib/entrenador.dart): niveles y métodos,
// obediencia en la pelea, el pupilo que se va sigue su carrera, el establo,
// la edad, los logros y el guardado.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 70,
    )
      ..wins = 18
      ..losses = 4;

/// Un entrenador recién empezado con su primer pupilo.
Manager _entrenando() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  m.retire('Se retira', voluntaria: true);
  m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
  return m;
}

void main() {
  test('la experiencia da niveles y los niveles, métodos', () {
    final e = CarreraDeEntrenador.desde(_f('Yo'), 2026);
    expect(e.nivel, 1);
    expect(e.puntosLibres, 0);
    e.victorias = 10;
    expect(e.nivel, greaterThanOrEqualTo(3));
    expect(e.puntosLibres, e.nivel - 1);
    expect(e.rango, isNot('Ayudante'));
  });

  test('aprender métodos cuesta puntos, y cada uno hace lo suyo', () {
    final m = _entrenando();
    final CarreraDeEntrenador e = m.entrenador!;
    expect(m.aprenderMetodo(MetodoEntrenador.disciplina), contains('sube de nivel'));
    e.victorias = 30;
    final double antes = m.obedienciaDelPupilo;
    m.aprenderMetodo(MetodoEntrenador.disciplina);
    expect(m.obedienciaDelPupilo, greaterThan(antes));
    final int cura = e.esquina.healBonus;
    m.aprenderMetodo(MetodoEntrenador.esquinaDeElite);
    expect(e.esquina.healBonus, greaterThan(cura));
    // La lectura de rivales: el mismo plan rinde más.
    final rival = _f('Rival', nivel: 70)..takedownDefense = 45;
    m.scheduledFight = ScheduledFight(rival, m.week + 10, m.month, m.year, 1000);
    m.elegirPlan(PlanDePelea.derribo);
    m.scheduledFight!.avancesConPlan = kAvancesParaElPlan;
    final double plan = m.efectoDelPlanActual!;
    m.aprenderMetodo(MetodoEntrenador.lecturaDeRivales);
    expect(m.efectoDelPlanActual!, greaterThan(plan));
  });

  test('la obediencia: con poca confianza, el pupilo hace menos caso', () {
    final m = _entrenando();
    m.entrenador!.confianza = 90;
    final double alta = m.obedienciaDelPupilo;
    m.entrenador!.confianza = 10;
    expect(m.obedienciaDelPupilo, lessThan(alta));
    expect(m.obedienciaDelPupilo, greaterThanOrEqualTo(0.35));
  });

  test('el carácter del pupilo: el rebelde hace menos caso', () {
    final e = CarreraDeEntrenador.desde(_f('Yo'), 2026);
    final rebelde = _f('R')..discipline = 40;
    final disciplinado = _f('D')..discipline = 85;
    expect(caracterDe(rebelde), 'Rebelde');
    expect(caracterDe(disciplinado), 'Disciplinado');
    expect(caracterDe(_f('S')..charisma = 90), 'Showman');
    expect(e.obediencia(rebelde), lessThan(e.obediencia(disciplinado)));
  });

  test('el pupilo que dejas ir sigue su carrera en el mundo', () {
    final m = _entrenando();
    final Fighter pupilo = m.currentFighter;
    m.dejarDeEntrenarle();
    expect(m.entrenador!.sinPupilo, isTrue);
    expect(m.delMundo(pupilo.name), isNotNull, reason: 'no desaparece: vuelve a su liga');
    expect(m.entrenador!.historial.last.fin, 'le dejaste ir');
  });

  test('el establo: fichar con cupo, dejar ir, y te sigue si cambias de gimnasio', () {
    final m = _entrenando();
    final CarreraDeEntrenador e = m.entrenador!;
    final candidatos = m.candidatosAlEstablo(rng: Random(1));
    expect(candidatos, isNotEmpty);
    while (m.companeros.length < e.capacidadDelEstablo && candidatos.isNotEmpty) {
      m.ficharParaElEstablo(candidatos.removeAt(0));
    }
    final List<String> antes = List.of(m.companeros);
    final extra = m.candidatosAlEstablo(rng: Random(2)).firstOrNull;
    if (extra != null && m.companeros.length >= e.capacidadDelEstablo) {
      expect(m.ficharParaElEstablo(extra), contains('lleno'));
    }
    m.currentGym = availableGyms.firstWhere((g) => g.tier == GymTier.elite);
    m.pendingEvent = null;
    m.advanceWeek();
    expect(m.companeros, antes, reason: 'el establo sigue al entrenador');
    m.dejarIrDelEstablo(antes.first);
    expect(m.companeros, isNot(contains(antes.first)));
  });

  test('con más compañeros que plazas no hay plazas negativas ni entra nadie más', () {
    final m = _entrenando();
    final CarreraDeEntrenador e = m.entrenador!;
    final gente = m.candidatosAlEstablo(rng: Random(1));
    m.companeros = [for (final f in m.mundo.take(e.capacidadDelEstablo + 1)) f.name];
    final antes = List.of(m.companeros);
    expect(m.plazasLibresDelEstablo, 0);
    expect(m.ficharParaElEstablo(gente.firstWhere((f) => !antes.contains(f.name))), contains('lleno'));
    expect(m.companeros, antes, reason: 'a los que vinieron contigo no se les echa');
    m.companeros.removeRange(1, m.companeros.length);
    expect(m.plazasLibresDelEstablo, e.capacidadDelEstablo - 1);
  });

  test('entrenando, el gimnasio no trae más gente de la que cabe', () {
    for (final g in availableGyms) {
      final m = _entrenando();
      m.companeros = [];
      m.gimnasioDeLosCompaneros = '';
      m.currentGym = g;
      m.pendingEvent = null;
      m.advanceWeek();
      expect(m.companeros.length, lessThanOrEqualTo(m.entrenador!.capacidadDelEstablo), reason: g.name);
    }
  });

  test('a los 76 se cuelga la pizarra', () {
    final m = _entrenando();
    m.entrenador!.edad = 75;
    final int ano = m.year;
    for (int i = 0; i < 400 && m.year == ano && !m.isRetired; i++) {
      m.pendingEvent = null;
      m.injuredWeeks = 0;
      m.advanceWeek();
    }
    expect(m.entrenador!.retirado, isTrue);
    expect(m.entrenador!.sinPupilo, isTrue);
  });

  test('logros de entrenador y guardado de los métodos', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _entrenando();
    m.resolveProfessionalFight(
        opponent: _f('Rival', nivel: 60)..rank = 9, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
        finalPurse: 1000, originalContractSize: 3, saludCabeza: 90);
    expect(m.unlockedAchievements, contains('coach_first'));
    m.entrenador!.victorias = 20;
    m.aprenderMetodo(MetodoEntrenador.psicologia);
    m.entrenador!.sueldoExtra = 1500;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.entrenador!.metodos, contains(MetodoEntrenador.psicologia));
    expect(c.entrenador!.sueldoExtra, 1500);
    expect(c.entrenador!.victorias, 20);
  });
}
