// Lo que se dibuja: cada cosa que pasa, con quién la hace y cuánto dura.
part of 'escena.dart';

enum Accion {
  jab(440),
  directo(480),
  gancho(520),
  uppercut(540),
  codo(520),
  rodilla(640),
  patadaBaja(600),
  patadaCuerpo(720),
  patadaAlta(800),
  golpeEnElSuelo(450),
  derribo(2200),
  derriboParado(2400),
  intentoDeSumision(2100),
  caida(1500),
  clinch(1000),
  separacion(800),
  levantarse(1600),
  pase(1300),
  finDeLaPelea(4200),
  alSuelo(900),
  /// Aguantarlo contra el tapiz.
  inmovilizacion(1800),
  /// Hacerlo rodar desde arriba.
  volteo(1500),
  /// El de abajo lo da la vuelta y queda encima.
  raspado(1650),
  /// Sacarlo del círculo o de la plataforma.
  empujonFuera(1100),
  /// El árbitro llama la atención.
  amonestacion(2200),
  /// Se acabó: uno lo celebra y el otro agacha la cabeza.
  celebracion(4600),
  /// Antes de empezar, como se saluda en cada deporte.
  saludo(1500);

  const Accion(this.ms);

  /// Lo que dura su animación.
  final int ms;

  /// En qué parte de la animación pasa lo que cuenta: el impacto, la caída.
  /// Ahí es cuando sube el marcador.
  double get momento => switch (this) {
        jab || directo || gancho || uppercut || codo || rodilla => 0.52,
        patadaBaja || patadaCuerpo || patadaAlta || golpeEnElSuelo => 0.52,
        derribo => 0.72,
        caida => 0.14,
        derriboParado => 0.6,
        alSuelo || raspado => 0.65,
        pase || volteo => 0.6,
        empujonFuera => 0.8,
        intentoDeSumision => 0.45,
        inmovilizacion => 0.25,
        _ => 0.0,
      };
}

/// Lo que sube en el marcador, para quien lo hace, cuando se ve.
class Suma {
  const Suma({this.golpes = 0, this.limpios = 0, this.derribos = 0, this.caidas = 0, this.delOtro = false});
  final int golpes, limpios, derribos, caidas;

  /// Del que lo recibe (la rodilla al que entra a las piernas).
  final bool delOtro;

  Suma operator +(Suma o) => Suma(
      golpes: golpes + o.golpes,
      limpios: limpios + o.limpios,
      derribos: derribos + o.derribos,
      caidas: caidas + o.caidas);
}

enum Zona { cabeza, cuerpo, piernas }

class Suceso {
  const Suceso(this.ms, this.quien, this.accion,
      {this.zona = Zona.cabeza,
      this.acierta = true,
      this.posicion = FightState.standing,
      this.variante,
      this.lance = -1,
      this.ritmo = 1,
      this.flojo = false,
      this.suma,
      this.gesto});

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

  /// Más deprisa dentro de una combinación (menos de 1).
  final double ritmo;

  /// Un golpe corto, que puntúa poco: sin apenas reacción.
  final bool flojo;

  final Suma? suma;

  /// El movimiento propio de la frase que lo cuenta, si lo tiene.
  final Gesto? gesto;

  /// El gesto, si es el de este suceso: el final de la pelea lo lleva solo
  /// para saber cómo acaba el que pierde.
  Gesto? get _propio => gesto?.accion == accion ? gesto : null;

  int get dura => ((_propio?.ms ?? accion.ms) * ritmo).round();

  /// En qué parte de la animación pasa lo que cuenta.
  double get momento =>
      _propio?.momento ?? (accion == Accion.finDeLaPelea && (variante ?? 0) >= 5 ? 0.06 : accion.momento);
  int get fin => ms + dura;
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
        Deporte.kickboxing || Deporte.muayThai || Deporte.muayAmateur || Deporte.lethwei || Deporte.sanda || Deporte.fullContact || Deporte.callejera => kick,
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
        Deporte.callejera => LugarDelVideo.jaula,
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
    case Deporte.boxeo:
      a.manos = 1;
      a.calzado = const Color(0xFF1E1C22);
    case Deporte.kickboxing || Deporte.muayThai:
      a.manos = 1;
    case Deporte.sinGuantes:
      a.manos = 1;
      a.calzado = const Color(0xFF1E1C22);
    case Deporte.lethwei || Deporte.callejera:
      a.manos = 1;
    case Deporte.boxeoAmateur || Deporte.muayAmateur:
      a.manos = 1;
      a.ropaTronco = esquina;
      // El muay amateur pelea con casco; el boxeo de élite, ya no.
      if (d == Deporte.muayAmateur) a.casco = esquina;
      if (d == Deporte.boxeoAmateur) a.calzado = const Color(0xFF1E1C22);
    case Deporte.sanda:
      a.casco = esquina;
      a.manos = 1;
      a.ropaTronco = oscuro;
      a.peto = esquina;
    case Deporte.fullContact:
      a.manos = 1;
      a.ropaPiernas = esquina;
    case Deporte.karate:
      a.manos = 0;
      a.ropaTronco = a.ropaBrazos = a.ropaPiernas = _blancoDeKimono;
      a.cinturon = a.manopla = a.espinillera = esquina;
    case Deporte.taekwondo:
      a.casco = esquina;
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
      a.calzado = oscuro;
    case Deporte.libre || Deporte.greco || Deporte.universitaria:
      a.manos = null;
      a.ropaTronco = esquina;
      a.calzado = oscuro;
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
  if (hay('contar') || hay('lo tumba') || hay('barrido') || hay('lo sienta')) {
    if (hay('barrido')) return r(Accion.derribo, v: 3, en: FightState.groundSideControl);
    return r(Accion.caida);
  }
  if (hay('estrangulación por la espalda')) return r(Accion.intentoDeSumision, v: 0);
  if (hay('guillotina')) return r(Accion.intentoDeSumision, v: 6);
  if (hay('solapa')) return r(Accion.intentoDeSumision, v: 8);
  if (hay('estrangulación')) return r(Accion.intentoDeSumision, v: 4);
  if (hay('talón')) return r(Accion.intentoDeSumision, v: 9);
  if (hay('pierna') && hay('llave')) return r(Accion.intentoDeSumision, v: 7);
  if (hay('llave')) return r(Accion.intentoDeSumision, v: 1);
  // Cada manera de aguantarlo en el tapiz tiene la suya: clavarle la espalda
  // (con el árbitro dando la palmada), la montada, la rodilla, el agarre de
  // judo y el control por detrás.
  if (hay('pegada al tapiz')) return r(Accion.inmovilizacion, v: 3, en: FightState.groundMount);
  if (hay('montada')) return r(Accion.inmovilizacion, v: 1, en: FightState.groundMount);
  if (hay('rodilla en el vientre')) return r(Accion.inmovilizacion, v: 2, en: FightState.groundSideControl);
  if (hay('minuto')) return r(Accion.inmovilizacion, v: 6, en: FightState.groundBack);
  if (hay('control')) return r(Accion.inmovilizacion, v: 5, en: FightState.groundBack);
  if (hay('inmovilización')) return r(Accion.inmovilizacion, v: 4, en: FightState.groundSideControl);
  if (hay('espalda con los ganchos')) return r(Accion.pase, en: FightState.groundBack);
  if (hay('pase de guardia') && !hay('derribo')) return r(Accion.pase, en: FightState.groundSideControl);
  if (hay('tirón a guardia')) return r(Accion.raspado, v: 3, en: FightState.groundGuard);
  if (hay('inversión')) return r(Accion.raspado, v: 1, en: FightState.groundBack);
  if (hay('escapada')) return r(Accion.raspado, v: 2);
  if (hay('raspado')) return r(Accion.raspado, en: FightState.groundGuard);
  if (hay('volteo')) return r(Accion.volteo, v: hay('cadena') ? 1 : 0, en: FightState.groundBack);
  if (hay('paso atrás')) return r(Accion.empujonFuera, v: 1);
  if (hay('plataforma')) return r(Accion.empujonFuera, v: 2);
  if (hay('saca')) return r(Accion.empujonFuera);
  if (hay('pasividad')) return r(Accion.amonestacion);
  if (hay('seoi')) return r(Accion.derribo, v: 2, en: FightState.groundSideControl);
  // La que acaba el combate: lo lanza y se queda de pie.
  if (hay('sin caer')) return r(Accion.derribo, v: 9);
  if (hay('uchi')) return r(Accion.derribo, v: 8, en: FightState.groundSideControl);
  if (hay('de cuatro')) return r(Accion.derribo, v: 6, en: FightState.groundSideControl);
  if (hay('osoto')) return r(Accion.derribo, v: 7, en: FightState.groundSideControl);
  if (hay('una pierna') || hay('agarrando la pierna')) return r(Accion.derribo, v: 5, en: FightState.groundGuard);
  if (hay('de los de cinco')) return r(Accion.derribo, v: 10, en: FightState.groundSideControl);
  if (hay('suplex') || hay('sobre la espalda')) return r(Accion.derribo, v: 4, en: FightState.groundSideControl);
  if (hay('agarre al cuerpo')) return r(Accion.derribo, v: 11, en: FightState.groundGuard);
  if (hay('pasando la guardia')) return r(Accion.derribo, v: 12, en: FightState.groundSideControl);
  if (hay('desequilibrio')) return r(Accion.derribo, v: 13, en: FightState.groundSideControl);
  if (hay('dos piernas') || hay('entrada a las piernas')) return r(Accion.derribo, v: 1, en: FightState.groundGuard);
  if (hay('derribo') || hay('proyección')) return r(Accion.derribo, v: 0, en: FightState.groundGuard);
  // En giro y de lado, cada una con su gesto: al cuerpo no sube la pierna.
  if (hay('giro')) return r(zona == Zona.cuerpo ? Accion.patadaCuerpo : Accion.patadaAlta, v: 1, zona: zona);
  if (hay('patada lateral')) return r(Accion.patadaCuerpo, v: 2, zona: Zona.cuerpo);
  if (hay('patada')) {
    return r(zona == Zona.piernas ? Accion.patadaBaja : zona == Zona.cuerpo ? Accion.patadaCuerpo : Accion.patadaAlta, zona: zona);
  }
  if (hay('rodilla')) return r(Accion.rodilla, v: hay('dobla') ? 5 : null, zona: zona);
  if (hay('codo')) return r(Accion.codo);
  if (hay('gancho')) return r(Accion.gancho, zona: zona);
  if (hay('jab')) return r(Accion.jab);
  if (hay('palmas que obligan')) return r(Accion.golpeEnElSuelo, v: 6);
  if (hay('desde arriba') || hay('palmas')) return r(Accion.golpeEnElSuelo);
  if (hay('combinación de manos')) return r(Accion.gancho, v: 7);
  if (hay('combinación limpia')) return r(Accion.gancho, v: 8);
  if (hay('combinación')) return r(Accion.gancho, v: 2);
  if (hay('nadie ve salir')) return r(Accion.directo, v: 3, zona: zona);
  if (hay('a la contra')) return r(Accion.directo, v: 4, zona: zona);
  if (hay('empujón')) return r(Accion.empujonFuera);
  if (hay('puño') || hay('directo') || hay('golpe')) return r(Accion.directo, zona: zona);
  return r(Accion.derriboParado);
}
