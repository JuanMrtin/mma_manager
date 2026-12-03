// El resumen animado de la pelea: los momentos clave (lib/momentos.dart) uno
// tras otro, como la repetición de la tele. Dos luchadores con esqueleto
// (cabeza, tronco, brazos con guantes, piernas) sobre el octágono visto de
// lado, con su público, sus focos y su reja. Cada tipo de momento tiene su
// guion de posturas: la mano que tumba, la paliza, el derribo y el suelo, la
// sumisión que casi entra y el final (KO, sumisión o la mano levantada del
// árbitro). Encima, lo que lo hace tele: el destello y las chispas de cada
// golpe, el polvo de la lona, la estela de los golpes rápidos, la cámara que
// se acerca y tiembla, el rótulo del final y el confeti si ganas.
//
// Propuesta elegida por el jugador (diciembre de 2026): "un resumen animado de
// los momentos clave", y después: "que sea muy visual además de que se vean
// las frases". Con "reducir movimiento", cada momento se queda en su instante
// más fuerte, sin temblores ni sonidos, y se pasa tocando.
import 'dart:math';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../firma.dart';
import '../momentos.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../traduccion/traducir.dart';
import 'kit.dart';
import 'tx.dart';

class ResumenAnimado extends StatefulWidget {
  final List<MomentoClave> momentos;
  final String yo;
  final String rival;
  final bool empate;

  /// Con qué acabó la pelea (`FightEngine.armaDelFinal`): el final se cuenta
  /// con esa llave o ese golpe. Sin ella, la derecha o el mataleón.
  final ArmaDeFinal? arma;

  const ResumenAnimado(
      {super.key, required this.momentos, required this.yo, required this.rival, this.empate = false, this.arma});

  /// Lo que dura un momento de este tipo.
  static Duration duracionDe(TipoDeMomento tipo, {ArmaDeFinal? arma}) =>
      Duration(milliseconds: _guionDe(tipo, arma: arma).ms);

  /// El instante (0-1 del tiempo de verdad) que mejor cuenta el momento: el
  /// que se ve sin animar.
  static double instanteFuerte(TipoDeMomento tipo, {ArmaDeFinal? arma}) {
    final _Guion g = _guionDe(tipo, arma: arma);
    return g.realDe(g.foto);
  }

  @override
  State<ResumenAnimado> createState() => _ResumenAnimadoState();
}

// ═══════════════════════════════════════════════════════════════════════════
// El cuerpo
// ═══════════════════════════════════════════════════════════════════════════
//
// Todo se mide en alturas de luchador: de pie mide 1. El suelo es y = 0 y
// hacia arriba es negativo, como en la pantalla.

const double _rad = pi / 180;
const double _lMuslo = 0.25, _lEspinilla = 0.25, _lTronco = 0.30, _lCuello = 0.035, _rCabeza = 0.074;
const double _lBrazo = 0.16, _lAntebrazo = 0.15, _lPie = 0.065, _rGuante = 0.047;

/// Una postura: dónde está la cadera y el ángulo de cada hueso, mirando a la
/// derecha. El tronco y la cabeza se miden desde arriba; brazos y piernas,
/// desde abajo; en los dos casos, positivo es hacia delante. D es el brazo y la
/// pierna de delante (los que ve la cámara) y T los de detrás.
class _Postura {
  final double x;

  /// La altura de la cadera; si no se da, la de las piernas: de pie.
  final double? y;

  /// 1 mira a la derecha, -1 a la izquierda (entre medias, se está girando).
  final double mira;
  final double tronco, cabeza, hD, cD, hT, cT, mD, rD, mT, rT;

  const _Postura({
    this.x = 0,
    this.y,
    this.mira = 1,
    required this.tronco,
    this.cabeza = 0,
    required this.hD,
    required this.cD,
    required this.hT,
    required this.cT,
    required this.mD,
    required this.rD,
    required this.mT,
    required this.rT,
  });

  double get alto => y ?? max(_pierna(mD, rD), _pierna(mT, rT));
  static double _pierna(double m, double r) => _lMuslo * cos(m * _rad) + _lEspinilla * cos(r * _rad);

  _Postura en(double x, [double mira = 1]) => _Postura(
      x: x, y: y, mira: mira, tronco: tronco, cabeza: cabeza,
      hD: hD, cD: cD, hT: hT, cT: cT, mD: mD, rD: rD, mT: mT, rT: rT);

  _Postura con({
    double? y,
    double? tronco,
    double? cabeza,
    double? hD,
    double? cD,
    double? hT,
    double? cT,
    double? mD,
    double? rD,
    double? mT,
    double? rT,
  }) =>
      _Postura(
          x: x, y: y ?? this.y, mira: mira,
          tronco: tronco ?? this.tronco, cabeza: cabeza ?? this.cabeza,
          hD: hD ?? this.hD, cD: cD ?? this.cD, hT: hT ?? this.hT, cT: cT ?? this.cT,
          mD: mD ?? this.mD, rD: rD ?? this.rD, mT: mT ?? this.mT, rT: rT ?? this.rT);

  /// La escena al revés: cuando el que actúa es el rival, actúa desde la derecha.
  _Postura espejo() => _Postura(
      x: -x, y: y, mira: -mira, tronco: tronco, cabeza: cabeza,
      hD: hD, cD: cD, hT: hT, cT: cT, mD: mD, rD: rD, mT: mT, rT: rT);

  static _Postura lerp(_Postura a, _Postura b, double f) {
    double l(double p, double q) => p + (q - p) * f;
    return _Postura(
      x: l(a.x, b.x), y: l(a.alto, b.alto), mira: l(a.mira, b.mira),
      tronco: l(a.tronco, b.tronco), cabeza: l(a.cabeza, b.cabeza),
      hD: l(a.hD, b.hD), cD: l(a.cD, b.cD), hT: l(a.hT, b.hT), cT: l(a.cT, b.cT),
      mD: l(a.mD, b.mD), rD: l(a.rD, b.rD), mT: l(a.mT, b.mT), rT: l(a.rT, b.rT),
    );
  }
}

/// Las articulaciones de una postura, ya en el sitio.
class _Huesos {
  final Offset cadera, cuello, hombro, cabeza, codoD, punoD, codoT, punoT;
  final Offset rodillaD, pieD, puntaD, rodillaT, pieT, puntaT;

  /// Hacia dónde queda "arriba" de la cabeza, y hacia dónde mira.
  final Offset arribaCabeza;
  final double mira;

  const _Huesos(this.cadera, this.cuello, this.hombro, this.cabeza, this.codoD, this.punoD, this.codoT, this.punoT,
      this.rodillaD, this.pieD, this.puntaD, this.rodillaT, this.pieT, this.puntaT, this.arribaCabeza, this.mira);

  factory _Huesos.de(_Postura p, {double bote = 0}) {
    Offset abajo(double a) => Offset(sin(a * _rad) * p.mira, cos(a * _rad));
    Offset arriba(double a) => Offset(sin(a * _rad) * p.mira, -cos(a * _rad));
    final Offset cadera = Offset(p.x, -p.alto - bote);
    final Offset eje = arriba(p.tronco);
    final Offset cuello = cadera + eje * _lTronco;
    final Offset hombro = cadera + eje * (_lTronco * 0.88);
    final Offset arribaCab = arriba(p.tronco + p.cabeza);
    final Offset cabeza = cuello + arribaCab * (_lCuello + _rCabeza);
    final Offset codoD = hombro + abajo(p.hD) * _lBrazo, codoT = hombro + abajo(p.hT) * _lBrazo;
    final Offset rodD = cadera + abajo(p.mD) * _lMuslo, rodT = cadera + abajo(p.mT) * _lMuslo;
    final Offset pieD = rodD + abajo(p.rD) * _lEspinilla, pieT = rodT + abajo(p.rT) * _lEspinilla;
    return _Huesos(
      cadera, cuello, hombro, cabeza,
      codoD, codoD + abajo(p.cD) * _lAntebrazo,
      codoT, codoT + abajo(p.cT) * _lAntebrazo,
      rodD, pieD, pieD + abajo(p.rD + 90) * _lPie,
      rodT, pieT, pieT + abajo(p.rT + 90) * _lPie,
      arribaCab, p.mira,
    );
  }

  Offset parte(_Parte q) => switch (q) {
        _Parte.manoD => punoD,
        _Parte.manoT => punoT,
        _Parte.pieT => pieT,
        _Parte.rodillaT => rodillaT,
        _Parte.codoT => codoT,
        _Parte.cabeza => cabeza,
        _Parte.cadera => cadera,
      };

  /// Las puntas que dejan estela: los dos puños y los dos pies.
  Offset extremo(int i) => switch (i) {
        0 => punoD,
        1 => punoT,
        2 => pieD,
        _ => pieT,
      };

  /// Lo que más se mueve entre dos instantes: puños, pies y cabeza.
  double distancia(_Huesos o) => [
        (punoD - o.punoD).distance,
        (punoT - o.punoT).distance,
        (pieD - o.pieD).distance,
        (pieT - o.pieT).distance,
        (cabeza - o.cabeza).distance,
      ].reduce(max);

  double get izquierda => [cadera.dx, cabeza.dx, punoD.dx, punoT.dx, pieD.dx, pieT.dx].reduce(min);
  double get derecha => [cadera.dx, cabeza.dx, punoD.dx, punoT.dx, pieD.dx, pieT.dx].reduce(max);
}

// ── Las posturas ──
// Todas mirando a la derecha; `en(x, mira)` las coloca.

_Postura _guardia(double x, [double m = 1, double rebote = 0]) => _Postura(
    x: x, mira: m, tronco: 10, cabeza: -8, hD: 40, cD: 160, hT: 20, cT: 165,
    mD: 22 + 14 * rebote, rD: 5 - 18 * rebote, mT: -22 + 8 * rebote, rT: -8 - 22 * rebote);

const _Postura _cargaP = _Postura(tronco: 2, cabeza: -6, hD: 50, cD: 160, hT: 0, cT: 140, mD: 30, rD: -6, mT: -18, rT: -26);
const _Postura _jabP = _Postura(tronco: 18, cabeza: -10, hD: 98, cD: 100, hT: 25, cT: 165, mD: 30, rD: 0, mT: -25, rT: -10);
const _Postura _directoP = _Postura(tronco: 28, cabeza: -15, hD: 35, cD: 160, hT: 98, cT: 100, mD: 30, rD: 0, mT: -34, rT: -4);
const _Postura _ganchoP = _Postura(tronco: 6, cabeza: -10, hD: 40, cD: 160, hT: 72, cT: 162, mD: 26, rD: 0, mT: -26, rT: -6);
const _Postura _patadaP = _Postura(tronco: -26, cabeza: 12, hD: 70, cD: 140, hT: -50, cT: -30, mD: -4, rD: -2, mT: 95, rT: 95);
const _Postura _tocadoP = _Postura(tronco: -22, cabeza: -35, hD: 30, cD: 80, hT: -15, cT: 40, mD: 30, rD: 12, mT: -30, rT: -14);
const _Postura _tambaleoP = _Postura(tronco: -6, cabeza: 28, hD: 12, cD: 30, hT: 4, cT: 20, mD: 14, rD: 28, mT: -2, rT: 22);
const _Postura _cayendoP =
    _Postura(y: 0.32, tronco: -58, cabeza: -25, hD: 120, cD: 150, hT: 100, cT: 165, mD: 65, rD: 30, mT: 45, rT: 10);
const _Postura _lonaP =
    _Postura(y: 0.075, tronco: -91, cabeza: -6, hD: -100, cD: -112, hT: -78, cT: -60, mD: 122, rD: 52, mT: 92, rT: 90);
const _Postura _sentadoP =
    _Postura(y: 0.09, tronco: 18, cabeza: 28, hD: -28, cD: -12, hT: -40, cT: -22, mD: 100, rD: 80, mT: 88, rT: 72);
const _Postura _rodillaP = _Postura(tronco: 15, cabeza: 0, hD: 40, cD: 120, hT: 10, cT: 40, mD: 88, rD: 2, mT: 5, rT: -88);
const _Postura _shootP = _Postura(tronco: 72, cabeza: 55, hD: 70, cD: 40, hT: 60, cT: 30, mD: 75, rD: -5, mT: -45, rT: -70);
const _Postura _levantarP = _Postura(tronco: 12, cabeza: 15, hD: 100, cD: 155, hT: 95, cT: 145, mD: 20, rD: 0, mT: -25, rT: -10);
const _Postura _alzadoP =
    _Postura(y: 0.85, tronco: -70, cabeza: -30, hD: 150, cD: 170, hT: 120, cT: 140, mD: 60, rD: 20, mT: 80, rT: 50);
const _Postura _alzadoAltoP =
    _Postura(y: 0.98, tronco: -112, cabeza: -20, hD: 170, cD: 190, hT: 140, cT: 160, mD: 100, rD: 60, mT: 120, rT: 80);
const _Postura _estampaP = _Postura(tronco: 55, cabeza: 35, hD: 60, cD: 60, hT: 50, cT: 50, mD: 50, rD: -10, mT: -30, rT: -50);
const _Postura _montadoP =
    _Postura(y: 0.22, tronco: 22, cabeza: 18, hD: 60, cD: 120, hT: 160, cT: 100, mD: 30, rD: -88, mT: 24, rT: -88);
const _Postura _golpeAbajoP =
    _Postura(y: 0.22, tronco: 50, cabeza: 30, hD: 70, cD: 120, hT: 15, cT: 15, mD: 30, rD: -88, mT: 24, rT: -88);
const _Postura _abajoP =
    _Postura(y: 0.075, tronco: -91, cabeza: 18, hD: 150, cD: 120, hT: 140, cT: 110, mD: 130, rD: 60, mT: 112, rT: 40);
const _Postura _abajo2P =
    _Postura(y: 0.075, tronco: -91, cabeza: 2, hD: 170, cD: 165, hT: 160, cT: 150, mD: 135, rD: 70, mT: 108, rT: 36);
const _Postura _atrapadoP =
    _Postura(y: 0.1, tronco: 2, cabeza: -18, hD: 120, cD: -120, hT: 125, cT: -130, mD: 95, rD: 80, mT: 90, rT: 75);
const _Postura _atrapado2P =
    _Postura(y: 0.1, tronco: -10, cabeza: -30, hD: 135, cD: -140, hT: 140, cT: -150, mD: 102, rD: 96, mT: 84, rT: 64);
const _Postura _estrangulaP =
    _Postura(y: 0.1, tronco: 10, cabeza: 20, hD: 97, cD: -102, hT: 150, cT: -114, mD: 100, rD: 60, mT: 95, rT: 55);
const _Postura _victoriaP = _Postura(tronco: -5, cabeza: -15, hD: 172, cD: 178, hT: 168, cT: 182, mD: 10, rD: 0, mT: -10, rT: 0);
const _Postura _victoria2P = _Postura(tronco: 0, cabeza: -8, hD: 160, cD: 150, hT: 35, cT: 140, mD: 24, rD: -10, mT: -20, rT: -18);
const _Postura _abatidoP = _Postura(tronco: 22, cabeza: 38, hD: 6, cD: 2, hT: -6, cT: 0, mD: 6, rD: 0, mT: -6, rT: 0);
const _Postura _esperaP = _Postura(tronco: 3, cabeza: 0, hD: 12, cD: 18, hT: -6, cT: 8, mD: 8, rD: 0, mT: -8, rT: 0);

// Los golpes que acaban peleas (con `armaDelFinal`).
const _Postura _uppercutP =
    _Postura(y: 0.45, tronco: 14, cabeza: -10, hD: 40, cD: 160, hT: 160, cT: 74, mD: 2, rD: 37, mT: -34, rT: -14);
const _Postura _codoP = _Postura(tronco: 25, cabeza: -12, hD: 40, cD: 160, hT: 105, cT: 280, mD: 22, rD: 5, mT: -22, rT: -8);
const _Postura _patadaAltaP =
    _Postura(y: 0.5, tronco: -35, cabeza: 15, hD: 60, cD: 120, hT: -40, cT: -20, mD: -5, rD: 0, mT: 135, rT: 128);
const _Postura _clinchP =
    _Postura(y: 0.46, tronco: 18, cabeza: 10, hD: 15, cD: 123, hT: 22, cT: 112, mD: -7, rD: 32, mT: -32, rT: -6);
const _Postura _rodillazoP =
    _Postura(y: 0.46, tronco: 8, cabeza: 10, hD: 15, cD: 123, hT: 22, cT: 112, mD: 10, rD: 0, mT: 100, rT: -5);
const _Postura _higadoP =
    _Postura(y: 0.4, tronco: 30, cabeza: -15, hD: 40, cD: 160, hT: 112, cT: 32, mD: 5, rD: 53, mT: -53, rT: 0);
const _Postura _patadaBajaP =
    _Postura(y: 0.47, tronco: -12, cabeza: 0, hD: 71, cD: 146, hT: -77, cT: 61, mD: 21, rD: 21, mT: 50, rT: 88);
// Lo que le pasa al que recibe.
const _Postura _dobladoP = _Postura(tronco: 70, cabeza: 20, hD: 30, cD: 100, hT: 20, cT: 90, mD: 25, rD: -5, mT: -15, rT: -20);
const _Postura _dolorP =
    _Postura(y: 0.44, tronco: 40, cabeza: 15, hD: 20, cD: 130, hT: 10, cT: 120, mD: 30, rD: 0, mT: -10, rT: -25);
const _Postura _arrodilladoP =
    _Postura(y: 0.26, tronco: 60, cabeza: 30, hD: 10, cD: 120, hT: 0, cT: 110, mD: 5, rD: -92, mT: -2, rT: -92);
const _Postura _pataTocadaP = _Postura(tronco: 8, cabeza: 22, hD: 60, cD: 100, hT: 30, cT: 120, mD: 40, rD: 75, mT: -15, rT: -8);
const _Postura _bocaAbajoP =
    _Postura(y: 0.09, tronco: 93, cabeza: 5, hD: 90, cD: 90, hT: 80, cT: 85, mD: -83, rD: -83, mT: -80, rT: -80);
const _Postura _tortugaP =
    _Postura(y: 0.24, tronco: 82, cabeza: 25, hD: 5, cD: 70, hT: -5, cT: 60, mD: 2, rD: -92, mT: -4, rT: -92);
// El árbitro que para la pelea: los brazos cruzándose por delante.
const _Postura _paraP = _Postura(tronco: 6, cabeza: 0, hD: 92, cD: 92, hT: 80, cT: 60, mD: 8, rD: 0, mT: -8, rT: 0);
const _Postura _para2P = _Postura(tronco: 6, cabeza: 0, hD: 72, cD: 40, hT: 98, cT: 112, mD: 8, rD: 0, mT: -8, rT: 0);

// Las llaves. El que la hace (a) y el que la sufre (r), sacadas con un
// visor de posturas por objetivos (dónde va cada mano y cada pie).
const _Postura _armbarP =
    _Postura(y: 0.12, tronco: -50, cabeza: 25, hD: 177, cD: 75, hT: 182, cT: 67, mD: 145, rD: 31, mT: 195, rT: -22);
const _Postura _brazoTendidoP =
    _Postura(y: 0.075, tronco: -91, cabeza: -10, hD: -167, cD: -167, hT: 123, cT: 32, mD: 122, rD: 34, mT: 113, rT: 46);
const _Postura _trianguloP =
    _Postura(y: 0.075, tronco: -88, cabeza: 45, hD: 64, cD: 212, hT: 91, cT: 246, mD: 175, rD: 84, mT: 199, rT: 114);
const _Postura _trianguladoP =
    _Postura(y: 0.26, tronco: 85, cabeza: 40, hD: 33, cD: -4, hT: 79, cT: 28, mD: 5, rD: -92, mT: -2, rT: -92);
const _Postura _guillotinaP =
    _Postura(y: 0.47, tronco: -20, cabeza: 15, hD: -21, cD: 63, hT: -37, cT: 62, mD: 21, rD: 21, mT: -26, rT: -12);
const _Postura _guillotinadoP =
    _Postura(y: 0.5, tronco: 72, cabeza: 25, hD: 147, cD: 33, hT: 111, cT: 0, mD: -11, rD: -11, mT: -29, rT: -29);
const _Postura _kimuraP =
    _Postura(y: 0.27, tronco: 35, cabeza: 20, hD: 85, cD: -48, hT: 72, cT: -55, mD: 2, rD: -90, mT: -7, rT: -90);
const _Postura _kimuradoP =
    _Postura(y: 0.09, tronco: 93, cabeza: -10, hD: -154, cD: -160, hT: 108, cT: 34, mD: -83, rD: -83, mT: -80, rT: -80);

_Postura _tocado(double x, [double m = 1, double fuerza = 1]) =>
    _Postura.lerp(_guardia(x, m), _tocadoP.en(x, m), fuerza);
_Postura _aprieta(double x) => _estrangulaP.con(tronco: -6, cabeza: 28).en(x);
_Postura _tap(double x, double f) => _atrapadoP.con(hD: 60 + 25 * f, cD: 20 + 50 * f, cabeza: -25).en(x);
_Postura _andar(double x, double fase) => _Postura(
    x: x, mira: -1, tronco: 4, hD: -20 * fase, cD: 10 - 10 * fase, hT: 20 * fase, cT: 15 + 10 * fase,
    mD: 22 * fase, rD: -8, mT: -22 * fase, rT: -8);
_Postura _brazoArriba(double x, [double m = 1]) => _esperaP.con(tronco: -4, cabeza: -10, hD: 150, cD: 170).en(x, m);

// ═══════════════════════════════════════════════════════════════════════════
// Los guiones
// ═══════════════════════════════════════════════════════════════════════════

/// En qué orden se pintan los dos cuando se enredan.
enum _Capas {
  /// Primero el que recibe y encima el que actúa.
  normal,

  /// El que recibe delante (le tienen cogido por la espalda o por el cuello);
  /// el brazo de delante del que actúa sigue por encima.
  receptorDelante,

  /// El que actúa encima, pero el brazo de delante del que recibe por encima
  /// de todo (la llave de brazo: el brazo estirado entre las piernas).
  brazoDelReceptor,

  /// El que actúa encima, y la cabeza del que recibe asomando por encima (el
  /// triángulo: la cabeza atrapada entre las piernas).
  cabezaDelReceptor,
}

/// Un instante del guion: cómo están el que actúa (a), el que recibe (r) y el
/// árbitro, si sale. [curva], cómo se llega desde la clave anterior.
class _Clave {
  final double t;
  final _Postura a, r;
  final _Postura? arbitro;
  final Curve curva;
  final _Capas capas;
  const _Clave(this.t, this.a, this.r, {this.arbitro, this.curva = Curves.easeInOut, this.capas = _Capas.normal});
}

enum _Parte { manoD, manoT, pieT, rodillaT, codoT, cabeza, cadera }

/// Lo que sufre en una llave: el cuello, el codo o el hombro del que recibe.
enum _Junta { cuello, codo, hombro }

/// Un impacto: dónde (la parte del que pega, o la cadera del que cae a la
/// lona), con qué fuerza (0-1) y si levanta polvo.
class _Golpe {
  final double t;
  final _Parte parte;
  final double fuerza;
  final bool delActor;
  final bool suelo;
  const _Golpe(this.t, this.parte, this.fuerza, {this.delActor = true, this.suelo = false});
}

/// La cámara: el acercamiento y a qué mira, en alturas de luchador.
class _Plano {
  final double t, zoom, x, y;
  const _Plano(this.t, this.zoom, this.x, this.y);
}

class _Sonido {
  final double t;
  final Sfx sfx;
  final bool vibra;
  const _Sonido(this.t, this.sfx, {this.vibra = false});
}

class _Guion {
  final int ms;
  final List<_Clave> claves;
  final List<_Golpe> golpes;
  final List<_Plano> planos;
  final List<_Sonido> sonidos;

  /// El instante que se enseña sin animación.
  final double foto;

  /// El rótulo: cuándo sale, qué dice y si es el grande del final.
  final double tRotulo;
  final String rotulo;
  final bool grande;

  /// Debajo del rótulo, con qué: la llave o el golpe (`ArmaDeFinal.nombre`).
  final String? llave;

  /// En una llave, lo que sufre y cuánto aprieta (0-1) en cada instante.
  final _Junta? junta;
  final List<(double, double)> apuro;

  const _Guion({
    required this.ms,
    required this.claves,
    this.golpes = const [],
    this.planos = const [],
    this.sonidos = const [],
    required this.foto,
    required this.tRotulo,
    required this.rotulo,
    this.grande = false,
    this.llave,
    this.junta,
    this.apuro = const [],
  });

  /// El parón de cada golpe fuerte, en segundos: el golpe se queda clavado un
  /// instante, como en los juegos de lucha. La duración total no cambia: el
  /// resto corre un poco más.
  static const double _paron = 0.085;

  List<double> get _paradas => [
        for (final g in golpes)
          if (g.fuerza >= 0.8 && !g.suelo) g.t,
      ]..sort();

  /// Del tiempo de verdad (0-1) al del guion.
  double tDe(double real) {
    final List<double> p = _paradas;
    final double fp = _paron * 1000 / ms, k = 1 / (1 - fp * p.length);
    double r = 0, t = 0;
    for (final double tg in p) {
      final double hasta = (tg - t) / k;
      if (real < r + hasta) return t + (real - r) * k;
      r += hasta;
      t = tg;
      if (real < r + fp) return tg;
      r += fp;
    }
    return min(1, t + (real - r) * k);
  }

  /// Del tiempo del guion al de verdad.
  double realDe(double t) {
    final List<double> p = _paradas;
    final double fp = _paron * 1000 / ms, k = 1 / (1 - fp * p.length);
    double r = 0, tt = 0;
    for (final double tg in p) {
      if (t <= tg) return r + (t - tt) / k;
      r += (tg - tt) / k + fp;
      tt = tg;
    }
    return min(1, r + (t - tt) / k);
  }

  /// Cómo están los tres en el instante [t].
  (_Postura, _Postura, _Postura?) en(double t) {
    final List<_Clave> k = claves;
    if (t <= k.first.t) return (k.first.a, k.first.r, k.first.arbitro);
    for (int i = 0; i < k.length - 1; i++) {
      final _Clave p = k[i], q = k[i + 1];
      if (t <= q.t) {
        final double f = q.curva.transform(((t - p.t) / (q.t - p.t)).clamp(0.0, 1.0));
        final _Postura? pa = p.arbitro, qa = q.arbitro;
        return (
          _Postura.lerp(p.a, q.a, f),
          _Postura.lerp(p.r, q.r, f),
          pa != null && qa != null ? _Postura.lerp(pa, qa, f) : (qa ?? pa),
        );
      }
    }
    return (k.last.a, k.last.r, k.last.arbitro);
  }

  /// El orden de las capas en [t]: lo dice la clave más cercana.
  _Capas capasEn(double t) {
    _Clave mejor = claves.first;
    for (final k in claves) {
      if ((k.t - t).abs() < (mejor.t - t).abs()) mejor = k;
    }
    return mejor.capas;
  }

  /// Cuánto aprieta la llave en [t].
  double apuroEn(double t) {
    if (apuro.isEmpty || t <= apuro.first.$1 || t >= apuro.last.$1) return 0;
    for (int i = 0; i < apuro.length - 1; i++) {
      final (double t0, double v0) = apuro[i];
      final (double t1, double v1) = apuro[i + 1];
      if (t <= t1) return v0 + (v1 - v0) * Curves.easeInOut.transform((t - t0) / (t1 - t0));
    }
    return 0;
  }

  (double, Offset) camara(double t) {
    if (planos.isEmpty) return (1, const Offset(0, -0.45));
    if (t <= planos.first.t) return (planos.first.zoom, Offset(planos.first.x, planos.first.y));
    for (int i = 0; i < planos.length - 1; i++) {
      final _Plano p = planos[i], q = planos[i + 1];
      if (t <= q.t) {
        final double f = Curves.easeInOut.transform((t - p.t) / (q.t - p.t));
        return (p.zoom + (q.zoom - p.zoom) * f, Offset.lerp(Offset(p.x, p.y), Offset(q.x, q.y), f)!);
      }
    }
    return (planos.last.zoom, Offset(planos.last.x, planos.last.y));
  }
}

String _rotuloDelKo(String texto) {
  final String s = texto.toUpperCase();
  return s.startsWith('TKO') || s.contains('CORTES') || s.contains('TOALLA') ? 'TKO' : 'KO';
}

/// Las llaves que caben en un intento que no acaba: una distinta según el
/// momento, para que dos intentos no se vean iguales.
const List<ArmaDeFinal> _llaves = [
  ArmaDeFinal.mataleon,
  ArmaDeFinal.triangulo,
  ArmaDeFinal.armbar,
  ArmaDeFinal.guillotina,
  ArmaDeFinal.kimura,
];

/// Las manos que tumban sin acabar: el gancho, la patada y el uppercut.
const List<ArmaDeFinal> _derribadoras = [ArmaDeFinal.gancho, ArmaDeFinal.patadaAlta, ArmaDeFinal.uppercut];

/// El árbitro, fuera de plano a la derecha, hasta que le toca.
final _Postura _arbitroFuera = _esperaP.en(1.8, -1);

_Guion _guionDe(TipoDeMomento tipo, {bool empate = false, String texto = '', ArmaDeFinal? arma}) {
  final _Postura g0 = _guardia(-0.32), r0 = _guardia(0.32, -1);
  switch (tipo) {
    case TipoDeMomento.caida:
      return _guionDeCaida(arma != null && _derribadoras.contains(arma) ? arma : ArmaDeFinal.gancho);
    case TipoDeMomento.ko:
      return _guionDelKo(arma != null && !arma.esSumision ? arma : null, texto);
    case TipoDeMomento.paliza:
      // Combinaciones que le llevan para atrás, asalto entero en tres segundos.
      return _Guion(
        ms: 3400,
        foto: 0.74,
        tRotulo: 0.76,
        rotulo: 'LLUVIA DE GOLPES',
        claves: [
          _Clave(0, g0, r0),
          _Clave(0.07, _guardia(-0.24, 1, 1), _guardia(0.30, -1)),
          _Clave(0.12, _jabP.en(-0.12), _guardia(0.32, -1)),
          _Clave(0.17, _directoP.en(-0.10), _tocado(0.36, -1, 0.4)),
          _Clave(0.23, _guardia(-0.08), _tocado(0.40, -1, 0.5)),
          _Clave(0.31, _patadaP.en(-0.02), _guardia(0.42, -1)),
          _Clave(0.37, _guardia(0.02), _tocado(0.47, -1, 0.6)),
          _Clave(0.44, _jabP.en(0.06), _tocado(0.50, -1, 0.3)),
          _Clave(0.49, _directoP.en(0.09), _tocado(0.54, -1, 0.7)),
          _Clave(0.55, _ganchoP.en(0.26), _tocado(0.57, -1, 0.8)),
          _Clave(0.61, _guardia(0.24), _tocado(0.60, -1, 0.5)),
          _Clave(0.68, _jabP.en(0.20), _guardia(0.62, -1)),
          _Clave(0.74, _directoP.en(0.22), _tocado(0.66, -1), curva: Curves.easeIn),
          _Clave(0.82, _guardia(0.22, 1, 1), _tambaleoP.en(0.68, -1)),
          _Clave(0.90, _guardia(0.20), _guardia(0.68, -1, 0.5)),
          _Clave(1, _guardia(0.18), _guardia(0.68, -1)),
        ],
        golpes: const [
          _Golpe(0.12, _Parte.manoD, 0.35),
          _Golpe(0.17, _Parte.manoT, 0.5),
          _Golpe(0.31, _Parte.pieT, 0.6),
          _Golpe(0.44, _Parte.manoD, 0.4),
          _Golpe(0.49, _Parte.manoT, 0.6),
          _Golpe(0.55, _Parte.manoT, 0.7),
          _Golpe(0.68, _Parte.manoD, 0.4),
          _Golpe(0.74, _Parte.manoT, 0.9),
        ],
        planos: const [
          _Plano(0, 1, 0, -0.45),
          _Plano(0.45, 1.1, 0.25, -0.5),
          _Plano(0.76, 1.2, 0.44, -0.52),
          _Plano(1, 1.06, 0.42, -0.45),
        ],
      );
    case TipoDeMomento.derribos:
      // Baja el nivel, entra a las piernas, le levanta, le estampa y castiga
      // desde arriba.
      return _Guion(
        ms: 3600,
        foto: 0.60,
        tRotulo: 0.55,
        rotulo: 'DERRIBO',
        claves: [
          _Clave(0, g0, r0),
          ..._derribo(),
          _Clave(0.67, _montadoP.en(0.36), _abajoP.en(0.30, -1)),
          _Clave(0.71, _golpeAbajoP.en(0.36), _abajo2P.en(0.30, -1), curva: Curves.easeIn),
          _Clave(0.77, _montadoP.en(0.36), _abajoP.en(0.30, -1)),
          _Clave(0.81, _golpeAbajoP.en(0.36), _abajo2P.en(0.30, -1), curva: Curves.easeIn),
          _Clave(0.87, _montadoP.en(0.36), _abajoP.en(0.30, -1)),
          _Clave(0.91, _golpeAbajoP.en(0.36), _abajo2P.en(0.30, -1), curva: Curves.easeIn),
          _Clave(1, _montadoP.en(0.36), _abajoP.en(0.30, -1)),
        ],
        golpes: const [
          _Golpe(0.31, _Parte.cabeza, 0.45),
          _Golpe(0.53, _Parte.cadera, 1, delActor: false, suelo: true),
          _Golpe(0.71, _Parte.manoT, 0.6),
          _Golpe(0.81, _Parte.manoT, 0.6),
          _Golpe(0.91, _Parte.manoT, 0.7),
        ],
        planos: const [
          _Plano(0, 1, 0, -0.45),
          _Plano(0.24, 1.05, 0, -0.4),
          _Plano(0.45, 1.12, 0.1, -0.58),
          _Plano(0.55, 1.22, 0.3, -0.25),
          _Plano(0.75, 1.28, 0.44, -0.2),
          _Plano(1, 1.24, 0.44, -0.2),
        ],
        sonidos: const [_Sonido(0.21, Sfx.whoosh), _Sonido(0.55, Sfx.crowd)],
      );
    case TipoDeMomento.sumision:
    case TipoDeMomento.sumisionFinal:
      final bool fin = tipo == TipoDeMomento.sumisionFinal;
      return _guionDeLlave(arma != null && arma.esSumision ? arma : ArmaDeFinal.mataleon, fin);
    case TipoDeMomento.decision:
      // Un último intercambio, la campana, y el árbitro entra a levantar un
      // brazo (o los dos, si es empate).
      final _Postura fuera = _arbitroFuera;
      return _Guion(
        ms: 4200,
        foto: 0.88,
        tRotulo: 0.80,
        rotulo: empate ? 'EMPATE' : 'DECISIÓN',
        grande: true,
        claves: [
          _Clave(0, g0, r0, arbitro: fuera),
          _Clave(0.08, _jabP.en(-0.16), _guardia(0.30, -1), arbitro: fuera),
          _Clave(0.13, _guardia(-0.20), _tocado(0.32, -1, 0.3), arbitro: fuera),
          _Clave(0.20, _guardia(-0.20), _directoP.en(0.24, -1), arbitro: fuera),
          _Clave(0.25, _tocado(-0.24, 1, 0.4), _guardia(0.28, -1), arbitro: fuera),
          _Clave(0.33, _patadaP.en(-0.16), _guardia(0.28, -1), arbitro: fuera),
          _Clave(0.40, _guardia(-0.20), _tocado(0.32, -1, 0.4), arbitro: fuera),
          _Clave(0.48, _esperaP.en(-0.40), _esperaP.en(0.44, -1), arbitro: fuera),
          _Clave(0.52, _esperaP.en(-0.32), _esperaP.en(0.36, -1), arbitro: _andar(1.2, 1)),
          _Clave(0.56, _esperaP.en(-0.26), _esperaP.en(empate ? 0.28 : 0.30, -1), arbitro: _andar(0.8, -1)),
          _Clave(0.60, _esperaP.en(-0.22), _esperaP.en(empate ? 0.22 : 0.27, -1), arbitro: _andar(0.4, 1)),
          _Clave(0.66, _esperaP.en(-0.22), _esperaP.en(empate ? 0.22 : 0.26, -1), arbitro: _esperaP.en(0, -1)),
          _Clave(0.72, _esperaP.con(hD: 55, cD: 60).en(-0.22), _esperaP.en(empate ? 0.22 : 0.26, -1),
              arbitro: _esperaP.con(hD: 55, cD: 70, hT: empate ? -55 : -6, cT: empate ? -70 : 8).en(0, -1)),
          _Clave(0.80, _brazoArriba(-0.22), empate ? _brazoArriba(0.22, -1) : _esperaP.en(0.26, -1),
              arbitro: _esperaP.con(hD: 150, cD: 170, hT: empate ? -150 : -6, cT: empate ? -170 : 8).en(0, -1),
              curva: Curves.easeOutBack),
          _Clave(0.88, _brazoArriba(-0.22).con(tronco: -8, cabeza: -18), empate ? _brazoArriba(0.22, -1) : _abatidoP.en(0.28, -1),
              arbitro: _esperaP.con(hD: 150, cD: 170, hT: empate ? -150 : -6, cT: empate ? -170 : 8).en(0, -1)),
          _Clave(1, _brazoArriba(-0.22).con(tronco: -8, cabeza: -18), empate ? _brazoArriba(0.22, -1) : _abatidoP.en(0.28, -1),
              arbitro: _esperaP.con(hD: 150, cD: 170, hT: empate ? -150 : -6, cT: empate ? -170 : 8).en(0, -1)),
        ],
        golpes: const [
          _Golpe(0.08, _Parte.manoD, 0.35),
          _Golpe(0.20, _Parte.manoT, 0.45, delActor: false),
          _Golpe(0.33, _Parte.pieT, 0.6),
        ],
        planos: [
          const _Plano(0, 1, 0, -0.45),
          const _Plano(0.44, 1, 0, -0.45),
          const _Plano(0.62, 1.06, 0, -0.5),
          _Plano(0.80, 1.2, empate ? 0 : -0.1, -0.62),
          _Plano(1, 1.24, empate ? 0 : -0.1, -0.62),
        ],
        sonidos: const [_Sonido(0.44, Sfx.bellEnd), _Sonido(0.80, Sfx.crowd, vibra: true)],
      );
  }
}

/// Bajar el nivel, entrar a las piernas, levantarle y estamparle: de 0.08 a
/// 0.60 (encima, montado).
List<_Clave> _derribo() => [
      _Clave(0.08, _guardia(-0.26, 1, 1), _guardia(0.30, -1)),
      _Clave(0.16, _guardia(-0.24, 1, 1), _guardia(0.28, -1)),
      _Clave(0.24, _shootP.en(-0.12), _guardia(0.28, -1), curva: Curves.easeIn),
      _Clave(0.31, _shootP.en(-0.04), _tocado(0.30, -1, 0.4)),
      _Clave(0.40, _levantarP.en(0.06), _alzadoP.en(0.16, -1)),
      _Clave(0.46, _levantarP.con(tronco: -10).en(0.04), _alzadoAltoP.en(0.12, -1)),
      _Clave(0.53, _estampaP.en(0.12), _lonaP.en(0.30, -1), curva: Curves.easeIn),
      _Clave(0.60, _montadoP.en(0.34), _abajoP.en(0.30, -1)),
    ];

/// Mide con el jab dos veces y carga: de 0 a 0.31. Lo comparten los finales
/// de pie.
List<_Clave> _midiendo({_Postura? arbitro}) => [
      _Clave(0, _guardia(-0.32), _guardia(0.32, -1), arbitro: arbitro),
      _Clave(0.07, _guardia(-0.26, 1, 1), _guardia(0.30, -1, 1), arbitro: arbitro),
      _Clave(0.14, _jabP.en(-0.14), _guardia(0.30, -1), arbitro: arbitro),
      _Clave(0.19, _guardia(-0.18), _tocado(0.32, -1, 0.35), arbitro: arbitro),
      _Clave(0.25, _jabP.en(-0.14), _guardia(0.30, -1), arbitro: arbitro),
    ];

/// La mano (o el pie) que le tumba sin acabar la pelea; se levanta.
_Guion _guionDeCaida(ArmaDeFinal arma) {
  final (_Postura carga, _Postura pega, _Postura llega, _Parte parte, _Postura reaccion) = switch (arma) {
    ArmaDeFinal.patadaAlta => (
        _guardia(-0.18, 1, 1),
        _patadaAltaP.en(-0.16),
        _patadaAltaP.en(-0.15),
        _Parte.pieT,
        _tocadoP.con(tronco: -30, cabeza: -50).en(0.36, -1),
      ),
    ArmaDeFinal.uppercut => (
        _cargaP.en(-0.08),
        _uppercutP.en(0.0),
        _uppercutP.en(0.01),
        _Parte.manoT,
        _tocadoP.con(tronco: -32, cabeza: -58).en(0.35, -1),
      ),
    _ => (_cargaP.en(-0.06), _ganchoP.en(0.02), _ganchoP.en(0.03), _Parte.manoT, _tocado(0.34, -1)),
  };
  return _Guion(
    ms: 3200,
    foto: 0.62,
    tRotulo: 0.54,
    rotulo: 'A LA LONA',
    llave: arma.nombre,
    claves: [
      _Clave(0, _guardia(-0.32), _guardia(0.32, -1)),
      _Clave(0.08, _guardia(-0.26, 1, 1), _guardia(0.30, -1, 1)),
      _Clave(0.15, _guardia(-0.22), _guardia(0.30, -1)),
      _Clave(0.22, _jabP.en(-0.14), _guardia(0.30, -1)),
      _Clave(0.27, _guardia(-0.10, 1, 0.6), _tocado(0.32, -1, 0.4)),
      _Clave(0.33, carga, _guardia(0.30, -1)),
      _Clave(0.39, pega, _guardia(0.30, -1), curva: Curves.easeIn),
      _Clave(0.43, llega, reaccion),
      _Clave(0.50, _guardia(-0.04), _cayendoP.en(0.40, -1), curva: Curves.easeIn),
      _Clave(0.56, _guardia(-0.12), _sentadoP.en(0.44, -1), curva: Curves.easeIn),
      _Clave(0.70, _guardia(-0.10, 1, 0.5), _sentadoP.con(cabeza: 38).en(0.44, -1)),
      _Clave(0.80, _guardia(-0.22), _rodillaP.en(0.44, -1)),
      _Clave(0.92, _guardia(-0.30), _guardia(0.36, -1, 0.5)),
      _Clave(1, _guardia(-0.32), _guardia(0.34, -1)),
    ],
    golpes: [
      const _Golpe(0.22, _Parte.manoD, 0.35),
      _Golpe(0.39, parte, 1),
      const _Golpe(0.56, _Parte.cadera, 0.55, delActor: false, suelo: true),
    ],
    planos: const [
      _Plano(0, 1, 0, -0.45),
      _Plano(0.36, 1.02, 0, -0.48),
      _Plano(0.44, 1.22, 0.24, -0.55),
      _Plano(0.60, 1.28, 0.34, -0.28),
      _Plano(0.82, 1.08, 0.12, -0.42),
      _Plano(1, 1, 0, -0.45),
    ],
    sonidos: const [_Sonido(0.56, Sfx.crowd)],
  );
}

/// El final a golpes, con el arma con la que acabó.
_Guion _guionDelKo(ArmaDeFinal? arma, String texto) {
  switch (arma) {
    case ArmaDeFinal.gnp:
      return _guionDelSuelo();
    case ArmaDeFinal.higado:
    case ArmaDeFinal.patadaBaja:
      return _guionDelDerrumbe(arma!);
    default:
      break;
  }
  final _Postura cargaNormal = _cargaP.en(-0.18);
  // Cada arma: cómo carga, el golpe (sale y llega), con qué pega y cómo le
  // deja. El rodillazo va en el clinch: le agarra de la nuca y le baja.
  final (_Postura carga, _Postura pega, _Postura llega, _Parte parte, _Postura reaccion, _Postura rCarga) =
      switch (arma) {
    ArmaDeFinal.gancho => (
        cargaNormal,
        _ganchoP.en(0.0),
        _ganchoP.en(0.01),
        _Parte.manoT,
        _tocadoP.con(tronco: -14, cabeza: -48).en(0.35, -1),
        _guardia(0.30, -1),
      ),
    ArmaDeFinal.uppercut => (
        _cargaP.en(-0.10),
        _uppercutP.en(-0.04),
        _uppercutP.en(-0.03),
        _Parte.manoT,
        _tocadoP.con(tronco: -32, cabeza: -60).en(0.36, -1),
        _guardia(0.30, -1),
      ),
    ArmaDeFinal.codo => (
        _guardia(-0.10, 1, 1),
        _codoP.en(-0.06),
        _codoP.en(-0.04),
        _Parte.codoT,
        _tocado(0.35, -1),
        _guardia(0.30, -1),
      ),
    ArmaDeFinal.patadaAlta => (
        _guardia(-0.22, 1, 1),
        _patadaAltaP.en(-0.18),
        _patadaAltaP.en(-0.17),
        _Parte.pieT,
        _tocadoP.con(tronco: -30, cabeza: -50).en(0.36, -1),
        _guardia(0.30, -1),
      ),
    ArmaDeFinal.rodilla => (
        _clinchP.con(mT: 40, rT: -30).en(-0.18),
        _rodillazoP.en(-0.18),
        _rodillazoP.en(-0.17),
        _Parte.rodillaT,
        _dobladoP.con(tronco: 30, cabeza: -40).en(0.46, -1),
        _dobladoP.en(0.44, -1),
      ),
    _ => (cargaNormal, _directoP.en(-0.14), _directoP.en(-0.13), _Parte.manoT, _tocado(0.35, -1), _guardia(0.30, -1)),
  };
  final bool rodilla = arma == ArmaDeFinal.rodilla, patada = arma == ArmaDeFinal.patadaAlta;
  return _Guion(
    ms: 4000,
    foto: 0.70,
    tRotulo: 0.64,
    rotulo: _rotuloDelKo(texto),
    grande: true,
    llave: arma?.nombre,
    claves: [
      ..._midiendo(),
      if (rodilla) _Clave(0.31, _clinchP.en(-0.18), rCarga) else _Clave(0.31, carga, _tocado(0.32, -1, 0.3)),
      if (rodilla) _Clave(0.33, carga, rCarga),
      _Clave(0.36, pega, rodilla ? rCarga : _guardia(0.30, -1), curva: Curves.easeIn),
      _Clave(0.41, llega, reaccion, curva: Curves.easeOut),
      // Se derrumba: hacia delante el del rodillazo, como un árbol el de la
      // patada, y tambaleándose los demás.
      if (rodilla) ...[
        _Clave(0.49, _guardia(-0.20), _arrodilladoP.en(0.48, -1)),
        _Clave(0.56, _guardia(-0.16), _bocaAbajoP.con(y: 0.14).en(0.56, -1), curva: Curves.easeIn),
        _Clave(0.62, _guardia(-0.12), _bocaAbajoP.en(0.60, -1), curva: Curves.easeIn),
      ] else if (patada) ...[
        _Clave(0.49, _guardia(-0.20), _cayendoP.con(tronco: -40).en(0.44, -1), curva: Curves.easeIn),
        _Clave(0.56, _guardia(-0.16), _lonaP.en(0.50, -1), curva: Curves.easeIn),
        _Clave(0.62, _guardia(-0.10), _lonaP.con(cabeza: 6).en(0.50, -1)),
      ] else ...[
        _Clave(0.49, _guardia(-0.15), _tambaleoP.en(0.40, -1)),
        _Clave(0.56, _guardia(-0.12), _cayendoP.en(0.46, -1), curva: Curves.easeIn),
        _Clave(0.62, _guardia(-0.08), _lonaP.en(0.50, -1), curva: Curves.easeIn),
      ],
      _Clave(0.70, _guardia(0, 1, 0.5), rodilla ? _bocaAbajoP.en(0.60, -1) : _lonaP.en(0.50, -1)),
      _Clave(0.80, _victoriaP.en(-0.10), rodilla ? _bocaAbajoP.en(0.60, -1) : _lonaP.en(0.50, -1)),
      _Clave(0.87, _victoria2P.en(-0.12),
          rodilla ? _bocaAbajoP.con(cabeza: 12).en(0.60, -1) : _lonaP.con(cabeza: 4).en(0.50, -1)),
      _Clave(0.94, _victoriaP.en(-0.10), rodilla ? _bocaAbajoP.en(0.60, -1) : _lonaP.en(0.50, -1)),
      _Clave(1, _victoria2P.en(-0.12), rodilla ? _bocaAbajoP.en(0.60, -1) : _lonaP.en(0.50, -1)),
    ],
    golpes: [
      const _Golpe(0.14, _Parte.manoD, 0.3),
      const _Golpe(0.25, _Parte.manoD, 0.35),
      _Golpe(0.36, parte, 1),
      _Golpe(patada ? 0.56 : 0.62, _Parte.cadera, 0.85, delActor: false, suelo: true),
    ],
    planos: [
      const _Plano(0, 1, 0, -0.45),
      const _Plano(0.33, 1.02, -0.05, -0.5),
      _Plano(0.38, 1.32, 0.16, rodilla ? -0.5 : -0.62),
      const _Plano(0.50, 1.26, 0.28, -0.45),
      const _Plano(0.64, 1.36, 0.46, -0.18),
      const _Plano(0.80, 1.1, 0.2, -0.38),
      const _Plano(1, 1.02, 0.05, -0.45),
    ],
    sonidos: const [_Sonido(0.64, Sfx.crowd, vibra: true)],
  );
}

/// El árbitro entra en los instantes de [momentos] (el primero, aún fuera;
/// los dos siguientes, andando) y se queda en [x] agitando los brazos.
List<_Clave> _arbitroQuePara(
    List<(double, _Postura, _Postura)> momentos, double x) {
  final List<_Clave> k = [];
  for (int i = 0; i < momentos.length; i++) {
    final (double t, _Postura a, _Postura r) = momentos[i];
    final _Postura arb = switch (i) {
      0 => _arbitroFuera,
      1 => _andar(x + 0.5, 1),
      2 => _andar(x + 0.15, -1),
      _ => (i.isOdd ? _paraP : _para2P).en(x, -1),
    };
    k.add(_Clave(t, a, r, arbitro: arb));
  }
  return k;
}

/// Al hígado o la patada baja: se derrumba poco a poco y el árbitro para.
_Guion _guionDelDerrumbe(ArmaDeFinal arma) {
  final bool higado = arma == ArmaDeFinal.higado;
  final _Postura pega = higado ? _higadoP.en(-0.18) : _patadaBajaP.en(-0.20);
  final _Postura llega = higado ? _higadoP.en(-0.17) : _patadaBajaP.en(-0.19);
  final _Postura dobla = higado ? _dolorP.en(0.34, -1) : _pataTocadaP.en(0.34, -1);
  final _Postura suelo = higado
      ? _lonaP.con(hD: 40, cD: 120, hT: 30, cT: 110, mD: 140, rD: 30, mT: 130, rT: 20, cabeza: 20).en(0.46, -1)
      : _sentadoP.con(cabeza: 34).en(0.42, -1);
  final _Postura medio = higado ? _arrodilladoP.en(0.40, -1) : _sentadoP.en(0.40, -1);
  final _Postura intenta = higado ? _arrodilladoP.con(tronco: 45, cabeza: 10).en(0.42, -1) : _rodillaP.en(0.42, -1);
  final _Postura fin = _victoriaP.en(-0.24), fin2 = _victoria2P.en(-0.26);
  return _Guion(
    ms: 4000,
    foto: 0.74,
    tRotulo: 0.66,
    rotulo: 'TKO',
    grande: true,
    llave: arma.nombre,
    claves: [
      ..._midiendo(arbitro: _arbitroFuera),
      _Clave(0.31, _cargaP.en(-0.20), _tocado(0.32, -1, 0.3), arbitro: _arbitroFuera),
      _Clave(0.36, pega, _guardia(0.30, -1), curva: Curves.easeIn, arbitro: _arbitroFuera),
      _Clave(0.41, llega, dobla, curva: Curves.easeOut, arbitro: _arbitroFuera),
      ..._arbitroQuePara([
        (0.47, _guardia(-0.20), dobla),
        (0.53, _guardia(-0.18), medio),
        (0.60, _guardia(-0.16, 1, 0.5), suelo),
        (0.66, _guardia(-0.18), intenta),
        (0.72, _esperaP.en(-0.22), suelo),
        (0.78, _esperaP.en(-0.24), suelo),
        (0.84, fin, suelo),
        (0.90, fin2, suelo),
        (0.95, fin, suelo),
        (1, fin2, suelo),
      ], 0.64),
    ],
    golpes: [
      _Golpe(0.36, higado ? _Parte.manoT : _Parte.pieT, 1),
      const _Golpe(0.60, _Parte.cadera, 0.6, delActor: false, suelo: true),
    ],
    planos: const [
      _Plano(0, 1, 0, -0.45),
      _Plano(0.33, 1.02, -0.05, -0.45),
      _Plano(0.38, 1.3, 0.12, -0.4),
      _Plano(0.56, 1.24, 0.30, -0.3),
      _Plano(0.72, 1.1, 0.16, -0.4),
      _Plano(1, 1.04, 0.02, -0.45),
    ],
    sonidos: const [_Sonido(0.66, Sfx.crowd, vibra: true)],
  );
}

/// Al suelo y a golpes desde arriba hasta que el árbitro se mete.
_Guion _guionDelSuelo() {
  final _Postura arriba = _montadoP.en(0.36), pega = _golpeAbajoP.en(0.36);
  final _Postura abajo = _abajoP.en(0.30, -1), cubre = _abajo2P.en(0.30, -1);
  return _Guion(
    ms: 4000,
    foto: 0.80,
    tRotulo: 0.80,
    rotulo: 'TKO',
    grande: true,
    llave: ArmaDeFinal.gnp.nombre,
    claves: [
      _Clave(0, _guardia(-0.32), _guardia(0.32, -1), arbitro: _arbitroFuera),
      for (final k in _derribo().where((k) => k.t < 0.6)) _Clave(k.t * 0.82, k.a, k.r, curva: k.curva, arbitro: _arbitroFuera),
      _Clave(0.50, arriba, abajo, arbitro: _arbitroFuera),
      _Clave(0.54, pega, cubre, curva: Curves.easeIn, arbitro: _arbitroFuera),
      _Clave(0.59, arriba, abajo, arbitro: _arbitroFuera),
      ..._arbitroQuePara([
        (0.63, pega, cubre),
        (0.68, arriba, abajo),
        (0.72, pega, cubre),
        (0.80, _esperaP.en(0.10), abajo),
        (0.86, _victoriaP.en(-0.04), abajo),
        (0.92, _victoria2P.en(-0.06), abajo),
        (1, _victoriaP.en(-0.04), abajo),
      ], 0.78),
    ],
    golpes: const [
      _Golpe(0.255, _Parte.cabeza, 0.45),
      _Golpe(0.435, _Parte.cadera, 1, delActor: false, suelo: true),
      _Golpe(0.54, _Parte.manoT, 0.6),
      _Golpe(0.63, _Parte.manoT, 0.7),
      _Golpe(0.72, _Parte.manoT, 0.9),
    ],
    planos: const [
      _Plano(0, 1, 0, -0.45),
      _Plano(0.20, 1.05, 0, -0.4),
      _Plano(0.40, 1.16, 0.2, -0.3),
      _Plano(0.70, 1.26, 0.44, -0.24),
      _Plano(0.84, 1.08, 0.30, -0.4),
      _Plano(1, 1.04, 0.1, -0.45),
    ],
    sonidos: const [_Sonido(0.17, Sfx.whoosh), _Sonido(0.80, Sfx.crowd, vibra: true)],
  );
}

/// Una llave de principio a fin: cómo se entra, cómo aprieta y, si acaba, el
/// golpeteo de la mano que se rinde; si no, cómo se escapa.
_Guion _guionDeLlave(ArmaDeFinal llave, bool fin) {
  final _Postura g0 = _guardia(-0.32), r0 = _guardia(0.32, -1);
  final _Clave bote = _Clave(0.08, _guardia(-0.26, 1, 1), _guardia(0.30, -1));
  // El derribo corto de las llaves de suelo: entra, le tumba y cae encima.
  List<_Clave> alSuelo(double x) => [
        _Clave(0.15, _shootP.en(-0.10), _guardia(0.28, -1), curva: Curves.easeIn),
        _Clave(0.22, _shootP.en(-0.04), _tocado(0.32, -1, 0.4)),
        _Clave(0.30, _montadoP.en(x + 0.06), _lonaP.en(x, -1), curva: Curves.easeIn),
      ];
  late final List<_Clave> entrada;
  late final _Postura a, r, a2, r2, rSuelta, aGana;
  late final _Postura Function(double f) tap;
  late final _Junta junta;
  late final Offset foco;
  _Capas capas = _Capas.normal;
  // La mano que golpea la lona (o al otro) para rendirse.
  _Parte manoQueTapea = _Parte.manoT;
  final List<_Golpe> golpes = [
    const _Golpe(0.22, _Parte.cabeza, 0.4),
    const _Golpe(0.30, _Parte.cadera, 0.6, delActor: false, suelo: true),
  ];
  switch (llave) {
    case ArmaDeFinal.armbar:
      // Montado, sube al pecho, le estira el brazo y se tira atrás con las
      // piernas cruzadas sobre el pecho y la cara.
      entrada = [
        ...alSuelo(0.25),
        _Clave(0.36, _montadoP.con(tronco: -4, cabeza: 0, hD: 130, cD: 150).en(0.44),
            _lonaP.con(hD: -120, cD: -140).en(0.25, -1)),
        // El giro, rápido: pasa la pierna por encima de la cabeza.
        _Clave(0.39, _armbarP.con(y: 0.2, tronco: -15, cabeza: 10).en(0.50, -1),
            _brazoTendidoP.con(hD: -150, cD: -150).en(0.25, -1), curva: Curves.easeIn),
      ];
      a = _armbarP.en(0.54, -1);
      r = _brazoTendidoP.en(0.25, -1);
      a2 = _armbarP.con(y: 0.16, tronco: -60, cabeza: 32).en(0.54, -1);
      r2 = _brazoTendidoP.con(cabeza: -30, mD: 138, rD: 44).en(0.25, -1);
      tap = (f) => _brazoTendidoP.con(cabeza: -30, mD: 138, rD: 44, hT: 95 + 30 * f, cT: 95 + 60 * f).en(0.25, -1);
      rSuelta = _sentadoP.en(0.30, -1);
      aGana = _victoriaP.en(0.66, -1);
      junta = _Junta.codo;
      foco = const Offset(0.40, -0.24);
      capas = _Capas.brazoDelReceptor;
    case ArmaDeFinal.triangulo:
      // Le agarra, se sienta y le mete en la guardia; las piernas suben por
      // encima del cuello y cierran el triángulo.
      final _Postura guardiaAbajo =
          _trianguloP.con(cabeza: 30, mD: 118, rD: 40, mT: 108, rT: 50, hD: 60, cD: 120, hT: 70, cT: 130).en(0.12);
      entrada = [
        _Clave(0.15, _levantarP.en(-0.12), _guardia(0.26, -1)),
        _Clave(0.22, _sentadoP.en(-0.02), _dobladoP.en(0.36, -1), curva: Curves.easeIn),
        _Clave(0.30, guardiaAbajo,
            _trianguladoP.con(tronco: 30, cabeza: 0, hD: 60, cD: 100, hT: 40, cT: 120).en(0.42, -1)),
        _Clave(0.37, guardiaAbajo.con(mD: 150, rD: 60, mT: 140, rT: 70),
            _trianguladoP.con(tronco: 50, cabeza: 10, hD: 100, cD: 100).en(0.40, -1)),
      ];
      golpes
        ..clear()
        ..add(const _Golpe(0.22, _Parte.cadera, 0.45, suelo: true))
        ..add(const _Golpe(0.37, _Parte.manoD, 0.35, delActor: false));
      a = _trianguloP.en(0.12);
      r = _trianguladoP.en(0.39, -1);
      a2 = _trianguloP.con(cabeza: 56, mD: 179, rD: 93).en(0.12);
      r2 = _trianguladoP.con(tronco: 88, cabeza: 52).en(0.39, -1);
      tap = (f) => _trianguladoP.con(tronco: 88, cabeza: 52, hD: 33 + 60 * f, cD: -4 + 140 * f).en(0.39, -1);
      rSuelta = _sentadoP.en(0.46, -1);
      manoQueTapea = _Parte.manoD;
      aGana = _victoriaP.en(0.04);
      junta = _Junta.cuello;
      foco = const Offset(0.22, -0.26);
      capas = _Capas.cabezaDelReceptor;
    case ArmaDeFinal.guillotina:
      // Él entra a las piernas; le caza el cuello bajo el brazo y tira hacia
      // arriba, arqueándose.
      entrada = [
        _Clave(0.15, _cargaP.en(-0.18), _shootP.en(0.16, -1), curva: Curves.easeIn),
        _Clave(0.22, _guillotinaP.con(tronco: 0).en(-0.10), _shootP.en(0.20, -1)),
        _Clave(0.30, _guillotinaP.en(-0.08), _guillotinadoP.en(0.30, -1), capas: _Capas.receptorDelante),
        _Clave(0.37, _guillotinaP.con(tronco: -26).en(-0.08), _guillotinadoP.con(y: 0.53).en(0.30, -1),
            capas: _Capas.receptorDelante),
      ];
      golpes
        ..clear()
        ..add(const _Golpe(0.22, _Parte.cabeza, 0.45, delActor: false));
      a = _guillotinaP.en(-0.08);
      r = _guillotinadoP.en(0.30, -1);
      a2 = _guillotinaP.con(y: 0.5, tronco: -32, cabeza: 25).en(-0.08);
      r2 = _guillotinadoP.con(y: 0.56, cabeza: 35, mD: -25, rD: -25, mT: -45, rT: -45).en(0.30, -1);
      tap = (f) => _guillotinadoP
          .con(y: 0.56, cabeza: 35, mD: -25, rD: -25, mT: -45, rT: -45, hT: 111 + 40 * f, cT: 110 * f)
          .en(0.30, -1);
      rSuelta = _arrodilladoP.en(0.36, -1);
      aGana = _victoriaP.en(-0.16);
      junta = _Junta.cuello;
      foco = const Offset(0.08, -0.52);
      capas = _Capas.receptorDelante;
    case ArmaDeFinal.kimura:
      // Le tumba; él se hace bola y le saca el brazo por la espalda.
      entrada = [
        ...alSuelo(0.30),
        _Clave(0.37, _kimuraP.con(hD: 60, cD: 120, hT: 50, cT: 110).en(0.42, -1), _tortugaP.en(0.34, -1)),
      ];
      a = _kimuraP.en(0.36, -1);
      r = _kimuradoP.en(0.30, -1);
      a2 = _kimuraP.con(tronco: 22, hD: 105, cD: -20, hT: 95, cT: -25).en(0.36, -1);
      r2 = _kimuradoP.con(hD: -138, cD: 172, cabeza: -28).en(0.30, -1);
      tap = (f) => _kimuradoP.con(hD: -138, cD: 172, cabeza: -28, hT: 108 + 45 * f, cT: 34 + 110 * f).en(0.30, -1);
      rSuelta = _sentadoP.en(0.26, -1);
      aGana = _victoriaP.en(0.66, -1);
      junta = _Junta.hombro;
      foco = const Offset(0.28, -0.34);
    default:
      // El mataleón: a la espalda, sentados, el brazo bajo la barbilla.
      entrada = [...alSuelo(0.30)];
      a = _estrangulaP.en(0.10);
      r = _atrapadoP.en(0.24);
      a2 = _aprieta(0.10);
      r2 = _atrapado2P.en(0.24);
      tap = (f) => _tap(0.24, f);
      rSuelta = _sentadoP.en(0.26);
      manoQueTapea = _Parte.manoD;
      aGana = _victoriaP.en(-0.04);
      junta = _Junta.cuello;
      foco = const Offset(0.20, -0.32);
      capas = _Capas.receptorDelante;
  }
  final List<_Clave> llaveDentro = [
    _Clave(0, g0, r0),
    bote,
    ...entrada,
    _Clave(0.44, a, r, capas: capas),
    _Clave(0.50, a2, r2, capas: capas),
    _Clave(0.56, a, r, capas: capas),
    _Clave(0.62, a2, r2, capas: capas),
  ];
  final List<_Plano> planos = [
    const _Plano(0, 1, 0, -0.45),
    _Plano(0.30, 1.1, (foco.dx + 0.05) / 2, -0.35),
    _Plano(0.50, 1.36, foco.dx, foco.dy),
    _Plano(fin ? 0.74 : 0.70, fin ? 1.46 : 1.38, foco.dx, foco.dy),
    _Plano(0.90, fin ? 1.1 : 1.04, foco.dx / 2, -0.42),
    const _Plano(1, 1.02, 0.05, -0.45),
  ];
  if (!fin) {
    return _Guion(
      ms: 3800,
      foto: 0.62,
      tRotulo: 0.50,
      rotulo: 'CASI SUMISIÓN',
      llave: llave.nombre,
      junta: junta,
      apuro: const [(0.40, 0), (0.50, 0.55), (0.56, 0.45), (0.62, 0.8), (0.68, 0.55), (0.74, 0)],
      claves: [
        ...llaveDentro,
        _Clave(0.70, a, r, capas: capas),
        _Clave(0.78, _rodillaP.en(0.02), _rodillaP.en(0.40, -1)),
        _Clave(0.90, _guardia(-0.14, 1, 0.5), _guardia(0.36, -1, 0.5)),
        _Clave(1, _guardia(-0.16), _guardia(0.34, -1)),
      ],
      golpes: golpes,
      planos: planos,
      sonidos: const [_Sonido(0.12, Sfx.whoosh), _Sonido(0.78, Sfx.crowd)],
    );
  }
  return _Guion(
    ms: 4000,
    foto: 0.76,
    tRotulo: 0.74,
    rotulo: 'SUMISIÓN',
    grande: true,
    llave: llave.nombre,
    junta: junta,
    apuro: const [(0.40, 0), (0.50, 0.55), (0.56, 0.5), (0.62, 0.8), (0.70, 1), (0.84, 1), (0.88, 0)],
    claves: [
      ...llaveDentro,
      _Clave(0.66, a2, tap(0), capas: capas),
      _Clave(0.70, a2, tap(1), capas: capas),
      _Clave(0.74, a2, tap(0), capas: capas),
      _Clave(0.78, a2, tap(1), capas: capas),
      _Clave(0.82, a2, tap(0), capas: capas),
      _Clave(0.88, aGana, rSuelta),
      _Clave(0.94, aGana.con(hD: 160, cD: 150, hT: 35, cT: 140, tronco: 0), rSuelta.con(cabeza: 36)),
      _Clave(1, aGana, rSuelta),
    ],
    golpes: [
      ...golpes,
      _Golpe(0.70, manoQueTapea, 0.25, delActor: false),
      _Golpe(0.78, manoQueTapea, 0.25, delActor: false),
    ],
    planos: planos,
    sonidos: const [_Sonido(0.12, Sfx.whoosh), _Sonido(0.74, Sfx.crowd, vibra: true)],
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// La pantalla
// ═══════════════════════════════════════════════════════════════════════════

class _ResumenAnimadoState extends State<ResumenAnimado> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this)..addListener(_alAvanzar);
  late final List<_Guion> _guiones = [
    for (int k = 0; k < widget.momentos.length; k++)
      _guionDe(widget.momentos[k].tipo, empate: widget.empate, texto: widget.momentos[k].texto, arma: _armaDe(k)),
  ];

  /// Con qué se cuenta cada momento: el final, con el arma de la pelea; los
  /// intentos de llave y las caídas de en medio, cada uno con una distinta.
  ArmaDeFinal? _armaDe(int k) {
    final MomentoClave m = widget.momentos[k];
    return switch (m.tipo) {
      TipoDeMomento.sumision => _llaves[(m.asalto + k) % _llaves.length],
      TipoDeMomento.caida => _derribadoras[(m.asalto + k) % _derribadoras.length],
      _ => widget.arma,
    };
  }
  int _i = 0;
  bool _quieto = false;
  double _tAntes = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _quieto = AppMotion.of(context, AppMotion.slow) == Duration.zero;
    if (_quieto) {
      _c.stop();
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _empezar();
    }
  }

  void _empezar() {
    _tAntes = 0;
    _c
      ..duration = Duration(milliseconds: _guiones[_i].ms)
      ..forward(from: 0).whenComplete(() {
        if (!mounted || _quieto) return;
        if (_i < widget.momentos.length - 1) {
          setState(() => _i++);
          _empezar();
        }
      });
  }

  /// Los sonidos y la vibración, al cruzar su instante.
  void _alAvanzar() {
    if (_quieto) return;
    final _Guion g = _guiones[_i];
    final double t = g.tDe(_c.value);
    for (final s in g.sonidos) {
      if (_tAntes < s.t && t >= s.t) {
        sfx(s.sfx);
        if (s.vibra) Haptics.hito();
      }
    }
    for (final golpe in g.golpes) {
      if (_tAntes < golpe.t && t >= golpe.t) {
        sfx(golpe.fuerza >= 0.8 ? Sfx.impact : Sfx.punch);
        if (golpe.fuerza >= 0.8) Haptics.confirma();
      }
    }
    _tAntes = t;
  }

  void _siguiente() {
    if (_i >= widget.momentos.length - 1) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _i++);
    _seguir();
  }

  void _repetir() {
    setState(() => _i = 0);
    _seguir();
  }

  void _seguir() {
    if (_quieto) {
      _c.value = 1;
    } else {
      _empezar();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  MomentoClave get _m => widget.momentos[_i];

  /// El que actúa es el rival: la escena se da la vuelta para que él venga
  /// desde la derecha y tú sigas a la izquierda.
  bool get _actuaElRival => _m.tono < 0 && !(_m.tipo == TipoDeMomento.decision && widget.empate);

  Color get _colorTuyo => AppTheme.skin.ink;
  Color get _colorRival => AppTheme.rival;
  Color get _colorDelActor => _actuaElRival ? _colorRival : _colorTuyo;

  /// Lo que se ve en el instante [real] (0-1 del tiempo de verdad; el del
  /// guion se para un momento en cada golpe fuerte).
  _Fotograma _fotograma(double real) {
    final _Guion g = _guiones[_i];
    final double t = g.tDe(real);
    final bool espejo = _actuaElRival;
    final double seg = real * g.ms / 1000;
    _Postura sitio(_Postura p) => espejo ? p.espejo() : p;
    double bote(_Postura p, double fase) =>
        _quieto || p.alto < 0.42 ? 0 : 0.011 * sin(seg * 2 * pi * 1.7 + fase).abs();

    _Huesos huesos(double tt, int quien) {
      final (_Postura a, _Postura r, _Postura? arb) = g.en(tt.clamp(0.0, 1.0));
      final _Postura p = sitio(quien == 0 ? a : (quien == 1 ? r : arb!));
      return _Huesos.de(p, bote: quien == 2 ? 0 : bote(p, quien * pi / 2));
    }

    final (_, _, _Postura? arbitro) = g.en(t);
    final _Huesos actor = huesos(t, 0), receptor = huesos(t, 1);

    // La estela: dos fantasmas de cada uno si se mueve deprisa.
    final List<(_Huesos, Color, double)> estelas = [];
    if (!_quieto) {
      for (final (int quien, _Huesos ahora, Color color) in [
        (0, actor, _colorDelActor),
        (1, receptor, espejo ? _colorTuyo : _colorRival),
      ]) {
        for (final double dt in const [0.012, 0.024]) {
          if (t - dt <= 0) continue;
          final _Huesos antes = huesos(t - dt, quien);
          final double v = ahora.distancia(antes);
          if (v > 0.035) estelas.add((antes, color, (v * 3).clamp(0.0, 0.32) * (dt < 0.02 ? 1 : 0.55)));
        }
      }
    }

    // Las estelas de los golpes: el camino del puño o del pie que va rápido.
    final List<(List<Offset>, double)> arcos = [];
    if (!_quieto) {
      final List<_Huesos> camino = [
        for (int k = 0; k < 8; k++)
          if (t - k * 0.007 >= 0) huesos(t - k * 0.007, 0),
      ];
      for (int e = 0; e < 4 && camino.length > 2; e++) {
        final List<Offset> p = [for (final h in camino) h.extremo(e)];
        double largo = 0;
        for (int k = 0; k < p.length - 1; k++) {
          largo += (p[k] - p[k + 1]).distance;
        }
        if (largo > 0.12) arcos.add((p, ((largo - 0.12) * 4).clamp(0.0, 1.0)));
      }
    }

    // La llave: lo que sufre y cuánto aprieta.
    final double apuro = _quieto ? max(g.apuroEn(t), g.junta == null ? 0 : 0.8) : g.apuroEn(t);
    final Offset? dondeAprieta = g.junta == null || apuro <= 0
        ? null
        : switch (g.junta!) {
            _Junta.cuello => Offset.lerp(receptor.cuello, receptor.cabeza, 0.3)!,
            _Junta.codo => receptor.codoD,
            _Junta.hombro => receptor.hombro,
          };

    // Los impactos: dónde fue cada golpe y cuánto hace (en tiempo de verdad:
    // en el parón, el destello sigue).
    final List<_Efecto> efectos = [];
    double temblor = 0, fogonazo = 0;
    for (int k = 0; k < g.golpes.length; k++) {
      final _Golpe golpe = g.golpes[k];
      if (t < golpe.t) continue;
      final double edad = (real - g.realDe(golpe.t)) * g.ms / 1000;
      if (edad > 0.6) continue;
      final _Huesos quien = huesos(golpe.t, golpe.delActor ? 0 : 1);
      final Offset p = golpe.suelo ? Offset(quien.cadera.dx, 0) : quien.parte(golpe.parte);
      efectos.add(_Efecto(p, edad / 0.6, golpe.fuerza, golpe.suelo, k * 31 + _i * 7));
      if (edad < 0.35) temblor += golpe.fuerza * golpe.fuerza * 9 * (1 - edad / 0.35);
      if (golpe.fuerza >= 1 && !golpe.suelo && edad < 0.12) fogonazo = max(fogonazo, 0.32 * (1 - edad / 0.12));
    }
    if (_quieto) {
      temblor = 0;
      fogonazo = 0;
    }
    final (double zoom, Offset foco) = g.camara(t);
    final double segRotulo = (real - g.realDe(g.tRotulo)) * g.ms / 1000;
    final bool ganasTu = !_actuaElRival && !(_m.tipo == TipoDeMomento.decision && widget.empate);
    final bool esFinal = g.grande;
    return _Fotograma(
      seg: seg,
      zoom: zoom,
      foco: Offset(espejo ? -foco.dx : foco.dx, foco.dy),
      temblor: Offset(sin(seg * 93) * temblor, cos(seg * 71) * temblor * 0.7),
      actor: actor,
      receptor: receptor,
      arbitro: arbitro == null ? null : _Huesos.de(sitio(arbitro)),
      capas: g.capasEn(t),
      arcos: arcos,
      apuro: apuro,
      dondeAprieta: dondeAprieta,
      aspectoActor: _Aspecto(_colorDelActor),
      aspectoReceptor: _Aspecto(espejo ? _colorTuyo : _colorRival),
      estelas: estelas,
      efectos: efectos,
      fogonazo: fogonazo,
      rayos: esFinal && segRotulo >= 0 ? (_quieto ? 1 : (segRotulo / 0.4).clamp(0.0, 1.0)) : 0,
      segRotulo: max(0, segRotulo),
      confeti: esFinal && ganasTu && segRotulo >= 0 ? (_quieto ? 1.2 : segRotulo) : -1,
      colorConfeti: _colorDelActor,
      bullicio: esFinal && segRotulo >= 0 ? 1 : (temblor / 9).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MomentoClave m = _m;
    final _Guion g = _guiones[_i];
    final bool ultimo = _i == widget.momentos.length - 1;
    final Color colorTono = m.tono == 0 ? AppColors.muted : _colorDelActor;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Arriba: cerrar y el avance de los momentos, como las historias.
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, AppSpace.lg, 0),
            child: Row(children: [
              IconButton(
                tooltip: traducir('Cerrar'),
                icon: const Icon(Icons.close, color: AppColors.muted),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => Row(children: [
                    for (int j = 0; j < widget.momentos.length; j++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          color: AppColors.border,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: j < _i ? 1 : (j == _i ? (_quieto ? 1 : _c.value) : 0),
                            child: Container(color: j == _i ? AppColors.chalk : AppColors.muted),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ]),
          ),
          // El marcador: quién es quién, y quién se lleva este momento.
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.xs, AppSpace.lg, AppSpace.sm),
            child: Row(children: [
              _franja(_colorTuyo),
              const SizedBox(width: 8),
              Expanded(child: _nombre(widget.yo, !_actuaElRival || m.tono == 0, TextAlign.left)),
              Text('VS', style: AppTheme.display(size: 13, color: AppColors.faint)),
              Expanded(child: _nombre(widget.rival, _actuaElRival || m.tono == 0, TextAlign.right)),
              const SizedBox(width: 8),
              _franja(_colorRival),
            ]),
          ),
          // La escena, de lado a lado. Tocar pasa al siguiente.
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _siguiente,
              child: Semantics(
                label: '${traducir('Asalto')} ${m.asalto}: ${traducir(m.texto)}',
                child: ClipRect(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) {
                      final double real = _quieto ? g.realDe(g.foto) : _c.value;
                      return Stack(fit: StackFit.expand, children: [
                        CustomPaint(painter: _Escena(_fotograma(real))),
                        _rotulo(g, real, colorTono),
                      ]);
                    },
                  ),
                ),
              ),
            ),
          ),
          // La frase, como el rótulo de abajo de la tele.
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.lg, 0),
            child: ClipPath(
              clipper: const ShapeBorderClipper(shape: CorteBorder(cut: AppCut.card)),
              child: Container(
                color: AppColors.surface,
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      width: 58,
                      color: colorTono,
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Tx('ASALTO', style: AppTheme.label(size: 9, color: Marca.tinta)),
                        Text('${m.asalto}', style: AppTheme.display(size: 28, color: Marca.tinta)),
                      ]),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 58),
                          child: AnimatedSwitcher(
                            duration: AppMotion.of(context, AppMotion.medium),
                            transitionBuilder: (hijo, a) => FadeTransition(
                              opacity: a,
                              child: SlideTransition(
                                position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(a),
                                child: hijo,
                              ),
                            ),
                            layoutBuilder: (actual, antes) =>
                                Stack(alignment: Alignment.centerLeft, children: [...antes, ?actual]),
                            child: Tx(m.texto,
                                key: ValueKey(_i),
                                style: AppTheme.body(size: 15, color: AppColors.text, weight: FontWeight.w600, height: 1.35)),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Row(children: [
              Expanded(
                flex: 2,
                child: GhostButton(key: const Key('resumenRepetir'), label: 'Repetir', icon: Icons.replay, onPressed: _repetir),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                flex: 3,
                child: CtaButton(
                  key: const Key('resumenSiguiente'),
                  label: ultimo ? 'Cerrar' : 'Siguiente',
                  siguiente: !ultimo,
                  onPressed: _siguiente,
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  /// El rótulo del momento: el grande del final cae como un sello; los demás
  /// entran por la izquierda como una cinta.
  Widget _rotulo(_Guion g, double real, Color color) {
    final double t = g.tDe(real);
    if (t < g.tRotulo) return const SizedBox.shrink();
    final double seg = (real - g.realDe(g.tRotulo)) * g.ms / 1000;
    final double k = _quieto ? 1 : (seg / 0.32).clamp(0.0, 1.0);
    // Con qué: la llave o el golpe, en una cinta que entra un poco después.
    final double kLlave = _quieto ? 1 : ((seg - 0.22) / 0.3).clamp(0.0, 1.0);
    final String? llave = g.llave;
    final Widget? conQue = llave == null || kLlave <= 0
        ? null
        : FractionalTranslation(
            translation: Offset(-1.4 * (1 - Curves.easeOutCubic.transform(kLlave)), 0),
            child: CintaMarca(traducir(llave).toUpperCase(), color: color, size: g.grande ? 15 : 12),
          );
    if (g.grande) {
      final double escala = 2.4 - 1.4 * Curves.easeOutBack.transform(k);
      return Align(
        alignment: const Alignment(0, -0.8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Opacity(
            opacity: (k * 4).clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: -0.07,
              child: Transform.scale(scale: escala, child: TituloMarca(g.rotulo, size: 60, color: Marca.oro)),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          ?conQue,
        ]),
      );
    }
    final double fuera = 1 - Curves.easeOutCubic.transform(k);
    return Align(
      alignment: const Alignment(-1, -0.84),
      child: Padding(
        padding: const EdgeInsets.only(left: AppSpace.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          FractionalTranslation(
            translation: Offset(-1.3 * fuera, 0),
            child: CintaMarca(g.rotulo, color: color, size: 15),
          ),
          const SizedBox(height: 6),
          ?conQue,
        ]),
      ),
    );
  }

  Widget _franja(Color c) => Container(width: 4, height: 26, color: c);

  /// En el marcador va el apellido, como en la tele; el que se lleva el
  /// momento se ve encendido.
  Widget _nombre(String n, bool encendido, TextAlign a) {
    final List<String> p = n.trim().split(' ');
    final String apellido = (p.length > 1 ? p.last : p.first).toUpperCase();
    return Text(apellido,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: a,
        style: AppTheme.display(size: 18, color: encendido ? AppColors.text : AppColors.faint));
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// El dibujo
// ═══════════════════════════════════════════════════════════════════════════

class _Aspecto {
  final Color cuerpo, lejos, calzon, guante, pelo;
  final bool guantes;
  _Aspecto(Color base, {this.guantes = true})
      : cuerpo = base,
        lejos = Color.lerp(base, Marca.tinta, 0.38)!,
        calzon = Color.lerp(base, Marca.tinta, 0.62)!,
        guante = Color.lerp(base, Colors.white, 0.42)!,
        pelo = Color.lerp(base, Marca.tinta, 0.72)!;
}

class _Efecto {
  final Offset donde;

  /// 0 recién dado, 1 ya apagado.
  final double edad;
  final double fuerza;
  final bool suelo;
  final int semilla;
  const _Efecto(this.donde, this.edad, this.fuerza, this.suelo, this.semilla);
}

/// Todo lo que se pinta en un instante.
class _Fotograma {
  final double seg, zoom;
  final Offset foco, temblor;
  final _Huesos actor, receptor;
  final _Huesos? arbitro;
  final _Capas capas;
  final List<(List<Offset>, double)> arcos;
  final double apuro;
  final Offset? dondeAprieta;
  final _Aspecto aspectoActor, aspectoReceptor;
  final List<(_Huesos, Color, double)> estelas;
  final List<_Efecto> efectos;
  final double fogonazo, rayos, segRotulo, confeti, bullicio;
  final Color colorConfeti;

  const _Fotograma({
    required this.seg,
    required this.zoom,
    required this.foco,
    required this.temblor,
    required this.actor,
    required this.receptor,
    required this.arbitro,
    required this.capas,
    required this.arcos,
    required this.apuro,
    required this.dondeAprieta,
    required this.aspectoActor,
    required this.aspectoReceptor,
    required this.estelas,
    required this.efectos,
    required this.fogonazo,
    required this.rayos,
    required this.segRotulo,
    required this.confeti,
    required this.colorConfeti,
    required this.bullicio,
  });
}

class _Escena extends CustomPainter {
  final _Fotograma f;
  _Escena(this.f);

  static const double _radioLona = 1.7, _aplaste = 0.22, _altoReja = 0.95;
  static final _Aspecto _ref = _Aspecto(AppColors.silver, guantes: false);

  @override
  void paint(Canvas canvas, Size s) {
    final double u = min(s.height * 0.40, s.width * 0.46);
    final double sueloEnPantalla = s.height * 0.60 + 0.45 * u;
    _fondo(canvas, s, sueloEnPantalla);

    canvas.save();
    canvas.translate(s.width / 2 + f.temblor.dx, s.height * 0.60 + f.temblor.dy);
    canvas.scale(f.zoom * u);
    canvas.translate(-f.foco.dx, -f.foco.dy);
    _lona(canvas);
    _reja(canvas);
    final _Huesos? arb = f.arbitro;
    for (final h in [f.receptor, f.actor, ?arb]) {
      _sombra(canvas, h);
    }
    for (final (h, color, alfa) in f.estelas) {
      _estela(canvas, h, color, alfa);
    }
    for (final (puntos, alfa) in f.arcos) {
      _arco(canvas, puntos, f.aspectoActor.cuerpo, alfa);
    }
    if (arb != null) _luchador(canvas, arb, _ref);
    switch (f.capas) {
      case _Capas.receptorDelante:
        _luchador(canvas, f.actor, f.aspectoActor);
        _luchador(canvas, f.receptor, f.aspectoReceptor);
        _luchador(canvas, f.actor, f.aspectoActor, soloBrazo: true);
      case _Capas.brazoDelReceptor:
        _luchador(canvas, f.receptor, f.aspectoReceptor);
        _luchador(canvas, f.actor, f.aspectoActor);
        _luchador(canvas, f.receptor, f.aspectoReceptor, soloBrazo: true);
      case _Capas.cabezaDelReceptor:
        _luchador(canvas, f.receptor, f.aspectoReceptor);
        _luchador(canvas, f.actor, f.aspectoActor);
        _luchador(canvas, f.receptor, f.aspectoReceptor, soloCabeza: true);
      case _Capas.normal:
        _luchador(canvas, f.receptor, f.aspectoReceptor);
        _luchador(canvas, f.actor, f.aspectoActor);
    }
    final Offset? aprieta = f.dondeAprieta;
    if (aprieta != null) _apuro(canvas, aprieta, f.apuro);
    for (final e in f.efectos) {
      e.suelo ? _polvo(canvas, e) : _impacto(canvas, e);
    }
    canvas.restore();

    // Encima de todo: la viñeta, los rayos del rótulo, el fogonazo y el confeti.
    final Rect r = Offset.zero & s;
    canvas.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.1),
          radius: 0.95,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
          stops: const [0.55, 1],
        ).createShader(r),
    );
    if (f.rayos > 0) {
      canvas.save();
      final Offset c = Offset(s.width / 2, s.height * 0.13);
      canvas.translate(c.dx, c.dy);
      canvas.rotate(f.segRotulo * 0.25);
      Marca.rayos(canvas, Offset.zero, s.width * 0.75, Marca.oro.withValues(alpha: 0.10 * f.rayos), cuantos: 18);
      canvas.restore();
    }
    if (f.fogonazo > 0) canvas.drawRect(r, Paint()..color = AppColors.chalk.withValues(alpha: f.fogonazo));
    if (f.confeti >= 0) _confeti(canvas, s);
  }

  // ── El pabellón ──

  void _fondo(Canvas canvas, Size s, double suelo) {
    final Rect r = Offset.zero & s;
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(Marca.tinta, Marca.sangre, 0.28)!, AppColors.bg],
        ).createShader(r),
    );
    final Offset par = f.temblor * 0.35;
    // Los focos del techo y sus haces.
    for (final double x in const [0.18, 0.5, 0.82]) {
      final double cx = s.width * x + par.dx;
      final Path haz = Path()
        ..moveTo(cx - 5, 0)
        ..lineTo(cx + 5, 0)
        ..lineTo(cx + s.width * 0.22, suelo)
        ..lineTo(cx - s.width * 0.22, suelo)
        ..close();
      canvas.drawPath(
        haz,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Marca.oroClaro.withValues(alpha: 0.09), Marca.oroClaro.withValues(alpha: 0)],
          ).createShader(Rect.fromLTRB(0, 0, s.width, suelo)),
      );
    }
    for (int i = 0; i < 7; i++) {
      final Offset l = Offset(s.width * (0.08 + i * 0.14) + par.dx, s.height * 0.045);
      canvas.drawCircle(
        l,
        16,
        Paint()
          ..shader = RadialGradient(colors: [Marca.oroClaro.withValues(alpha: 0.35), Marca.oroClaro.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: l, radius: 16)),
      );
      canvas.drawCircle(l, 2.2, Paint()..color = Marca.oroClaro);
    }
    // El público: filas de cabezas y hombros, más grandes cuanto más cerca.
    final Random rnd = Random(7);
    final Paint gente = Paint();
    final Color sombra = Color.lerp(AppColors.bg, AppColors.surface, 0.6)!;
    for (int fila = 0; fila < 7; fila++) {
      final double y = s.height * (0.15 + fila * 0.052) + par.dy;
      final double radio = 2.2 + fila * 0.5;
      for (double x = fila.isOdd ? radio * 1.2 : 0; x < s.width + radio * 3; x += radio * 2.6) {
        final double jx = (rnd.nextDouble() - 0.5) * radio, jy = (rnd.nextDouble() - 0.5) * radio;
        final double luz =
            (1 - ((x - s.width / 2).abs() / (s.width * 0.7))).clamp(0.0, 1.0) * 0.55 + rnd.nextDouble() * 0.3;
        gente.color = Color.lerp(sombra, AppColors.cardHigh, luz)!;
        final Offset c = Offset(x + jx + par.dx, y + jy);
        canvas.drawOval(Rect.fromCenter(center: c + Offset(0, radio * 1.7), width: radio * 3, height: radio * 1.8), gente);
        canvas.drawCircle(c, radio, gente);
      }
    }
    // Los flashes de los móviles; en lo gordo, más.
    final Random flashes = Random(11);
    for (int i = 0; i < 46; i++) {
      final Offset p = Offset(flashes.nextDouble() * s.width, s.height * (0.15 + flashes.nextDouble() * 0.33));
      final double frecuencia = 0.35 + flashes.nextDouble() * 0.9, fase = flashes.nextDouble();
      final double ciclo = (f.seg * frecuencia * (1 + 3 * f.bullicio) + fase) % 1;
      if (ciclo > 0.05 + 0.05 * f.bullicio) continue;
      final double a = 1 - ciclo / (0.05 + 0.05 * f.bullicio);
      canvas.drawCircle(p + par, 7, Paint()..color = Colors.white.withValues(alpha: 0.18 * a));
      canvas.drawCircle(p + par, 1.6, Paint()..color = Colors.white.withValues(alpha: 0.9 * a));
    }
  }

  Offset _vertice(int i) {
    final double a = (22.5 + 45 * i) * _rad;
    return Offset(cos(a) * _radioLona, sin(a) * _radioLona * _aplaste);
  }

  void _lona(Canvas canvas) {
    final List<Offset> v = [for (int i = 0; i < 8; i++) _vertice(i)];
    // El canto de la plataforma, delante.
    final Path canto = Path()..moveTo(v[0].dx, v[0].dy);
    for (final i in [1, 2, 3]) {
      canto.lineTo(v[i].dx, v[i].dy);
    }
    for (final i in [3, 2, 1, 0]) {
      canto.lineTo(v[i].dx, v[i].dy + 0.1);
    }
    canto.close();
    canvas.drawPath(canto, Paint()..color = AppColors.bg);
    canvas.drawPath(Path()..addPolygon(v, true), Paint()..color = AppColors.card);
    // La luz del foco en el centro.
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 2.6, height: 0.62),
      Paint()
        ..color = Marca.oroClaro.withValues(alpha: 0.07)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.18),
    );
    // El logo de la lona.
    canvas.save();
    canvas.scale(1, _aplaste);
    for (final (double radio, double alfa) in const [(0.44, 0.22), (0.52, 0.12)]) {
      canvas.drawPath(
        Marca.octogono(Offset.zero, radio),
        Paint()
          ..color = Marca.oro.withValues(alpha: alfa)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.03,
      );
    }
    canvas.restore();
    // El borde acolchado de delante.
    canvas.drawPoints(
      PointMode.polygon,
      [v[0], v[1], v[2], v[3]],
      Paint()
        ..color = AppColors.borderStrong
        ..strokeWidth = 0.035
        ..strokeCap = StrokeCap.round,
    );
  }

  void _reja(Canvas canvas) {
    // De la esquina de delante a la izquierda, por detrás, a la de la derecha.
    final List<Offset> abajo = [for (final i in [3, 4, 5, 6, 7, 0]) _vertice(i)];
    final List<Offset> arriba = [for (final p in abajo) p - const Offset(0, _altoReja)];
    final Path panel = Path()..addPolygon([...abajo, ...arriba.reversed], true);
    canvas.drawPath(panel, Paint()..color = Colors.black.withValues(alpha: 0.22));
    canvas.save();
    canvas.clipPath(panel);
    final Paint malla = Paint()
      ..color = AppColors.silver.withValues(alpha: 0.09)
      ..strokeWidth = 0.006;
    for (double d = -3.2; d < 3.2; d += 0.07) {
      canvas.drawLine(Offset(d, -1.6), Offset(d + 1.8, 0.4), malla);
      canvas.drawLine(Offset(d, -1.6), Offset(d - 1.8, 0.4), malla);
    }
    canvas.restore();
    final Paint poste = Paint()
      ..color = AppColors.cardHigh
      ..strokeWidth = 0.045;
    for (int i = 0; i < abajo.length; i++) {
      canvas.drawLine(abajo[i], arriba[i], poste);
    }
    canvas.drawPoints(
      PointMode.polygon,
      arriba,
      Paint()
        ..color = AppColors.cageRed.withValues(alpha: 0.85)
        ..strokeWidth = 0.055
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  // ── Los luchadores ──

  void _sombra(Canvas canvas, _Huesos h) {
    final double alto = -h.cadera.dy;
    final double fuerza = (1 - ((alto - 0.5).clamp(0.0, 0.6) / 0.6)) * 0.55;
    final double ancho = max(0.4, h.derecha - h.izquierda + 0.12);
    canvas.drawOval(
      Rect.fromCenter(center: Offset((h.izquierda + h.derecha) / 2, 0), width: ancho, height: 0.08),
      Paint()
        ..color = Colors.black.withValues(alpha: fuerza)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.025),
    );
  }

  /// Un hueso: una cápsula que se estrecha de [wa] a [wb].
  static void _hueso(Canvas c, Offset a, Offset b, double wa, double wb, Paint p) {
    final Offset d = b - a;
    final double l = d.distance;
    if (l < 1e-6) {
      c.drawCircle(a, max(wa, wb) / 2, p);
      return;
    }
    final Offset n = Offset(-d.dy / l, d.dx / l);
    c.drawPath(
      Path()
        ..moveTo(a.dx + n.dx * wa / 2, a.dy + n.dy * wa / 2)
        ..lineTo(b.dx + n.dx * wb / 2, b.dy + n.dy * wb / 2)
        ..lineTo(b.dx - n.dx * wb / 2, b.dy - n.dy * wb / 2)
        ..lineTo(a.dx - n.dx * wa / 2, a.dy - n.dy * wa / 2)
        ..close(),
      p,
    );
    c.drawCircle(a, wa / 2, p);
    c.drawCircle(b, wb / 2, p);
  }

  /// Un luchador, por capas: lo de lejos, el tronco y la cabeza, lo de cerca.
  /// Cada brazo y cada pierna es una cadena: primero el contorno entero y
  /// luego el relleno, para que no se vean las juntas. Con [soloBrazo], solo
  /// el brazo de delante (el que pasa por encima del otro); con [soloCabeza],
  /// solo la cabeza (la que asoma atrapada entre las piernas del otro).
  void _luchador(Canvas c, _Huesos h, _Aspecto a, {bool soloBrazo = false, bool soloCabeza = false}) {
    const double o = 0.016;
    final Paint contorno = Paint()..color = Marca.tinta;
    final Paint relleno = Paint();
    void cadena(List<(Offset, Offset, double, double, Color)> huesos, {Offset? guante, Color? colorGuante}) {
      for (final (p, q, wa, wb, _) in huesos) {
        _hueso(c, p, q, wa + o * 2, wb + o * 2, contorno);
      }
      if (guante != null && a.guantes) c.drawCircle(guante, _rGuante + o, contorno);
      for (final (p, q, wa, wb, color) in huesos) {
        _hueso(c, p, q, wa, wb, relleno..color = color);
      }
      // Volumen: sombra abajo y brillo arriba, con la luz de los focos.
      for (final (p, q, wa, wb, color) in huesos) {
        _volumen(c, p, q, wa, wb, color);
      }
      if (guante != null && a.guantes) {
        c.drawCircle(guante, _rGuante, relleno..color = colorGuante!);
        c.drawCircle(guante + const Offset(-0.012, -0.016), _rGuante * 0.4,
            relleno..color = Colors.white.withValues(alpha: 0.32));
      }
    }

    void brazoDelante() => cadena([
          (h.hombro, h.codoD, 0.066, 0.058, a.cuerpo),
          (h.codoD, h.punoD, 0.058, 0.052, a.cuerpo),
        ], guante: h.punoD, colorGuante: a.guante);
    void cabeza() => _cabeza(c, h, a);
    if (soloBrazo) {
      brazoDelante();
      return;
    }
    if (soloCabeza) {
      cabeza();
      return;
    }
    final Offset cinturaT = Offset.lerp(h.cadera, h.rodillaT, 0.42)!;
    final Offset cinturaD = Offset.lerp(h.cadera, h.rodillaD, 0.42)!;
    // Detrás: la pierna y el brazo de lejos.
    cadena([
      (h.pieT, h.puntaT, 0.05, 0.036, a.lejos),
      (h.rodillaT, h.pieT, 0.072, 0.052, a.lejos),
      (h.cadera, h.rodillaT, 0.1, 0.076, a.lejos),
      (h.cadera, cinturaT, 0.118, 0.106, Color.lerp(a.calzon, Marca.tinta, 0.3)!),
    ]);
    cadena([
      (h.hombro, h.codoT, 0.064, 0.056, a.lejos),
      (h.codoT, h.punoT, 0.056, 0.05, a.lejos),
    ], guante: h.punoT, colorGuante: Color.lerp(a.guante, Marca.tinta, 0.3));
    // El tronco, con el calzón en la cintura.
    cadena([
      (h.cadera, h.cuello, 0.13, 0.155, a.cuerpo),
      (h.cadera, Offset.lerp(h.cadera, h.cuello, 0.2)!, 0.142, 0.138, a.calzon),
    ]);
    cabeza();
    // Delante: la pierna y el brazo que ve la cámara.
    cadena([
      (h.pieD, h.puntaD, 0.052, 0.038, a.cuerpo),
      (h.rodillaD, h.pieD, 0.074, 0.054, a.cuerpo),
      (h.cadera, h.rodillaD, 0.104, 0.078, a.cuerpo),
      (h.cadera, cinturaD, 0.122, 0.11, a.calzon),
    ]);
    brazoDelante();
  }

  /// La cabeza, con el pelo detrás para que se vea a dónde mira.
  void _cabeza(Canvas c, _Huesos h, _Aspecto a) {
    const double o = 0.016;
    final Paint relleno = Paint();
    c.drawCircle(h.cabeza, _rCabeza + o, Paint()..color = Marca.tinta);
    c.drawCircle(h.cabeza, _rCabeza, relleno..color = a.cuerpo);
    final double arriba = atan2(h.arribaCabeza.dy, h.arribaCabeza.dx);
    final double lado = h.mira >= 0 ? 1 : -1;
    c.drawArc(Rect.fromCircle(center: h.cabeza, radius: _rCabeza), arriba + 0.6 * lado, -2.7 * lado, true,
        relleno..color = a.pelo);
    c.drawCircle(h.cabeza + h.arribaCabeza * (_rCabeza * 0.2) + Offset(_rCabeza * 0.42 * lado, 0), _rCabeza * 0.26,
        relleno..color = Colors.white.withValues(alpha: 0.18));
  }

  /// La luz viene de los focos, arriba y un poco a la izquierda.
  static const Offset _luz = Offset(-0.33, -0.94);

  /// El volumen de un hueso: una franja de sombra por el lado de abajo y un
  /// brillo por el de la luz.
  static void _volumen(Canvas c, Offset a, Offset b, double wa, double wb, Color color) {
    final Offset d = b - a;
    final double l = d.distance;
    if (l < 1e-6) return;
    Offset n = Offset(-d.dy / l, d.dx / l);
    if (n.dx * _luz.dx + n.dy * _luz.dy < 0) n = -n;
    _hueso(c, a - n * (wa * 0.26), b - n * (wb * 0.26), wa * 0.44, wb * 0.44,
        Paint()..color = Colors.black.withValues(alpha: 0.18));
    _hueso(c, a + n * (wa * 0.25), b + n * (wb * 0.25), wa * 0.26, wb * 0.26,
        Paint()..color = Color.lerp(color, Colors.white, 0.55)!.withValues(alpha: 0.4));
  }

  /// El rastro de un puño o un pie rápido: una cinta que se afila hacia atrás.
  void _arco(Canvas c, List<Offset> p, Color color, double alfa) {
    final Color claro = Color.lerp(color, Colors.white, 0.6)!;
    for (int k = 0; k < p.length - 1; k++) {
      final double v = 1 - k / (p.length - 1);
      c.drawLine(
        p[k],
        p[k + 1],
        Paint()
          ..color = claro.withValues(alpha: 0.6 * alfa * v)
          ..strokeWidth = 0.01 + 0.055 * v
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// La llave apretando: un brillo rojo que late en lo que sufre, un aro que
  /// se llena con la presión y, cuando ya casi entra, rayas de dolor.
  void _apuro(Canvas c, Offset p, double v) {
    final double pulso = 0.5 + 0.5 * sin(f.seg * 2 * pi * (1.5 + 3 * v));
    final double brillo = 0.06 + 0.07 * v + 0.025 * pulso;
    c.drawCircle(
      p,
      brillo,
      Paint()
        ..shader = RadialGradient(colors: [
          Marca.fuego.withValues(alpha: (0.5 + 0.25 * pulso) * v.clamp(0.3, 1.0)),
          Marca.fuego.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: p, radius: brillo)),
    );
    const double radio = 0.13;
    c.drawCircle(
      p,
      radio,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.016
        ..color = Marca.tinta.withValues(alpha: 0.6),
    );
    c.drawArc(
      Rect.fromCircle(center: p, radius: radio),
      -pi / 2,
      2 * pi * v,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.022
        ..strokeCap = StrokeCap.round
        ..color = Color.lerp(Marca.oro, Marca.fuego, v)!,
    );
    if (v > 0.55) {
      final Paint raya = Paint()
        ..color = Marca.fuego.withValues(alpha: ((v - 0.55) / 0.45).clamp(0.0, 1.0))
        ..strokeWidth = 0.013
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 6; i++) {
        final double a = i * pi / 3 + 0.3;
        final Offset d = Offset(cos(a), sin(a));
        c.drawLine(p + d * (0.165 + 0.01 * pulso), p + d * (0.2 + 0.035 * pulso), raya);
      }
    }
  }

  /// El fantasma de un instante antes: solo los brazos y las piernas.
  void _estela(Canvas c, _Huesos h, Color color, double alfa) {
    final Paint p = Paint()..color = color.withValues(alpha: alfa);
    _hueso(c, h.hombro, h.codoD, 0.06, 0.055, p);
    _hueso(c, h.codoD, h.punoD, 0.055, 0.09, p);
    _hueso(c, h.hombro, h.codoT, 0.06, 0.055, p);
    _hueso(c, h.codoT, h.punoT, 0.055, 0.09, p);
    _hueso(c, h.cadera, h.rodillaT, 0.09, 0.07, p);
    _hueso(c, h.rodillaT, h.pieT, 0.07, 0.06, p);
  }

  // ── Los efectos ──

  void _impacto(Canvas c, _Efecto e) {
    final double k = e.edad, vivo = 1 - k;
    final double entra = Curves.easeOutCubic.transform((k * 3).clamp(0.0, 1.0));
    final Random r = Random(e.semilla);
    // La estrella del golpe, como en los tebeos.
    final double fuera = (0.09 + 0.2 * e.fuerza) * entra, dentro = fuera * 0.42;
    final double giro = r.nextDouble() * pi;
    final Path estrella = Path();
    for (int i = 0; i < 20; i++) {
      final double ang = giro + i * pi / 10;
      final double radio = i.isEven ? fuera * (0.75 + 0.25 * r.nextDouble()) : dentro;
      final Offset q = e.donde + Offset(cos(ang) * radio, sin(ang) * radio);
      i == 0 ? estrella.moveTo(q.dx, q.dy) : estrella.lineTo(q.dx, q.dy);
    }
    estrella.close();
    final double brillo = pow(vivo, 1.6).toDouble();
    c.drawPath(estrella, Paint()..color = Marca.oro.withValues(alpha: 0.85 * brillo));
    c.drawCircle(e.donde, dentro * 0.9, Paint()..color = AppColors.chalk.withValues(alpha: brillo));
    // La onda.
    c.drawCircle(
      e.donde,
      (0.06 + 0.42 * e.fuerza) * Curves.easeOut.transform(k),
      Paint()
        ..color = AppColors.chalk.withValues(alpha: 0.75 * vivo)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.022 * vivo + 0.002,
    );
    // Chispas y sudor.
    final int cuantas = 6 + (8 * e.fuerza).round();
    for (int i = 0; i < cuantas; i++) {
      final double ang = r.nextDouble() * 2 * pi;
      final double vel = (0.35 + r.nextDouble() * 0.6) * (0.5 + e.fuerza);
      final Offset dir = Offset(cos(ang), sin(ang));
      final Offset p = e.donde + dir * vel * Curves.easeOut.transform(k) * 0.6 + Offset(0, 0.25 * k * k);
      c.drawLine(
        p - dir * 0.045 * vivo,
        p,
        Paint()
          ..color = (i.isEven ? Marca.oroClaro : Marca.brasa).withValues(alpha: vivo)
          ..strokeWidth = 0.014
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _polvo(Canvas c, _Efecto e) {
    final double k = e.edad, vivo = 1 - k;
    final double sale = Curves.easeOutCubic.transform(k);
    c.drawOval(
      Rect.fromCenter(center: e.donde, width: 0.25 + 1.0 * e.fuerza * sale, height: 0.05 + 0.08 * sale),
      Paint()
        ..color = AppColors.silver.withValues(alpha: 0.32 * vivo)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.03),
    );
    final Random r = Random(e.semilla);
    for (int i = 0; i < 12; i++) {
      final double lado = r.nextBool() ? 1 : -1;
      final Offset p = e.donde +
          Offset(lado * (0.1 + r.nextDouble() * 0.5) * sale * e.fuerza, -(0.04 + r.nextDouble() * 0.22) * sale);
      c.drawCircle(p, 0.012 + 0.012 * r.nextDouble(), Paint()..color = AppColors.silver.withValues(alpha: 0.45 * vivo));
    }
    // El golpe seco contra la lona: una raya que se abre.
    c.drawLine(
      e.donde - Offset(0.3 * e.fuerza * sale, 0),
      e.donde + Offset(0.3 * e.fuerza * sale, 0),
      Paint()
        ..color = AppColors.chalk.withValues(alpha: 0.5 * vivo)
        ..strokeWidth = 0.012,
    );
  }

  void _confeti(Canvas canvas, Size s) {
    final Random r = Random(3);
    final List<Color> colores = [Marca.oro, Marca.oroClaro, f.colorConfeti, Marca.brasa];
    final Paint p = Paint();
    for (int i = 0; i < 70; i++) {
      final double x0 = r.nextDouble() * s.width, y0 = -10 - r.nextDouble() * s.height * 0.7;
      final double cae = s.height * (0.28 + r.nextDouble() * 0.3);
      final double vaiven = 8 + r.nextDouble() * 14, giro = 2 + r.nextDouble() * 5, fase = r.nextDouble() * 6;
      final double y = y0 + f.confeti * cae;
      if (y > s.height + 10) continue;
      final double x = x0 + sin(f.confeti * 3 + fase) * vaiven;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(fase + f.confeti * giro);
      // Gira sobre sí mismo: se estrecha y se ensancha.
      canvas.scale(1, cos(f.confeti * giro * 1.3 + fase).abs() * 0.8 + 0.2);
      p.color = colores[i % colores.length];
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 7, height: 3.5), p);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Escena o) => true;
}
