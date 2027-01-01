// El combate en 2D: coge las líneas nuevas del relato, las convierte en
// movimientos y los enseña. Cada línea se da por vista cuando empieza lo suyo,
// así el texto y el dibujo van a la vez.
part of 'escena.dart';

/// El botón de «Siguiente» también salta lo que se está viendo.
abstract interface class SaltaElTramo {
  void saltar();
}

/// El nombre de la marca no se toca; esto es lo que se ve de cada combate.
class Combate2D extends StatefulWidget {
  /// Lo que midió el dibujo la última vez en una pantalla de este ancho.
  static Size? tamanoDe(Size pantalla) => _Escena.escenaDe(pantalla);

  const Combate2D({
    super.key,
    required this.deporte,
    this.lances = const [],
    this.tramo,
    required this.yo,
    required this.rival,
    required this.alVer,
    this.alSumar,
    this.alEmpezar,
    this.alResolver,
    this.velocidad = 1,
    this.saludo = true,
    this.lleno = false,
    this.recinto = Recinto.deSiempre,
    this.cansancio = const [0, 0],
    this.sangra = const [false, false],
    this.empiezaPor = 0,
  });

  /// Cuántos golpes de cada clase se dan por vistos al empezar (las láminas,
  /// para enseñar cada manera).
  final int empiezaPor;

  /// Lo cansado que está cada uno (0 fresco, 1 sin aire; 0 eres tú) y si le
  /// han abierto un corte: se le ve en cómo se mueve y en la cara.
  final List<double> cansancio;
  final List<bool> sangra;

  /// Dónde se celebra (lib/recintos.dart).
  final Recinto recinto;

  /// Null es MMA: la jaula y los guantillas.
  final Deporte? deporte;

  /// Todo el relato hasta ahora; se anima lo que aún no se ha visto.
  final List<Lance> lances;

  /// En MMA y en el ring, en vez del relato: el minuto que toca dibujar. Al
  /// verse entero, [alVer] recibe su número.
  final Tramo? tramo;
  final String yo, rival;

  /// Cuántas líneas del relato se pueden enseñar ya.
  final ValueChanged<int> alVer;

  /// Lo que se lleva visto del minuto, de cada lado (0 eres tú): sube con cada
  /// golpe que conecta.
  final ValueChanged<List<Suma>>? alSumar;

  /// Cada movimiento del minuto, cuando empieza a verse: para el rótulo de
  /// debajo, que dice lo que está pasando.
  final ValueChanged<Suceso>? alEmpezar;

  /// Cuando un derribo, un pase o un raspado se decide: antes no se sabe.
  final ValueChanged<Suceso>? alResolver;
  final double velocidad;

  /// Empezar saludándose. Sin él, para repetir una jugada suelta.
  final bool saludo;

  /// El combate entero: entre frase y frase se sigue peleando el agarre, se
  /// prueba y se defiende, como en la jaula. Sin él, solo lo que se cuenta.
  final bool lleno;

  @override
  State<Combate2D> createState() => _Combate2DState();
}

/// Cómo están al acabar un tramo, para empezar el siguiente desde ahí.
class _Seguimos {
  _Sitio sitio = _Sitio.pie;
  int arriba = 0;

  /// Lo que se han ido por el tapiz o la jaula.
  double rumbo = 0;

  /// Contra qué borde estaban y cuánto corridos.
  int pared = 0;
  double corre = 0;
  double? lugar;
  FightState posSuelo = FightState.groundGuard;

  /// La manera de estar en el suelo y si la escena va en espejo: lo siguiente
  /// empieza como ha acabado esto, no en otra postura.
  int ver = 0;
  _Par? ultima;
  bool alReves = false;

  /// Cómo han quedado (solo lo usa la medida de las pruebas).
  List<_Huesos?>? ultimos;

  /// Qué golpes y qué llaves se llevan vistos, para seguir el turno.
  final Map<Object, int> veces = {};

  /// Lo que se lleva dibujado: por ahí va el árbitro en su ronda.
  int reloj = 0;
}

/// Cuánto se le nota el cansancio con este cardio (0-100): nada hasta que
/// baja de 60, y del todo sin apenas aire.
double sinAireDe(double cardio) => ((60 - cardio) / 45).clamp(0.0, 1.0);

const int _kMsDeSalida = 250, _kMsEntre = 160, _kMsDeCola = 500;

/// Lo que se deja leer una línea que puntúa.
const int _kMsDeLectura = 1800;

/// Lo que se ve de cada línea del relato, siguiendo desde donde se quedaron.
List<Suceso> _sucesosDelRelato(_Seguimos estado, List<Lance> lances, int desde,
    {required Deporte? deporte, required String rival, required bool saludo, required bool lleno}) {
  final Estilo2D estilo = _estiloDe2D(deporte);
  final List<Suceso> l = [];
  int ms = _kMsDeSalida;
  bool finDibujado = false;
  void pon(Suceso s) {
    l.add(s);
    ms = s.fin + _kMsEntre;
  }

  // El dibujo va donde diga el combate: nadie se levanta ni se cae porque sí.
  void cuadra(Lance x, int i) {
    final int? s = x.suelo;
    if (s == null) return;
    final int arriba = s > 0 ? 0 : 1;
    if (s == 0) {
      if (estado.sitio != _Sitio.suelo) return;
      pon(Suceso(ms, 0, Accion.levantarse, lance: i));
      estado.sitio = _Sitio.pie;
    } else if (estado.sitio != _Sitio.suelo) {
      pon(Suceso(ms, arriba, Accion.alSuelo, posicion: FightState.groundGuard, lance: i));
      estado
        ..sitio = _Sitio.suelo
        ..arriba = arriba
        ..posSuelo = FightState.groundGuard;
    } else if (estado.arriba != arriba) {
      pon(Suceso(ms, arriba, Accion.raspado, posicion: FightState.groundGuard, lance: i));
      estado
        ..arriba = arriba
        ..posSuelo = FightState.groundGuard;
    }
  }

  // Lo que se hace mientras no se marca: se pelea el agarre o la distancia,
  // se prueba y se defiende. Cada vez lo mismo para el mismo combate.
  final _Relleno relleno = _Relleno.de(estilo);
  void rellena(int i, int cuantos) {
    final Random azar = Random(Object.hash(rival, i, 7));
    Gesto? antes;
    for (int k = 0; k < cuantos; k++) {
      final bool suelo = estado.sitio == _Sitio.suelo;
      final List<Gesto> de = suelo ? relleno.suelo : relleno.pie;
      final int quien = azar.nextInt(2);
      // De pie, de vez en cuando, algo que sí se intenta y no entra.
      if (!suelo && k == cuantos - 1 && azar.nextInt(3) > 0) {
        if (estilo.agarra) {
          pon(Suceso(ms, quien, Accion.derriboParado, lance: i));
        } else {
          for (int g = 0; g < 2; g++) {
            pon(Suceso(ms, quien, relleno.golpes[azar.nextInt(relleno.golpes.length)],
                zona: Zona.values[azar.nextInt(2)], acierta: false, lance: i));
          }
        }
        continue;
      }
      if (de.isEmpty) continue;
      Gesto g = de[azar.nextInt(de.length)];
      if (g == antes) g = de[(de.indexOf(g) + 1) % de.length];
      antes = g;
      pon(Suceso(ms, suelo ? estado.arriba : quien, g.accion,
          posicion: suelo ? estado.posSuelo : FightState.standing, gesto: g, lance: i));
    }
  }

  // El combate empieza saludándose.
  if (desde == 0 && saludo && lances.isNotEmpty) pon(Suceso(ms, 0, Accion.saludo, lance: 0));
  bool primero = true;

  for (int i = desde; i < lances.length; i++) {
    final Lance x = lances[i];
    final int q = x.lado < 0 ? 1 : 0;
    final Random azar = Random(Object.hash(i, x.texto.length, rival));
    // Lo que acaba de puntuar se lee con ellos donde han quedado: hasta que
    // su frase no deja sitio, nadie se levanta ni empieza otra cosa.
    final TipoDeLance? antesDe = i > 0 ? lances[i - 1].tipo : null;
    if ((antesDe == TipoDeLance.marca || antesDe == TipoDeLance.falta) &&
        x.tipo != TipoDeLance.marca &&
        x.tipo != TipoDeLance.final_) {
      for (final p in l.reversed) {
        if (p.lance != i - 1) continue;
        ms = max(ms, (p.ms + p.dura * p.momento).ceil() + _kMsDeLectura);
        break;
      }
    }
    if (lleno &&
        (x.tipo == TipoDeLance.tanteo || x.tipo == TipoDeLance.marca || x.tipo == TipoDeLance.final_)) {
      rellena(i, primero ? 3 : 2);
      primero = false;
    }
    if (x.tecnica.isNotEmpty) {
      final d = dibujoDe(x.tecnica);
      // Si la frase cuenta un gesto concreto, se dibuja ese.
      final Gesto? g = gestoDe(x.tecnica, x.texto);
      final bool fin = x.tipo == TipoDeLance.final_;
      if (d.accion == Accion.finDeLaPelea) {
        if (g != null && estado.sitio == _Sitio.suelo) {
          pon(Suceso(ms, q, Accion.levantarse, lance: i));
          estado.sitio = _Sitio.pie;
        }
        pon(Suceso(ms, q, g?.accion ?? Accion.directo, gesto: g, lance: i));
        pon(Suceso(ms, q, Accion.finDeLaPelea, gesto: g, lance: i));
        finDibujado = true;
        continue;
      }
      if (g != null) {
        if (g.enSuelo) {
          final int encima = g.desdeAbajo ? 1 - q : q;
          if (estado.sitio != _Sitio.suelo) {
            pon(Suceso(ms, encima, Accion.alSuelo, posicion: FightState.groundGuard, lance: i));
            estado
              ..sitio = _Sitio.suelo
              ..arriba = encima
              ..posSuelo = FightState.groundGuard;
          } else if (g.desdeAbajo && estado.arriba == q) {
            pon(Suceso(ms, 1 - q, Accion.raspado, posicion: FightState.groundGuard, lance: i));
            estado
              ..arriba = 1 - q
              ..posSuelo = FightState.groundGuard;
          }
        } else if (estado.sitio == _Sitio.suelo) {
          pon(Suceso(ms, q, Accion.levantarse, lance: i));
          estado.sitio = _Sitio.pie;
        }
        pon(Suceso(ms, q, g.accion,
            zona: g.zona,
            posicion: g.en ?? (estado.sitio == _Sitio.suelo ? estado.posSuelo : FightState.standing),
            gesto: g,
            lance: i));
        if (g.en != null) {
          estado
            ..sitio = _Sitio.suelo
            ..arriba = g.quedaDebajo ? 1 - q : q
            ..posSuelo = g.en!;
        } else if (!g.enSuelo || g.seLevanta) {
          // Los que se trabajan en el tapiz sin cambiar de posición los dejan
          // abajo: darlos por de pie los hacía saltar.
          estado.sitio = _Sitio.pie;
        }
        if (fin) {
          pon(Suceso(ms, q, Accion.celebracion, lance: i));
          finDibujado = true;
        } else {
          cuadra(x, i);
        }
        continue;
      }
      // Una llave, un golpe desde arriba o un pase, ya en el suelo.
      if ((d.accion == Accion.golpeEnElSuelo || d.accion == Accion.pase) && estado.sitio != _Sitio.suelo) {
        pon(Suceso(ms, q, Accion.alSuelo, posicion: FightState.groundGuard, lance: i));
        estado
          ..sitio = _Sitio.suelo
          ..arriba = q
          ..posSuelo = FightState.groundGuard;
      }
      // Para pegar desde arriba hay que estar arriba: si está debajo, primero raspa.
      if (d.accion == Accion.golpeEnElSuelo && estado.arriba != q) {
        pon(Suceso(ms, q, Accion.raspado, posicion: FightState.groundGuard, lance: i));
        estado
          ..arriba = q
          ..posSuelo = FightState.groundGuard;
      }
      // Dónde se está ya, contando con lo que se acaba de hacer.
      final FightState en = d.acabaEn ?? (estado.sitio == _Sitio.suelo ? estado.posSuelo : FightState.standing);
      // Invertir o escaparse es cosa del que está debajo: si no hay nadie
      // en el suelo, primero el otro lo tumba.
      if (d.accion == Accion.raspado && (d.variante == 1 || d.variante == 2) && estado.sitio != _Sitio.suelo) {
        pon(Suceso(ms, 1 - q, Accion.alSuelo, posicion: FightState.groundBack, lance: i));
        estado
          ..sitio = _Sitio.suelo
          ..arriba = 1 - q
          ..posSuelo = FightState.groundBack;
      }
      // Las combinaciones y las palmas son varios golpes seguidos.
      final List<Accion> antes = d.accion == Accion.gancho
          ? switch (d.variante) {
              2 => const [Accion.jab, Accion.directo],
              7 => const [Accion.jab, Accion.directo, Accion.uppercut],
              8 => const [Accion.directo, Accion.rodilla],
              _ => const [],
            }
          : d.accion == Accion.golpeEnElSuelo && d.variante == 6
              ? const [Accion.golpeEnElSuelo, Accion.golpeEnElSuelo, Accion.golpeEnElSuelo]
              : const [];
      for (final a in antes) {
        pon(Suceso(ms, q, a, posicion: en, variante: 0, lance: i));
      }
      final int? v = antes.isEmpty ? d.variante : null;
      // Un golpe cuya frase no habla de giro, sin giro.
      final bool golpea = d.accion.index < Accion.golpeEnElSuelo.index;
      pon(Suceso(ms, q, d.accion, zona: d.zona, variante: golpea ? v ?? 0 : v, posicion: en, lance: i));
      // Una llave con su forma los deja donde se hace.
      if (d.accion == Accion.intentoDeSumision && v != null) {
        estado
          ..sitio = _Sitio.suelo
          ..arriba = q
          ..posSuelo = v == 0 ? FightState.groundBack : FightState.groundGuard;
      }
      if (d.accion == Accion.raspado && d.variante == 2) {
        estado.sitio = _Sitio.pie;
      }
      if (d.acabaEn != null) {
        estado
          ..sitio = _Sitio.suelo
          ..arriba = q
          ..posSuelo = d.acabaEn!;
      } else if (d.accion == Accion.caida || d.accion == Accion.empujonFuera) {
        estado.sitio = _Sitio.pie;
      }
      if (fin) {
        pon(Suceso(ms, q, Accion.celebracion, lance: i));
        finDibujado = true;
      } else {
        cuadra(x, i);
      }
      continue;
    }
    if (x.tipo != TipoDeLance.final_) cuadra(x, i);
    switch (x.tipo) {
      case TipoDeLance.final_:
        if (finDibujado) {
          continue;
        }
        pon(Suceso(ms, q, Accion.celebracion, lance: i));
        finDibujado = true;
      case TipoDeLance.falta:
        pon(Suceso(ms, q, Accion.amonestacion, lance: i));
      case TipoDeLance.reloj:
        if (estado.sitio != _Sitio.pie) {
          pon(Suceso(ms, q, Accion.levantarse, lance: i));
          estado.sitio = _Sitio.pie;
        } else {
          pon(Suceso(ms, q, Accion.separacion, lance: i));
        }
      case TipoDeLance.tanteo || TipoDeLance.marca || TipoDeLance.ambiente:
        final int quien = x.quien != 0 ? (x.quien > 0 ? 0 : 1) : (x.lado == 0 ? azar.nextInt(2) : q);
        // Si la frase cuenta algo que tiene su movimiento, se ve ese; en el
        // suelo, solo si quien lo hace es quien está donde toca.
        final Gesto? suyo = gestoDe('', x.texto);
        final bool enSuelo = estado.sitio == _Sitio.suelo;
        if (suyo != null && suyo.enSuelo == enSuelo && (!enSuelo || x.quien == 0 || estado.arriba == quien)) {
          final int hace = enSuelo ? estado.arriba : quien;
          pon(Suceso(ms, hace, suyo.accion, posicion: enSuelo ? estado.posSuelo : FightState.standing, gesto: suyo, lance: i));
          if (!enSuelo) estado.sitio = _Sitio.pie;
        } else if (estado.sitio == _Sitio.suelo) {
          if (x.suelo == null && x.tipo == TipoDeLance.tanteo && azar.nextInt(3) == 0) {
            pon(Suceso(ms, quien, Accion.levantarse, lance: i));
            estado.sitio = _Sitio.pie;
          } else {
            pon(Suceso(ms, quien, Accion.separacion, posicion: estado.posSuelo, lance: i));
          }
        } else if (x.tipo == TipoDeLance.ambiente) {
          pon(Suceso(ms, quien, Accion.separacion, lance: i));
        } else if (estilo.agarra) {
          pon(Suceso(ms, quien, azar.nextBool() ? Accion.derriboParado : Accion.clinch, lance: i));
          if (l.last.accion == Accion.clinch) pon(Suceso(ms, quien, Accion.separacion, lance: i));
        } else {
          final List<Accion> prueba = switch (estilo) {
            Estilo2D.boxeo => const [Accion.jab, Accion.directo, Accion.gancho, Accion.uppercut],
            Estilo2D.taekwondo => const [Accion.patadaCuerpo, Accion.patadaAlta, Accion.patadaCuerpo],
            Estilo2D.karate => const [Accion.directo, Accion.patadaCuerpo, Accion.patadaAlta],
            _ => const [Accion.jab, Accion.directo, Accion.patadaBaja, Accion.patadaCuerpo, Accion.rodilla],
          };
          // Lo que no entra: lo tapa o lo esquiva.
          for (int k = 0; k < 2; k++) {
            pon(Suceso(ms, quien, prueba[azar.nextInt(prueba.length)],
                zona: Zona.values[azar.nextInt(2)], acierta: false, lance: i));
          }
        }
    }
  }
  return l;
}

/// Deja hechas, con la pantalla quieta, las imágenes del pabellón y del tapiz
/// de una escena de este tamaño: sin esto, el primer combate abre con un tirón.
Future<void> prepararEscenaDeTapiz(Deporte? d, Size s, [Recinto recinto = Recinto.deSiempre]) async {
  await _Texturas.cargar();
  _lugarDelOnline = _lugarDe2D(d);
  _recinto = recinto;
  _Escena.prepararLoQuieto(s);
}

LugarDelVideo _lugarDe2D(Deporte? d) => d == null ? LugarDelVideo.jaula : Estilo2D.lugarDe(d);

/// En MMA se está y se mueve como en el kickboxing; lo del suelo lo pone el
/// guion.
Estilo2D _estiloDe2D(Deporte? d) => d == null ? Estilo2D.kick : Estilo2D.de(d);

class _Combate2DState extends State<Combate2D> with SingleTickerProviderStateMixin implements SaltaElTramo {
  /// Todos los fotogramas en pantallas de 60 y 90 Hz (saltándose uno de cada
  /// dos, en las de 90 se quedaba en 45 y se notaba); en las de 120, uno de
  /// cada dos. Se mide en tiempo de verdad: a otra velocidad va igual de fino.
  static const Duration _entreDibujos = Duration(milliseconds: 10);

  /// Acabado el tramo, mientras llega el siguiente, siguen respirando (a menos
  /// dibujos, y un rato como mucho).
  static const int _msDeReposo = 20000;
  bool _quieta = false;
  Duration _ultimoDibujo = Duration.zero;

  /// Cuántos dibujos hay a la vez (el del combate y el del vídeo encima): las
  /// cabezas ya hechas se sueltan cuando se va el último.
  static int _vivos = 0;

  late final Ticker _reloj = createTicker(_tic);

  // ── El ritmo ──
  // Lo que se ve seguido es un ritmo constante. Si el móvil no llega a pintar
  // en cada refresco, se dibuja cada dos (o cada cuatro), y sin pedir los de en
  // medio: un fotograma pedido se vuelve a pintar entero aunque nada cambie.

  /// Cada cuántos refrescos se dibuja, aprendido de lo que tarda este aparato
  /// (0, sin medir todavía). Vale para todas las peleas.
  static int _cadaAprendido = 0;
  final List<int> _costes = [];
  double _refrescoUs = 1e6 / 60;
  Timer? _pulso;
  int _turno = 0;
  bool _andando = false;

  /// En las pantallas de 120, como mucho uno de cada dos.
  int get _cadaMinimo => _refrescoUs < 9000 ? 2 : 1;
  int get _cadaMaximo => max(_cadaMinimo, (33400 / _refrescoUs).floor());
  int get _cada => _cadaAprendido == 0 ? _cadaMinimo : _cadaAprendido.clamp(_cadaMinimo, _cadaMaximo);

  void _medir(List<ui.FrameTiming> ts) {
    if (!_andando || _quieta || _ms.value >= (_coreo?.guion.ms ?? 0)) return;
    for (final t in ts) {
      _costes.add(max(t.buildDuration.inMicroseconds, t.rasterDuration.inMicroseconds));
    }
    if (_costes.length < 45) return;
    // Tres de cada cuatro fotogramas tienen que caber de sobra.
    _costes.sort();
    final int caro = _costes[_costes.length * 3 ~/ 4];
    _costes.clear();
    final int cada = (caro / (_refrescoUs * 0.85)).ceil().clamp(_cadaMinimo, _cadaMaximo);
    if (cada != _cada) {
      _cadaAprendido = cada;
      // Se cambia sin parar el dibujo.
      if (_andando) _marcha(cada);
    } else {
      _cadaAprendido = cada;
    }
  }

  /// Pone el reloj a dibujar uno de cada [cada] refrescos, siguiendo por donde
  /// iba.
  void _marcha(int cada) {
    _reloj.stop();
    _pulso?.cancel();
    _turno++;
    _andando = true;
    _ultimoTic = Duration.zero;
    _ultimoDibujo = Duration.zero;
    _inicioDelPulso = null;
    if (cada <= _cadaMinimo) {
      _reloj.start();
    } else {
      _pulsar(_turno, cada);
    }
  }

  Duration? _inicioDelPulso;

  void _pulsar(int turno, int cada) {
    final int espera = ((cada - 0.6) * _refrescoUs).round();
    _pulso = Timer(Duration(microseconds: espera), () {
      if (!mounted || turno != _turno) return;
      SchedulerBinding.instance.scheduleFrameCallback((Duration ahora) {
        if (!mounted || turno != _turno) return;
        final Duration pasado = ahora - (_inicioDelPulso ??= ahora);
        // Tapada por otra pantalla, ni se dibuja ni corre.
        if (TickerMode.valuesOf(context).enabled) {
          _tic(pasado);
        } else {
          _ultimoTic = pasado;
        }
        if (turno == _turno) _pulsar(turno, cada);
      });
      SchedulerBinding.instance.scheduleFrame();
    });
  }

  void _parar() {
    _andando = false;
    _turno++;
    _pulso?.cancel();
    _reloj.stop();
  }
  final ValueNotifier<int> _ms = ValueNotifier(0);
  late final _Seguimos _estado = _Seguimos()
    ..veces.addAll({
      // Cada pelea empieza cada cosa por un sitio distinto.
      for (final Object de in <Object>[
        ...Accion.values,
        'derribo', 'parada', 'caida', 'levantarse', 'reja', 'llave', 'acorrala', 'derriboEnElBorde', 'defiende',
        for (final FightState p in FightState.values) ('ver', p),
        for (final Zona z in Zona.values) ('encaja', z),
      ])
        de: widget.empiezaPor > 0 ? widget.empiezaPor - 1 : _semillaDeLaPelea('${widget.yo}|${widget.rival}|$de') % 24 - 1,
    });
  _Coreografia? _coreo;
  _Movimiento? _mov;
  late _Aspecto _a, _b;

  /// Los sucesos que suman, por el instante en que pasa, y por cuál va.
  List<(double, int, Suma)> _sumas = const [];
  int _sumado = 0;

  /// Los movimientos en orden y por cuál va anunciando.
  List<Suceso> _porAnunciar = const [];
  int _anunciado = 0;
  List<(double, Suceso)> _porResolver = const [];
  int _resuelto = 0;

  /// Lo que entra limpio, por el instante en que llega: a quién, dónde y
  /// cuánto marca. Se va sumando según se ve, y no se borra entre minutos.
  List<(double, int, Zona, double)> _danos = const [];
  int _danado = 0;
  final List<List<double>> _castigo = [
    [0, 0, 0],
    [0, 0, 0]
  ];
  List<Suma> _llevan = const [Suma(), Suma()];

  /// Cuándo se da por vista cada línea: al conectar lo último que cuenta.
  Map<int, double> _lanceVisto = const {};
  int _animados = 0, _contados = 0;
  double _tAntes = 0;

  /// Por dónde va el tramo, en milisegundos suyos: así cambiar la velocidad a
  /// mitad no salta adelante ni atrás.
  double _msVistos = 0;
  Duration _ultimoTic = Duration.zero;
  double _ritmo = 1, _ritmoObjetivo = 1;

  @override
  void initState() {
    super.initState();
    _vivos++;
    _lugarDelOnline = _lugarDe2D(widget.deporte);
    _recinto = widget.recinto;
    _a = _Aspecto.de(widget.yo, _esquinaRoja);
    _b = _Aspecto.de(widget.rival, _esquinaAzul, distintoDe: _a);
    final Deporte? d = widget.deporte;
    if (d != null) {
      _vestir(_a, d, _esquinaRoja, azul: false);
      _vestir(_b, d, _esquinaAzul, azul: true);
    }
    _preparar();
    SchedulerBinding.instance.addTimingsCallback(_medir);
    _Texturas.cargar().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(Combate2D antes) {
    super.didUpdateWidget(antes);
    final Tramo? t = widget.tramo;
    if (t != null ? t.n != _animados : widget.lances.length != _animados) _preparar();
  }

  /// Los movimientos de las líneas que faltan.
  void _castigar(double hasta) {
    while (_danado < _danos.length && _danos[_danado].$1 <= hasta) {
      final (_, int q, Zona zona, double cuanto) = _danos[_danado++];
      _castigo[q][zona.index] += cuanto;
    }
  }

  static Zona? _zonaDe(Suceso s) => switch (s.accion) {
        Accion.patadaBaja => Zona.piernas,
        Accion.patadaCuerpo => Zona.cuerpo,
        Accion.patadaAlta => Zona.cabeza,
        Accion.jab ||
        Accion.directo ||
        Accion.gancho ||
        Accion.uppercut ||
        Accion.codo ||
        Accion.rodilla ||
        Accion.golpeEnElSuelo =>
          s.zona,
        // El golpe del K.O. va dentro del final.
        Accion.finDeLaPelea when (s.variante ?? 0) >= 5 => s.zona,
        _ => null,
      };

  void _preparar() {
    _parar();
    _crudos.clear();
    _dondePego.clear();
    // Si se saltó el final del minuto, lo que entró cuenta igual.
    _castigar(double.infinity);
    final Tramo? tramo = widget.tramo;
    if (tramo != null) {
      _estado
        ..sitio = tramo.posicion == FightState.standing
            ? _Sitio.pie
            : tramo.posicion == FightState.clinch
                ? _Sitio.clinch
                : _Sitio.suelo
        ..arriba = tramo.arriba
        ..posSuelo = tramo.posicion == FightState.standing || tramo.posicion == FightState.clinch ? _estado.posSuelo : tramo.posicion;
      // Cada asalto empieza en el centro.
      if (tramo.nuevoAsalto) {
        _estado
          ..pared = 0
          ..corre = 0
          ..lugar = null;
      }
    }
    final int desde = min(_animados, widget.lances.length);
    final _Sitio sitio = _estado.sitio;
    final int arriba = _estado.arriba;
    final FightState pos = _estado.posSuelo;
    final List<Suceso> sucesos = tramo != null ? tramo.sucesos : _sucesosDelRelato(_estado, widget.lances, desde,
        deporte: widget.deporte, rival: widget.rival, saludo: widget.saludo, lleno: widget.lleno);
    _animados = tramo?.n ?? widget.lances.length;
    int total = _kMsDeSalida;
    for (final s in sucesos) {
      total = max(total, s.fin);
    }
    total += _kMsDeCola;
    final _Montador m = _Montador(total, _estiloDe2D(widget.deporte))
      ..sitio = sitio
      ..arriba = arriba
      ..posSuelo = pos
      ..rumbo = _estado.rumbo
      ..conBorde = _lugarDe2D(widget.deporte) != LugarDelVideo.tapiz
      ..planes = tramo?.planes ?? kSinPlan
      ..mandos = tramo?.mandos ?? kIgualados
      ..pared = _estado.pared
      ..corre = _estado.corre
      ..lugar = _estado.lugar
      ..ver = _estado.ver
      ..ultima = _estado.ultima
      ..alReves = _estado.alReves
      ..plante0 = _semillaDeLaPelea('${widget.yo}|${widget.rival}|a') % 5
      ..plante1 = _semillaDeLaPelea('${widget.yo}|${widget.rival}|b') % 5
      ..desfase = _semillaDeLaPelea('${widget.rival}|${widget.yo}') % 28
      ..msAntes = _estado.reloj
      ..deRing = _lugarDe2D(widget.deporte) == LugarDelVideo.ring || _lugarDe2D(widget.deporte) == LugarDelVideo.ringSinGuantes
      ..veces = _estado.veces;
    // Cada asalto lo abre el árbitro en medio, y se aparta.
    if (tramo != null && tramo.nuevoAsalto && !(sucesos.isNotEmpty && sucesos.first.accion == Accion.saludo)) {
      m.arbitro = _esperaP.con(tronco: 14, hD: 80, cD: 70).en(0, -1);
    }
    m.clave(0, m.neutro());
    m.arbitro = null;
    m.plano(0);
    double libre = 0;
    for (int i = 0; i < sucesos.length; i++) {
      final Suceso s = sucesos[i];
      final bool porSumision = i > 0 && sucesos[i - 1].accion == Accion.intentoDeSumision;
      // Tras la llave que acaba no se brega ni se recoloca nadie: sigue puesta
      // hasta que el árbitro los separa.
      final bool rendido = porSumision && (s.accion == Accion.finDeLaPelea || s.accion == Accion.celebracion);
      if (!rendido) m.bregar(libre, s.ms.toDouble());
      libre = s.fin.toDouble();
      if (s.accion == Accion.finDeLaPelea && porSumision) {
        // En la jaula, el tapeo y a celebrarlo.
        if (tramo != null) {
          m.accion(s, true, i);
        } else {
          m.accion(Suceso(s.ms, s.quien, Accion.celebracion), false, i);
        }
      } else {
        // La llave que acaba el combate se aprieta hasta el final.
        final bool cierra = s.accion == Accion.intentoDeSumision &&
            ((s.lance >= 0 && s.lance < widget.lances.length && widget.lances[s.lance].tipo == TipoDeLance.final_) ||
                (i + 1 < sucesos.length && sucesos[i + 1].accion == Accion.finDeLaPelea && sucesos[i + 1].quien == s.quien));
        if (s.accion == Accion.intentoDeSumision || s.accion == Accion.celebracion) print('DIAG ${s.accion} ms=${s.ms} dura=${s.dura} cierra=$cierra rendido=$rendido gesto=${s.gesto}');
        m.accion(s, cierra || rendido, i);
      }
    }
    // Acabada la pelea se quedan como han quedado: el que ha caído no se
    // levanta a ponerse en guardia.
    final bool acabada = sucesos.isNotEmpty &&
        (sucesos.last.accion == Accion.finDeLaPelea || sucesos.last.accion == Accion.celebracion);
    // En el suelo siguen agarrados hasta que empiece lo siguiente.
    if (!acabada) m.apoyar(libre, total.toDouble());
    m.soltar();
    if (acabada) {
      m.quietos(total);
    } else {
      m.clave(total, m.neutro());
      // La cámara vuelve a su sitio antes de lo siguiente, que si no salta.
      m.plano(total);
    }
    // En el tapiz la posición la manda el reparto de sucesos; dónde y cómo se
    // han quedado, el montaje, siempre: si no, cada línea empezaba en otro
    // sitio y con otra postura.
    if (tramo != null) {
      _estado
        ..sitio = m.sitio
        ..arriba = m.arriba
        ..posSuelo = m.posSuelo;
    }
    _estado
      ..rumbo = m.rumbo
      ..pared = m.pared
      ..corre = m.corre
      ..lugar = m.lugar
      ..ver = m.ver
      ..ultima = m.claves.isEmpty ? null : (m.claves.last.a, m.claves.last.r)
      ..alReves = m.alReves
      ..reloj = _estado.reloj + total;
    m.planos.sort((a, b) => a.t.compareTo(b.t));
    m.apuro.sort((a, b) => a.$1.compareTo(b.$1));
    final _Coreografia c = _Coreografia(
      _Guion(
        ms: total,
        claves: m.claves,
        golpes: m.golpes,
        planos: m.planos,
        sonidos: m.sonidos,
        foto: 0.5,
        tRotulo: 2,
        rotulo: '',
        apuro: m.apuro,
        masAgarres: m.agarres,
        lentos: m.lentos,
        carteles: m.carteles,
        losDosPegan: true,
        enPelea: true,
      ),
      m.apretones,
    );
    _sumas = [
      for (final s in sucesos)
        if (s.suma case final x?) (s.ms + s.dura * s.momento, x.delOtro ? 1 - s.quien : s.quien, x),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    _sumado = 0;
    _porAnunciar = [...sucesos]..sort((a, b) => a.ms.compareTo(b.ms));
    _anunciado = 0;
    _porResolver = [
      for (final s in sucesos)
        if (const {Accion.derribo, Accion.derriboParado, Accion.pase, Accion.raspado}.contains(s.accion))
          (s.ms + s.dura * s.momento, s),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    _resuelto = 0;
    _danos = [
      for (final s in sucesos)
        if (_zonaDe(s) case final zona? when s.acierta)
          (
            s.ms + s.dura * s.momento,
            1 - s.quien,
            zona,
            (s.flojo || s.suma?.limpios == 0 ? 0.4 : 1) + 2.0 * (s.suma?.caidas ?? 0),
          ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    _danado = 0;
    _llevan = const [Suma(), Suma()];
    _lanceVisto = {
      for (final s in sucesos)
        if (s.lance >= 0 && s.accion != Accion.celebracion && s.accion != Accion.finDeLaPelea)
          s.lance: s.ms + s.dura * s.momento,
    };
    // Lo que no puntúa no destripa nada: se lee al empezar, para que el texto
    // cuente lo que se está viendo y no lo de antes. Si lo primero es caer,
    // levantarse o darle la vuelta, cuando eso se decide.
    final Set<int> puestas = {};
    for (final s in sucesos) {
      if (s.lance < 0 || s.lance >= widget.lances.length || !puestas.add(s.lance)) continue;
      final TipoDeLance t = widget.lances[s.lance].tipo;
      if (t != TipoDeLance.tanteo && t != TipoDeLance.ambiente && t != TipoDeLance.reloj) continue;
      final bool cambia = s.accion == Accion.alSuelo || s.accion == Accion.raspado || s.accion == Accion.levantarse;
      final double suya = cambia ? s.ms + s.dura * s.momento : s.ms.toDouble();
      // Lo que puntúa se queda un rato a la vista antes de que lo tape esto.
      final double? previa = _lanceVisto[s.lance - 1];
      final TipoDeLance? de = s.lance > 0 ? widget.lances[s.lance - 1].tipo : null;
      _lanceVisto[s.lance] = previa != null && (de == TipoDeLance.marca || de == TipoDeLance.falta)
          ? max(suya, min(previa + _kMsDeLectura, total.toDouble()))
          : suya;
    }
    // Las líneas sin movimiento propio (o solo la celebración), al empezarlo.
    for (final s in sucesos) {
      if (s.lance >= 0) _lanceVisto.putIfAbsent(s.lance, () => s.ms.toDouble());
    }
    _coreo = c;
    _mov = _Movimiento.alPaso(c.guion);
    _tAntes = 0;
    _msVistos = 0;
    _ms.value = 0;
    // Acabada la pelea, se quedan como han quedado.
    _quieta = sucesos.isNotEmpty &&
        (sucesos.last.accion == Accion.finDeLaPelea || sucesos.last.accion == Accion.celebracion);
    _marcha(_cada);
  }

  void _contar(int n) {
    if (n <= _contados) return;
    _contados = n;
    // Fuera del fotograma: quien escucha repinta.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.alVer(n);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Tocar el dibujo: se salta lo que queda del tramo.
  @override
  void saltar() {
    final _Coreografia? c = _coreo;
    if (c == null || !_andando) return;
    _parar();
    _ms.value = c.guion.ms;
    _contar(_animados);
  }

  void _tic(Duration pasado) {
    final _Coreografia c = _coreo!;
    double deprisa = MediaQuery.disableAnimationsOf(context) ? 1000 : widget.velocidad;
    // Lo gordo, a cámara lenta: se ve cómo llega y cómo cae.
    if (!MediaQuery.disableAnimationsOf(context) && c.guion.lentos.isNotEmpty && _msVistos < c.guion.ms) {
      final double t = c.guion.tDe(_msVistos / c.guion.ms);
      _ritmoObjetivo = c.guion.lentos.any((x) => t >= x.$1 && t <= x.$2) ? 0.45 : 1;
    } else {
      _ritmoObjetivo = 1;
    }
    // La cámara lenta entra y sale poco a poco, sin frenazo.
    final double seg = (pasado - _ultimoTic).inMicroseconds / 1e6;
    _ritmo += (_ritmoObjetivo - _ritmo) * min(1.0, seg * 9);
    _msVistos += (pasado - _ultimoTic).inMicroseconds * deprisa * _ritmo / 1000;
    _ultimoTic = pasado;
    final int dur = c.guion.ms;
    final int hasta = _quieta || MediaQuery.disableAnimationsOf(context) ? dur : dur + _msDeReposo;
    final int ms = min(hasta, _msVistos.round());
    final bool cruza = _ms.value < dur && ms >= dur;
    if (!cruza && ms < hasta && _reloj.isActive && pasado - _ultimoDibujo < _entreDibujos) return;
    _ultimoDibujo = pasado;
    _ms.value = ms;
    final int visto = min(ms, dur);
    _sonar(c.guion, visto / dur);
    final int delGuion = (c.guion.tDe(visto / dur) * dur).round();
    // El final no se cuenta hasta haberlo visto entero: si no, el cartel del
    // ganador tapa la llave o el golpe que lo decide.
    final int ultima = widget.lances.indexWhere((x) => x.tipo == TipoDeLance.final_);
    for (final MapEntry(key: lance, value: cuando) in _lanceVisto.entries) {
      if ((ultima < 0 || lance < ultima) && cuando <= delGuion) _contar(lance + 1);
    }
    while (_anunciado < _porAnunciar.length && _porAnunciar[_anunciado].ms <= delGuion) {
      // El índice avanza aparte: con `?.`, si nadie escucha, ni se evaluaría.
      final Suceso empieza = _porAnunciar[_anunciado++];
      widget.alEmpezar?.call(empieza);
    }
    while (_resuelto < _porResolver.length && _porResolver[_resuelto].$1 <= delGuion) {
      final Suceso hecho = _porResolver[_resuelto++].$2;
      widget.alResolver?.call(hecho);
    }
    _castigar(delGuion.toDouble());
    bool suma = false;
    while (_sumado < _sumas.length && _sumas[_sumado].$1 <= delGuion) {
      final (_, int q, Suma x) = _sumas[_sumado++];
      _llevan = [q == 0 ? _llevan[0] + x : _llevan[0], q == 1 ? _llevan[1] + x : _llevan[1]];
      suma = true;
    }
    if (suma) widget.alSumar?.call(_llevan);
    if (ms >= dur) _contar(_animados);
    if (ms >= hasta) {
      _parar();
    } else if (cruza) {
      // Ya solo respiran: a treinta, pidiendo solo esos fotogramas.
      _marcha(max(_cada, (33000 / _refrescoUs).round()));
    }
  }

  void _sonar(_Guion g, double real) {
    final double t = g.tDe(real);
    for (final s in g.sonidos) {
      if (_tAntes < s.t && t >= s.t) sfx(s.sfx);
    }
    for (final golpe in g.golpes) {
      if (_tAntes < golpe.t && t >= golpe.t) sfx(golpe.fuerza >= 0.8 ? Sfx.impact : Sfx.punch);
    }
    _tAntes = t;
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_medir);
    _parar();
    _reloj.dispose();
    _ms.dispose();
    if (--_vivos == 0) _Escena._soltarCabezas();
    super.dispose();
  }

  /// Respirando y midiéndose: el pecho, las manos y, de pie, las rodillas.
  _Postura _respira(_Postura p, double ms, double fase) {
    final double k = min(1.0, ms / 300);
    final double s = sin(ms / 260 + fase) * k, s2 = sin(ms / 410 + fase * 1.7) * k;
    final double pierna = p.y == null ? 3.2 * s : 0;
    return p.con(
        tronco: p.tronco + 1.8 * s2,
        cabeza: p.cabeza - 1.5 * s2,
        hD: p.hD + 4 * s,
        hT: p.hT - 3 * s2,
        mD: p.mD + pierna,
        rD: p.rD - pierna,
        mT: p.mT + pierna,
        rT: p.rT - pierna);
  }

  /// Sin aire: algo más doblado, las manos más bajas y el pecho que sube y
  /// baja. Solo de pie: en el suelo mandan los agarres.
  _Postura _cansado(_Postura p, double v, double seg, double fase) {
    if (v <= 0 || p.y != null) return p;
    final double resuello = sin(seg * (4.2 + 2.4 * v) + fase) * v;
    return p.con(
        tronco: p.tronco + 5 * v + 2.4 * resuello,
        cabeza: p.cabeza + 3 * v - 1.5 * resuello,
        hD: p.hD - 15 * v + 2.5 * resuello,
        cD: p.cD - 34 * v,
        hT: p.hT - 12 * v + 2 * resuello,
        cT: p.cT - 32 * v);
  }

  void _notar(_Aspecto a, int q) {
    final List<double> c = _castigo[q];
    a
      ..marcas = c[0] >= 14 ? 3 : c[0] >= 8 ? 2 : c[0] >= 3.5 ? 1 : 0
      ..corte = widget.sangra[q] && c[0] > 0
      ..sinAire = widget.cansancio[q] > 0.55
      // A saltos: así no cambia a cada fotograma.
      ..rojezCuerpo = min(1.0, c[1] / 8)
      ..rojezPiernas = min(1.0, c[2] / 7);
  }

  /// Cómo estaban los dos en cada golpe y dónde cayó: no cambia, así que no se
  /// vuelve a calcular en cada fotograma mientras dura el destello.
  final Map<double, (_Huesos, _Huesos)> _crudos = {};
  final Map<int, Offset> _dondePego = {};

  _Fotograma _fotograma(double real) {
    final _Guion g = _coreo!.guion;
    final _Movimiento mov = _mov!;
    final double t = g.tDe(min(real, 1.0));
    final double seg = real * g.ms / 1000;
    final double reposo = max(0.0, real * g.ms - g.ms);

    (_Huesos, _Huesos) crudo(double tt) {
      var (_Postura a, _Postura r, _) = mov.en(tt.clamp(0.0, 1.0));
      a = _cansado(a, widget.cansancio[0], seg, 0);
      r = _cansado(r, widget.cansancio[1], seg, 2.1);
      if (reposo <= 0) return (_Huesos.de(a), _Huesos.de(r));
      return (_Huesos.de(_respira(a, reposo, 0)), _Huesos.de(_respira(r, reposo, pi)));
    }

    (_Huesos, _Huesos) guardado(double tt) => _crudos[tt] ??= crudo(tt);

    (_Huesos, _Huesos) pareja(double tt) {
      final (_Huesos a, _Huesos r) = crudo(tt);
      return g.tocar(tt.clamp(0.0, 1.0), a, r, guardado);
    }

    final (_, _, _Postura? arbitro) = mov.en(t);
    final (_Huesos a, _Huesos b) = pareja(t);

    final double apuro = g.apuroEn(t);
    Offset? dondeAprieta;
    double dueleA = 0, dueleB = 0;
    for (final x in _coreo!.apretones) {
      if (t < x.desde || t > x.hasta || apuro <= 0) continue;
      final _Huesos recibe = x.quien == 0 ? b : a;
      dondeAprieta = switch (x.junta) {
        _Junta.cuello => Offset.lerp(recibe.cuello, recibe.cabeza, 0.3)!,
        _Junta.codo => recibe.codoD,
        _Junta.hombro => recibe.hombro,
        _Junta.rodilla => recibe.rodillaD,
        _Junta.tobillo => recibe.pieD,
      };
      if (x.quien == 0) {
        dueleB = apuro;
      } else {
        dueleA = apuro;
      }
    }

    if (g.ms > 0 && t > 0.3) print('APURO t=${(t * g.ms).round()}/${g.ms} v=${apuro.toStringAsFixed(2)} a=${a.cadera.dx.toStringAsFixed(2)},${a.cadera.dy.toStringAsFixed(2)} b=${b.cadera.dx.toStringAsFixed(2)},${b.cadera.dy.toStringAsFixed(2)} m=${a.punoT.dx.toStringAsFixed(2)},${b.punoT.dx.toStringAsFixed(2)}');
    final List<_Efecto> efectos = [];
    final List<(int, double)> destellos = [];
    double temblor = 0, fogonazo = 0;
    for (int i = 0; i < g.golpes.length; i++) {
      final _Golpe golpe = g.golpes[i];
      final double edad = (t - golpe.t) * g.ms / 1000;
      if (edad < 0 || edad > 0.6) continue;
      if (golpe.fuerza >= 0.8) destellos.add((i * 977 + g.ms, edad));
      final Offset p = _dondePego[i] ??= () {
        final (_Huesos en1, _Huesos en2) = pareja(golpe.t);
        final _Huesos quien = golpe.delActor ? en1 : en2;
        return golpe.suelo ? Offset(quien.cadera.dx, 0) : quien.parte(golpe.parte);
      }();
      efectos.add(_Efecto(p, edad / 0.6, golpe.fuerza, golpe.suelo, i * 31, golpe.delActor ? 1 : -1));
      if (!golpe.suelo && edad < 0.45) {
        final double duele = golpe.fuerza * (1 - edad / 0.45) * 1.6;
        if (golpe.delActor) {
          dueleB = max(dueleB, duele);
        } else {
          dueleA = max(dueleA, duele);
        }
      }
      if (edad < 0.35) temblor += golpe.fuerza * golpe.fuerza * 6 * (1 - edad / 0.35);
      if (golpe.fuerza >= 1 && !golpe.suelo && edad < 0.12) fogonazo = max(fogonazo, 0.32 * (1 - edad / 0.12));
    }
    // La estela de lo que va muy deprisa: un puño, un pie o una rodilla. Se
    // mira cuánto se ha movido respecto a la cadera, para que un derribo entero
    // no deje rastro de todo.
    final List<(List<Offset>, double)> estelas = [];
    final double paso = 22 / g.ms;
    if (reposo <= 0 && t > 2 * paso && real < 1) {
      // La estela solo enseña el viaje: sin ajustar el contacto, que es lo caro.
      final (_Huesos a0, _Huesos b0) = crudo(t);
      final (_Huesos a1, _Huesos b1) = crudo(t - paso);
      final (_Huesos a2, _Huesos b2) = crudo(t - 2 * paso);
      for (final (_Huesos h, _Huesos h0, _Huesos h1, _Huesos h2) in [(a, a0, a1, a2), (b, b0, b1, b2)]) {
        // Girándose no hay golpe que enseñar, y en la lona los pies no patean:
        // dejaban rayas blancas a ras de suelo.
        if (h0.mira.abs() < 0.95 || h2.mira.abs() < 0.95 || h0.mira * h2.mira < 0) continue;
        final bool abajo = h0.cadera.dy > -_altoDeAbajo;
        for (final _Parte p in const [_Parte.manoD, _Parte.manoT, _Parte.pieD, _Parte.pieT]) {
          if (abajo && (p == _Parte.pieD || p == _Parte.pieT)) continue;
          final Offset p0 = h0.parte(p), p2 = h2.parte(p);
          final double corre = ((p0 - h0.cadera) - (p2 - h2.cadera)).distance;
          if (corre > 0.12) {
            // Sin tapar el puño: la estela empieza justo detrás.
            final Offset p1 = h1.parte(p);
            estelas.add(([Offset.lerp(h.parte(p), p1, 0.6)!, p1, p2], min(1.0, 0.35 + (corre - 0.12) / 0.18)));
          }
        }
      }
    }
    _notar(_a, 0);
    _notar(_b, 1);
    final (double zoom, Offset previsto) = g.camara(t);
    // De cerca, la cámara va con ellos: el centro, donde estén de verdad.
    final Offset foco = Offset(previsto.dx * 0.3 + (a.cadera.dx + b.cadera.dx) * 0.35, previsto.dy);
    final _Clave k = g.cercanaEn(t);
    return _Fotograma(
      seg: seg,
      lento: 0,
      cortinilla: -1,
      dueleActor: dueleA,
      dueleReceptor: dueleB,
      zoom: zoom,
      foco: foco,
      temblor: Offset(sin(seg * 93) * temblor, cos(seg * 71) * temblor * 0.7),
      actor: a,
      receptor: b,
      arbitro: arbitro == null ? null : _Huesos.de(arbitro),
      capas: g.capasEn(t),
      atrasDelante: g.atrasDelante(t),
      guantesEncima: [
        for (final (bool delActor, _Parte mano) in g.guantesEncima(t))
          if (mano != _Parte.manoT || !(delActor ? k.detrasA : k.detrasB)) (delActor, mano),
      ],
      soloHombro: false,
      detrasA: k.detrasA,
      detrasB: k.detrasB,
      abrazo: k.abrazo,
      rodea: k.rodea,
      arcos: estelas,
      destellos: destellos,
      apuro: apuro,
      dondeAprieta: dondeAprieta,
      aspectoActor: _a,
      aspectoReceptor: _b,
      efectos: efectos,
      fogonazo: fogonazo,
      rayos: 0,
      segRotulo: 0,
      confeti: -1,
      colorConfeti: AppTheme.skin.ink,
      bullicio: (temblor / 6).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double hz = View.maybeOf(context)?.display.refreshRate ?? 60;
    _refrescoUs = 1e6 / (hz.isFinite && hz >= 30 ? hz : 60);
    // Otra pantalla (el resumen de MMA) puede haber dejado otro sitio.
    _lugarDelOnline = _lugarDe2D(widget.deporte);
    _recinto = widget.recinto;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: saltar,
      child: ClipRect(
        child: RepaintBoundary(
          child: ValueListenableBuilder<int>(
            valueListenable: _ms,
            builder: (context, ms, _) {
              final _Guion g = _coreo!.guion;
              final double f = ms / g.ms;
              final Widget dibujo = CustomPaint(size: Size.infinite, painter: _Escena(_fotograma(f), deCerca: true));
              String? cartel;
              if (f < 1 && g.carteles.isNotEmpty) {
                final double t = g.tDe(f);
                for (final c in g.carteles) {
                  if (t >= c.$1 && t <= c.$2) cartel = c.$3;
                }
              }
              if (cartel == null) return dibujo;
              return Stack(fit: StackFit.expand, children: [dibujo, _Rotulo(cartel)]);
            },
          ),
        ),
      ),
    );
  }
}

/// Con qué se llena un combate de tapiz entre lo que se marca.
class _Relleno {
  const _Relleno(this.pie, this.suelo, [this.golpes = const []]);

  final List<Gesto> pie, suelo;
  final List<Accion> golpes;

  static _Relleno de(Estilo2D estilo) => switch (estilo) {
        Estilo2D.judo => const _Relleno([
            Gesto.agarres, Gesto.frenteAFrente, Gesto.amagoDePie, Gesto.tiraYNoMueve, Gesto.frenaConLaCadera,
            Gesto.saltaElBarrido, Gesto.esquivaLaPierna, Gesto.leAplastaLaEntrada, Gesto.tiraDelBrazo, Gesto.cambianDeSitio,
          ], [
            Gesto.tortuga, Gesto.planchado, Gesto.casiSeLevanta, Gesto.pesaEncima, Gesto.leSujetaElBrazo,
            Gesto.ruedanJuntos, Gesto.piernasEnredadas,
          ]),
        Estilo2D.lucha => const _Relleno([
            Gesto.agarres, Gesto.frenteAFrente, Gesto.amagoDePie, Gesto.agachaLaCabeza, Gesto.porLaCintura,
            Gesto.tiraDelBrazo, Gesto.leAplastaLaEntrada, Gesto.cambianDeSitio, Gesto.seCruzan,
          ], [
            Gesto.tortuga, Gesto.planchado, Gesto.levantaUnPalmo, Gesto.pesaEncima, Gesto.casiSeLevanta,
          ]),
        Estilo2D.jiujitsu || Estilo2D.sinKimono => const _Relleno([
            Gesto.agarres, Gesto.frenteAFrente, Gesto.amagoDePie, Gesto.porDebajoYFuera, Gesto.saltaALaGuardia,
            Gesto.seSienta, Gesto.deRodillas, Gesto.porLaCintura, Gesto.cambianDeSitio,
          ], [
            Gesto.levantaLaCadera, Gesto.tiraDeLaPierna, Gesto.aprietaElCuello, Gesto.piernasEnredadas,
            Gesto.leSujetaElBrazo, Gesto.ruedanJuntos, Gesto.pesaEncima, Gesto.tortuga,
          ]),
        Estilo2D.karate => const _Relleno([
            Gesto.botando, Gesto.amagoDeMano, Gesto.cambianDeSitio, Gesto.jabAlAire, Gesto.seCruzan,
            Gesto.frenaLaPatada,
          ], [], [Accion.directo, Accion.jab, Accion.patadaCuerpo, Accion.patadaAlta]),
        Estilo2D.taekwondo => const _Relleno([
            Gesto.botando, Gesto.teepAlAire, Gesto.patadaQuePasa, Gesto.frenaLaPatada, Gesto.giroQuePasa,
            Gesto.cambianDeSitio,
          ], [], [Accion.patadaCuerpo, Accion.patadaAlta]),
        Estilo2D.kick || Estilo2D.boxeo => const _Relleno([
            Gesto.amagoDeMano, Gesto.jabAlAire, Gesto.cambianDeSitio, Gesto.teepAlAire, Gesto.seCruzan,
            Gesto.frenaLaPatada,
          ], [], [Accion.jab, Accion.directo, Accion.patadaBaja, Accion.patadaCuerpo]),
      };
}

/// El rótulo de un gran momento, arriba del todo para no tapar la pelea.
class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
          child: DecoratedBox(
            decoration: const ShapeDecoration(
              color: Color(0xE6140A0D),
              shape: CintaBorder(side: BorderSide(color: AppColors.oroLogo, width: 1.5)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Tx(texto, textAlign: TextAlign.center, style: AppTheme.display(size: 18, color: AppColors.oroLogo)),
            ),
          ),
        ),
      );
}
