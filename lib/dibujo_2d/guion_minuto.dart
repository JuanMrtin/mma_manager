// La pelea entera en 2D de MMA y de los deportes de ring: de lo que cuenta el
// motor en un minuto a lo que se dibuja. No decide nada: solo enseña lo que ya
// ha pasado. Viene del guion del online (lib/online/guion_pelea.dart).
part of 'escena.dart';

/// Un tramo que dibujar: cada uno con su número, para saber cuándo cambia, y
/// cómo están al empezarlo.
class Tramo {
  const Tramo(this.n, this.sucesos,
      {this.posicion = FightState.standing,
      this.arriba = 0,
      this.nuevoAsalto = false,
      this.planes = kSinPlan,
      this.mandos = kIgualados});

  /// Lo que intenta cada uno este minuto (0 eres tú): se le ve intentarlo.
  final List<Tactic> planes;

  /// Cuánto puede imponerlo cada uno (0,5 igualados).
  final List<double> mandos;

  /// El primer minuto de un asalto: empiezan en el centro.
  final bool nuevoAsalto;
  final int n;
  final List<Suceso> sucesos;
  final FightState posicion;

  /// En el suelo, quién está encima: 0 tú, 1 el otro.
  final int arriba;
}

const List<Tactic> kSinPlan = [Tactic.balanced, Tactic.balanced];
const List<double> kIgualados = [0.5, 0.5];

/// Los contadores del motor en un momento, para restar los de antes de un
/// minuto. Las listas van por lado (0 eres tú).
class CuentasDePelea {
  CuentasDePelea.de(FightEngine e)
      : golpes = [e.sigStrikesA, e.sigStrikesB],
        conectados = [e.strikesA, e.strikesB],
        lanzados = [e.sigLanzadosA, e.sigLanzadosB],
        zonas = [List<int>.of(e.zonasA), List<int>.of(e.zonasB)],
        intentos = [e.derribosIntentadosA, e.derribosIntentadosB],
        derribos = [e.takedownsA, e.takedownsB],
        llaves = [e.subAttemptsA, e.subAttemptsB],
        caidas = [e.knockdownsA, e.knockdownsB],
        faltas = e.faltas.length,
        dePie = e.levantadosPorElArbitro,
        estado = e.currentState,
        mandaA = e.aHasInitiative,
        asalto = e.currentRound,
        minuto = e.currentMinute;

  CuentasDePelea({
    this.golpes = const [0, 0],
    List<int>? conectados,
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
    this.dePie = 0,
    this.estado = FightState.standing,
    this.mandaA = true,
    this.asalto = 1,
    this.minuto = 1,
  }) : conectados = conectados ?? golpes;

  /// Todos los que han entrado; [golpes], los limpios.
  final List<int> conectados;
  final List<int> golpes, lanzados, intentos, derribos, llaves, caidas;
  final List<List<int>> zonas;
  final int faltas, asalto, minuto;

  /// Las veces que el árbitro los ha puesto de pie por no hacer nada.
  final int dePie;
  final FightState estado;
  final bool mandaA;
}

/// Cómo acaba la pelea, si acaba en este minuto.
class FinDeLaPelea2D {
  const FinDeLaPelea2D(
      {required this.gana, this.porGolpe = false, this.porLlave = false, this.cae = false, this.arma, this.motivo = 0});

  /// Lo que dice el motor que ha pasado; [ganaA] null, sin ganador.
  factory FinDeLaPelea2D.del(String metodo, bool? ganaA, ArmaDeFinal? arma, {ZonaLesionPelea? zona}) {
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
      motivo: switch (metodo) {
        'TKO (Lesión)' => switch (zona) {
            ZonaLesionPelea.mano || ZonaLesionPelea.hombro => 3,
            ZonaLesionPelea.costillas => 4,
            _ => 2,
          },
        'TKO (Cortes)' => 5,
        'TKO (Toalla)' => 6,
        'DQ' => 7,
        _ => 0,
      },
    );
  }

  /// 0 tú, 1 el otro; null, a los puntos o sin ganador: no se celebra nada,
  /// que las tarjetas aún no se han leído.
  final int? gana;

  /// [cae]: se queda en la lona (un KO); si no, lo para el árbitro de pie.
  final bool porGolpe, porLlave, cae;
  final ArmaDeFinal? arma;

  /// Por qué no puede seguir, sin golpe final: 2 la pierna, 3 el brazo, 4 las
  /// costillas, 5 un corte, 6 la toalla, 7 descalificado; 0, nada de eso.
  final int motivo;
}

/// Lo que se puede hacer en cada deporte al pegar. Null es MMA.
class _Armas {
  const _Armas({this.patadas = true, this.bajas = true, this.rodillas = true, this.codos = true, this.cabeza = false, this.clinch = true, this.suelo = false, this.proyecciones = false});
  final bool patadas, bajas, rodillas, codos, cabeza, clinch, suelo;

  /// Se tumba al otro y no se sigue en el suelo (sanda).
  final bool proyecciones;

  static _Armas de(Deporte? d) => switch (d) {
        null => const _Armas(suelo: true),
        Deporte.boxeo || Deporte.boxeoAmateur || Deporte.sinGuantes => const _Armas(patadas: false, bajas: false, rodillas: false, codos: false),
        Deporte.fullContact => const _Armas(bajas: false, rodillas: false, codos: false, clinch: false),
        Deporte.kickboxing => const _Armas(codos: false),
        Deporte.muayAmateur => const _Armas(),
        Deporte.lethwei => const _Armas(cabeza: true),
        Deporte.sanda => const _Armas(rodillas: false, codos: false, clinch: false, proyecciones: true),
        _ => const _Armas(),
      };
}

/// Todos los golpes que entran se dibujan, para que lo que suma en el marcador
/// sea lo que se ha visto. De los fallados, unos pocos.
const int kFalladosDibujadosPorMinuto = 2;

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

typedef _Paso2D = ({
  int quien,
  Accion accion,
  Zona zona,
  bool acierta,
  FightState posicion,
  int? variante,
  double ritmo,
  bool flojo,
  bool sigue,
  Suma? suma,
});

/// Un golpe de los del minuto, antes de decidir con qué se da.
typedef _Tiro = ({Zona zona, bool acierta, bool limpio});

/// Los golpes cortos: los que entran sin hacer daño.
(Accion, int?) _golpeFlojo(Zona zona, FightState posicion, _Armas armas, Random r) {
  if (_enElSueloDe(posicion)) return (Accion.golpeEnElSuelo, null);
  if (posicion == FightState.clinch && armas.clinch) {
    if (zona != Zona.cabeza && armas.rodillas) return (Accion.rodilla, null);
    return (r.nextBool() ? Accion.uppercut : Accion.gancho, null);
  }
  if (zona == Zona.piernas && armas.bajas) return (Accion.patadaBaja, null);
  if (zona == Zona.cuerpo) return (Accion.gancho, null);
  return (r.nextInt(3) == 0 ? Accion.directo : Accion.jab, null);
}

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
  List<Tactic> planes = kSinPlan,
  List<double> mandos = kIgualados,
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
  // Los que entran sin ser limpios.
  final List<int> flojos = [
    for (int q = 0; q < 2; q++) max(0, dif(antes.conectados, despues.conectados, q) - golpes[q]),
  ];
  final List<int> fallados = [
    for (int q = 0; q < 2; q++)
      min(kFalladosDibujadosPorMinuto, max(0, dif(antes.lanzados, despues.lanzados, q) - golpes[q])),
  ];
  final bool sePuedeTumbar = armas.suelo || armas.proyecciones;
  final List<int> derribos = [for (int q = 0; q < 2; q++) sePuedeTumbar ? dif(antes.derribos, despues.derribos, q) : 0];
  final List<int> parados = [
    for (int q = 0; q < 2; q++) sePuedeTumbar ? max(0, dif(antes.intentos, despues.intentos, q) - derribos[q]) : 0,
  ];
  final List<int> llaves = [for (int q = 0; q < 2; q++) armas.suelo ? dif(antes.llaves, despues.llaves, q) : 0];
  final List<int> caidas = [for (int q = 0; q < 2; q++) dif(antes.caidas, despues.caidas, q)];
  // La caída (o la llave) con la que se acaba se ve en el remate.
  final int? gana = fin?.gana;
  bool caeAlFinal = false;
  if (gana != null && fin!.porGolpe && caidas[gana] > 0) {
    caidas[gana]--;
    caeAlFinal = true;
  }
  if (gana != null && fin!.porLlave && llaves[gana] > 0) llaves[gana]--;

  _Paso2D paso(int q, Accion a, FightState p,
          {bool acierta = true,
          Zona zona = Zona.cabeza,
          int? variante,
          double ritmo = 1,
          bool flojo = false,
          bool sigue = false,
          Suma? suma}) =>
      (
        quien: q,
        accion: a,
        zona: zona,
        acierta: acierta,
        posicion: p,
        variante: variante,
        ritmo: ritmo,
        flojo: flojo,
        sigue: sigue,
        suma: suma,
      );
  const Suma unLimpio = Suma(golpes: 1, limpios: 1);

  // Los golpes de cada uno, con su zona.
  final List<List<_Tiro>> tiros = [
    for (int q = 0; q < 2; q++)
      () {
        final List<Zona> zonas = [
          for (final z in Zona.values) ...List<Zona>.filled(max(0, despues.zonas[q][z.index] - antes.zonas[q][z.index]), z),
        ]..shuffle(r);
        Zona cabe(Zona z) => z == Zona.piernas && !armas.bajas ? Zona.cuerpo : z;
        return <_Tiro>[
          for (int i = 0; i < golpes[q]; i++)
            (zona: cabe(i < zonas.length ? zonas[i] : Zona.cabeza), acierta: true, limpio: true),
          for (int i = 0; i < flojos[q]; i++)
            (zona: r.nextInt(4) == 0 ? Zona.cuerpo : Zona.cabeza, acierta: true, limpio: false),
          for (int i = 0; i < fallados[q]; i++)
            (zona: r.nextInt(3) == 0 ? Zona.cuerpo : Zona.cabeza, acierta: false, limpio: false),
        ];
      }(),
  ];
  // Algunos limpios se guardan para lo que se ve aparte (la caída, la rodilla
  // al que entra a las piernas y el remate): no se pintan dos veces.
  int reserva(int q, int cuantos) {
    int hechos = 0;
    while (hechos < cuantos) {
      final int i = tiros[q].indexWhere((t) => t.limpio);
      if (i < 0) break;
      tiros[q].removeAt(i);
      hechos++;
    }
    return hechos;
  }

  // Con suelo, una parada por golpes es siempre con el otro tendido y sin
  // defenderse: si el final le pilla de pie, primero se va a la lona.
  final bool aLaLona = gana != null && fin!.porGolpe && !fin.cae && armas.suelo && !_enElSueloDe(acaba);
  final bool acabaEnElSuelo = gana != null && fin!.porGolpe && (_enElSueloDe(acaba) || aLaLona);
  final int golpesDeRemate = gana == null || !fin!.porGolpe ? 0 : (acabaEnElSuelo ? 4 : (fin.cae ? 1 : 3));
  final int delRemate = golpesDeRemate == 0 ? 0 : reserva(gana!, golpesDeRemate);
  final List<bool> conGolpeLaCaida = [for (int q = 0; q < 2; q++) caidas[q] > 0 && reserva(q, 1) == 1];
  final List<bool> conRodilla = [
    for (int q = 0; q < 2; q++) parados[q] > 0 && r.nextBool() && reserva(1 - q, 1) == 1,
  ];

  FightState p = empieza;
  final int empiezaArriba = antes.mandaA ? 0 : 1;
  int arriba = empiezaArriba;
  final int manda = despues.mandaA ? 0 : 1;
  final List<_Paso2D> pasos = [];
  // El árbitro los pone de pie: se ve que es cosa suya.
  if (despues.dePie > antes.dePie && _enElSueloDe(p)) {
    pasos.add(paso(1 - arriba, Accion.levantarse, p = FightState.standing, variante: 9, ritmo: 2.6));
  }
  // Si ha cambiado quién manda sin salir del suelo, primero lo raspa: lo que
  // pega desde arriba es del nuevo.
  if (_enElSueloDe(p) && _enElSueloDe(acaba) && arriba != manda) {
    pasos.add(paso(manda, Accion.raspado, p));
    arriba = manda;
  }

  // En combinaciones de dos a cuatro, turnándose.
  final List<List<List<_Tiro>>> combos = [
    for (int q = 0; q < 2; q++)
      () {
        tiros[q].shuffle(r);
        final List<List<_Tiro>> l = [];
        int i = 0;
        while (i < tiros[q].length) {
          final int n = min(tiros[q].length - i, 2 + r.nextInt(3));
          l.add(tiros[q].sublist(i, i + n));
          i += n;
        }
        return l;
      }(),
  ];
  while (combos[0].isNotEmpty || combos[1].isNotEmpty) {
    final int a = combos[0].length, b = combos[1].length;
    final int q = r.nextInt(a + b) < a ? 0 : 1;
    final List<(_Tiro, Accion, int?)> combo = [
      for (final t in combos[q].removeAt(0))
        () {
          final (Accion x, int? v) = t.limpio || !t.acierta ? _golpeDe(t.zona, p, armas, r) : _golpeFlojo(t.zona, p, armas, r);
          return (t, x, v);
        }(),
    ]
      // Como se encadenan de verdad: las rectas delante y lo gordo al final.
      ..sort((x, y) => x.$2.index.compareTo(y.$2.index));
    for (int i = 0; i < combo.length; i++) {
      final (_Tiro t, Accion x, int? v) = combo[i];
      final bool patada = x == Accion.patadaBaja || x == Accion.patadaCuerpo || x == Accion.patadaAlta;
      final bool flojo = t.acierta && !t.limpio;
      // Con sitio para verlo entrar y para ver lo que le hace al otro.
      final double ritmo = patada ? 1.12 : (i == 0 ? 1.22 : 1.08) * (flojo ? 0.9 : 1);
      pasos.add(paso(q, x, p,
          acierta: t.acierta,
          zona: t.zona,
          variante: v,
          ritmo: ritmo,
          flojo: flojo,
          sigue: i > 0,
          suma: !t.acierta ? null : (t.limpio ? unLimpio : const Suma(golpes: 1))));
    }
  }

  for (int q = 0; q < 2; q++) {
    for (int i = 0; i < min(2, parados[q]); i++) {
      // Un derribo se defiende de pie: si están abajo, primero se levantan.
      if (_enElSueloDe(p)) pasos.add(paso(1 - q, Accion.levantarse, p = FightState.standing));
      final bool rodilla = i == 0 && conRodilla[q];
      // La rodilla es del que se defiende: se apunta aparte, sin moverse.
      pasos.add(paso(q, Accion.derriboParado, p,
          acierta: false, variante: rodilla ? 1 : null, suma: rodilla ? const Suma(golpes: 1, limpios: 1, delOtro: true) : null));
    }
  }
  // Las caídas son de pie: antes de que nadie lleve a nadie al suelo.
  // En la MMA no se cuenta: si la pelea sigue en el suelo (o suena la campana)
  // el que tumba se le echa encima a rematar; si no, le deja levantarse.
  final bool sigueAbajo = _enElSueloDe(acaba) || despues.asalto != antes.asalto;
  final FightState dondeCae = _enElSueloDe(acaba) ? acaba : FightState.groundGuard;
  final int ultimoQueTumba = caidas[manda] > 0 ? manda : (caidas[1 - manda] > 0 ? 1 - manda : -1);
  for (final q in [if (ultimoQueTumba >= 0) 1 - ultimoQueTumba else 0, if (ultimoQueTumba >= 0) ultimoQueTumba else 1]) {
    for (int i = 0; i < min(2, caidas[q]); i++) {
      if (_enElSueloDe(p)) pasos.add(paso(1 - q, Accion.levantarse, p = FightState.standing));
      final bool seLeEcha = armas.suelo && sigueAbajo && q == ultimoQueTumba && i == min(2, caidas[q]) - 1;
      pasos.add(paso(q, Accion.caida, seLeEcha ? dondeCae : p,
          variante: seLeEcha ? 8 : null,
          // En el ring hay cuenta: necesita su tiempo.
          ritmo: armas.suelo ? (seLeEcha ? 1.2 : 1) : 2.6,
          suma: i == 0 && conGolpeLaCaida[q]
              ? Suma(golpes: 1, limpios: 1, caidas: min(2, caidas[q]) == 1 ? caidas[q] : 1)
              : Suma(caidas: i == 0 ? 1 : caidas[q] - 1)));
      if (seLeEcha) {
        p = dondeCae;
        arriba = q;
      } else {
        p = FightState.standing;
      }
    }
  }
  for (int q = 0; q < 2; q++) {
    if (derribos[q] > 0) {
      if (_enElSueloDe(p)) pasos.add(paso(1 - q, Accion.levantarse, p = FightState.standing));
      pasos.add(paso(q, Accion.derribo, p = FightState.groundGuard, suma: Suma(derribos: derribos[q])));
      arriba = q;
      // La proyección de sanda: al momento, los dos de pie.
      if (armas.proyecciones) pasos.add(paso(1 - q, Accion.levantarse, p = FightState.standing));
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
  if (amonestado != null) pasos.add(paso(amonestado, Accion.amonestacion, p));

  // Cómo acaba.
  ({Zona zona, int variante, Suma suma})? ko;
  if (fin != null && gana != null) {
    if (fin.porLlave) {
      // Con su tiempo: se aprieta, el círculo se llena entero y se rinde.
      pasos.add(paso(gana, Accion.intentoDeSumision, p, variante: _llaveDelArma(fin.arma), ritmo: 2.4));
    } else if (fin.porGolpe) {
      if (aLaLona && !_enElSueloDe(p)) {
        // El golpe que le tumba va dentro de la caída: cae según le llega y el
        // otro se le echa encima. Antes eran dos cosas y se caía al rato.
        p = FightState.groundMount;
        pasos.add(paso(gana, Accion.caida, p, variante: 8, ritmo: 1.1));
        arriba = gana;
      }
      // Para acabarlo desde el suelo hay que estar encima.
      if (_enElSueloDe(p) && arriba != gana) pasos.add(paso(gana, Accion.raspado, p));
      final bool enLaLona = armas.suelo && _enElSueloDe(p);
      // En la lona se remata con las manos (o el codo), encima de él.
      final (Accion a, Zona z, int? v) =
          enLaLona ? (Accion.golpeEnElSuelo, Zona.cabeza, null) : _remate(fin.arma, p, armas);
      // No es un golpe suelto. En el suelo, los que hacen falta; de pie, si no
      // lo tumba, la ráfaga que obliga al árbitro a meterse.
      final List<(Accion, Zona, int?)> remate = [
        if (!_enElSueloDe(p) && !fin.cae) ...[
          (_golpeDe(Zona.cuerpo, p, armas, r).$1, Zona.cuerpo, null),
          (_golpeDe(Zona.cabeza, p, armas, r).$1, Zona.cabeza, null),
        ],
        for (int i = 0; i < (_enElSueloDe(p) ? 4 : 1); i++) (a, z, v),
      ];
      // Cuentan los guardados; si sobran, van en los primeros.
      final int extra = max(0, delRemate - remate.length);
      // Un K.O. de pie es un solo golpe que tumba: va dentro del final, para
      // que caiga según le llega.
      if (fin.cae && !_enElSueloDe(p)) {
        final int cuenta = (delRemate > 0 ? 1 : 0) + extra;
        ko = (
          zona: remate.first.$2,
          variante: switch (remate.first.$1) {
            Accion.gancho || Accion.codo => 6,
            Accion.uppercut => 7,
            Accion.patadaAlta || Accion.patadaCuerpo || Accion.patadaBaja => 8,
            _ => 5,
          },
          suma: Suma(golpes: cuenta, limpios: cuenta, caidas: caeAlFinal ? 1 : 0)
        );
        remate.clear();
      }
      for (int i = 0; i < remate.length; i++) {
        final (Accion x, Zona zx, int? base) = remate[i];
        final int? vx = enLaLona ? 10 + (fin.arma == ArmaDeFinal.codo ? 1 : (i.isEven ? 0 : 2)) : base;
        final int cuenta = (i < delRemate ? 1 : 0) + (i == 0 ? extra : 0);
        final bool ultimo = i == remate.length - 1;
        pasos.add(paso(gana, x, p,
            zona: zx,
            variante: vx,
            sigue: i > 0,
            ritmo: i > 0 ? 0.9 : 1.1,
            suma: Suma(golpes: cuenta, limpios: cuenta, caidas: ultimo && caeAlFinal ? 1 : 0)));
      }
    }
  }

  // Dentro de una combinación van pegados; el respiro, entre una y otra.
  int dura(_Paso2D x) => (x.accion.ms * x.ritmo).round();
  final int sueltos = pasos.where((x) => !x.sigue).length;
  final int ocupado = pasos.fold(0, (s, x) => s + dura(x) + (x.sigue ? 0 : _msDeRespiro2D));
  final int sobra = max(0, kMsMinimoDelMinuto - ocupado);
  final int hueco = sueltos == 0 ? 0 : max(180, sobra ~/ sueltos);
  final List<Suceso> guion = [];
  int ms = 0;
  if (antes.asalto == 1 && antes.minuto == 1) {
    guion.add(Suceso(ms, 0, Accion.saludo));
    ms += Accion.saludo.ms + _msDeRespiro2D;
  }
  if (pasos.isEmpty && fin == null) {
    guion.add(Suceso(ms + kMsMinimoDelMinuto ~/ 2, manda, Accion.separacion, posicion: p));
    ms += kMsMinimoDelMinuto;
  }
  for (final x in pasos) {
    if (!x.sigue) ms += hueco;
    guion.add(Suceso(ms, x.quien, x.accion,
        zona: x.zona,
        acierta: x.acierta,
        posicion: x.posicion,
        variante: x.variante,
        ritmo: x.ritmo,
        flojo: x.flojo,
        suma: x.suma));
    ms += dura(x) + (x.sigue ? 0 : _msDeRespiro2D);
  }
  if (fin != null) {
    if (gana != null) {
      // Solo un KO de pie tira al otro; en el suelo o parada, se celebra.
      final bool tira = fin.porLlave || (fin.porGolpe && fin.cae && !_enElSueloDe(p));
      // La parada se ve como tal: llega el árbitro y lo para.
      guion.add(Suceso(ms, gana, tira ? Accion.finDeLaPelea : Accion.celebracion,
          posicion: p,
          variante: tira ? ko?.variante : (fin.motivo == 0 ? 1 : fin.motivo),
          zona: ko?.zona ?? Zona.cabeza,
          suma: ko?.suma,
          // En el ring, un K.O. lleva su cuenta; y quien no puede seguir se ve
          // con calma.
          ritmo: tira
              ? (armas.suelo ? 1 : 1.35)
              : switch (fin.motivo) {
                  0 => 1,
                  2 || 3 || 4 => 2.3,
                  _ => 2,
                }));
    } else {
      guion.add(Suceso(ms, manda, Accion.separacion, posicion: FightState.standing));
    }
  }
  return Tramo(n, guion, posicion: empieza, arriba: empiezaArriba, nuevoAsalto: antes.minuto == 1, planes: planes, mandos: mandos);
}
