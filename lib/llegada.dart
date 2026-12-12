// La puesta a punto: cómo llegas a la noche de la pelea. El cansancio del
// campamento no se queda en el gimnasio: quien entrena hasta el último día
// sale a la jaula con las piernas pesadas, y quien afloja la última semana
// llega fresco. Es la decisión de siempre de los campamentos de verdad:
// apretar o descansar antes de la pelea.
//
// Se mide con la fatiga del día de la pelea y entra en el motor como la forma
// de esa noche (el mismo `castigoFormaA` del poco aviso y del plan).
//
// Sin interfaz (test/tanda5_test.dart).

enum Llegada { fresco, aPunto, cargado, pasado }

/// Cómo llegas con [fatiga] (0 a 100).
Llegada llegadaPorFatiga(double fatiga) {
  if (fatiga < 15) return Llegada.fresco;
  if (fatiga < 35) return Llegada.aPunto;
  if (fatiga < 55) return Llegada.cargado;
  return Llegada.pasado;
}

String nombreDeLlegada(Llegada l) => switch (l) {
      Llegada.fresco => 'Fresco',
      Llegada.aPunto => 'A punto',
      Llegada.cargado => 'Cargado',
      Llegada.pasado => 'Pasado de vueltas',
    };

String consejoDeLlegada(Llegada l) => switch (l) {
      Llegada.fresco => 'Has aflojado a tiempo: sales a la jaula entero.',
      Llegada.aPunto => 'Un poco de carga, nada que se note en la jaula.',
      Llegada.cargado => 'Llegas con las piernas pesadas. Descansa los últimos días.',
      Llegada.pasado => 'Te has pasado entrenando: se va a notar. Descansa ya.',
    };

/// Lo que pierde de forma esa noche, en tanto por uno: negativo es premio.
/// Con [preparacionFisica] (método del entrenador) el castigo es la mitad.
double castigoDeLlegada(Llegada l, {bool preparacionFisica = false}) {
  final double c = switch (l) {
    Llegada.fresco => -0.01,
    Llegada.aPunto => 0.0,
    Llegada.cargado => 0.025,
    Llegada.pasado => 0.06,
  };
  return c > 0 && preparacionFisica ? c / 2 : c;
}
