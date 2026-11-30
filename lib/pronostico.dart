// El pronóstico de los expertos: las firmas de los medios (lib/medios.dart)
// eligen ganador antes de cada pelea. Cada uno tiene su sesgo (siempre el
// mismo), así que no todos ven lo mismo; y la misma pelea da siempre los
// mismos pronósticos. Después se cuenta quién acertó: callar a los expertos
// da tirón.
//
// Sin interfaz (test/tanda10_test.dart).
import 'dart:math';

import 'medios.dart';

class Pronostico {
  final String experto;
  final String medio;

  /// Va contigo.
  final bool conmigo;

  const Pronostico(this.experto, this.medio, this.conmigo);
}

/// Los expertos: las firmas con nombre de los medios.
List<(String, String)> get expertos => [
      for (final m in kMedios)
        for (final f in m.firmas)
          if (f != 'Redacción' && !f.startsWith('Equipo')) (f, m.nombre),
    ];

/// Los pronósticos para una pelea en la que tienes [probYo] de ganar.
/// [semilla]: la misma pelea, los mismos pronósticos.
List<Pronostico> pronosticos({required double probYo, required int semilla, int cuantos = 7}) {
  final Random r = Random(semilla);
  final List<(String, String)> todos = List.of(expertos)..shuffle(r);
  return [
    for (final (nombre, medio) in todos.take(cuantos))
      Pronostico(nombre, medio, r.nextDouble() < (probYo + _sesgo(nombre)).clamp(0.03, 0.97)),
  ];
}

/// El sesgo de cada experto: hay quien siempre va con el favorito y quien
/// busca la sorpresa. Entre -0,12 y +0,12, siempre el mismo.
double _sesgo(String nombre) {
  final int h = nombre.codeUnits.fold(5, (a, c) => (a * 41 + c) & 0x7fffffff);
  return ((h % 25) - 12) / 100;
}

/// La semilla de una pelea: los dos nombres y la fecha.
int semillaDePelea(String yo, String rival, int ano, int mes, int semana) =>
    Object.hash(yo, rival, ano, mes, semana) & 0x7fffffff;

/// El titular de después.
String titularDeLosExpertos({required int conmigo, required int total, required bool gano}) {
  final int acertaron = gano ? conmigo : total - conmigo;
  if (gano && conmigo <= total ~/ 3) return 'Callas a los expertos: solo $conmigo de $total te daban ganador.';
  if (!gano && conmigo >= total - total ~/ 3) return 'Los expertos fallan: $conmigo de $total iban contigo.';
  return 'Los expertos acertaron $acertaron de $total.';
}
