// Los árbitros con nombre y lo que recuerdan (lib/arbitros.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/arbitros.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/decisiones.dart';

Fighter _uno(String n) => Fighter(
      name: n, age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 74, grappling: 70, submissions: 68, takedownDefense: 70, power: 72, cardio: 74, chin: 80,
      discipline: 45, injuryProneness: 30, fightIq: 70, charisma: 60);

({int faltas, int puntos}) _noches(Referee r, {double vigila = 0}) {
  int faltas = 0, puntos = 0;
  for (int s = 0; s < 500; s++) {
    final a = _uno('A'), b = _uno('B');
    final e = FightEngine(rng: Random(s))..maxRounds = 3..vigilaA = vigila;
    while (!e.isFinished) {
      e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced, referee: r);
    }
    faltas += e.faltas.where((f) => f.deA).length;
    puntos += e.puntosQuitadosA;
  }
  return (faltas: faltas, puntos: puntos);
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('dieciséis, distintos, y hay de los cuatro estilos también en las noches grandes', () {
    expect(availableReferees.length, 16);
    expect(availableReferees.map((r) => r.name).toSet().length, 16);
    expect(availableReferees.where((r) => r.grande).map((r) => r.style).toSet().length, RefereeStyle.values.length);
  });

  test('el estricto quita más puntos, y con cuentas pendientes te mira más', () {
    final manso = _noches(arbitroPorNombre('Hank Marrero')!);
    final estricto = _noches(arbitroPorNombre('Walter Crane')!);
    final contigo = _noches(arbitroPorNombre('Walter Crane')!, vigila: 0.9);
    expect(estricto.puntos, greaterThan(manso.puntos));
    expect(contigo.faltas, greaterThan(estricto.faltas));
  });

  test('se acuerda, puedes pedir otro una vez y se guarda', () async {
    sembrarAzar(3);
    final m = await abrir();
    m
      ..scheduledFight = null
      ..currentOffer = null
      ..isProfessional = true;
    m.firmarPelea(rivalDe(m), avances: 20);
    final Referee r = m.assignedReferee!;
    expect(m.historiaConArbitro(r), isEmpty);
    expect(m.loQueTeVigila, 0);
    m.arbitros['${m.tuId}|${r.name}'] = FichaDeArbitro(2, 0, 1);
    expect(m.historiaConArbitro(r), contains('punto'));
    expect(m.loQueTeVigila, greaterThan(0));
    expect(m.puedesPedirOtroArbitro, isTrue);
    final q = m.pedirOtroArbitro();
    expect(q.dice, isNotEmpty);
    expect(m.assignedReferee!.name == r.name, !q.dado);
    expect(m.puedesPedirOtroArbitro, isFalse);
    await SaveGame.save(m);
    final o = (await SaveGame.load())!;
    expect(o.assignedReferee?.name, m.assignedReferee!.name);
    expect(o.scheduledFight!.arbitroPedido, isTrue);
    expect(o.arbitros['${o.tuId}|${r.name}']!.quejas, 1);
  });

  test('un punto quitado queda apuntado', () async {
    final m = await abrir();
    for (int s = 0; s < 600; s++) {
      final a = _uno('A'), b = _uno('B');
      final e = FightEngine(rng: Random(s))..maxRounds = 3..vigilaA = 0.9;
      while (!e.isFinished) {
        e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced, referee: arbitroPorNombre('Walter Crane'));
      }
      final String? dice = m.apuntarAlArbitro(e, gano: e.wonBy(a));
      expect(dice != null, e.puntosQuitadosA > 0);
      if (dice != null) break;
    }
    expect(m.fichaConArbitro(arbitroPorNombre('Walter Crane'))!.puntos, greaterThan(0));
  });
}
