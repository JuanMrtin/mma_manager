// Recurrir a la comisión una decisión que casi todo el mundo vio al revés.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/judges.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/recurso.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';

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

/// Pierde una decisión polémica contra el #4.
Fighter _robo(Manager m, {int imagenes = 2}) {
  final Fighter rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 4);
  m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 20000);
  m.resolveProfessionalFight(
      opponent: rival, playerWon: false, isDraw: false, winMethod: 'DEC', round: 3,
      finalPurse: 20000, originalContractSize: 8, decisionPolemica: true, revisionDelRobo: imagenes);
  return rival;
}

void _avanzar(Manager m, bool Function() hasta) {
  for (int g = 0; g < 200 && !hasta(); g++) {
    if (m.pendingEvent?.title != 'ROBO EN LAS TARJETAS') m.pendingEvent = null;
    m.historias.abiertas.clear();
    m.currentOffer = null;
    m.advanceWeek();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(5);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('el abogado cuesta una décima de la bolsa, con mínimo y máximo', () {
    expect(costeDelRecurso(20000), 2000);
    expect(costeDelRecurso(1000), kAbogadoMinimo);
    expect(costeDelRecurso(10000000), kAbogadoMaximo);
  });

  test('solo una derrota polémica se puede recurrir', () {
    final m = _en();
    final Fighter rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 4);
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 20000);
    m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
        finalPurse: 20000, originalContractSize: 8, decisionPolemica: true);
    expect(m.recurso, isNull);
    _robo(m);
    expect(m.recurso!.coste, 2000);
  });

  test('se ofrece, se paga al recurrir y la comisión contesta', () {
    final m = _en();
    final Fighter rival = _robo(m);
    _avanzar(m, () => m.pendingEvent?.title == 'ROBO EN LAS TARJETAS');
    expect(m.pendingEvent?.description, contains(rival.name));
    m.resolveEvent(optionA: true);
    expect(m.recurso!.resuelve, greaterThan(m.mesDeHoy));
    expect((m.cuentasDelAno['Abogados'] ?? 0) + (m.cuentasAnoPasado['Abogados'] ?? 0), -2000);
    _avanzar(m, () => m.recurso == null);
    expect(m.recurso, isNull);
  });

  test('si no se presenta a tiempo, se pierde el plazo', () {
    final m = _en();
    _robo(m);
    m.currentFighter.morale = 50;
    for (int g = 0; g < 80; g++) {
      m.pendingEvent = null;
      m.historias.abiertas.clear();
      m.currentOffer = null;
      m.advanceWeek();
    }
    expect(m.recurso, isNull);
    expect(m.currentFighter.history.first.result, 'L');
  });

  /// Presenta el recurso y deja que la comisión conteste.
  FightRecord contesta(Manager m, Fighter rival) {
    m.recurso!.resuelve = m.mesDeHoy;
    m.pendingEvent = null;
    m.advanceWeek();
    expect(m.recurso, isNull);
    return m.currentFighter.history.firstWhere((h) => h.opponentName == rival.name);
  }

  test('con un robo claro, sin resultado y recuperas el puesto', () {
    final m = _en();
    final Fighter rival = _robo(m);
    final int derrotas = m.currentFighter.losses;
    final int suyas = rival.wins;
    expect(contesta(m, rival).result, 'NC');
    expect(m.currentFighter.losses, derrotas - 1);
    expect(m.delMundo(rival.name)!.wins, lessThanOrEqualTo(suyas - 1));
    expect(m.currentFighter.rank, lessThanOrEqualTo(6));
  });

  test('si es discutible, la derrota se queda y hay revancha', () {
    final m = _en();
    final Fighter rival = _robo(m, imagenes: 1);
    expect(contesta(m, rival).result, 'L');
    expect(m.peleaHablada(rival.name) || m.scheduledFight?.opponent.name == rival.name, isTrue);
  });

  test('si la tarjeta se sostiene, no cambia nada', () {
    final m = _en();
    final Fighter rival = _robo(m, imagenes: 0);
    expect(contesta(m, rival).result, 'L');
    expect(m.consecuencias.prometida, isNull);
  });

  test('lo que ve la comisión sale de la pelea, sin suerte', () {
    LadoAsalto lado(double dano, int golpes) => LadoAsalto(
        dano: dano, golpes: golpes, derribos: 0, caidas: 0, sumisiones: 0, control: 0, presion: 0, ultimoMinuto: 0, minutos: 0);
    ResumenAsalto asalto(double a, double b) => ResumenAsalto(numero: 1, a: lado(a, a.round()), b: lado(b, b.round()));
    expect(revisarLasImagenes([asalto(30, 12), asalto(28, 14), asalto(25, 10)]), 2);
    expect(revisarLasImagenes([asalto(30, 12), asalto(28, 14), asalto(10, 25)]), 1);
    expect(revisarLasImagenes([asalto(10, 25), asalto(12, 28), asalto(30, 12)]), 0);
    expect(revisarLasImagenes([]), 0);
  });

  test('el recurso se guarda', () async {
    final m = _en();
    _robo(m);
    await SaveGame.save(m);
    expect((await SaveGame.load())!.recurso!.toJson(), m.recurso!.toJson());
  });
}
