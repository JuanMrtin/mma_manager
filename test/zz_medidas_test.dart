import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';

void main() {
  test('medidas del movimiento', () {
    final r = medirElMovimiento2D(150);
    final claves = r.keys.toList()..sort();
    for (final k in claves) {
      // ignore: avoid_print
      print('MEDIDA $k ${r[k]!.$1.toStringAsFixed(3)} | ${r[k]!.$2}');
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
