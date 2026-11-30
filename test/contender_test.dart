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
}
