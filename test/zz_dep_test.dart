import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart';

void main() {
  test('diag: depurar', () {
    medirElMovimiento2D(30, deporte: Deporte.boxeo);
  }, timeout: const Timeout(Duration(minutes: 30)));
}
