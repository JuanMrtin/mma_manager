// Lesiones durante la pelea (lib/lesion_pelea.dart): salen pocas, restan lo
// que tienen que restar, se guardan si la app se cierra y dejan su baja.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/comision.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/lesion_pelea.dart';
import 'package:mma_manager/manager.dart';

Fighter _f(String n, {int resistencia = 70}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 70,
      injuryProneness: resistencia, fightIq: 72, charisma: 60,
    );

FightEngine _pelea(int semilla, Fighter a, Fighter b, {void Function(FightEngine)? antes}) {
  final e = FightEngine(rng: Random(semilla))..maxRounds = 3;
  antes?.call(e);
  a.resetFightStatus();
  b.resetFightStatus();
  while (!e.isFinished) {
    e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
  }
  return e;
}

void main() {
  test('salen en pocas peleas, y más en los cuerpos de cristal', () {
    int normal = 0, cristal = 0;
    for (int i = 0; i < 600; i++) {
      final e1 = _pelea(i, _f('A'), _f('B'));
      if (e1.lesionA != null) normal++;
      final e2 = _pelea(i, _f('A', resistencia: 45), _f('B'));
      if (e2.lesionA != null) cristal++;
    }
    expect(normal / 600, inInclusiveRange(0.01, 0.08));
    expect(cristal, greaterThan(normal));
  });

  test('una mano rota resta en la jaula', () {
    int sano = 0, roto = 0;
    for (int i = 0; i < 600; i++) {
      final a1 = _f('A'), b1 = _f('B');
      if (_pelea(i, a1, b1).wonBy(a1)) sano++;
      final a2 = _f('A'), b2 = _f('B');
      if (_pelea(i, a2, b2, antes: (e) => e.lesionA = const LesionDePelea(ZonaLesionPelea.mano, 1)).wonBy(a2)) roto++;
    }
    expect(roto, lessThan(sano));
  });

  test('una rodilla puede parar la pelea, y eso no es un KO para la comisión ni para la barbilla', () {
    expect(suspensionTrasPelea(perdio: true, metodo: 'TKO (Lesión)', saludCabeza: 90), isNull);
    expect(isKoMethod('TKO (Lesión)'), isTrue, reason: 'en el récord cuenta como TKO');
  });

  test('el desenlace guardado conserva la lesión', () {
    final a = _f('A'), b = _f('B');
    final e = _pelea(1, a, b, antes: (e) => e.lesionA = const LesionDePelea(ZonaLesionPelea.rodilla, 2));
    final d = e.desenlace(a);
    final otra = FightEngine()..aplicarDesenlace(d, a, b);
    expect(otra.lesionDe(a)?.zona, ZonaLesionPelea.rodilla);
  });

  test('después: baja, médico y la pelea siguiente fuera si no llegas', () {
    final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = l
      ..fightsLeftOnContract = 3
      ..money = 20000;
    m.currentLeagueOffer = null;
    m.scheduledFight = ScheduledFight(_f('Siguiente'), m.week + 10, m.month, m.year, 800);
    final dinero = m.money;
    final aviso = m.lesionarseEnLaPelea(const LesionDePelea(ZonaLesionPelea.mano, 1), rng: Random(3));
    expect(m.injuredWeeks, greaterThanOrEqualTo(30));
    expect(m.money, lessThan(dinero));
    expect(m.scheduledFight, isNull);
    expect(aviso, contains('días de baja'));
  });
}
