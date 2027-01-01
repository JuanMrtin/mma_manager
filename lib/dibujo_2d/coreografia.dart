// Convierte lo que pasa en un tramo en un guion del dibujo: una clave por cada
// postura, sus golpes, la cámara y el árbitro.
part of 'escena.dart';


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
            suelta: x.suelta, delActor: !x.delActor, encima: x.encima, ajuste: x.ajuste, codo: x.codo, ajusteCodo: x.ajusteCodo, enSiMismo: x.enSiMismo),
    ];

/// En el clinch se pelea por los brazos: la nuca, por debajo del brazo y el
/// bíceps. Con A como actor.
List<_Agarre> _agarresDelClinch(int v) => switch (v) {
      // El amarre del boxeo.
      3 => const [
          _Agarre(_Parte.manoD, _Blanco.brazoD),
          _Agarre(_Parte.manoT, _Blanco.higado, encima: false),
          _Agarre(_Parte.manoD, _Blanco.brazoD, delActor: false),
          _Agarre(_Parte.manoT, _Blanco.higado, delActor: false, encima: false),
        ],
      // A tiene las dos manos en la nuca; B le pelea los brazos.
      0 => const [
          _Agarre(_Parte.manoD, _Blanco.nuca),
          _Agarre(_Parte.manoT, _Blanco.nuca, encima: false),
          _Agarre(_Parte.manoD, _Blanco.brazoD, delActor: false),
          _Agarre(_Parte.manoT, _Blanco.higado, delActor: false, encima: false),
        ],
      // Uno por dentro cada uno.
      1 => const [
          _Agarre(_Parte.manoD, _Blanco.nuca),
          _Agarre(_Parte.manoT, _Blanco.higado, encima: false),
          _Agarre(_Parte.manoD, _Blanco.nuca, delActor: false),
          _Agarre(_Parte.manoT, _Blanco.higado, delActor: false, encima: false),
        ],
      // Ahora es B quien manda.
      _ => const [
          _Agarre(_Parte.manoD, _Blanco.brazoD),
          _Agarre(_Parte.manoT, _Blanco.higado, encima: false),
          _Agarre(_Parte.manoD, _Blanco.nuca, delActor: false),
          _Agarre(_Parte.manoT, _Blanco.nuca, delActor: false, encima: false),
        ],
    };

/// En el suelo las manos no flotan: cada uno tiene algo cogido del otro. Con
/// quien está encima como actor.
List<_Agarre> _agarresDelSuelo(FightState p) => switch (p) {
      // El de arriba apoya en el pecho; el de abajo le controla la muñeca y la nuca.
      FightState.groundGuard => const [
          _Agarre(_Parte.manoD, _Blanco.pecho),
          _Agarre(_Parte.manoT, _Blanco.higado, encima: false),
          _Agarre(_Parte.manoD, _Blanco.munecaD, delActor: false),
          _Agarre(_Parte.manoT, _Blanco.nuca, delActor: false, encima: false),
        ],
      // Cruzado: la cabeza del de abajo atrapada y él haciendo marco.
      FightState.groundSideControl => const [
          _Agarre(_Parte.manoD, _Blanco.nuca, encima: false),
          _Agarre(_Parte.manoT, _Blanco.higado),
          _Agarre(_Parte.manoD, _Blanco.pecho, delActor: false),
        ],
      // Por la espalda: un brazo rodea el cuello, el otro cruza el pecho, y el
      // de abajo pelea las manos.
      FightState.groundBack => const [
          _Agarre(_Parte.manoD, _Blanco.nuca,
              codo: _Blanco.menton, ajusteCodo: Offset(0.02, -0.045), ajuste: Offset(0.0, -0.05), encima: false),
          _Agarre(_Parte.manoT, _Blanco.pecho, encima: false),
          _Agarre(_Parte.manoD, _Blanco.antebrazoD, delActor: false),
        ],
      // Montada.
      _ => const [
          _Agarre(_Parte.manoD, _Blanco.pecho),
          _Agarre(_Parte.manoT, _Blanco.pecho, ajuste: Offset(-0.03, 0.03), encima: false),
          _Agarre(_Parte.manoD, _Blanco.higado, delActor: false),
        ],
    };

/// Una llave del asalto: cuándo, qué aprieta y a quién.
typedef _Apreton = ({double desde, double hasta, _Junta junta, int quien});

class _Coreografia {
  final _Guion guion;
  final List<_Apreton> apretones;
  const _Coreografia(this.guion, this.apretones);
}

class _Montador {
  final int total;
  final Estilo2D estilo;
  _Montador(this.total, this.estilo);

  /// La manera de estar de pie en este deporte.
  _Postura _base(double x, [double m = 1, double rebote = 0]) => switch (estilo) {
        Estilo2D.judo => _agarreP.en(x, m),
        Estilo2D.lucha || Estilo2D.sinKimono || Estilo2D.jiujitsu => _luchaP.en(x, m),
        Estilo2D.karate || Estilo2D.taekwondo => _perfilP.con(y: 0.47 - 0.04 * rebote).en(x, m),
        _ => _guardia(x, m, rebote),
      };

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

  /// Lo que se le pide al árbitro (parar, separar, contar); sin nada, ronda.
  _Postura? arbitro;

  /// Lo que llevaban de pelea al empezar el tramo: por dónde va rondando.
  int msAntes = 0;

  /// En boxeo, kickboxing y demás de ring: el árbitro separa y cuenta.
  bool deRing = false;

  /// Las veces que se ha visto cada cosa, para no repetirla seguida. Es la
  /// misma de un minuto al siguiente: si no, cada uno empezaba por los mismos.
  Map<Object, int> veces = {};
  int turno(Object de, [int salto = 0]) => salto + (veces[de] = (veces[de] ?? -1) + 1);

  /// La manera de estar en la posición.
  int ver = 0;

  /// Cómo acabó lo de antes: lo siguiente se monta del lado que menos mueva.
  _Par? ultima;

  /// La escena va en espejo: se mantiene hasta que lo contrario mueva menos.
  bool alReves = false;

  /// Si aquí hay borde contra el que quedarse (en el tapiz, no), quién está
  /// contra él (-1 el de la izquierda, 1 el de la derecha, 0 nadie) y cuánto
  /// se han corrido los dos hacia allí.
  bool conBorde = false;
  int pared = 0;
  double corre = 0;

  /// Por dónde iban (sin contar lo corrido al borde) y lo que aún les separa
  /// de donde los pondría la postura nueva.
  double? lugar;
  double ancla = 0;
  final List<(double, double)> lentos = [];
  final List<(double, double, String)> carteles = [];

  /// Rótulo en el momento [ms]. En el tapiz no: cada deporte tiene sus
  /// palabras y de eso ya habla el texto.
  void cartel(num ms, String texto) {
    if (conBorde) carteles.add((_t(ms), _t(ms + 1100), texto));
  }

  /// Cuántos golpes seguidos mete el mismo, y cuántos se han visto con el otro
  /// contra el borde.
  int _seguidos = 0, _ultimoQuePega = -1, _contraElBordeVan = 0;
  double _msDeLaClave = 0;

  /// Lo que intenta cada uno (0 eres tú).
  List<Tactic> planes = kSinPlan;
  List<double> mandos = kIgualados;
  bool get _conPlan => planes[0] != Tactic.balanced || planes[1] != Tactic.balanced;

  /// De pie, cada uno como quiere pelear: el que presiona va encima, el de la
  /// distancia se sale y da vueltas, y el del derribo amaga a las piernas. A
  /// quien le saca ventaja al otro le sale más veces y se le nota más.
  _Par _bregaDelPlan(int vez) {
    bool leSale(int q) => planes[q] != Tactic.balanced && (vez * 3 + q * 5) % 10 < mandos[q] * 14;
    (double, _Postura) de(int q) {
      final int v = vez + q * 2;
      final double m = mandos[q];
      // Si el otro le está imponiendo lo suyo, se cubre y recula.
      if (!leSale(q)) {
        final bool leAprietan = planes[1 - q] == Tactic.seekKnockout && leSale(1 - q);
        return (leAprietan ? 0.36 : 0.34, leAprietan ? [_atrasP, _bloqueoP][v % 2] : _guardia(0, 1, v.isEven ? 1 : 0));
      }
      return switch (planes[q]) {
        Tactic.seekKnockout => (
            0.34 - 0.18 * m,
            [_cargaP, _guardia(0, 1, 1).con(tronco: 20, cabeza: 8), _jabP.con(hD: 70, cD: 130, tronco: 16), _agacheP.con(tronco: 30, y: 0.43)][v % 4]
          ),
        Tactic.keepDistance => (
            0.34 + 0.24 * m,
            [_atrasP, _guardia(0, 1, 1), _jabLargoP.con(hD: 82, cD: 112, tronco: 14), _ladeoP][v % 4]
          ),
        Tactic.takedownHeavy => (
            0.31,
            [_agacheP, _guardia(0, 1, 1), _agacheP.con(tronco: 34, y: 0.42), _jabP.con(hD: 72, cD: 128, tronco: 20)][v % 4]
          ),
        Tactic.balanced => (0.34, _guardia(0, 1, v.isEven ? 1 : 0)),
      };
    }

    final (double lejosA, _Postura a) = de(0);
    final (double lejosB, _Postura b) = de(1);
    return (a.en(-lejosA, 1), b.en(lejosB, -1));
  }

  /// El que presiona lleva al otro andando hacia el borde; el de la distancia
  /// se sale de él en cuanto puede. Manda el que más ventaja tenga.
  void _mandaElPlan(double ms, int vez) {
    if (pared == 0) {
      for (int q = 0; q < 2; q++) {
        if (planes[q] == Tactic.seekKnockout &&
            planes[1 - q] != Tactic.seekKnockout &&
            mandos[q] >= 0.35 &&
            vez % (mandos[q] > 0.65 ? 2 : 3) == 1) {
          arrimar(ms, q == 0 ? 1 : -1);
        }
      }
      return;
    }
    final int acorralado = pared > 0 ? 1 : 0;
    if (planes[acorralado] == Tactic.keepDistance && mandos[acorralado] >= mandos[1 - acorralado] - 0.1) arrimar(ms, 0);
  }

  /// Cómo se planta cada uno (sale de la pelea) y por dónde empieza a amagar.
  int plante0 = 0, plante1 = 0, desfase = 0;

  /// Alguien pasa a estar contra el borde de [lado], o nadie (0).
  void arrimar(num ms, int lado) {
    if (!conBorde) lado = 0;
    if (lado == pared) return;
    pared = lado;
    _contraElBordeVan = 0;
    if (lado != 0) rumbo = 0;
  }

  /// Repite la última clave tal cual, ya corrida.
  void quietos(num ms) {
    final _Clave u = claves.last;
    double t = _t(ms);
    if (t <= u.t) t = min(1.0, u.t + 1e-6);
    claves.add(_Clave(t, u.a, u.r, arbitro: u.arbitro, capas: u.capas));
  }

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

  /// Nadie se sale de la jaula: si algo de cualquiera de los dos pasa de la
  /// reja, se corren los dos hacia dentro lo que sobre.
  _Par _dentro(_Postura a, _Postura b) {
    if (!conBorde) return (a, b);
    final double borde = _xDelBorde - 0.03;
    double der = 0, izq = 0;
    for (final _Postura p in [a, b]) {
      final _Huesos h = _Huesos.de(p);
      for (final Offset o in [h.cadera, h.punoD, h.punoT, h.pieD, h.pieT, h.rodillaD, h.rodillaT]) {
        der = max(der, o.dx + 0.02 - borde);
        izq = max(izq, 0.02 - borde - o.dx);
      }
      der = max(der, h.cabeza.dx + _rCabeza - borde);
      izq = max(izq, _rCabeza - borde - h.cabeza.dx);
    }
    final double dx = der > 0 ? -der : izq;
    return dx == 0 ? (a, b) : (_mover(a, dx), _mover(b, dx));
  }

  /// Dónde quedó el árbitro: cuando va por libre, anda; no salta.
  double? _juezX;

  _Capas _capasDelSuelo() => sitio == _Sitio.suelo && arriba == 1 ? _Capas.receptorDelante : _Capas.normal;

  /// Elige la manera de estar en el suelo más parecida a como están, para que
  /// volver a la postura de reposo no sea cambiarse de sitio.
  void verComoEstan() {
    if (claves.isEmpty || sitio != _Sitio.suelo) return;
    final _Par u = (claves.last.a, claves.last.r);
    if (!_conAlguienAbajo(u)) return;
    double lejos(int v) {
      final _Par b = _enElSuelo(posSuelo, v);
      final _Par p = _lados(arriba, b.$1, b.$2);
      return min(_cuesta(u, p), _cuesta(u, _enEspejo(p)) + 0.25);
    }

    int mejor = ver;
    double menos = lejos(ver);
    for (int v = ver + 1; v < ver + 6; v++) {
      final double d = lejos(v);
      if (d < menos - 0.4) (mejor, menos) = (v, d);
    }
    ver = mejor;
  }

  /// Cómo están cuando nadie hace nada.
  _Par neutro() => switch (sitio) {
        _Sitio.pie => (_mover(_suPlante(_base(-0.30), plante0), rumbo), _mover(_suPlante(_base(0.30, -1), plante1), rumbo)),
        _Sitio.clinch => (_mover(_clinchP.en(-0.17), rumbo), _mover(_clinchP.en(0.17, -1), rumbo)),
        _Sitio.suelo => _reposoEnElSuelo(),
      };

  _Par _reposoEnElSuelo() {
    verComoEstan();
    final _Par b = _enElSuelo(posSuelo, ver);
    return _lados(arriba, b.$1, b.$2);
  }

  /// Entrando a por el otro, aunque todavía estén de pie.
  bool abrazando = false;

  /// El que pega con el brazo de atrás: ese no se le esconde.
  int? suelta;

  void clave(num ms, _Par p, {Curve curva = Curves.easeInOut, _Capas? capas, _Llave? llave, int de = 0}) {
    double t = _t(ms);
    if (claves.isNotEmpty && t <= claves.last.t) t = min(1.0, claves.last.t + 1e-6);
    final bool juntos = abrazando || sitio != _Sitio.pie;
    // En una llave se esconde el brazo de quien la hace, si rodea algo.
    final bool rodeaAlgo = llave != null && (llave.junta == _Junta.cuello || llave.junta == _Junta.hombro);
    final bool cuello = llave != null && llave.junta == _Junta.cuello && llave.capas == _Capas.receptorDelante;
    // Hacia el borde se va andando, no de un salto.
    final double pasa = max(0, ms - _msDeLaClave) / 1000;
    _msDeLaClave = ms.toDouble();
    final double meta = pared == 0 ? 0 : _correHasta(pared, sitio);
    // Andando, no deslizándose: el centro a la reja, en algo más de un segundo.
    corre += (meta - corre).clamp(-0.95 * pasa, 0.95 * pasa);
    // Nadie aparece en otro sitio: al darse la vuelta, un raspado o un pase
    // cambiaban de lado de golpe. Lo que sobre se deshace poco a poco.
    p = _comoEstaban(p);
    final double medio = (p.$1.x + p.$2.x) / 2;
    // En la lona el que está debajo no resbala: manda su sitio, y el de arriba
    // se mueve alrededor.
    final int abajo = arriba == 0 ? 1 : 0;
    final lecho = _lecho;
    final double? estaban = lugar;
    final _Postura? caido = lecho == null ? null : (lecho.quien == 0 ? p.$1 : p.$2);
    if (lecho != null && (sitio == _Sitio.suelo ? lecho.quien == abajo : caido!.alto < 0.12)) {
      final double falta = lecho.x - caido!.x;
      ancla = falta - falta.clamp(-0.08 * pasa, 0.08 * pasa);
    } else if (estaban != null) {
      final double vel = sitio == _Sitio.suelo ? 0.45 : 1.1;
      final double falta = estaban - medio;
      ancla = falta - falta.clamp(-vel * pasa, vel * pasa);
    }
    _Postura? juez = arbitro;
    if (juez != null && juez.x.abs() <= 1.5 && ancla != 0) juez = juez.en((juez.x + ancla).clamp(-1.4, 1.4), juez.mira);
    if (juez == null) {
      final double centro = medio + ancla + corre;
      juez = _ronda(centro, ms.toDouble());
      final double? antes = _juezX;
      if (antes != null) {
        final double x = antes + (juez.x - antes).clamp(-0.8 * pasa, 0.8 * pasa);
        juez = juez.en(x, x > centro ? -1 : 1);
      }
    } else if (corre != 0 && juez.x.abs() > 1.5) {
      // Fuera de plano se queda fuera: la cámara se va hacia el borde y no
      // tiene que colarse (antes cruzaba la pantalla de un salto).
      if (juez.x.sign == corre.sign) juez = juez.en(juez.x + corre, juez.mira);
    } else if (corre != 0) {
      // Si está encima de ellos (para, separa), se mueve con ellos; si mira de
      // lejos, se queda del lado de dentro, sin meterse en medio.
      // Cerca o lejos lo dice la posición que se pidió, no la ya corrida: si
      // no, de una clave a la siguiente cambiaba de idea y cruzaba de un lado
      // a otro.
      final double k = arbitro!.x.abs() > 0.6 ? (corre.abs() / 0.5).clamp(0.0, 1.0) : 0;
      final double lejos = corre - corre.sign * 1.1;
      final double x = (juez.x + corre) * (1 - k) + lejos * k;
      juez = juez.en(x.clamp(-1.4, 1.4), k > 0.5 ? (corre > 0 ? 1 : -1) : juez.mira);
    }
    _juezX = juez.x;
    final _Par puestos = _dentro(_mover(p.$1, corre + ancla), _mover(p.$2, corre + ancla));
    lugar = (puestos.$1.x + puestos.$2.x) / 2 - corre;
    // Quién está en la lona: el de debajo o, ya fuera de la pelea, el que
    // sigue tendido (no resbala mientras el otro celebra).
    final int? tendido = sitio == _Sitio.suelo ? abajo : (puestos.$2.alto < 0.12 ? 1 : (puestos.$1.alto < 0.12 ? 0 : null));
    _lecho = tendido == null ? null : (quien: tendido, x: (tendido == 0 ? puestos.$1.x : puestos.$2.x) - corre);
    _incorporarse(t, puestos, juez);
    claves.add(_Clave(t, puestos.$1, puestos.$2,
        arbitro: juez,
        curva: curva,
        capas: capas ?? _capasDelSuelo(),
        detrasA: llave != null ? rodeaAlgo && de == 0 : juntos && suelta != 0,
        detrasB: llave != null ? rodeaAlgo && de == 1 : juntos && suelta != 1,
        abrazo: llave == null && juntos,
        rodea: cuello ? de : null));
  }

  /// En la lona nada se vuelve del revés: si la postura que viene se parece
  /// más a la de antes vista en un espejo (al acabar una proyección se veía a
  /// los dos dar la vuelta sobre sí mismos), se monta en espejo.
  _Par _comoEstaban(_Par p) {
    final _Par? antes = claves.isEmpty ? ultima : (claves.last.a, claves.last.r);
    if (antes == null || !_conAlguienAbajo(antes) || !_conAlguienAbajo(p)) {
      if (!_conAlguienAbajo(p)) alReves = false;
      return alReves ? _enEspejo(p) : p;
    }
    final _Par vuelta = _enEspejo(p);
    final _Par sigue = alReves ? vuelta : p, cambia = alReves ? p : vuelta;
    if (_cuesta(antes, cambia) >= _cuesta(antes, sigue) - 0.25) return sigue;
    alReves = !alReves;
    return cambia;
  }

  bool _conAlguienAbajo(_Par p) => min(p.$1.alto, p.$2.alto) < _altoDeAbajo;

  _Par _enEspejo(_Par q) {
    final double medio = (q.$1.x + q.$2.x) / 2;
    _Postura una(_Postura r) => r.en(2 * medio - r.x, -r.mira);
    return (una(q.$1), una(q.$2));
  }

  /// Cuánto hay que moverse de una pareja a otra, mirando desde el medio de
  /// los dos. El que está debajo pesa el doble.
  double _cuesta(_Par de, _Par a) {
    final List<_Huesos> x = [_Huesos.de(de.$1), _Huesos.de(de.$2)], y = [_Huesos.de(a.$1), _Huesos.de(a.$2)];
    final Offset mx = Offset((x[0].cadera.dx + x[1].cadera.dx) / 2, 0), my = Offset((y[0].cadera.dx + y[1].cadera.dx) / 2, 0);
    double suma = 0;
    for (int i = 0; i < 2; i++) {
      final _Huesos p = x[i], q = y[i];
      double entre(Offset u, Offset v) => (u - mx - (v - my)).distance;
      final double una = entre(p.cadera, q.cadera) + entre(p.cabeza, q.cabeza) + (entre(p.pieD, q.pieD) + entre(p.pieT, q.pieT)) * 0.3;
      suma += i == (arriba == 0 ? 1 : 0) ? una * 2 : una;
    }
    return suma;
  }

  /// Dónde está el de debajo (sin contar lo corrido al borde).
  ({int quien, double x})? _lecho;

  /// Si de [a] a [b] un cuerpo bajo cambia la cabeza de lado. Rodar (de
  /// espaldas a boca abajo, con la cabeza donde estaba) no lo es.
  bool _cambiaDeCabeza(_Postura a, _Postura b) {
    if (a.mira * b.mira >= 0 || min(a.alto, b.alto) >= _altoDeAbajo) return false;
    double lado(_Postura p) {
      final _Huesos h = _Huesos.de(p);
      return h.cabeza.dx - h.cadera.dx;
    }

    final double x = lado(a), y = lado(b);
    // Sentado o de rodillas con el tronco derecho no hay lado que cambiar.
    return x.abs() > 0.15 && y.abs() > 0.15 && x.sign != y.sign;
  }

  /// Tumbado nadie se da la vuelta de golpe (se plegaba como una línea y
  /// aparecía al otro lado): se incorpora, se gira y vuelve a bajar.
  void _incorporarse(double t, _Par p, _Postura? juez) {
    if (claves.isEmpty) return;
    final _Clave u = claves.last;
    final double t0 = u.t;
    final bool va = _cambiaDeCabeza(u.a, p.$1), vb = _cambiaDeCabeza(u.r, p.$2);
    // Solo cuando hay tiempo y nadie viene por el aire: en un volteo o un
    // suplex se gira rodando, y levantarse a medio camino era un salto.
    if (!(va || vb) || (t - t0) * total < 600) return;
    if ([u.a, u.r, p.$1, p.$2].any((q) => q.alto > 0.5)) return;
    for (final (double f, bool girado) in const [(0.3, false), (0.7, true)]) {
      _Postura medio(_Postura de, _Postura a, bool gira) {
        if (!gira) return _Postura.lerp(de, a, f);
        return _girandoP.en(de.x + (a.x - de.x) * f, girado ? a.mira : de.mira);
      }

      final _Postura? j = u.arbitro;
      claves.add(_Clave(t0 + (t - t0) * f, medio(u.a, p.$1, va), medio(u.r, p.$2, vb),
          arbitro: j != null && juez != null ? _Postura.lerp(j, juez, f) : juez,
          capas: u.capas,
          detrasA: !va && u.detrasA,
          detrasB: !vb && u.detrasB));
    }
  }

  /// El árbitro cuando no tiene que meterse: a un lado, mirando de cerca; en el
  /// suelo, en cuclillas; y cada poco se va al otro lado, rodeándoles.
  _Postura _ronda(double centro, double ms) {
    final double reloj = (msAntes + ms) / 1000;
    // Con ellos contra la reja, siempre por dentro.
    final double s = pared != 0 ? -pared.toDouble() : (desfase.isEven ? 1.0 : -1.0);
    final double lejos = switch (sitio) { _Sitio.pie => 0.86, _Sitio.clinch => 0.70, _Sitio.suelo => 0.90 } +
        0.07 * sin(reloj * 1.3 + desfase);
    final _Postura p = switch (sitio) {
      _Sitio.suelo => _juezSueloP,
      _Sitio.clinch => _juezAtentoP.con(tronco: 24, cabeza: -16),
      _Sitio.pie => _juezAtentoP,
    };
    return p.en((centro + s * lejos).clamp(-1.35, 1.35), -s);
  }

  void plano(num ms, {double? zoom}) {
    final (double z, double x, double y) = switch (sitio) {
      _Sitio.pie => (1.08, rumbo, -0.46),
      _Sitio.clinch => (1.3, rumbo, -0.52),
      _Sitio.suelo => (1.36, arriba == 0 ? 0.3 : -0.3, -0.26),
    };
    planos.add(_Plano(_t(ms), zoom ?? z, x + corre + ancla, y));
  }

  void golpe(num ms, _Parte parte, double fuerza, int quien, {bool apunta = false}) =>
      golpes.add(_Golpe(_t(ms), parte, fuerza, delActor: quien == 0, apunta: apunta));

  /// Alguien cae a la lona.
  void porrazo(num ms, double fuerza, int quienCae) =>
      golpes.add(_Golpe(_t(ms), _Parte.cadera, fuerza, delActor: quienCae == 0, suelo: true));

  void sonido(num ms, Sfx s, {bool vibra = false}) => sonidos.add(_Sonido(_t(ms), s, vibra: vibra));

  /// Cómo se ha quedado el último que ha recibido, para que en una
  /// combinación no vuelva a la guardia entre un golpe y el siguiente.
  ({int quien, _Postura pose, double fin})? _tocadoDe;

  void _pega(Suceso s) {
    final int q = s.quien;
    final double d = s.dura.toDouble();
    final double ini = s.ms.toDouble();
    final double lado = q == 0 ? 1 : -1;
    final _Postura? sigueTocado = sitio != _Sitio.suelo && _tocadoDe?.quien == q && ini - _tocadoDe!.fin < 120 && ini >= _tocadoDe!.fin - 5
        ? _tocadoDe!.pose
        : null;
    _tocadoDe = null;
    if (sigueTocado == null) {
      clave(ini, neutro());
    } else {
      final double cerca = sitio == _Sitio.clinch ? 0.17 : 0.30;
      final _Postura yo = sitio == _Sitio.clinch ? _clinchP.en(-cerca + rumbo * lado) : _base(-cerca + rumbo * lado);
      clave(ini, _lados(q, yo, sigueTocado));
    }
    if (sitio == _Sitio.suelo) {
      _pegaEnElSuelo(s, turno(('suelo', posSuelo), q + s.asalto));
      return;
    }
    final double cerca = sitio == _Sitio.clinch ? 0.17 : 0.30;
    final double dir = q == 0 ? 1 : -1;
    final bool dePie = sitio == _Sitio.pie;
    List<_Manera> maneras = _manerasDe(s.accion, s.zona, dePie: dePie);
    if (s.variante == 1 && (s.accion == Accion.patadaAlta || s.accion == Accion.patadaCuerpo)) maneras = [for (final m in maneras) if (m.giro) m];
    if (s.variante == 2 && s.accion == Accion.patadaCuerpo) maneras = [for (final m in maneras) if (m.pose == _ladoP && !m.giro) m];
    // La estocada larga del kárate, y la rodilla que lo dobla.
    if (s.variante == 3) maneras = [_m(_estocadaP, _Parte.manoD)];
    if (s.variante == 4) maneras = [_m(_directoP, _Parte.manoT)];
    // Si la frase no habla de giro, no se da la espalda.
    if (s.variante == 0) maneras = [for (final m in maneras) if (!m.giro) m];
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
    if (s.flojo) fuerza = 0.3;
    final double xr = cerca + rumbo * dir;
    // Agarrados, nadie vuelve a la guardia de lejos: se pega y se encaja desde
    // el clinch.
    _Postura parado(double x, [double m = -1]) => dePie ? _base(x, m) : _clinchP.en(x, m);
    final _Postura pegando = como.pose.en(-cerca + 0.15 + rumbo * dir);
    final _Postura actua = dePie || !s.acierta || como.parte == _Parte.rodillaT
        ? pegando
        : _Postura.lerp(_clinchP.en(-cerca + 0.04 + rumbo * dir), pegando, 0.8);
    // Lo que le hace el golpe: la cabeza se va, el cuerpo se dobla.
    _Postura encajado() {
      final int v = turno(('encaja', s.zona), q);
      final _Postura e = switch (s.zona) {
        Zona.cabeza => _encaja(s.zona, xr + 0.05, max(0.9, fuerza), v),
        Zona.cuerpo => _Postura.lerp(_guardia(xr + 0.05, -1), (v.isEven ? _dobladoP : _dolorP).en(xr + 0.05, -1), 0.78),
        Zona.piernas => _encaja(s.zona, xr + 0.05, fuerza, v),
      };
      final _Postura h = dePie ? e : _Postura.lerp(_clinchP.en(xr, -1), e, 0.65);
      // Un toque: se mueve, pero no se descompone.
      return s.flojo ? _Postura.lerp(parado(xr + 0.02), h, 0.6) : h;
    }

    final _Postura recibe = s.acierta && s.variante == 5
        ? _dobladoP.con(tronco: 84, cabeza: 40).en(xr + 0.04, -1)
        : s.acierta
        ? encajado()
        : dePie
        ? _defiende(s.zona, xr + 0.02, turno('defiende', s.asalto + q), dePie: dePie)
        : _clinchP.con(tronco: 36, cabeza: 34, y: 0.40).en(xr + 0.04, -1);
    if (s.variante == 3) {
      // Recoge la cadera y sale disparado de lejos.
      clave(ini + d * 0.30, _lados(q, _perfilP.con(y: 0.40).en(-cerca - 0.10 + rumbo * dir), _base(xr + 0.06, -1)), curva: Curves.easeOut);
    }
    if (s.variante == 4) {
      // El otro ataca primero: paso atrás y le entra a la contra.
      clave(ini + d * 0.32,
          _lados(q, _atrasP.en(-cerca - 0.06 + rumbo * dir), _jabLargoP.en(xr - 0.10, -1)), curva: Curves.easeOut);
      sonido(ini + d * 0.25, Sfx.whoosh);
    }
    if (como.giro && s.acierta && !s.flojo) {
      lentos.add((_t(ini + d * 0.38), _t(ini + d * 0.68)));
      // Solo la patada a la cabeza, y una vez: si no, es un rótulo a cada rato.
      if (s.accion == Accion.patadaAlta && !carteles.any((c) => c.$3 == '¡PATADA EN GIRO!')) {
        cartel(ini + d * 0.5, '¡PATADA EN GIRO!');
      }
    }
    if (como.giro) {
      // Da la espalda un instante antes de soltarlo.
      clave(ini + d * 0.24, _lados(q, _cargaP.en(-cerca + 0.08 + rumbo * dir, -1), _base(xr, -1)), curva: Curves.easeIn);
      fuerza = min(1, fuerza + 0.15);
    }
    if (s.acierta) {
      // Cuando llega, la guardia está abierta: se ve que le entra, no que lo
      // para. Luego lo encaja y tarda en recomponerse.
      _Postura abierta = _Postura.lerp(parado(xr), recibe, 0.3);
      if (s.zona == Zona.cabeza) abierta = abierta.con(hD: 18, cD: 100, hT: 6, cT: 118);
      clave(ini + d * 0.50, _lados(q, actua, abierta), curva: Curves.easeIn);
      clave(ini + d * 0.66, _lados(q, actua, recibe), curva: Curves.easeOut);
      clave(ini + d * 0.90,
          _lados(q, _Postura.lerp(actua, parado(-cerca + rumbo * dir, 1), 0.6), _Postura.lerp(recibe, parado(xr), 0.2)));
      golpe(ini + d * 0.52, como.parte, fuerza, q, apunta: como.parte == _Parte.pieD);
      if (fuerza >= 0.8) plano(ini + d * 0.52, zoom: 1.24);
      _tocadoDe = (quien: q, pose: _Postura.lerp(recibe, parado(xr), 0.45), fin: s.fin.toDouble());
    } else {
      clave(ini + d * 0.52, _lados(q, actua, recibe), curva: Curves.easeIn);
      clave(ini + d * 0.70, _lados(q, actua, recibe), curva: Curves.easeOut);
      sonido(ini + d * 0.45, Sfx.whoosh);
    }
  }

  /// El rato que llevan agarrados en el suelo sin cambiar de postura.
  ({double desde, double hasta, FightState pos, int arriba})? _apoyo;

  /// Qué manera de agarrarse toca en este clinch.
  int _collera = 0;

  void apoyar(double desde, double hasta) {
    if (sitio == _Sitio.pie) return;
    final FightState pos = sitio == _Sitio.clinch ? FightState.clinch : posSuelo;
    // En el boxeo no se coge la nuca: se atan los brazos.
    final int quien = sitio == _Sitio.clinch ? (estilo == Estilo2D.boxeo ? 3 : _collera % 3) : arriba;
    final a = _apoyo;
    if (a != null && a.pos == pos && a.arriba == quien && desde - a.hasta < 250) {
      _apoyo = (desde: a.desde, hasta: hasta, pos: a.pos, arriba: a.arriba);
      return;
    }
    soltar();
    _apoyo = (desde: desde, hasta: hasta, pos: pos, arriba: quien);
  }

  void soltar() {
    final a = _apoyo;
    _apoyo = null;
    if (a == null) return;
    final List<_Agarre> l = a.pos == FightState.clinch
        ? _agarresDelClinch(a.arriba)
        : (a.arriba == 0 ? _agarresDelSuelo(a.pos) : _delOtro(_agarresDelSuelo(a.pos)));
    agarres.add(_Agarres(_t(a.desde), _t(a.hasta), l, cede: true));
  }

  void _pegaEnElSuelo(Suceso s, int v) {
    final int q = s.quien;
    suelta = q;
    final double d = s.dura.toDouble();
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
      // Con la espalda tomada, el codo no alcanza: va el puño.
      final bool mano = v.isEven || posSuelo == FightState.groundBack;
      parte = mano ? _Parte.manoT : _Parte.codoT;
      // Arma el brazo y lo suelta, levantando la cabeza.
      final _Postura carga = mano ? base.$2.con(hT: 30, cT: 170, cabeza: 46) : base.$2.con(hT: 60, cT: 270, cabeza: 46);
      final _Postura a = mano ? base.$2.con(hT: 112, cT: 104, cabeza: 52) : base.$2.con(hT: 130, cT: 232, cabeza: 52);
      clave(ini + d * 0.26, _lados(arriba, base.$1, carga));
      // Las posturas del suelo van con el de arriba a la izquierda: hay que
      // repartirlas según quién está arriba, o la escena entera se da la vuelta.
      final _Par pega = _lados(arriba, s.acierta ? base.$1.con(tronco: base.$1.tronco - 16) : base.$1.con(tronco: base.$1.tronco - 4, cabeza: -20), a);
      clave(ini + d * 0.52, pega, curva: Curves.easeIn);
      clave(ini + d * 0.70, pega, curva: Curves.easeOut);
    }
    if (s.acierta) {
      golpe(ini + d * 0.52, parte, s.flojo ? 0.3 : 0.55, q);
    } else {
      sonido(ini + d * 0.45, Sfx.whoosh);
    }
  }

  /// Entre golpe y golpe no se quedan de estatua: en el suelo pelean la
  /// posición, en el clinch se empujan y de pie se miden y se amagan.
  void bregar(double desde, double hasta) {
    if (hasta > desde) apoyar(desde, hasta);
    // Entre combinación y combinación salen de la distancia y vuelven a entrar.
    if (sitio == _Sitio.pie && !estilo.agarra && hasta - desde > 220 && hasta - desde <= 970) {
      final double t = desde + (hasta - desde) * 0.55;
      final double r = pared != 0 ? 0 : rumbo + 0.07 * sin(t / 410);
      clave(t, (_mover(_suPlante(_base(-0.37), plante0), r), _mover(_suPlante(_base(0.37, -1), plante1), r)));
      return;
    }
    int vez = (desde ~/ 900) + desfase;
    for (double t = desde + 520; t < hasta - 450; t += 900) {
      final bool conPlan = _conPlan && sitio == _Sitio.pie && !estilo.agarra;
      if (conPlan) _mandaElPlan(t, vez);
      // De pie y agarrados, además, se van moviendo por la jaula: el de la
      // distancia, dando vueltas.
      final bool gira = conPlan && (planes[0] == Tactic.keepDistance || planes[1] == Tactic.keepDistance);
      final double r = pared != 0 ? 0 : rumbo + (gira ? 0.16 : 0.08) * sin(t / 1300);
      _Par par(_Postura a, _Postura b) => (_mover(a, r), _mover(b, r));
      if (estilo.agarra || estilo == Estilo2D.karate || estilo == Estilo2D.taekwondo) {
        clave(t, _bregaSuya(vez, r));
        vez++;
        continue;
      }
      final _Par p = switch (sitio) {
        _Sitio.pie => () {
            // Con un plan, dos de cada tres veces se le ve intentarlo.
            final _Par c = pared != 0
                ? _bregaContraElBorde(vez, pared)
                : (conPlan && vez % 3 != 2 ? _bregaDelPlan(vez) : _bregaDePie(vez));
            return par(_suPlante(c.$1, plante0), _suPlante(c.$2, plante1));
          }(),
        _Sitio.clinch => () {
            final _Par c = pared != 0 ? _contraLaReja(vez, pared) : _bregaEnElClinch(vez);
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

  /// Se buscan sin pegarse: el agarre en los de lucha, el salto en kárate y
  /// taekwondo, y la pelea por la posición en el suelo.
  _Par _bregaSuya(int vez, double r) {
    final double paso = vez.isEven ? 1 : -1;
    if (sitio == _Sitio.suelo) {
      final _Par g = _enElSuelo(posSuelo, ver);
      return _lados(arriba, g.$1.con(tronco: g.$1.tronco + 9 * paso, cabeza: g.$1.cabeza - 6 * paso),
          g.$2.con(tronco: g.$2.tronco - 7 * paso, mD: g.$2.mD + 10 * paso));
    }
    if (sitio == _Sitio.clinch) {
      return (_mover(_clinchP.en(-0.17 + 0.03 * paso).con(tronco: _clinchP.tronco + 8 * paso), r),
          _mover(_clinchP.en(0.17 + 0.03 * paso, -1).con(tronco: _clinchP.tronco - 8 * paso), r));
    }
    final bool salto = !estilo.agarra;
    final _Postura a = _base(-0.30 + 0.05 * paso, 1, salto && vez.isOdd ? 1 : 0);
    final _Postura b = _base(0.30 - 0.04 * paso, -1, salto && vez.isEven ? 1 : 0);
    if (!salto && vez % 3 == 2) {
      // Uno alarga las manos a buscar el agarre.
      return (_mover(a.con(hD: 96, cD: 88, tronco: a.tronco + 8), r), _mover(b.con(hT: 70, cT: 110), r));
    }
    return (_mover(a, r), _mover(b, r));
  }

  void accion(Suceso s, bool porSumision, int n) {
    final int q = s.quien, o = 1 - q;
    final double ini = s.ms.toDouble(), d = s.dura.toDouble();
    // Dan vueltas por la jaula, despacio. En la pelea entera, con el tiempo:
    // dentro de una combinación no se deslizan de golpe en golpe.
    rumbo = s.lance < 0 ? 0.24 * sin(ini / 2100) + 0.05 * sin(ini / 790) : 0.24 * sin(n * 0.55);
    final _Sitio debe = switch (s.posicion) {
      FightState.standing => _Sitio.pie,
      FightState.clinch => _Sitio.clinch,
      _ => _Sitio.suelo,
    };
    if (pared != 0) rumbo = 0;
    // El que entra por la derecha tiene que dejar al otro contra ese lado.
    final int haciaElOtro = q == 0 ? 1 : -1;
    if (s.accion == Accion.amonestacion) {
      soltar();
      _falta(s);
      return;
    }
    if (s.accion == Accion.levantarse && s.variante == 9) {
      soltar();
      plano(ini);
      _dePie(s);
      return;
    }
    if (s.gesto != null && s.accion != Accion.finDeLaPelea) {
      soltar();
      plano(ini);
      gesto(s, porSumision);
      suelta = null;
      return;
    }
    if (s.accion.index <= Accion.golpeEnElSuelo.index) {
      // Ya venían agarrados de la frase: casi siempre, contra la reja.
      if (debe == _Sitio.clinch && sitio != _Sitio.clinch && pared == 0 && turno('reja', s.asalto) % 3 != 2) arrimar(ini, haciaElOtro);
      if (debe == _Sitio.pie) _quienArrincona(s);
      sitio = debe;
      if (debe == _Sitio.suelo) posicion(s.posicion);
      plano(ini);
      _pega(s);
      suelta = null;
      apoyar(ini, s.fin.toDouble());
      return;
    }
    soltar();
    plano(ini);
    abrazando = s.accion == Accion.derribo || s.accion == Accion.derriboParado || s.accion == Accion.alSuelo;
    switch (s.accion) {
      case Accion.derribo:
        cartel(ini + d * 0.5, '¡DERRIBO!');
        sitio = _Sitio.pie;
        // A veces se lo lleva hasta la reja y lo tumba contra ella.
        if (pared != 0 && pared != haciaElOtro) arrimar(ini, 0);
        if (pared == 0 && turno('derriboEnElBorde', s.asalto) % 3 == 0) arrimar(ini, haciaElOtro);
        clave(ini, neutro());
        // Con golpes (jaula y ring), nada de voltearlo por los aires: se cruzaban
        // los cuerpos. Se le lleva abajo pegado a él.
        final int cual = s.variante ?? (estilo.agarra ? turno('derribo') % 7 : const [1, 5, 3, 12, 13, 7][turno('derribo') % 6]);
        // Como de verdad: baja el nivel, entra pegado, le quita el apoyo y
        // caen los dos juntos. Levantar, lo justo, y solo en algunos.
        // Entre la entrada y la caída se pelea: el otro se resiste.
        double g(double f) => f <= 0.32 || f >= 0.74 ? f : 0.46 + (f - 0.32) * (0.28 / 0.42);
        (_Postura, _Postura)? entrada;
        bool forcejeo = false;
        void k(double f, _Postura a, _Postura b, {Curve curva = Curves.easeInOut}) {
          final e = entrada;
          if (f > 0.32 && !forcejeo && e != null) {
            forcejeo = true;
            clave(ini + d * 0.36,
                _lados(q, e.$1.en(e.$1.x + 0.05, e.$1.mira), e.$2.con(tronco: e.$2.tronco + 18).en(e.$2.x + 0.04, e.$2.mira)),
                capas: _Capas.normal);
            clave(ini + d * 0.43,
                _lados(q, e.$1.en(e.$1.x + 0.03, e.$1.mira), e.$2.con(tronco: e.$2.tronco + 6).en(e.$2.x + 0.05, e.$2.mira)),
                capas: _Capas.normal);
          }
          clave(ini + d * g(f), _lados(q, a, b), curva: curva, capas: _Capas.normal);
          if (f <= 0.32) entrada = (a, b);
        }
        const List<_Agarre> alCuerpo = [
          _Agarre(_Parte.manoD, _Blanco.muslo),
          _Agarre(_Parte.manoT, _Blanco.higado, encima: false),
          _Agarre(_Parte.manoD, _Blanco.nuca, delActor: false),
        ];
        // Donde se pelea agarrando cada proyección trae su agarre, y en judo y
        // en grecorromana la pierna no se toca.
        if (!estilo.agarra) agarres.add(_Agarres(_t(ini + d * 0.22), _t(ini + d * 0.48), q == 0 ? alCuerpo : _delOtro(alCuerpo)));
        final _Postura baja = _agacheP.con(y: 0.38, tronco: 34, hD: 70, cD: 70, hT: 60, cT: 60);
        final _Postura entra = _shootP.con(y: 0.30, tronco: 58, cabeza: 30);
        final _Postura aguanta = _guardia(0.28, -1).con(tronco: 22, hD: 30, cD: 60, hT: 24, cT: 50);
        switch (cual) {
          case 0:
            // Dos piernas, lo levanta a la altura del pecho y baja con él.
            k(0.14, baja.en(-0.22), _guardia(0.30, -1));
            k(0.28, entra.en(-0.02), aguanta.en(0.26, -1), curva: Curves.easeIn);
            k(0.48, _levantarP.con(y: 0.44, tronco: 6, mD: 30, rD: -10).en(0.04),
                _cayendoP.con(y: 0.56, tronco: -62, mD: 70, rD: 20, mT: 60, rT: 6).en(0.20, -1));
            k(0.62, entra.con(y: 0.34, tronco: 50).en(0.14), _cayendoP.con(y: 0.30, tronco: -76).en(0.36, -1), curva: Curves.easeIn);
          case 1:
            // Dos piernas empujando hasta que se cae hacia atrás.
            k(0.14, baja.en(-0.22), _guardia(0.30, -1));
            k(0.30, entra.en(-0.02), aguanta.en(0.26, -1), curva: Curves.easeIn);
            k(0.48, entra.con(y: 0.34, tronco: 62, mD: 60, rD: -20, mT: -40, rT: -60).en(0.08),
                _atrasP.con(y: 0.42, tronco: -30, mD: 54, rD: 30, mT: 8, rT: -20).en(0.32, -1));
            k(0.62, entra.con(y: 0.27, tronco: 70).en(0.14), _cayendoP.en(0.40, -1), curva: Curves.easeIn);
          case 2:
            // A los hombros desde de rodillas: tira del brazo y lo vuelca.
            k(0.16, baja.en(-0.16), _guardia(0.28, -1));
            k(0.32, _rodillaP.con(tronco: 40, hD: 110, cD: 90).en(0.00), _dobladoP.con(tronco: 66).en(0.16, -1), curva: Curves.easeIn);
            k(0.50, _rodillaP.con(tronco: 30, hD: 130, cD: 150).en(0.02), _alzadoP.con(y: 0.54, tronco: -88).en(0.06, -1));
            k(0.64, _rodillaP.con(tronco: 46).en(0.02), _cayendoP.con(y: 0.26, tronco: -84).en(0.30, -1), curva: Curves.easeIn);
          case 3:
            // Agarre al cuerpo y le traba la pierna por fuera.
            k(0.20, _clinchP.con(tronco: 16, hD: 84, cD: 60, hT: 74, cT: 50).en(-0.04), _clinchP.en(0.15, -1), curva: Curves.easeIn);
            k(0.38, _clinchP.con(tronco: 22, mD: 50, rD: 20).en(0.02), _atrasP.con(tronco: -22, mD: 20, rD: 0).en(0.20, -1));
            k(0.56, _clinchP.con(y: 0.36, tronco: 40, mD: 56, rD: 36).en(0.04), _cayendoP.con(y: 0.36, tronco: -50).en(0.30, -1),
                curva: Curves.easeIn);
          case 4:
            // Suplex: le coge por la cintura y se arquea con él pegado.
            k(0.20, _clinchP.con(y: 0.40, tronco: 24, hD: 86, cD: 70).en(-0.04), _clinchP.en(0.14, -1), curva: Curves.easeIn);
            k(0.40, _levantarP.con(y: 0.46, tronco: -14).en(0.02), _alzadoP.con(y: 0.66, tronco: -30, mD: 30, rD: -20, mT: 20, rT: -30).en(0.10, -1));
            k(0.58, _levantarP.con(tronco: -40, cabeza: -20, y: 0.38).en(0.02), _cayendoP.con(y: 0.44, tronco: -100).en(0.00, -1),
                curva: Curves.easeIn);
          case 5:
            // Una pierna: la coge, le hace saltar a la pata coja y le tira.
            k(0.14, baja.en(-0.20), _guardia(0.28, -1));
            k(0.28, _shootP.con(y: 0.32, tronco: 46, hD: 100, cD: 90, hT: 84, cT: 70).en(-0.02), aguanta.en(0.26, -1), curva: Curves.easeIn);
            k(0.44, _clinchP.con(y: 0.40, tronco: 24, hD: 72, cD: 84, hT: 62, cT: 74).en(-0.02),
                _guardia(0.28, -1).con(mD: 78, rD: 44, tronco: -10));
            k(0.60, _clinchP.con(y: 0.34, tronco: 42, hD: 80, cD: 70, mD: 46, rD: 10).en(0.10),
                _cayendoP.con(y: 0.30, mD: 96, rD: 40).en(0.34, -1), curva: Curves.easeIn);
          case 6:
            // De cadera: mete la cadera por delante y lo vuelca por encima.
            k(0.22, _clinchP.con(tronco: 20, y: 0.40).en(0.04), _clinchP.con(tronco: 36).en(0.14, -1), curva: Curves.easeIn);
            k(0.42, _dobladoP.con(tronco: 62, y: 0.40).en(0.06), _alzadoP.con(tronco: 58, y: 0.64, mD: -20, rD: -50, mT: -40, rT: -70).en(0.08, -1));
            k(0.58, _dobladoP.con(tronco: 74, y: 0.36).en(0.02), _cayendoP.con(y: 0.34, tronco: -90).en(0.28, -1), curva: Curves.easeIn);
          case 7:
            // Osoto-gari: da el paso por fuera y le siega la pierna hacia atrás.
            k(0.22, _agarreP.con(tronco: 4).en(0.02), _agarreP.con(tronco: -10).en(0.20, -1), curva: Curves.easeIn);
            k(0.38, _siegaArribaP.en(0.06), _agarreP.con(tronco: -26, cabeza: -10).en(0.24, -1));
            k(0.56, _siegaAtrasP.en(0.04), _cayendoP.con(mD: 96, rD: 70).en(0.30, -1), curva: Curves.easeIn);
          case 8:
            // Uchi-mata: gira dándole la cadera y le levanta por dentro con la pierna.
            k(0.20, _agarreP.en(0.00), _agarreP.en(0.20, -1), curva: Curves.easeIn);
            k(0.34, _agarreP.con(tronco: 24, y: 0.42).en(0.08, -1), _agarreP.con(tronco: 34).en(0.17, -1));
            k(0.52, _uchimataP.en(0.04, -1), _alzadoP.con(tronco: 88, y: 0.70, mD: -30, rD: -60, mT: -60, rT: -90).en(0.10, -1));
          case 9:
            // Lo lanza limpio y se queda de pie.
            k(0.20, baja.en(-0.14), _guardia(0.28, -1), curva: Curves.easeIn);
            k(0.42, _levantarP.con(y: 0.46, tronco: -12, cabeza: -10).en(0.00), _alzadoP.con(y: 0.64, tronco: -64).en(0.14, -1));
            k(0.68, _voleaP.con(tronco: 30).en(-0.04), _lonaP.en(0.52, -1), curva: Curves.easeIn);
            porrazo(ini + d * g(0.68), 1, o);
            k(0.86, _victoria2P.en(-0.18), _lonaP.en(0.52, -1));
          case 10:
            // El de cinco puntos: lo arranca, arquea hasta el puente y pasa por encima.
            k(0.18, _clinchP.con(y: 0.36, tronco: 30).en(-0.04), _clinchP.en(0.14, -1), curva: Curves.easeIn);
            k(0.36, _levantarP.con(tronco: -12).en(0.02), _alzadoP.con(tronco: -30, y: 0.74).en(0.08, -1));
            k(0.54, _puenteP.en(0.06), _alzadoAltoP.con(tronco: -140, y: 0.66).en(-0.14, -1));
            porrazo(ini + d * g(0.58), 1, o);
          case 11:
            // Agarre al cuerpo: lo despega del suelo y avanza antes de tumbarlo.
            k(0.22, _clinchP.con(tronco: 8, hD: 80, cD: 60, hT: 70, cT: 50).en(-0.04), _clinchP.en(0.14, -1), curva: Curves.easeIn);
            k(0.40, _levantarP.con(tronco: -14, y: 0.46).en(0.02), _clinchP.con(y: 0.57, mD: 30, rD: -30, mT: -10, rT: -60).en(0.12, -1));
            k(0.56, _levantarP.con(tronco: 16, y: 0.40).en(0.14), _cayendoP.con(y: 0.44, tronco: -44).en(0.30, -1), curva: Curves.easeIn);
          case 12:
            // Lo tumba y sigue de largo: cae ya al lado de sus piernas.
            k(0.22, entra.en(-0.04), aguanta.en(0.26, -1), curva: Curves.easeIn);
            k(0.42, entra.con(tronco: 78).en(0.08), _cayendoP.en(0.34, -1));
            k(0.58, _agacheP.con(tronco: 60).en(0.00), _lonaP.con(mD: 150, rD: 90).en(0.30, -1));
          case 13:
            // Desequilibrio: tira de él, lo lleva de lado y cae de rodillas.
            k(0.24, _agarreP.con(tronco: -18, hD: 100, cD: 100).en(-0.12), _agarreP.con(tronco: 34).en(0.12, -1), curva: Curves.easeIn);
            k(0.50, _agarreP.con(tronco: -6, y: 0.40).en(-0.26), _arrodilladoP.con(tronco: 72).en(0.02, -1));
        }
        if (cual == 9) {
          sonido(ini + d * 0.1, Sfx.whoosh);
          sonido(ini + d * g(0.68), Sfx.crowd, vibra: true);
          sitio = _Sitio.pie;
          break;
        }
        // Cae encima pegado a él, con las rodillas en la lona.
        k(0.74, _caeEncimaP.en(0.12), _lonaP.con(mD: 140, rD: 60, mT: 124, rT: 50).en(0.32, -1), curva: Curves.easeIn);
        porrazo(ini + d * 0.74, 0.9, o);
        sonido(ini + d * 0.1, Sfx.whoosh);
        sonido(ini + d * 0.76, Sfx.crowd);
        sitio = _Sitio.suelo;
        posicion(s.posicion);
        arriba = q;
        // Y se asienta en la posición.
        clave(ini + d * 0.96, neutro());
      case Accion.alSuelo:
        if (pared != 0 && pared != haciaElOtro) arrimar(ini, 0);
        clave(ini, neutro());
        // Le engancha el cuerpo, lo tumba y baja con él.
        clave(ini + d * 0.3, _lados(q, _clinchP.con(y: 0.40, tronco: 34, hD: 80, cD: 60).en(-0.02), _atrasP.con(tronco: -20).en(0.24, -1)),
            capas: _Capas.normal);
        clave(ini + d * 0.65, _lados(q, _caeEncimaP.en(0.12), _lonaP.con(mD: 140, rD: 60, mT: 124, rT: 50).en(0.32, -1)),
            curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.65, 0.6, o);
        sitio = _Sitio.suelo;
        posicion(s.posicion);
        arriba = q;
        clave(ini + d * 0.94, neutro());
      case Accion.derriboParado:
        cartel(ini + d * 0.45, '¡DEFIENDE EL DERRIBO!');
        void k(double f, _Postura a, _Postura b, {Curve curva = Curves.easeInOut}) =>
            clave(ini + d * f, _lados(q, a, b), curva: curva, capas: _Capas.normal);
        void agarran(double desde, double hasta, List<_Agarre> l) {
          // En judo y en grecorromana la pierna no se toca: va al brazo y al pecho.
          if (estilo.agarra) {
            l = [
              for (final a in l)
                a.blanco != _Blanco.muslo
                    ? a
                    : _Agarre(a.parte, a.parte == _Parte.manoD ? _Blanco.brazoD : _Blanco.pecho, delActor: a.delActor, encima: a.encima),
            ];
          }
          agarres.add(_Agarres(_t(ini + d * desde), _t(ini + d * hasta), q == 0 ? l : _delOtro(l)));
        }
        // Muchas veces el que defiende acaba con la espalda en la reja.
        if (pared != 0 && pared != haciaElOtro) arrimar(ini, 0);
        if (pared == 0 && turno('derriboEnElBorde', s.asalto) % 2 == 0) arrimar(ini, haciaElOtro);
        sitio = _Sitio.pie;
        clave(ini, neutro());
        // Baja el nivel (se ve venir) y dispara a las piernas.
        k(0.12, _agacheP.con(y: 0.38, tronco: 34, hD: 70, cD: 70, hT: 60, cT: 60).en(-0.24), _guardia(0.30, -1));
        k(0.26, _shootP.con(y: 0.30, tronco: 58, cabeza: 30).en(-0.02),
            _guardia(0.27, -1).con(tronco: 20, hD: 30, cD: 60, hT: 24, cT: 50), curva: Curves.easeIn);
        // La rodilla solo si el golpe cuenta: si no, abre las piernas o lo aparta.
        final int como = s.variante == 1 ? 1 : const [0, 2][turno('parada') % 2];
        if (como == 0) {
          // Abre las piernas, le echa la cadera encima y le aplasta; el de abajo
          // insiste, no llega y tiene que levantarse.
          agarran(0.24, 0.80, const [
            _Agarre(_Parte.manoD, _Blanco.muslo),
            _Agarre(_Parte.manoT, _Blanco.muslo, encima: false),
            _Agarre(_Parte.manoD, _Blanco.nuca, delActor: false),
            _Agarre(_Parte.manoT, _Blanco.higado, delActor: false, encima: false),
          ]);
          k(0.40, _shootP.con(y: 0.27, tronco: 66).en(0.00), _estampaP.con(tronco: 46, mD: 40, mT: -50).en(0.24, -1));
          k(0.52, _tortugaP.en(-0.06), _estampaP.en(0.14, -1), curva: Curves.easeIn);
          porrazo(ini + d * 0.52, 0.35, q);
          k(0.64, _tortugaP.con(y: 0.28, cabeza: -6).en(-0.01), _estampaP.con(tronco: 62).en(0.17, -1));
          k(0.76, _tortugaP.en(-0.09), _estampaP.con(tronco: 50, y: 0.36).en(0.13, -1));
          k(0.90, _rodillaP.en(-0.28), _atrasP.en(0.30, -1));
        } else if (como == 1) {
          // Le clava la rodilla en el intento.
          agarran(0.24, 0.50, const [_Agarre(_Parte.manoD, _Blanco.muslo), _Agarre(_Parte.manoD, _Blanco.nuca, delActor: false)]);
          k(0.44, _shootP.con(y: 0.30, tronco: 60).en(-0.04), _estampaP.con(tronco: 26).en(0.20, -1));
          k(0.60, _cayendoP.con(y: 0.34, tronco: 40).en(-0.10), _rodillazoP.en(0.14, -1), curva: Curves.easeIn);
          golpe(ini + d * 0.60, _Parte.rodillaT, 0.8, o);
          k(0.74, _dolorP.en(-0.22), _atrasP.en(0.27, -1));
          k(0.90, _guardia(-0.32), _guardia(0.32, -1));
        } else {
          // Aguanta de pie: mete los brazos, forcejean, y lo aparta.
          agarran(0.24, 0.70, const [
            _Agarre(_Parte.manoD, _Blanco.higado),
            _Agarre(_Parte.manoT, _Blanco.muslo, encima: false),
            _Agarre(_Parte.manoD, _Blanco.nuca, delActor: false),
            _Agarre(_Parte.manoT, _Blanco.higado, delActor: false, encima: false),
          ]);
          k(0.40, _shootP.con(tronco: 50, y: 0.34).en(0.02), _atrasP.con(tronco: 22, mT: -52).en(0.24, -1));
          k(0.52, _clinchP.con(y: 0.38, tronco: 40, hD: 90, cD: 70).en(0.04), _clinchP.con(tronco: 32).en(0.22, -1));
          k(0.64, _clinchP.con(tronco: 22).en(0.00), _clinchP.con(y: 0.42, tronco: 36).en(0.19, -1));
          k(0.78, _atrasP.en(-0.34), _empujaP.en(0.22, -1), curva: Curves.easeIn);
          k(0.92, _guardia(-0.34), _guardia(0.34, -1));
        }
        sonido(ini + d * 0.14, Sfx.whoosh);
        sonido(ini + d * 0.5, Sfx.crowd);
      case Accion.intentoDeSumision:
        if (!porSumision) cartel(ini + d * 0.2, '¡BUSCA LA SUMISIÓN!');
        // Una llave en el suelo necesita sitio.
        if (sitio == _Sitio.suelo || s.variante != null) arrimar(ini, 0);
        final int? cual = s.variante;
        if (cual != null) {
          final bool dePie = sitio != _Sitio.suelo;
          // Si la llave le da la vuelta a la posición, se llega a ella desde
          // como estaban, sin pasar de golpe por la postura de reposo.
          final bool seVoltean = dePie || arriba != q || posSuelo != (cual == 0 ? FightState.groundBack : FightState.groundGuard);
          if (dePie) {
            // Desde de pie primero se enganchan y se dejan caer.
            clave(ini, neutro());
            clave(ini + d * 0.07,
                _lados(q, _clinchP.con(y: 0.36, tronco: 34, hD: 80, cD: 60).en(-0.10), _clinchP.con(y: 0.38, tronco: 40).en(0.15, -1)),
                capas: _Capas.normal);
          }
          sitio = _Sitio.suelo;
          posSuelo = cual == 0 ? FightState.groundBack : FightState.groundGuard;
          arriba = q;
          if (porSumision) {
            cartel(
                ini + d * 0.12,
                switch (cual) {
                  0 => '¡MATALEÓN!',
                  1 => '¡LLAVE DE BRAZO!',
                  4 => '¡TRIÁNGULO!',
                  6 => '¡GUILLOTINA!',
                  7 => '¡LLAVE DE PIERNA!',
                  9 => '¡LLAVE DE TALÓN!',
                  2 || 8 => '¡ESTRANGULACIÓN!',
                  _ => '¡KIMURA!',
                });
          }
          _llave(
              q,
              switch (cual) {
                0 => _llaveDe(ArmaDeFinal.mataleon),
                1 => _llaveDe(ArmaDeFinal.armbar),
                2 => _llaveBrazoYCabeza,
                4 => _llaveDe(ArmaDeFinal.triangulo),
                6 => _llaveDe(ArmaDeFinal.guillotina),
                7 => _llaveDePierna,
                8 => _llaveSolapa,
                9 => _llaveTalon,
                _ => _llaveDe(ArmaDeFinal.kimura),
              },
              ini,
              d,
              fin: porSumision,
              yaDentro: seVoltean);
          return;
        }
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
        _llave(q, llaves[turno('llave', s.asalto - 1) % llaves.length], ini, d, fin: porSumision);
      case Accion.caida when s.variante == 8:
        // En la MMA no se cuenta: le tumba de un golpe y se le echa encima.
        cartel(ini + d * 0.24, '¡AL SUELO!');
        sitio = _Sitio.pie;
        final double x = rumbo * (q == 0 ? 1 : -1);
        if (pared != 0 && pared != haciaElOtro) arrimar(ini, 0);
        clave(ini, neutro());
        final double pum = ini + d * 0.14;
        if (pum - ini > 320) clave(pum - 260, neutro());
        clave(pum, _lados(q, _directoP.en(-0.04 + x), _guardia(0.30 + x, -1)), curva: Curves.easeIn);
        golpe(pum, _Parte.manoT, 1, q);
        // Cae según le llega: nada de quedarse de pie un rato.
        clave(pum + 110, _lados(q, _directoP.en(-0.02 + x), _cayendoP.en(0.40 + x, -1)));
        clave(pum + 320, _lados(q, _guardia(-0.10 + x), _lonaP.en(0.38 + x, -1)), curva: Curves.easeIn);
        porrazo(pum + 320, 0.7, o);
        clave(pum + 640, _lados(q, _agacheP.con(y: 0.36, tronco: 40).en(0.04 + x), _lonaP.en(0.36 + x, -1)), capas: _Capas.normal);
        sitio = _Sitio.suelo;
        arriba = q;
        posicion(s.posicion);
        plano(ini + d * 0.2, zoom: 1.26);
        sonido(pum + 300, Sfx.crowd, vibra: true);
      case Accion.caida:
        cartel(ini + d * 0.3, _lugarDelOnline.esRing ? '¡A LA LONA!' : '¡AL SUELO!');
        sitio = _Sitio.pie;
        final double dir = q == 0 ? 1 : -1;
        final double x = rumbo * dir;
        // Con la reja detrás, se escurre por ella y queda sentado.
        final bool enLaReja = pared != 0 && pared == haciaElOtro;
        if (!enLaReja) arrimar(ini, 0);
        clave(ini, neutro());
        final int como = turno('caida', s.asalto - 1);
        final _Postura enElSuelo = enLaReja ? _sentadoP.con(tronco: -24, cabeza: 30) : switch (como % 3) {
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
        final double pum = ini + d * 0.14;
        if (pum - ini > 320) clave(pum - 260, neutro());
        clave(pum, _lados(q, tumba.en(-0.04 + x), _guardia(0.30 + x, -1)), curva: Curves.easeIn);
        golpe(pum, con, 1, q);
        // Cae según le llega: las piernas se le van en el mismo golpe.
        clave(pum + 110, _lados(q, tumba.en(-0.02 + x), _cayendoP.en(0.40 + x, -1)));
        if (deRing) {
          // Al rincón neutral el que la ha dado, y el árbitro le cuenta.
          final double donde = dir * (x + 0.70);
          arbitro = _juezAtentoP.en(donde, -dir);
          clave(pum + 340, _lados(q, _guardia(-0.36 + x), enElSuelo.en(0.44 + x, -1)), curva: Curves.easeIn);
          porrazo(pum + 340, 0.6, o);
          for (int i = 0; i < 6; i++) {
            final double f = 0.54 + i * 0.062;
            arbitro = (i.isEven ? _esperaP.con(tronco: 14, hD: 160, cD: 178) : _esperaP.con(tronco: 22, hD: 86, cD: 96))
                .en(donde, -dir);
            clave(ini + d * f, _lados(q, _esperaP.en(-0.74 + x), (i < 3 ? enElSuelo : _rodillaP).en(0.44 + x, -1)));
            if (i.isOdd) sonido(ini + d * f, Sfx.whoosh);
          }
          // Se levanta, le mira a los ojos, le coge los guantes y sigue.
          arbitro = _juezAtentoP.con(hD: 60, cD: 80, hT: 50, cT: 70).en(dir * (x + 0.66), -dir);
          clave(ini + d * 0.90, _lados(q, _esperaP.en(-0.62 + x), _guardia(0.44 + x, -1)));
          arbitro = null;
        } else {
          clave(pum + 340, _lados(q, _guardia(-0.14 + x), enElSuelo.en(0.44 + x, -1)), curva: Curves.easeIn);
          porrazo(pum + 340, 0.6, o);
          // Mira de cerca, sin contar ni meterse: le dejan levantarse.
          arbitro = _juezAtentoP.con(tronco: 24, cabeza: -16).en(dir * (x + 0.90), -dir);
          clave(ini + d * 0.80, _lados(q, _guardia(-0.16 + x, 1, 0.5), _rodillaP.en(0.44 + x, -1)));
          arbitro = null;
        }
        plano(ini + d * 0.2, zoom: 1.26);
        sonido(pum + 320, Sfx.crowd, vibra: true);
      case Accion.clinch:
        if (sitio == _Sitio.pie && pared == 0 && turno('reja', s.asalto) % 3 != 2) arrimar(ini, haciaElOtro);
        clave(ini, neutro());
        _collera++;
        if (sitio == _Sitio.pie) {
          // Da el paso con la mano por delante y el otro le sale al encuentro.
          final double x = rumbo * (q == 0 ? 1 : -1);
          clave(ini + d * 0.45,
              _lados(q, _empujaP.con(hD: 96, cD: 80, hT: 60, cT: 90).en(-0.19 + x),
                  _guardia(0.24 + x, -1).con(hD: 70, cD: 110)),
              curva: Curves.easeIn, capas: _Capas.normal);
        }
        sitio = _Sitio.clinch;
        clave(ini + d * 0.90, neutro());
        sonido(ini + d * 0.4, Sfx.whoosh);
      case Accion.separacion:
        clave(ini, neutro());
        if (sitio == _Sitio.suelo) {
          // Abajo no hay nada que separar: siguen peleando la posición. Antes
          // se ponían de pie de golpe.
          final _Par g1 = _bregaEnElSuelo(posSuelo, turno(('brega', posSuelo)), ver);
          clave(ini + d * 0.45, _lados(arriba, g1.$1, g1.$2));
          clave(ini + d * 0.90, neutro());
          break;
        }
        // Sale de la reja al soltarse.
        arrimar(ini, 0);
        _seguidos = 0;
        if (sitio == _Sitio.clinch && deRing) {
          // En el ring separa el árbitro: entra en medio y abre los brazos.
          final double x = rumbo * (q == 0 ? 1 : -1);
          final double dir = q == 0 ? 1 : -1;
          arbitro = _separaP.en(dir * x, dir);
          clave(ini + d * 0.35, _lados(q, _clinchP.en(-0.22 + x), _clinchP.en(0.22 + x, -1)), capas: _Capas.normal);
          sitio = _Sitio.pie;
          clave(ini + d * 0.75, _lados(q, _guardia(-0.44 + x), _guardia(0.44 + x, -1)), capas: _Capas.normal);
          arbitro = null;
          clave(ini + d * 0.95, neutro());
        } else if (sitio == _Sitio.clinch) {
          // Le empuja para soltarse y los dos vuelven a su distancia.
          final double x = rumbo * (q == 0 ? 1 : -1);
          clave(ini + d * 0.40,
              _lados(q, _empujaP.en(-0.20 + x), _atrasP.con(tronco: -8).en(0.30 + x, -1)),
              curva: Curves.easeOut, capas: _Capas.normal);
          sitio = _Sitio.pie;
          clave(ini + d * 0.90, neutro());
        }
        sitio = _Sitio.pie;
      case Accion.levantarse:
        clave(ini, neutro());
        if (sitio == _Sitio.suelo && pared != 0 && pared != haciaElOtro && q != arriba) {
          // Camina por la reja: apoya la espalda y sube pegado a ella.
          sitio = _Sitio.clinch;
          clave(ini + d * 0.28, _lados(q, _sentadoP.con(tronco: -22, hD: 40, cD: 120).en(-0.20), _enGuardiaP.en(0.20, -1)), capas: _Capas.normal);
          clave(ini + d * 0.54, _lados(q, _rodillaP.con(tronco: -6, hD: 60, cD: 110).en(-0.19), _shootP.con(y: 0.30, tronco: 52).en(0.14, -1)),
              capas: _Capas.normal);
          clave(ini + d * 0.78, _lados(q, _clinchP.con(tronco: -8, y: 0.40).en(-0.18), _clinchP.con(tronco: 34, y: 0.40).en(0.16, -1)),
              capas: _Capas.normal);
          sonido(ini + d * 0.3, Sfx.whoosh);
        } else if (sitio == _Sitio.suelo) {
          _subir(ini + d * 0.06, ini + d * 0.96, empuja: q != arriba);
        }
        sitio = _Sitio.pie;
      case Accion.pase:
        if (pared != 0 && pared != haciaElOtro) arrimar(ini, 0);
        clave(ini, neutro());
        // El de abajo no se despega de la lona: es el de arriba quien lo rodea.
        final (_Par antesDe, _Par medio) = switch (s.posicion) {
          FightState.groundMount => (
              _lados(q, _rodillaPechoP.en(0.20), _lateralAbajoP.en(0.28, -1)),
              _lados(q, _montadoP.con(y: 0.32, tronco: 36).en(0.34), _abajoP.en(0.30, -1)),
            ),
          FightState.groundBack => (
              _lados(q, _rodillaPechoP.en(0.16), _lateralAbajoP.con(tronco: -100, mD: 80, rD: -10).en(0.28, -1)),
              _lados(q, _porLaEspaldaP.con(y: 0.34, tronco: 46).en(-0.02), _tortugaP.con(y: 0.20).en(0.06)),
            ),
          _ => (
              _lados(q, _porEncimaP.con(tronco: 50).en(0.00), _guardiaAbajoP.con(mD: 104, rD: 40, mT: 92, rT: 30).en(0.32, -1)),
              _lados(q, _shootP.con(y: 0.22, tronco: 68, mD: 44, rD: -82, mT: -50, rT: -84).en(0.16), _lateralAbajoP.en(0.30, -1)),
            ),
        };
        clave(ini + d * 0.32, antesDe, capas: _Capas.normal);
        clave(ini + d * 0.64, medio, capas: _Capas.normal);
        posicion(s.posicion);
        arriba = q;
      case Accion.inmovilizacion:
        clave(ini, neutro());
        sitio = _Sitio.suelo;
        posSuelo = s.posicion;
        arriba = q;
        ver = s.variante == 2 ? 1 : 0;
        final _Par base = switch (s.variante) {
          3 => (_pechoAPechoP.con(tronco: 84, y: 0.15, mD: -30, mT: -50).en(0.24), _abajo2P.en(0.30, -1)),
          4 => (_kesaP.en(0.34), _lateralAbajoP.con(hD: 60, cD: 100).en(0.28, -1)),
          5 => (_porLaEspaldaP.con(y: 0.36, tronco: 30).en(-0.06), _tortugaP.con(y: 0.22).en(0.06)),
          // Aplastado contra el tapiz, dejando pasar el reloj.
          6 => (_porLaEspaldaP.con(y: 0.17, tronco: 70, cabeza: 24).en(-0.02), _bocaAbajoP.en(0.04)),
          _ => _enElSuelo(posSuelo, ver),
        };
        final _Postura? arbitroDeAntes = arbitro;
        for (int k = 1; k <= 4; k++) {
          final double f = k.isEven ? 1 : -1;
          // Con la espalda pegada, el árbitro se tira al tapiz y da la palmada.
          if (s.variante == 3 && k >= 2) {
            arbitro = _arrodilladoP.con(tronco: k >= 4 ? 80 : 60, hD: k >= 4 ? 40 : 110, cD: k >= 4 ? 10 : 80).en(q == 0 ? 0.78 : -0.78, q == 0 ? -1 : 1);
          }
          clave(ini + d * (0.2 * k), _lados(q, base.$1.con(tronco: base.$1.tronco + 7 * f), base.$2.con(mD: base.$2.mD + 26 * f, mT: base.$2.mT - 20 * f, cabeza: base.$2.cabeza + 12 * f)),
              capas: _capasDelSuelo());
        }
        porrazo(ini + d * 0.2, 0.35, o);
        if (s.variante == 3) {
          porrazo(ini + d * 0.8, 0.6, o);
          sonido(ini + d * 0.8, Sfx.crowd, vibra: true);
        }
        clave(ini + d * 0.95, _lados(q, base.$1, base.$2), capas: _capasDelSuelo());
        arbitro = arbitroDeAntes;
      case Accion.volteo:
        arrimar(ini, 0);
        sitio = _Sitio.suelo;
        arriba = q;
        posSuelo = FightState.groundBack;
        clave(ini, neutro());
        final _Par agarrado = _lados(q, _porLaEspaldaP.con(y: 0.36, tronco: 30).en(-0.06), _tortugaP.con(y: 0.22).en(0.06));
        clave(ini + d * 0.2, agarrado);
        // Rueda con él por el tapiz.
        clave(ini + d * 0.42, _lados(q, _cayendoP.en(-0.02), _bocaAbajoP.con(tronco: 100).en(0.10, -1)), capas: _Capas.normal);
        clave(ini + d * 0.60, _lados(q, _lonaP.en(0.16, -1), _lonaP.en(0.10)), capas: _Capas.normal);
        porrazo(ini + d * 0.60, 0.5, o);
        if (s.variante == 1) {
          // En cadena: sin soltar, rueda otra vez.
          clave(ini + d * 0.70, agarrado);
          clave(ini + d * 0.80, _lados(q, _cayendoP.en(-0.02), _bocaAbajoP.con(tronco: 100).en(0.10, -1)), capas: _Capas.normal);
          clave(ini + d * 0.90, _lados(q, _lonaP.en(0.16, -1), _lonaP.en(0.10)), capas: _Capas.normal);
          porrazo(ini + d * 0.90, 0.5, o);
          sonido(ini + d * 0.92, Sfx.crowd);
          clave(ini + d * 0.98, agarrado);
        } else {
          clave(ini + d * 0.82, agarrado);
        }
      case Accion.raspado when pared != 0:
        // Contra la reja no hay sitio para rodar: se la quita de encima y ya
        // en el centro le da la vuelta.
        arrimar(ini, 0);
        sitio = _Sitio.suelo;
        clave(ini, neutro());
        clave(ini + d * 0.25, _lados(q, _sentadoP.con(tronco: 40, hD: 80, cD: 70).en(-0.10), _enGuardiaP.con(tronco: 40).en(0.22, -1)),
            capas: _Capas.normal);
        clave(ini + d * 0.46, _lados(q, _rodillaP.con(tronco: 30, hD: 90, cD: 80).en(0.02), _cayendoP.con(y: 0.24, tronco: -72).en(0.30, -1)),
            capas: _Capas.normal);
        clave(ini + d * 0.65, _lados(q, _caeEncimaP.en(0.10), _lonaP.en(0.30, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.65, 0.5, o);
        posSuelo = s.posicion == FightState.standing ? FightState.groundGuard : s.posicion;
        arriba = q;
      case Accion.raspado when s.variante == 1:
        // Inversión: desde abajo mete el brazo, sale por detrás y queda encima.
        sitio = _Sitio.suelo;
        clave(ini, neutro());
        clave(ini + d * 0.30, _lados(q, _tortugaP.con(y: 0.30).en(0.02), _porLaEspaldaP.con(y: 0.40).en(-0.04)), capas: _Capas.normal);
        clave(ini + d * 0.58, _lados(q, _rodillaP.con(tronco: 40, hD: 80, cD: 70).en(-0.26), _tortugaP.con(y: 0.26).en(0.10)), capas: _Capas.normal);
        clave(ini + d * 0.84, _lados(q, _porLaEspaldaP.en(-0.02), _bocaAbajoP.en(0.02)), capas: _Capas.normal);
        porrazo(ini + d * 0.84, 0.5, o);
        sonido(ini + d * 0.3, Sfx.whoosh);
        posSuelo = FightState.groundBack;
        arriba = q;
      case Accion.raspado when s.variante == 2:
        // Escapada: hace base, se arranca las manos y se pone de pie.
        sitio = _Sitio.suelo;
        clave(ini, neutro());
        clave(ini + d * 0.25, _lados(q, _tortugaP.en(0.04), _porLaEspaldaP.en(-0.04)), capas: _Capas.normal);
        clave(ini + d * 0.50, _lados(q, _rodillaP.con(tronco: 30).en(-0.04), _porLaEspaldaP.con(y: 0.36, tronco: 40).en(0.14)), capas: _Capas.normal);
        clave(ini + d * 0.78, _lados(q, _agacheP.en(-0.36), _rodillaP.en(0.28, -1)), capas: _Capas.normal);
        sonido(ini + d * 0.55, Sfx.whoosh);
        sitio = _Sitio.pie;
      case Accion.raspado when s.variante == 3:
        // Tirón a guardia: le agarra, se sienta, y desde abajo lo vuelca.
        clave(ini, neutro());
        clave(ini + d * 0.18, _lados(q, _clinchP.en(-0.12), _clinchP.en(0.18, -1)), capas: _Capas.normal);
        clave(ini + d * 0.36, _lados(q, _sentadoP.con(tronco: -20, hD: 100, cD: 90).en(-0.04), _dobladoP.en(0.28, -1)),
            curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.36, 0.3, o);
        clave(ini + d * 0.54, _lados(q, _mariposaP.en(0.02), _enGuardiaP.en(0.28, -1)), capas: _Capas.normal);
        clave(ini + d * 0.76, _lados(q, _shootP.con(y: 0.22).en(0.06), _lonaP.en(0.30, -1)), capas: _Capas.normal);
        porrazo(ini + d * 0.76, 0.5, o);
        sitio = _Sitio.suelo;
        posSuelo = FightState.groundGuard;
        arriba = q;
      case Accion.raspado:
        sitio = _Sitio.suelo;
        clave(ini, neutro());
        // Se sienta, le coge, se levanta sobre una rodilla volcándolo y cae encima.
        clave(ini + d * 0.25, _lados(q, _sentadoP.con(tronco: 40, hD: 80, cD: 70).en(-0.10), _enGuardiaP.con(tronco: 40).en(0.22, -1)),
            capas: _Capas.normal);
        clave(ini + d * 0.46, _lados(q, _rodillaP.con(tronco: 30, hD: 90, cD: 80).en(0.02), _cayendoP.con(y: 0.24, tronco: -72).en(0.30, -1)),
            capas: _Capas.normal);
        clave(ini + d * 0.65, _lados(q, _caeEncimaP.en(0.10), _lonaP.en(0.30, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.65, 0.5, o);
        posSuelo = s.posicion == FightState.standing ? FightState.groundGuard : s.posicion;
        arriba = q;
      case Accion.empujonFuera when s.variante == 1:
        // Le coge del brazo, da un paso atrás y le deja salir de largo.
        sitio = _Sitio.pie;
        clave(ini, neutro());
        final double x1 = rumbo * (q == 0 ? 1 : -1);
        clave(ini + d * 0.25, _lados(q, _agarreP.en(-0.10 + x1), _agarreP.en(0.18 + x1, -1)), capas: _Capas.normal);
        clave(ini + d * 0.50, _lados(q, _atrasP.con(tronco: -26, hD: 96, cD: 92, hT: 80, cT: 90).en(-0.50 + x1), _shootP.con(y: 0.42, tronco: 46).en(-0.14 + x1, -1)),
            curva: Curves.easeIn, capas: _Capas.normal);
        clave(ini + d * 0.80, _lados(q, _perfilP.en(-0.22 + x1), _cayendoP.en(-0.82 + x1, -1)), curva: Curves.easeOut, capas: _Capas.normal);
        porrazo(ini + d * 0.80, 0.3, o);
        sonido(ini + d * 0.35, Sfx.whoosh);
      case Accion.empujonFuera when s.variante == 2:
        // Las dos manos al pecho y el otro se cae de la plataforma.
        sitio = _Sitio.pie;
        clave(ini, neutro());
        final double x2 = rumbo * (q == 0 ? 1 : -1);
        clave(ini + d * 0.25, _lados(q, _perfilP.con(y: 0.40, hD: 40, cD: 160, hT: 30, cT: 160).en(-0.04 + x2), _guardia(0.30 + x2, -1)), curva: Curves.easeIn);
        clave(ini + d * 0.42, _lados(q, _estocadaP.con(hT: 92, cT: 92).en(0.12 + x2), _tocado(0.44 + x2, -1)), curva: Curves.easeIn);
        golpe(ini + d * 0.42, _Parte.manoD, 0.8, q);
        clave(ini + d * 0.66, _lados(q, _estocadaP.con(hT: 92, cT: 92).en(0.14 + x2), _cayendoP.con(y: 0.50).en(0.86 + x2, -1)), capas: _Capas.normal);
        clave(ini + d * 0.90, _lados(q, _perfilP.en(0.10 + x2), _lonaP.en(1.02 + x2, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(ini + d * 0.90, 0.8, o);
        sonido(ini + d * 0.92, Sfx.crowd, vibra: true);
      case Accion.empujonFuera:
        sitio = _Sitio.pie;
        clave(ini, neutro());
        final double dir = q == 0 ? 1 : -1;
        final double x = rumbo * dir;
        clave(ini + d * 0.25, _lados(q, _clinchP.en(-0.10 + x), _clinchP.en(0.18 + x, -1)), capas: _Capas.normal);
        clave(ini + d * 0.62, _lados(q, _shootP.con(y: 0.42, tronco: 40, hD: 92, cD: 92, hT: 88, cT: 90).en(0.36 + x), _atrasP.en(0.78 + x, -1)),
            curva: Curves.easeIn, capas: _Capas.normal);
        clave(ini + d * 0.85, _lados(q, _base(0.20 + x), _cayendoP.en(0.92 + x, -1)), capas: _Capas.normal);
        porrazo(ini + d * 0.85, 0.4, o);
        sonido(ini + d * 0.3, Sfx.whoosh);
      case Accion.saludo:
        arrimar(ini, 0);
        sitio = _Sitio.pie;
        clave(ini, neutro());
        final (_Postura yo, _Postura el) = _saludoDe();
        clave(ini + d * 0.30, (yo.en(-0.22), el.en(0.22, -1)), capas: _Capas.normal);
        clave(ini + d * 0.62, (yo.en(-0.22), el.en(0.22, -1)), capas: _Capas.normal);
        clave(ini + d * 0.80, (_base(-0.30), _base(0.30, -1)), capas: _Capas.normal);
        if (estilo == Estilo2D.boxeo || estilo == Estilo2D.kick) sonido(ini + d * 0.32, Sfx.bell);
      case Accion.celebracion:
        _parada(s, porSumision);
        return;
      case Accion.finDeLaPelea:
        _final(s, porSumision);
        return;
      default:
        break;
    }
    abrazando = false;
    clave(ini + d, neutro());
    plano(ini + d);
    // Caídos, las manos no se quedan en el aire: cada uno agarra algo del otro.
    if (s.accion == Accion.derribo ||
        (s.accion == Accion.caida && s.variante == 8) ||
        s.accion == Accion.derriboParado ||
        s.accion == Accion.alSuelo ||
        s.accion == Accion.raspado ||
        s.accion == Accion.pase ||
        s.accion == Accion.volteo) {
      // En el pase y el raspado ya han llegado antes: las manos, con ellos.
      final bool llega = s.accion == Accion.pase || s.accion == Accion.raspado;
      apoyar(ini + d * (llega ? 0.66 : 0.9), s.fin.toDouble());
    }
    // Y en el clinch, lo mismo en cuanto se enganchan.
    if (s.accion == Accion.clinch) apoyar(ini + d * 0.9, s.fin.toDouble());
  }

  /// Quien encadena golpes se lleva al otro a la reja; el acorralado sale en
  /// cuanto mete uno, o dando vueltas si la cosa se alarga.
  void _quienArrincona(Suceso s) {
    if (!conBorde) return;
    final int q = s.quien;
    final bool entra = s.acierta && !s.flojo;
    if (pared != 0) {
      _contraElBordeVan++;
      final int acorralado = pared > 0 ? 1 : 0;
      if ((q == acorralado && entra) || _contraElBordeVan >= 7) {
        arrimar(s.ms, 0);
        _seguidos = 0;
      }
      return;
    }
    if (!entra) return;
    _seguidos = q == _ultimoQuePega ? _seguidos + 1 : 1;
    _ultimoQuePega = q;
    final bool aprieta = planes[q] == Tactic.seekKnockout && mandos[q] >= 0.4;
    final bool escurre = planes[1 - q] == Tactic.keepDistance && mandos[1 - q] >= 0.5;
    if (_seguidos >= (aprieta ? 2 : (escurre ? 4 : 3)) && (aprieta || turno('acorrala', s.asalto).isEven)) {
      arrimar(s.ms, q == 0 ? 1 : -1);
      cartel(s.ms, _lugarDelOnline.esRing
          ? '¡CONTRA LAS CUERDAS!'
          : _recinto.tipo == TipoDeArena.calle
              ? '¡CONTRA LA VALLA!'
              : '¡CONTRA LA REJA!');
    }
  }

  /// Cómo se saluda antes de empezar en cada deporte.
  (_Postura, _Postura) _saludoDe() => switch (estilo) {
        // Reverencia.
        Estilo2D.karate || Estilo2D.taekwondo || Estilo2D.judo => (_reverenciaP, _reverenciaP),
        // Chocan los guantes.
        Estilo2D.boxeo || Estilo2D.kick => (_chocaP, _chocaP),
        // La palmada y el puño del jiu-jitsu.
        Estilo2D.jiujitsu || Estilo2D.sinKimono => (_palmadaP, _palmadaP),
        // La mano, como en la lucha.
        _ => (_manoP, _manoP),
      };

  void _llave(int q, _Llave l, double ini, double d, {required bool fin, bool yaDentro = false}) {
    _Par de(_Par p) => _lados(q, p.$1, p.$2);
    // Vista desde B, la capa que iba delante cambia de dueño.
    final _Capas capas = q == 0
        ? l.capas
        : (l.capas == _Capas.receptorDelante ? _Capas.normal : _Capas.receptorDelante);
    if (!yaDentro) clave(ini, neutro());
    for (final (double f, _Par par) in fin
        ? [(0.14, l.agarrado), (0.30, l.apretando), (0.42, l.agarrado), (0.56, l.apretando), (0.74, l.apretando)]
        : [(0.22, l.agarrado), (0.38, l.apretando), (0.53, l.agarrado), (0.70, l.apretando)]) {
      clave(ini + d * f, de(par), capas: capas, llave: l, de: q);
    }
    if (fin) {
      // Golpea varias veces con la mano libre: se rinde, y se ve.
      final (_Postura yo, _Postura el) = l.apretando;
      final bool cerca = l.capas == _Capas.cabezaDelReceptor;
      _Postura toca(double f) => cerca ? el.con(hD: 33 + 70 * f, cD: -4 + 150 * f) : el.con(hT: 105 + 45 * f, cT: 30 + 115 * f);
      for (int i = 0; i < 4; i++) {
        final double f = 0.76 + 0.075 * i;
        clave(ini + d * f, de((yo, toca(i.isEven ? 0 : 1))), capas: capas, llave: l, de: q);
        if (i.isOdd) sonido(ini + d * f, Sfx.whoosh);
      }
      cartel(ini + d * 0.79, '¡SE RINDE!');
    }
    // La llave que cierra no suelta hasta que el árbitro está encima.
    final double desde = _t(ini + d * 0.16), hasta = _t(ini + (fin ? d + 900 : d * 0.75));
    agarres.add(_Agarres(desde, hasta, q == 0 ? l.agarres : _delOtro(l.agarres)));
    apuro.addAll(fin
        ? [(desde, 0.0), (_t(ini + d * 0.30), 0.5), (_t(ini + d * 0.42), 0.4), (_t(ini + d * 0.56), 0.72),
            (_t(ini + d * 0.74), 1.0), (max(desde, hasta - 1e-4), 1.0), (hasta, 0.0)]
        : [(desde, 0.0), (_t(ini + d * 0.38), 0.6), (_t(ini + d * 0.53), 0.45), (_t(ini + d * 0.70), 0.85), (hasta, 0.0)]);
    apretones.add((desde: desde, hasta: hasta, junta: l.junta, quien: q));
    plano(ini + d * 0.35, zoom: fin ? 1.4 : 1.3);
    if (fin) plano(ini + d, zoom: 1.4);
  }

  /// Falta: el árbitro se mete en medio, los aparta, señala al que la ha
  /// hecho, avisa con el brazo en alto y les hace seguir.
  void _falta(Suceso s) {
    final int q = s.quien;
    final double ini = s.ms.toDouble(), d = s.dura.toDouble();
    final double lado = q == 0 ? 1 : -1;
    arrimar(ini, 0);
    if (sitio == _Sitio.suelo) {
      // En el suelo para el tiempo, avisa y siguen donde estaban.
      clave(ini, neutro());
      arbitro = _juezInclinadoP.en(0.58 * lado, -lado);
      clave(ini + d * 0.30, neutro());
      arbitro = _senalaP.en(0.64 * lado, -lado);
      clave(ini + d * 0.65, neutro());
      arbitro = null;
      clave(ini + d, neutro());
      apoyar(ini, s.fin.toDouble());
      return;
    }
    clave(ini, neutro());
    sitio = _Sitio.pie;
    void pon(double f, _Postura el, _Postura otro) => clave(ini + d * f, _lados(q, el, otro), capas: _Capas.normal);
    plano(ini + d * 0.2);
    // Se mete en medio y los separa con un brazo a cada lado.
    arbitro = _separaP.en(0, lado);
    pon(0.22, _guardia(-0.46), _guardia(0.46, -1));
    pon(0.34, _esperaP.en(-0.54), _esperaP.en(0.54, -1));
    // Se gira al que la ha hecho y le señala.
    arbitro = _senalaP.en(-0.06 * lado, -lado);
    pon(0.50, _abatidoP.en(-0.54), _esperaP.en(0.54, -1));
    // El brazo en alto: avisado (o un punto menos).
    arbitro = _esperaP.con(hD: 165, cD: 178).en(0, -lado);
    pon(0.68, _esperaP.en(-0.54), _esperaP.en(0.54, -1));
    // Y el gesto de que sigan.
    arbitro = _esperaP.con(tronco: 18, hD: 70, cD: 50).en(0, -lado);
    pon(0.84, _guardia(-0.40), _guardia(0.40, -1));
    arbitro = null;
    clave(ini + d, neutro());
    apoyar(ini, s.fin.toDouble());
    sonido(ini + d * 0.2, Sfx.crowd);
  }

  /// Del suelo a de pie, sin revolverse: el de arriba se levanta y da un paso
  /// atrás, y el de abajo se apoya en la mano, saca la pierna y sube. Con
  /// [empuja] (es el de abajo quien lo busca), antes se lo quita de encima.
  /// Cada uno por su lado, sin cruzarse. De [desde] a [hasta], en ms.
  void _subir(double desde, double hasta, {bool empuja = false}) {
    final double d = hasta - desde;
    final _Postura sentado = _sentadoP.con(tronco: -30, cabeza: 14, hD: -36, cD: -10, hT: 60, cT: 140);
    void pon(double f, _Postura deArriba, _Postura deAbajo) =>
        clave(desde + d * f, _lados(arriba, deArriba, deAbajo), capas: _Capas.normal);
    final _Par tendidos = _enElSuelo(posSuelo, ver);
    if (tendidos.$2.mira > 0) {
      final _Postura de = _agacheP.con(y: 0.46, tronco: 34).en(-0.20);
      pon(0.12, de, tendidos.$2);
      pon(0.18, de, _lonaP.en(tendidos.$2.x, -1));
    }
    if (empuja) {
      pon(0.22, _atrasP.con(y: 0.40, tronco: -10).en(-0.04), tendidos.$2.con(hD: 96, cD: 100, hT: 90, cT: 96));
    }
    sitio = _Sitio.pie;
    pon(0.34, _agacheP.con(y: 0.44, tronco: 30).en(-0.24), sentado.en(0.34, -1));
    pon(0.52, _guardia(-0.42), sentado.con(tronco: -22, cabeza: 6).en(0.36, -1));
    pon(0.70, _guardia(-0.42, 1, 0.4), _rodillaP.con(tronco: 28, hD: 24, cD: 60).en(0.38, -1));
    pon(0.87, _guardia(-0.38), _agacheP.con(y: 0.44, tronco: 24).en(0.36, -1));
  }

  /// Sin acción en el suelo: el árbitro les toca la espalda y los pone de pie.
  void _dePie(Suceso s) {
    final int q = s.quien;
    final double ini = s.ms.toDouble(), d = s.dura.toDouble();
    // Por el lado en el que ya está: sin cruzar por detrás de ellos.
    final double lado = (claves.isEmpty ? 1.0 : claves.last.arbitro?.x ?? 1.0) - corre >= 0 ? 1 : -1;
    arrimar(ini, 0);
    clave(ini, neutro());
    // Se agacha a su lado y les da el toque.
    arbitro = _juezInclinadoP.en(0.60 * lado, -lado);
    clave(ini + d * 0.22, neutro());
    arbitro = _juezInclinadoP.con(tronco: 44, hD: 90, cD: 88).en(0.52 * lado, -lado);
    clave(ini + d * 0.30, neutro());
    cartel(ini + d * 0.25, '¡DE PIE!');
    // Se levantan y él se aparta a un lado, sin meterse entre ellos.
    arbitro = _juezAtentoP.en(0.66 * lado, -lado);
    _subir(ini + d * 0.30, ini + d * 0.80);
    arbitro = _juezAtentoP.en(0.80 * lado, -lado);
    clave(ini + d * 0.84, (_guardia(-0.44), _guardia(0.44, -1)), capas: _Capas.normal);
    clave(ini + d * 0.90, _lados(q, _guardia(-0.38), _guardia(0.38, -1)), capas: _Capas.normal);
    arbitro = null;
    clave(ini + d, neutro());
    plano(ini + d);
    sonido(ini + d * 0.3, Sfx.whoosh);
  }

  /// Se acabó sin golpe final: el árbitro llega andando, lo para, el que gana
  /// lo celebra y al final se le levanta la mano. Todo por pasos, sin tirones.
  /// [Suceso.variante] 1: es una parada (y no una victoria a los puntos).
  void _parada(Suceso s, bool rendido) {
    final int q = s.quien;
    final double ini = s.ms.toDouble(), d = s.dura.toDouble();
    final double lado = q == 0 ? 1 : -1;
    final int motivo = s.variante ?? 0;
    if (motivo >= 2) {
      _paradaPorDano(s, motivo);
      return;
    }
    final bool parada = motivo == 1;
    arrimar(ini, 0);
    final bool enLaLona = sitio == _Sitio.suelo;
    final _Postura? juezAntes = arbitro ?? (claves.isEmpty ? null : claves.last.arbitro);
    final bool yaEstaba = juezAntes != null && juezAntes.x.abs() <= 1.5;
    arbitro = yaEstaba ? juezAntes : _esperaP.en(1.3 * lado, -lado);
    final _Postura enMedio = _esperaP.en(-0.02, -lado);
    void pon(double f, _Postura gana, _Postura pierde) =>
        clave(ini + d * f, _lados(q, gana, pierde), capas: _Capas.normal);
    // Un instante quietos: se ve cómo ha quedado. Con el que se ha rendido, la
    // llave sigue puesta: volver a la postura de antes la soltaba de golpe, con
    // el círculo recién lleno, y parecía que seguían peleando.
    final _Par llave = claves.isEmpty ? neutro() : (_mover(claves.last.a, -corre), _mover(claves.last.r, -corre));
    final _Capas suyas = claves.isEmpty ? _Capas.normal : claves.last.capas;
    if (rendido) {
      clave(ini, llave, capas: suyas);
    } else {
      clave(ini, neutro());
    }
    if (enLaLona) {
      // El de abajo ya no se defiende y el de arriba sigue: el árbitro se
      // lanza, le sujeta y se lo quita de encima.
      final _Par tenida = rendido ? llave : (claves.isEmpty ? neutro() : (_mover(claves.last.a, -corre), _mover(claves.last.r, -corre)));
      final _Capas capas = rendido ? suyas : (claves.isEmpty ? _Capas.normal : claves.last.capas);
      clave(ini, tenida, capas: capas);
      if (parada && arriba == q) {
        // El de arriba no para por su cuenta: sigue pegando hasta que el
        // árbitro le agarra.
        final double desde = (arbitro?.x.abs() ?? 1.3).clamp(0.34, 1.5);
        _Postura llega(double ms) {
          final double f = (ms / 980).clamp(0.0, 1.0);
          return _juezInclinadoP.en((desde + (0.34 - desde) * f) * lado, -lado);
        }
        _Par ultimo = tenida;
        for (int i = 0; i < 3; i++) {
          final g = _golpeDesdeArriba(posSuelo, i.isEven ? 10 : 12, true, ver);
          final double t = 340.0 * i;
          arbitro = llega(t + 130);
          clave(ini + t + 130, _lados(q, g.carga.$1, g.carga.$2));
          arbitro = llega(t + 300);
          ultimo = _lados(q, g.cae.$1, g.cae.$2);
          clave(ini + t + 300, ultimo, curva: Curves.easeIn);
          golpe(ini + t + 300, g.parte, 0.5, q);
        }
        // Le agarra, y ahí se acaban los golpes.
        cartel(ini + 1080, '¡SE ACABÓ!');
        arbitro = _juezInclinadoP.con(tronco: 30, hD: 92, cD: 78, hT: 80, cT: 70).en(0.18 * lado, -lado);
        clave(ini + 1120, ultimo);
        arbitro = _juezInclinadoP.con(tronco: 14, y: 0.46, hD: 92, cD: 92, hT: 80, cT: 60).en(0.30 * lado, -lado);
        clave(ini + max(d * 0.27, 1420), tenida, capas: capas);
      } else {
        arbitro = _juezAtentoP.con(tronco: 30).en(0.62 * lado, -lado);
        clave(ini + d * 0.08, tenida, capas: capas);
        arbitro = _juezInclinadoP.en(0.36 * lado, -lado);
        clave(ini + d * 0.16, tenida, capas: capas);
        cartel(ini + d * 0.16, rendido ? '¡SE RINDE!' : '¡SE ACABÓ!');
        // Los brazos abriéndose y cruzándose: parado.
        arbitro = _juezInclinadoP.con(tronco: 14, y: 0.46, hD: 92, cD: 92, hT: 80, cT: 60).en(0.30 * lado, -lado);
        clave(ini + d * 0.26, tenida, capas: capas);
      }
      sitio = _Sitio.pie;
      // El que pierde se queda tendido, sin moverse.
      // Quien se rinde no está noqueado: se queda sentado, dolido.
      final _Postura tendido = rendido ? _sentadoP.con(tronco: -20, cabeza: 34) : _lonaP.con(hD: -60, cD: -30);
      arbitro = _juezInclinadoP.en(0.20 * lado, -lado);
      // El que gana se levanta, se aparta y entonces lo celebra.
      pon(0.36, _rodillaP.en(-0.34), tendido.en(0.42, -1));
      arbitro = _juezInclinadoP.con(cabeza: 8, hD: 56, cD: 72, hT: 40, cT: 60).en(0.64 * lado, -lado);
      pon(0.45, _esperaP.en(-0.48), tendido.en(0.42, -1));
      pon(0.53, _victoriaP.en(-0.52), tendido.en(0.42, -1));
      pon(0.62, _victoriaP.con(cabeza: -28).en(-0.52), tendido.en(0.42, -1));
      // Y el otro se incorpora poco a poco: sentado, rodilla y de pie.
      final _Postura sentado = _sentadoP.con(tronco: -20, cabeza: 34);
      pon(0.70, _esperaP.en(-0.50), sentado.en(0.40, -1));
      arbitro = enMedio;
      pon(0.77, _esperaP.en(-0.40), _rodillaP.con(tronco: 26, cabeza: 30, hD: 20, cD: 40).en(0.40, -1));
    } else {
      sitio = _Sitio.pie;
      // De pie (una guillotina), la llave aguanta un momento antes de soltar.
      if (rendido) clave(ini + d * 0.10, llave, capas: suyas);
      // El que pierde se duele mientras el árbitro se mete en medio.
      if (parada) {
        // Y el que gana le sigue pegando hasta que se interpone.
        final _Postura viene = arbitro ?? _esperaP.en(1.3 * lado, -lado);
        double x = viene.x;
        void golpea(double ms, _Postura gana, _Postura pierde) {
          x = viene.x + (0.55 * lado - viene.x) * (ms / 700).clamp(0.0, 1.0);
          arbitro = _juezAtentoP.con(tronco: 24).en(x, -lado);
          clave(ini + ms, _lados(q, gana, pierde), capas: _Capas.normal);
        }
        final _Postura dolido = _tambaleoP.en(0.36, -1);
        golpea(150, _guardia(-0.32), dolido);
        golpea(300, _directoP.en(-0.28), _tambaleoP.con(cabeza: 46, tronco: -14).en(0.37, -1));
        golpe(ini + 300, _Parte.manoT, 0.5, q);
        golpea(470, _guardia(-0.32), dolido);
        golpea(650, _ganchoP.en(-0.26), _tambaleoP.con(cabeza: 8, tronco: -16).en(0.38, -1));
        golpe(ini + 650, _Parte.manoT, 0.55, q);
      } else {
        pon(0.14, _guardia(-0.38), _tambaleoP.en(0.36, -1));
      }
      if (parada) {
        // Se interpone de un paso y agita los brazos cruzándolos.
        arbitro = _paraP.en(-0.02, -lado);
        pon(0.22, _guardia(-0.42), _tambaleoP.en(0.40, -1));
        arbitro = _para2P.en(-0.02, -lado);
        pon(0.28, _guardia(-0.44), _tambaleoP.en(0.40, -1));
        arbitro = _paraP.en(-0.02, -lado);
        pon(0.34, _guardia(-0.44), _tambaleoP.en(0.42, -1));
        // Y se vuelve a ver cómo está.
        arbitro = _juezAtentoP.con(tronco: 26, hD: 60, cD: 80).en(0.16 * lado, lado);
        pon(0.42, _esperaP.en(-0.44), _abatidoP.en(0.42, -1));
      } else {
        arbitro = enMedio;
        pon(0.30, _guardia(-0.44), _tambaleoP.en(0.40, -1));
        pon(0.40, _esperaP.en(-0.44), _abatidoP.en(0.40, -1));
      }
      arbitro = enMedio;
      pon(0.52, _victoriaP.en(-0.42), _abatidoP.en(0.42, -1));
      pon(0.66, _victoriaP.con(cabeza: -28).en(-0.42), _abatidoP.en(0.42, -1));
    }
    sonido(ini + d * 0.5, Sfx.crowd, vibra: true);
    if (parada && !enLaLona) cartel(ini + d * 0.24, '¡SE ACABÓ!');
    if (estilo == Estilo2D.karate || estilo == Estilo2D.taekwondo || estilo == Estilo2D.judo) {
      // Se colocan, se saludan y el árbitro señala al que ha ganado. Si venían
      // del tapiz, cuando el otro ya se ha puesto en pie.
      pon(enLaLona ? 0.84 : 0.76, _esperaP.en(-0.36), _esperaP.en(0.36, -1));
      pon(enLaLona ? 0.91 : 0.86, _reverenciaP.en(-0.36), _reverenciaP.en(0.36, -1));
      arbitro = _paraP.con(hD: 112, cD: 112, hT: 10, cT: 20).en(-0.02, -lado);
      pon(1.0, _esperaP.en(-0.36), _esperaP.en(0.36, -1));
    } else {
      // El árbitro en medio y le levanta la mano al que gana.
      pon(0.80, _esperaP.en(-0.32), _abatidoP.en(0.36, -1));
      arbitro = _esperaP.con(hD: 150, cD: 160).en(-0.02, -lado);
      pon(0.90, _brazoArriba(0).en(-0.28), _abatidoP.en(0.36, -1));
      pon(1.0, _brazoArriba(0).en(-0.28), _abatidoP.en(0.36, -1));
    }
  }

  /// No puede seguir (lesión, corte, toalla o descalificación). Sin prisas:
  /// se ve el daño, el árbitro para, el otro se aparta, le miran, el árbitro
  /// cruza los brazos, y al final le levanta la mano al que gana.
  /// [motivo]: 2 la pierna, 3 el brazo, 4 las costillas, 5 un corte, 6 la
  /// toalla, 7 descalificado.
  void _paradaPorDano(Suceso s, int motivo) {
    final int q = s.quien;
    final double ini = s.ms.toDouble(), d = s.dura.toDouble();
    final double lado = q == 0 ? 1 : -1;
    final bool enLaLona = sitio == _Sitio.suelo;
    arrimar(ini, 0);
    cartel(
        ini + d * 0.03,
        switch (motivo) {
          5 => '¡EL MÉDICO LO PARA!',
          6 => '¡TIRAN LA TOALLA!',
          7 => '¡DESCALIFICADO!',
          _ => '¡LESIÓN!',
        });
    // El que no sigue, a la derecha del que gana.
    void pon(double f, _Postura gana, _Postura herido, {Curve curva = Curves.easeInOut}) =>
        clave(ini + d * f, _lados(q, gana, herido), curva: curva, capas: _Capas.normal);
    _Postura juez(_Postura p, double px, [double mira = -1]) => p.en(px * lado, mira * lado);

    // Cómo lo lleva según dónde le duele: el primer gesto, y cómo se queda.
    final (_Postura queja, _Postura queda) = switch (motivo) {
      2 => (_pataTocadaP, _sentadoHeridoP),
      3 => (_brazoHeridoP, _brazoHeridoP.con(y: 0.44, tronco: 28)),
      4 => (_dolorP, _arrodilladoP.con(tronco: 56, cabeza: 24, hD: 24, cD: 120, hT: 18, cT: 110)),
      5 => (_manosACaraP, _manosACaraP.con(tronco: 24, cabeza: 34)),
      _ => (_abatidoP, _abatidoP),
    };
    final bool alSuelo = motivo == 2;

    arbitro = juez(_juezAtentoP, 0.84);
    clave(ini, neutro());
    if (enLaLona) {
      // Se queja desde abajo; el árbitro se mete y el de arriba se levanta.
      clave(ini + d * 0.05, neutro());
      sitio = _Sitio.pie;
      arbitro = juez(_juezInclinadoP, 0.50);
      pon(0.13, _rodillaP.en(-0.20), _sentadoHeridoP.en(0.40, -1));
      arbitro = juez(_separaP, 0.08);
      pon(0.22, _rodillaP.en(-0.34), _sentadoHeridoP.con(tronco: 30).en(0.42, -1));
      pon(0.30, _esperaP.en(-0.52), _sentadoHeridoP.en(0.42, -1));
    } else {
      sitio = _Sitio.pie;
      // Se le nota: se queja y da un paso atrás.
      pon(0.07, _guardia(-0.34), queja.en(0.34, -1));
      pon(0.14, _guardia(-0.34), motivo == 2 ? _cojeaP.en(0.40, -1) : queja.en(0.40, -1));
      // El árbitro se mete entre los dos, con calma, y manda apartarse.
      arbitro = juez(_juezAtentoP, 0.30, -1);
      pon(0.21, _guardia(-0.38), queda.en(0.42, -1), curva: alSuelo ? Curves.easeIn : Curves.easeInOut);
      arbitro = juez(_separaP, 0.02);
      pon(0.30, _esperaP.en(-0.52), queda.en(0.42, -1));
    }
    // El que gana espera apartado; el árbitro se acerca a mirarle. Solo se
    // agacha si el otro está abajo: a uno de pie se le mira de pie.
    final _Postura mira = queda.alto < 0.36
        ? _juezInclinadoP.con(cabeza: 6, hD: 50, cD: 66, hT: 36, cT: 56)
        : _juezAtentoP.con(tronco: 12, cabeza: 6, hD: 40, cD: 80);
    arbitro = juez(mira, 0.14, 1);
    pon(0.40, _esperaP.en(-0.62), queda.en(0.44, -1));
    pon(0.48, _esperaP.en(-0.64), queda.con(cabeza: queda.cabeza - 14).en(0.44, -1));
    pon(0.55, _esperaP.en(-0.64), queda.con(cabeza: queda.cabeza + 6).en(0.44, -1));
    // No sigue: se vuelve y cruza los brazos dos veces.
    cartel(ini + d * 0.60, '¡SE ACABÓ!');
    for (final (double f, _Postura brazos) in [(0.60, _paraP), (0.63, _para2P), (0.66, _paraP), (0.69, _para2P)]) {
      arbitro = juez(brazos, 0.04);
      pon(f, _esperaP.en(-0.62), queda.en(0.44, -1));
    }
    sonido(ini + d * 0.62, Sfx.bellEnd);
    // El que gana levanta los brazos; el árbitro vuelve con el otro.
    arbitro = juez(mira, 0.16, 1);
    pon(0.76, _victoriaP.en(-0.52), queda.en(0.44, -1));
    sonido(ini + d * 0.76, Sfx.crowd, vibra: true);
    // Se levanta como puede y el árbitro le alza la mano al que gana.
    final _Postura enPie = motivo == 2 ? _abatidoP.con(mD: 24, rD: -8, tronco: 16) : _abatidoP;
    if (motivo == 2 || motivo == 4) {
      pon(0.80, _esperaP.en(-0.46), _rodillaP.con(tronco: 26, cabeza: 28, hD: 20, cD: 40).en(0.42, -1));
    }
    arbitro = juez(_juezAtentoP, 0.18, 1);
    pon(0.86, _esperaP.en(-0.40), enPie.en(0.42, -1));
    arbitro = juez(_esperaP, -0.02);
    pon(0.91, _esperaP.en(-0.30), enPie.en(0.36, -1));
    arbitro = juez(_esperaP.con(hD: 150, cD: 160), -0.02);
    pon(0.96, _brazoArriba(0).en(-0.28), enPie.en(0.36, -1));
    pon(1.0, _brazoArriba(0).en(-0.28), enPie.en(0.36, -1));
    // La cámara se acerca al que se ha hecho daño y luego se abre.
    planos.add(_Plano(_t(ini + d * 0.14), 1.2, 0.16 * lado, -0.42));
    planos.add(_Plano(_t(ini + d * 0.45), 1.3, 0.2 * lado, -0.36));
    planos.add(_Plano(_t(ini + d * 0.75), 1.12, 0, -0.46));
  }

  /// El remate ya se ha visto (o la llave está puesta): cae, el árbitro para y
  /// el ganador lo celebra.
  void _final(Suceso s, bool porSumision) {
    final int q = s.quien, o = 1 - q;
    final double ini = s.ms.toDouble(), d = s.dura.toDouble();
    final double x = rumbo * (q == 0 ? 1 : -1);
    final double dir = q == 0 ? 1 : -1;
    final bool enLaLona = sitio == _Sitio.suelo;
    // Si ya estaba encima parándolo, no se va para volver a entrar.
    final _Postura? juezAntes = arbitro ?? (claves.isEmpty ? null : claves.last.arbitro);
    arbitro = enLaLona && juezAntes != null && juezAntes.x.abs() <= 1.5
        ? juezAntes
        : _juezAtentoP.en(q == 0 ? 0.95 : -0.95, q == 0 ? -1 : 1);
    /// El árbitro en coordenadas del que gana: [px] hacia el que pierde.
    _Postura juez(_Postura p, double px, [double mira = -1]) => p.en(dir * (x + px), mira * dir);
    // Lo que tarda la caída; lo de después va con su calma.
    double cae(double f) => ini + 2500 * f;
    // Entre los dos, sin taparle: se ve bien cómo ha quedado el que pierde.
    final _Postura para = juez(_paraP, 0.17, s.gesto == Gesto.finNoSigue ? 1 : -1);
    final _Postura agita = juez(_para2P, 0.17, s.gesto == Gesto.finNoSigue ? 1 : -1);
    final _Postura rodillas = _juezInclinadoP;
    final _Postura rodillasAgita = _juezInclinadoP.con(tronco: 14, y: 0.46, hD: 92, cD: 92, hT: 80, cT: 60);
    final _Postura atiende = _juezInclinadoP.con(cabeza: 8, hD: 56, cD: 72, hT: 40, cT: 60);
    cartel(ini + (porSumision ? 0 : d * 0.22), porSumision ? '¡SE RINDE!' : '¡SE ACABÓ!');
    if (porSumision) {
      // La llave sigue puesta: se tira a su lado, le toca para que suelte.
      final _Par tenida = claves.isEmpty ? neutro() : (_mover(claves.last.a, -corre), _mover(claves.last.r, -corre));
      final _Capas capas = claves.isEmpty ? _Capas.normal : claves.last.capas;
      arbitro = juez(rodillas, 0.40);
      clave(ini, tenida, capas: capas);
      arbitro = juez(rodillas, 0.20);
      clave(ini + 400, tenida, capas: capas);
      arbitro = juez(rodillasAgita, 0.20);
      clave(ini + 750, tenida, capas: capas);
      sitio = _Sitio.pie;
      final _Postura queda = _sentadoP.con(tronco: -16, cabeza: 26).en(0.40 + x, -1);
      arbitro = juez(atiende, 0.66);
      clave(ini + 1300, _lados(q, _rodillaP.en(-0.26 + x), queda), capas: _Capas.normal);
      clave(ini + 1950, _lados(q, _esperaP.en(-0.46 + x), queda), capas: _Capas.normal);
    } else if (enLaLona) {
      // Entra, se mete entre los dos y para; el que gana se levanta y el otro
      // se queda donde está.
      clave(ini, neutro());
      arbitro = juez(rodillas, 0.34);
      clave(ini + 300, neutro());
      arbitro = juez(rodillasAgita, 0.26);
      clave(ini + 500, neutro());
      arbitro = juez(rodillas.con(hT: 60, cT: 110), 0.30);
      clave(ini + 700, neutro());
      sitio = _Sitio.pie;
      final bool tumbado = s.gesto != Gesto.finSeSienta && s.gesto != Gesto.finNoSigue && (s.ms ~/ 100 + s.asalto).isEven;
      final _Postura queda = tumbado ? _lonaP : _sentadoP.con(tronco: -20, cabeza: 34);
      arbitro = juez(rodillasAgita, 0.20);
      clave(ini + 1050, _lados(q, _rodillaP.en(-0.28 + x), queda.en(0.40 + x, -1)), capas: _Capas.normal);
      arbitro = juez(atiende, 0.66);
      clave(ini + 1500, _lados(q, _agacheP.con(y: 0.44, tronco: 22).en(-0.38 + x), queda.en(0.42 + x, -1)), capas: _Capas.normal);
      clave(ini + 1950, _lados(q, _esperaP.en(-0.48 + x), queda.en(0.44 + x, -1)), capas: _Capas.normal);
    } else {
      sitio = _Sitio.pie;
      // Le fallan las piernas y luego cae.
      // Cae de espaldas, de bruces o se queda sentado; contra la reja,
      // escurriéndose por ella. Noqueado de un golpe no se queda sentado
      // mirando: cae tendido, y contra la reja, desmadejado.
      final bool enLaReja = pared != 0 && pared == (q == 0 ? 1 : -1);
      final bool noqueado = (s.variante ?? 0) >= 5;
      _Postura quedaAsi = enLaReja
          ? (noqueado
              ? _sentadoP.con(tronco: -34, cabeza: 66, hD: -8, cD: 4, hT: -14, cT: -4)
              : _sentadoP.con(tronco: -20, cabeza: 34))
          // Del gancho se va de bruces; de lo demás, de espaldas.
          : switch (noqueado ? (s.variante == 6 ? 1 : 0) : (s.ms ~/ 100 + s.asalto) % 3) {
              0 => _lonaP,
              1 => _bocaAbajoP,
              _ => _sentadoP.con(tronco: -20, cabeza: 34),
            };
      // Lo que cuente la frase: de rodillas, o que intenta levantarse.
      if (s.gesto == Gesto.finGancho) quedaAsi = _arrodilladoP.con(tronco: 30, cabeza: 40);
      if (s.gesto == Gesto.finSeSienta || s.gesto == Gesto.finNoSigue) quedaAsi = _sentadoP.con(tronco: -20, cabeza: 34);
      // Con el golpe del K.O. (variante 5 a 8), la caída empieza al recibirlo.
      final int koCon = s.variante ?? 0;
      final double pum = koCon >= 5 ? ini + Accion.finDeLaPelea.ms * s.ritmo * 0.06 : ini;
      // De bruces o de rodillas cae hacia delante; si no, de espaldas. Antes
      // se iba de espaldas y luego se doblaba hacia delante: se veía raro.
      final bool alFrente = quedaAsi.tronco > 0 && quedaAsi.alto < 0.34;
      // Tumbado boca abajo ocupa hacia el otro: un paso más allá, para no caerle encima.
      final double cx = quedaAsi.tronco > 80 ? (noqueado ? 0.74 : 0.62) : 0.46;
      final _Postura yendose = (alFrente ? _rodillaP.con(tronco: 34, cabeza: 34, hD: 14, cD: 40, hT: 6, cT: 30) : _cayendoP).en((cx - 0.06) + x, -1);
      if (koCon >= 5) {
        final (_Postura tumba, _Parte con) = switch (koCon) {
          6 => (_ganchoP, _Parte.manoT),
          7 => (_uppercutP, _Parte.manoT),
          8 => (_patadaAltaP, _Parte.pieT),
          _ => (_directoP, _Parte.manoT),
        };
        clave(ini, neutro());
        clave(pum, _lados(q, tumba.en(-0.04 + x), _guardia(0.30 + x, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        golpe(pum, con, 1, q);
        clave(pum + 120, _lados(q, tumba.en(-0.02 + x), yendose), capas: _Capas.normal);
      } else {
        clave(cae(0.05), _lados(q, _guardia(-0.12 + x), yendose), curva: Curves.easeIn, capas: _Capas.normal);
      }
      final double suelo = koCon >= 5 ? pum + 350 : cae(0.16);
      lentos.add((_t(pum + 60), _t(suelo + 60)));
      // Si cae tendido, el árbitro no está donde va a caer la cabeza.
      arbitro = juez(_juezAtentoP.con(tronco: 24), noqueado && !enLaReja ? 1.02 : 0.80);
      clave(suelo, _lados(q, _guardia(-0.10 + x), quedaAsi.en(cx + x, -1)), curva: Curves.easeIn, capas: _Capas.normal);
      porrazo(suelo, 0.8, o);
      if (s.gesto == Gesto.finSeSienta) {
        // Se levanta a medias, las piernas no le aguantan y vuelve a sentarse.
        clave(cae(0.34), _lados(q, _guardia(-0.50 + x), _rodillaP.en(0.46 + x, -1)), capas: _Capas.normal);
        clave(cae(0.40), _lados(q, _guardia(-0.50 + x), _cojeaP.en(0.46 + x, -1)), capas: _Capas.normal);
        clave(cae(0.46), _lados(q, _guardia(-0.40 + x), quedaAsi.en(cx + x, -1)), curva: Curves.easeIn, capas: _Capas.normal);
        porrazo(cae(0.46), 0.4, o);
      } else if (s.gesto == Gesto.finNoSigue) {
        // Se pone de pie, pero el árbitro le mira y lo para.
        clave(cae(0.34), _lados(q, _guardia(-0.50 + x), _rodillaP.en(0.46 + x, -1)), capas: _Capas.normal);
        clave(cae(0.42), _lados(q, _guardia(-0.50 + x), _guardia(0.46 + x, -1).con(tronco: -6, hD: 20, cD: 80, hT: 10, cT: 60)),
            capas: _Capas.normal);
        quedaAsi = _tambaleoP;
      }
      // En el ring, con el otro en la lona, cuenta antes de pararlo. En MMA no
      // se cuenta nunca.
      double despues = 0;
      if (deRing) {
        for (int i = 0; i < 6; i++) {
          arbitro = juez(i.isEven ? _esperaP.con(tronco: 14, hD: 160, cD: 178) : _esperaP.con(tronco: 22, hD: 86, cD: 96), 0.70);
          clave(ini + 1400 + 260 * i, _lados(q, _esperaP.en(-0.72 + x), quedaAsi.en(cx + x, -1)), capas: _Capas.normal);
          if (i.isOdd) sonido(ini + 1400 + 260 * i, Sfx.whoosh);
        }
        despues = 1650;
      }
      // Se mete en medio y cruza los brazos, dos veces.
      arbitro = para;
      clave(ini + despues + 1300, _lados(q, _guardia(-0.24 + x), quedaAsi.en(cx + x, -1)), capas: _Capas.normal);
      arbitro = agita;
      clave(ini + despues + 1500, _lados(q, _guardia(-0.30 + x), quedaAsi.en(cx + x, -1)), capas: _Capas.normal);
      arbitro = para;
      clave(ini + despues + 1700, _lados(q, _esperaP.en(-0.42 + x), quedaAsi.en(cx + x, -1)), capas: _Capas.normal);
      // Y se queda con el caído.
      arbitro = juez(quedaAsi.alto > 0.4 ? _juezAtentoP.con(tronco: 24, hD: 64, cD: 84) : atiende, 0.72);
      clave(ini + despues + 2150, _lados(q, _esperaP.en(-0.52 + x), quedaAsi.en(cx + x, -1)), capas: _Capas.normal);
    }
    final _Par ultimo = (_mover(claves.last.a, -corre), _mover(claves.last.r, -corre));
    // Cada uno lo celebra a su manera, pero una cosa y sostenida: nada de ir
    // cambiando de postura como un muñeco.
    final double xg = q == 0 ? ultimo.$1.x : ultimo.$2.x;
    _Par salta(_Postura g) => q == 0 ? (g.en(xg), ultimo.$2) : (ultimo.$1, g.en(xg, -1));
    final _Postura rodilla = _rodillaP.con(tronco: -6, cabeza: -30, hD: 18, cD: 40, hT: 8, cT: 30);
    final _Postura musculo = _retaP.con(hD: 92, cD: 186, hT: 88, cT: 184, tronco: -4);
    final List<_Postura> fiesta = switch ((s.ms ~/ 7 + s.asalto) % 5) {
      // Los dos brazos arriba, uno al cielo, sacando músculo, o hincando una
      // rodilla mirando hacia arriba.
      0 => [_victoriaP, _victoriaP.con(cabeza: -28), _victoriaP.con(cabeza: -24)],
      1 => [_brazoArriba(0).con(cabeza: -24), _brazoArriba(0).con(cabeza: -34), _brazoArriba(0).con(cabeza: -28)],
      2 => [musculo, musculo.con(tronco: -8), musculo],
      3 => [_victoriaP, _victoriaP.con(cabeza: -26), _esperaP.con(cabeza: -30)],
      _ => [_esperaP.con(cabeza: -22), rodilla, rodilla.con(cabeza: -36)],
    };
    clave(ini + d * 0.66, salta(fiesta[0]), capas: _Capas.normal);
    // Desde al lado del caído, pide al médico con la mano.
    final bool enPie = (q == 0 ? ultimo.$2 : ultimo.$1).alto > 0.4;
    arbitro = juez(enPie ? _juezAtentoP.con(tronco: 18) : _senalaP, 0.72, 1);
    clave(ini + d * 0.82, salta(fiesta[1]), capas: _Capas.normal);
    arbitro = juez(enPie ? _juezAtentoP.con(tronco: 24, hD: 64, cD: 84) : atiende, 0.72);
    clave(ini + d, salta(fiesta[2]), capas: _Capas.normal);
    planos.add(_Plano(_t(ini + d * 0.6), 1.2, q == 0 ? 0.1 : -0.1, -0.45));
    sonido(ini + d * 0.3, Sfx.bellEnd);
    sonido(ini + d * 0.5, Sfx.crowd, vibra: true);
  }
}


/// La estrangulación con la solapa: montado, cruza las manos en el cuello del
/// kimono y se echa encima.
final _Llave _llaveSolapa = _Llave(
    (_montadoP.con(tronco: 30, hD: 70, cD: 50, hT: 80, cT: 40).en(0.36), _abajoP.con(hD: 120, cD: 160).en(0.30, -1)),
    (_montadoP.con(tronco: 58, cabeza: 34, hD: 60, cD: 20, hT: 70, cT: 10).en(0.36), _abajoP.con(hD: 135, cD: 175, cabeza: 34, mD: 140).en(0.30, -1)),
    _Capas.normal,
    _Junta.cuello,
    const [_Agarre(_Parte.manoD, _Blanco.garganta), _Agarre(_Parte.manoT, _Blanco.nuca, encima: false)]);

/// La llave de talón: los dos sentados, las piernas enredadas, y gira el pie.
final _Llave _llaveTalon = _Llave(
    (_sentadoP.con(tronco: -40, cabeza: 10, hD: 60, cD: 130, hT: 40, cT: 150, mD: 112, rD: 70).en(-0.18),
        _sentadoP.con(tronco: -24, mD: 96, rD: 92, mT: 70, rT: 20).en(0.34, -1)),
    (_sentadoP.con(tronco: -78, cabeza: 40, hD: 40, cD: 150, hT: 20, cT: 170, mD: 122, rD: 60).en(-0.18),
        _sentadoP.con(tronco: -66, cabeza: -24, hD: -60, cD: -40, mD: 100, rD: 100, mT: 82, rT: 36).en(0.34, -1)),
    _Capas.normal,
    _Junta.tobillo,
    const []);

/// La llave de pierna: sentado, con el pie del otro bajo el brazo.
final _Llave _llaveDePierna = _Llave(
    (_sentadoP.con(tronco: -30, hD: 70, cD: 130).en(-0.24), _lonaP.con(mD: 62, rD: 40).en(0.34, -1)),
    (_sentadoP.con(tronco: -54, cabeza: 30, hD: 60, cD: 140).en(-0.24), _lonaP.con(mD: 78, rD: 66, cabeza: -20).en(0.34, -1)),
    _Capas.normal,
    _Junta.tobillo,
    const []);
