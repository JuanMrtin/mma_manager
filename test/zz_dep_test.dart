// ignore_for_file: avoid_print
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/tatami.dart';

void main() {
  test('diag: depurar', () {
    for (final String busca in ['volteo|volteoPuente', 'entre|', 'intentoDeSumision|brazoYCabeza', 'intentoDeSumision|llaveDeRodilla',
        'raspado|mariposa', 'pase|metelosGanchos', 'intentoDeSumision|', 'derribo|seoiDeRodillas']) {
      depurarSuelo = busca == 'entre|' ? 'separacion|ruedanJuntos' : busca;
      depurados = 0;
      for (int semilla = 1; semilla <= 12 && depurados < 2; semilla++) {
        sembrarAzar(semilla);
        for (final d in Deporte.values) {
          if (disciplina(d).tapiz == null) continue;
          final Peores2D r = {};
          for (int i = 0; i < 3 && depurados < 2; i++) {
            final c = CombateDeTapiz(disciplina(d), EnElTapiz(1, 'Uno', 78), EnElTapiz(2, 'Dos', 74),
                rng: Random(semilla * 100 + i))
              ..resolver();
            medirElRelato2D(r, d, c.relato, pelea: i);
          }
        }
        if (busca == 'intentoDeSumision|' && depurados < 2) medirElMovimiento2D(25, semilla: semilla);
      }
    }
    sembrarAzar(null);
  }, timeout: const Timeout(Duration(minutes: 30)));
}
