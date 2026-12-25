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

  /// Las veces que se ha visto cada cosa, para no repetirla seguida.
  final Map<Object, int> _veces = {};
  int turno(Object de, [int salto = 0]) => salto + (_veces[de] = (_veces[de] ?? -1) + 1);

  /// La manera de estar en la posición, y si el clinch es contra la reja
  /// (-1 la de la izquierda, 1 la de la derecha).
  int ver = 0, reja = 0;

  void posicion(FightState p) {
    if (p != posSuelo) ver = turno(('ver', p));
    posSuelo = p;
  }

  /// En qué posición del suelo están.
  FightState posSuelo = FightState.groundGuard;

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
        _Sitio.suelo => _lados(arriba, _enElSuelo(posSuelo, ver).$1, _enElSuelo(posSuelo, ver).$2),
      };

  /// Entrando a por el otro, aunque todavía estén de pie.
  bool abrazando = false;

  /// El que pega con el brazo de atrás: ese no se le esconde.
  int? suelta;

  void clave(num ms, _Par p, {Curve curva = Curves.easeInOut, _Capas? capas, _Llave? llave, int de = 0}) {
    double t = _t(ms);
    if (claves.isNotEmpty && t <= claves.last.t) t = min(1.0, claves.last.t + 1e-6);
    final bool juntos = abrazando || sitio != _Sitio.pie;
    // En una llave se esconde el brazo de quien la hace, si rodea algo.
    final bool rodeaAlgo = llave != null && llave.junta != _Junta.codo;
    final bool cuello = llave != null && llave.junta == _Junta.cuello && llave.capas == _Capas.receptorDelante;
    claves.add(_Clave(t, p.$1, p.$2,
        arbitro: arbitro,
        curva: curva,
        capas: capas ?? _capasDelSuelo(),
        detrasA: llave != null ? rodeaAlgo && de == 0 : juntos && suelta != 0,
        detrasB: llave != null ? rodeaAlgo && de == 1 : juntos && suelta != 1,
        abrazo: llave == null && juntos,
        rodea: cuello ? de : null));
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
    clave(ini, neutro());
    if (sitio == _Sitio.suelo) {
      _pegaEnElSuelo(s, turno(('suelo', posSuelo), q + s.asalto));
      return;
    }
    final double cerca = sitio == _Sitio.clinch ? 0.17 : 0.30;
    final double dir = q == 0 ? 1 : -1;
    final bool dePie = sitio == _Sitio.pie;
    final List<_Manera> maneras = _manerasDe(s.accion, s.zona, dePie: dePie);
    final _Manera como = maneras[turno(s.accion, s.asalto - 1) % maneras.length];
    if (como.parte == _Parte.manoT || como.parte == _Parte.codoT) suelta = q;
    double fuerza = switch (s.accion) {
      Accion.jab => 0.4,
      Accion.directo || Accion.golpeEnElSuelo => 0.55,
      Accion.patadaBaja => 0.6,
      Accion.gancho || Accion.uppercut || Accion.patadaCuerpo => 0.65,
      Accion.codo || Accion.rodilla => 0.7,
      _ => 0.85,
    };
    final _Postura actua = como.pose.en(-cerca + 0.15 + rumbo * dir);
    final double xr = cerca + rumbo * dir;
    final _Postura recibe = s.acierta
        ? _encaja(s.zona, xr + 0.04, fuerza, turno(('encaja', s.zona), q))
        : _defiende(s.zona, xr + 0.02, turno('defiende', s.asalto + q), dePie: dePie);
    if (como.giro) {
      // Da la espalda un instante antes de soltarlo.
      clave(ini + d * 0.24, _lados(q, _cargaP.en(-cerca + 0.08 + rumbo * dir, -1), _guardia(xr, -1)), curva: Curves.easeIn);
      fuerza = min(1, fuerza + 0.15);
    }
    final _Par sale = _lados(q, actua, s.acierta ? _guardia(xr, -1) : recibe);
    final _Par vuelve = _lados(q, actua, recibe);
    clave(ini + d * 0.52, sale, curva: Curves.easeIn);
    clave(ini + d * 0.70, vuelve, curva: Curves.easeOut);
    if (s.acierta) {
      golpe(ini + d * 0.52, como.parte, fuerza, q);
      if (fuerza >= 0.8) plano(ini + d * 0.52, zoom: 1.24);
    } else {
      sonido(ini + d * 0.45, Sfx.whoosh);
    }
  }

  void _pegaEnElSuelo(Suceso s, int v) {
    final int q = s.quien;
    suelta = q;
    final double d = s.accion.ms.toDouble();
    final double ini = s.ms.toDouble();
    final _Parte parte;
    if (q == arriba) {
      final g = _golpeDesdeArriba(posSuelo, v, s.acierta, ver);
      parte = g.parte;
      clave(ini + d * 0.26, _lados(q, g.carga.$1, g.carga.$2));
      clave(ini + d * 0.52, _lados(q, g.cae.$1, g.cae.$2), curva: Curves.easeIn);
      clave(ini + d * 0.72, _lados(q, g.cae.$1, g.cae.$2));
    } else {
      // Desde abajo, con el brazo o con el codo.
      final _Par base = _enElSuelo(posSuelo, ver);
      parte = v.isEven ? _Parte.manoT : _Parte.codoT;
      final _Postura a = v.isEven ? base.$2.con(hD: 100, cD: 100) : base.$2.con(hT: 110, cT: 240, cabeza: 34);
      final _Par pega = _lados(q, a, s.acierta ? base.$1.con(tronco: base.$1.tronco - 16) : base.$1.con(tronco: base.$1.tronco - 4, cabeza: -20));
      clave(ini + d * 0.52, pega, curva: Curves.easeIn);
      clave(ini + d * 0.70, pega, curva: Curves.easeOut);
    }
    if (s.acierta) {
      golpe(ini + d * 0.52, parte, 0.55, q);
    } else {
      sonido(ini + d * 0.45, Sfx.whoosh);
    }
  }

  /// Entre golpe y golpe no se quedan de estatua: en el suelo pelean la
  /// posición, en el clinch se empujan y de pie se miden y se amagan.
  void bregar(double desde, double hasta) {
    int vez = (desde ~/ 900) % 12;
    for (double t = desde + 520; t < hasta - 450; t += 900) {
      // De pie y agarrados, además, se van moviendo por la jaula.
      final double r = rumbo + 0.06 * sin(t / 1900);
      _Par par(_Postura a, _Postura b) => (_mover(a, r), _mover(b, r));
      final _Par p = switch (sitio) {
        _Sitio.pie => par(_bregaDePie(vez).$1, _bregaDePie(vez).$2),
        _Sitio.clinch => reja == 0
            ? par(_bregaEnElClinch(vez).$1, _bregaEnElClinch(vez).$2)
            : () {
                final _Par c = _contraLaReja(vez, reja);
                return par(c.$1, c.$2);
              }(),
        _Sitio.suelo => () {
            final _Par g = _bregaEnElSuelo(posSuelo, vez, ver);
            return _lados(arriba, g.$1, g.$2);
          }(),
      };
      clave(t, p);
      vez++;
      // Cada tanto, en el suelo se recolocan sin cambiar de posición.
      if (sitio == _Sitio.suelo && vez % 3 == 0) ver++;
    }
  }

  void accion(Suceso s, ResultadoOnline r, int n) {
    final int q = s.quien, o = 1 - q;
    final double ini = s.ms.toDouble(), d = s.accion.ms.toDouble();
    // Dan vueltas por la jaula, despacio.
    rumbo = 0.24 * sin(n * 0.55);
    final _Sitio debe = switch (s.posicion) {
      FightState.standing => _Sitio.pie,
      FightState.clinch => _Sitio.clinch,
      _ => _Sitio.suelo,
    };
    if (debe != _Sitio.clinch) {
      reja = 0;
    } else {
      if (sitio != _Sitio.clinch) reja = turno('reja', s.asalto) % 3 - 1;
      // Contra la reja se pelea en el borde de la jaula.
      if (reja != 0) rumbo = 0.5 * reja;
    }
    if (s.accion.index <= Accion.golpeEnElSuelo.index) {
      sitio = debe;
      if (debe == _Sitio.suelo) posicion(s.posicion);
      plano(ini);
      _pega(s);
      suelta = null;
      return;
    }
    plano(ini);
    abrazando = s.accion == Accion.derribo || s.accion == Accion.derriboParado || s.accion == Accion.alSuelo;
    switch (s.accion) {
      case Accion.derribo:
        sitio = _Sitio.pie;
        clave(ini, neutro());
        switch (turno('derribo', s.asalto - 1) % 7) {
          case 0:
            // Entra a las piernas, lo levanta y lo estampa.
            clave(ini + d * 0.22, _lados(q, _shootP.en(-0.10), _guardia(0.28, -1)), curva: Curves.easeIn, capas: _Capas.normal);
            clave(ini + d * 0.45, _lados(q, _levantarP.en(0.06), _alzadoP.en(0.16, -1)), capas: _Capas.normal);
          case 1:
            // Doble pierna empujando hasta que cae.
            clave(ini + d * 0.24, _lados(q, _shootP.en(-0.08), _atrasP.en(0.28, -1)), curva: Curves.easeIn, capas: _Capas.normal);
            clave(ini + d * 0.50, _lados(q, _shootP.con(tronco: 80).en(0.08), _cayendoP.en(0.38, -1)), capas: _Capas.normal);
          case 2:
            // Lo carga al hombro y lo vuelca de cabeza.
            clave(ini + d * 0.22, _lados(q, _shootP.en(-0.06), _guardia(0.28, -1)), curva: Curves.easeIn, capas: _Capas.normal);
            clave(ini + d * 0.48, _lados(q, _levantarP.con(tronco: -6).en(0.04), _alzadoAltoP.en(0.14, -1)), capas: _Capas.normal);
          case 3:
            // Lo engancha del cuerpo y le barre la pierna.
            clave(ini + d * 0.24, _lados(q, _clinchP.en(-0.10), _clinchP.en(0.20, -1)), curva: Curves.easeIn, capas: _Capas.normal);
            clave(ini + d * 0.48, _lados(q, _clinchP.con(tronco: 34, mD: 55, rD: 40).en(-0.02), _cayendoP.en(0.26, -1)), capas: _Capas.normal);
          case 4:
            // Suplex: se arquea hacia atrás con él en brazos.
            clave(ini + d * 0.24, _lados(q, _clinchP.en(-0.06), _clinchP.en(0.16, -1)), curva: Curves.easeIn, capas: _Capas.normal);
            clave(ini + d * 0.50,
                _lados(q, _levantarP.con(tronco: -46, cabeza: -20, y: 0.46).en(0.02), _alzadoP.con(tronco: -30, y: 0.90).en(0.02, -1)),
                capas: _Capas.normal);
          case 5:
            // Le coge una pierna, la levanta y le empuja.
            clave(ini + d * 0.24, _lados(q, _shootP.con(y: 0.30, tronco: 52, hD: 96, cD: 96).en(-0.02), _guardia(0.28, -1)),
                curva: Curves.easeIn, capas: _Capas.normal);
            clave(ini + d * 0.50,
                _lados(q, _levantarP.con(tronco: 20, hD: 70, cD: 100).en(0.0), _guardia(0.30, -1).con(mD: 86, rD: 60, tronco: -20)),
                capas: _Capas.normal);
          case 6:
            // De cadera: se mete debajo y lo voltea por encima.
            clave(ini + d * 0.26, _lados(q, _clinchP.con(tronco: 20, y: 0.40).en(0.02), _clinchP.con(tronco: 40).en(0.14, -1)),
                curva: Curves.easeIn, capas: _Capas.normal);
            clave(ini + d * 0.50, _lados(q, _dobladoP.con(tronco: 84, y: 0.38).en(0.06), _alzadoP.con(tronco: 96, y: 0.74).en(0.10, -1)),
                capas: _Capas.normal);
        }
        clave(ini + d * 0.72, _lados(q, _estampaP.en(0.12), _lonaP.en(0.30, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.72, 0.9, o);
        sonido(ini + d * 0.1, Sfx.whoosh);
        sonido(ini + d * 0.75, Sfx.crowd);
        sitio = _Sitio.suelo;
        posicion(s.posicion);
        arriba = q;
      case Accion.alSuelo:
        clave(ini, neutro());
        clave(ini + d * 0.6, _lados(q, _estampaP.en(0.12), _lonaP.en(0.30, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.6, 0.6, o);
        sitio = _Sitio.suelo;
        posicion(s.posicion);
        arriba = q;
      case Accion.derriboParado:
        clave(ini, neutro());
        clave(ini + d * 0.35, _lados(q, _shootP.en(0.0), _guardia(0.28, -1)), curva: Curves.easeIn);
        final int como = turno('parada', s.asalto - 1) % 3;
        if (como == 0) {
          // Abre las piernas y le cae encima.
          clave(ini + d * 0.65, _lados(q, _tortugaP.en(-0.08), _estampaP.en(0.16, -1)));
        } else if (como == 1) {
          // Le clava la rodilla en el intento.
          clave(ini + d * 0.60, _lados(q, _cayendoP.con(y: 0.34, tronco: 40).en(-0.10), _rodillazoP.en(0.14, -1)));
          golpe(ini + d * 0.60, _Parte.rodillaT, 0.6, o);
          clave(ini + d * 0.84, _lados(q, _guardia(-0.32), _guardia(0.32, -1)));
        } else {
          // Lo frena con los brazos y lo aparta.
          clave(ini + d * 0.58, _lados(q, _shootP.con(tronco: 48, y: 0.36).en(0.02), _voleaP.con(hD: 90, cD: 92, hT: 92, cT: 94).en(0.26, -1)));
          clave(ini + d * 0.82, _lados(q, _atrasP.en(-0.34), _guardia(0.34, -1)));
        }
        sonido(ini + d * 0.3, Sfx.whoosh);
      case Accion.intentoDeSumision:
        final List<_Llave> llaves = sitio == _Sitio.suelo
            ? [
                _llaveDe(ArmaDeFinal.mataleon),
                _llaveDe(ArmaDeFinal.armbar),
                _llaveBrazoYCabeza,
                _llaveDe(ArmaDeFinal.kimura),
                _llaveDe(ArmaDeFinal.triangulo),
                _llaveNorteSur,
              ]
            : [_llaveDe(ArmaDeFinal.guillotina)];
        _llave(q, llaves[turno('llave', s.asalto - 1) % llaves.length], ini, d, fin: false);
      case Accion.caida:
        sitio = _Sitio.pie;
        final double dir = q == 0 ? 1 : -1;
        final double x = rumbo * dir;
        clave(ini, neutro());
        final int como = turno('caida', s.asalto - 1);
        final _Postura enElSuelo = switch (como % 3) {
          0 => _sentadoP,
          1 => _arrodilladoP,
          _ => _bocaAbajoP,
        };
        final (_Postura tumba, _Parte con) = switch (como % 4) {
          0 => (_directoP, _Parte.manoT),
          1 => (_patadaAltaP, _Parte.pieT),
          2 => (_uppercutP, _Parte.manoT),
          _ => (_ganchoP, _Parte.manoT),
        };
        clave(ini + d * 0.14, _lados(q, tumba.en(-0.04 + x), _guardia(0.30 + x, -1)), curva: Curves.easeIn);
        golpe(ini + d * 0.14, con, 1, q);
        clave(ini + d * 0.32, _lados(q, _guardia(-0.14 + x), _cayendoP.en(0.40 + x, -1)), curva: Curves.easeIn);
        clave(ini + d * 0.46, _lados(q, _guardia(-0.14 + x), enElSuelo.en(0.44 + x, -1)), curva: Curves.easeIn);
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
          if (turno('levantarse').isEven) {
            clave(ini + d * 0.55, _lados(q, _rodillaP.en(-0.30), _rodillaP.en(0.30, -1)), capas: _Capas.normal);
          } else {
            // Se apoya en la mano y sale hacia atrás mientras el otro lo suelta.
            clave(ini + d * 0.40, _lados(q, _sentadoP.en(-0.20), _enGuardiaP.en(0.26, -1)), capas: _Capas.normal);
            clave(ini + d * 0.70, _lados(q, _agacheP.en(-0.38), _rodillaP.en(0.32, -1)), capas: _Capas.normal);
          }
        }
        sitio = _Sitio.pie;
      case Accion.pase:
        clave(ini, neutro());
        final _Par medio = _lados(q, _shootP.con(y: 0.16).en(0.34), _cayendoP.en(0.34, -1));
        clave(ini + d * 0.5, medio, capas: _Capas.normal);
        posicion(s.posicion);
        arriba = q;
      case Accion.finDeLaPelea:
        _final(s, r);
        return;
      default:
        break;
    }
    abrazando = false;
    clave(ini + d, neutro());
    plano(ini + d);
  }

  void _llave(int q, _Llave l, double ini, double d, {required bool fin}) {
    _Par de(_Par p) => _lados(q, p.$1, p.$2);
    // Vista desde B, la capa que iba delante cambia de dueño.
    final _Capas capas = q == 0
        ? l.capas
        : (l.capas == _Capas.receptorDelante ? _Capas.normal : _Capas.receptorDelante);
    clave(ini, neutro());
    for (final (double f, _Par par) in [(0.25, l.agarrado), (0.45, l.apretando), (0.62, l.agarrado), (0.80, l.apretando)]) {
      clave(ini + d * f, de(par), capas: capas, llave: l, de: q);
    }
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
      // Cae de espaldas, de bruces o se queda sentado.
      final _Postura quedaAsi = switch ((s.ms ~/ 100 + s.asalto) % 3) {
        0 => _lonaP,
        1 => _bocaAbajoP,
        _ => _sentadoP.con(tronco: -20, cabeza: 34),
      };
      clave(ini + d * 0.26, _lados(q, _guardia(-0.10 + x), quedaAsi.en(0.46 + x, -1)), curva: Curves.easeIn, capas: _Capas.normal);
      porrazo(ini + d * 0.26, 0.8, o);
      arbitro = para;
      clave(ini + d * 0.50, _lados(q, _victoriaP.en(-0.20 + x), quedaAsi.en(0.46 + x, -1)), capas: _Capas.normal);
    }
    final _Par ultimo = (claves.last.a, claves.last.r);
    // El que gana no se queda quieto: salta con los brazos arriba.
    final double xg = q == 0 ? ultimo.$1.x : ultimo.$2.x;
    _Par salta(_Postura g) => q == 0 ? (g.en(xg), ultimo.$2) : (ultimo.$1, g.en(xg, -1));
    final List<_Postura> fiesta = switch ((s.ms ~/ 7 + s.asalto) % 6) {
      // Señala al cielo, saca músculo o se deja caer de rodillas rendido.
      3 => [_brazoArriba(0).con(tronco: -12, cabeza: -30), _esperaP.con(cabeza: -34, hT: 172, cT: 178), _brazoArriba(0)],
      4 => [
          _retaP.con(hD: 92, cD: 186, hT: 88, cT: 184, tronco: -4),
          _retaP.con(hD: 70, cD: 120, tronco: 18, cabeza: 6),
          _retaP.con(hD: 92, cD: 186, hT: 88, cT: 184),
        ],
      5 => [_arrodilladoP.con(tronco: 34, cabeza: 40), _arrodilladoP.con(tronco: -16, cabeza: -34, hD: 40, cD: 60), _arrodilladoP],
      // Salta, cae de rodillas o se encara con la grada.
      0 => [_victoria2P, _victoriaP, _victoria2P],
      1 => [_arrodilladoP.con(tronco: -8, cabeza: -26, hD: 160, cD: 178, hT: 150, cT: 170), _arrodilladoP, _victoriaP],
      _ => [_retaP, _brazoArriba(0), _retaP],
    };
    clave(ini + d * 0.66, salta(fiesta[0]), capas: _Capas.normal);
    clave(ini + d * 0.82, salta(fiesta[1]), capas: _Capas.normal);
    clave(ini + d, salta(fiesta[2]), capas: _Capas.normal);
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
  // Si hay sitio, el asalto empieza chocando los guantes.
  if (sucesos.isNotEmpty && sucesos.first.ms >= 850) {
    m.clave(380, (_jabP.con(tronco: 10, hD: 84, cD: 96).en(-0.19), _jabP.con(tronco: 10, hD: 84, cD: 96).en(0.19, -1)));
    m.clave(760, m.neutro());
    libre = 760;
  }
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
      m._llave(s.quien, _llaveDe(arma), s.ms.toDouble(), s.accion.ms.toDouble(), fin: true);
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
    // Con la campana, cada uno se va andando a su esquina.
    m.clave(kMsPorAsalto + 250, m.neutro());
    const int pasosAEsquina = 5;
    for (int k = 1; k <= pasosAEsquina; k++) {
      final double x = 0.32 + 0.55 * k / pasosAEsquina;
      final double fase = k.isEven ? 1 : -1;
      m.clave(kMsPorAsalto + 450 + (total - kMsPorAsalto - 450) * k / pasosAEsquina,
          (_andar(-x, fase).en(-x, -1), _andar(x, -fase).en(x)), curva: Curves.linear);
    }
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
