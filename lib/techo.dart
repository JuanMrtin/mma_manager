// El techo de los demás no se ve: se estima. Lo que se sabe de una promesa es
// un rango (techo 78-92) que se estrecha a medida que la conoces: viéndola en
// un viaje de ojeo, teniéndola en tu establo o entrenándola. Con el tiempo
// ves el número de verdad.
//
// El rango siempre contiene el techo real, pero no está centrado en él: cada
// peleador tiene su sesgo (sale de su nombre, siempre el mismo), así que el
// punto medio no lo delata. Quien tiene buen ojo (visión de pelea, el método
// de ojeador) parte sabiendo más.
//
// Es lo que hace que elegir pupilo sea una apuesta y no leer un número.
//
// Sin interfaz (test/techo_test.dart).
import 'fighter.dart';

/// Lo que se sabe del techo: entre [min] y [max].
class TechoEstimado {
  final int min;
  final int max;

  const TechoEstimado(this.min, this.max);

  /// Ya no hay duda: el número es el que es.
  bool get exacto => max - min <= 1;

  /// "86" si se sabe; "78-92" si no.
  String get texto => exacto ? '$max' : '$min-$max';
}

/// Lo ancho que es el rango sin saber nada: 26 puntos.
const int kAnchoSinConocer = 26;

/// El techo de [f] según lo que se le conoce, de 0 (nada) a 100 (todo).
TechoEstimado estimarTecho(Fighter f, int conocimiento) {
  final int k = conocimiento.clamp(0, 100);
  final int ancho = ((100 - k) * kAnchoSinConocer / 100).round();
  // Quien ya ha pasado de su techo (un suceso, una mejora) tiene el techo en
  // lo que es: con el de antes, el rango se cruzaba y la ficha reventaba.
  final int real = f.potentialCap < f.mediaGeneral ? f.mediaGeneral.clamp(0, 99) : f.potentialCap;
  if (ancho <= 1) return TechoEstimado(real, real);
  // El sesgo de cada uno: qué parte del rango queda por debajo de su techo.
  final int h = f.name.codeUnits.fold(17, (a, c) => (a * 37 + c) & 0x7fffffff);
  final double sesgo = (h % 1000) / 1000;
  int bajo = real - (ancho * sesgo).round();
  int alto = bajo + ancho;
  // Nadie tiene el techo por debajo de lo que ya es, ni por encima de 99.
  if (bajo < f.mediaGeneral) {
    alto += f.mediaGeneral - bajo;
    bajo = f.mediaGeneral;
  }
  if (alto > 99) {
    bajo -= alto - 99;
    alto = 99;
  }
  return TechoEstimado(bajo.clamp(f.mediaGeneral, real), alto.clamp(real, 99));
}

/// Lo que se sabe de entrada de cualquiera por tener buen ojo: [vista] es
/// la visión de pelea de quien mira; [ojeador], el método del entrenador.
int conocimientoDeBase({required int vista, bool ojeador = false}) =>
    (10 + (vista - 60) ~/ 2 + (ojeador ? 20 : 0)).clamp(0, 60);

/// Lo que se aprende de un peleador con cada cosa.
const int kConocerPorOjeo = 40;
const int kConocerPorMesEnElEstablo = 5;
const int kConocerPorMesDePupilo = 10;
const int kConocerPorMesDeAhijado = 8;
