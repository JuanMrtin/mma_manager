// Las peleas del mundo que no se pelean minuto a minuto: quién gana, cómo y
// en qué asalto. Aviso del jugador: "mejora la simulación de peleas de NPC,
// que sean realistas y dependan del estilo, las stats, la racha y demás".
//
// Antes había cinco maneras de decidirlas (sumas con azar, un 55% fijo, una
// recta por nivel) y el método salía al azar (32% KO, 20% sumisión) sin mirar
// a nadie. Ahora todas pasan por aquí:
// - Quién gana: la curva del motor (nivel, dudas, racha, público; favoritos.dart)
//   más lo que el nivel no cuenta: el choque de estilos (un luchador contra
//   quien no defiende derribos), el cardio a cinco asaltos, la edad a partir
//   de los 34, las derrotas seguidas, la mandíbula castigada por KOs recientes
//   y el óxido de más de un año parado.
// - Cómo: el estilo del ganador (sus KO y sus sumisiones, su pegada y su
//   suelo) contra la mandíbula y la defensa del que pierde; con mucha
//   diferencia se acaba antes, y a cinco asaltos hay más tiempo.
// - Cuándo: la mayoría de las finalizaciones, en el primer asalto; los
//   pegadores, aún más pronto.
// Medido contra las medias de la UFC: un tercio por KO, uno de cada cinco por
// sumisión y la mitad a los puntos (test/pelea_rapida_test.dart).
import 'dart:math';

import 'favoritos.dart';
import 'fighter.dart';
import 'world_sim.dart' show nivelDe;
import 'realismo.dart';

/// Derrotas seguidas al empezar su historial.
int derrotasSeguidas(Fighter f) {
  int n = 0;
  for (final r in f.history) {
    if (r.result != 'L') break;
    n++;
  }
  return n;
}

/// KOs recibidos en sus cuatro últimas peleas: la mandíbula se resiente.
int kosRecibidosRecientes(Fighter f) =>
    f.history.take(4).where((r) => r.result == 'L' && r.method.toUpperCase().contains('KO')).length;

/// Meses desde su última pelea (0 si no se sabe).
int mesesParado(Fighter f, int ano, int mes) {
  if (ano == 0 || f.history.isEmpty || f.history.first.ano == 0) return 0;
  final r = f.history.first;
  return max(0, (ano * 12 + mes) - (r.ano * 12 + r.mes));
}

/// Lo que el nivel no cuenta, en puntos de nivel a favor de [a].
double ventajaFueraDelNivel(Fighter a, Fighter b, {int asaltos = 3, int ano = 0, int mes = 0}) {
  double d = 0;
  // El choque de estilos: derribar a quien no sabe defenderlo.
  d += ((a.grappling - b.takedownDefense) - (b.grappling - a.takedownDefense)) / 25 * 0.45;
  // A cinco asaltos el cardio pesa mucho más.
  d += (a.cardio - b.cardio) / 20 * (asaltos >= 5 ? 0.7 : 0.2);
  // La edad, a partir de los 34.
  double edad(Fighter f) => max(0, f.age - 34) * 0.3;
  d += edad(b) - edad(a);
  // Las rachas malas pesan en la cabeza.
  d += (min(derrotasSeguidas(b), 3) - min(derrotasSeguidas(a), 3)) * 0.3;
  // La mandíbula castigada.
  d += (kosRecibidosRecientes(b) - kosRecibidosRecientes(a)) * 0.35;
  // El óxido: más de catorce meses sin pelear.
  double oxido(Fighter f) => mesesParado(f, ano, mes) > 14 ? 0.5 : 0;
  d += oxido(b) - oxido(a);
  // La envergadura y la guardia (lib/realismo.dart).
  d += alcanceYGuardiaEnElMundo(a, b);
  return d;
}

/// Probabilidad de que gane [a] en una pelea rápida.
double probabilidadRapida(Fighter a, Fighter b,
    {int asaltos = 3, int localia = 0, int ano = 0, int mes = 0, double extraA = 0}) {
  final double d = diferenciaDeNivel(a, b, localia: localia) +
      ventajaFueraDelNivel(a, b, asaltos: asaltos, ano: ano, mes: mes) +
      extraA;
  return (1 / (1 + exp(-d / kEscalaDelMotor))).clamp(0.03, 0.97);
}

/// Cómo y en qué asalto gana [g] a [p]: 'KO', 'SUB' o 'DEC'.
(String, int) metodoYAsalto(Fighter g, Fighter p, Random r, {int asaltos = 3}) {
  final (ko0, sub0, dec0) = estiloDeVictoria(g);
  // Lo que deja hacer el que pierde.
  double ko = ko0 * (1.15 - p.chin / 300) * (1 + 0.15 * kosRecibidosRecientes(p));
  // (Calibrado: sin estos dos factores salían un 24% de sumisiones y un 42%
  // de decisiones; en la UFC, un 19% y un 48%.)
  double sub = sub0 * (1.12 - p.takedownDefense / 400 - p.grappling / 600) * 0.78;
  double dec = dec0 * (0.75 + p.cardio / 400) * 1.12;
  // Con mucha diferencia se acaba antes; a cinco asaltos hay más tiempo.
  final double gap = (nivelDe(g) - nivelDe(p)).clamp(-6, 10);
  final double empuje = (exp(gap * 0.05) * (asaltos >= 5 ? 1.12 : 1)).clamp(0.75, 1.6);
  ko *= empuje;
  sub *= empuje;
  final double t = ko + sub + dec, x = r.nextDouble() * t;
  final String metodo = x < ko ? 'KO' : (x < ko + sub ? 'SUB' : 'DEC');
  if (metodo == 'DEC') return (metodo, asaltos);
  // Cuándo: casi la mitad en el primero; los pegadores, aún antes.
  final List<double> w = [...(asaltos >= 5 ? const [0.36, 0.25, 0.17, 0.12, 0.10] : const [0.47, 0.31, 0.22])];
  if (metodo == 'KO' && g.power >= 80) w[0] *= 1.25;
  if (metodo == 'SUB') w[0] *= 0.85;
  final double s = w.fold(0, (a, b) => a + b);
  double y = r.nextDouble() * s;
  for (int i = 0; i < w.length; i++) {
    y -= w[i];
    if (y <= 0) return (metodo, i + 1);
  }
  return (metodo, w.length);
}

/// Una pelea rápida entera.
class PeleaRapida {
  final bool ganaA;
  final String metodo;
  final int asalto;
  const PeleaRapida(this.ganaA, this.metodo, this.asalto);
}

PeleaRapida pelearRapido(Fighter a, Fighter b, Random r,
    {int asaltos = 3, int localia = 0, int ano = 0, int mes = 0, double extraA = 0}) {
  final bool ganaA =
      r.nextDouble() < probabilidadRapida(a, b, asaltos: asaltos, localia: localia, ano: ano, mes: mes, extraA: extraA);
  final (String metodo, int asalto) = metodoYAsalto(ganaA ? a : b, ganaA ? b : a, r, asaltos: asaltos);
  return PeleaRapida(ganaA, metodo, asalto);
}

/// Cómo pierde alguien cuando no se sabe contra quién (el relleno del año del
/// mundo): por su mandíbula y su defensa.
(String, int) metodoDeDerrota(Fighter f, Random r, {int asaltos = 3}) {
  final double ko = 0.32 * (1.15 - f.chin / 300) * (1 + 0.15 * kosRecibidosRecientes(f));
  final double sub = 0.19 * (1.12 - f.takedownDefense / 400 - f.grappling / 600);
  final double dec = 0.49;
  final double x = r.nextDouble() * (ko + sub + dec);
  final String metodo = x < ko ? 'KO' : (x < ko + sub ? 'SUB' : 'DEC');
  if (metodo == 'DEC') return (metodo, asaltos);
  final double y = r.nextDouble();
  return (metodo, y < 0.47 ? 1 : (y < 0.78 ? 2 : 3));
}

/// Cómo suele ganar un peleador: su parte de KO, de sumisión y de decisión.
/// Parte de la media del deporte (la mitad de las victorias antes del límite)
/// y se mueve con lo que ha hecho: con pocas peleas pesa más la media, y su
/// estilo (pegada o suelo) decide cómo acaba.
(double, double, double) estiloDeVictoria(Fighter f) {
  final double pegada = (f.power + f.striking) / 200;
  final double suelo = (f.submissions + f.grappling) / 200;
  final double finaliza = ((f.kos + f.subs + 0.5 * 6) / (f.wins + 6)).clamp(0.2, 0.8);
  final double ko = f.kos + 1.5 * pegada, sub = f.subs + 1.5 * suelo;
  final double k = ko / (ko + sub);
  return (finaliza * k, finaliza * (1 - k), 1 - finaliza);
}
