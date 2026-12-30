// Lo que se lleva uno de un deporte de combate a otro: qué sirve, qué hay que
// aprender y qué costumbre estorba. Sin interfaz (test/universo_test.dart).
//
//   · Lo que sirve sale de las reglas: cuánto de lo que gana en uno gana también
//     en el otro. No hay una tabla de favoritos.
//   · Llegar con una base no es llegar sabiendo: se empieza por encima de cero y
//     se aprende antes, nada más.
//   · Lo que no se practica se oxida, con un suelo. Y lo que ya se supo vuelve
//     antes que la primera vez.
import 'dart:math';

import 'disciplinas.dart';
import 'fighter.dart';

/// Lo que gana en la jaula. Todo cuenta, y nada basta.
const Map<String, double> kLoQueCuentaEnLaJaula = {
  kJab: 0.08, kCruzado: 0.09, kGancho: 0.05, kPatadas: 0.08, kMovimiento: 0.08, kDerribo: 0.10, kClinch: 0.05, kControlSuelo: 0.09, kGuardWork: 0.05,
  kEstrang: 0.06, kLlaves: 0.03, kDefSub: 0.06, kSprawl: 0.09, kDefClinch: 0.03, 'cardio': 0.04, 'fightIq': 0.02,
};

/// Los que son casi el mismo, con otro nombre o con otra ropa.
const Map<(Deporte, Deporte), double> _parientes = {
  (Deporte.boxeoAmateur, Deporte.boxeo): 0.78, (Deporte.boxeo, Deporte.boxeoAmateur): 0.72,
  (Deporte.boxeo, Deporte.sinGuantes): 0.62, (Deporte.sinGuantes, Deporte.boxeo): 0.55,
  (Deporte.jiujitsu, Deporte.sinGi): 0.76, (Deporte.sinGi, Deporte.jiujitsu): 0.66,
  (Deporte.sinGi, Deporte.soloSumision): 0.88, (Deporte.soloSumision, Deporte.sinGi): 0.84,
  (Deporte.sinGi, Deporte.combateDeSuelo): 0.80, (Deporte.combateDeSuelo, Deporte.sinGi): 0.76,
  (Deporte.muayAmateur, Deporte.muayThai): 0.80, (Deporte.muayThai, Deporte.muayAmateur): 0.82,
  (Deporte.muayThai, Deporte.lethwei): 0.72, (Deporte.lethwei, Deporte.muayThai): 0.64,
  (Deporte.muayThai, Deporte.kickboxing): 0.70, (Deporte.kickboxing, Deporte.muayThai): 0.58,
  (Deporte.fullContact, Deporte.kickboxing): 0.62, (Deporte.kickboxing, Deporte.fullContact): 0.68,
  (Deporte.universitaria, Deporte.libre): 0.74, (Deporte.libre, Deporte.universitaria): 0.70,
  (Deporte.libre, Deporte.greco): 0.56, (Deporte.greco, Deporte.libre): 0.48,
  (Deporte.judo, Deporte.sambo): 0.66, (Deporte.sambo, Deporte.judo): 0.60,
  (Deporte.sambo, Deporte.combatSambo): 0.72, (Deporte.combatSambo, Deporte.sambo): 0.66,
};

double _comun(Map<String, double> a, Map<String, double> b) => [for (final k in b.keys) min(a[k] ?? 0, b[k]!)].fold(0.0, (s, x) => s + x);

/// Cuánto de lo que sabes en [a] te sirve en [b] (0-1).
double pasaDe(Deporte a, Deporte b) => a == b ? 1 : _parientes[(a, b)] ?? _comun(disciplina(a).cuenta, disciplina(b).cuenta) * 0.62;

/// Cuánto de [a] te sirve en la jaula, de 0 a 1. Lo que decide dónde se pelea
/// (el derribo y saber pararlo) vale más que lo que se hace cuando ya se está.
double pasaALaJaula(Deporte a) {
  final c = disciplina(a).cuenta;
  final double cuanto = _comun(c, kLoQueCuentaEnLaJaula);
  final double decide = min(0.18, (c[kDerribo] ?? 0) * 0.35 + (c[kSprawl] ?? 0) * 0.35);
  return (cuanto * 0.75 + decide + (a == Deporte.combatSambo ? 0.22 : 0) + (a == Deporte.combateDeSuelo ? 0.06 : 0)).clamp(0.05, 0.72);
}

/// Lo que ya traes para [b] viniendo de [a], por orden.
List<String> loQueSirve(Deporte a, Map<String, double> b) {
  final c = disciplina(a).cuenta;
  final l = [for (final k in b.keys) if ((c[k] ?? 0) > 0.05) k]..sort((x, y) => (min(c[y]!, b[y]!)).compareTo(min(c[x]!, b[x]!)));
  return l.take(4).toList();
}

/// Lo que en [b] pesa y en [a] no se entrena.
List<String> loQueFalta(Deporte a, Map<String, double> b) {
  final c = disciplina(a).cuenta;
  final l = [for (final k in b.keys) if ((c[k] ?? 0) <= 0.05 && k != 'cardio' && k != 'fightIq') k]..sort((x, y) => b[y]!.compareTo(b[x]!));
  return l.take(4).toList();
}

/// La costumbre de cada deporte que fuera de él se paga.
const Map<Deporte, String> kCostumbre = {
  Deporte.boxeo: 'Metes la cabeza a la altura de la rodilla y dejas la pierna delante, plantada.',
  Deporte.boxeoAmateur: 'Entras y sales a puntos. Nadie te ha enseñado a parar una patada.',
  Deporte.sinGuantes: 'Guardas la mano para no rompértela. Con guantes se espera más.',
  Deporte.callejera: 'Te agarras a lo que hay y pegas donde cae. Con árbitro y reglas eso se paga.',
  Deporte.kickboxing: 'El peso va atrás, para patear. Es justo donde te cogen las piernas.',
  Deporte.muayThai: 'Muy erguido y muy de frente: buscas el agarre donde otros buscan tus piernas.',
  Deporte.sanda: 'Tiras y esperas a que os levanten. En otros sitios nadie os levanta.',
  Deporte.jiujitsu: 'Te sientas a esperar. Sin kimono no hay de dónde agarrar, y con golpes no se espera.',
  Deporte.sinGi: 'Das la espalda para entrar a las piernas. Con golpes eso cuesta caro.',
  Deporte.libre: 'Metes la cabeza por fuera y dejas el cuello.',
  Deporte.greco: 'Las piernas no existen para ti, y son lo primero que te van a coger.',
  Deporte.judo: 'Buscas una solapa que no está. Y proyectas dando la espalda.',
  Deporte.sambo: 'Vas de la proyección a la pierna. Las estrangulaciones te pillan de nuevo.',
  Deporte.combatSambo: 'Con casco y chaqueta se arriesga más de la cuenta.',
  Deporte.karate: 'Tocas y te vas, con las manos bajas. Aquí nadie para el combate por ti.',
  Deporte.taekwondo: 'Las manos, en la cintura. La primera en la cara te lo va a recordar.',
  Deporte.muayAmateur: 'Con peto y casco se cambian golpes que sin ellos no se cambian.',
  Deporte.fullContact: 'Nadie te ha pegado nunca por debajo de la cintura.',
  Deporte.lethwei: 'Entras con la cabeza. En casi todos los sitios eso te descalifica.',
  Deporte.universitaria: 'Te pones bocabajo para escaparte. Fuera de la universidad, eso es dar la espalda.',
  Deporte.soloSumision: 'Regalas la posición para buscar la llave. Donde hay puntos, o golpes, se paga.',
  Deporte.combateDeSuelo: 'De pie no pasa nada en tu deporte. En los demás, sí.',
};

/// La misma costumbre, contada para cuando se va a otro deporte y no a la
/// jaula: sin dar por hecho que allí haya golpes, piernas o kimono.
const Map<Deporte, String> kCostumbreFuera = {
  Deporte.boxeo: 'Te agachas mucho y dejas la pierna delante, plantada.',
  Deporte.boxeoAmateur: 'Entras y sales a puntos, sin pensar más que en las manos.',
  Deporte.sinGuantes: 'Guardas las manos para no rompértelas.',
  Deporte.callejera: 'Vas a por todo desde el primer segundo, como en la calle.',
  Deporte.kickboxing: 'Dejas el peso atrás, como para patear.',
  Deporte.muayThai: 'Vas muy erguido y muy de frente.',
  Deporte.sanda: 'Tiras y esperas a que os levanten.',
  Deporte.jiujitsu: 'Te sientas a esperar.',
  Deporte.sinGi: 'Das la espalda para ir a las piernas.',
  Deporte.libre: 'Metes la cabeza por fuera y dejas el cuello.',
  Deporte.greco: 'De cintura para abajo no miras: para ti las piernas no existían.',
  Deporte.judo: 'Giras la espalda sin darte cuenta, como para proyectar.',
  Deporte.sambo: 'Vas de la proyección a la pierna sin pensarlo.',
  Deporte.combatSambo: 'Arriesgas como si aún llevaras casco y chaqueta.',
  Deporte.karate: 'Tocas y te vas, con las manos bajas.',
  Deporte.taekwondo: 'Dejas las manos en la cintura.',
  Deporte.muayAmateur: 'Cambias golpes como si aún llevaras peto y casco.',
  Deporte.fullContact: 'No esperas nada por debajo de la cintura.',
  Deporte.lethwei: 'Entras con la cabeza por delante.',
  Deporte.universitaria: 'Te pones bocabajo para escaparte.',
  Deporte.soloSumision: 'Regalas la posición para buscar la llave.',
  Deporte.combateDeSuelo: 'De pie te quedas sin saber qué hacer.',
};

/// Con lo que se llega el primer día a [b], sabiendo [hecho] en [a].
double llegadaA(Deporte a, Deporte b, double hecho) => hecho * pasaDe(a, b) * 0.62;

/// Los meses que tarda en olvidarse un punto de lo que no se practica.
const double kOlvidoAlMes = 0.35;

/// De lo que supiste no se baja de aquí: queda el cuerpo.
const double kSueloDelOlvido = 0.86;

/// Lo que se recupera antes que la primera vez.
const double kMemoriaMotora = 2.2;

/// Las habilidades de la jaula con las que nace alguien que solo ha hecho [d]:
/// mucho de lo suyo y muy poco de lo demás.
void nacerEn(Fighter f, Deporte d, {int cuanto = 7}) {
  f.initSubSkills();
  final c = disciplina(d).cuenta;
  for (final k in f.subSkills.keys.toList()) {
    final double p = c[k] ?? 0;
    // Lo que ni se toca: alguien que nunca ha pegado, o que nunca ha luchado.
    final int n = p >= 0.15 ? cuanto : p > 0 ? cuanto ~/ 2 : -14;
    f.subSkills[k] = (f.subSkills[k]! + n).clamp(20, 90);
  }
  f.syncStatsFromSubSkills();
}
