// En partidas largas se agotaban los cruces de nombre y apellido de una región
// y salían campeones llamados «Novato 180» (22-12-2026).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/nacionalidad.dart';
import 'package:mma_manager/name_pools.dart';
import 'package:mma_manager/world_sim.dart';

void main() {
  test('doce mil nombres de una misma liga, sin repetir y con nombre de persona', () {
    for (final liga in ['WOW', 'RIZ']) {
      final rng = Random(4);
      final usados = <String>{};
      for (int i = 0; i < 12000; i++) {
        final n = generarNombre(liga, rng, usados);
        expect(n, isNot(startsWith('Novato')), reason: '$liga, el $i');
      }
      expect(usados, hasLength(12000));
    }
  });

  test('un apellido compuesto delata la misma cultura que uno suelto', () {
    for (final c in ['sl', 'jp', 'fr']) {
      final a = kExtraLastNames[c];
      if (a == null) continue;
      final suelto = culturaDelApellido('Nombre ${a.last}');
      expect(culturaDelApellido('Nombre ${a.first}-${a.last}'), suelto, reason: c);
    }
  });
}
