// De dónde sale el azar del juego.
//
// Jugando, `nuevoAzar()` es un `Random()` normal. En las pruebas y en las
// simulaciones, `sembrarAzar(7)` hace que todo lo que se cree después salga
// igual cada vez: sin eso, una partida de veinte años no se podía repetir y
// unos cuantos tests fallaban por mala suerte.
//
// En el código del juego, nunca `Random()` a secas ni `shuffle()` sin azar
// (test/azar_test.dart lo vigila).
import 'dart:math';

Random? _semillero;

/// Un generador nuevo.
Random nuevoAzar() {
  final Random? s = _semillero;
  return s == null ? Random() : Random(s.nextInt(1 << 32));
}

/// Si el azar está sembrado: nada puede depender entonces de la hora.
bool get azarSembrado => _semillero != null;

/// Con un número, todo el azar que se pida desde ahora es siempre el mismo.
/// Con null, vuelve a ser azar de verdad. Solo para pruebas y simulaciones, y
/// antes de crear el `Manager`.
void sembrarAzar(int? semilla) => _semillero = semilla == null ? null : Random(semilla);
