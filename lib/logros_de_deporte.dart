// Los logros de cada deporte que no es MMA. Salen de la ficha de ese deporte
// (combates y títulos), así que valen también para las partidas ya empezadas.
// Cada uno solo tiene los que en su deporte se pueden conseguir.
import 'carrera_deportes.dart';
import 'disciplinas.dart';

class LogroDeDeporte {
  final String id, nombre, desc;
  final bool Function(FichaDeporte f) hecho;
  const LogroDeDeporte(this.id, this.nombre, this.desc, this.hecho);
}

/// Cómo se llama en cada deporte ganar antes del final; null, si no se puede.
(String, String)? _antesDelFinal(Deporte d) {
  final Disciplina x = disciplina(d);
  if (x.ring == null && !x.tapiz!.acciones.any((a) => a.acaba)) return null;
  return switch (d) {
    Deporte.boxeo || Deporte.boxeoAmateur => ('La cuenta de diez', 'Gana un combate antes del último gong.'),
    Deporte.sinGuantes => ('A puño limpio', 'Gana un combate antes del último gong.'),
    Deporte.callejera => ('Sin árbitro que te salve', 'Gana un combate antes de que acabe el tiempo.'),
    Deporte.kickboxing || Deporte.fullContact => ('Sin esperar a la campana', 'Gana un combate antes del último gong.'),
    Deporte.muayThai || Deporte.muayAmateur || Deporte.lethwei => ('Sin jueces', 'Gana un combate antes del último gong.'),
    Deporte.judo => ('Ippon', 'Gana un combate antes de que acabe el tiempo.'),
    Deporte.jiujitsu || Deporte.sinGi || Deporte.soloSumision => ('La palmada', 'Gana rindiendo al rival.'),
    Deporte.libre || Deporte.greco || Deporte.universitaria => ('Espalda en el tapiz', 'Gana por tocado.'),
    _ => ('Victoria total', 'Gana un combate antes de que acabe el tiempo.'),
  };
}

int _mejorRacha(FichaDeporte f) {
  int alta = 0, va = 0;
  for (final c in f.combates) {
    va = c.salio == Salio.gana ? va + 1 : 0;
    if (va > alta) alta = va;
  }
  return alta;
}

int _antes(FichaDeporte f) => f.combates.where((c) => c.salio == Salio.gana && c.antes).length;

/// Los de [d], en el orden en que suelen llegar.
List<LogroDeDeporte> logrosDeDeporte(Deporte d) {
  final Disciplina x = disciplina(d);
  final orgs = kOrgsDeDeporte.where((o) => o.deporte == d).toList();
  final bool torneos = x.formato == Formato.torneo;
  bool hay(NivelDeOrg n) => orgs.any((o) => o.nivel == n);
  bool titulo(FichaDeporte f, bool Function(TituloDeporte t) si) => f.titulos.any((t) => t.puesto1 && si(t));
  bool deNivel(TituloDeporte t, NivelDeOrg n) => orgs.any((o) => o.clave == t.org && o.nivel == n);
  String id(String s) => 'dep.${d.name}.$s';
  final (String, String)? fin = _antesDelFinal(d);
  return [
    LogroDeDeporte(id('primera'), 'El estreno', 'Tu primera victoria en este deporte.', (f) => f.v >= 1),
    if (fin != null) LogroDeDeporte(id('fin'), fin.$1, fin.$2, (f) => _antes(f) >= 1),
    LogroDeDeporte(id('racha5'), 'En racha', '5 victorias seguidas en este deporte.', (f) => _mejorRacha(f) >= 5),
    LogroDeDeporte(id('racha10'), 'Imparable', '10 victorias seguidas en este deporte.', (f) => _mejorRacha(f) >= 10),
    if (torneos) LogroDeDeporte(id('podio'), 'Al podio', 'Tu primera medalla o título.', (f) => f.titulos.isNotEmpty),
    LogroDeDeporte(id('oro'), torneos ? 'El primer oro' : 'El primer cinturón', 'Queda campeón por primera vez.', (f) => titulo(f, (t) => true)),
    LogroDeDeporte(id('veinte'), 'Veterano', '20 combates en este deporte.', (f) => f.total >= 20),
    if (fin != null) LogroDeDeporte(id('fin10'), 'Rematador', '10 victorias antes del final.', (f) => _antes(f) >= 10),
    if (hay(NivelDeOrg.nacional))
      LogroDeDeporte(id('nacional'), 'Campeón nacional', 'Gana un título nacional.', (f) => titulo(f, (t) => deNivel(t, NivelDeOrg.nacional))),
    if (orgs.any((o) => o.continental))
      LogroDeDeporte(id('continental'), 'Campeón continental', 'Gana un título continental.',
          (f) => titulo(f, (t) => orgs.any((o) => o.clave == t.org && o.continental))),
    if (hay(NivelDeOrg.mundial))
      LogroDeDeporte(id('mundial'), 'Campeón del mundo', 'Gana un título mundial.', (f) => titulo(f, (t) => deNivel(t, NivelDeOrg.mundial))),
    if (orgs.any((o) => o.porVeladas))
      LogroDeDeporte(id('defensa'), 'Campeón que defiende', 'Defiende un cinturón.', (f) => f.titulos.any((t) => t.defensas >= 1)),
    if (x.olimpico) LogroDeDeporte(id('juegos'), 'Oro olímpico', 'Gana los Juegos.', (f) => titulo(f, (t) => t.juegos)),
  ];
}
