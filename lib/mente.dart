// La cabeza del peleador. La moral ya existía (cómo está hoy); esto es lo que
// queda de lo que ha vivido en la jaula:
//
//  · Las dudas. Después de que te duerman, muchos vuelven distintos: tiran
//    menos, esperan más, no se comprometen con los golpes. Las dudas suben con
//    un KO (más si fue brutal o es el segundo), un poco con cualquier derrota,
//    y bajan con el tiempo, con una victoria y con el psicólogo.
//  · La confianza. Una racha de tres o cinco victorias hace pelear suelto.
//
// En el motor entran como un factor sobre la iniciativa y la forma, el mismo
// sitio donde entra la moral. A los rivales del mundo no se les guarda nada:
// sus dudas se leen de su historial (`dudasPorHistorial`).
import 'fighter.dart';

/// Lo que mueven la cabeza y la racha en el motor: entre 0,88 (dudas al
/// máximo) y 1,03 (cinco victorias seguidas sin dudas).
double factorMental(Fighter f) {
  double x = 1.0 - f.dudas.clamp(0, 100) * 0.0012;
  if (f.winStreak >= 5) {
    x += 0.03;
  } else if (f.winStreak >= 3) {
    x += 0.02;
  }
  return x;
}

/// Las dudas que deja una derrota por [metodo]. [saludCabeza] es lo que le
/// quedaba al terminar; [rachaDerrotas], las que lleva seguidas contando esta.
int dudasPorDerrota(String metodo, {required double saludCabeza, required int rachaDerrotas}) {
  final String m = metodo.toUpperCase();
  int d;
  if (m.contains('LESIÓN')) {
    d = 5;
  } else if (isKoMethod(metodo) && !m.contains('CORTES') && !m.contains('TOALLA')) {
    d = saludCabeza < 12 ? 45 : 32;
  } else if (isKoMethod(metodo)) {
    d = 14;
  } else if (m.contains('SUB')) {
    d = 8;
  } else {
    d = 5;
  }
  if (rachaDerrotas >= 2) d += 8;
  return d;
}

/// Lo que se van las dudas en un avance (dos días). Con psicólogo en tu
/// gimnasio, el doble.
double alivioPorAvance({required bool psicologo}) => psicologo ? 0.8 : 0.4;

/// Lo que queda de las dudas tras ganar.
int dudasTrasGanar(int dudas) => (dudas * 0.4).round();

/// Lo que quita una sesión con el psicólogo.
const int kAlivioDeSesion = 15;

/// Avances que tienen que pasar entre dos sesiones.
const int kAvancesEntreSesiones = 7;

/// Lo que cuesta una sesión, según la liga.
int costeDeSesion(int prestigio) => prestigio < 25 ? 120 : (prestigio < 48 ? 250 : (prestigio < 80 ? 450 : 800));

/// Las dudas de un peleador del mundo, por su historial: le noquearon en su
/// última pelea, y hace poco. [ano] y [mes] son la fecha de hoy.
int dudasPorHistorial(Fighter f, int ano, int mes) {
  if (f.history.isEmpty) return 0;
  final r = f.history.first;
  if (r.result != 'L' || r.ano == 0) return 0;
  final int meses = (ano * 12 + mes) - (r.ano * 12 + r.mes);
  if (meses > 12) return 0;
  final int base = dudasPorDerrota(r.method,
      saludCabeza: 50, rachaDerrotas: f.history.take(2).where((x) => x.result == 'L').length);
  return (base - meses * 3).clamp(0, 100);
}

/// Cómo está de cabeza, en palabras.
String estadoMental(Fighter f) {
  if (f.dudas >= 35) return 'Con dudas';
  if (f.dudas >= 15) return 'Tocado';
  if (f.winStreak >= 3) return 'Confiado';
  return 'Tranquilo';
}

/// La explicación, para la ficha.
String explicacionMental(Fighter f) {
  if (f.dudas >= 35) {
    return 'Desde la última derrota tira menos y espera más. Una victoria o el psicólogo lo arreglan antes '
        'que el tiempo.';
  }
  if (f.dudas >= 15) return 'Le queda algo de la última derrota. Se le irá con los días o con una victoria.';
  if (f.winStreak >= 3) return 'Lleva ${f.winStreak} victorias seguidas y pelea suelto.';
  return 'Sin nada en la cabeza que le frene.';
}
