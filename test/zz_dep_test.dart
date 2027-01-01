import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';

void main() {
  test('diag: depurar', () {
    medirElMovimiento2D(150);
  }, timeout: const Timeout(Duration(minutes: 30)));
}
