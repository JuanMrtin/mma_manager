// Aviso del jugador: "en la DWCS que no te deje rechazar, que en la oferta de
// contrato ya te pongan el rival y aceptes o no".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';

Manager _m() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
    striking: 78, grappling: 78, submissions: 76, takedownDefense: 78, power: 78, cardio: 78, chin: 78,
    discipline: 78, injuryProneness: 80, fightIq: 78, charisma: 70,
  )
    ..wins = 9
    ..losses = 1;
  return Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'CWL');
}

/// La oferta de la Contender, con el rival que elige el juego.
LeagueOffer _ofertaDeLaContender(Manager m) {
  final dwc = availableLeagues.firstWhere((l) => l.acronym == 'DWC');
  final oferta = LeagueOffer(dwc, 1, dwc.basePurse, rival: m.rivalDeLaContender(dwc, Random(3)));
  m.currentLeagueOffer = oferta;
  return oferta;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a un joven la UFA le suele querer ver antes en la Contender', () {
    final m = _m()..currentLeague = null;
    final f = m.currentFighter
      ..age = 23
      ..wins = 15
      ..losses = 0
      ..winStreak = 8
      ..striking = 84
      ..grappling = 84
      ..cardio = 84
      ..chin = 84
      ..power = 84
      ..fightIq = 84;
    f.history.insert(0, FightRecord(opponentName: 'X', result: 'W', method: 'DEC', round: 3, leagueName: 'X'));
    m.firstLeagueOfferSent = true;
    int ufa = 0, contender = 0;
    for (int i = 0; i < 300; i++) {
      m.currentLeagueOffer = null;
      m.generarOfertaDeLiga();
      final String? liga = m.currentLeagueOffer?.league.acronym;
      if (liga == 'UFA') ufa++;
      if (liga == 'DWC') contender++;
    }
    expect(contender, greaterThan(ufa), reason: 'Contender $contender, UFA $ufa');
    expect(ufa, greaterThan(0), reason: 'directo también se puede entrar');
  });

  test('la oferta de la Contender llega con el rival, y firmarla es firmar la pelea', () {
    final m = _m();
    final oferta = _ofertaDeLaContender(m);
    expect(oferta.rival, isNotNull);
    expect(oferta.rival!.weightClass, m.currentFighter.weightClass);
    final rival = oferta.rival!.name;

    m.acceptLeagueOffer();
    expect(m.currentLeague?.acronym, 'DWC');
    expect(m.scheduledFight?.opponent.name, rival, reason: 'la pelea queda firmada al firmar');
    expect(m.currentOffer, isNull, reason: 'no hay una oferta aparte que rechazar');
  });

  test('en la Contender una pelea ofrecida no se puede rechazar', () {
    final m = _m()..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'DWC');
    final rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass);
    m.currentOffer = FightOffer(rival, 10, 6, 2026, 5000);
    m.declineOffer();
    expect(m.currentOffer?.opponent.name, rival.name);
  });

  test('el rival de la oferta sobrevive a guardar y cargar', () async {
    final m = _m();
    final oferta = _ofertaDeLaContender(m);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.currentLeagueOffer?.rival?.name, oferta.rival!.name);
  });
  // Aviso del jugador: "es imposible que venga de perder y me ofrezca
  // contrato para la DWCS, es bien raro".
  test('la Contender no llama a quien viene de perder', () {
    FightRecord pelea(String r) => FightRecord(opponentName: 'X', result: r, method: 'DEC', round: 3, leagueName: 'Cage Warlords');
    final m = _m();
    final f = m.currentFighter;
    f.history
      ..clear()
      ..addAll([pelea('L'), pelea('W'), pelea('W')]);
    f.winStreak = 0;
    expect(m.puedeIrALaContender, isFalse, reason: 'viene de perder');
    f.history.insertAll(0, [pelea('W'), pelea('W')]);
    f.winStreak = 2;
    expect(m.puedeIrALaContender, isTrue, reason: '9-1 y dos victorias seguidas');
    f.losses = 5;
    expect(m.puedeIrALaContender, isFalse, reason: 'con cinco derrotas no es un prospecto');
  });

  test('tras perder, ninguna oferta de la Contender en dos años', () {
    final m = _m()
      ..currentLeague = null
      ..fightsLeftOnContract = 0;
    final f = m.currentFighter;
    f.history
      ..clear()
      ..add(FightRecord(opponentName: 'X', result: 'L', method: 'KO', round: 1, leagueName: 'Cage Warlords'));
    f.winStreak = 0;
    for (int i = 0; i < 360; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      if (m.currentLeagueOffer?.league.acronym == 'DWC') break;
      m.currentLeagueOffer = null;
      m.advanceWeek();
    }
    expect(m.currentLeagueOffer?.league.acronym, isNot('DWC'));
  });

  test('el contrato de la Contender no se negocia', () {
    final m = _m();
    expect(Manager.sePuedeNegociar(_ofertaDeLaContender(m)), isFalse);
  });

  // El jugador (diciembre de 2026): "algunos peleadores pone que son del
  // Contender Series, eso no es así; los que pelean ahí, que sea porque se lo
  // merecen y entran o no, igual que nosotros; puedes hacer más de un Contender
  // si el primero lo pierdes y vuelves a tener una buena racha".
  test('nadie es de la Contender: la base vuelve a ligas de su nivel', () {
    final base = generateDatabase();
    final int enLaBase = base.where((f) => ligaDeEtiqueta(f.leagueTag) == 'DWC').length;
    expect(enLaBase, greaterThan(0), reason: 'la base trae gente de la Contender');
    final m = _m();
    expect(m.mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'DWC'), isEmpty);
    expect(m.objetivosMundo.keys.where((k) => k.startsWith('DWC|')), isEmpty);
    // Una partida de antes, con plazas de la Contender guardadas, también.
    final m2 = Manager(name: 'P', currentFighter: m.currentFighter)
      ..objetivosMundo = {'DWC|Lightweight (155 lbs)': 12, ...m.objetivosMundo}
      ..initGlobalFighters(generateDatabase());
    expect(m2.mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'DWC'), isEmpty);
    expect(m2.objetivosMundo.keys.where((k) => k.startsWith('DWC|')), isEmpty);
  });

  test('el rival de la Contender también se la ha ganado, y viene de su liga', () {
    final m = _m();
    final mundo = m.mundo;
    // Unos cuantos prospectos que vienen ganando en el peso del jugador.
    int puestos = 0;
    for (final f in mundo.where((f) => f.weightClass == m.currentFighter.weightClass)) {
      final String? acr = ligaDeEtiqueta(f.leagueTag);
      final liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
      if (!ligaDeCanteraParaLaContender(liga) || f.rank == 0) continue;
      f
        ..age = 25
        ..wins = 7
        ..losses = 1
        ..winStreak = 3
        ..history.clear();
      if (++puestos >= 6) break;
    }
    for (int i = 0; i < 20; i++) {
      final dwc = availableLeagues.firstWhere((l) => l.acronym == 'DWC');
      final r = m.rivalDeLaContender(dwc, Random(i));
      expect(meritoParaLaContender(r), isTrue, reason: '${r.name} ${r.wins}-${r.losses} racha ${r.winStreak}');
      expect(ligaDeEtiqueta(r.leagueTag), isNot('DWC'));
    }
  });

  test('perder la Contender no cierra la puerta: hace falta otra racha, más larga', () {
    FightRecord pelea(String r, String liga) =>
        FightRecord(opponentName: 'X', result: r, method: 'DEC', round: 3, leagueName: liga);
    final m = _m();
    final f = m.currentFighter;
    f.history
      ..clear()
      ..addAll([pelea('W', 'Cage Warlords'), pelea('W', 'Cage Warlords'), pelea('L', nombreDeLaContender),
                pelea('W', 'Cage Warlords'), pelea('W', 'Cage Warlords')]);
    f.winStreak = 2;
    f.losses = 2;
    expect(m.contendersPerdidas, 1);
    expect(m.puedeIrALaContender, isFalse, reason: 'tras perderla, dos seguidas no bastan');
    f.history.insert(0, pelea('W', 'Cage Warlords'));
    f.winStreak = 3;
    expect(m.puedeIrALaContender, isTrue, reason: 'con tres seguidas, otra oportunidad');
    // Quien la gana ya está en la UFA: no vuelve.
    f.history.insert(0, pelea('W', nombreDeLaContender));
    f.winStreak = 4;
    expect(m.ganasteLaContender, isTrue);
    expect(m.puedeIrALaContender, isFalse);
  });

  test('cada año el mundo tiene su Contender, y quien gana firma con la UFA', () {
    final m = _m();
    final mundo = m.mundo;
    final List<Fighter> dignos = mundo.where(meritoParaLaContender).toList();
    final noches = temporadaDeLaContender(
      mundo: mundo,
      pesosConUfa: {for (final f in mundo) if (f.leagueTag == 'UFA') f.weightClass},
      intocables: const {},
      rng: Random(7),
      ano: 2027,
    );
    expect(noches, isNotEmpty);
    for (final c in noches) {
      final g = mundo.firstWhere((f) => f.name == c.ganador);
      final p = mundo.firstWhere((f) => f.name == c.perdedor);
      expect(dignos.contains(g) && dignos.contains(p), isTrue, reason: 'los dos se la habían ganado');
      expect(g.history.first.leagueName, nombreDeLaContender);
      expect(g.history.first.result, 'W');
      expect(p.history.first.result, 'L');
      expect(c.ligaGanador, isNot('DWC'));
    }
    // Dentro del año del mundo: el ganador acaba en la UFA, el perdedor no.
    final balance = simularAno(
      mundo: mundo,
      objetivos: m.objetivosMundo,
      intocables: const {},
      yaRegistradosFuera: const {},
      rng: Random(11),
      ano: 2028,
    );
    expect(balance.contender, isNotEmpty);
    expect(balance.contender.where((c) => c.contrato), isNotEmpty, reason: 'alguno firma');
    for (final c in balance.contender) {
      final g = mundo.where((f) => f.name == c.ganador).firstOrNull;
      if (g != null && c.contrato) expect(ligaDeEtiqueta(g.leagueTag), 'UFA', reason: c.ganador);
      if (g != null && !c.contrato) expect(ligaDeEtiqueta(g.leagueTag), isNot('UFA'), reason: c.ganador);
    }
    expect(mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'DWC'), isEmpty);
  });

  test('si te gana en la Contender, tu rival firma con la UFA; y la noche se recuerda', () async {
    final m = _m();
    final oferta = _ofertaDeLaContender(m);
    final rival = m.delMundo(oferta.rival!.name)!;
    m.acceptLeagueOffer();
    m.currentFighter.history.insert(
        0, FightRecord(opponentName: rival.name, result: 'L', method: 'KO', round: 2, leagueName: nombreDeLaContender));
    m.evaluateContractRenewal(1);
    expect(ligaDeEtiqueta(rival.leagueTag), 'UFA');
    expect(m.contenderDelMundo.first.ganador, rival.name);
    expect(m.contenderDelMundo.first.jugador, isTrue);
    expect(m.currentLeague, isNull);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.contenderDelMundo.first.ganador, rival.name);
  });
}
