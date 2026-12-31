// Una reseña de Google Play (22-12-2026, versión 1.0.4): «te puedes pasar media
// vida entrenando sin pelear». Pasaba: con mal récord y cortado de la promotora
// de entrada no volvía a llamar nadie, nunca. Aquí se ponen los casos límite y
// se cuenta cuánto tarda en llegar una pelea o un contrato.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/mundo.dart';

League _liga(String a) => availableLeagues.firstWhere((l) => l.acronym == a);

Manager _m({required int nivel, required int g, required int p, int edad = 25, int dinero = 5000, String ultima = 'AFL', bool contrato = false}) {
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: edad, weightClass: kLigero,
    striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel, power: nivel, cardio: nivel, chin: nivel,
    discipline: 70, injuryProneness: 90, fightIq: nivel, charisma: 40,
  )
    ..potentialCap = max(nivel, 70)
    ..wins = g
    ..losses = p
    ..rank = 99;
  for (int i = 0; i < g + p; i++) {
    yo.history.add(FightRecord(opponentName: 'R$i', result: i.isOdd ? (i ~/ 2 < p ? 'L' : 'W') : (i ~/ 2 < g ? 'W' : 'L'), method: 'DEC', round: 3, leagueName: _liga(ultima).name, ano: 2026, mes: 1));
  }
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..money = dinero
    ..currentLeague = null
    ..currentLeagueOffer = null
    ..fightsLeftOnContract = 0;
  if (contrato) {
    m
      ..currentLeague = _liga(ultima)
      ..fightsLeftOnContract = 3
      ..contractSize = 3
      ..currentContractPurse = 1000;
  }
  return m;
}

/// Avances de dos días hasta que hay contrato o pelea que firmar; -1 si no llega.
int _cuantoTarda(Manager m, {int tope = 200, int? dineroFijo}) {
  for (int i = 1; i <= tope; i++) {
    m
      ..pendingEvent = null
      ..pendingSponsorOffer = null
      ..injuredWeeks = 0;
    m.historias.abiertas.clear();
    if (dineroFijo != null) m.money = dineroFijo;
    m.restFromHome();
    if (m.currentLeagueOffer != null || m.currentOffer != null || m.scheduledFight != null) return i;
  }
  printOnFailure('retirado ${m.isRetired}, ${m.year}/${m.month}, sin nadie ${m.avancesSinNadie}, exclusiva ${m.exclusivaHasta}/${m.currentAbsWeek}, ${m.currentLeague?.acronym} noticias ${m.socialNewsFeed.take(4)}');
  return -1;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));

  Manager tricampeon() {
    final m = _m(nivel: 68, g: 35, p: 4, edad: 36, ultima: 'UFA');
    m.currentFighter.history.insert(
        0, FightRecord(opponentName: 'R', result: 'W', method: 'DEC', round: 5, leagueName: _liga('UFA').name, ano: 2026, mes: 1, porTitulo: true));
    return m;
  }

  test('a un campeón de la UFA le llama una grande, no una de barrio', () {
    for (int s = 1; s <= 6; s++) {
      sembrarAzar(s);
      final m = tricampeon();
      expect(m.nombreGrande, isTrue);
      final int tarda = _cuantoTarda(m, tope: 30);
      expect(tarda, isNot(-1), reason: 'semilla $s');
      expect(m.currentLeagueOffer!.league.prestige, greaterThanOrEqualTo(70), reason: 'semilla $s: ${m.currentLeagueOffer!.league.acronym}');
    }
  });

  test('en la negociación exclusiva el aviso dice por qué no llaman', () {
    final m = tricampeon()
      ..exclusivaDe = 'UFA'
      ..avancesSinNadie = 20;
    m.exclusivaHasta = m.currentAbsWeek + 10;
    expect(m.porQueNadieLlama, contains('Negociación exclusiva'));
    expect(m.porQueNadieLlama, isNot(contains('récord')));
  });

  final casos = <String, (Manager Function(), int?)>{
    'flojo, 0-4, cortado de la de entrada': (() => _m(nivel: 50, g: 0, p: 4)..rachaParaVolver['AFL'] = 2, null),
    'normal, 0-4, cortado de la de entrada': (() => _m(nivel: 60, g: 0, p: 4)..rachaParaVolver['AFL'] = 2, null),
    'flojo, 3-9': (() => _m(nivel: 52, g: 3, p: 9)..rachaParaVolver['AFL'] = 2, null),
    'veterano de la grande, ya sin nivel': (() => _m(nivel: 58, g: 15, p: 9, edad: 34, ultima: 'UFA')..rachaParaVolver['UFA'] = 3, null),
    'buen récord, nivel justo': (() => _m(nivel: 64, g: 12, p: 2, ultima: 'CWL'), null),
    'nadie le conoce y es flojo': (() => _m(nivel: 45, g: 1, p: 1), null),
    'cortado de todas las de entrada': (() {
      final m = _m(nivel: 57, g: 2, p: 8);
      for (final a in const ['AFL', 'WOW', 'AKL', 'CBC']) {
        m.rachaParaVolver[a] = 3;
      }
      return m;
    }, null),
    'con contrato y una deuda que no baja de 5.000': (() => _m(nivel: 60, g: 2, p: 1, contrato: true), -3000),
    'con contrato, pero sin peleas y sin renovar': (() => _m(nivel: 60, g: 2, p: 1, contrato: true)..fightsLeftOnContract = 0, null),
    'con contrato, sin deudas': (() => _m(nivel: 60, g: 2, p: 1, contrato: true), 5000),
  };

  for (final e in casos.entries) {
    test('siempre llega una pelea: ${e.key}', () {
      final List<int> tardan = [];
      for (int s = 1; s <= 4; s++) {
        sembrarAzar(s);
        tardan.add(_cuantoTarda(e.value.$1(), dineroFijo: e.value.$2));
      }
      printOnFailure('${e.key}: $tardan');
      expect(tardan.every((x) => x > 0 && x <= 75), isTrue, reason: '$tardan');
    });
  }
}
