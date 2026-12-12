// Quién es el favorito antes de cada pelea. Sale de la misma curva que el motor
// (medida: tres puntos de nivel dejan al peor en un 30%, seis en un 17%, diez
// en un 5%), con el público, las dudas y la racha encima. Ganar de tapado da
// fama; perder de gran favorito cuesta.
//
// Sin interfaz (test/tanda3_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'world_sim.dart' show nivelDe;

/// Escala de la curva del motor, en puntos de nivel.
const double _escala = 3.6;

/// Lo que vale cada cosa, en puntos de nivel equivalentes.
double _nivelDeLaNoche(Fighter f, {required int publico}) =>
    nivelDe(f) - f.dudas / 60 + (f.winStreak >= 3 ? 0.3 : 0) + publico * 0.55;

/// La escala de la curva del motor (para pelea_rapida.dart).
const double kEscalaDelMotor = _escala;

/// La diferencia de nivel de la noche entre [a] y [b], en puntos de nivel.
double diferenciaDeNivel(Fighter a, Fighter b, {int localia = 0}) =>
    _nivelDeLaNoche(a, publico: localia) - _nivelDeLaNoche(b, publico: -localia);

/// Probabilidad de que gane [a].
double probabilidadDeGanar(Fighter a, Fighter b, {int localia = 0}) {
  final double d = diferenciaDeNivel(a, b, localia: localia);
  return (1 / (1 + exp(-d / _escala))).clamp(0.02, 0.98);
}

/// Gran tapado: casi nadie cuenta con él.
bool esTapado(double p) => p <= 0.355;

/// Gran favorito: lo raro sería que perdiera.
bool esGranFavorito(double p) => p >= 0.744;

/// Cómo te ven antes de la pelea, si ganas con probabilidad [p].
String comoTeVen(double p) {
  if (p >= 0.88) return 'Eres muy favorito';
  if (esGranFavorito(p)) return 'Eres gran favorito';
  if (p > 0.56) return 'Eres favorito';
  if (p >= 0.44) return 'Pelea igualada';
  if (!esTapado(p)) return 'No eres favorito';
  if (p > 0.12) return 'Eres el tapado';
  return 'Casi nadie cuenta contigo';
}

/// Lo mismo, de cualquiera.
String comoLeVen(double p) {
  if (p >= 0.88) return 'muy favorito';
  if (esGranFavorito(p)) return 'gran favorito';
  if (p > 0.56) return 'favorito';
  if (p >= 0.44) return 'igualado';
  if (!esTapado(p)) return 'no es favorito';
  return 'el tapado';
}
