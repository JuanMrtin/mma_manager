// Aviso del jugador: "Si te vas de la UFA, que después no te lleguen ofertas del
// DWCS; y si te vas como campeón vuelves a la UFC como lo que te fuiste, no que
// llegas siendo malo fueras como fueras".
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/regreso.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/world_sim.dart';

import 'apoyo/mundo.dart';

League liga(String a) => availableLeagues.firstWhere((l) => l.acronym == a);

Manager en(String donde, {int puesto = 99, int nivel = 90, int g = 16, int p = 1}) {
  final yo = Fighter(
    name: 'Yo Mismo', nickname: '', age: 29, weightClass: kLigero,
    striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
    power: nivel, cardio: nivel, chin: nivel, discipline: 80, injuryProneness: 85, fightIq: nivel, charisma: 80,
  )
    ..wins = g
    ..losses = p;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..firstLeagueOfferSent = true;
  m.currentLeagueOffer = null;
  m.firmarCon(liga(donde), peleas: 4, bolsa: 90000);
  if (puesto <= 15) {
    if (puesto == 0) {
      for (final x in m.getLeagueRanking(liga(donde))) {
        if (x.rank == 0) x.rank = 1;
      }
      m.leagueChampions['${donde}_$kLigero'] = LeagueChampion(donde, kLigero, yo.name, monthWon: m.month, yearWon: m.year);
    }
    yo.rank = puesto;
    m.getLeagueRanking(liga(donde));
  }
  return m;
}

void pasan(Manager m, int meses) {
  for (int i = 0; i < meses; i++) {
    m.month++;
    if (m.month > 12) {
      m.month = 1;
      m.year++;
    }
  }
}

FightRecord pelea(String org, String que, {bool titulo = false}) =>
    FightRecord(opponentName: 'Otro $que', result: que, method: 'DEC', round: 3, leagueName: liga(org).name, ano: 2027, mes: 3, porTitulo: titulo);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('las cuentas: el campeón vuelve a por lo suyo y lo demás se paga', () {
    SitioAlVolver s(int puesto, {int meses = 12, int d = 0, bool peso = true, double nivel = 85}) =>
        sitioDeQuienVuelve(puesto: puesto, mesesFuera: meses, derrotas: d, mismoPeso: peso, nivel: nivel, nivelTop15: 82);
    expect(s(0).puesto, 1);
    expect(s(0).porElCinturon, isTrue);
    expect(s(0, d: 1).porElCinturon, isFalse);
    expect(s(0, d: 1).puesto, inInclusiveRange(2, 6));
    expect(s(0, meses: 120, d: 5, nivel: 60).puesto, lessThanOrEqualTo(13), reason: 'haber sido campeón no se borra');
    expect(s(4).puesto, inInclusiveRange(4, 6));
    expect(s(4, d: 2).puesto, greaterThan(8));
    expect(s(13, d: 2).puesto, 99);
    expect(s(99).puesto, 99);
  });

  test('te vas campeón de la UFA, ganas fuera y vuelves: tu primera pelea es por el cinturón', () {
    final m = en('UFA', puesto: 0);
    m.currentFighter.history.insert(0, pelea('UFA', 'W', titulo: true));
    m.advanceWeek();
    expect(m.currentFighter.rank, 0);
    m.salirDeTuContrato('Se va.');
    m.firmarCon(liga('PFC'), peleas: 2, bolsa: 50000);
    m.currentFighter.history.insert(0, pelea('PFC', 'W'));
    m.advanceWeek();
    pasan(m, 14);
    m.salirDeTuContrato('Se va.');
    expect(m.comoVolveriasA(liga('UFA')), contains('por él'));
    expect(m.bolsaDeVuelta(liga('UFA'), 1000), greaterThanOrEqualTo(80000), reason: 'cobra como quien era');
    m.firmarCon(liga('UFA'), peleas: 4, bolsa: 90000);
    expect(m.currentFighter.rank, 1);
    m.ofrecerPelea();
    expect(m.currentOffer!.opponent.rank, 0, reason: 'contra ${m.currentOffer!.opponent.name}');
  });

  test('te vas clasificado: vuelves cerca de donde estabas, no de cero', () {
    final m = en('UFA', puesto: 6);
    m.advanceWeek();
    final int era = m.currentFighter.rank;
    m.salirDeTuContrato('Se va.');
    pasan(m, 10);
    m.firmarCon(liga('UFA'), peleas: 3, bolsa: 40000);
    expect(m.currentFighter.rank, inInclusiveRange(era, era + 2));
  });

  test('una partida de antes, sin el puesto apuntado: sale de tus peleas', () {
    final m = en('PFC');
    m.currentFighter.history.insert(0, pelea('UFA', 'W', titulo: true));
    expect(m.comoTeFuisteDe(liga('UFA'))!.campeon, isTrue);
  });

  test('la Contender no llama a quien ya estuvo en la UFA, aunque se fuera sin pelear', () {
    final m = en('UFA');
    m.advanceWeek();
    m.salirDeTuContrato('Se va.');
    m.currentFighter
      ..winStreak = 6
      ..history.insert(0, pelea('OKT', 'W'));
    expect(m.estuvisteEnLaUfa, isTrue);
    expect(m.puedeIrALaContender, isFalse);
    for (int i = 0; i < 40; i++) {
      m.currentLeagueOffer = null;
      m.generarOfertaDeLiga();
      final o = m.currentLeagueOffer;
      expect([if (o != null) ...[o.league.acronym, for (final x in o.otras) x.league.acronym]], isNot(contains('DWC')));
    }
  });

  test('ni con las siglas en el historial en vez del nombre entero', () {
    final m = en('OKT');
    m.currentFighter
      ..winStreak = 4
      ..history.insertAll(0, [pelea('OKT', 'W'), pelea('UFA', 'L')..leagueName = 'UFA']);
    expect(m.puedeIrALaContender, isFalse);
  });

  test('los del mundo tampoco: se acuerda aunque su historial ya no lo diga, y al cargar', () async {
    final m = en('OKT');
    final x = m.mundo.firstWhere((f) => f.leagueTag == etiquetaPrincipal('UFA') && f.rank != 0);
    x
      ..leagueTag = etiquetaPrincipal('OKT')
      ..age = 26
      ..rank = 99
      ..wins = 12
      ..losses = 1
      ..winStreak = 5
      ..history.clear();
    expect(meritoParaLaContender(x), isFalse);
    m.advanceWeek();
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final y = c.mundo.firstWhere((f) => f.name == x.name);
    expect(y.pasoPorLaUfa, isTrue);
    expect(y.creado, x.creado);
    expect(c.comoTeFuisteDe(liga('OKT'))!.peso, kLigero);
    expect(c.mesDeHoy, m.mesDeHoy);
  });
}
