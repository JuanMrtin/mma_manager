// El centro de pospelea (lib/pospelea.dart): los golpes por zona cuadran con
// los oficiales, el último asalto se ve aunque se corte, y lo bueno y lo malo
// sale de lo que pasó.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/judges.dart';
import 'package:mma_manager/pospelea.dart';

Fighter _f(String n, {int nivel = 72}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: 72, charisma: 60,
    );

FightEngine _pelea(int semilla, Fighter a, Fighter b) {
  final e = FightEngine(rng: Random(semilla))..maxRounds = 3;
  a.resetFightStatus();
  b.resetFightStatus();
  while (!e.isFinished) {
    e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
  }
  return e;
}

const LadoAsalto _nada = LadoAsalto(
    dano: 0, golpes: 0, derribos: 0, caidas: 0, sumisiones: 0, control: 0, presion: 0, ultimoMinuto: 0, minutos: 0);

LadoAsalto _lado(int golpes) => LadoAsalto(
    dano: 0, golpes: golpes, derribos: 0, caidas: 0, sumisiones: 0, control: 0, presion: 0, ultimoMinuto: 0, minutos: 0);

EstadisticasPelea _s({
  int golpes = 30,
  int lanzados = 70,
  int golpesRival = 30,
  int lanzadosRival = 70,
  int derribos = 0,
  int intentos = 0,
  int derribosRival = 0,
  int intentosRival = 0,
  int caidas = 0,
  int caidasRival = 0,
  int control = 0,
  int controlRival = 0,
}) =>
    EstadisticasPelea(
      golpes: golpes, golpesLanzados: lanzados, derribos: derribos, derribosIntentados: intentos,
      caidas: caidas, sumisiones: 0, controlSeg: control,
      golpesRival: golpesRival, golpesLanzadosRival: lanzadosRival, derribosRival: derribosRival,
      derribosIntentadosRival: intentosRival, caidasRival: caidasRival, sumisionesRival: 0, controlSegRival: controlRival,
    );

void main() {
  test('los golpes por zona suman los golpes limpios oficiales, de los dos lados', () {
    for (int i = 0; i < 150; i++) {
      final a = _f('A'), b = _f('B');
      final e = _pelea(i, a, b);
      final (dadosA, recibidosA) = e.zonasDe(a);
      final (dadosB, recibidosB) = e.zonasDe(b);
      expect(dadosA.reduce((x, y) => x + y), e.sigStrikesA, reason: 'semilla $i');
      expect(dadosB.reduce((x, y) => x + y), e.sigStrikesB, reason: 'semilla $i');
      expect(recibidosA, dadosB);
      expect(recibidosB, dadosA);
      expect(e.esLadoA(a), isTrue);
      expect(e.esLadoA(b), isFalse);
    }
  });

  test('las piernas y el cuerpo también reciben', () {
    int piernas = 0, cuerpo = 0, total = 0;
    for (int i = 0; i < 100; i++) {
      final a = _f('A'), b = _f('B');
      final e = _pelea(i, a, b);
      piernas += e.zonasA[2] + e.zonasB[2];
      cuerpo += e.zonasA[1] + e.zonasB[1];
      total += e.sigStrikesA + e.sigStrikesB;
    }
    expect(piernas / total, inInclusiveRange(0.04, 0.35));
    expect(cuerpo / total, inInclusiveRange(0.08, 0.4));
  });

  test('el asalto del final se ve aunque no llegue a la bocina, y solo entonces', () {
    int cortados = 0;
    for (int i = 0; i < 200; i++) {
      final a = _f('A'), b = _f('B', nivel: 55);
      final e = _pelea(i, a, b);
      final ResumenAsalto? ultimo = e.asaltoSinTerminar;
      if (e.winMethod == 'DEC' || e.winMethod == 'DRAW') {
        expect(ultimo, isNull, reason: 'a los puntos se pelearon todos enteros (semilla $i)');
        expect(e.asaltos.length, 3);
      } else if (ultimo != null) {
        cortados++;
        expect(ultimo.numero, e.asaltoFinal);
        expect(e.asaltos.length, ultimo.numero - 1);
      }
    }
    expect(cortados, greaterThan(20), reason: 'un 72 contra un 55 acaba antes del límite a menudo');
  });

  test('una paliza: positivos sin negativos, ordenados por peso', () {
    final a = analizarPelea(
      s: _s(golpes: 60, lanzados: 95, golpesRival: 12, caidas: 2, derribos: 3, intentos: 4, control: 300),
      asaltos: [(yo: _lado(20), rival: _lado(5)), (yo: _lado(30), rival: _lado(4))],
      gane: true,
      perdi: false,
      antesDelLimite: true,
      asaltoFinal: 2,
      cortesSuyos: 1,
    );
    expect(a.positivos, hasLength(3));
    expect(a.negativos, isEmpty);
    expect(a.positivos.first.texto, 'Terminaste la pelea en el asalto 2');
    for (int i = 1; i < a.positivos.length; i++) {
      expect(a.positivos[i - 1].peso, greaterThanOrEqualTo(a.positivos[i].peso));
    }
  });

  test('una derrota: lo malo dice lo que pasó', () {
    final a = analizarPelea(
      s: _s(golpes: 10, lanzados: 60, golpesRival: 40, caidasRival: 1, derribosRival: 3, intentosRival: 4,
          controlRival: 400, intentos: 5),
      asaltos: [(yo: _lado(10), rival: _lado(20)), (yo: _lado(4), rival: _lado(25)), (yo: _lado(2), rival: _nada)],
      gane: false,
      perdi: true,
      antesDelLimite: true,
      asaltoFinal: 3,
      puntosQuitados: 1,
      cuantos: 10,
    );
    final textos = a.negativos.map((p) => p.texto).toList();
    expect(textos.first, 'La pelea se te acabó en el asalto 3');
    expect(textos, contains('Te tumbó una vez'));
    expect(textos, contains('Te derribó 3 veces'));
    expect(textos, contains('Ningún derribo en 5 intentos'));
    expect(textos, contains('Te quitaron un punto por faltas'));
    expect(textos, contains('Fallaste mucho: solo conectaste el 17%'));
    expect(textos, contains('Te vaciaste: el ritmo cayó al final'),
        reason: 'el tercero, cortado, no cuenta: del 10 del primero al 4 del segundo');
  });

  test('una pelea pareja y corta no se inventa nada', () {
    final a = analizarPelea(
      s: _s(golpes: 4, lanzados: 10, golpesRival: 4, lanzadosRival: 10),
      asaltos: const [],
      gane: true,
      perdi: false,
      antesDelLimite: false,
      asaltoFinal: 3,
    );
    expect(a.positivos, isEmpty);
    expect(a.negativos, isEmpty);
  });
}
