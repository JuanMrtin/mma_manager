// ignore_for_file: avoid_print
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/tatami.dart';

double _tope(String que) => switch (que) {
      'suelo desliza' => 0.9,
      'suelo salto' => 2.6,
      _ => 0.5,
    };

void main() {
  test('diag: el suelo', () {
    final Map<String, (double, String)> peor = {};
    final Map<String, int> veces = {};
    void junta(Peores2D r, String quien) {
      for (final e in r.entries) {
        if (!e.key.startsWith('suelo')) continue;
        final String que = e.key.split('|').first;
        if (e.value.$1 <= _tope(que)) continue;
        veces[e.key] = (veces[e.key] ?? 0) + 1;
        if (!peor.containsKey(e.key) || e.value.$1 > peor[e.key]!.$1) peor[e.key] = (e.value.$1, '$quien ${e.value.$2}');
      }
    }

    for (int semilla = 1; semilla <= 12; semilla++) {
      sembrarAzar(semilla);
      junta(medirElMovimiento2D(25, semilla: semilla), 'mma s$semilla');
      for (final d in Deporte.values) {
        if (disciplina(d).tapiz == null) continue;
        final Peores2D r = {};
        for (int i = 0; i < 3; i++) {
          final c = CombateDeTapiz(disciplina(d), EnElTapiz(1, 'Uno', 78), EnElTapiz(2, 'Dos', 74),
              rng: Random(semilla * 100 + i))
            ..resolver();
          medirElRelato2D(r, d, c.relato, pelea: i);
        }
        junta(r, '${d.name} s$semilla');
      }
    }
    sembrarAzar(null);
    final List<String> claves = peor.keys.toList()
      ..sort((a, b) {
        final int t = a.split('|').first.compareTo(b.split('|').first);
        return t != 0 ? t : peor[b]!.$1.compareTo(peor[a]!.$1);
      });
    for (final k in claves) {
      print('MAL $k x${veces[k]} ${peor[k]!.$1.toStringAsFixed(2)} :: ${peor[k]!.$2}');
    }
    print('TOTAL MAL ${claves.length}');
  }, timeout: const Timeout(Duration(minutes: 30)));
}
