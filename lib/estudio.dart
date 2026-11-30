// Los rivales te estudian. Un peleador que gana siempre igual —todo derribos,
// todo KO con la derecha— se vuelve previsible: el campamento del siguiente
// rival se prepara justo para eso y llega mejor a la pelea. La salida es la
// de verdad: ganar de otras maneras, o llegar con un plan de pelea distinto
// de lo que esperan y pillarles sin preparar.
//
// La lectura sale de tus últimas victorias, y pesa más cuanto más vídeo hay
// de ti (un top 5 tiene todas sus peleas analizadas). Sin interfaz
// (test/estudio_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'firma.dart';
import 'plan_de_pelea.dart';

enum PatronDeVictoria { ko, sumision, decision }

String nombreDelPatron(PatronDeVictoria p) => switch (p) {
      PatronDeVictoria.ko => 'el KO',
      PatronDeVictoria.sumision => 'la sumisión',
      PatronDeVictoria.decision => 'los puntos',
    };

/// Victorias que se miran: las últimas.
const int kVictoriasQueSeMiran = 6;

/// Lo que llega a costar en forma la noche que te tienen bien estudiado.
const double kCastigoPorEstudio = 0.04;

/// Lo que gana el que les pilla con un plan que no esperaban.
const double kPremioPorSorpresa = 0.012;

class LecturaDeLosRivales {
  /// De 0 (no saben por dónde vas a salir) a 100 (saben exactamente qué haces).
  final int previsibilidad;

  /// Cómo ganas casi siempre, o null si no hay un patrón claro.
  final PatronDeVictoria? patron;

  /// Victorias miradas y cuántas fueron con el patrón.
  final int miradas;
  final int conElPatron;

  const LecturaDeLosRivales(this.previsibilidad, this.patron, this.miradas, this.conElPatron);

  /// A partir de aquí los rivales llegan preparados.
  bool get teTienenEstudiado => previsibilidad >= 40;
}

PatronDeVictoria _patronDe(String metodo) {
  final String m = metodo.toUpperCase();
  if (m.contains('SUB') || m.contains('SUMIS')) return PatronDeVictoria.sumision;
  if (isKoMethod(metodo) || m.contains('TKO') || m.contains('MÉDICA') || m.contains('MEDICA')) {
    return PatronDeVictoria.ko;
  }
  return PatronDeVictoria.decision;
}

/// Lo que ven los rivales de [f] en el vídeo de sus últimas victorias.
LecturaDeLosRivales lecturaDe(Fighter f) {
  final List<PatronDeVictoria> victorias = [
    for (final r in f.history)
      if (r.result == 'W') _patronDe(r.method),
  ].take(kVictoriasQueSeMiran).toList();
  if (victorias.length < 3) return LecturaDeLosRivales(0, null, victorias.length, 0);
  final Map<PatronDeVictoria, int> cuenta = {};
  for (final v in victorias) {
    cuenta[v] = (cuenta[v] ?? 0) + 1;
  }
  final MapEntry<PatronDeVictoria, int> mayor = cuenta.entries.reduce((a, b) => b.value > a.value ? b : a);
  final double parte = mayor.value / victorias.length;
  // La mitad con lo mismo no dice nada; todas iguales, mucho.
  double p = ((parte - 0.5) / 0.5 * 70).clamp(0.0, 70.0);
  // Con un arma de firma, encima saben con qué.
  final ArmaDeFinal? firma = firmaDe(f);
  if (firma != null &&
      ((firma.esSumision && mayor.key == PatronDeVictoria.sumision) ||
          (!firma.esSumision && mayor.key == PatronDeVictoria.ko))) {
    p += 15;
  }
  // Más vídeo de los de arriba: un top 5 tiene todo analizado.
  if (f.rank >= 0 && f.rank <= 5) {
    p += 12;
  } else if (f.rank <= 15) {
    p += 6;
  }
  // Pocas victorias que mirar: la lectura es más floja.
  p *= min(1.0, victorias.length / kVictoriasQueSeMiran + 0.25);
  final int previsibilidad = p.round().clamp(0, 100);
  return LecturaDeLosRivales(
      previsibilidad, parte >= 0.6 ? mayor.key : null, victorias.length, mayor.value);
}

/// Si el plan [plan] es lo que esperan de quien gana por [patron].
bool planEsperado(PlanDePelea plan, PatronDeVictoria patron) => switch (patron) {
      PatronDeVictoria.ko => plan == PlanDePelea.barbilla,
      PatronDeVictoria.sumision => plan == PlanDePelea.sumision || plan == PlanDePelea.derribo,
      PatronDeVictoria.decision => plan == PlanDePelea.ritmo || plan == PlanDePelea.derribo,
    };

/// Lo que pierde (positivo) o gana (negativo) de forma esta noche quien llega
/// con la lectura [l] y el plan [plan]: el estudio del rival, o la sorpresa.
double castigoPorEstudio(LecturaDeLosRivales l, PlanDePelea? plan) {
  if (!l.teTienenEstudiado) return 0;
  final double castigo = kCastigoPorEstudio * (l.previsibilidad / 100);
  final PatronDeVictoria? patron = l.patron;
  if (plan == null || patron == null || planEsperado(plan, patron)) return castigo;
  // Llegas con otra idea: su campamento se ha preparado para otra pelea.
  return -kPremioPorSorpresa;
}
