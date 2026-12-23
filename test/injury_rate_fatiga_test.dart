// Parte de test/injury_rate_test.dart, aparte para que corran a la vez.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';

import 'apoyo/lesiones.dart';

void main() {
  // Sin mundo: lo que te lesionas entrenando no depende de los demás.
  final db = <Fighter>[];

  test('apretar reventado se paga muy por encima de entrenar fresco', () {
    // Medido: 1,5 frente a 2,8 al año. Con 30 años de muestra el ruido se
    // comía el margen y el test salía intermitente.
    final prudente = lesionesPorAno(65, 30, db, anos: 120);
    final temerario = lesionesPorAno(65, 90, db, anos: 120);
    expect(temerario, greaterThan(prudente * 1.4),
        reason: 'la fatiga tiene que ser LA causa: prudente $prudente, '
            'temerario $temerario');
  });
}
