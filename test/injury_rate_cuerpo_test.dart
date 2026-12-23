// Parte de test/injury_rate_test.dart, aparte para que corran a la vez.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';

import 'apoyo/lesiones.dart';

void main() {
  // Sin mundo: lo que te lesionas entrenando no depende de los demás.
  final db = <Fighter>[];

  test('la resistencia del cuerpo se nota', () {
    // Con 30 años de muestra el ruido salía por encima de la diferencia.
    final fragil = lesionesPorAno(45, 45, db, anos: 120);
    final hierro = lesionesPorAno(85, 45, db, anos: 120);
    expect(hierro, lessThan(fragil),
        reason: 'frágil $fragil vs hierro $hierro');
  });

  test('la mayoría de bajas son molestias de días, no semanas', () {
    // Se lee la baja del mensaje y no de `injuredWeeks`: el avance de la propia
    // sesión ya descuenta uno, y las molestias de un día quedarían sin contar.
    final dias = RegExp(r'(\d+) días');
    int cortas = 0, total = 0;
    for (int c = 0; c < 60; c++) {
      final m = profesional(50, db);
      for (int i = 0; i < 180; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        if (m.injuredWeeks > 0) {
          m.descansarLesionado();
          continue;
        }
        m.fatigue = 40;
        final texto = m.trainSubSkills(['jab']);
        if (texto.startsWith('LESIÓN')) {
          total++;
          if (int.parse(dias.firstMatch(texto)!.group(1)!) <= 4) cortas++;
        }
      }
    }
    expect(total, greaterThan(20), reason: 'muestra insuficiente: $total');
    expect(cortas / total, greaterThan(0.5),
        reason: '$cortas molestias cortas de $total lesiones');
  });
}
