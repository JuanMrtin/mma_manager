// Convierte un asalto del guion online (guion_pelea.dart) en un guion del
// dibujo: una clave por cada postura, sus golpes, la cámara y el árbitro.
// Todo se escribe «con el que actúa a la izquierda»; si actúa B, se refleja.
part of 'escena.dart';

/// El tiempo que sigue animado después de la campana, para que el final se vea.
const int _kColaMs = 2500;

enum _Sitio { pie, clinch, suelo }

typedef _Par = (_Postura, _Postura);

class _Llave {
  final _Par agarrado, apretando;
  final _Capas capas;
  final _Junta junta;
  final List<_Agarre> agarres;
  const _Llave(this.agarrado, this.apretando, this.capas, this.junta, this.agarres);
}

_Llave _llaveDe(ArmaDeFinal arma) => switch (arma) {
      ArmaDeFinal.armbar => _Llave(
          (_armbarP.en(0.83, -1), _brazoTendidoP.con(cabeza: 25).en(0.19, -1)),
          (_armbarP.con(y: 0.12, tronco: -80, cabeza: 44).en(0.83, -1), _brazoTendidoP.con(cabeza: 30, mD: 138, rD: 44).en(0.19, -1)),
          _Capas.brazoDelReceptor,
          _Junta.codo,
          const [
            _Agarre(_Parte.pieD, _Blanco.pecho, ajuste: Offset(-0.02, -0.03), encima: false),
            _Agarre(_Parte.pieT, _Blanco.higado, ajuste: Offset(-0.05, -0.04), encima: false),
            _Agarre(_Parte.manoD, _Blanco.munecaD),
            _Agarre(_Parte.manoT, _Blanco.antebrazoD),
          ]),
      ArmaDeFinal.triangulo => _Llave(
          (_trianguloP.en(0.12), _trianguladoP.en(0.39, -1)),
          (_trianguloP.con(cabeza: 56, mD: 179, rD: 93).en(0.12), _trianguladoP.con(tronco: 88, cabeza: 52).en(0.39, -1)),
          _Capas.cabezaDelReceptor,
          _Junta.cuello,
          const [
            _Agarre(_Parte.manoD, _Blanco.nuca, ajuste: Offset(0.0, 0.03)),
            _Agarre(_Parte.manoT, _Blanco.nuca, ajuste: Offset(-0.03, 0.0)),
          ]),
      ArmaDeFinal.guillotina => _Llave(
          (_guillotinaP.en(-0.08), _guillotinadoP.en(0.30, -1)),
          (_guillotinaP.con(y: 0.5, tronco: -32, cabeza: 25).en(-0.08), _guillotinadoP.con(y: 0.56, cabeza: 35).en(0.30, -1)),
          _Capas.receptorDelante,
          _Junta.cuello,
          const [
            _Agarre(_Parte.manoD, _Blanco.garganta, codo: _Blanco.nuca, ajusteCodo: Offset(-0.04, 0.02), encima: false),
            _Agarre(_Parte.manoT, _Blanco.munecaD, enSiMismo: true, encima: false),
          ]),
      ArmaDeFinal.kimura => _Llave(
          (_kimuraP.en(0.36, -1), _kimuradoP.en(0.30, -1)),
          (_kimuraP.con(tronco: 22, hD: 105, cD: -20, hT: 95, cT: -25).en(0.36, -1), _kimuradoP.con(hD: -138, cD: 172, cabeza: -28).en(0.30, -1)),
          _Capas.normal,
          _Junta.hombro,
          const [_Agarre(_Parte.manoD, _Blanco.munecaD), _Agarre(_Parte.manoT, _Blanco.antebrazoD)]),
      _ => _Llave(
          (_estrangulaP.en(0.10), _atrapadoP.en(0.24)),
          (_aprieta(0.10), _atrapado2P.en(0.24)),
          _Capas.receptorDelante,
          _Junta.cuello,
          const [
            _Agarre(_Parte.manoD, _Blanco.nuca, codo: _Blanco.menton, ajusteCodo: Offset(0.02, -0.045), ajuste: Offset(0.0, -0.05), encima: false),
            _Agarre(_Parte.manoT, _Blanco.nuca, ajuste: Offset(-0.02, 0.03), encima: false),
          ]),
    };

/// Los agarres vistos desde el otro lado, cuando quien hace la llave es B.
List<_Agarre> _delOtro(List<_Agarre> l) => [
      for (final x in l)
        _Agarre(x.parte, x.blanco,
            delActor: !x.delActor, encima: x.encima, ajuste: x.ajuste, codo: x.codo, ajusteCodo: x.ajusteCodo, enSiMismo: x.enSiMismo),
    ];

/// Una llave del asalto: cuándo, qué aprieta y a quién.
typedef _Apreton = ({double desde, double hasta, _Junta junta, int quien});

class _Coreografia {
  final _Guion guion;
  final List<_Apreton> apretones;
  const _Coreografia(this.guion, this.apretones);
}

class _Montador {
  final int total;
  _Montador(this.total);

  final List<_Clave> claves = [];
  final List<_Golpe> golpes = [];
  final List<_Plano> planos = [];
  final List<_Sonido> sonidos = [];
  final List<_Agarres> agarres = [];
  final List<(double, double)> apuro = [];
  final List<_Apreton> apretones = [];

  _Sitio sitio = _Sitio.pie;

  /// Quién está encima en el suelo.
  int arriba = 0;

  /// Lo que se han desplazado los dos por la jaula.
  double rumbo = 0;
  _Postura? arbitro;

  double _t(num ms) => (ms / total).clamp(0.0, 1.0);

  /// De «el que actúa a la izquierda» a (A, B).
  _Par _lados(int quien, _Postura actua, _Postura recibe) =>
      quien == 0 ? (actua, recibe) : (recibe.espejo(), actua.espejo());

  _Postura _mover(_Postura p, double dx) => p.en(p.x + dx, p.mira);

  _Capas _capasDelSuelo() => sitio == _Sitio.suelo && arriba == 1 ? _Capas.receptorDelante : _Capas.normal;

  /// Cómo están cuando nadie hace nada.
  _Par neutro() => switch (sitio) {
        _Sitio.pie => (_mover(_guardia(-0.30), rumbo), _mover(_guardia(0.30, -1), rumbo)),
        _Sitio.clinch => (_mover(_clinchP.en(-0.17), rumbo), _mover(_clinchP.en(0.17, -1), rumbo)),
        _Sitio.suelo => _lados(arriba, _montadoP.en(0.36), _abajoP.en(0.30, -1)),
      };

  void clave(num ms, _Par p, {Curve curva = Curves.easeInOut, _Capas? capas}) {
    double t = _t(ms);
    if (claves.isNotEmpty && t <= claves.last.t) t = min(1.0, claves.last.t + 1e-6);
    claves.add(_Clave(t, p.$1, p.$2, arbitro: arbitro, curva: curva, capas: capas ?? _capasDelSuelo()));
  }

  void plano(num ms, {double? zoom}) {
    final (double z, double x, double y) = switch (sitio) {
      _Sitio.pie => (1.08, rumbo, -0.46),
      _Sitio.clinch => (1.18, rumbo, -0.5),
      _Sitio.suelo => (1.24, arriba == 0 ? 0.3 : -0.3, -0.26),
    };
    planos.add(_Plano(_t(ms), zoom ?? z, x, y));
  }

  void golpe(num ms, _Parte parte, double fuerza, int quien) =>
      golpes.add(_Golpe(_t(ms), parte, fuerza, delActor: quien == 0));

  /// Alguien cae a la lona.
  void porrazo(num ms, double fuerza, int quienCae) =>
      golpes.add(_Golpe(_t(ms), _Parte.cadera, fuerza, delActor: quienCae == 0, suelo: true));

  void sonido(num ms, Sfx s, {bool vibra = false}) => sonidos.add(_Sonido(_t(ms), s, vibra: vibra));

  void _pega(Suceso s) {
    final int q = s.quien;
    final double d = s.accion.ms.toDouble();
    final double ini = s.ms.toDouble();
    final (_Postura pose, _Parte parte, double fuerza) = switch (s.accion) {
      Accion.jab => (_jabP, _Parte.manoD, 0.4),
      Accion.directo => (_directoP, _Parte.manoT, 0.55),
      Accion.gancho => (_ganchoP, _Parte.manoT, 0.65),
      Accion.uppercut => (_uppercutP, _Parte.manoT, 0.65),
      Accion.codo => (_codoP, _Parte.codoT, 0.7),
      Accion.rodilla => (_rodillazoP, _Parte.rodillaT, 0.7),
      Accion.patadaBaja => (_patadaBajaP, _Parte.pieT, 0.6),
      Accion.patadaCuerpo => (_patadaP, _Parte.pieT, 0.65),
      Accion.patadaAlta => (_patadaAltaP, _Parte.pieT, 0.85),
      _ => (_golpeAbajoP, _Parte.manoT, 0.55),
    };
    clave(ini, neutro());
    final _Par sale, vuelve;
    if (sitio == _Sitio.suelo) {
      if (q == arriba) {
        sale = _lados(q, _golpeAbajoP.en(0.36), (s.acierta ? _abajo2P : _abajoP).en(0.30, -1));
      } else {
        // Desde abajo, con el brazo.
        sale = _lados(q, _abajoP.con(hD: 100, cD: 100).en(-0.30), _montadoP.con(tronco: s.acierta ? 8 : 22).en(-0.36, -1));
      }
      vuelve = sale;
    } else {
      final double cerca = sitio == _Sitio.clinch ? 0.17 : 0.30;
      final double dir = q == 0 ? 1 : -1;
      final _Postura actua = pose.en(-cerca + 0.15 + rumbo * dir);
      final double xr = cerca + rumbo * dir;
      final _Postura recibe = !s.acierta
          ? _guardia(xr + 0.07, -1, 1)
          : switch (s.zona) {
              Zona.piernas => _pataTocadaP.en(xr + 0.03, -1),
              Zona.cuerpo => _Postura.lerp(_guardia(xr + 0.02, -1), _dobladoP.en(xr + 0.04, -1), 0.45),
              Zona.cabeza => _tocado(xr + 0.04, -1, fuerza),
            };
      sale = _lados(q, actua, s.acierta ? _guardia(xr, -1) : recibe);
      vuelve = _lados(q, actua, recibe);
    }
    clave(ini + d * 0.52, sale, curva: Curves.easeIn);
    clave(ini + d * 0.70, vuelve, curva: Curves.easeOut);
    if (s.acierta) {
      golpe(ini + d * 0.52, parte, fuerza, q);
      if (fuerza >= 0.8) plano(ini + d * 0.52, zoom: 1.24);
    } else {
      sonido(ini + d * 0.45, Sfx.whoosh);
    }
  }

  /// Entre golpe y golpe no se quedan de estatua: en el suelo pelean la
  /// posición, en el clinch se empujan y de pie se miden.
  void bregar(double desde, double hasta) {
    int vez = 0;
    for (double t = desde + 700; t < hasta - 600; t += 1300) {
      final double v = vez.isEven ? 1 : -1;
      final _Par p = switch (sitio) {
        _Sitio.pie => (
            _mover(_guardia(-0.30 + 0.05 * v), rumbo),
            _mover(_guardia(0.30 + 0.05 * v, -1), rumbo),
          ),
        _Sitio.clinch => (
            _mover(_clinchP.en(-0.17 + 0.06 * v), rumbo),
            _mover(_clinchP.en(0.17 + 0.06 * v, -1), rumbo),
          ),
        // En el suelo, tres cosas: se echa encima a controlar, se yergue a
        // cargar el golpe y trabaja los brazos del de abajo.
        _Sitio.suelo => switch (vez % 3) {
            0 => _lados(arriba, _montadoP.con(tronco: 74, cabeza: 34, hD: 30, cD: 55, hT: 40, cT: 70).en(0.40),
                _abajoP.con(hD: 100, cD: 60, hT: 92, cT: 70, cabeza: 30).en(0.30, -1)),
            1 => _lados(arriba, _montadoP.con(tronco: -8, cabeza: 14, hD: 130, cD: 150, hT: 35, cT: 110).en(0.32),
                _abajo2P.en(0.30, -1)),
            _ => _lados(arriba, _montadoP.con(tronco: 34, cabeza: 30, hD: 45, cD: 20, hT: 70, cT: 35).en(0.37),
                _abajoP.con(y: 0.09, tronco: -84, hD: 120, cD: 100).en(0.29, -1)),
          },
      };
      clave(t, p);
      vez++;
    }
  }

  void accion(Suceso s, ResultadoOnline r, int n) {
    final int q = s.quien, o = 1 - q;
    final double ini = s.ms.toDouble(), d = s.accion.ms.toDouble();
    // Dan vueltas por la jaula, despacio.
    rumbo = 0.16 * sin(n * 0.55);
    final _Sitio debe = switch (s.posicion) {
      FightState.standing => _Sitio.pie,
      FightState.clinch => _Sitio.clinch,
      _ => _Sitio.suelo,
    };
    if (s.accion.index <= Accion.golpeEnElSuelo.index) {
      sitio = debe;
      plano(ini);
      _pega(s);
      return;
    }
    plano(ini);
    switch (s.accion) {
      case Accion.derribo:
        sitio = _Sitio.pie;
        clave(ini, neutro());
        clave(ini + d * 0.22, _lados(q, _shootP.en(-0.10), _guardia(0.28, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        clave(ini + d * 0.45, _lados(q, _levantarP.en(0.06), _alzadoP.en(0.16, -1)), capas: _Capas.normal);
        clave(ini + d * 0.72, _lados(q, _estampaP.en(0.12), _lonaP.en(0.30, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.72, 0.9, o);
        sonido(ini + d * 0.1, Sfx.whoosh);
        sonido(ini + d * 0.75, Sfx.crowd);
        sitio = _Sitio.suelo;
        arriba = q;
      case Accion.alSuelo:
        clave(ini, neutro());
        clave(ini + d * 0.6, _lados(q, _estampaP.en(0.12), _lonaP.en(0.30, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.6, 0.6, o);
        sitio = _Sitio.suelo;
        arriba = q;
      case Accion.derriboParado:
        clave(ini, neutro());
        clave(ini + d * 0.35, _lados(q, _shootP.en(0.0), _guardia(0.28, -1)), curva: Curves.easeIn);
        clave(ini + d * 0.65, _lados(q, _tortugaP.en(-0.08), _estampaP.en(0.16, -1)));
        sonido(ini + d * 0.3, Sfx.whoosh);
      case Accion.intentoDeSumision:
        final ArmaDeFinal arma = sitio == _Sitio.suelo
            ? const [ArmaDeFinal.mataleon, ArmaDeFinal.armbar, ArmaDeFinal.kimura, ArmaDeFinal.triangulo][n % 4]
            : ArmaDeFinal.guillotina;
        _llave(q, arma, ini, d, fin: false);
      case Accion.caida:
        sitio = _Sitio.pie;
        final double dir = q == 0 ? 1 : -1;
        final double x = rumbo * dir;
        clave(ini, neutro());
        clave(ini + d * 0.14, _lados(q, _ganchoP.en(-0.04 + x), _guardia(0.30 + x, -1)), curva: Curves.easeIn);
        golpe(ini + d * 0.14, _Parte.manoT, 1, q);
        clave(ini + d * 0.32, _lados(q, _guardia(-0.14 + x), _cayendoP.en(0.40 + x, -1)), curva: Curves.easeIn);
        clave(ini + d * 0.46, _lados(q, _guardia(-0.14 + x), _sentadoP.en(0.44 + x, -1)), curva: Curves.easeIn);
        porrazo(ini + d * 0.46, 0.6, o);
        clave(ini + d * 0.72, _lados(q, _guardia(-0.16 + x, 1, 0.5), _rodillaP.en(0.44 + x, -1)));
        plano(ini + d * 0.2, zoom: 1.26);
        sonido(ini + d * 0.46, Sfx.crowd, vibra: true);
      case Accion.clinch:
        clave(ini, neutro());
        sitio = _Sitio.clinch;
      case Accion.separacion:
        clave(ini, neutro());
        sitio = _Sitio.pie;
      case Accion.levantarse:
        clave(ini, neutro());
        if (sitio == _Sitio.suelo) {
          clave(ini + d * 0.55, _lados(q, _rodillaP.en(-0.30), _rodillaP.en(0.30, -1)), capas: _Capas.normal);
        }
        sitio = _Sitio.pie;
      case Accion.pase:
        clave(ini, neutro());
        final _Par medio = _lados(q, _shootP.con(y: 0.16).en(0.34), _cayendoP.en(0.34, -1));
        clave(ini + d * 0.5, medio, capas: _Capas.normal);
        arriba = q;
      case Accion.finDeLaPelea:
        _final(s, r);
        return;
      default:
        break;
    }
    clave(ini + d, neutro());
    plano(ini + d);
  }

  void _llave(int q, ArmaDeFinal arma, double ini, double d, {required bool fin}) {
    final _Llave l = _llaveDe(arma);
    _Par de(_Par p) => _lados(q, p.$1, p.$2);
    // Vista desde B, la capa que iba delante cambia de dueño.
    final _Capas capas = q == 0
        ? l.capas
        : (l.capas == _Capas.receptorDelante ? _Capas.normal : _Capas.receptorDelante);
    clave(ini, neutro());
    clave(ini + d * 0.25, de(l.agarrado), capas: capas);
    clave(ini + d * 0.45, de(l.apretando), capas: capas);
    clave(ini + d * 0.62, de(l.agarrado), capas: capas);
    clave(ini + d * 0.80, de(l.apretando), capas: capas);
    final double desde = _t(ini + d * 0.18), hasta = _t(ini + d * (fin ? 1.0 : 0.86));
    agarres.add(_Agarres(desde, hasta, q == 0 ? l.agarres : _delOtro(l.agarres)));
    apuro.addAll([(desde, 0), (_t(ini + d * 0.45), 0.6), (_t(ini + d * 0.62), 0.45), (_t(ini + d * 0.80), 0.85), (hasta, 0)]);
    apretones.add((desde: desde, hasta: hasta, junta: l.junta, quien: q));
    plano(ini + d * 0.35, zoom: fin ? 1.4 : 1.3);
  }

  /// El remate ya se ha visto (o la llave está puesta): cae, el árbitro para y
  /// el ganador lo celebra.
  void _final(Suceso s, ResultadoOnline r) {
    final int q = s.quien, o = 1 - q;
    final double ini = s.ms.toDouble(), d = s.accion.ms.toDouble();
    final double x = rumbo * (q == 0 ? 1 : -1);
    arbitro = _esperaP.en(q == 0 ? 0.95 : -0.95, q == 0 ? -1 : 1);
    final _Postura para = _paraP.en(q == 0 ? 0.55 : -0.55, q == 0 ? -1 : 1);
    if (r.metodo.startsWith('SUB')) {
      // El tapeo y a celebrarlo.
      clave(ini, neutro());
      sitio = _Sitio.pie;
      arbitro = para;
      clave(ini + d * 0.45, _lados(q, _victoriaP.en(-0.16), _sentadoP.en(0.40, -1)), capas: _Capas.normal);
    } else {
      sitio = _Sitio.pie;
      clave(ini + d * 0.12, _lados(q, _guardia(-0.12 + x), _cayendoP.en(0.40 + x, -1)), curva: Curves.easeIn, capas: _Capas.normal);
      clave(ini + d * 0.26, _lados(q, _guardia(-0.10 + x), _lonaP.en(0.46 + x, -1)), curva: Curves.easeIn, capas: _Capas.normal);
      porrazo(ini + d * 0.26, 0.8, o);
      arbitro = para;
      clave(ini + d * 0.50, _lados(q, _victoriaP.en(-0.20 + x), _lonaP.en(0.46 + x, -1)), capas: _Capas.normal);
    }
    final _Par ultimo = (claves.last.a, claves.last.r);
    clave(ini + d, ultimo, capas: _Capas.normal);
    planos.add(_Plano(_t(ini + d * 0.6), 1.2, q == 0 ? 0.1 : -0.1, -0.45));
    sonido(ini + d * 0.3, Sfx.bellEnd);
    sonido(ini + d * 0.5, Sfx.crowd, vibra: true);
  }
}

/// El guion del dibujo de un asalto. [sucesos] son solo los de ese asalto.
_Coreografia _coreografiaDe(List<Suceso> sucesos, ResultadoOnline r) {
  final bool acabaAqui = sucesos.any((s) => s.accion == Accion.finDeLaPelea);
  // Si se acaba antes de tiempo, el dibujo acaba con él; si no, con la campana.
  int total = acabaAqui ? 0 : kMsPorAsalto;
  for (final s in sucesos) {
    total = max(total, s.fin);
  }
  total += acabaAqui ? 800 : _kColaMs;
  final _Montador m = _Montador(total);
  if (acabaAqui) m.arbitro = _arbitroFuera;
  m.clave(0, m.neutro());
  m.plano(0);

  // Hasta dónde está ocupada la pantalla.
  double libre = 0;
  for (int i = 0; i < sucesos.length; i++) {
    final Suceso s = sucesos[i];
    if (s.accion != Accion.finDeLaPelea) m.bregar(libre, s.ms.toDouble());
    libre = s.fin.toDouble();
    // Si lo acaba una llave, el último intento es la llave buena.
    final bool laBuena = s.accion == Accion.intentoDeSumision &&
        acabaAqui &&
        r.metodo.startsWith('SUB') &&
        i + 1 < sucesos.length &&
        sucesos[i + 1].accion == Accion.finDeLaPelea;
    if (laBuena) {
      final ArmaDeFinal arma = r.arma != null && r.arma!.esSumision ? r.arma! : ArmaDeFinal.mataleon;
      m.plano(s.ms);
      m._llave(s.quien, arma, s.ms.toDouble(), s.accion.ms.toDouble(), fin: true);
      continue;
    }
    // El remate a golpes pega con todo.
    final bool remate = acabaAqui &&
        i + 1 < sucesos.length &&
        sucesos[i + 1].accion == Accion.finDeLaPelea &&
        s.accion.index <= Accion.golpeEnElSuelo.index;
    final int antes = m.golpes.length;
    m.accion(s, r, i);
    if (remate && m.golpes.length > antes) {
      final _Golpe g = m.golpes.removeLast();
      m.golpes.add(_Golpe(g.t, g.parte, 1, delActor: g.delActor));
      m.plano(s.ms + s.accion.ms ~/ 2, zoom: 1.34);
    }
  }
  if (!acabaAqui) {
    m.bregar(libre, kMsPorAsalto.toDouble());
    m.sitio = _Sitio.pie;
    m.rumbo = 0;
    m.sonido(kMsPorAsalto, Sfx.bellEnd);
    m.clave(total, m.neutro());
    m.plano(total, zoom: 1);
  }
  m.planos.sort((a, b) => a.t.compareTo(b.t));
  m.apuro.sort((a, b) => a.$1.compareTo(b.$1));
  return _Coreografia(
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
      losDosPegan: true,
    ),
    m.apretones,
  );
}

_Movimiento _calcularMovimiento(_Guion g) => _Movimiento(g);
