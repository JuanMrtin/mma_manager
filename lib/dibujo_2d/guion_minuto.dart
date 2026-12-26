// La pelea entera en 2D de MMA y de los deportes de ring: de lo que cuenta el
// motor en un minuto a lo que se dibuja. No decide nada: solo enseña lo que ya
// ha pasado. Viene del guion del online (lib/online/guion_pelea.dart).
part of 'escena.dart';

/// Un tramo que dibujar: cada uno con su número, para saber cuándo cambia, y
/// cómo están al empezarlo.
class Tramo {
  const Tramo(this.n, this.sucesos, {this.posicion = FightState.standing, this.arriba = 0});
  final int n;
  final List<Suceso> sucesos;
  final FightState posicion;

  /// En el suelo, quién está encima: 0 tú, 1 el otro.
  final int arriba;
}

/// Los contadores del motor en un momento, para restar los de antes de un
/// minuto. Las listas van por lado (0 eres tú).
class CuentasDePelea {
  CuentasDePelea.de(FightEngine e)
      : golpes = [e.sigStrikesA, e.sigStrikesB],
        lanzados = [e.sigLanzadosA, e.sigLanzadosB],
        zonas = [List<int>.of(e.zonasA), List<int>.of(e.zonasB)],
        intentos = [e.derribosIntentadosA, e.derribosIntentadosB],
        derribos = [e.takedownsA, e.takedownsB],
        llaves = [e.subAttemptsA, e.subAttemptsB],
        caidas = [e.knockdownsA, e.knockdownsB],
        faltas = e.faltas.length,
        estado = e.currentState,
        mandaA = e.aHasInitiative,
        asalto = e.currentRound,
        minuto = e.currentMinute;

  CuentasDePelea({
    this.golpes = const [0, 0],
    this.lanzados = const [0, 0],
    this.zonas = const [
      [0, 0, 0],
      [0, 0, 0]
    ],
    this.intentos = const [0, 0],
    this.derribos = const [0, 0],
    this.llaves = const [0, 0],
    this.caidas = const [0, 0],
    this.faltas = 0,
    this.estado = FightState.standing,
    this.mandaA = true,
    this.asalto = 1,
    this.minuto = 1,
  });

  final List<int> golpes, lanzados, intentos, derribos, llaves, caidas;
  final List<List<int>> zonas;
  final int faltas, asalto, minuto;
  final FightState estado;
  final bool mandaA;
}

/// Cómo acaba la pelea, si acaba en este minuto.
class FinDeLaPelea2D {
  const FinDeLaPelea2D({required this.gana, this.porGolpe = false, this.porLlave = false, this.cae = false, this.arma});

  /// Lo que dice el motor que ha pasado; [ganaA] null, sin ganador.
  factory FinDeLaPelea2D.del(String metodo, bool? ganaA, ArmaDeFinal? arma) {
    final bool aLosPuntos = metodo == 'DEC' || metodo == 'DRAW' || metodo == 'NC';
    final bool llave = metodo == 'SUB';
    // Toalla, cortes, lesión o descalificación paran la pelea sin golpe final.
    final bool golpe = metodo == 'KO' || metodo == 'TKO';
    return FinDeLaPelea2D(
      gana: aLosPuntos || ganaA == null ? null : (ganaA ? 0 : 1),
      porGolpe: golpe,
      porLlave: llave,
      cae: metodo == 'KO',
      arma: arma,
    );
  }

  /// 0 tú, 1 el otro; null, a los puntos o sin ganador: no se celebra nada,
  /// que las tarjetas aún no se han leído.
  final int? gana;

  /// [cae]: se queda en la lona (un KO); si no, lo para el árbitro de pie.
  final bool porGolpe, porLlave, cae;
  final ArmaDeFinal? arma;
}

/// Lo que se puede hacer en cada deporte al pegar. Null es MMA.
class _Armas {
  const _Armas({this.patadas = true, this.bajas = true, this.rodillas = true, this.codos = true, this.cabeza = false, this.clinch = true, this.suelo = false});
  final bool patadas, bajas, rodillas, codos, cabeza, clinch, suelo;

  static _Armas de(Deporte? d) => switch (d) {
        null => const _Armas(suelo: true),
        Deporte.boxeo || Deporte.boxeoAmateur || Deporte.sinGuantes => const _Armas(patadas: false, bajas: false, rodillas: false, codos: false),
        Deporte.fullContact => const _Armas(bajas: false, rodillas: false, codos: false, clinch: false),
        Deporte.kickboxing => const _Armas(codos: false),
        Deporte.muayAmateur => const _Armas(),
        Deporte.lethwei => const _Armas(cabeza: true),
        Deporte.sanda => const _Armas(rodillas: false, codos: false),
        _ => const _Armas(),
      };
}

/// Cuántos golpes se enseñan como mucho en un minuto: si hay más, los que
/// quepan, repartidos como fueron.
const int kGolpesDibujadosPorMinuto = 14;

/// Un minuto nunca dura en pantalla menos que esto: entre golpe y golpe se
/// miden, se amagan y se mueven.
const int kMsMinimoDelMinuto = 6500;

const int _msDeRespiro2D = 90;

bool _enElSueloDe(FightState s) => s != FightState.standing && s != FightState.clinch;

(Accion, int?) _golpeDe(Zona zona, FightState posicion, _Armas armas, Random r) {
  if (_enElSueloDe(posicion)) return (Accion.golpeEnElSuelo, null);
  if (posicion == FightState.clinch && armas.clinch) {
    if (armas.cabeza && zona == Zona.cabeza && r.nextInt(4) == 0) return (Accion.codo, 6);
    if (zona != Zona.cabeza && armas.rodillas) return (Accion.rodilla, null);
    if (zona == Zona.cabeza && armas.codos && r.nextBool()) return (Accion.codo, null);
    return (r.nextBool() ? Accion.uppercut : Accion.gancho, null);
  }
  final int d = r.nextInt(10);
  switch (zona) {
    case Zona.piernas when armas.bajas:
      return (Accion.patadaBaja, null);
    case Zona.cuerpo || Zona.piernas:
      if (armas.patadas && d < 3) return (Accion.patadaCuerpo, null);
      if (armas.rodillas && d == 3) return (Accion.rodilla, null);
      return (d < 7 ? Accion.gancho : Accion.directo, null);
    case Zona.cabeza:
      if (armas.patadas && d == 0) return (Accion.patadaAlta, null);
      if (armas.cabeza && d == 1) return (Accion.codo, 6);
      if (armas.codos && d == 2) return (Accion.codo, null);
      return (const [Accion.jab, Accion.directo, Accion.gancho, Accion.uppercut][r.nextInt(4)], null);
  }
}

typedef _Paso2D = ({int quien, Accion accion, Zona zona, bool acierta, FightState posicion, int? variante});

int? _llaveDelArma(ArmaDeFinal? a) => switch (a) {
      ArmaDeFinal.mataleon => 0,
      ArmaDeFinal.armbar => 1,
      ArmaDeFinal.triangulo => 4,
      ArmaDeFinal.guillotina => 6,
      _ => 5,
    };

(Accion, Zona, int?) _remate(ArmaDeFinal? a, FightState p, _Armas armas) => switch (a) {
      ArmaDeFinal.cruzado => (Accion.directo, Zona.cabeza, null),
      ArmaDeFinal.gancho => (Accion.gancho, Zona.cabeza, null),
      ArmaDeFinal.higado => (Accion.gancho, Zona.cuerpo, null),
      ArmaDeFinal.uppercut => (Accion.uppercut, Zona.cabeza, null),
      ArmaDeFinal.patadaAlta when armas.patadas => (Accion.patadaAlta, Zona.cabeza, null),
      ArmaDeFinal.patadaBaja when armas.bajas => (Accion.patadaBaja, Zona.piernas, null),
      ArmaDeFinal.rodilla when armas.rodillas => (Accion.rodilla, Zona.cabeza, null),
      ArmaDeFinal.codo when armas.codos => (Accion.codo, Zona.cabeza, null),
      _ => (_enElSueloDe(p) ? Accion.golpeEnElSuelo : Accion.directo, Zona.cabeza, null),
    };

/// El guion de un minuto: de [antes] a [despues]. [deporte] null es MMA.
Tramo guionDelMinuto({
  required int n,
  required CuentasDePelea antes,
  required CuentasDePelea despues,
  Deporte? deporte,
  FinDeLaPelea2D? fin,
  int? amonestado,
  required int semilla,
}) {
  final Random r = Random(semilla);
  final _Armas armas = _Armas.de(deporte);
  // En el ring no hay suelo: lo que diga el motor de más, de pie.
  FightState sitio(FightState s) => !armas.suelo && _enElSueloDe(s)
      ? FightState.standing
      : (!armas.clinch && s == FightState.clinch ? FightState.standing : s);
  // Cada asalto empieza de pie.
  final FightState empieza = sitio(antes.minuto == 1 ? FightState.standing : antes.estado);
  final FightState acaba = sitio(despues.estado);
  int dif(List<int> a, List<int> b, int q) => max(0, b[q] - a[q]);

  final List<int> golpes = [for (int q = 0; q < 2; q++) dif(antes.golpes, despues.golpes, q)];
  final List<int> fallados = [
    for (int q = 0; q < 2; q++) max(0, dif(antes.lanzados, despues.lanzados, q) - golpes[q]),
  ];
  final List<int> derribos = [for (int q = 0; q < 2; q++) armas.suelo ? dif(antes.derribos, despues.derribos, q) : 0];
  final List<int> parados = [
    for (int q = 0; q < 2; q++) armas.suelo ? max(0, dif(antes.intentos, despues.intentos, q) - derribos[q]) : 0,
  ];
  final List<int> llaves = [for (int q = 0; q < 2; q++) armas.suelo ? dif(antes.llaves, despues.llaves, q) : 0];
  final List<int> caidas = [for (int q = 0; q < 2; q++) dif(antes.caidas, despues.caidas, q)];
  // La caída (o la llave) con la que se acaba se ve en el remate.
  final int? gana = fin?.gana;
  if (gana != null && fin!.porGolpe && caidas[gana] > 0) caidas[gana]--;
  if (gana != null && fin!.porLlave && llaves[gana] > 0) llaves[gana]--;

  _Paso2D paso(int q, Accion a, FightState p, {bool acierta = true, Zona zona = Zona.cabeza, int? variante}) =>
      (quien: q, accion: a, zona: zona, acierta: acierta, posicion: p, variante: variante);

  final int total = golpes[0] + golpes[1] + fallados[0] + fallados[1];
  final List<int> cupo = [
    for (int q = 0; q < 2; q++)
      total <= kGolpesDibujadosPorMinuto
          ? golpes[q] + fallados[q]
          : ((golpes[q] + fallados[q]) * kGolpesDibujadosPorMinuto / total).round(),
  ];

  List<_Paso2D> golpesDe(int q, FightState en, int n) {
    final int suyos = golpes[q] + fallados[q];
    if (suyos == 0 || n <= 0) return const [];
    final int enseno = min(suyos, n);
    final int entran = golpes[q] == 0 ? 0 : max(1, (golpes[q] * enseno / suyos).round());
    final List<Zona> zonas = [
      for (final z in Zona.values) ...List<Zona>.filled(max(0, despues.zonas[q][z.index] - antes.zonas[q][z.index]), z),
    ]..shuffle(r);
    return [
      for (int i = 0; i < enseno; i++)
        () {
          final bool acierta = i < entran;
          Zona zona = acierta && i < zonas.length ? zonas[i] : Zona.cabeza;
          if (zona == Zona.piernas && !armas.bajas) zona = Zona.cuerpo;
          final (Accion a, int? v) = _golpeDe(zona, en, armas, r);
          return paso(q, a, en, acierta: acierta, zona: zona, variante: v);
        }(),
    ];
  }

  final bool cambia = empieza != acaba || derribos[0] + derribos[1] > 0;
  List<_Paso2D> tanda(FightState en, int parte) => [
        for (int q = 0; q < 2; q++) ...golpesDe(q, en, cambia ? (cupo[q] + parte) ~/ 2 : cupo[q]),
      ]..shuffle(r);

  FightState p = empieza;
  final int empiezaArriba = antes.mandaA ? 0 : 1;
  int arriba = empiezaArriba;
  final List<_Paso2D> pasos = [...tanda(p, 1)];
  for (int q = 0; q < 2; q++) {
    for (int i = 0; i < min(2, parados[q]); i++) {
      pasos.add(paso(q, Accion.derriboParado, p, acierta: false));
    }
  }
  final int manda = despues.mandaA ? 0 : 1;
  // Las caídas son de pie: antes de que nadie lleve a nadie al suelo.
  for (int q = 0; q < 2; q++) {
    for (int i = 0; i < min(2, caidas[q]); i++) {
      if (_enElSueloDe(p)) pasos.add(paso(1 - q, Accion.levantarse, p = FightState.standing));
      pasos.add(paso(q, Accion.caida, p));
      // En la MMA se le puede ir encima; en el ring se levanta solo.
      p = FightState.standing;
    }
  }
  for (int q = 0; q < 2; q++) {
    if (derribos[q] > 0) {
      if (_enElSueloDe(p)) pasos.add(paso(1 - q, Accion.levantarse, p = FightState.standing));
      pasos.add(paso(q, Accion.derribo, p = FightState.groundGuard));
      arriba = q;
    }
  }
  if (p != acaba) {
    if (_enElSueloDe(p) && !_enElSueloDe(acaba)) {
      pasos.add(paso(manda, Accion.levantarse, FightState.standing));
      if (acaba == FightState.clinch) pasos.add(paso(manda, Accion.clinch, acaba));
    } else if (!_enElSueloDe(p) && _enElSueloDe(acaba)) {
      pasos.add(paso(manda, Accion.alSuelo, acaba));
      arriba = manda;
    } else if (_enElSueloDe(p)) {
      pasos.add(paso(manda, Accion.pase, acaba));
    } else {
      pasos.add(paso(manda, acaba == FightState.clinch ? Accion.clinch : Accion.separacion, acaba));
    }
    p = acaba;
  }
  // En el suelo manda el otro: lo ha raspado.
  if (_enElSueloDe(p) && arriba != manda) {
    pasos.add(paso(manda, Accion.raspado, p));
    arriba = manda;
  }
  for (int q = 0; q < 2; q++) {
    for (int i = 0; i < min(2, llaves[q]); i++) {
      pasos.add(paso(q, Accion.intentoDeSumision, p));
    }
  }
  if (cambia) pasos.addAll(tanda(p, 0));
  if (amonestado != null) pasos.add(paso(amonestado, Accion.amonestacion, p));

  // Cómo acaba.
  if (fin != null && gana != null) {
    if (fin.porLlave) {
      pasos.add(paso(gana, Accion.intentoDeSumision, p, variante: _llaveDelArma(fin.arma)));
    } else if (fin.porGolpe) {
      // Para acabarlo desde el suelo hay que estar encima.
      if (_enElSueloDe(p) && arriba != gana) pasos.add(paso(gana, Accion.raspado, p));
      final (Accion a, Zona z, int? v) = _remate(fin.arma, p, armas);
      // No es un golpe suelto. En el suelo, los que hacen falta; de pie, si no
      // lo tumba, la ráfaga que obliga al árbitro a meterse.
      if (!_enElSueloDe(p) && !fin.cae) {
        final (Accion a1, int? v1) = _golpeDe(Zona.cuerpo, p, armas, r);
        final (Accion a2, int? v2) = _golpeDe(Zona.cabeza, p, armas, r);
        pasos.add(paso(gana, a1, p, zona: Zona.cuerpo, variante: v1));
        pasos.add(paso(gana, a2, p, variante: v2));
      }
      for (int i = 0; i < (_enElSueloDe(p) ? 4 : 1); i++) {
        pasos.add(paso(gana, a, p, zona: z, variante: v));
      }
    } else {
      // Lo paran el médico, la esquina o las reglas: sin golpe final, el árbitro
      // se mete con quien no sigue.
      pasos.add(paso(1 - gana, Accion.amonestacion, p));
    }
  }

  final int ocupado = pasos.fold(0, (s, x) => s + x.accion.ms + _msDeRespiro2D);
  final int sobra = max(0, kMsMinimoDelMinuto - ocupado);
  final int hueco = pasos.isEmpty ? 0 : sobra ~/ pasos.length;
  final List<Suceso> guion = [];
  int ms = 0;
  if (antes.asalto == 1 && antes.minuto == 1) {
    guion.add(Suceso(ms, 0, Accion.saludo));
    ms += Accion.saludo.ms + _msDeRespiro2D;
  }
  if (pasos.isEmpty) {
    guion.add(Suceso(ms + kMsMinimoDelMinuto ~/ 2, manda, Accion.separacion, posicion: p));
    ms += kMsMinimoDelMinuto;
  }
  for (final x in pasos) {
    ms += hueco;
    guion.add(Suceso(ms, x.quien, x.accion, zona: x.zona, acierta: x.acierta, posicion: x.posicion, variante: x.variante));
    ms += x.accion.ms + _msDeRespiro2D;
  }
  if (fin != null) {
    if (gana != null) {
      // Solo un KO de pie tira al otro; en el suelo o parada, se celebra.
      final bool tira = fin.porLlave || (fin.porGolpe && fin.cae && !_enElSueloDe(p));
      guion.add(Suceso(ms, gana, tira ? Accion.finDeLaPelea : Accion.celebracion, posicion: p));
    } else {
      guion.add(Suceso(ms, manda, Accion.separacion, posicion: FightState.standing));
    }
  }
  return Tramo(n, guion, posicion: empieza, arriba: empiezaArriba);
}
