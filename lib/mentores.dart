// Maestros y aprendices: lo que se enseña de un peleador a otro.
//
// - Las leyendas retiradas (las que guarda el mundo al cerrar cada año) a
//   veces pasan por tu gimnasio y ofrecen una semana de trabajo, pagando: su
//   especialidad sube y la moral también. Si entrenas, aprendes tú algo.
// - Apadrinar a una promesa: un veterano toma bajo su ala a un chaval de su
//   gimnasio. El chaval mejora cada mes, sus victorias te alegran y, cuando
//   cuelgues los guantes, será el primero que quiera que le entrenes, y con la
//   confianza ya ganada.
//
// Sin interfaz (test/tanda5_test.dart).
import 'dart:math';

import 'fighter.dart';

/// La especialidad de una leyenda, por su nombre (siempre la misma): una de
/// las categorías de `kSubSkillsByCategory`.
String especialidadDeLeyenda(String nombre) {
  const List<String> categorias = ['striking', 'grappling', 'submissions', 'defense'];
  final int h = nombre.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0x7fffffff);
  return categorias[h % categorias.length];
}

String nombreDeEspecialidad(String categoria) => switch (categoria) {
      'striking' => 'golpeo',
      'grappling' => 'lucha',
      'submissions' => 'sumisiones',
      _ => 'defensa del derribo',
    };

/// Lo que cobra una leyenda por una semana: más si fue campeón, y con la
/// escala de la liga en la que estás.
int precioDeLaClinica({required bool fueCampeon, required int bolsaDeTuLiga}) =>
    ((bolsaDeTuLiga * (fueCampeon ? 1.2 : 0.7)).clamp(1500, 40000) / 50).round() * 50;

/// Puntos que suben, por sub-habilidad, con una semana con la leyenda.
int mejoraDeLaClinica(int valor, int techo) => valor >= techo ? 0 : (valor < 75 ? 2 : 1);

/// Quien puede apadrinar: un veterano o alguien con nombre.
bool puedeApadrinar(Fighter yo) => yo.age >= 29 || yo.titleWins > 0 || yo.wins >= 15;

/// Los chavales del gimnasio que podrían ser tu ahijado.
List<Fighter> candidatosAAhijado(Iterable<Fighter> equipo) =>
    [for (final f in equipo) if (f.age <= 25) f];

/// Lo que mejora el ahijado en un mes contigo: una stat principal, a veces.
/// Devuelve el nombre de lo que subió, o null.
String? mejorarAhijado(Fighter a, Random r) {
  if (r.nextDouble() >= 0.45) return null;
  final int techo = min(a.potentialCap, 90);
  final List<(String, int Function(), void Function(int))> stats = [
    ('golpeo', () => a.striking, (v) => a.striking = v),
    ('lucha', () => a.grappling, (v) => a.grappling = v),
    ('sumisiones', () => a.submissions, (v) => a.submissions = v),
    ('defensa del derribo', () => a.takedownDefense, (v) => a.takedownDefense = v),
    ('cardio', () => a.cardio, (v) => a.cardio = v),
  ];
  final abiertas = [for (final s in stats) if (s.$2() < techo) s];
  if (abiertas.isEmpty) return null;
  final s = abiertas[r.nextInt(abiertas.length)];
  s.$3(s.$2() + 1);
  return s.$1;
}

/// La confianza con la que empieza el ahijado si luego le entrenas.
const int kConfianzaDelAhijado = 80;
