// El vídeo de tu sparring, filtrado: el rival lo ve, y decides si cambiar de
// táctica o dejarlo como señuelo.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/mundo.dart';

Manager _en() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 28, weightClass: kLigero,
    striking: 80, grappling: 80, submissions: 80, takedownDefense: 80, power: 80, cardio: 80, chin: 80,
    discipline: 80, injuryProneness: 100, fightIq: 80, charisma: 70,
  )
    ..wins = 10
    ..losses = 1;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..fightsLeftOnContract = 8
    ..contractSize = 8
    ..currentContractPurse = 20000
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.getLeagueRanking(m.currentLeague!);
  yo.rank = 6;
  return m;
}

/// Firmado y con el plan trabajado; salta el vídeo.
Manager _filtrado() {
  final m = _en();
  final Fighter rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 4)..fightIq = 70;
  m.scheduledFight = ScheduledFight(rival, m.week + 4, m.month, m.year, 20000)
    ..plan = PlanDePelea.derribo.index
    ..avancesConPlan = 4;
  m.pendingEvent = null;
  m.debugVideoFiltrado();
  return m;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(5);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('salta en una pelea que se mira, con el plan trabajado, y no dos veces', () {
    final m = _filtrado();
    expect(m.pendingEvent?.title, 'Se filtra tu sparring');
    expect(m.pendingEvent!.description, contains('creerse lo primero'));
    m.pendingEvent = null;
    m.debugVideoFiltrado();
    expect(m.pendingEvent, isNull, reason: 'una vez cada dos años y medio');
  });

  test('cambiar de táctica: el plan empieza de cero y el viejo ya lo tiene', () {
    final m = _filtrado();
    m.pendingEvent!.onOptionA(m);
    final sf = m.scheduledFight!;
    expect(sf.plan, -1);
    expect(sf.planFiltrado, PlanDePelea.derribo.index);
    expect(sf.senuelo, isFalse);
    expect(m.castigoPorElVideo, 0);
    m.elegirPlan(PlanDePelea.derribo);
    expect(m.castigoPorElVideo, kCastigoPorPlanFiltrado);
    m.elegirPlan(PlanDePelea.ritmo);
    expect(m.castigoPorElVideo, 0);
  });

  test('señuelo: si se lo cree y haces otra cosa, le pillas', () {
    final m = _filtrado();
    final double cansado = m.fatigue;
    m.pendingEvent!.onOptionB(m);
    expect(m.fatigue, greaterThan(cansado));
    m.elegirPlan(PlanDePelea.ritmo);
    expect(m.castigoPorElVideo, -kPremioDelSenuelo);
    m.scheduledFight!.opponent.fightIq = 95;
    expect(m.senueloCuela, isFalse);
    expect(m.castigoPorElVideo, 0);
    m.elegirPlan(PlanDePelea.derribo);
    expect(m.castigoPorElVideo, kCastigoPorPlanFiltrado);
  });

  test('se guarda con la partida', () async {
    final m = _filtrado();
    m.pendingEvent!.onOptionB(m);
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.scheduledFight!.planFiltrado, PlanDePelea.derribo.index);
    expect(otra.scheduledFight!.senuelo, isTrue);
  });

  test('en una pelea cualquiera, o sin plan, no sale', () {
    final m = _en();
    final Fighter rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 4);
    m.scheduledFight = ScheduledFight(rival, m.week + 4, m.month, m.year, 20000);
    m.pendingEvent = null;
    m.debugVideoFiltrado();
    expect(m.pendingEvent, isNull);
    m.currentFighter.rank = 40;
    m.scheduledFight!
      ..plan = PlanDePelea.derribo.index
      ..avancesConPlan = 4;
    m.debugVideoFiltrado();
    expect(m.pendingEvent, isNull);
  });
}
