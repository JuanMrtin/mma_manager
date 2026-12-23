// Aviso del jugador: "hay demasiadas lesiones, y descansando te puedes
// lesionar". Tenía razón en las dos cosas. Medido antes de tocar nada, con una
// rutina sensata (entrenar y descansar al llegar al 45% de fatiga):
//
//   9-12 lesiones al año · 32-43 días de baja · 1,7 crónicas nuevas al año
//
// La cifra razonable en un deporte de contacto es una o dos al año, casi todas
// molestias de un par de días.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/random_events.dart';

import 'apoyo/lesiones.dart';

void main() {
  // Sin mundo: lo que te lesionas entrenando no depende de los demás, y moverlo
  // 700 años era casi media batería (16 minutos).
  final db = <Fighter>[];

  test('una rutina sensata son 1-2 lesiones al año, no una al mes', () {
    final tasa = lesionesPorAno(65, 45, db);
    expect(tasa, lessThan(3.5),
        reason: 'eran 9,5 al año: tasa medida $tasa');
    expect(tasa, greaterThan(0.2),
        reason: 'sin lesiones no hay riesgo que gestionar: tasa $tasa');
  });

  test('ningún evento de un avance de descanso puede lesionar', () {
    // Se recorre el catálogo entero por las dos opciones, con varias semillas:
    // si alguien añade un evento físico y olvida marcarlo, esto cae.
    final m = profesional(65, generateDatabase())..descansando = true;
    m.scheduledFight = ScheduledFight(peleador(70), 4, 6, 2030, 1000);

    for (int s = 0; s < 400; s++) {
      final ev = buildRandomEvent(m, Random(s));
      for (final opcion in [ev.onOptionA, ev.onOptionB]) {
        m.injuredWeeks = 0;
        m.descansando = false;
        opcion(m);
        m.descansando = true;
        expect(m.injuredWeeks, 0,
            reason: '"${ev.title}" puede lesionar y ha salido descansando');
      }
    }
  });
}
