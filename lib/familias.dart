// Los deportes, por familias: jiu-jitsu es uno, y dentro se elige con kimono, sin
// kimono o solo a rendir. Es lo primero que se pregunta al empezar fuera de la
// jaula, y dentro de la partida lo que se entrena en la misma academia va junto:
// se compite en varias modalidades y se pasa de una a otra sin empezar de cero.
// Sin interfaz (test/familias_test.dart).
import 'dart:math';

import 'deportes_de_la_partida.dart';
import 'disciplinas.dart';
import 'manager.dart';
import 'transferencias.dart';
import 'vivir_del_deporte.dart';

enum Familia {
  boxeo('Boxeo', 'Solo los puños. El que más se ve y el que mejor paga arriba.', [Deporte.boxeo, Deporte.boxeoAmateur, Deporte.sinGuantes]),
  kickboxing('Kickboxing', 'Puños y patadas, a ritmo alto y con mucho KO.', [Deporte.kickboxing, Deporte.fullContact, Deporte.sanda]),
  muayThai('Muay thai', 'Puños, codos, rodillas y patadas, y el agarre.', [Deporte.muayThai, Deporte.muayAmateur, Deporte.lethwei]),
  jiujitsu('Jiu-jitsu', 'Sin golpes: llevarlo al suelo y rendirlo.', [Deporte.jiujitsu, Deporte.sinGi, Deporte.soloSumision, Deporte.combateDeSuelo]),
  lucha('Lucha', 'Derribar y no dejar que te derriben. La mejor base para la jaula.', [Deporte.libre, Deporte.greco, Deporte.universitaria]),
  judo('Judo', 'Un agarre, un segundo y al suelo. De los que van a Los Juegos.', [Deporte.judo]),
  sambo('Sambo', 'La escuela rusa: proyecciones y llaves de pierna, con golpes o sin ellos.', [Deporte.sambo, Deporte.combatSambo]),
  karate('Karate', 'Entrar, tocar y salir antes de que te vean.', [Deporte.karate]),
  taekwondo('Taekwondo', 'Patadas a la cabeza y piernas que no paran.', [Deporte.taekwondo]),
  calle('Pelea callejera', 'Sin jaula y sin guantes, con la gente alrededor. Como en K.O.T.S.', [Deporte.callejera]);

  const Familia(this.titulo, this.que, this.deportes);
  final String titulo, que;

  /// Sus modalidades; la primera, la de siempre.
  final List<Deporte> deportes;
}

Familia familiaDe(Deporte d) => Familia.values.firstWhere((f) => f.deportes.contains(d));

/// Las demás modalidades de la misma academia.
List<Deporte> hermanosDe(Deporte d) => [for (final x in familiaDe(d).deportes) if (x != d) x];

bool sonFamilia(Deporte a, Deporte b) => a != b && familiaDe(a) == familiaDe(b);

/// Cómo se llama la modalidad dentro de su familia, y en qué se distingue.
({String nombre, String que}) modalidadDe(Deporte d) => switch (d) {
      Deporte.boxeo => (nombre: 'Profesional', que: 'Con bolsa, veladas y cinturones. Un combate por noche.'),
      Deporte.boxeoAmateur => (nombre: 'Amateur', que: 'Torneos y tres asaltos. No se cobra: es el camino de Los Juegos.'),
      Deporte.sinGuantes => (nombre: 'Sin guantes', que: 'Las manos vendadas y nada más. Asaltos cortos y muchos cortes.'),
      Deporte.kickboxing => (nombre: 'Profesional', que: 'Con bolsa y cinturones. Vale la patada a la pierna y la rodilla.'),
      Deporte.fullContact => (nombre: 'Full contact', que: 'Solo por encima de la cintura, y en torneos.'),
      Deporte.sanda => (nombre: 'Sanda', que: 'La versión china: además se proyecta y se tira de la plataforma.'),
      Deporte.muayThai => (nombre: 'Profesional', que: 'Veladas y cinturones, con todas las armas.'),
      Deporte.muayAmateur => (nombre: 'Amateur', que: 'Torneos con protecciones y con la bandera de tu país.'),
      Deporte.lethwei => (nombre: 'Lethwei', que: 'La versión birmana: sin guantes, y la cabeza también pega.'),
      Deporte.jiujitsu => (nombre: 'Con kimono', que: 'El de siempre. Agarres en la tela, puntos y sumisiones.'),
      Deporte.sinGi => (nombre: 'Sin kimono', que: 'Más rápido y más piernas. Es el que más sirve en la jaula.'),
      Deporte.soloSumision => (nombre: 'Solo sumisión', que: 'Sin puntos: o rindes al otro, o no has ganado.'),
      Deporte.combateDeSuelo => (nombre: 'Combat jiu-jitsu', que: 'En el suelo se pega con la mano abierta.'),
      Deporte.libre => (nombre: 'Libre olímpica', que: 'Se cogen las piernas. La de Los Juegos.'),
      Deporte.greco => (nombre: 'Grecorromana', que: 'Solo de cintura para arriba. También va a Los Juegos.'),
      Deporte.universitaria => (nombre: 'Universitaria', que: 'La de las universidades de EE.UU.: beca y cuatro años.'),
      Deporte.sambo => (nombre: 'Deportivo', que: 'Proyecciones y llaves de pierna, sin golpes.'),
      Deporte.combatSambo => (nombre: 'De combate', que: 'Con golpes, casco y estrangulaciones. Casi la jaula.'),
      _ => (nombre: disciplina(d).nombre, que: disciplina(d).reglas),
    };

/// Con lo que se llega a otra modalidad de lo tuyo: los compañeros y el maestro
/// son los mismos.
const double _kMismaAcademia = 0.92;

double llegadaALaHermana(Deporte a, Deporte b, double hecho) => hecho * max(0.7, pasaDe(a, b)) * _kMismaAcademia;

extension DeLaFamilia on Manager {
  /// Las otras modalidades en las que puedes competir sin salir de tu academia.
  List<Deporte> get tusOtrasModalidades {
    final Deporte? d = deportePrincipal;
    return d == null
        ? const []
        : [for (final x in hermanosDe(d)) if (x != Deporte.universitaria && currentFighter.age >= edadMinimaEn(x)) x];
  }

  /// Lo que aprendes en lo tuyo te sirve en las demás modalidades que ya has
  /// probado: ninguna se queda atrás ni se olvida.
  void subeLaFamilia() {
    final Deporte? d = deportePrincipal;
    if (d == null) return;
    final double yo = fichaDe(d).hecho;
    for (final f in deportesTocados) {
      if (!sonFamilia(d, f.deporte)) continue;
      final double llega = llegadaALaHermana(d, f.deporte, yo);
      if (f.hecho >= llega) continue;
      f
        ..hecho = llega
        ..cima = max(f.cima, llega);
    }
  }

  /// Te apuntas también a competir en [d]. Se entrena en el mismo sitio y a la
  /// misma hora: no le quita nada a lo tuyo.
  String competirTambienEn(Deporte d) {
    llegarA(d);
    fichaDe(d).dejado = 0;
    subeLaFamilia();
    return 'En tu academia también se entrena esto. Ya puedes apuntarte donde quieras.';
  }
}
