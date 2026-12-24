// Lo que la carrera te deja en el cuerpo. El jugador (diciembre de 2026): «el
// cuerpo cuenta tu carrera: cejas partidas que se abren antes, orejas de
// luchador, nariz torcida, canas; se ve en tu peleador y el rival va a por
// ello».
//
// Cada cicatriz sale de algo que pasó de verdad en una pelea (un corte, la
// nariz, una mano rota, muchos minutos en el suelo) y se acuerda de quién te la
// hizo, dónde y cuándo. Algunas se notan: la ceja castigada se corta antes, la
// nariz mal curada quita aire y lo que se rompió una vez se rompe mejor la
// segunda. Las dos primeras se pueden operar.
//
// A los del mundo se les ve lo suyo ([senalesDe]): sale de su número de peleas,
// su estilo y su nombre, siempre lo mismo. Sin interfaz
// (test/cicatrices_test.dart). La cara, en widgets/resumen_animado.dart.
import 'dart:math';

import 'fighter.dart';
import 'lesion_pelea.dart';

enum ZonaMarcada { cejaIzquierda, cejaDerecha, nariz, pomulo, frente, oreja, diente, mano, pie, rodilla, hombro }

/// Lo más castigada que puede estar una zona.
const int kGradoMaximo = 3;

/// Las que caben: con más, no se leerían.
const int kCicatricesQueSeRecuerdan = 24;

class Cicatriz {
  final ZonaMarcada zona;

  /// Meses desde el año 0 (año × 12 + mes − 1).
  final int cuando;

  /// El número de quien te la hizo (0 si fue el gimnasio) y dónde.
  final int quien;
  final String lugar;

  /// Se arregló en un quirófano: ya no se nota, pero sigue siendo tuya.
  final bool operada;

  const Cicatriz(this.zona, this.cuando, {this.quien = 0, this.lugar = '', this.operada = false});

  int get ano => cuando ~/ 12;
  Cicatriz yaOperada() => Cicatriz(zona, cuando, quien: quien, lugar: lugar, operada: true);

  List<Object> toRow() => [zona.name, cuando, quien, lugar, operada ? 1 : 0];

  static Cicatriz? fromRow(Object? r) {
    if (r is! List || r.length < 5) return null;
    final ZonaMarcada? z = ZonaMarcada.values.where((x) => x.name == r[0]).firstOrNull;
    if (z == null) return null;
    return Cicatriz(z, (r[1] as num).toInt(), quien: (r[2] as num).toInt(), lugar: '${r[3]}', operada: r[4] == 1);
  }
}

/// Lo que se nota y lo que se ve, ya resumido.
class Senales {
  /// De 0 a [kGradoMaximo].
  final int cejaIzquierda, cejaDerecha, nariz, oreja, pomulo;

  /// Lo que se ha roto y vuelve a romperse: manos, pies, rodillas y hombros.
  final int rotos;

  /// De 0 a 4: las canas.
  final int canas;

  const Senales({
    this.cejaIzquierda = 0,
    this.cejaDerecha = 0,
    this.nariz = 0,
    this.oreja = 0,
    this.pomulo = 0,
    this.rotos = 0,
    this.canas = 0,
  });

  int get ceja => max(cejaIzquierda, cejaDerecha);
  bool get nada => ceja + nariz + oreja + pomulo + rotos + canas == 0;

  /// Lo que se ve en la cara: dos con lo mismo son el mismo dibujo.
  int get clave => ceja + 4 * nariz + 16 * (oreja > 0 ? 1 : 0) + 32 * canas + 256 * pomulo;

  /// Lo que se multiplica la probabilidad de un corte.
  double get masCortes => 1 + 0.14 * (cejaIzquierda + cejaDerecha) + 0.05 * nariz;

  /// El aire que se va cada minuto por una nariz mal curada.
  double get aire => 0.1 * nariz;

  /// Lo que se multiplica la probabilidad de lesionarse en la pelea.
  double get masRoturas => 1 + 0.08 * min(rotos, 5);

  /// La cara de cada uno, por su nombre: la lee quien pinta.
  static final Map<String, Senales> registro = {};
}

int _numeroDe(String nombre) {
  int h = 11;
  for (final int c in nombre.trim().toLowerCase().codeUnits) {
    h = (h * 33 + c) & 0x3fffffff;
  }
  return h;
}

/// Las canas llegan cuando llegan: a unos a los treinta y dos y a otros a los
/// cuarenta.
int canasDe(String nombre, int edad) {
  final int empiezan = 32 + _numeroDe(nombre) % 9;
  return edad < empiezan ? 0 : min(4, 1 + (edad - empiezan) ~/ 3);
}

int _grado(Iterable<Cicatriz> l, ZonaMarcada z) => min(kGradoMaximo, l.where((c) => c.zona == z && !c.operada).length);

/// Lo que lleva encima [f]. A quien ha peleado contigo de protagonista se le
/// cuenta lo suyo; a los demás, lo que cabe esperar de su carrera.
Senales senalesDe(Fighter f) {
  final int canas = canasDe(f.name, f.age);
  final List<Cicatriz>? l = f.cicatrices;
  if (l != null) {
    return Senales(
      cejaIzquierda: _grado(l, ZonaMarcada.cejaIzquierda),
      cejaDerecha: _grado(l, ZonaMarcada.cejaDerecha),
      nariz: _grado(l, ZonaMarcada.nariz),
      oreja: _grado(l, ZonaMarcada.oreja),
      pomulo: _grado(l, ZonaMarcada.pomulo),
      rotos: l.where((c) => !c.operada && _esHueso(c.zona)).length,
      canas: canas,
    );
  }
  final int h = _numeroDe(f.name), peleas = f.wins + f.losses + f.draws;
  int si(int desplaza, int porPelea, int tope) => (h >> desplaza) % 100 < min(tope, peleas * porPelea) ? 1 : 0;
  final int ceja = si(3, 2, 55) * (1 + (peleas >= 18 ? si(9, 2, 50) : 0));
  final bool luchador = const {FightingStyle.wrestler, FightingStyle.grappler, FightingStyle.bjj}.contains(f.fightingStyle);
  return Senales(
    cejaIzquierda: h.isEven ? ceja : 0,
    cejaDerecha: h.isEven ? 0 : ceja,
    nariz: si(5, 1, 40) * (1 + (peleas >= 22 ? si(11, 1, 30) : 0)),
    oreja: luchador ? si(7, 5, 65) : si(7, 1, 15),
    rotos: si(13, 1, 30),
    canas: canas,
  );
}

bool _esHueso(ZonaMarcada z) => z.index >= ZonaMarcada.mano.index;

ZonaMarcada? _zonaDelCorte(String corte) => switch (corte) {
      'ceja izquierda' => ZonaMarcada.cejaIzquierda,
      'ceja derecha' => ZonaMarcada.cejaDerecha,
      'nariz' => ZonaMarcada.nariz,
      'mejilla' => ZonaMarcada.pomulo,
      'frente' => ZonaMarcada.frente,
      _ => null,
    };

ZonaMarcada? _zonaDeLaLesion(ZonaLesionPelea z) => switch (z) {
      ZonaLesionPelea.mano => ZonaMarcada.mano,
      ZonaLesionPelea.pie => ZonaMarcada.pie,
      ZonaLesionPelea.rodilla => ZonaMarcada.rodilla,
      ZonaLesionPelea.hombro => ZonaMarcada.hombro,
      ZonaLesionPelea.costillas => null,
    };

/// Lo que te deja una pelea: [cortes] como los cuenta el motor, los
/// [minutosEnElSuelo] y la [lesion]. [tieneOreja], si ya la lleva.
List<ZonaMarcada> loQueDejaLaPelea(
  Random rng, {
  required List<String> cortes,
  int minutosEnElSuelo = 0,
  ZonaLesionPelea? lesion,
  bool leNoquearon = false,
  bool tieneOreja = false,
}) {
  final Set<ZonaMarcada> salen = {};
  for (final String c in cortes) {
    final ZonaMarcada? z = _zonaDelCorte(c);
    if (z == null) continue;
    // No todos los cortes dejan señal; la nariz rota casi siempre.
    final int prob = switch (z) {
      ZonaMarcada.nariz => 65,
      ZonaMarcada.pomulo || ZonaMarcada.frente => 35,
      _ => 55,
    };
    if (rng.nextInt(100) < prob) salen.add(z);
  }
  if (!tieneOreja && rng.nextInt(100) < min(30, minutosEnElSuelo * 3)) salen.add(ZonaMarcada.oreja);
  if (leNoquearon && rng.nextInt(100) < 12) salen.add(ZonaMarcada.diente);
  if (lesion != null) {
    final ZonaMarcada? z = _zonaDeLaLesion(lesion);
    if (z != null) salen.add(z);
  }
  return salen.toList();
}

String nombreDeLaZona(ZonaMarcada z) => switch (z) {
      ZonaMarcada.cejaIzquierda => 'Ceja izquierda',
      ZonaMarcada.cejaDerecha => 'Ceja derecha',
      ZonaMarcada.nariz => 'Nariz',
      ZonaMarcada.pomulo => 'Pómulo',
      ZonaMarcada.frente => 'Frente',
      ZonaMarcada.oreja => 'Oreja de coliflor',
      ZonaMarcada.diente => 'Un diente de menos',
      ZonaMarcada.mano => 'Mano',
      ZonaMarcada.pie => 'Pie',
      ZonaMarcada.rodilla => 'Rodilla',
      ZonaMarcada.hombro => 'Hombro',
    };

/// Cómo está esa zona y en qué se nota. Null si solo se ve.
String? enQueSeNota(ZonaMarcada z, int grado) => switch (z) {
      ZonaMarcada.cejaIzquierda || ZonaMarcada.cejaDerecha => switch (grado) {
          <= 0 => null,
          1 => 'Se abre algo antes que la otra.',
          2 => 'Se abre con poco, y tus rivales lo saben.',
          _ => 'Papel de fumar: van a ir a por ella desde el primer minuto.',
        },
      ZonaMarcada.nariz => grado <= 0
          ? null
          : grado == 1
              ? 'Un poco torcida. Respiras algo peor.'
              : 'Torcida del todo: en los asaltos largos te falta aire.',
      ZonaMarcada.mano || ZonaMarcada.pie || ZonaMarcada.rodilla || ZonaMarcada.hombro =>
        grado <= 0 ? null : 'Lo que se rompe una vez, se rompe mejor la segunda.',
      _ => null,
    };

/// Se opera lo de la cara que además se nota.
bool seOpera(ZonaMarcada z) => const {ZonaMarcada.cejaIzquierda, ZonaMarcada.cejaDerecha, ZonaMarcada.nariz}.contains(z);

int costeDeOperar(ZonaMarcada z, int grado) => (z == ZonaMarcada.nariz ? 9000 : 6000) * max(1, grado);

/// Avances (de dos días) sin entrenar.
int bajaDeOperar(ZonaMarcada z) => z == ZonaMarcada.nariz ? 14 : 9;
