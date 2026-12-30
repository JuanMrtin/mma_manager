// El cruce al boxeo. En la cima del MMA llega la llamada que cambia una
// cuenta corriente: una noche de boxeo contra un campeón, por más dinero que
// toda una carrera en la jaula. Es otro deporte: sin patadas, sin lucha, a
// doce asaltos de tres minutos y con guantes pequeños. El golpeo de MMA vale
// menos de lo que parece, y el cardio de cinco asaltos no llega a los doce.
// Lo normal es perder; ganar es historia.
//
// La pelea se juega en la pantalla de combate, con el motor de la jaula en modo
// boxeo (`FightEngine.boxeo`): doce asaltos de tres minutos, solo puños y la
// cuenta tras cada caída. Aquí quedan los boxeadores, lo que vale de boxeo el
// golpeo de MMA y la cuenta rápida [simularBoxeo] (test/boxeo_test.dart). No
// toca el récord de MMA: hay un récord de boxeo. Desde la UFA, la llamada viene
// de su propia marca de boxeo (`Manager.kBoxeoDeLaUfa`).
import 'dart:math';

import 'fighter.dart';

/// Un boxeador del mundo del boxeo. Inventados: ningún nombre es real.
class Boxeador {
  final String nombre;
  final String apodo;

  /// Nivel de boxeo, 0-100.
  final int nivel;

  /// Pegada y aguante, 0-100.
  final int pegada;
  final int mandibula;

  final int victorias, derrotas, kos;

  const Boxeador(this.nombre, this.apodo, this.nivel, this.pegada, this.mandibula, this.victorias, this.derrotas,
      this.kos);

  String get record => '$victorias-$derrotas, $kos KO';
}

const List<Boxeador> kBoxeadores = [
  Boxeador('Royce Abernathy', 'Silk', 92, 78, 84, 41, 0, 24),
  Boxeador('Dion Castellanos', 'El Martillo', 86, 90, 80, 33, 2, 29),
  Boxeador('Malik Okonkwo', 'The Surgeon', 89, 74, 88, 37, 1, 18),
  Boxeador('Tavio Brennan', 'Irish Thunder', 82, 85, 76, 29, 3, 22),
  Boxeador('Emre Vasquez', 'Sultan', 84, 80, 82, 30, 2, 19),
  Boxeador('Kenji Arakawa', 'Shinigami', 87, 83, 79, 26, 0, 21),
];

/// Lo que vale de boxeo un peleador de MMA: el golpeo cuenta, pero mucho menos
/// de lo que marca; la pegada y la cabeza ayudan; el cardio, para doce asaltos.
double nivelDeBoxeo(Fighter f) =>
    f.striking * 0.55 + f.power * 0.12 + f.fightIq * 0.15 + f.cardio * 0.10 + f.chin * 0.08 - 4;

class ResultadoBoxeo {
  final bool gano;
  final bool empate;

  /// "KO", "TKO", "Decisión unánime", "Decisión dividida" o "Empate".
  final String metodo;
  final int asalto;

  /// Lo que pasó en cada asalto, contado en una línea.
  final List<String> asaltos;

  /// Las tres tarjetas: (tú, él).
  final List<(int, int)> tarjetas;

  /// Caídas de cada uno.
  final int caidasTuyas, caidasSuyas;

  /// Lo que te ha quedado de cabeza (0-100), para la comisión.
  final double cabeza;

  const ResultadoBoxeo({
    required this.gano,
    required this.empate,
    required this.metodo,
    required this.asalto,
    required this.asaltos,
    required this.tarjetas,
    required this.caidasTuyas,
    required this.caidasSuyas,
    required this.cabeza,
  });

  bool get antesDelLimite => metodo == 'KO' || metodo == 'TKO' || metodo == 'Sumisión';
}

const List<String> _ganadosPronto = [
  'la pegada de MMA le sorprende. Te llevas el asalto.',
  'le cazas a la contra y se lo piensa. Asalto tuyo.',
  'presión y manos pesadas: asalto tuyo.',
];
const List<String> _ganados = [
  'buen asalto tuyo.',
  'le ganas el centro del ring. Asalto tuyo.',
  'tu derecha encuentra el camino. Asalto tuyo.',
  '{el} se queda sin respuestas en ese asalto. Tuyo.',
];
const List<String> _perdidos = [
  '{el} te lee: jab, paso atrás, jab. Asalto suyo.',
  '{el} trabaja detrás del jab y te gana la distancia.',
  'buscas el golpe grande y {el} te hace fallar. Asalto suyo.',
  '{el} te mete el uno-dos cada vez que entras.',
  'boxeo de manual de {el}: no te deja entrar.',
];
const List<String> _perdidosTarde = [
  'te falta el aire y {el} lo sabe. Te castiga al cuerpo.',
  'las piernas ya no van. {el} te encuentra contra las cuerdas.',
  'los brazos pesan. {el} gana el asalto sin despeinarse.',
  'aguantas, pero el asalto es de {el}.',
];

/// La pelea entera, a [rounds] asaltos.
ResultadoBoxeo simularBoxeo(Fighter yo, Boxeador el, Random rng, {int rounds = 12}) {
  final double miNivel = nivelDeBoxeo(yo);
  double cabeza = 100, suCabeza = 100;
  final List<String> asaltos = [];
  final List<(int, int)> tarjetas = [(0, 0), (0, 0), (0, 0)];
  int caidasMias = 0, caidasSuyas = 0;
  // Las caídas de un mismo asalto, para el 10-8.
  for (int r = 1; r <= rounds; r++) {
    // Con los asaltos, al de MMA le falta el aire: su cardio está hecho para 25 minutos.
    final double gas = r <= 5 ? 1.0 : (1.0 - (r - 5) * (0.035 - yo.cardio / 5000)).clamp(0.6, 1.0);
    final double diff = miNivel * gas - el.nivel;
    final double pGano = (1 / (1 + exp(-diff / 9))).clamp(0.03, 0.97);
    final bool loGano = rng.nextDouble() < pGano;
    // El daño: el que gana el asalto pega más.
    // Cansado se encaja peor: los KO del de MMA llegan en los asaltos finales.
    final double danoAMi =
        (loGano ? 3.5 : 9) * (el.pegada / 80) * (1.5 - yo.chin / 100) * (2 - gas) + rng.nextDouble() * 3;
    final double danoAEl = (loGano ? 7 : 3) * (yo.power / 85) * (1.5 - el.mandibula / 100) + rng.nextDouble() * 3;
    cabeza -= danoAMi;
    suCabeza -= danoAEl;
    String linea;
    int caenYo = 0, caeEl = 0;
    if (rng.nextDouble() < danoAMi / 160) {
      caenYo = 1;
      cabeza -= 8;
      caidasMias++;
    }
    if (rng.nextDouble() < danoAEl / 170) {
      caeEl = 1;
      suCabeza -= 8;
      caidasSuyas++;
    }
    // ¿Se acaba? Por KO si no queda cabeza; por TKO si el árbitro ve demasiado.
    if (cabeza <= 0 || (caenYo == 1 && cabeza < 25 && rng.nextBool())) {
      asaltos.add('Asalto $r: ${el.nombre} te encuentra con la derecha y no te levantas.');
      return ResultadoBoxeo(
          gano: false, empate: false, metodo: cabeza <= 0 ? 'KO' : 'TKO', asalto: r, asaltos: asaltos,
          tarjetas: tarjetas, caidasTuyas: caidasMias, caidasSuyas: caidasSuyas, cabeza: max(0, cabeza));
    }
    if (suCabeza <= 0 || (caeEl == 1 && suCabeza < 25 && rng.nextBool())) {
      asaltos.add('Asalto $r: ¡lo tumbas! ${el.nombre} no llega a la cuenta. Historia.');
      return ResultadoBoxeo(
          gano: true, empate: false, metodo: suCabeza <= 0 ? 'KO' : 'TKO', asalto: r, asaltos: asaltos,
          tarjetas: tarjetas, caidasTuyas: caidasMias, caidasSuyas: caidasSuyas, cabeza: max(0, cabeza));
    }
    if (caenYo == 1) {
      linea = 'Asalto $r: te tumba con un gancho. Te levantas a la de ocho.';
    } else if (caeEl == 1) {
      linea = 'Asalto $r: ¡lo mandas a la lona! ${el.nombre} se levanta tocado.';
    } else {
      final List<String> frases = loGano
          ? (r <= 3 ? _ganadosPronto : _ganados)
          : (r >= 8 ? _perdidosTarde : _perdidos);
      linea = 'Asalto $r: ${frases[rng.nextInt(frases.length)].replaceAll('{el}', el.nombre)}';
    }
    asaltos.add(linea);
    // Las tarjetas: 10-9 al que gana el asalto, 10-8 con caída; algún juez lo ve al revés.
    for (int j = 0; j < 3; j++) {
      final bool juezLoDaATi = rng.nextDouble() < (loGano ? 0.88 : 0.08);
      int a = juezLoDaATi ? 10 : 9, b = juezLoDaATi ? 9 : 10;
      a -= caenYo;
      b -= caeEl;
      tarjetas[j] = (tarjetas[j].$1 + a, tarjetas[j].$2 + b);
    }
  }
  final int mias = tarjetas.where((t) => t.$1 > t.$2).length;
  final int suyas = tarjetas.where((t) => t.$2 > t.$1).length;
  final bool empate = mias == suyas;
  final bool gano = mias > suyas;
  final String metodo = empate
      ? 'Empate'
      : ((gano ? mias : suyas) == 3 ? 'Decisión unánime' : 'Decisión dividida');
  return ResultadoBoxeo(
      gano: gano, empate: empate, metodo: metodo, asalto: rounds, asaltos: asaltos, tarjetas: tarjetas,
      caidasTuyas: caidasMias, caidasSuyas: caidasSuyas, cabeza: max(0, cabeza));
}

/// La bolsa de la noche de boxeo: base y crece con tus seguidores. Es lo que
/// hace que valga la pena.
int bolsaDeBoxeo(int seguidores) => ((2000000 + seguidores * 1.5).clamp(2000000, 25000000) / 50000).round() * 50000;

/// Si a un peleador así le llaman del boxeo: estrella de una grande.
bool leLlamanDelBoxeo({required int puesto, required int prestigio, required int seguidores, required int edad}) =>
    prestigio >= 80 && puesto >= 0 && puesto <= 3 && seguidores >= 400000 && edad <= 38;
