// Lo que las peleas te dejan en el cuerpo (lib/cicatrices.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/cicatrices.dart';
import 'package:mma_manager/cuerpo_de_la_partida.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/decisiones.dart';

Fighter _uno(String n, {int age = 25}) => Fighter(
      name: n, age: age, weightClass: 'Lightweight (155 lbs)',
      striking: 74, grappling: 70, submissions: 68, takedownDefense: 70, power: 72, cardio: 74, chin: 82,
      discipline: 70, injuryProneness: 70, fightIq: 70, charisma: 60);

void main() {
  test('una ceja castigada se abre más, y ahí', () {
    int cortes(List<Cicatriz> l, {bool ceja = false}) {
      int n = 0;
      for (int s = 0; s < 260; s++) {
        final a = _uno('A$s')..cicatrices = List.of(l);
        final b = _uno('B$s')..cicatrices = [];
        final e = FightEngine(rng: Random(s))..maxRounds = 3..ponerSenales(a, b);
        while (!e.isFinished) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        }
        n += ceja ? e.todosLosCortesA.where((c) => c == 'ceja izquierda').length : e.todosLosCortesA.length;
      }
      return n;
    }

    final marcas = List.filled(3, const Cicatriz(ZonaMarcada.cejaIzquierda, 24000));
    expect(cortes(marcas), greaterThan(cortes(const [])));
    expect(cortes(marcas, ceja: true), greaterThan(cortes(const [], ceja: true) * 1.4));
  });

  test('sin nada encima, el motor hace lo mismo que siempre', () {
    String juega(bool con) {
      final a = _uno('A')..cicatrices = [];
      final b = _uno('B')..cicatrices = [];
      final e = FightEngine(rng: Random(6))..maxRounds = 3;
      if (con) e.ponerSenales(a, b);
      while (!e.isFinished) {
        e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
      }
      return '${e.winMethod} ${e.asaltoFinal} ${e.todosLosCortesA} ${e.todosLosCortesB} ${a.currentHeadHealth}';
    }

    expect(juega(true), juega(false));
  });

  test('se apuntan con quién y cuándo, y se guardan', () async {
    final m = await abrir();
    m.currentFighter.cicatrices = [];
    final rival = rivalDe(m);
    final e = FightEngine()..minutosEnElSuelo = 9;
    for (int i = 0; i < 30; i++) {
      e.todosLosCortesA.add('ceja izquierda');
    }
    e.aplicarDesenlace({'gana': 'a', 'metodo': 'DEC'}, m.currentFighter, rival);
    final avisos = m.dejarCicatrices(e, m.currentFighter, rival);
    expect(avisos, isNotEmpty);
    expect(m.misCicatrices.first.cuando, m.year * 12 + m.month - 1);
    m.misCicatrices.addAll(List.filled(3, const Cicatriz(ZonaMarcada.nariz, 24001, quien: 3, lugar: 'Lima')));
    expect(m.historiaDeLaMarca(m.misCicatrices.first), contains(rival.name));
    await SaveGame.save(m);
    final Manager otra = (await SaveGame.load())!;
    expect(otra.misCicatrices.length, m.misCicatrices.length);
    expect(otra.misCicatrices.last.lugar, 'Lima');
    expect(senalesDe(otra.currentFighter).nariz, 3);
  });

  test('operarse la quita, cuesta y te deja de baja', () async {
    final m = await abrir();
    m.currentFighter.cicatrices = List.filled(2, const Cicatriz(ZonaMarcada.nariz, 24001), growable: true);
    m
      ..scheduledFight = null
      ..injuredWeeks = 0
      ..money = 100;
    expect(m.operarLaCara(ZonaMarcada.nariz), contains('no te llega'));
    m.money = 50000;
    m.operarLaCara(ZonaMarcada.nariz);
    expect(m.money, 50000 - costeDeOperar(ZonaMarcada.nariz, 2));
    expect(m.gradoDe(ZonaMarcada.nariz), 0);
    expect(m.misCicatrices.length, 2, reason: 'la historia sigue');
    expect(m.injuredWeeks, bajaDeOperar(ZonaMarcada.nariz));
  });

  test('a cada uno del mundo se le ve siempre lo mismo', () {
    final f = _uno('Veterano', age: 41)..wins = 20..losses = 9;
    expect(senalesDe(f).clave, senalesDe(f).clave);
    expect(senalesDe(f).canas, greaterThan(0));
    expect(senalesDe(_uno('Nuevo', age: 20)).nada, isTrue);
  });
}
