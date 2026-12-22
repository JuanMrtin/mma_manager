// Los cinturones de todos los pesos, no solo el tuyo.
//
// Las peleas por el título entre peleadores del mundo solo se simulaban en la
// categoría del jugador, y el cierre de año no coronaba a nadie cuando un
// campeón se retiraba o se iba. Medido el 22-12-2026: de 36 campeones por peso
// al empezar, a los veinte años quedaba uno entre las otras siete categorías.
//
// Aquí se decide qué le toca cada mes al cinturón de una división; `Manager`
// lo aplica (sección "LOS CINTURONES DE LOS OTROS PESOS").
//
// Sin interfaz (test/cinturones_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'world_sim.dart';

/// Probabilidad al mes de que se dispute un cinturón vacante, cuando hay dos
/// aspirantes listos: unos tres meses de media hasta la pelea.
const double kDisputaDelVacante = 0.35;

/// Meses que un cinturón espera como mucho: con tantas divisiones, a alguna le
/// tocaba estar más de un año sin campeón (medido: 13 meses). Desde aquí la
/// pelea se hace, con los mejores que estén para pelear aunque vengan de perder.
const int kVacanteComoMucho = 6;

/// Más de esto es una partida de cuando nadie heredaba un cinturón: ahí se van
/// llenando a su ritmo, no todos el mismo mes.
const int kVacanteDeAntes = 24;

/// Probabilidad al mes de que el campeón defienda, pasado el descanso: junto
/// con [kMesesEntreTitulos], algo más de una defensa al año.
const double kDefensaDelTitulo = 0.22;

/// Desde este prestigio, los cinturones de los otros pesos salen en los vídeos.
const int kPrestigioDeLosCinturones = 80;

/// Meses como mínimo entre dos peleas por el mismo cinturón.
const int kMesesEntreTitulos = 5;

/// "UFA|Welterweight (170 lbs)" → los que cuentan en esa división (del campeón
/// al #15), por puesto. Una sola pasada por el mundo.
Map<String, List<Fighter>> clasificadosPorDivision(Iterable<Fighter> mundo) {
  final Map<String, List<Fighter>> d = {};
  for (final f in mundo) {
    if (f.rank < 0 || f.rank > 15) continue;
    final String? liga = ligaDeEtiqueta(f.leagueTag);
    if (liga == null) continue;
    d.putIfAbsent('$liga|${f.weightClass}', () => []).add(f);
  }
  for (final l in d.values) {
    l.sort((a, b) => a.rank.compareTo(b.rank));
  }
  return d;
}

/// Hace cuántos meses que [f] peleó por un título; muchos si no se sabe.
int mesesDesdeSuTitulo(Fighter f, int ano, int mes) {
  for (final r in f.history) {
    if (r.porTitulo && r.ano > 0) return (ano * 12 + mes) - (r.ano * 12 + r.mes);
  }
  return 999;
}

/// ¿Puede [f] optar al cinturón? Listo para pelear, sin haber perdido por él
/// hace menos de un año y viniendo de ganar: las mismas reglas que en tu peso.
bool puedeOptar(Fighter f, int ano, int mes) =>
    puedePelear(f, ano, mes) &&
    !perdioPorElTituloHacePoco(f, ano, mes) &&
    (f.history.isEmpty || f.history.first.result == 'W');

/// El aspirante: el mejor del top 5 que pueda, y si no, del top 10.
Fighter? aspiranteAlTitulo(List<Fighter> gente, int ano, int mes, bool Function(Fighter) libre) {
  for (final int hasta in const [5, 10]) {
    for (final f in gente) {
      if (f.rank >= 1 && f.rank <= hasta && libre(f) && puedeOptar(f, ano, mes)) return f;
    }
  }
  return null;
}

/// La pelea por el título de este mes en una división, o null si no toca.
///
/// Con campeón, [campeon] contra el aspirante. Sin él, los dos mejores que
/// estén para pelear: un cinturón vacante se gana peleando, no se hereda.
class PeleaPorElTitulo {
  final Fighter a;
  final Fighter b;

  /// [a] es el campeón y defiende; si no, el cinturón está vacante.
  final bool defensa;

  const PeleaPorElTitulo(this.a, this.b, {required this.defensa});
}

PeleaPorElTitulo? tituloDelMes(
  List<Fighter> gente, {
  required int ano,
  required int mes,
  required Random rng,
  required bool Function(Fighter) libre,
  int mesesVacante = 0,
}) {
  final Fighter? campeon = gente.where((f) => f.rank == 0).firstOrNull;
  if (campeon != null) {
    if (!libre(campeon) || !puedePelear(campeon, ano, mes)) return null;
    if (mesesDesdeSuTitulo(campeon, ano, mes) < kMesesEntreTitulos) return null;
    if (rng.nextDouble() >= kDefensaDelTitulo) return null;
    final Fighter? rival = aspiranteAlTitulo(gente, ano, mes, libre);
    return rival == null ? null : PeleaPorElTitulo(campeon, rival, defensa: true);
  }
  final bool urge = mesesVacante >= kVacanteComoMucho;
  final bool yaToca = urge && mesesVacante <= kVacanteDeAntes;
  if (!yaToca && rng.nextDouble() >= kDisputaDelVacante) return null;
  Fighter? mejor(Fighter? menos) =>
      aspiranteAlTitulo(gente, ano, mes, (f) => !identical(f, menos) && libre(f)) ??
      (urge
          ? gente.where((f) => f.rank >= 1 && !identical(f, menos) && libre(f) && puedePelear(f, ano, mes)).firstOrNull
          : null);
  final Fighter? uno = mejor(null);
  if (uno == null) return null;
  final Fighter? dos = mejor(uno);
  return dos == null ? null : PeleaPorElTitulo(uno, dos, defensa: false);
}

/// Los puestos después de una pelea por el título.
///
/// - Defensa ganada: el aspirante baja como mucho al #3.
/// - Cambio de manos: quien pierde el cinturón se queda en el puesto del nuevo
///   campeón (si venía de fuera del ranking, de primer contendiente).
/// - Vacante: el ganador sube a campeón, su hueco se cierra y el que pierde
///   baja, como mucho, al #3.
void puestosTrasElTitulo(List<Fighter> gente, Fighter ganador, Fighter perdedor, {required bool defensa}) {
  if (defensa && ganador.rank == 0) {
    _bajarA(gente, perdedor, 3);
    return;
  }
  final int puesto = ganador.rank;
  ganador.rank = 0;
  if (defensa) {
    perdedor.rank = puesto >= 1 && puesto <= 15 ? puesto : 1;
    return;
  }
  for (final f in gente) {
    if (!identical(f, ganador) && f.rank > puesto && f.rank <= 15) f.rank--;
  }
  _bajarA(gente, perdedor, 3);
}

void _bajarA(List<Fighter> gente, Fighter f, int puesto) {
  if (f.rank < 1 || f.rank >= puesto) return;
  final int antes = f.rank;
  bool hueco = false;
  for (final x in gente) {
    if (!identical(x, f) && x.rank > antes && x.rank <= puesto) {
      x.rank--;
      hueco = true;
    }
  }
  if (hueco) f.rank = puesto;
}
