// Los movimientos, medidos: se montan muchos combates como los monta la
// pantalla y nada puede hundirse en la lona, salirse, plegarse ni saltar.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/tatami.dart';

double _tope(String que) => switch (que) {
      'arbitro cabeza' => 6,
      'arbitro cadera' => 3,
      'luchador cadera' => 9,
      'luchador cabeza' => 14,
      'fuera' => 0.05,
      'no toca' => 0.05,
      // En la lona: ningún cuerpo salta ni resbala más deprisa de lo que se
      // mueve una persona. Las vueltas se apuntan (cada una vale 1).
      'suelo salto' => 9,
      'suelo desliza' => 2.5,
      'suelo espejo' => 1,
      _ => 0,
    };

List<String> _mal(Peores2D r) => [
      for (final e in r.entries)
        if (e.value.$1 > _tope(e.key.split('|').first)) '${e.key} ${e.value.$1.toStringAsFixed(2)} | ${e.value.$2}'
    ];

void main() {
  test('en la jaula nadie salta, se hunde ni se pliega', () {
    final Peores2D r = medirElMovimiento2D(150);
    expect(_mal(r), isEmpty);
  });

  test('en el ring, tampoco', () {
    for (final d in const [Deporte.boxeo, Deporte.muayThai, Deporte.kickboxing]) {
      expect(_mal(medirElMovimiento2D(30, deporte: d)), isEmpty, reason: d.name);
    }
  });

  test('en el tapiz, tampoco', () {
    final Peores2D r = {};
    for (final d in Deporte.values) {
      if (disciplina(d).tapiz == null) continue;
      for (int i = 0; i < 8; i++) {
        final c = CombateDeTapiz(disciplina(d), EnElTapiz(1, 'Uno', 78), EnElTapiz(2, 'Dos', 74), rng: Random(i))
          ..resolver();
        medirElRelato2D(r, d, c.relato, pelea: i);
      }
    }
    expect(_mal(r), isEmpty);
  });
}
