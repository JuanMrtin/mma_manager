// Las peleas rápidas del mundo (lib/pelea_rapida.dart) contra las medias de
// la UFC: un tercio por KO/TKO, uno de cada cinco por sumisión, la mitad a los
// puntos; casi la mitad de las finalizaciones en el primer asalto; el mejor
// gana más, pero no siempre; y el estilo, la edad, la racha y la mandíbula
// cuentan.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/pelea_rapida.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta, nivelDe;

Fighter _f(String n, {int nivel = 75, int edad = 28}) => Fighter(
      name: n, nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    )
      ..wins = 10
      ..losses = 3
      ..kos = 4
      ..subs = 2;

void main() {
  test('los métodos y los asaltos, como en la UFC', () {
    final List<Fighter> mundo = generateDatabase();
    final Random r = Random(7);
    final Map<String, List<Fighter>> div = {};
    for (final f in mundo) {
      final String? l = ligaDeEtiqueta(f.leagueTag);
      if (l == null) continue;
      div.putIfAbsent('$l|${f.weightClass}', () => []).add(f);
    }
    int ko = 0, sub = 0, dec = 0, r1 = 0, fin = 0, favorito = 0, conGap = 0, n = 0;
    for (final l in div.values) {
      l.sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
      for (int i = 0; i + 1 < l.length && i < 20; i += 2) {
        final a = l[i], b = l[i + 1];
        final p = pelearRapido(a, b, r);
        n++;
        switch (p.metodo) {
          case 'KO':
            ko++;
          case 'SUB':
            sub++;
          default:
            dec++;
        }
        if (p.metodo != 'DEC') {
          fin++;
          if (p.asalto == 1) r1++;
        }
        // Con diferencia de verdad: contra el que está cuatro puestos abajo.
        if (i + 4 < l.length) {
          final c = l[i + 4];
          if (pelearRapido(a, c, r).ganaA) favorito++;
          conGap++;
        }
      }
    }
    final double pKo = ko / n, pSub = sub / n, pDec = dec / n;
    // ignore: avoid_print
    print('peleas $n  KO ${(pKo * 100).round()}%  SUB ${(pSub * 100).round()}%  DEC ${(pDec * 100).round()}%  '
        'R1 de las finalizaciones ${(r1 / fin * 100).round()}%  gana el mejor ${(favorito / conGap * 100).round()}%');
    expect(pKo, inInclusiveRange(0.26, 0.38));
    expect(pSub, inInclusiveRange(0.13, 0.24));
    expect(pDec, inInclusiveRange(0.42, 0.56));
    expect(r1 / fin, inInclusiveRange(0.38, 0.58));
    expect(favorito / conGap, inInclusiveRange(0.58, 0.85), reason: 'el mejor gana más, no siempre');
  });

  test('el estilo, la edad, la racha y la mandíbula cuentan', () {
    final Fighter base = _f('Base');
    double p(Fighter a) => probabilidadRapida(a, base);
    final Fighter luchador = _f('Luchador')
      ..grappling = 88
      ..striking = 62;
    final Fighter sinDefensa = _f('Sin defensa')..takedownDefense = 55;
    expect(probabilidadRapida(luchador, sinDefensa), greaterThan(probabilidadRapida(luchador, base)));
    expect(p(_f('Veterano', edad: 39)), lessThan(0.5));
    final Fighter tocado = _f('Tocado')
      ..history.addAll([
        for (int i = 0; i < 3; i++)
          FightRecord(opponentName: 'X$i', result: 'L', method: 'KO', round: 1, leagueName: 'L', ano: 2026, mes: 6 - i),
      ]);
    expect(p(tocado), lessThan(0.4), reason: 'tres KOs seguidos pesan');
    final Fighter cardio = _f('Cardio')..cardio = 92;
    expect(probabilidadRapida(cardio, base, asaltos: 5), greaterThan(probabilidadRapida(cardio, base, asaltos: 3)));

    // Un pegador contra una mandíbula de cristal: muchos KO.
    final Fighter pegador = _f('Pegador')
      ..power = 92
      ..kos = 9
      ..subs = 0;
    final Fighter cristal = _f('Cristal')..chin = 50;
    final Random r = Random(3);
    int kos = 0;
    for (int i = 0; i < 400; i++) {
      if (metodoYAsalto(pegador, cristal, r).$1 == 'KO') kos++;
    }
    expect(kos / 400, greaterThan(0.5));
    // Un especialista en sumisiones contra quien no defiende el suelo.
    final Fighter bjj = _f('BJJ')
      ..submissions = 92
      ..grappling = 88
      ..kos = 0
      ..subs = 8;
    final Fighter debil = _f('Débil')
      ..takedownDefense = 50
      ..grappling = 55;
    int subs = 0;
    for (int i = 0; i < 400; i++) {
      if (metodoYAsalto(bjj, debil, r).$1 == 'SUB') subs++;
    }
    expect(subs / 400, greaterThan(0.4));
  });
}
