// Los sparrings de pago que pasan por un gimnasio. El jugador (diciembre de
// 2026): "cuando cambias de gimnasio cambias también de compañeros de
// sparring; depende del país serán normalmente de un sitio u otro y mejores o
// peores; además podrán cambiar porque se vayan o vengan otros".
//
// Cada región tiene su gente (en Asia, nak muays y judokas; en Latam, cintos
// negros de Río y boxeadores mexicanos...), el nivel del gimnasio decide hasta
// dónde llegan (al del barrio no viene un campeón del mundo) y cada dos meses
// unos se van y llegan otros. Sin UI: lo pinta la pestaña Gimnasio.
import 'dart:math';

import 'disciplinas.dart';
import 'fighter.dart';
import 'gym.dart';

/// Un sparring de pago, sin precio aún: el precio sale de su calidad.
class _Plantilla {
  final String nombre;
  final String especialidad;
  final String descripcion;
  final int calidad;
  final List<String> habilidades;
  const _Plantilla(this.nombre, this.especialidad, this.descripcion, this.calidad, this.habilidades);
}

const List<String> _kGolpeo = [kJab, kCruzado, kGancho, kMovimiento];
const List<String> _kPatada = [kPatadas, kJab, kCruzado, kMovimiento];
const List<String> _kLucha = [kDerribo, kClinch, kControlSuelo, kSprawl];
const List<String> _kSuelo = [kEstrang, kLlaves, kGuardWork, kDefSub];
const List<String> _kCompleto = [kJab, kDerribo, kClinch, kControlSuelo, kSprawl];

/// La gente de cada región, de menos a más nivel.
const Map<String, List<_Plantilla>> _kPorRegion = {
  'Montañas': [
    _Plantilla('Luchador del valle', 'Grappling', 'Lucha libre desde los seis años. No suelta lo que agarra.', 3, _kLucha),
    _Plantilla('Sambista de combate', 'MMA Completo', 'Golpea para derribar y derriba para golpear.', 3, _kCompleto),
    _Plantilla('Medallista de sambo', 'Sumisiones', 'Va a la pierna antes de que te des cuenta.', 4, [kLlaves, kDerribo, kControlSuelo, kDefSub]),
    _Plantilla('Hijo de un campeón olímpico', 'Grappling Elite', 'Te derriba sin que sepas por dónde ha entrado.', 4, _kLucha),
  ],
  'España': [
    _Plantilla('Boxeador de Valencia', 'Striking', 'Campeón autonómico de boxeo. Te afina las manos y la distancia.', 2, _kGolpeo),
    _Plantilla('Luchador olímpico vasco', 'Grappling', 'Lucha libre de la selección. Derribos y clinch de verdad.', 2, _kLucha),
    _Plantilla('Kickboxer madrileño', 'Striking', 'Campeón de España de K-1. Patadas que se notan al día siguiente.', 3, _kPatada),
    _Plantilla('Cinturón negro de BJJ de Barcelona', 'Sumisiones', 'Medallista europeo de jiu-jitsu. El suelo deja de dar miedo.', 3, _kSuelo),
    _Plantilla('Veterano de la LFC', 'MMA Completo', 'Diez años en las jaulas de aquí. Sabe de todo un poco.', 3, _kCompleto),
    _Plantilla('Excampeón europeo de kickboxing', 'Striking Elite', 'Fue el mejor de Europa. Su golpeo está muy por encima del tuyo.', 4, _kPatada),
  ],
  'Asia': [
    _Plantilla('Nak muay de Bangkok', 'Striking', 'Más de cien peleas en Tailandia. Rodillas, codos y clinch.', 2, [kPatadas, kClinch, kMovimiento]),
    _Plantilla('Judoka de Tokio', 'Grappling', 'Cinturón negro de judo. Proyecciones y control en el suelo.', 2, [kDerribo, kClinch, kControlSuelo]),
    _Plantilla('Sambista kazajo', 'Grappling', 'Campeón de Asia de sambo. Derriba y busca la pierna.', 3, [kDerribo, kLlaves, kControlSuelo, kSprawl]),
    _Plantilla('Luchador mongol', 'Grappling', 'Lucha tradicional y libre. Una fuerza que no esperas.', 3, _kLucha),
    _Plantilla('Kickboxer de Shanghái', 'Striking Elite', 'Campeón de sanda. Patadas rápidas y derribos de cadera.', 4, [kPatadas, kJab, kDerribo, kMovimiento]),
    _Plantilla('Excampeón del Lumpinee', 'Striking Elite', 'Fue campeón en el estadio más famoso del muay thai.', 4, [kPatadas, kClinch, kJab, kCruzado]),
  ],
  'Latam': [
    _Plantilla('Boxeador de Tijuana', 'Striking', 'Boxeo mexicano: al cuerpo y sin dar un paso atrás.', 2, [kGancho, kCruzado, kJab, kMovimiento]),
    _Plantilla('Luchador cubano', 'Grappling', 'De la escuela cubana de lucha. Derribos de manual.', 2, _kLucha),
    _Plantilla('Cinturón negro de BJJ de Río', 'Sumisiones', 'Campeón brasileño de jiu-jitsu. Llaves desde cualquier sitio.', 3, _kSuelo),
    _Plantilla('Muay thai de Curitiba', 'Striking', 'Escuela brasileña de muay thai. Agresivo y con clinch.', 3, [kPatadas, kClinch, kCruzado, kMovimiento]),
    _Plantilla('Veterano de las jaulas de Brasil', 'MMA Completo', 'Años de vale tudo y de MMA. Duro como pocos.', 3, _kCompleto),
    _Plantilla('Campeón mundial de BJJ', 'Sumisiones Elite', 'Campeón del mundo de jiu-jitsu. Un seminario vale meses.', 4, [kEstrang, kLlaves, kGuardWork, kDefSub, kControlSuelo]),
  ],
  'EE.UU.': [
    _Plantilla('Luchador universitario de Iowa', 'Grappling', 'Lucha universitaria de primera. Ritmo y derribos sin parar.', 2, _kLucha),
    _Plantilla('Boxeador de Las Vegas', 'Striking', 'Guantes de oro. Juego de pies y manos rápidas.', 2, _kGolpeo),
    _Plantilla('Kickboxer de Denver', 'Striking', 'Campeón nacional de kickboxing. Cambia de guardia sin avisar.', 3, _kPatada),
    _Plantilla('Excampeón universitario', 'Grappling Elite', 'Fue campeón de la universidad. Te va a tener abajo todo el asalto.', 4, [kDerribo, kControlSuelo, kSprawl, kClinch]),
    _Plantilla('Veterano de la UFA', 'MMA Completo', 'Quince años en la UFA. Mejora todo un poco.', 4, _kCompleto),
  ],
  'Canadá': [
    _Plantilla('Kickboxer de Montreal', 'Striking', 'Kickboxing de la escuela de Quebec. Distancia y patadas.', 2, _kPatada),
    _Plantilla('Luchador de Ontario', 'Grappling', 'Lucha libre de la selección. Te enseña a no caer.', 2, [kSprawl, kDerribo, kClinch]),
    _Plantilla('Cinturón negro de BJJ de Toronto', 'Sumisiones', 'Medallista panamericano. Guardia y llaves.', 3, _kSuelo),
    _Plantilla('Veterano canadiense de MMA', 'MMA Completo', 'Una carrera larga en las grandes. Sabe ganar asaltos.', 3, _kCompleto),
    _Plantilla('Excampeón de peso wélter', 'Striking Elite', 'Fue campeón en una grande. Un jab que no se olvida.', 4, [kJab, kCruzado, kPatadas, kMovimiento]),
  ],
};

/// Los que solo van a los gimnasios grandes, vengan de donde vengan.
const List<_Plantilla> _kDeElite = [
  _Plantilla('Leyenda retirada de la UFA', 'Striking Legendario', 'Excampeón de la UFA. Entrenar con él cambia carreras.', 4,
      [kJab, kCruzado, kGancho, kPatadas, kMovimiento, kDefSub]),
  _Plantilla('Campeón del mundo en activo', 'Elite Absoluta', 'Top 5 del mundo. Viene una semana a tu gimnasio.', 5,
      [kJab, kCruzado, kDerribo, kControlSuelo, kEstrang, kSprawl]),
];

/// Lo que cobra un sparring de [calidad] (el mismo baremo de siempre).
int _precio(int calidad, int azar) => switch (calidad) {
      <= 2 => 1500 + azar % 3 * 350,
      3 => 3500 + azar % 4 * 1000,
      4 => 9000 + azar % 3 * 3000,
      _ => 25000,
    };

/// Hasta qué calidad llega la gente de pago a un gimnasio de [tier].
int _techo(GymTier tier) => switch (tier) {
      GymTier.basico => 3,
      GymTier.medio => 3,
      GymTier.elite => 4,
      GymTier.legendary => 5,
    };

/// Cuántos hay a la vez en un gimnasio de [tier].
int _cuantos(GymTier tier) => switch (tier) {
      GymTier.basico => 3,
      GymTier.medio => 4,
      GymTier.elite => 5,
      GymTier.legendary => 6,
    };

/// Los sparrings de pago que hay en [gimnasio] (de [region] y [tier]) en la
/// tanda [tanda] (cambia cada dos meses: unos se van y llegan otros). Siempre
/// los mismos para el mismo gimnasio y la misma tanda; de menos a más caro.
List<SparringPartner> sparringsDePago({
  required String gimnasio,
  required String region,
  required GymTier tier,
  required int tanda,
  Deporte? deporte,
}) {
  final Random rng = Random(gimnasio.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x3fffffff) ^ (tanda * 7919));
  final int techo = _techo(tier);
  // Quien vive de otro deporte entrena con gente de lo suyo: de lo que más vale
  // en él, y de cualquier región antes que uno que no le enseñe nada.
  if (deporte != null) return _deTuDeporte(deporte, region, techo, _cuantos(tier), rng);
  final List<_Plantilla> pool = [
    for (final p in _kPorRegion[region] ?? _kPorRegion['España']!)
      if (p.calidad <= techo) p,
    if (tier == GymTier.elite || tier == GymTier.legendary)
      for (final p in _kDeElite)
        if (p.calidad <= techo) p,
  ]..shuffle(rng);
  final List<_Plantilla> elegidos = pool.take(min(_cuantos(tier), pool.length)).toList();
  // En los grandes, el mejor de la lista está siempre (es lo que se paga).
  if (tier == GymTier.legendary && !elegidos.any((p) => p.calidad == 5)) {
    elegidos[elegidos.length - 1] = _kDeElite.last;
  }
  final List<SparringPartner> l = [
    for (final p in elegidos)
      SparringPartner(
        name: p.nombre,
        specialty: p.especialidad,
        description: p.descripcion,
        cost: _precio(p.calidad, rng.nextInt(1000)),
        qualityLevel: p.calidad,
        boostedSubSkills: p.habilidades,
      ),
  ]..sort((a, b) => a.cost.compareTo(b.cost));
  return l;
}

List<SparringPartner> _deTuDeporte(Deporte d, String region, int techo, int cuantos, Random rng) {
  final Map<String, double> cuenta = disciplina(d).cuenta;
  double vale(_Plantilla p) => p.habilidades.fold(0.0, (a, h) => a + (cuenta[h] ?? 0)) / p.habilidades.length;
  final double tope = cuenta.entries.where((e) => kSubSkillNames.containsKey(e.key)).fold(0.0, (a, e) => max(a, e.value));
  bool sirve(_Plantilla p) => p.calidad <= techo && !p.especialidad.contains('MMA') && !p.nombre.contains('UFA') && vale(p) >= tope * 0.3;
  final List<_Plantilla> cerca = (_kPorRegion[region] ?? _kPorRegion['España']!).where(sirve).toList()..shuffle(rng);
  final List<_Plantilla> lejos = [
    for (final e in _kPorRegion.entries)
      if (e.key != region && e.key != 'Montañas') ...e.value.where(sirve),
  ]..shuffle(rng);
  return [
    for (final p in [...cerca, ...lejos].take(cuantos))
      SparringPartner(
        name: p.nombre,
        specialty: p.especialidad,
        description: p.descripcion,
        cost: _precio(p.calidad, rng.nextInt(1000)),
        qualityLevel: p.calidad,
        boostedSubSkills: [for (final h in p.habilidades) if (cuenta.containsKey(h)) h],
      ),
  ]..sort((a, b) => a.cost.compareTo(b.cost));
}

/// Los nombres de los que llegan en [ahora] y no estaban en [antes].
List<String> quienLlega(List<SparringPartner> antes, List<SparringPartner> ahora) {
  final Set<String> estaban = {for (final p in antes) p.name};
  return [for (final p in ahora) if (!estaban.contains(p.name)) p.name];
}
