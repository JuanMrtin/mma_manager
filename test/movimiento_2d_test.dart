import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';

// Los movimientos, medidos: se montan muchas peleas como las monta la pantalla
// y nada puede hundirse en la lona, salirse, plegarse ni saltar de sitio.
void main() {
  test('nadie salta, se hunde ni se pliega', () {
    final Map<String, (double, String)> r = medirElMovimiento2D(150);
    final List<String> mal = [];
    r.forEach((clave, v) {
      final String que = clave.split('|').first;
      final double tope = switch (que) {
        'arbitro cabeza' => 6,
        'arbitro cadera' => 3,
        'luchador cadera' => 9,
        'luchador cabeza' => 14,
        'fuera' => 0.05,
        _ => 0,
      };
      if (v.$1 > tope) mal.add('$clave ${v.$1.toStringAsFixed(2)} | ${v.$2}');
    });
    expect(mal, isEmpty);
  });
}
