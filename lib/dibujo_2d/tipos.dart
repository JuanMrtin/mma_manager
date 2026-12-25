// Lo que se dibuja: cada cosa que pasa, con quién la hace y cuánto dura.
part of 'escena.dart';

enum Accion {
  jab(380),
  directo(420),
  gancho(460),
  uppercut(480),
  codo(460),
  rodilla(560),
  patadaBaja(520),
  patadaCuerpo(640),
  patadaAlta(720),
  golpeEnElSuelo(400),
  derribo(1100),
  derriboParado(800),
  intentoDeSumision(1800),
  caida(1500),
  clinch(600),
  separacion(500),
  levantarse(800),
  pase(700),
  finDeLaPelea(2500),
  alSuelo(900),
  /// Aguantarlo contra el tapiz.
  inmovilizacion(1800),
  /// Hacerlo rodar desde arriba.
  volteo(1300),
  /// El de abajo lo da la vuelta y queda encima.
  raspado(1100),
  /// Sacarlo del círculo o de la plataforma.
  empujonFuera(1100),
  /// El árbitro llama la atención.
  amonestacion(900),
  /// Se acabó: uno lo celebra y el otro agacha la cabeza.
  celebracion(2200);

  const Accion(this.ms);

  /// Lo que dura su animación.
  final int ms;
}

enum Zona { cabeza, cuerpo, piernas }

class Suceso {
  const Suceso(this.ms, this.quien, this.accion,
      {this.zona = Zona.cabeza, this.acierta = true, this.posicion = FightState.standing, this.variante, this.lance = -1});

  /// Desde que empieza el tramo.
  final int ms;

  /// 0, tú; 1, el otro.
  final int quien;
  final Accion accion;
  final Zona zona;
  final bool acierta;

  /// La posición en la que ocurre (o a la que lleva).
  final FightState posicion;

  /// Qué derribo, qué llave o si es en giro.
  final int? variante;

  /// La línea del relato que cuenta esto.
  final int lance;

  int get fin => ms + accion.ms;
  int get asalto => 1;
}

/// Cómo se está y cómo se mueve uno en cada deporte.
enum Estilo2D {
  boxeo,
  kick,
  karate,
  taekwondo,
  judo,
  lucha,
  jiujitsu,
  sinKimono;

  static Estilo2D de(Deporte d) => switch (d) {
        Deporte.boxeo || Deporte.boxeoAmateur || Deporte.sinGuantes => boxeo,
        Deporte.kickboxing || Deporte.muayThai || Deporte.muayAmateur || Deporte.lethwei || Deporte.sanda || Deporte.fullContact => kick,
        Deporte.karate => karate,
        Deporte.taekwondo => taekwondo,
        Deporte.judo || Deporte.sambo || Deporte.combatSambo => judo,
        Deporte.libre || Deporte.greco || Deporte.universitaria => lucha,
        Deporte.jiujitsu => jiujitsu,
        Deporte.sinGi || Deporte.soloSumision || Deporte.combateDeSuelo => sinKimono,
      };

  /// Se pelea agarrando: no hay guardia de golpeo.
  bool get agarra => index >= judo.index;

  /// Dónde se ve cada deporte.
  static LugarDelVideo lugarDe(Deporte d) => switch (d) {
        Deporte.sinGuantes || Deporte.lethwei => LugarDelVideo.ringSinGuantes,
        Deporte.boxeo || Deporte.boxeoAmateur || Deporte.kickboxing || Deporte.muayThai || Deporte.muayAmateur || Deporte.fullContact => LugarDelVideo.ring,
        _ => LugarDelVideo.tapiz,
      };
}

const Color _blancoDeKimono = Color(0xFFE9E4DA), _azulDeKimono = Color(0xFF2F5C9E);

/// La ropa de cada deporte. [azul] es la segunda esquina.
/// Como en la competición: tú en la esquina roja y el otro en la azul.
const Color _esquinaRoja = Color(0xFFC0342B), _esquinaAzul = Color(0xFF2A62C4);

void _vestir(_Aspecto a, Deporte d, Color esquina, {required bool azul}) {
  final Color oscuro = Color.lerp(esquina, const Color(0xFF15110F), 0.45)!;
  final Color kimono = azul ? _azulDeKimono : _blancoDeKimono;
  switch (d) {
    case Deporte.boxeo || Deporte.kickboxing || Deporte.muayThai:
      a.manos = 1;
    case Deporte.sinGuantes || Deporte.lethwei:
      a.manos = 1;
    case Deporte.boxeoAmateur || Deporte.muayAmateur:
      a.manos = 1;
      a.ropaTronco = esquina;
    case Deporte.sanda:
      a.manos = 1;
      a.ropaTronco = oscuro;
      a.peto = esquina;
    case Deporte.fullContact:
      a.manos = 1;
      a.ropaPiernas = esquina;
    case Deporte.karate:
      a.manos = 0;
      a.ropaTronco = a.ropaBrazos = a.ropaPiernas = _blancoDeKimono;
      a.cinturon = esquina;
    case Deporte.taekwondo:
      a.manos = null;
      a.ropaTronco = a.ropaBrazos = a.ropaPiernas = _blancoDeKimono;
      a.peto = esquina;
      a.cinturon = const Color(0xFF15110F);
    case Deporte.judo || Deporte.jiujitsu:
      a.manos = null;
      a.ropaTronco = a.ropaBrazos = a.ropaPiernas = kimono;
      a.cinturon = const Color(0xFF15110F);
    case Deporte.sambo || Deporte.combatSambo:
      a.manos = d == Deporte.combatSambo ? 0 : null;
      a.ropaTronco = a.ropaBrazos = azul ? _azulDeKimono : const Color(0xFFB02A22);
      a.cinturon = const Color(0xFF15110F);
    case Deporte.libre || Deporte.greco || Deporte.universitaria:
      a.manos = null;
      a.ropaTronco = esquina;
    case Deporte.sinGi || Deporte.soloSumision || Deporte.combateDeSuelo:
      a.manos = null;
      a.ropaTronco = a.ropaBrazos = oscuro;
  }
}

/// De una técnica del reglamento (lib/disciplinas.dart) a lo que se dibuja.
({Accion accion, Zona zona, int? variante, FightState? acabaEn}) dibujoDe(String tecnica) {
  final String t = tecnica.toLowerCase();
  bool hay(String s) => t.contains(s);
  ({Accion accion, Zona zona, int? variante, FightState? acabaEn}) r(Accion a, {Zona zona = Zona.cabeza, int? v, FightState? en}) =>
      (accion: a, zona: zona, variante: v, acabaEn: en);
  final Zona zona = hay('cuerpo') || hay('costado') || hay('peto') || hay('dobla')
      ? Zona.cuerpo
      : hay('baja')
          ? Zona.piernas
          : Zona.cabeza;
  if (hay('no se levanta')) return r(Accion.finDeLaPelea);
  if (hay('contar') || hay('lo tumba') || hay('barrido') || hay('lo sienta') && !hay('barrido')) {
    if (hay('barrido')) return r(Accion.derribo, v: 3, en: FightState.groundSideControl);
    return r(Accion.caida);
  }
  if (hay('estrangulación por la espalda')) return r(Accion.intentoDeSumision, v: 0);
  if (hay('guillotina')) return r(Accion.intentoDeSumision, v: 6);
  if (hay('solapa')) return r(Accion.intentoDeSumision, v: 2);
  if (hay('estrangulación')) return r(Accion.intentoDeSumision, v: 4);
  if (hay('talón') || hay('pierna') && hay('llave')) return r(Accion.intentoDeSumision, v: 7);
  if (hay('llave')) return r(Accion.intentoDeSumision, v: 1);
  if (hay('tapiz') || hay('inmovilización') || hay('control') || hay('minuto') || hay('rodilla en el vientre') || hay('montada')) {
    return r(Accion.inmovilizacion, v: hay('montada') ? 1 : hay('rodilla') ? 2 : 0, en: hay('montada') ? FightState.groundMount : FightState.groundSideControl);
  }
  if (hay('espalda con los ganchos')) return r(Accion.pase, en: FightState.groundBack);
  if (hay('pase de guardia') && !hay('derribo')) return r(Accion.pase, en: FightState.groundSideControl);
  if (hay('tirón a guardia') || hay('raspado') || hay('inversión') || hay('escapada')) return r(Accion.raspado, en: hay('escapada') ? null : FightState.groundGuard);
  if (hay('volteo')) return r(Accion.volteo, en: FightState.groundBack);
  if (hay('saca')) return r(Accion.empujonFuera);
  if (hay('pasividad')) return r(Accion.amonestacion);
  if (hay('seoi')) return r(Accion.derribo, v: 2, en: FightState.groundSideControl);
  if (hay('uchi') || hay('de cuatro')) return r(Accion.derribo, v: 6, en: FightState.groundSideControl);
  if (hay('osoto') || hay('una pierna') || hay('agarrando la pierna')) return r(Accion.derribo, v: 5, en: FightState.groundGuard);
  if (hay('suplex') || hay('sobre la espalda') || hay('perfecta')) return r(Accion.derribo, v: 4, en: FightState.groundSideControl);
  if (hay('dos piernas') || hay('entrada a las piernas')) return r(Accion.derribo, v: 1, en: FightState.groundGuard);
  if (hay('derribo') || hay('proyección') || hay('desequilibrio')) return r(Accion.derribo, v: 0, en: FightState.groundGuard);
  // En giro y de lado, cada una con su gesto: al cuerpo no sube la pierna.
  if (hay('giro')) return r(zona == Zona.cuerpo ? Accion.patadaCuerpo : Accion.patadaAlta, v: 1, zona: zona);
  if (hay('patada lateral')) return r(Accion.patadaCuerpo, v: 2, zona: Zona.cuerpo);
  if (hay('patada')) {
    return r(zona == Zona.piernas ? Accion.patadaBaja : zona == Zona.cuerpo ? Accion.patadaCuerpo : Accion.patadaAlta, zona: zona);
  }
  if (hay('rodilla')) return r(Accion.rodilla, zona: zona);
  if (hay('codo')) return r(Accion.codo);
  if (hay('gancho')) return r(Accion.gancho, zona: zona);
  if (hay('jab')) return r(Accion.jab);
  if (hay('desde arriba') || hay('palmas')) return r(Accion.golpeEnElSuelo);
  if (hay('combinación')) return r(Accion.gancho, v: 2);
  if (hay('empujón')) return r(Accion.empujonFuera);
  if (hay('puño') || hay('directo') || hay('golpe')) return r(Accion.directo, zona: zona);
  return r(Accion.derriboParado);
}
