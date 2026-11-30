// Las cuotas de las casas de apuestas antes de cada pelea. Salen de la misma
// curva que el motor (medida: tres puntos de nivel dejan al peor en un 30%,
// seis en un 17%, diez en un 5%), con el público, las dudas y la racha encima,
// y el margen de la casa. Ganar de tapado da fama; perder de gran favorito
// cuesta.
//
// Sin interfaz (test/cuotas_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'world_sim.dart' show nivelDe;

/// Escala de la curva del motor, en puntos de nivel.
const double _escala = 3.6;

/// Margen de la casa.
const double _margen = 0.05;

/// Lo que vale cada cosa, en puntos de nivel equivalentes.
double _nivelDeLaNoche(Fighter f, {required int publico}) =>
    nivelDe(f) - f.dudas / 60 + (f.winStreak >= 3 ? 0.3 : 0) + publico * 0.55;

/// La escala de la curva del motor (para pelea_rapida.dart).
const double kEscalaDelMotor = _escala;

/// La diferencia de nivel de la noche entre [a] y [b], en puntos de nivel.
double diferenciaDeNivel(Fighter a, Fighter b, {int localia = 0}) =>
    _nivelDeLaNoche(a, publico: localia) - _nivelDeLaNoche(b, publico: -localia);

/// Probabilidad de que gane [a], según las casas.
double probabilidadDeGanar(Fighter a, Fighter b, {int localia = 0}) {
  final double d = diferenciaDeNivel(a, b, localia: localia);
  return (1 / (1 + exp(-d / _escala))).clamp(0.02, 0.98);
}

/// Lo que creen las casas: nadie es seguro en una jaula. Aprietan la
/// probabilidad hacia el 50% y no dan a nadie más de un 86%. Aviso del
/// jugador: "no es normal que haya tantas 1,01 aunque sea muy favorito". Con
/// esto, el favorito más claro paga 1,10 (como un -1000 de verdad).
double probabilidadDeLaCasa(double p) => (0.5 + (p - 0.5) * 0.82).clamp(0.07, 0.86);

/// Las cuotas que se ven en las casas: la escalera de siempre (1,10; 1,11;
/// 1,83; 2,10; 2,37...), no cifras con tres decimales.
const List<double> kEscalera = [
  1.02, 1.03, 1.04, 1.05, 1.06, 1.07, 1.08, 1.09, 1.10, 1.11, 1.12, 1.14, 1.16, 1.18, 1.20, 1.22, 1.25, 1.28,
  1.30, 1.33, 1.36, 1.40, 1.44, 1.47, 1.50, 1.53, 1.57, 1.61, 1.66, 1.72, 1.80, 1.83, 1.90, 1.95, 2.00, 2.05,
  2.10, 2.20, 2.25, 2.37, 2.50, 2.62, 2.75, 2.87, 3.00, 3.10, 3.25, 3.40, 3.50, 3.75, 4.00, 4.33, 4.50, 5.00,
  5.50, 6.00, 6.50, 7.00, 7.50, 8.00, 8.50, 9.00, 10.00, 11.00, 12.00, 13.00, 15.00, 17.00, 19.00, 21.00,
  23.00, 26.00, 29.00, 34.00, 41.00, 51.00, 67.00, 81.00, 101.00,
];

/// La cuota de la escalera más cercana por debajo (las casas redondean a su
/// favor).
double redondearCuota(double c) {
  double r = kEscalera.first;
  for (final x in kEscalera) {
    if (x <= c + 1e-9) r = x;
  }
  return r;
}

/// Una cuota con el margen [margen] de la casa sobre la probabilidad [p].
double cuotaConMargen(double p, double margen) => redondearCuota(1 / (max(p, 0.009) * (1 + margen)));

/// Las cuotas decimales de los dos, con el margen de la casa.
(double, double) cuotas(double pA) {
  final double p = probabilidadDeLaCasa(pA);
  return (cuotaConMargen(p, _margen), cuotaConMargen(1 - p, _margen));
}

/// "1,45": como se escriben en España.
String textoCuota(double c) => c.toStringAsFixed(2).replaceAll('.', ',');

/// Gran tapado: pagan dos y media o más.
bool esTapado(double cuota) => cuota >= 2.5;

/// Gran favorito: pagan 1,35 o menos.
bool esGranFavorito(double cuota) => cuota <= 1.35;

/// Cómo lo ven las casas, en palabras.
String comoLoVen(double tuya) {
  if (tuya <= 1.35) return 'Eres gran favorito';
  if (tuya < 1.8) return 'Eres favorito';
  if (tuya <= 2.2) return 'Pelea igualada';
  if (tuya < 2.5) return 'No eres favorito';
  return 'Eres el tapado';
}
