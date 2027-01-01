// ignore_for_file: avoid_print
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/tatami.dart';

void main() {
  test('diag: muchos relatos distintos', () {
    final Map<String, String> malos = {};
    final Map<String, int> veces = {};
    for (int semilla = 0; semilla < 60; semilla++) {
      sembrarAzar(semilla);
      for (final d in Deporte.values) {
        if (disciplina(d).tapiz == null) continue;
        final Peores2D r = {};
        for (int i = 0; i < 8; i++) {
          final c = CombateDeTapiz(disciplina(d), EnElTapiz(1, 'Uno', 78), EnElTapiz(2, 'Dos', 74), rng: Random(i))
            ..resolver();
          medirElRelato2D(r, d, c.relato, pelea: i);
        }
        for (final e in r.entries) {
          final String que = e.key.split('|').first;
          final double tope = que == 'arbitro cabeza' ? 6 : que == 'arbitro cadera' ? 3 : que == 'luchador cadera' ? 9 : que == 'luchador cabeza' ? 14 : que == 'fuera' ? 0.05 : que == 'no toca' ? 0.05 : 0;
          if (e.value.$1 > tope) {
            final String k = '${e.key.split('|').first} | ${e.value.$2.split(' ms').first}';
            veces[k] = (veces[k] ?? 0) + 1;
            malos.putIfAbsent(k, () => 'semilla $semilla ${e.value.$1.toStringAsFixed(2)} ${e.value.$2}');
          }
        }
      }
    }
    sembrarAzar(null);
    for (final e in malos.entries) {
      print('MAL ${e.key} x${veces[e.key]} :: ${e.value}');
    }
    print('TOTAL MAL ${malos.length}');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
