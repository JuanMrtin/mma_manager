// El 2D de los deportes que no son MMA: el mismo dibujo que el resumen de la
// carrera (copiado de la rama online, con sus variantes), con la ropa de cada
// disciplina, su tapiz o su ring y un movimiento por cada técnica.
// El original del resumen (lib/widgets/resumen_animado.dart) no se toca.
//
// ignore_for_file: unused_element, unused_element_parameter, unused_field, dead_code, unnecessary_non_null_assertion, unused_local_variable
library;

import 'dart:async';
import 'dart:math';
import 'dart:typed_data' show Uint16List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../aspecto.dart';
import '../cicatrices.dart';
import '../disciplinas.dart' hide Accion;
import '../fight_engine.dart' show FightEngine, FightState, Tactic;
import '../firma.dart';
import '../lesion_pelea.dart' show ZonaLesionPelea;
import '../momentos.dart';
import '../recintos.dart';
import '../sfx_service.dart';
import '../tatami.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../widgets/tx.dart';

part 'borde.dart';
part 'coreografia.dart';
part 'gestos.dart';
part 'medidas.dart';
part 'guion_minuto.dart';
part 'variantes.dart';
part 'tipos.dart';
part 'pelea_tatami.dart';

/// Dónde se ve lo que pasa: la jaula de siempre o un ring con sus cuerdas
/// (boxeo, kickboxing, muay thai...). Los deportes que no son ni una cosa ni la
/// otra (judo, lucha, jiu-jitsu, kárate...) no llevan vídeos: van por texto.
/// Lo que se está viendo ahora. Lo pone la pantalla del combate.
LugarDelVideo _lugarDelOnline = LugarDelVideo.tapiz;

/// Y dónde se celebra, según la promotora. También lo pone la pantalla.
Recinto _recinto = Recinto.deSiempre;

enum LugarDelVideo {
  jaula,

  /// Colchoneta: judo, lucha, jiu-jitsu, kárate...
  tapiz,

  /// Un ring y guantes de boxeo.
  ring,

  /// Un ring y las manos vendadas, sin guantes: boxeo sin guantes y lethwei.
  ringSinGuantes;

  bool get esRing => this == ring || this == ringSinGuantes;

  /// El de cada deporte; null es MMA.
  static LugarDelVideo de(Deporte? d) => switch (d) {
        null => jaula,
        Deporte.sinGuantes || Deporte.lethwei => ringSinGuantes,
        Deporte.callejera => jaula,
        _ => ring,
      };
}

// ═══════════════════════════════════════════════════════════════════════════
// El cuerpo
// ═══════════════════════════════════════════════════════════════════════════
//
// Todo se mide en alturas de luchador: de pie mide 1. El suelo es y = 0 y
// hacia arriba es negativo, como en la pantalla.

const double _rad = pi / 180;
const double _lMuslo = 0.25, _lEspinilla = 0.25, _lTronco = 0.30, _lCuello = 0.035, _rCabeza = 0.074;
const double _lBrazo = 0.16, _lAntebrazo = 0.15, _lPie = 0.065;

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
    this.patas,
    this.peso = 0,
  });

  /// Al darse la vuelta de rodillas o tumbado, las piernas no cambian de sitio
  /// de un fotograma a otro: dónde estaban (desde la cadera) y cuánto pesa
  /// todavía, de 1 a 0.
  final List<Offset>? patas;
  final double peso;

  _Postura conPatas(List<Offset>? patas, double peso) => _Postura(
      x: x, y: y, mira: mira, tronco: tronco, cabeza: cabeza,
      hD: hD, cD: cD, hT: hT, cT: cT, mD: mD, rD: rD, mT: mT, rT: rT,
      patas: patas, peso: peso);

  double get alto => y ?? max(_pierna(mD, rD), _pierna(mT, rT));
  static double _pierna(double m, double r) => _lMuslo * cos(m * _rad) + _lEspinilla * cos(r * _rad);

  _Postura en(double x, [double mira = 1]) => _Postura(
      x: x, y: y, mira: mira, tronco: tronco, cabeza: cabeza,
      hD: hD, cD: cD, hT: hT, cT: cT, mD: mD, rD: rD, mT: mT, rT: rT,
      patas: patas, peso: peso);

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
          mD: mD ?? this.mD, rD: rD ?? this.rD, mT: mT ?? this.mT, rT: rT ?? this.rT,
          patas: patas, peso: peso);

  /// La escena al revés: cuando el que actúa es el rival, actúa desde la derecha.
  _Postura espejo() => _Postura(
      x: -x, y: y, mira: -mira, tronco: tronco, cabeza: cabeza,
      hD: hD, cD: cD, hT: hT, cT: cT, mD: mD, rD: rD, mT: mT, rT: rT,
      patas: patas == null ? null : [for (final o in patas!) Offset(-o.dx, o.dy)], peso: peso);

  static _Postura lerp(_Postura a, _Postura b, double f) {
    double l(double p, double q) => p + (q - p) * f;
    // De pie, quien se gira pasa por «de frente». Abajo no: un cuerpo tumbado
    // que cambiaba de lado se plegaba sobre sí mismo.
    if (a.mira * b.mira < 0 && (a.alto < _altoDeAbajo || b.alto < _altoDeAbajo)) {
      final _Postura m = lerp(a, b.alOtroLado().cercaDe(a), f);
      return f < 0.5 ? m : m.alOtroLado();
    }
    return _Postura(
      x: l(a.x, b.x), y: l(a.alto, b.alto), mira: l(a.mira, b.mira),
      tronco: l(a.tronco, b.tronco), cabeza: l(a.cabeza, b.cabeza),
      hD: l(a.hD, b.hD), cD: l(a.cD, b.cD), hT: l(a.hT, b.hT), cT: l(a.cT, b.cT),
      mD: l(a.mD, b.mD), rD: l(a.rD, b.rD), mT: l(a.mT, b.mT), rT: l(a.rT, b.rT),
    );
  }

  /// La misma silueta mirando al otro lado.
  _Postura alOtroLado() => _Postura(
      x: x, y: y, mira: -mira, tronco: -tronco, cabeza: -cabeza,
      hD: -hD, cD: -cD, hT: -hT, cT: -cT, mD: -mD, rD: -rD, mT: -mT, rT: -rT);

  /// Los mismos ángulos, escritos por el camino corto desde [a].
  _Postura cercaDe(_Postura a) {
    double c(double v, double de) => (v - de).abs() > _giroLargo ? v - 360 * ((v - de) / 360).roundToDouble() : v;
    return _Postura(
        x: x, y: y, mira: mira, tronco: c(tronco, a.tronco), cabeza: c(cabeza, a.cabeza),
        hD: c(hD, a.hD), cD: c(cD, a.cD), hT: c(hT, a.hT), cT: c(cT, a.cT),
        mD: c(mD, a.mD), rD: c(rD, a.rD), mT: c(mT, a.mT), rT: c(rT, a.rT));
  }
}

/// A partir de aquí un giro va por el camino largo (media vuelta justa se deja).
const double _giroLargo = 210;

/// El giro más corto que da lo mismo que [grados].
double _giro(double grados) => grados - 360 * (grados / 360).roundToDouble();

/// Por debajo de esta altura de cadera se está abajo: sentado, de rodillas o
/// tumbado.
const double _altoDeAbajo = 0.36;

/// [a], apoyado en la lona en vez de atravesarla: el hueso gira sobre [de] sin
/// doblar nada más, hacia el lado al que iba.
Offset _apoyado(Offset de, Offset a, double largo) {
  if (a.dy <= 0.004) return a;
  final double lado = a.dx >= de.dx ? 1 : -1;
  return Offset(de.dx + lado * sqrt(max(0.0, largo * largo - de.dy * de.dy)), 0);
}

/// Lo mínimo que se dobla una rodilla: ni de pie va bloqueada.
const double _flexionMinima = 6;

/// La rodilla solo se dobla hacia delante. Si el muslo [m] y la espinilla [r]
/// la doblan hacia atrás (o la dejan bloqueada), la rodilla pasa al otro lado
/// de la línea cadera-pie: como muslo y espinilla miden lo mismo, basta con
/// repartir la flexión a los dos lados de esa línea, y el pie no se mueve.
(double, double) _rodillaNatural(double m, double r) {
  final double flexion = (m - r + 180) % 360 - 180;
  if (flexion >= _flexionMinima) return (m, r);
  final double linea = r + flexion / 2;
  final double mitad = max(flexion.abs(), _flexionMinima) / 2;
  return (linea + mitad, linea - mitad);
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
    // Nada atraviesa la lona: a medio camino entre dos posturas, los pies, las
    // manos o la cabeza se quedaban por debajo del suelo.
    Offset sobre(Offset o, [double margen = 0]) => o.dy > -margen ? Offset(o.dx, -margen) : o;
    final Offset cabeza = sobre(cuello + arribaCab * (_lCuello + _rCabeza), 0.05);
    final Offset codoD = sobre(hombro + abajo(p.hD) * _lBrazo), codoT = sobre(hombro + abajo(p.hT) * _lBrazo);
    final (double mD, double rD) = _rodillaNatural(p.mD, p.rD);
    final (double mT, double rT) = _rodillaNatural(p.mT, p.rT);
    // Primero la rodilla y desde ella el pie: si algo toca el suelo, se queda
    // apoyado y la pierna conserva su postura.
    final Offset rodD = _apoyado(cadera, cadera + abajo(mD) * _lMuslo, _lMuslo);
    final Offset rodT = _apoyado(cadera, cadera + abajo(mT) * _lMuslo, _lMuslo);
    final Offset pieD = _apoyado(rodD, rodD + abajo(rD) * _lEspinilla, _lEspinilla);
    final Offset pieT = _apoyado(rodT, rodT + abajo(rT) * _lEspinilla, _lEspinilla);
    // La punta sigue a la espinilla en el aire; con el pie en la lona y la
    // pierna de pie, se queda plana (el pie pisa, no se clava).
    Offset punta(Offset pie, double r) {
      final Offset alAire = abajo(r + 90) * _lPie;
      final double plano = r.abs() > 55 ? 0 : (1 - (-pie.dy / 0.07)).clamp(0.0, 1.0);
      return pie + Offset.lerp(alAire, Offset(p.mira >= 0 ? _lPie : -_lPie, 0), plano)!;
    }

    final List<Offset>? antes = p.patas;
    Offset gira(Offset o, int i) => antes == null ? o : sobre(Offset.lerp(o, cadera + antes[i], p.peso)!);
    return _Huesos(
      cadera, cuello, hombro, cabeza,
      codoD, sobre(codoD + abajo(p.cD) * _lAntebrazo),
      codoT, sobre(codoT + abajo(p.cT) * _lAntebrazo),
      gira(rodD, 0), gira(pieD, 1), gira(punta(pieD, rD), 2),
      gira(rodT, 3), gira(pieT, 4), gira(punta(pieT, rT), 5),
      arribaCab, p.mira,
    );
  }

  /// Los mismos huesos con algún extremo movido (por [_Toque]).
  _Huesos con({
    Offset? codoD,
    Offset? punoD,
    Offset? codoT,
    Offset? punoT,
    Offset? rodillaD,
    Offset? pieD,
    Offset? puntaD,
    Offset? rodillaT,
    Offset? pieT,
    Offset? puntaT,
  }) =>
      _Huesos(cadera, cuello, hombro, cabeza, codoD ?? this.codoD, punoD ?? this.punoD, codoT ?? this.codoT,
          punoT ?? this.punoT, rodillaD ?? this.rodillaD, pieD ?? this.pieD, puntaD ?? this.puntaD,
          rodillaT ?? this.rodillaT, pieT ?? this.pieT, puntaT ?? this.puntaT, arribaCabeza, mira);

  /// Los mismos con la cabeza en [centro], con lo alto hacia [arriba].
  _Huesos conCabeza(Offset centro, Offset arriba) => _Huesos(cadera, cuello, hombro, centro, codoD, punoD, codoT, punoT,
      rodillaD, pieD, puntaD, rodillaT, pieT, puntaT, arriba, mira);

  /// Hacia dónde mira la cara (perpendicular a lo alto de la cabeza).
  Offset get frente => Offset(-arribaCabeza.dy, arribaCabeza.dx) * (mira >= 0 ? 1 : -1);

  /// Hacia delante del tronco y hacia arriba por él.
  Offset get delanteTronco => _Escena._delante(cuello, cadera, mira);
  Offset get ejeTronco {
    final Offset e = cuello - cadera;
    return e.distance < 1e-6 ? const Offset(0, -1) : e / e.distance;
  }

  Offset parte(_Parte q) => switch (q) {
        _Parte.manoD => punoD,
        _Parte.manoT => punoT,
        _Parte.pieD => pieD,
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

// ── El contacto ──
// Las posturas son ángulos: el puño llega "más o menos" a la cara. En el
// instante del golpe y mientras dura una llave, el extremo que toca se lleva
// a su sitio de verdad con cinemática inversa de dos huesos (hombro, codo y
// puño; cadera, rodilla y pie), sin cambiar lo que miden los huesos.

Offset _girar(Offset v, double a) => Offset(v.dx * cos(a) - v.dy * sin(a), v.dx * sin(a) + v.dy * cos(a));

/// La diferencia entre dos ángulos (radianes), entre -pi y pi.
double _difAngulo(double a, double b) {
  double d = (b - a) % (2 * pi);
  if (d > pi) d -= 2 * pi;
  return d;
}

/// La articulación de en medio y el extremo para que el extremo llegue a
/// [objetivo] (o lo más cerca que dé el brazo), doblando hacia el mismo lado
/// que ahora.
(Offset, Offset) _dosHuesos(Offset raiz, Offset medio, Offset fin, Offset objetivo, double l1, double l2) {
  final Offset d = objetivo - raiz;
  final double dist = d.distance;
  if (dist < 1e-5) return (medio, fin);
  final Offset u = d / dist;
  final double l = dist.clamp((l1 - l2).abs() + 1e-4, (l1 + l2) * 0.999);
  final double a = (l1 * l1 + l * l - l2 * l2) / (2 * l);
  final double alto = sqrt(max(0.0, l1 * l1 - a * a));
  final Offset n = Offset(-u.dy, u.dx);
  final Offset antes = fin - raiz, codo = medio - raiz;
  final double cruz = antes.dx * codo.dy - antes.dy * codo.dx;
  final Offset nuevo = raiz + u * a + n * (alto * (cruz >= 0 ? 1 : -1));
  return (nuevo, raiz + u * l);
}

/// Dónde se toca a alguien.
enum _Blanco { cara, menton, nuca, garganta, pecho, higado, muslo, munecaD, antebrazoD, brazoD }

Offset _punto(_Huesos h, _Blanco b) {
  final Offset fr = h.frente, arriba = h.arribaCabeza;
  final Offset eje = h.cuello - h.cadera, fT = h.delanteTronco;
  Offset muneca() {
    final Offset d = h.punoD - h.codoD;
    return h.punoD - (d.distance < 1e-6 ? Offset.zero : d / d.distance * 0.034);
  }

  return switch (b) {
    _Blanco.cara => h.cabeza + fr * 0.07 - arriba * 0.012,
    _Blanco.menton => h.cabeza + fr * 0.05 - arriba * 0.088,
    _Blanco.nuca => h.cabeza - fr * 0.07 - arriba * 0.02,
    _Blanco.garganta => Offset.lerp(h.cuello, h.cabeza, 0.32)! + fr * 0.035,
    _Blanco.pecho => h.cadera + eje * 0.74 + fT * 0.07,
    _Blanco.higado => h.cadera + eje * 0.36 + fT * 0.06,
    _Blanco.muslo => Offset.lerp(h.cadera, h.rodillaD, 0.55)!,
    _Blanco.munecaD => muneca(),
    _Blanco.antebrazoD => Offset.lerp(h.codoD, h.punoD, 0.5)!,
    _Blanco.brazoD => Offset.lerp(h.hombro, h.codoD, 0.62)!,
  };
}

/// Lo que se agarra en una llave: con qué ([parte], del que actúa o del que
/// recibe) y a dónde ([blanco] del otro, o del mismo con [enSiMismo], para
/// cerrar las manos), con un [ajuste] hacia delante y hacia arriba del tronco
/// del que se agarra. Con [codo], primero el codo va a ese sitio y el
/// antebrazo sigue hacia el blanco: el brazo que rodea un cuello. Con
/// [encima], el guante se pinta por encima de lo que agarra.
class _Agarre {
  final bool delActor, enSiMismo, encima;
  final _Parte parte;
  final _Blanco blanco;
  final Offset ajuste;
  final _Blanco? codo;
  final Offset ajusteCodo;

  /// Si se suelta antes que la llave (la mano que luego golpea para rendirse).
  final double? suelta;
  const _Agarre(this.parte, this.blanco,
      {this.suelta,
      this.delActor = true,
      this.enSiMismo = false,
      this.encima = true,
      this.ajuste = Offset.zero,
      this.codo,
      this.ajusteCodo = Offset.zero});
}

/// Las agarradas de una llave y cuándo duran (con su entrada y su salida).
class _Agarres {
  final double desde, hasta;
  final List<_Agarre> lista;
  /// Las del suelo: la mano que va a pegar se suelta antes.
  final bool cede;
  const _Agarres(this.desde, this.hasta, this.lista, {this.cede = false});

  double peso(double t) {
    const double borde = 0.035;
    // Las que vienen del minuto anterior o siguen en el que viene no se
    // sueltan en el corte: si no, las manos se quedan en el aire.
    final bool venia = desde <= 0, sigue = hasta >= 1;
    if ((t <= desde && !venia) || (t >= hasta && !sigue)) return 0;
    final double entra = venia ? 1 : (t - desde) / borde, sale = sigue ? 1 : (hasta - t) / borde;
    return Curves.easeInOut.transform(min(1.0, max(0.0, min(entra, sale))));
  }
}

extension _Toque on _Huesos {
  /// Lleva el extremo [parte] hacia [objetivo] con [peso] (0-1).
  _Huesos llevar(_Parte parte, Offset objetivo, double peso) {
    if (peso <= 0) return this;
    switch (parte) {
      case _Parte.manoD:
        final (Offset c, Offset p) =
            _dosHuesos(hombro, codoD, punoD, Offset.lerp(punoD, objetivo, peso)!, _lBrazo, _lAntebrazo);
        return con(codoD: c, punoD: p);
      case _Parte.manoT:
        final (Offset c, Offset p) =
            _dosHuesos(hombro, codoT, punoT, Offset.lerp(punoT, objetivo, peso)!, _lBrazo, _lAntebrazo);
        return con(codoT: c, punoT: p);
      case _Parte.pieD:
        final (Offset r, Offset p) =
            _dosHuesos(cadera, rodillaD, pieD, Offset.lerp(pieD, objetivo, peso)!, _lMuslo, _lEspinilla);
        final double giro = _difAngulo(atan2((pieD - rodillaD).dy, (pieD - rodillaD).dx), atan2((p - r).dy, (p - r).dx));
        return con(rodillaD: r, pieD: p, puntaD: p + _girar(puntaD - pieD, giro));
      case _Parte.pieT:
        final (Offset r, Offset p) =
            _dosHuesos(cadera, rodillaT, pieT, Offset.lerp(pieT, objetivo, peso)!, _lMuslo, _lEspinilla);
        final double giro = _difAngulo(atan2((pieT - rodillaT).dy, (pieT - rodillaT).dx), atan2((p - r).dy, (p - r).dx));
        return con(rodillaT: r, pieT: p, puntaT: p + _girar(puntaT - pieT, giro));
      case _Parte.rodillaT:
        final double giro = _difAngulo(atan2((rodillaT - cadera).dy, (rodillaT - cadera).dx),
                atan2((objetivo - cadera).dy, (objetivo - cadera).dx)) *
            peso;
        final Offset r = cadera + _girar(rodillaT - cadera, giro), p = r + _girar(pieT - rodillaT, giro);
        return con(rodillaT: r, pieT: p, puntaT: p + _girar(puntaT - pieT, giro));
      case _Parte.codoT:
        final double giro = _difAngulo(atan2((codoT - hombro).dy, (codoT - hombro).dx),
                atan2((objetivo - hombro).dy, (objetivo - hombro).dx)) *
            peso;
        final Offset c = hombro + _girar(codoT - hombro, giro);
        return con(codoT: c, punoT: c + _girar(punoT - codoT, giro));
      default:
        return this;
    }
  }

  /// Si lo que pega no llega desde donde está, el cuerpo entra: la cadera y
  /// lo de arriba avanzan, y los pies que apoyan se quedan donde pisan.
  _Huesos entrar(_Parte parte, Offset objetivo, double peso) {
    if (peso <= 0) return this;
    final (Offset raiz, double alcance) = switch (parte) {
      _Parte.manoD || _Parte.manoT => (hombro, (_lBrazo + _lAntebrazo) * 0.98),
      _Parte.codoT => (hombro, _lBrazo * 1.02),
      _Parte.pieD || _Parte.pieT => (cadera, (_lMuslo + _lEspinilla) * 0.98),
      _Parte.rodillaT => (cadera, _lMuslo * 1.02),
      _ => (cadera, double.infinity),
    };
    final Offset d = objetivo - raiz;
    if (d.distance <= alcance) return this;
    // Lo que falta a lo largo de la lona (la altura la pone el brazo).
    final double alto = d.dy.abs();
    final double llega = alto >= alcance ? 0 : sqrt(alcance * alcance - alto * alto);
    final double falta = (d.dx.abs() - llega).clamp(0.0, 0.4);
    // Y a uno en la lona, con el brazo o el codo, además se vuelca sobre él.
    final bool brazo = parte == _Parte.manoD || parte == _Parte.manoT || parte == _Parte.codoT;
    final double baja = brazo && d.dy > alcance ? (d.dy - alcance).clamp(0.0, 0.18) * peso : 0;
    if (falta <= 0 && baja <= 0) return this;
    final Offset paso = Offset(d.dx.sign * falta * peso, 0), abajo = paso + Offset(0, baja);
    _Huesos h = _Huesos(
        cadera + paso,
        cuello + abajo,
        hombro + abajo,
        cabeza + abajo,
        codoD + abajo,
        punoD + abajo,
        codoT + abajo,
        punoT + abajo,
        rodillaD + paso,
        pieD + paso,
        puntaD + paso,
        rodillaT + paso,
        pieT + paso,
        puntaT + paso,
        arribaCabeza,
        mira);
    // El pie que pisa no resbala.
    if (parte != _Parte.pieD && pieD.dy > -0.06) h = h.llevar(_Parte.pieD, pieD, 1);
    if (parte != _Parte.pieT && parte != _Parte.rodillaT && pieT.dy > -0.06) h = h.llevar(_Parte.pieT, pieT, 1);
    return h;
  }

  /// El brazo que rodea: el codo va a [codo] y el antebrazo apunta a [mano].
  _Huesos rodear(bool delante, Offset codo, Offset mano, double peso) {
    if (peso <= 0) return this;
    final Offset c0 = delante ? codoD : codoT, p0 = delante ? punoD : punoT;
    final Offset haciaCodo = Offset.lerp(c0, codo, peso)! - hombro;
    final Offset c = hombro + haciaCodo / max(haciaCodo.distance, 1e-6) * _lBrazo;
    final Offset haciaMano = Offset.lerp(p0, mano, peso)! - c;
    final Offset p = c + haciaMano / max(haciaMano.distance, 1e-6) * _lAntebrazo;
    return delante ? con(codoD: c, punoD: p) : con(codoT: c, punoT: p);
  }
}

/// El radio de lo que pega, para que toque con la superficie y no se meta dentro.
double _radioDe(_Parte p) => switch (p) {
      _Parte.manoD || _Parte.manoT => 0.042,
      _Parte.rodillaT => 0.042,
      _Parte.codoT => 0.034,
      _Parte.pieT || _Parte.pieD => 0.03,
      _ => 0.03,
    };

/// Cuánto toca un golpe en [t]: entra antes del impacto, se queda un instante
/// y se suelta (el guion ya lleva el puño de vuelta).
double _pesoDelGolpe(double t, double t0, [double k = 1]) {
  final double antes = 0.05 * k, queda = 0.012 * k, despues = 0.045 * k;
  if (t <= t0 - antes || t >= t0 + queda + despues) return 0;
  if (t < t0) return Curves.easeIn.transform((t - (t0 - antes)) / antes);
  if (t <= t0 + queda) return 1;
  return 1 - Curves.easeOut.transform((t - t0 - queda) / despues);
}

/// Las partes que pegan.
const Set<_Parte> _pegan = {_Parte.manoD, _Parte.manoT, _Parte.pieT, _Parte.rodillaT, _Parte.codoT};

/// El sitio del cuerpo de [h] que queda más cerca de [p] (cabeza, pecho,
/// hígado o muslo) y el punto de su superficie de cara a [p].
Offset _dondeToca(_Huesos h, Offset p, double radio) {
  final Offset eje = h.cuello - h.cadera;
  final List<(Offset, double)> sitios = [
    (h.cabeza + h.frente * 0.01, 0.078),
    (h.cadera + eje * 0.74, 0.085),
    (h.cadera + eje * 0.36, 0.08),
    (Offset.lerp(h.cadera, h.rodillaD, 0.55)!, 0.06),
  ];
  (Offset, double) mejor = sitios.first;
  double menos = double.infinity;
  for (final s in sitios) {
    final double d = (s.$1 - p).distance - s.$2;
    if (d < menos) {
      menos = d;
      mejor = s;
    }
  }
  final Offset hacia = p - mejor.$1;
  final Offset u = hacia.distance < 1e-6 ? h.frente : hacia / hacia.distance;
  return mejor.$1 + u * (mejor.$2 + radio);
}

/// Lo que le falta a algo de [radio] en [p] para tocar a [h]: 0 si ya toca.
double _huecoHasta(_Huesos h, Offset p, double radio) {
  final Offset sitio = _dondeToca(h, p, radio);
  final Offset eje = h.cuello - h.cadera;
  final List<(Offset, double)> sitios = [
    (h.cabeza + h.frente * 0.01, 0.078),
    (h.cadera + eje * 0.74, 0.085),
    (h.cadera + eje * 0.36, 0.08),
    (Offset.lerp(h.cadera, h.rodillaD, 0.55)!, 0.06),
  ];
  // Dentro del cuerpo también es tocar.
  for (final s in sitios) {
    if ((s.$1 - p).distance <= s.$2 + radio) return 0;
  }
  return (sitio - p).distance;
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
const _Postura _tocadoP = _Postura(tronco: -15, cabeza: -22, hD: 30, cD: 80, hT: -15, cT: 40, mD: 30, rD: 12, mT: -30, rT: -14);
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
/// Cayendo encima al derribar: rodillas en la lona y el pecho sobre el otro.
const _Postura _caeEncimaP =
    _Postura(y: 0.23, tronco: 62, cabeza: 30, hD: 36, cD: 48, hT: 56, cT: 66, mD: 46, rD: -88, mT: -18, rT: -82);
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
/// Celebrando en una cinemática: los brazos en V, para que la cara se vea y el
/// cinturón quede cogido por las dos puntas.
const _Postura _victoriaDeCine = _Postura(tronco: -3, cabeza: -8, hD: 148, cD: 168, hT: 212, cT: 194, mD: 12, rD: 0, mT: -12, rT: 0);
const _Postura _abatidoP = _Postura(tronco: 12, cabeza: 28, hD: 6, cD: 2, hT: -6, cT: 0, mD: 6, rD: 0, mT: -6, rT: 0);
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

// Mirando de cerca: un poco inclinado, las manos preparadas.
const _Postura _juezAtentoP = _Postura(tronco: 13, cabeza: -8, hD: 34, cD: 62, hT: 8, cT: 44, mD: 16, rD: -6, mT: -16, rT: -12);
// Con los del suelo: de pie, apenas inclinado, sin echárseles encima.
const _Postura _juezSueloP = _Postura(y: 0.46, tronco: 22, cabeza: -10, hD: 30, cD: 48, hT: 12, cT: 38, mD: 18, rD: -6, mT: -18, rT: -14);
// Metiéndose a parar: flexiona las piernas y adelanta las manos.
const _Postura _juezInclinadoP =
    _Postura(y: 0.42, tronco: 32, cabeza: -12, hD: 70, cD: 76, hT: 52, cT: 68, mD: 30, rD: -8, mT: -24, rT: -22);
// Lo que hace el que se ha hecho daño.
const _Postura _brazoHeridoP = _Postura(tronco: 18, cabeza: 24, hD: 8, cD: 24, hT: 44, cT: 112, mD: 14, rD: 4, mT: -12, rT: -8);
const _Postura _manosACaraP = _Postura(tronco: 16, cabeza: 26, hD: 52, cD: 172, hT: 40, cT: 176, mD: 14, rD: 6, mT: -12, rT: -10);
const _Postura _sentadoHeridoP =
    _Postura(y: 0.09, tronco: 42, cabeza: 30, hD: 72, cD: 58, hT: 60, cT: 46, mD: 112, rD: 40, mT: 88, rT: 72);
// Separando: un brazo hacia cada uno.
const _Postura _separaP = _Postura(tronco: 2, cabeza: 0, hD: 92, cD: 92, hT: -86, cT: -88, mD: 14, rD: 0, mT: -14, rT: 0);
// Señalando al que ha hecho la falta.
const _Postura _senalaP = _Postura(tronco: 8, cabeza: 6, hD: 88, cD: 90, hT: -6, cT: 12, mD: 10, rD: 0, mT: -10, rT: 0);

// Las llaves. El que la hace (a) y el que la sufre (r), sacadas con un
// visor de posturas por objetivos (dónde va cada mano y cada pie).
const _Postura _armbarP =
    _Postura(y: 0.1, tronco: -70, cabeza: 36, hD: 150, cD: 120, hT: 140, cT: 110, mD: 143, rD: -9, mT: 127, rT: 12);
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
  /// El brazo de atrás de cada uno pasa por detrás del otro (van agarrados).
  final bool detrasA, detrasB;

  /// El brazo de delante del de debajo, por encima: es el lado de la cámara.
  final bool abrazo;

  /// Quién rodea un cuello: de ese brazo solo se ve hasta el codo.
  final int? rodea;

  const _Clave(this.t, this.a, this.r,
      {this.arbitro,
      this.curva = Curves.easeInOut,
      this.capas = _Capas.normal,
      this.detrasA = false,
      this.detrasB = false,
      this.abrazo = false,
      this.rodea});
}

enum _Parte { manoD, manoT, pieD, pieT, rodillaT, codoT, cabeza, cadera }

/// Lo que sufre en una llave: el cuello, el codo o el hombro del que recibe.
enum _Junta { cuello, codo, hombro, rodilla, tobillo }

/// Un impacto: dónde (la parte del que pega, o la cadera del que cae a la
/// lona), con qué fuerza (0-1) y si levanta polvo.
class _Golpe {
  final double t;
  final _Parte parte;
  final double fuerza;
  final bool delActor;
  final bool suelo;
  /// Se lleva a tocar aunque sea con el pie delantero (una patada; los
  /// barridos, que van al tobillo, no lo llevan).
  final bool apunta;
  const _Golpe(this.t, this.parte, this.fuerza, {this.delActor = true, this.suelo = false, this.apunta = false});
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

  /// Lo que se agarra en la llave, y cuándo.
  final _Agarres? agarres;

  /// Las demás llaves del asalto.
  final List<_Agarres> masAgarres;

  /// Los ratos que van a cámara lenta.
  final List<(double, double)> lentos;

  /// Los rótulos de los grandes momentos: de cuándo a cuándo y qué dicen.
  final List<(double, double, String)> carteles;

  _Agarres? agarresEn(double t) {
    for (final _Agarres x in masAgarres) {
      if (x.peso(t) > 0) return x;
    }
    return agarres;
  }

  /// En la llave, el brazo de delante del que actúa rodea el cuello: por
  /// encima solo se ve hasta el codo; el antebrazo va por el otro lado.
  final bool soloHombro;

  /// Los golpes del que recibe también llegan a su sitio (un intercambio). En
  /// los demás, los suyos son gestos (tapear, empujar) y se quedan donde van.
  final bool losDosPegan;

  /// Una pelea entera: un tramo largo, con golpes muy seguidos. El contacto
  /// se mide en tiempo, no en parte del tramo.
  final bool enPelea;
  double get _corto => enPelea ? min(1.0, 3000 / ms) : 1;

  _Guion({
    this.enPelea = false,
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
    this.agarres,
    this.masAgarres = const [],
    this.soloHombro = false,
    this.losDosPegan = false,
    this.lentos = const [],
    this.carteles = const [],
  });

  /// Los dos, con lo que tocan en su sitio: el golpe en la superficie de la
  /// cara o del cuerpo, y las manos de la llave en lo que agarran.
  (_Huesos, _Huesos) tocar(double t, _Huesos actor, _Huesos receptor, (_Huesos, _Huesos) Function(double) crudo) {
    for (final _Golpe g in golpes) {
      if (g.suelo || !(g.apunta || _pegan.contains(g.parte))) continue;
      if (!g.delActor && !losDosPegan) continue;
      final double w = _pesoDelGolpe(t, g.t, _corto);
      if (w <= 0) continue;
      // El sitio se elige con cómo estaban al pegar, para que no salte.
      final (_Huesos a0, _Huesos r0) = crudo(g.t);
      if (!g.delActor) {
        final Offset donde = _dondeToca(a0, r0.parte(g.parte), _radioDe(g.parte));
        final Offset objetivo = donde + (actor.cabeza - a0.cabeza) * 0.5 + (actor.cadera - a0.cadera) * 0.5;
        receptor = receptor.entrar(g.parte, objetivo, w).llevar(g.parte, objetivo, w);
        continue;
      }
      final Offset donde = _dondeToca(r0, a0.parte(g.parte), _radioDe(g.parte));
      // Y se sigue al que recibe si se ha movido desde entonces.
      final Offset objetivo = donde + (receptor.cabeza - r0.cabeza) * 0.5 + (receptor.cadera - r0.cadera) * 0.5;
      actor = actor.entrar(g.parte, objetivo, w).llevar(g.parte, objetivo, w);
    }
    final _Agarres? ag = agarresEn(t);
    if (ag != null) {
      final double w = ag.peso(t);
      if (w > 0) {
        for (final _Agarre x in ag.lista) {
          final double? suelta = x.suelta;
          double wx = suelta == null ? w : min(w, ((suelta - t) / 0.035).clamp(0.0, 1.0));
          if (ag.cede) wx *= _libre(x, t);
          if (wx <= 0) continue;
          final _Huesos quien = x.delActor ? actor : receptor;
          final _Huesos otro = x.enSiMismo ? quien : (x.delActor ? receptor : actor);
          Offset sitio(_Blanco b, Offset ajuste) =>
              _punto(otro, b) + otro.delanteTronco * ajuste.dx + otro.ejeTronco * ajuste.dy;
          final _Blanco? codo = x.codo;
          final _Huesos nuevo = codo != null
              ? quien.rodear(x.parte == _Parte.manoD, sitio(codo, x.ajusteCodo), sitio(x.blanco, x.ajuste), wx)
              : quien.llevar(x.parte, sitio(x.blanco, x.ajuste), wx);
          if (x.delActor) {
            actor = nuevo;
          } else {
            receptor = nuevo;
          }
        }
      }
    }
    return (actor, receptor);
  }

  /// 0 si esa mano está pegando (o cargando el golpe), 1 si puede agarrar.
  double _libre(_Agarre x, double t) {
    double v = 1;
    for (final _Golpe g in golpes) {
      if (g.suelo || g.delActor != x.delActor) continue;
      if (g.parte != x.parte && !(g.parte == _Parte.codoT && x.parte == _Parte.manoT)) continue;
      v = min(v, (((t - g.t).abs() / (_corto * 0.1)) - 1).clamp(0.0, 1.0));
    }
    return v;
  }

  /// Los guantes que se pintan encima en [t] (del que actúa o no, y cuál).
  List<(bool, _Parte)> guantesEncima(double t) {
    final _Agarres? ag = agarresEn(t);
    if (ag == null || ag.peso(t) < 0.5) return const [];
    return [
      for (final x in ag.lista)
        if (x.encima && (x.suelta == null || t < x.suelta! - 0.02)) (x.delActor, x.parte),
    ];
  }

  /// El miembro de atrás del que actúa que pega ahora: se pinta delante para
  /// que se vea el golpe (0 ninguno, 1 el brazo, 2 la pierna).
  int atrasDelante(double t) {
    for (final _Golpe g in golpes) {
      if (!g.delActor || g.suelo || t < g.t - 0.1 * _corto || t > g.t + 0.08 * _corto) continue;
      if (g.parte == _Parte.manoT || g.parte == _Parte.codoT) return 1;
      if (g.parte == _Parte.pieT || g.parte == _Parte.rodillaT) return 2;
    }
    return 0;
  }

  /// El parón de cada golpe fuerte, en segundos: el golpe se queda clavado un
  /// instante, como en los juegos de lucha. La duración total no cambia: el
  /// resto corre un poco más.
  static const double _paron = 0.085;

  /// La repetición del golpe que acaba (solo en los finales): un poco antes y
  /// un poco después van a cámara lenta, al [_lento] de la velocidad.
  static const double _lento = 0.4, _antesLento = 0.022, _despuesLento = 0.045;

  List<double> get _paradas => [
        for (final g in golpes)
          if (g.fuerza >= 0.8 && !g.suelo) g.t,
      ]..sort();

  /// Los tramos a cámara lenta, en tiempo del guion.
  List<(double, double)> get ventanasLentas => [
        if (grande)
          for (final g in golpes)
            if (g.fuerza >= 1 && !g.suelo) (max(0.0, g.t - _antesLento), min(1.0, g.t + _despuesLento)),
      ];

  /// Cuánto se está en cámara lenta en [t] (0-1, con entrada y salida suaves).
  double lentoEn(double t) {
    double v = 0;
    for (final (double a, double b) in ventanasLentas) {
      const double borde = 0.012;
      v = max(v, min(((t - a + borde) / borde).clamp(0.0, 1.0), ((b + borde - t) / borde).clamp(0.0, 1.0)));
    }
    return v;
  }

  /// El reloj: tramos (tiempo de verdad, tiempo del guion) que avanzan en
  /// línea recta; un tramo con el guion quieto es un parón.
  late final List<(double, double)> _mapa = _hazMapa();

  List<(double, double)> _hazMapa() {
    final double fp = _paron * 1000 / ms;
    final List<double> paradas = _paradas;
    final List<(double, double)> lentas = ventanasLentas;
    final List<double> puntos = {
      1.0,
      for (final p in paradas) p,
      for (final (double a, double b) in lentas) ...[a, b],
    }.where((p) => p > 0 && p <= 1).toList()
      ..sort();
    final List<(double, double)> k = [(0, 0)];
    double crudo = 0, t = 0;
    for (final double p in puntos) {
      final double medio = (t + p) / 2;
      final bool lento = lentas.any((v) => medio > v.$1 && medio < v.$2);
      crudo += (p - t) * (lento ? 1 / _lento : 1);
      t = p;
      k.add((crudo, t));
      if (paradas.contains(p)) {
        crudo += fp;
        k.add((crudo, t));
      }
    }
    return [for (final (double c, double tt) in k) (c / crudo, tt)];
  }

  /// Del tiempo de verdad (0-1) al del guion.
  double tDe(double real) {
    final List<(double, double)> m = _mapa;
    if (real <= 0) return 0;
    for (int i = 0; i < m.length - 1; i++) {
      final (double r0, double t0) = m[i];
      final (double r1, double t1) = m[i + 1];
      if (real <= r1) return r1 - r0 < 1e-9 ? t1 : t0 + (t1 - t0) * (real - r0) / (r1 - r0);
    }
    return 1;
  }

  /// Del tiempo del guion al de verdad (en un parón, su principio).
  double realDe(double t) {
    final List<(double, double)> m = _mapa;
    if (t <= 0) return 0;
    for (int i = 0; i < m.length - 1; i++) {
      final (double r0, double t0) = m[i];
      final (double r1, double t1) = m[i + 1];
      if (t <= t1 && t1 > t0) return r0 + (r1 - r0) * (t - t0) / (t1 - t0);
    }
    return 1;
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
  _Capas capasEn(double t) => cercanaEn(t).capas;

  _Clave cercanaEn(double t) {
    _Clave mejor = claves.first;
    for (final k in claves) {
      if ((k.t - t).abs() < (mejor.t - t).abs()) mejor = k;
    }
    return mejor;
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

// ═══════════════════════════════════════════════════════════════════════════
// El movimiento
// ═══════════════════════════════════════════════════════════════════════════
//
// Las claves dicen a dónde va cada hueso; el cuerpo llega como llega un cuerpo.
// Lo que se usa en los juegos para que una animación por claves no parezca de
// muñeco, hecho a mano aquí:
//
//  - Cada ángulo va colgado de un muelle amortiguado (segundo orden): el tronco
//    y los brazos llegan con un poco de inercia y se pasan un pelo; la cabeza,
//    más suelta, latiguea. El muelle mira un poco por delante de la clave para
//    que el puño llegue a tiempo al golpe.
//  - Los golpes empujan: cada impacto da un tirón (velocidad) a la cabeza, al
//    tronco y a los brazos del que lo recibe, encima de su postura. Es la
//    reacción física de los juegos de lucha, sin muñeco de trapo.
//  - Los pies pisan: de pie, cada pie se queda clavado en la lona hasta que el
//    cuerpo se aleja y entonces da un paso (con su arco), y la pierna se
//    resuelve con cinemática inversa de dos huesos. Se acabó patinar.
//  - Respiran: de pie, rebotan sobre las rodillas y la guardia se mueve.
//
// Todo se calcula una vez por momento, a pasos de 4 ms, y luego se lee: es
// determinista (la foto sin animar y las capturas salen siempre igual).

/// Un muelle: su frecuencia (Hz) y su amortiguación (1, sin rebote).
class _Muelle {
  final double hz, amorti;
  const _Muelle(this.hz, this.amorti);
  double get w => 2 * pi * hz;

  /// Lo que se queda atrás siguiendo una rampa, en segundos.
  double get retraso => 2 * amorti / w;
}

/// Tronco, cabeza, brazo y antebrazo de delante y de detrás, y las piernas.
const List<_Muelle> _muelles = [
  _Muelle(4.6, 0.55), // tronco
  _Muelle(3.6, 0.36), // cabeza: latiguea
  _Muelle(7.5, 0.62), // hombro de delante
  _Muelle(6.8, 0.50), // codo de delante
  _Muelle(7.5, 0.62), // hombro de detrás
  _Muelle(6.8, 0.50), // codo de detrás
  _Muelle(11, 0.85), // cadera de delante
  _Muelle(11, 0.85), // rodilla de delante
  _Muelle(11, 0.85), // cadera de detrás
  _Muelle(11, 0.85), // rodilla de detrás
];

List<double> _angulos(_Postura p) => [p.tronco, p.cabeza, p.hD, p.cD, p.hT, p.cT, p.mD, p.rD, p.mT, p.rT];

_Postura _conAngulos(_Postura p, List<double> v, double y) => _Postura(
    x: p.x, y: y, mira: p.mira, tronco: v[0], cabeza: v[1],
    hD: v[2], cD: v[3], hT: v[4], cT: v[5], mD: v[6], rD: v[7], mT: v[8], rT: v[9]);

/// El ángulo "desde abajo" de una dirección, para quien mira a [mira].
double _anguloDe(Offset d, double mira) => atan2(d.dx * (mira >= 0 ? 1 : -1), d.dy) / _rad;

/// La pierna de la cadera al pie, con la rodilla del lado de [lado] (el signo
/// del producto cruzado cadera→rodilla × cadera→pie). Devuelve los ángulos
/// del muslo y de la espinilla.
(double, double) _piernaHasta(Offset cadera, Offset pie, double mira, double lado) {
  final Offset d = pie - cadera;
  final double l = d.distance.clamp(1e-4, (_lMuslo + _lEspinilla) * 0.999);
  final double base = atan2(d.dy, d.dx);
  final double abre = acos(((_lMuslo * _lMuslo + l * l - _lEspinilla * _lEspinilla) / (2 * _lMuslo * l)).clamp(-1.0, 1.0));
  Offset rodilla(double signo) => cadera + Offset(cos(base + abre * signo), sin(base + abre * signo)) * _lMuslo;
  final Offset r1 = rodilla(1), r2 = rodilla(-1);
  double cruz(Offset r) => (r.dx - cadera.dx) * d.dy - (r.dy - cadera.dy) * d.dx;
  final Offset rodillaBuena = lado == 0
      ? ((r1.dx - r2.dx) * mira >= 0 ? r1 : r2)
      : (cruz(r1) * lado >= 0 ? r1 : r2);
  final Offset hastaPie = cadera + d / d.distance * l;
  return (_anguloDe(rodillaBuena - cadera, mira), _anguloDe(hastaPie - rodillaBuena, mira));
}

/// El movimiento de un guion ya calculado: el actor, el que recibe y el
/// árbitro, cada 4 ms del guion.
class _Movimiento {
  static const double _paso = 0.004;
  final int n;
  final List<_Postura?> a, r, arb;

  _Movimiento._(this.n, this.a, this.r, this.arb);

  late final List<_Simulador> _quienes;

  /// Sin calcular nada todavía: cada instante se calcula la primera vez que se
  /// pide, y lo de antes queda hecho. De golpe, un minuto entero son miles de
  /// pasos y se notaba un tirón al darle a Avanzar.
  factory _Movimiento.alPaso(_Guion g, {bool vivo = true}) {
    final double dur = g.ms / 1000;
    final int n = max(2, (dur / _paso).ceil());
    final List<List<_Postura?>> l = [for (int q = 0; q < 3; q++) List<_Postura?>.filled(n + 1, null)];
    return _Movimiento._(n, l[0], l[1], l[2]).._quienes = [for (int q = 0; q < 3; q++) _Simulador(g, q, n, dur, vivo, l[q])];
  }

  static _Postura? _de((_Postura, _Postura, _Postura?) e, int quien) => switch (quien) {
        0 => e.$1,
        1 => e.$2,
        _ => e.$3,
      };

  static _Postura? _lee(List<_Postura?> l, int n, double t) {
    final double f = t.clamp(0.0, 1.0) * n;
    final int i = f.floor().clamp(0, n);
    final _Postura? p = l[i];
    if (i >= n || p == null) return p;
    final _Postura? q = l[i + 1];
    // Entre dos muestras, un ángulo escrito con una vuelta de más no da la
    // vuelta: se lee por el camino corto.
    if (q == null) return p;
    // Dada la vuelta de una muestra a otra no hay nada en medio: mezclarlas
    // dibujaba un fotograma con el cuerpo plegado.
    final _Postura cerca = f - i < 0.5 ? p : q;
    if (p.mira * q.mira < 0 && p.mira.abs() > 0.95 && q.mira.abs() > 0.95) return cerca;
    final _Postura m = _Postura.lerp(p, p.mira * q.mira < 0 ? q : q.cercaDe(p), f - i);
    return cerca.patas == null ? m : m.conPatas(cerca.patas, cerca.peso);
  }

  /// Cómo están los tres en el instante [t] del guion.
  (_Postura, _Postura, _Postura?) en(double t) {
    final int hasta = min(n, (t.clamp(0.0, 1.0) * n).floor() + 1);
    for (final q in _quienes) {
      q.hasta(hasta);
    }
    return (_lee(a, n, t)!, _lee(r, n, t)!, _lee(arb, n, t));
  }
}

/// Simula a uno paso a paso y deja cada postura en [out]. Recuerda dónde se
/// quedó, así que se puede ir calculando según se va viendo.
class _Simulador {
  _Simulador(this.g, this.quien, this.n, this.dur, this.vivo, this.out)
      : adelanto = [for (final m in _muelles) m.retraso / dur],
        fase = quien * 2.1 {
    distintos = adelanto.toSet().toList();
  }

  final _Guion g;
  final int quien, n;
  final double dur, fase;
  final bool vivo;
  final List<_Postura?> out;

  /// Lo que se adelanta cada muelle (en tiempo del guion) para llegar a tiempo.
  final List<double> adelanto;
  late final List<double> distintos;

  /// Los ángulos y lo deprisa que van.
  List<double>? _x, _v;

  /// Hacia qué lado miraba la clave y hacia dónde mira el árbitro.
  double? _miraAntes, _miraJuez;

  /// Los pies: dónde pisa cada uno y, si está dando un paso, desde dónde y cuándo.
  final List<Offset?> pisa = [null, null];
  final List<Offset> desde = [Offset.zero, Offset.zero];
  final List<double> pasoDesde = [-1, -1];

  /// Por dónde va el cuerpo y lo deprisa que va: de pie no salta de clave en
  /// clave, camina con su inercia.
  double? _xs;
  double _vx = 0;
  int _hechos = 0;

  /// En la lona, por dónde iba: altura y sitio.
  double? _ySuelo, _xSuelo, _miraDePie;
  bool _atrasado = false;
  List<Offset>? _patas;
  double _girando = 0;

  /// Lo más deprisa que cambia un cuerpo abajo. Por mucho que se junten dos
  /// poses, no se teletransporta: sitio y altura (unidades por segundo) y
  /// grados por segundo del tronco, la cabeza y las piernas. Los brazos no:
  /// los golpes tienen que llegar.
  static const double _vSitio = 1.9, _vAltura = 2.6;
  static const List<double> _vGiro = [600, 800, 0, 0, 0, 0, 1100, 1100, 1100, 1100];

  /// Deja calculado hasta el paso [i].
  void hasta(int i) {
    while (_hechos <= i) {
      _dar(_hechos++);
    }
  }

  /// Lo más deprisa que se mueve el árbitro, en unidades de lona por segundo.
  static const double _maxDelJuez = 1.7;

  /// Lo que dura un paso: cuanto más deprisa, más corto.
  static double _duraPaso(double va) => (0.19 - 0.04 * va.abs()).clamp(0.12, 0.19);

  void _dar(int i) {
    List<double>? x = _x, v = _v;
    final double t = i / n, seg = t * dur;
    final _Postura? k = _Movimiento._de(g.en(t), quien);
    if (k == null) {
      out[i] = null;
      _x = x = null;
      return;
    }
    // Abajo y de golpe del otro lado: es la misma silueta escrita al revés, así
    // que los muelles se dan la vuelta con ella.
    final double lado = k.mira < 0 ? -1 : 1;
    // De golpe del otro lado (sin pasar por «de frente»): es la misma silueta
    // escrita al revés, así que los muelles se dan la vuelta con ella.
    final bool cambia = _miraAntes != null && _miraAntes!.abs() > 0.95 && k.mira.abs() > 0.95 && _miraAntes! * k.mira < 0;
    _miraAntes = k.mira;
    // Lo que pide cada muelle, mirando un poco por delante.
    // Lo que viene puede estar escrito mirando al otro lado. Si el cambio es de
    // golpe (tumbado, o cayendo desde arriba), es la misma silueta al revés; si
    // se gira de pie pasando por «de frente», se deja como está.
    _Postura deEsteLado(_Postura p, double d) {
      if (p.mira * k.mira >= 0) return p;
      if (min(p.alto, k.alto) >= _altoDeAbajo) {
        if (p.mira.abs() < 0.95 || k.mira.abs() < 0.95) return p;
        for (int j = 1; j < 5; j++) {
          final _Postura? m = _Movimiento._de(g.en(min(1, t + d * j / 5)), quien);
          if (m != null && m.mira.abs() < 0.95) return p;
        }
      }
      return p.alOtroLado().cercaDe(k);
    }

    final Map<double, List<double>> delante = {
      for (final d in distintos) d: _angulos(deEsteLado(_Movimiento._de(g.en(min(1, t + d)), quien) ?? k, d)),
    };
    final List<double> objetivo = [for (int c = 0; c < 10; c++) delante[adelanto[c]]![c]];
    if (x != null && v != null) {
      if (cambia) {
        for (int c = 0; c < x.length; c++) {
          x[c] = -x[c];
          v[c] = -v[c];
        }
      }
      // Y nunca da la vuelta por el camino largo.
      for (int c = 0; c < x.length; c++) {
        final double falta = objetivo[c] - x[c];
        if (falta.abs() > _giroLargo) x[c] += 360 * (falta / 360).roundToDouble();
      }
    }
    final bool enredados = g.capasEn(t) != _Capas.normal;
    final double dePie = ((k.alto - 0.38) / 0.06).clamp(0.0, 1.0) * (enredados ? 0 : 1);
    double y = k.alto;
    // El desplazamiento, con inercia: un muelle que mira por delante para
    // llegar a tiempo, así no arranca ni frena en seco en cada clave.
    const _Muelle andar = _Muelle(5, 1);
    final double meta = (_Movimiento._de(g.en(min(1, t + andar.retraso / dur)), quien) ?? k).x;
    double xs = _xs ?? k.x;
    // El árbitro no salta nunca de sitio: va andando (o trotando) a donde toca.
    final bool juez = quien == 2;
    if (_xs == null || (!juez && (meta - xs).abs() > 0.6)) {
      xs = k.x;
      _vx = 0;
    } else {
      final double dt = dur / n;
      _vx += (andar.w * andar.w * (meta - xs) - 2 * andar.amorti * andar.w * _vx) * dt;
      if (juez) _vx = _vx.clamp(-_maxDelJuez, _maxDelJuez);
      xs += _vx * dt;
    }
    _xs = xs;
    // Tumbado o enredado manda la clave tal cual: el agarre no se descuadra.
    if (!juez) xs = k.x + (xs - k.x) * dePie;
    final double va = _vx * (juez ? 1 : dePie);
    // Se inclina hacia donde va: adelante al avanzar, atrás al retroceder.
    objetivo[0] += (va * k.mira * 6).clamp(-7.0, 7.0);
    // Al pisar, la cadera baja un poco: andar pesa.
    for (int pie = 0; pie < 2; pie++) {
      if (pasoDesde[pie] < 0) continue;
      final double s = ((seg - pasoDesde[pie]) / _duraPaso(va)).clamp(0.0, 1.0);
      y -= dePie * 0.007 * sin(pi * s);
    }
    if (vivo && dePie > 0) {
      // Respira: rebota sobre las rodillas y mueve la guardia.
      y -= dePie * 0.008 * (0.5 + 0.5 * sin(seg * 2 * pi * 1.55 + fase));
      objetivo[0] += dePie * 1.6 * sin(seg * 2 * pi * 0.8 + fase);
      objetivo[1] += dePie * 2.4 * sin(seg * 2 * pi * 0.65 + fase + 1);
      objetivo[2] += dePie * 4.0 * sin(seg * 2 * pi * 1.1 + fase + 2);
      objetivo[3] += dePie * 5.0 * sin(seg * 2 * pi * 1.1 + fase + 2.6);
      objetivo[4] += dePie * 3.0 * sin(seg * 2 * pi * 0.9 + fase + 4);
      objetivo[5] += dePie * 4.0 * sin(seg * 2 * pi * 0.9 + fase + 4.5);
    }
    if (x == null || v == null) {
      x = [...objetivo];
      v = List.filled(10, 0);
    } else {
      // Los golpes que le llegan en este paso.
      final double t0 = (i - 1) / n;
      for (final golpe in g.golpes) {
        if (!(golpe.t > t0 && golpe.t <= t) || golpe.fuerza < 0.3) continue;
        final int recibe = golpe.suelo ? (golpe.delActor ? 0 : 1) : (golpe.delActor ? 1 : 0);
        if (recibe != quien) continue;
        final double f = golpe.fuerza;
        if (golpe.suelo) {
          // Contra la lona: la cabeza rebota y los brazos y piernas se sueltan.
          v[1] += 420 * f;
          v[2] += 260 * f;
          v[4] -= 200 * f;
          v[6] -= 160 * f;
          v[8] += 130 * f;
        } else if (golpe.parte == _Parte.cabeza || golpe.parte == _Parte.cadera) {
          // Le entra al cuerpo (el derribo): se dobla.
          v[0] += 240 * f;
          v[1] += 200 * f;
        } else {
          // A la cara: la cabeza atrás, el tronco detrás y los brazos se abren.
          v[1] -= 420 * f;
          v[0] -= 160 * f;
          v[2] -= 320 * f;
          v[3] += 260 * f;
          v[4] += 220 * f;
        }
      }
      // Un paso de los muelles (Euler semiimplícito, estable a 4 ms).
      final double dt = dur / n;
      final bool abajo = !juez && min(k.alto, _ySuelo ?? k.alto) < 0.40;
      for (int c = 0; c < 10; c++) {
        final double estaba = x[c];
        final _Muelle m = _muelles[c];
        // Enredados en una llave, los brazos y la cabeza van más firmes: el
        // agarre no se suelta por el rebote.
        final double w = m.w * (enredados && c < 6 ? 1.8 : 1);
        v[c] += (w * w * (objetivo[c] - x[c]) - 2 * m.amorti * w * v[c]) * dt;
        x[c] += v[c] * dt;
        final double tope = _vGiro[c];
        if (abajo && tope > 0) {
          v[c] = v[c].clamp(-tope, tope);
          x[c] = estaba + (x[c] - estaba).clamp(-tope * dt, tope * dt);
        }
      }
    }
    // El árbitro no les da nunca la espalda: según va rondando, se gira.
    double mira = k.mira;
    if (juez) {
      final (_Postura a, _Postura b, _) = g.en(t);
      final double hacia = (a.x + b.x) / 2 - xs;
      if (hacia.abs() > 0.3) mira = hacia > 0 ? 1 : -1;
      // Girarse le lleva un cuarto de segundo: de un fotograma a otro, la
      // cabeza le saltaba medio cuerpo.
      final double paso = dur / n * 8;
      final double antes = _miraJuez ?? mira;
      mira = antes + (mira - antes).clamp(-paso, paso);
      _miraJuez = mira;
    }
    if (!juez) {
      final double dt = dur / n;
      final bool abajo = min(y, _ySuelo ?? y) < 0.42;
      final double? ya = _ySuelo, xa = _xSuelo;
      if (abajo && ya != null) y = ya + (y - ya).clamp(-_vAltura * dt, _vAltura * dt);
      // Lo que se quedó atrás se recupera andando: al levantarse, soltar el
      // tope de golpe era aparecer en otro sitio.
      if ((abajo || _atrasado) && xa != null) {
        final double falta = xs - xa;
        // Muy lejos es que empieza otra cosa en otro sitio, no un paso.
        _atrasado = falta.abs() > _vSitio * dt && falta.abs() < 0.9;
        if (_atrasado) xs = xa + falta.sign * _vSitio * dt;
      }
      _ySuelo = y;
      _xSuelo = xs;
      // De pie, darse la vuelta lleva su tiempo (abajo no: la silueta se
      // escribe al revés de golpe y no se nota).
      final double? ma = _miraDePie;
      if (y >= _altoDeAbajo && ma != null && !cambia) mira = ma + (mira - ma).clamp(-16 * dt, 16 * dt);
      _miraDePie = y >= _altoDeAbajo ? mira : null;
    }
    _Postura p = _conAngulos(k, x, y).en(xs, mira);
    // Los pies: de pie pisan siempre; solo en una carrera o un salto se sueltan.
    if (k.alto > 0.40 && va.abs() < 2.2) {
      final _Huesos h = _Huesos.de(p);
      final List<double> nuevo = [...x];
      final double duraPaso = _duraPaso(va);
      final List<Offset> quieren = [h.pieD, h.pieT];
      // Cuál toca mover: avanzando, el de delante; retrocediendo, el de atrás.
      final List<double> lejos = [
        for (int pie = 0; pie < 2; pie++) pisa[pie] == null ? 0 : (quieren[pie].dx - pisa[pie]!.dx).abs()
      ];
      final double avanza = va * k.mira;
      final int primero = avanza > 0.08 ? 0 : (avanza < -0.08 ? 1 : (lejos[0] >= lejos[1] ? 0 : 1));
      for (final int pie in [primero, 1 - primero]) {
        final Offset quiere = quieren[pie];
        final Offset rodilla = pie == 0 ? h.rodillaD : h.rodillaT;
        if (quiere.dy < -0.045) {
          pisa[pie] = null;
          pasoDesde[pie] = -1;
          continue;
        }
        final Offset suelo = Offset(quiere.dx, 0);
        Offset donde;
        final Offset? clavado = pisa[pie];
        if (clavado == null) {
          pisa[pie] = suelo;
          donde = suelo;
        } else if (pasoDesde[pie] >= 0) {
          final double s = (seg - pasoDesde[pie]) / duraPaso;
          if (s >= 1) {
            pisa[pie] = suelo;
            pasoDesde[pie] = -1;
            donde = suelo;
          } else {
            // Cae donde el cuerpo va a estar, no donde estaba.
            final double caeEn = suelo.dx + va * (1 - s) * duraPaso * 0.7;
            final double e = Curves.easeInOut.transform(s);
            final double largo = (caeEn - desde[pie].dx).abs();
            donde = Offset(desde[pie].dx + (caeEn - desde[pie].dx) * e,
                -(0.02 + min(0.032, largo * 0.22)) * sin(pi * s));
          }
        } else {
          final double d = lejos[pie];
          final bool elOtroAnda = pasoDesde[1 - pie] >= 0;
          if (d > 0.05 && (!elOtroAnda || d > 0.17)) {
            desde[pie] = clavado;
            pasoDesde[pie] = seg;
          }
          donde = clavado;
        }
        if ((donde - quiere).distance < 1e-4) continue;
        final Offset c0 = h.cadera, d0 = quiere - c0;
        final double lado = (rodilla.dx - c0.dx) * d0.dy - (rodilla.dy - c0.dy) * d0.dx;
        final (double m, double r) = _piernaHasta(c0, donde, p.mira, lado.abs() < 1e-4 ? 0 : lado.sign);
        nuevo[pie == 0 ? 6 : 8] = m;
        nuevo[pie == 0 ? 7 : 9] = r;
      }
      p = _conAngulos(k, nuevo, y).en(xs, mira);
    } else {
      pisa[0] = pisa[1] = null;
      pasoDesde[0] = pasoDesde[1] = -1;
    }
    if (!juez) {
      // Darse la vuelta abajo: las piernas pasan al otro lado en un giro corto.
      final _Postura? antes = i > 0 ? out[i - 1] : null;
      if (cambia && antes != null && min(p.alto, antes.alto) < 0.42) {
        final _Huesos h = _Huesos.de(antes);
        _patas = [for (final o in [h.rodillaD, h.pieD, h.puntaD, h.rodillaT, h.pieT, h.puntaT]) o - h.cadera];
        _girando = 0;
      }
      final double s = _girando / 0.3;
      if (_patas != null && s < 1) {
        p = p.conPatas(_patas, 1 - s * s * (3 - 2 * s));
        _girando += dur / n;
      } else {
        _patas = null;
      }
    }
    out[i] = p;
    _x = x;
    _v = v;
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

/// Con qué se cuenta cada momento: el final, con el arma de la pelea; los
/// intentos de llave y las caídas de en medio, cada uno con una distinta.
ArmaDeFinal? _armaDelMomento(List<MomentoClave> ms, int k, ArmaDeFinal? arma) {
  final MomentoClave m = ms[k];
  return switch (m.tipo) {
    TipoDeMomento.sumision => _llaves[(m.asalto + k) % _llaves.length],
    TipoDeMomento.caida => _derribadoras[(m.asalto + k) % _derribadoras.length],
    _ => arma,
  };
}

_Guion _guionDelMomento(List<MomentoClave> ms, int k, bool empate, ArmaDeFinal? arma, {bool soloPunos = false}) =>
    _guionDe(ms[k].tipo, empate: empate, texto: ms[k].texto, arma: _armaDelMomento(ms, k, arma), soloPunos: soloPunos);

/// Con qué se puede acabar en el boxeo: con los puños. Lo demás, un cruzado.
ArmaDeFinal? _armaDeBoxeo(ArmaDeFinal? arma) => switch (arma) {
      null || ArmaDeFinal.cruzado || ArmaDeFinal.gancho || ArmaDeFinal.uppercut || ArmaDeFinal.higado => arma,
      _ => ArmaDeFinal.cruzado,
    };

/// Lo que no se ve en el boxeo (suelo, llaves, clinch, patadas), contado como
/// un intercambio de golpes.
TipoDeMomento _tipoDeBoxeo(TipoDeMomento tipo) => switch (tipo) {
      TipoDeMomento.patadas ||
      TipoDeMomento.clinch ||
      TipoDeMomento.derribos ||
      TipoDeMomento.sprawl ||
      TipoDeMomento.sumision ||
      TipoDeMomento.reversion =>
        TipoDeMomento.intercambio,
      TipoDeMomento.sumisionFinal => TipoDeMomento.ko,
      _ => tipo,
    };

/// El árbitro, fuera de plano a la derecha, hasta que le toca.
final _Postura _arbitroFuera = _esperaP.en(1.8, -1);

_Guion _guionDe(TipoDeMomento tipo,
    {bool empate = false, String texto = '', ArmaDeFinal? arma, bool soloPunos = false}) {
  if (soloPunos) {
    tipo = _tipoDeBoxeo(tipo);
    arma = _armaDeBoxeo(arma);
  }
  final _Postura g0 = _guardia(-0.32), r0 = _guardia(0.32, -1);
  // En el boxeo, la patada de las combinaciones es un directo.
  final _Postura patada = soloPunos ? _directoP : _patadaP;
  final _Parte pie = soloPunos ? _Parte.manoT : _Parte.pieT;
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
          _Clave(0.31, patada.en(-0.02), _guardia(0.42, -1)),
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
        golpes: [
          const _Golpe(0.12, _Parte.manoD, 0.35),
          const _Golpe(0.17, _Parte.manoT, 0.5),
          _Golpe(0.31, pie, 0.6),
          const _Golpe(0.44, _Parte.manoD, 0.4),
          const _Golpe(0.49, _Parte.manoT, 0.6),
          const _Golpe(0.55, _Parte.manoT, 0.7),
          const _Golpe(0.68, _Parte.manoD, 0.4),
          const _Golpe(0.74, _Parte.manoT, 0.9),
        ],
        planos: const [
          _Plano(0, 1, 0, -0.45),
          _Plano(0.45, 1.1, 0.25, -0.5),
          _Plano(0.76, 1.2, 0.44, -0.52),
          _Plano(1, 1.06, 0.42, -0.45),
        ],
      );
    case TipoDeMomento.intercambio:
      // Los dos en el centro, golpe por golpe, y al final se cruzan los
      // ganchos a la vez. Nadie se lo lleva.
      return _Guion(
        ms: 3600,
        foto: 0.73,
        tRotulo: 0.76,
        rotulo: 'CAMBIO DE GOLPES',
        losDosPegan: true,
        claves: [
          _Clave(0, g0, r0),
          _Clave(0.07, _guardia(-0.22, 1, 1), _guardia(0.24, -1, 1)),
          _Clave(0.12, _jabP.en(-0.18), _tocado(0.26, -1, 0.3)),
          _Clave(0.18, _tocado(-0.24, 1, 0.5), _directoP.en(0.22, -1)),
          _Clave(0.25, _ganchoP.en(-0.10), _tocado(0.22, -1, 0.6)),
          _Clave(0.31, _tocado(-0.18, 1, 0.6), _ganchoP.en(0.14, -1)),
          _Clave(0.38, _guardia(-0.24, 1, 1), _guardia(0.26, -1, 1)),
          _Clave(0.45, patada.en(-0.16), _guardia(0.28, -1)),
          _Clave(0.50, _guardia(-0.18), _tocado(0.30, -1, 0.5)),
          _Clave(0.56, _tocado(-0.22, 1, 0.4), _jabP.en(0.22, -1)),
          _Clave(0.61, _tocado(-0.24, 1, 0.7), _directoP.en(0.22, -1)),
          _Clave(0.67, _directoP.en(-0.20), _tocado(0.26, -1, 0.7)),
          _Clave(0.73, _ganchoP.en(-0.15), _ganchoP.en(0.16, -1), curva: Curves.easeIn),
          _Clave(0.80, _tocado(-0.24, 1, 0.8), _tocado(0.24, -1, 0.8)),
          _Clave(0.88, _guardia(-0.28, 1, 1), _guardia(0.28, -1, 1)),
          _Clave(1, _guardia(-0.30), _guardia(0.30, -1)),
        ],
        golpes: [
          const _Golpe(0.12, _Parte.manoD, 0.35),
          const _Golpe(0.18, _Parte.manoT, 0.5, delActor: false),
          const _Golpe(0.25, _Parte.manoT, 0.6),
          const _Golpe(0.31, _Parte.manoT, 0.6, delActor: false),
          _Golpe(0.45, pie, 0.55),
          const _Golpe(0.56, _Parte.manoD, 0.4, delActor: false),
          const _Golpe(0.61, _Parte.manoT, 0.6, delActor: false),
          const _Golpe(0.67, _Parte.manoT, 0.7),
          const _Golpe(0.73, _Parte.manoT, 0.85),
          const _Golpe(0.73, _Parte.manoT, 0.85, delActor: false),
        ],
        planos: const [
          _Plano(0, 1, 0, -0.45),
          _Plano(0.45, 1.1, 0, -0.5),
          _Plano(0.74, 1.25, 0, -0.52),
          _Plano(1, 1.08, 0, -0.45),
        ],
        sonidos: const [_Sonido(0.76, Sfx.crowd)],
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
    case TipoDeMomento.clinch:
      return _guionDelClinch();
    case TipoDeMomento.sprawl:
      return _guionDelSprawl();
    case TipoDeMomento.patadas:
      return _guionDePatadas();
    case TipoDeMomento.reversion:
      return _guionDeReversion();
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
          _Clave(0.33, patada.en(-0.16), _guardia(0.28, -1), arbitro: fuera),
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
        golpes: [
          const _Golpe(0.08, _Parte.manoD, 0.35),
          const _Golpe(0.20, _Parte.manoT, 0.45, delActor: false),
          _Golpe(0.33, pie, 0.6),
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

/// Le agarra de la nuca contra la reja y le sube tres rodillazos; al final
/// se separan.
_Guion _guionDelClinch() {
  final _Postura agarra = _clinchP.con(mT: 40, rT: -30).en(-0.18), rodilla = _rodillazoP.en(-0.18);
  final _Postura cargado = _dobladoP.en(0.44, -1), encaja = _dobladoP.con(tronco: 30, cabeza: -40).en(0.46, -1);
  return _Guion(
    ms: 3400,
    foto: 0.47,
    tRotulo: 0.50,
    rotulo: 'RODILLAZOS EN EL CLINCH',
    claves: [
      _Clave(0, _guardia(-0.32), _guardia(0.32, -1)),
      _Clave(0.08, _guardia(-0.26, 1, 1), _guardia(0.30, -1, 1)),
      _Clave(0.16, _jabP.en(-0.16), _guardia(0.30, -1)),
      _Clave(0.22, _clinchP.en(-0.18), _tocado(0.34, -1, 0.4)),
      _Clave(0.27, agarra, cargado),
      _Clave(0.32, rodilla, cargado, curva: Curves.easeIn),
      _Clave(0.36, agarra, encaja, curva: Curves.easeOut),
      _Clave(0.42, agarra, cargado),
      _Clave(0.47, rodilla, cargado, curva: Curves.easeIn),
      _Clave(0.51, agarra, encaja, curva: Curves.easeOut),
      _Clave(0.57, agarra, cargado),
      _Clave(0.62, rodilla, cargado, curva: Curves.easeIn),
      _Clave(0.66, agarra, encaja, curva: Curves.easeOut),
      _Clave(0.74, _clinchP.en(-0.20), _dobladoP.con(tronco: 40).en(0.42, -1)),
      _Clave(0.84, _guardia(-0.26, 1, 1), _guardia(0.36, -1, 0.5)),
      _Clave(1, _guardia(-0.30), _guardia(0.34, -1)),
    ],
    golpes: const [
      _Golpe(0.16, _Parte.manoD, 0.35),
      _Golpe(0.32, _Parte.rodillaT, 0.6),
      _Golpe(0.47, _Parte.rodillaT, 0.7),
      _Golpe(0.62, _Parte.rodillaT, 0.85),
    ],
    planos: const [
      _Plano(0, 1, 0, -0.45),
      _Plano(0.24, 1.08, 0.06, -0.48),
      _Plano(0.47, 1.26, 0.14, -0.5),
      _Plano(0.70, 1.22, 0.14, -0.48),
      _Plano(1, 1.04, 0.02, -0.45),
    ],
    sonidos: const [_Sonido(0.62, Sfx.crowd)],
  );
}

/// El otro entra a las piernas y el que actúa echa la cadera atrás, le aplasta
/// y se levanta; le espera de pie y le recibe con el jab.
_Guion _guionDelSprawl() {
  return _Guion(
    ms: 3400,
    foto: 0.40,
    tRotulo: 0.42,
    rotulo: 'DERRIBO DEFENDIDO',
    claves: [
      _Clave(0, _guardia(-0.32), _guardia(0.32, -1)),
      _Clave(0.08, _guardia(-0.28, 1, 1), _guardia(0.30, -1, 1)),
      _Clave(0.16, _guardia(-0.28), _guardia(0.26, -1)),
      _Clave(0.23, _guardia(-0.26), _shootP.en(0.12, -1), curva: Curves.easeIn),
      _Clave(0.30, _estampaP.en(-0.20), _shootP.en(0.02, -1)),
      _Clave(0.38, _estampaP.con(tronco: 68, cabeza: 40).en(-0.24), _tortugaP.en(0.04, -1), curva: Curves.easeOut),
      _Clave(0.48, _estampaP.con(tronco: 62).en(-0.26), _tortugaP.en(0.08, -1)),
      _Clave(0.56, _guardia(-0.32, 1, 1), _tortugaP.con(cabeza: 10).en(0.12, -1)),
      _Clave(0.64, _guardia(-0.34), _rodillaP.en(0.18, -1)),
      _Clave(0.74, _guardia(-0.32, 1, 0.5), _guardia(0.26, -1, 0.5)),
      _Clave(0.82, _jabP.en(-0.16), _guardia(0.30, -1)),
      _Clave(0.87, _guardia(-0.20), _tocado(0.32, -1, 0.5)),
      _Clave(1, _guardia(-0.28), _guardia(0.34, -1)),
    ],
    golpes: const [
      _Golpe(0.30, _Parte.cadera, 0.5, delActor: false),
      _Golpe(0.82, _Parte.manoD, 0.4),
    ],
    planos: const [
      _Plano(0, 1, 0, -0.45),
      _Plano(0.22, 1.08, -0.02, -0.4),
      _Plano(0.38, 1.24, -0.06, -0.3),
      _Plano(0.62, 1.1, -0.02, -0.4),
      _Plano(1, 1.02, 0, -0.45),
    ],
    sonidos: const [_Sonido(0.23, Sfx.whoosh), _Sonido(0.40, Sfx.crowd)],
  );
}

/// Patada baja por patada baja: el que actúa pega dos, recibe una y remata;
/// el otro acaba cojeando.
_Guion _guionDePatadas() {
  final _Postura pega = _patadaBajaP.en(-0.20), pegaR = _patadaBajaP.en(0.22, -1);
  return _Guion(
    ms: 3600,
    foto: 0.66,
    tRotulo: 0.70,
    rotulo: 'GUERRA DE PATADAS',
    losDosPegan: true,
    claves: [
      _Clave(0, _guardia(-0.32), _guardia(0.32, -1)),
      _Clave(0.08, _guardia(-0.28, 1, 1), _guardia(0.30, -1, 1)),
      _Clave(0.15, _guardia(-0.26), _guardia(0.32, -1)),
      _Clave(0.20, pega, _guardia(0.34, -1), curva: Curves.easeIn),
      _Clave(0.25, _guardia(-0.26), _pataTocadaP.en(0.36, -1)),
      _Clave(0.33, _guardia(-0.30), _guardia(0.32, -1)),
      _Clave(0.38, _guardia(-0.30), pegaR, curva: Curves.easeIn),
      _Clave(0.43, _pataTocadaP.en(-0.34), _guardia(0.30, -1)),
      _Clave(0.51, _guardia(-0.30, 1, 1), _guardia(0.32, -1)),
      _Clave(0.57, pega, _guardia(0.34, -1), curva: Curves.easeIn),
      _Clave(0.62, _guardia(-0.24), _pataTocadaP.en(0.36, -1)),
      _Clave(0.67, pega, _pataTocadaP.en(0.36, -1), curva: Curves.easeIn),
      _Clave(0.72, _guardia(-0.22), _pataTocadaP.con(cabeza: 30, rD: 90).en(0.38, -1)),
      _Clave(0.82, _guardia(-0.24, 1, 0.5), _pataTocadaP.en(0.40, -1)),
      _Clave(0.92, _guardia(-0.26), _guardia(0.38, -1, 0.5)),
      _Clave(1, _guardia(-0.28), _guardia(0.36, -1)),
    ],
    golpes: const [
      _Golpe(0.20, _Parte.pieT, 0.55),
      _Golpe(0.38, _Parte.pieT, 0.5, delActor: false),
      _Golpe(0.57, _Parte.pieT, 0.6),
      _Golpe(0.67, _Parte.pieT, 0.8),
    ],
    planos: const [
      _Plano(0, 1, 0, -0.45),
      _Plano(0.20, 1.1, 0, -0.32),
      _Plano(0.45, 1.12, -0.04, -0.32),
      _Plano(0.68, 1.22, 0.14, -0.3),
      _Plano(1, 1.04, 0.04, -0.42),
    ],
    sonidos: const [_Sonido(0.70, Sfx.crowd)],
  );
}

/// Debajo y aguantando golpes, hace el puente, le barre y acaba encima
/// castigando.
_Guion _guionDeReversion() {
  final _Postura arriba = _montadoP.en(0.36), pega = _golpeAbajoP.en(0.36);
  final _Postura abajo = _abajoP.en(0.30, -1), cubre = _abajo2P.en(0.30, -1);
  // Al principio, al revés: el otro encima, mirando a la izquierda.
  final _Postura elOtroArriba = _montadoP.en(0.30, -1), elOtroPega = _golpeAbajoP.en(0.30, -1);
  final _Postura yoAbajo = _abajoP.en(0.36), yoCubro = _abajo2P.en(0.36);
  return _Guion(
    ms: 3600,
    foto: 0.50,
    tRotulo: 0.48,
    rotulo: 'REVERSIÓN',
    claves: [
      _Clave(0, yoAbajo, elOtroArriba),
      _Clave(0.08, yoCubro, elOtroPega, curva: Curves.easeIn),
      _Clave(0.15, yoAbajo, elOtroArriba),
      _Clave(0.21, yoCubro, elOtroPega, curva: Curves.easeIn),
      _Clave(0.28, yoAbajo, elOtroArriba),
      _Clave(0.35, _abajo2P.con(tronco: -70, y: 0.14).en(0.36), _montadoP.con(tronco: -10, y: 0.34).en(0.31, -1),
          curva: Curves.easeOut),
      _Clave(0.42, _shootP.con(y: 0.16).en(0.34), _cayendoP.en(0.34, -1), curva: Curves.easeIn),
      _Clave(0.48, arriba, abajo, curva: Curves.easeIn),
      _Clave(0.58, arriba, abajo),
      _Clave(0.64, pega, cubre, curva: Curves.easeIn),
      _Clave(0.72, arriba, abajo),
      _Clave(0.78, pega, cubre, curva: Curves.easeIn),
      _Clave(0.86, arriba, abajo),
      _Clave(0.92, pega, cubre, curva: Curves.easeIn),
      _Clave(1, arriba, abajo),
    ],
    golpes: const [
      _Golpe(0.08, _Parte.manoT, 0.4, delActor: false),
      _Golpe(0.21, _Parte.manoT, 0.45, delActor: false),
      _Golpe(0.48, _Parte.cadera, 0.9, delActor: false, suelo: true),
      _Golpe(0.64, _Parte.manoT, 0.55),
      _Golpe(0.78, _Parte.manoT, 0.6),
      _Golpe(0.92, _Parte.manoT, 0.7),
    ],
    planos: const [
      _Plano(0, 1.2, 0.34, -0.22),
      _Plano(0.30, 1.24, 0.34, -0.22),
      _Plano(0.48, 1.3, 0.36, -0.2),
      _Plano(1, 1.24, 0.40, -0.2),
    ],
    sonidos: const [_Sonido(0.48, Sfx.crowd)],
  );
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
  late final List<_Agarre> agarra;
  bool soloHombro = false;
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
        _Clave(0.39, _armbarP.con(y: 0.2, tronco: -15, cabeza: 10).en(0.76, -1),
            _brazoTendidoP.con(hD: -150, cD: -150).en(0.19, -1), curva: Curves.easeIn),
      ];
      a = _armbarP.en(0.83, -1);
      r = _brazoTendidoP.con(cabeza: 25).en(0.19, -1);
      a2 = _armbarP.con(y: 0.12, tronco: -80, cabeza: 44).en(0.83, -1);
      r2 = _brazoTendidoP.con(cabeza: 30, mD: 138, rD: 44).en(0.19, -1);
      tap = (f) => _brazoTendidoP.con(cabeza: 30, mD: 138, rD: 44, hT: 95 + 30 * f, cT: 95 + 60 * f).en(0.19, -1);
      rSuelta = _sentadoP.en(0.30, -1);
      aGana = _victoriaP.en(0.70, -1);
      junta = _Junta.codo;
      foco = const Offset(0.50, -0.22);
      capas = _Capas.brazoDelReceptor;
      // El brazo estirado hasta su pecho y sus dos manos en la muñeca.
      // Tumbado de espaldas con la cadera pegada a su hombro: una pierna sobre
      // la cara, la otra sobre el pecho, y su brazo estirado entre las piernas,
      // el codo contra la cadera y la muñeca cogida con las dos manos.
      agarra = const [
        _Agarre(_Parte.pieD, _Blanco.pecho, ajuste: Offset(-0.02, -0.03), encima: false),
        _Agarre(_Parte.pieT, _Blanco.higado, ajuste: Offset(-0.05, -0.04), encima: false),
        _Agarre(_Parte.manoD, _Blanco.pecho, delActor: false, encima: false, ajuste: Offset(-0.05, -0.10)),
        _Agarre(_Parte.manoD, _Blanco.munecaD),
        _Agarre(_Parte.manoT, _Blanco.antebrazoD),
      ];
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
      // Las dos manos le bajan la cabeza desde la nuca.
      agarra = const [
        _Agarre(_Parte.manoD, _Blanco.nuca, ajuste: Offset(0.0, 0.03)),
        _Agarre(_Parte.manoT, _Blanco.nuca, ajuste: Offset(-0.03, 0.0)),
      ];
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
      // El brazo pasa por encima de la nuca y el antebrazo, por debajo de la
      // garganta, por el otro lado; la otra mano cierra sobre la muñeca.
      agarra = const [
        _Agarre(_Parte.manoD, _Blanco.garganta, codo: _Blanco.nuca, ajusteCodo: Offset(-0.04, 0.02), encima: false),
        _Agarre(_Parte.manoT, _Blanco.munecaD, enSiMismo: true, encima: false),
      ];
      soloHombro = true;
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
      // Una mano en la muñeca y la otra en el antebrazo, empujándolo.
      agarra = const [
        _Agarre(_Parte.manoD, _Blanco.munecaD),
        _Agarre(_Parte.manoT, _Blanco.antebrazoD),
      ];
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
      // El codo bajo la barbilla, por delante; el antebrazo rodea el cuello
      // por el otro lado, y la otra mano empuja la nuca.
      agarra = const [
        _Agarre(_Parte.manoD, _Blanco.nuca, codo: _Blanco.menton, ajusteCodo: Offset(0.02, -0.045),
            ajuste: Offset(0.0, -0.05), encima: false),
        _Agarre(_Parte.manoT, _Blanco.nuca, ajuste: Offset(-0.02, 0.03), encima: false),
        // Él pelea el brazo que le estrangula, hasta que golpea para rendirse.
        _Agarre(_Parte.manoD, _Blanco.brazoD, delActor: false, suelta: 0.64),
        _Agarre(_Parte.manoT, _Blanco.brazoD,
            delActor: false, encima: false, ajuste: Offset(0.045, -0.015), suelta: 0.64),
      ];
      soloHombro = true;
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
      agarres: _Agarres(0.38, 0.72, agarra),
      soloHombro: soloHombro,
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
    agarres: _Agarres(0.38, 0.86, agarra),
    soloHombro: soloHombro,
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

// ═══════════════════════════════════════════════════════════════════════════
// El dibujo
// ═══════════════════════════════════════════════════════════════════════════

/// La insignia del marcador: la jaula de oro de la marca con el VS.
class _Insignia extends StatelessWidget {
  const _Insignia();

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 40,
        child: CustomPaint(
          painter: const _JaulaPequena(),
          child: Center(child: Text('VS', style: AppTheme.display(size: 13, color: Marca.tinta))),
        ),
      );
}

class _JaulaPequena extends CustomPainter {
  const _JaulaPequena();

  @override
  void paint(Canvas canvas, Size s) => _Escena.jaulaDeOro(canvas, s.center(Offset.zero), s.shortestSide / 2);

  @override
  bool shouldRepaint(covariant _JaulaPequena o) => false;
}

enum _Peinado { rapado, corto, calvo, cresta, mono, rizado, trenzas, coleta }

/// Lo que lleva en la cara: nada, la sombra de no afeitarse, perilla o barba.
enum _Barba { nada, sombra, perilla, completa }

/// Cómo es cada uno: la piel, el pelo, la barba y los tatuajes le vienen del
/// nombre (siempre los mismos para el mismo peleador); el pantalón y los
/// guantes, del color de su esquina.
/// De qué es cada pieza, para su textura.
enum _Material { piel, tela, cuero }

/// Las texturas del resumen (`tool/imagenes/texturas.py`): solo el detalle
/// (manchas, pliegues, grano), en blanco donde aclara y en negro donde
/// oscurece, con la fuerza en el alfa; se pintan encima con la mezcla normal,
/// que no obliga a leer lo de debajo (la superposición sí, y en cada pieza). El jugador (diciembre de 2026): «realista aunque sea en 2D, con
/// texturas realistas, no muñecos animados». Sin ellas (aún sin cargar, o en
/// los tests), se pinta como antes.
class _Texturas {
  static ui.Image? piel, tela, cuero;
  static Future<void>? _cargando;

  static Future<void> cargar() => _cargando ??= _cargar();

  static bool get cargadas => piel != null;

  static Future<void> _cargar() async {
    Future<ui.Image?> una(String nombre) async {
      try {
        final ByteData d = await rootBundle.load('assets/texturas/$nombre.webp');
        final ui.Codec codec = await ui.instantiateImageCodec(d.buffer.asUint8List());
        return (await codec.getNextFrame()).image;
      } catch (_) {
        return null;
      }
    }

    piel = await una('piel');
    tela = await una('tela');
    cuero = await una('cuero');
  }

  static ui.Image? de(_Material m) => switch (m) {
        _Material.piel => piel,
        _Material.tela => tela,
        _Material.cuero => cuero,
      };

  /// Cuánto se nota cada una, y su tamaño: cuánto mide la imagen entera en
  /// alturas de luchador.
  static (double, double) medida(_Material m) => switch (m) {
        // Al tamaño del móvil, lo que se ve es lo mediano (las manchas de la
        // piel, los pliegues de la tela), no los poros.
        _Material.piel => (0.45, 0.6),
        _Material.tela => (0.6, 0.45),
        _Material.cuero => (0.22, 0.25),
      };

  /// El pincel de cada textura, hecho una vez: la imagen a su tamaño y su
  /// fuerza. En cada pieza solo se corre el lienzo hasta ella.
  static final Map<_Material, Paint> _pinceles = {};

  static Paint? _pincelDe(_Material m) {
    final Paint? hecho = _pinceles[m];
    if (hecho != null) return hecho;
    final ui.Image? img = de(m);
    if (img == null) return null;
    final (double fuerza, double tam) = medida(m);
    final double k = tam / img.width;
    return _pinceles[m] = Paint()
      ..shader = ImageShader(img, TileMode.mirror, TileMode.mirror, Matrix4.diagonal3Values(k, k, 1).storage,
          filterQuality: FilterQuality.low)
      ..color = Color.fromRGBO(0, 0, 0, fuerza);
  }

  /// Las pinta una vez en una imagen diminuta: así suben a la tarjeta gráfica
  /// con lo quieto, antes del primer vídeo, y no en su primer fotograma.
  static void calentar() {
    final ui.PictureRecorder grabadora = ui.PictureRecorder();
    final Canvas c = Canvas(grabadora);
    for (final _Material m in _Material.values) {
      final Paint? pincel = _pincelDe(m);
      if (pincel != null) c.drawRect(const Rect.fromLTWH(0, 0, 4, 4), pincel);
    }
    final ui.Picture dibujo = grabadora.endRecording();
    dibujo.toImageSync(4, 4).dispose();
    dibujo.dispose();
  }

  /// La textura sobre lo que hay dentro del recorte, pegada a [ancla] (que se
  /// mueva con la pieza y no se deslice por encima).
  static void pintar(Canvas c, _Material m, Offset ancla) {
    final Paint? pincel = _pincelDe(m);
    if (pincel == null) return;
    c.translate(ancla.dx, ancla.dy);
    c.drawPaint(pincel);
    c.translate(-ancla.dx, -ancla.dy);
  }
}

/// El pantalón que cada uno ha elegido en el online, por nombre.
final Map<String, Color> pantalonElegido = {};

class _Aspecto {
  final Color esquina, piel, pelo, contorno, calzon, calzonLuz, guante;
  final _Peinado peinado;
  final _Barba barba;

  /// Los tatuajes: el hombro (tribal), el antebrazo (letras) y el pecho.
  final bool tatuajeHombro, tatuajeAntebrazo, tatuajePecho;

  /// Oreja de coliflor, la de los que vienen de la lucha.
  final bool coliflor;
  final bool arbitro;

  /// Lo que le han dejado las peleas en la cara (lib/cicatrices.dart).
  final Senales? senales;

  /// El corte del pantalón ([kCortesDePantalon]).
  final int cortePantalon;

  /// Todo lo que se ve de su cabeza: dos con la misma son la misma imagen.
  late final Object clave = (esquina, piel, pelo, peinado, barba, coliflor, arbitro, senales?.clave ?? 0, casco);

  /// Lo que se le va notando en la pelea: la cara marcada (0-3), el corte que
  /// sangra, la boca abierta de cansancio y lo rojo del cuerpo y las piernas.
  int marcas = 0;
  bool corte = false, sinAire = false;
  double rojezCuerpo = 0, rojezPiernas = 0;

  /// Con los años, el pelo se le va poniendo gris.
  static Color _conCanas(Color pelo, Senales? s) =>
      s == null || s.canas == 0 ? pelo : Color.lerp(pelo, _pelos[5], 0.17 * s.canas)!;

  _Aspecto._(this.esquina, this.piel, this.pelo, this.peinado, this.barba,
      {this.tatuajeHombro = false,
      this.tatuajeAntebrazo = false,
      this.tatuajePecho = false,
      this.coliflor = false,
      this.senales,
      Color? pantalon,
      Color? franja,
      this.cortePantalon = 0,
      this.arbitro = false})
      : contorno = Color.lerp(Marca.tinta, esquina, arbitro ? 0 : 0.08)!.withValues(alpha: 0.62),
        calzon = arbitro
            ? const Color(0xFF2B2E35)
            : pantalon ?? _tele(Color.lerp(esquina, const Color(0xFF221B1D), 0.3)!),
        calzonLuz = arbitro
            ? const Color(0xFF454A55)
            : franja ?? _tele(Color.lerp(pantalon ?? esquina, const Color(0xFFE8E2DC), 0.42)!),
        // Los guantes de MMA son negros; la esquina, en la cincha y el ribete.
        guante = arbitro ? const Color(0xFF3B4A7A) : _tele(Color.lerp(const Color(0xFF1E1C1D), esquina, 0.14)!);

  /// La ropa de su disciplina; null, la piel a la vista.
  Color? ropaTronco, ropaBrazos, ropaPiernas, cinturon, peto;

  /// Las protecciones de su reglamento, del color de su esquina: casco,
  /// empeineras con espinillera y guantillas.
  Color? casco, espinillera, manopla;

  /// Las zapatillas de quien va de calle (cinemáticas); descalzo, null.
  Color? calzado;

  /// Qué lleva en las manos: null, nada; 0, guantillas de MMA; 1, guantes.
  int? manos = 0;

  /// El que eligió el jugador al crear su peleador (lib/aspecto.dart).
  factory _Aspecto.elegido(AspectoElegido e, Color esquina, [Senales? s, Color? pantalon]) => _Aspecto._(
        esquina,
        _pieles[e.piel.clamp(0, _pieles.length - 1)],
        _conCanas(_pelos[e.pelo.clamp(0, _pelos.length - 1)], s),
        _Peinado.values[e.peinado.clamp(0, _Peinado.values.length - 1)],
        _Barba.values[e.barba.clamp(0, _Barba.values.length - 1)],
        tatuajeHombro: e.tatuajes == 1 || e.tatuajes == 3,
        tatuajeAntebrazo: e.tatuajes == 2 || e.tatuajes == 3,
        tatuajePecho: e.tatuajes == 4,
        coliflor: (s?.oreja ?? 0) > 0,
        senales: s,
        pantalon: pantalon ?? (e.pantalon == 0 ? null : kColoresDeRopa[e.pantalon - 1]),
        franja: e.franja == 0 ? null : kColoresDeRopa[e.franja - 1],
        cortePantalon: e.corte,
      );

  factory _Aspecto.de(String nombre, Color esquina, {_Aspecto? distintoDe}) {
    final AspectoElegido? elegido = AspectoElegido.registro[nombre];
    final Senales? s = Senales.registro[nombre];
    if (elegido != null) return _Aspecto.elegido(elegido, esquina, s, pantalonElegido[nombre]);
    int h = 7;
    for (final int c in nombre.trim().toLowerCase().codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    int piel = h % _pieles.length;
    final _Peinado peinado = _Peinado.values[(h ~/ 7) % _Peinado.values.length];
    // Si los dos salen con una piel parecida, el rival cambia de tono: que se les
    // distinga también por el cuerpo, no solo por el pantalón.
    if (distintoDe != null) {
      final int suya = _pieles.indexOf(distintoDe.piel);
      if ((piel - suya).abs() < 2) piel = (suya + 2 + h % 2) % _pieles.length;
    }
    // El pelo va con la piel: rubios y pelirrojos, solo en las pieles claras.
    // Platino, solo quien lo elige; canas, alguno.
    final int pelo = piel <= 1 ? (h ~/ 53) % (_pelos.length - 1) : ((h ~/ 53) % 9 == 0 ? 6 : (h ~/ 53) % 3);
    final int tatuajes = (h ~/ 977) % 6;
    return _Aspecto._(
      esquina,
      _pieles[piel],
      _conCanas(_pelos[pelo], s),
      peinado,
      _Barba.values[(h ~/ 211) % _Barba.values.length],
      tatuajeHombro: tatuajes == 1 || tatuajes == 3,
      tatuajeAntebrazo: tatuajes == 2 || tatuajes == 3,
      tatuajePecho: tatuajes == 4,
      coliflor: s == null ? (h ~/ 3001) % 3 == 0 : s.oreja > 0,
      senales: s,
      pantalon: pantalonElegido[nombre],
    );
  }

  /// El árbitro: camisa y pantalón oscuros, zapatos y guantes de nitrilo, y
  /// las canas cortas.
  static final _Aspecto arbitroDeLaJaula = _Aspecto._(
      AppColors.silver, const Color(0xFFD7A27C), const Color(0xFF8E8A84), _Peinado.rapado, _Barba.sombra,
      arbitro: true);

  Color get camisa => arbitro ? const Color(0xFF1C1F25) : ropaTronco ?? piel;
  Color get piernas => arbitro ? const Color(0xFF2B2E35) : piel;
  Color get pies => arbitro ? const Color(0xFF111215) : piel;
}

/// El color de una retransmisión: saturación al 88 %, contraste al 112 % y las
/// sombras un poco frías (diciembre de 2026, «que parezca un juego»). Se pone
/// una vez, en los colores de los luchadores ([_tele]) y en las imágenes de lo
/// quieto al grabarlas (`_Escena._alGrabar`); no como una capa encima de la escena entera,
/// que costaba una pasada más en cada fotograma.
const List<double> _matrizDeTele = [
  1.12 * (0.2126 * 0.12 + 0.88), 1.12 * 0.7152 * 0.12, 1.12 * 0.0722 * 0.12, 0, -0.12 * 128 - 2,
  1.12 * 0.2126 * 0.12, 1.12 * (0.7152 * 0.12 + 0.88), 1.12 * 0.0722 * 0.12, 0, -0.12 * 128,
  1.12 * 0.2126 * 0.12, 1.12 * 0.7152 * 0.12, 1.12 * (0.0722 * 0.12 + 0.88), 0, -0.12 * 128 + 3,
  0, 0, 0, 1, 0,
];

/// Un color con [_matrizDeTele].
Color _tele(Color c) {
  final List<double> m = _matrizDeTele;
  final double r = c.r * 255, g = c.g * 255, b = c.b * 255;
  int canal(int f) => (m[f] * r + m[f + 1] * g + m[f + 2] * b + m[f + 4]).round().clamp(0, 255);
  return Color.fromARGB((c.a * 255).round(), canal(0), canal(5), canal(10));
}

final List<Color> _pieles = [for (final Color c in _pielesDeVerdad) _tele(c)];
final List<Color> _pelos = [for (final Color c in _pelosDeVerdad) _tele(c)];

const List<Color> _pielesDeVerdad = kColoresDePiel;

/// Negro, castaños, rubio, pelirrojo, canoso y platino (lib/aspecto.dart).
const List<Color> _pelosDeVerdad = kColoresDePelo;

/// Lo de lejos (el brazo y la pierna del otro lado), en sombra.
Color _lejos(Color c) => Color.lerp(c, Marca.tinta, 0.3)!;

class _Efecto {
  final Offset donde;

  /// 0 recién dado, 1 ya apagado.
  final double edad;
  final double fuerza;
  final bool suelo;
  final int semilla;

  /// Hacia dónde va el golpe: 1 a la derecha, -1 a la izquierda.
  final double hacia;
  const _Efecto(this.donde, this.edad, this.fuerza, this.suelo, this.semilla, this.hacia);
}

/// Todo lo que se pinta en un instante.
class _Fotograma {
  final double seg, zoom;

  /// La cámara lenta del golpe que acaba (0-1) y lo que le duele a cada uno.
  final double lento, dueleActor, dueleReceptor;

  /// La cortinilla de la marca que abre cada momento (0-1), o -1.
  final double cortinilla;
  final Offset foco, temblor;
  final _Huesos actor, receptor;
  final _Huesos? arbitro;
  final _Capas capas;

  /// El brazo (1) o la pierna (2) de atrás del que actúa, pintados delante
  /// mientras pega con ellos.
  final int atrasDelante;

  /// Los guantes que agarran, encima de todo.
  final List<(bool, _Parte)> guantesEncima;

  /// El brazo que pasa por encima del otro, solo hasta el codo.
  final bool soloHombro;

  /// Lo del cuerpo a cuerpo de la jaula online (ver [_Clave]).
  final bool detrasA, detrasB, abrazo;
  final int? rodea;
  final List<(List<Offset>, double)> arcos;
  final double apuro;
  final Offset? dondeAprieta;
  final _Aspecto aspectoActor, aspectoReceptor;
  final List<_Efecto> efectos;
  final double fogonazo, rayos, segRotulo, confeti, bullicio;
  final Color colorConfeti;

  /// Los golpes gordos recientes (semilla y segundos que hace): el público
  /// saca fotos.
  final List<(int, double)> destellos;


  const _Fotograma({
    required this.seg,
    required this.lento,
    required this.cortinilla,
    required this.dueleActor,
    required this.dueleReceptor,
    required this.zoom,
    required this.foco,
    required this.temblor,
    required this.actor,
    required this.receptor,
    required this.arbitro,
    required this.capas,
    required this.atrasDelante,
    required this.guantesEncima,
    required this.soloHombro,
    this.detrasA = false,
    this.detrasB = false,
    this.abrazo = false,
    this.rodea,
    required this.arcos,
    required this.apuro,
    required this.dondeAprieta,
    required this.aspectoActor,
    required this.aspectoReceptor,
    required this.efectos,
    required this.fogonazo,
    required this.rayos,
    required this.segRotulo,
    required this.confeti,
    required this.colorConfeti,
    required this.bullicio,
    this.destellos = const [],
  });
}

/// Lo pequeño que se pinta a docenas (los trazos de los músculos y del sudor,
/// las motas, las gotas, el confeti), junto en una sola malla de triángulos.
///
/// Un fotograma eran unas mil órdenes sueltas (620 trazados): en un móvil de
/// verdad el vídeo no llegaba ni a 30 por segundo (diciembre de 2026). Cada
/// punta lleva su color, y el borde se funde a transparente: sale igual de
/// suave que un trazado, en una orden por capa.
class _Malla {
  _Malla._();
  static Float32List _xy = Float32List(1 << 13);
  static Int32List _col = Int32List(1 << 12);
  static Uint16List _idx = Uint16List(1 << 14);
  static int _nv = 0, _ni = 0;

  /// Con ella abierta, [_Escena._trazo] va a la malla y no al lienzo.
  static bool abierta = false;

  static final Paint _pincel = Paint();

  static void abrir() => abierta = true;

  /// Pinta lo juntado y la deja vacía (y cerrada).
  static void volcar(Canvas c) {
    abierta = false;
    _pintar(c);
  }

  static void _pintar(Canvas c) {
    if (_ni > 0) {
      final ui.Vertices v = ui.Vertices.raw(ui.VertexMode.triangles, Float32List.sublistView(_xy, 0, _nv * 2),
          colors: Int32List.sublistView(_col, 0, _nv), indices: Uint16List.sublistView(_idx, 0, _ni));
      c.drawVertices(v, BlendMode.dst, _pincel);
      v.dispose();
    }
    _nv = 0;
    _ni = 0;
  }

  static void _hueco(int v, int i) {
    if ((_nv + v) * 2 > _xy.length) {
      _xy = Float32List(_xy.length * 2)..setAll(0, _xy);
      _col = Int32List(_col.length * 2)..setAll(0, _col);
    }
    if (_ni + i > _idx.length) _idx = Uint16List(_idx.length * 2)..setAll(0, _idx);
  }

  static int _punta(double x, double y, int color) {
    _xy[_nv * 2] = x;
    _xy[_nv * 2 + 1] = y;
    _col[_nv] = color;
    return _nv++;
  }

  static void _tri(int a, int b, int c) {
    _idx[_ni] = a;
    _idx[_ni + 1] = b;
    _idx[_ni + 2] = c;
    _ni += 3;
  }

  static int _argb(Color c, [double fuerza = 1]) => c.withValues(alpha: c.a * fuerza).toARGB32();

  /// Un trazo de pincel de [a] a [b] con el paso en [k] (el control de la
  /// curva): grueso en medio y afilado en las puntas. [f], lo que se funde el borde.
  static void lente(Offset a, Offset k, Offset b, double grueso, Color color, {double f = 0.0012}) {
    final double dx = b.dx - a.dx, dy = b.dy - a.dy, l = sqrt(dx * dx + dy * dy);
    if (l < 1e-6) return;
    final double nx = -dy / l, ny = dx / l;
    const int tramos = 6;
    if (_nv > 60000) return;
    _hueco((tramos + 1) * 4, tramos * 18);
    final int base = _nv, nada = _argb(color, 0), lleno = _argb(color);
    for (int i = 0; i <= tramos; i++) {
      final double t = i / tramos, u = 1 - t;
      final double x = u * u * a.dx + 2 * u * t * k.dx + t * t * b.dx, y = u * u * a.dy + 2 * u * t * k.dy + t * t * b.dy;
      final double w = 2 * u * t * grueso, dentro = max(0, w - f / 2), fuera = w + f / 2;
      final double fuerza = w / (f * 0.6);
      final int color = fuerza >= 1 ? lleno : _argb(_deInt(lleno), fuerza);
      _punta(x - nx * fuera, y - ny * fuera, nada);
      _punta(x - nx * dentro, y - ny * dentro, color);
      _punta(x + nx * dentro, y + ny * dentro, color);
      _punta(x + nx * fuera, y + ny * fuera, nada);
    }
    for (int i = 0; i < tramos; i++) {
      final int p = base + i * 4;
      for (int j = 0; j < 3; j++) {
        _tri(p + j, p + j + 1, p + j + 4);
        _tri(p + j + 1, p + j + 5, p + j + 4);
      }
    }
  }

  static Color _deInt(int c) => Color(c);

  static final List<(double, double)> _rueda = [for (int i = 0; i < 8; i++) (cos(i * pi / 4), sin(i * pi / 4))];

  /// Un punto de radio [r] con el borde fundido.
  static void disco(double x, double y, double r, Color color, double f) {
    if (_nv > 60000) return;
    _hueco(17, 72);
    final int nada = _argb(color, 0), lleno = _argb(color);
    final int centro = _punta(x, y, lleno);
    final double dentro = max(0, r - f / 2), fuera = r + f / 2;
    for (final (double cx, double cy) in _rueda) {
      _punta(x + cx * dentro, y + cy * dentro, lleno);
      _punta(x + cx * fuera, y + cy * fuera, nada);
    }
    for (int i = 0; i < 8; i++) {
      final int p = centro + 1 + i * 2, q = centro + 1 + ((i + 1) % 8) * 2;
      _tri(centro, p, q);
      _tri(p, p + 1, q);
      _tri(p + 1, q + 1, q);
    }
  }

  /// Un rectángulo de [w] por [h] girado [giro] alrededor de su centro.
  static void papel(double x, double y, double w, double h, double giro, Color color) {
    if (_nv > 60000) return;
    _hueco(4, 6);
    final double c = cos(giro), s = sin(giro), ax = c * w / 2, ay = s * w / 2, bx = -s * h / 2, by = c * h / 2;
    final int k = color.toARGB32();
    final int p = _punta(x - ax - bx, y - ay - by, k);
    _punta(x + ax - bx, y + ay - by, k);
    _punta(x + ax + bx, y + ay + by, k);
    _punta(x - ax + bx, y - ay + by, k);
    _tri(p, p + 1, p + 2);
    _tri(p, p + 2, p + 3);
  }
}

// Los difuminados con MaskFilter eran lo más caro de pintar del resumen: cada
// uno pide a la tarjeta gráfica una pasada aparte, y un luchador llevaba una
// docena. Medido en el emulador (diciembre de 2026): de 70-130 ms por
// fotograma a unos 16. Se imitan con degradados y bordes a media luz, que
// cuestan casi nada y se ven igual de suaves.

/// Un óvalo con el borde difuminado unos [sigma]: un degradado radial.
void _ovaloSuave(Canvas c, Rect r, Color color, double sigma) {
  final Rect fuera = r.inflate(sigma * 1.6);
  final double rx = fuera.width / 2, ry = fuera.height / 2;
  if (rx <= 0 || ry <= 0 || color.a <= 0) return;
  final double corto = min(rx, ry);
  final double nucleo = (1 - sigma * 3.2 / corto).clamp(0.0, 0.92);
  c.save();
  c.translate(fuera.center.dx, fuera.center.dy);
  c.scale(rx / corto, ry / corto);
  c.drawCircle(
    Offset.zero,
    corto,
    Paint()
      ..shader = RadialGradient(
        colors: [color, color, color.withValues(alpha: color.a * 0.4), color.withValues(alpha: 0)],
        stops: [0, nucleo, nucleo + (1 - nucleo) * 0.5, 1],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: corto)),
  );
  c.restore();
}

/// Una franja horizontal con los bordes de arriba y abajo difuminados.
void _franjaSuave(Canvas c, Rect r, Color color, double sigma) {
  final Rect fuera = Rect.fromLTRB(r.left, r.top - sigma * 1.6, r.right, r.bottom + sigma * 1.6);
  final double k = (sigma * 3.2 / fuera.height).clamp(0.0, 0.5);
  c.drawRect(
    fuera,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0), color, color, color.withValues(alpha: 0)],
        stops: [0, k, 1 - k, 1],
      ).createShader(fuera),
  );
}

class _Escena extends CustomPainter {
  final _Fotograma f;

  /// En la pelea entera, más cerca que en los planos: en un móvil, de lejos no
  /// se distingue qué está haciendo cada uno.
  final bool deCerca;
  _Escena(this.f, {this.deCerca = false});

  double _zoom(Size s) {
    if (!deCerca) return f.zoom;
    final double u = _unidad(s);
    // Sin que los pies se salgan por abajo, ni ninguno de los dos por un lado,
    // ni por arriba cuando a uno lo levantan.
    double arriba = 0;
    for (final _Huesos h in [f.actor, f.receptor]) {
      for (final double y in [h.cabeza.dy - 0.12, h.punoD.dy, h.punoT.dy, h.pieD.dy, h.pieT.dy, h.cadera.dy]) {
        arriba = min(arriba, y);
      }
    }
    final double porArriba = 0.58 * s.height / (u * max(0.2, f.foco.dy - arriba));
    final double separados = (f.actor.cadera.dx - f.receptor.cadera.dx).abs();
    final double porAbajo = 0.37 * s.height / (u * max(0.2, -f.foco.dy));
    final double porLosLados = s.width / (u * max(1.9, separados + 0.9));
    return max(f.zoom, min(f.zoom * 1.55, min(1.85, min(porArriba, min(porAbajo, porLosLados)))));
  }

  static const double _radioLona = 1.7, _aplaste = 0.22, _altoReja = 0.95;
  static final _Aspecto _ref = _Aspecto.arbitroDeLaJaula;

  @override
  void paint(Canvas canvas, Size s) {
    _ultimaEscena = s;
    final double u = _unidad(s);
    // En una tableta, algo menos que lo justo: son sesenta y no se nota.
    _pixelesDeCabeza = min(900, u * _densidad() * _zoomMaximo);
    final double sueloEnPantalla = _sueloDe(s);
    final double zoom = _zoom(s);
    // Paralaje: el pabellón se mueve menos que la jaula cuando la cámara se
    // desplaza, y el público de delante, más.
    final Offset par = Offset(-f.foco.dx * u * zoom * 0.18, -(f.foco.dy + 0.45) * u * 0.12) + f.temblor * 0.35;
    _fondo(canvas, s, sueloEnPantalla, par);
    if (f.destellos.isNotEmpty) _flashes(canvas, s, par);

    canvas.save();
    canvas.translate(s.width / 2 + f.temblor.dx, s.height * 0.60 + f.temblor.dy);
    canvas.scale(zoom * u);
    canvas.translate(-f.foco.dx, -f.foco.dy);
    _laJaulaEn(canvas, s);
    if (deCerca) _luzSobreEllos(canvas);
    _losDibujados(canvas);
    final Offset? aprieta = f.dondeAprieta;
    if (aprieta != null) _apuro(canvas, aprieta, f.apuro);
    for (final e in f.efectos) {
      e.suelo ? _polvo(canvas, e) : _impacto(canvas, e);
    }
    canvas.restore();
    _loDeEncima(canvas, s);
  }

  /// Los flashes de la grada, cada uno en su sitio y con su instante.
  void _flashes(Canvas canvas, Size s, Offset par) {
    if (_recinto.tipo == TipoDeArena.calle) return;
    for (final (int semilla, double edad) in f.destellos) {
      final Random r = Random(semilla);
      final int cuantos = _recinto.tipo == TipoDeArena.pabellon ? 4 : 9;
      for (int i = 0; i < cuantos; i++) {
        final double x = s.width * r.nextDouble() + par.dx * _paralajePabellon;
        final double y = s.height * (0.1 + 0.27 * r.nextDouble()) + par.dy * _paralajePabellon;
        final double suyo = edad - 0.45 * r.nextDouble();
        if (suyo < 0 || suyo > 0.12) continue;
        final double v = 1 - suyo / 0.12;
        _Malla.disco(x, y, 6, Colors.white.withValues(alpha: 0.22 * v), 9);
        _Malla.disco(x, y, 1.6, Colors.white.withValues(alpha: 0.95 * v), 1);
        _Malla.papel(x, y, 13 * v, 0.9, 0, Colors.white.withValues(alpha: 0.6 * v));
        _Malla.papel(x, y, 0.9, 13 * v, 0, Colors.white.withValues(alpha: 0.6 * v));
      }
    }
    _Malla.volcar(canvas);
  }

  /// Un cañón de luz detrás de los dos: en los sitios oscuros, sin él se
  /// confundían con la grada.
  static final Paint _canon = Paint()
    ..shader = ui.Gradient.radial(Offset.zero, 1.15,
        const [Color(0x40FFF1D0), Color(0x1EFFF1D0), Color(0x00FFF1D0)], const [0, 0.55, 1]);

  void _luzSobreEllos(Canvas canvas) {
    final _Huesos a = f.actor, b = f.receptor;
    canvas.save();
    canvas.translate((a.cadera.dx + b.cadera.dx + a.cuello.dx + b.cuello.dx) / 4,
        (a.cadera.dy + b.cadera.dy + a.cuello.dy + b.cuello.dy) / 4);
    canvas.scale(1, 0.8);
    canvas.drawCircle(Offset.zero, 1.15, _canon);
    canvas.restore();
  }

  /// Los luchadores dibujados, con sus sombras y estelas.
  void _losDibujados(Canvas canvas) {
    final _Huesos? arb = f.arbitro;
    // El árbitro va por detrás de ellos: un paso al fondo y algo más pequeño,
    // como se ve en una retransmisión.
    if (arb != null) {
      // Si pasa por detrás de ellos, más lejos: que no parezca que los cruza.
      final double cerca = (1 - (arb.cadera.dx - (f.actor.cadera.dx + f.receptor.cadera.dx) / 2).abs() / 0.7).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(arb.cadera.dx, -0.05 - 0.07 * cerca);
      canvas.scale(0.93 - 0.08 * cerca);
      canvas.translate(-arb.cadera.dx, 0);
      _sombra(canvas, arb);
      _luchador(canvas, arb, _ref, 0);
      canvas.restore();
    }
    for (final h in [f.receptor, f.actor]) {
      _sombra(canvas, h);
    }
    final _Huesos ha = f.actor, hr = f.receptor;
    final _Aspecto aa = f.aspectoActor, ar = f.aspectoReceptor;
    final double da = f.dueleActor, dr = f.dueleReceptor;
    final int atras = f.atrasDelante;
    // Lo que va por detrás del rival se pinta antes que nadie.
    final bool da0 = f.detrasA, db0 = f.detrasB;
    if (da0) _luchador(canvas, ha, aa, da, soloBrazoAtras: true);
    if (db0) _luchador(canvas, hr, ar, dr, soloBrazoAtras: true);
    switch (f.capas) {
      case _Capas.receptorDelante:
        _luchador(canvas, ha, aa, da, atrasDelante: atras, sinBrazoAtras: da0);
        _luchador(canvas, hr, ar, dr, sinBrazoAtras: db0);
        if (f.rodea == null) _luchador(canvas, ha, aa, da, soloBrazo: true, soloHombro: f.soloHombro);
      case _Capas.brazoDelReceptor:
        _luchador(canvas, hr, ar, dr, sinBrazoAtras: db0);
        _luchador(canvas, ha, aa, da, atrasDelante: atras, sinBrazoAtras: da0);
        // La cara asoma entre las piernas y el brazo estirado va encima.
        _luchador(canvas, hr, ar, dr, soloCabeza: true);
        _luchador(canvas, hr, ar, dr, soloBrazo: true);
      case _Capas.cabezaDelReceptor:
        _luchador(canvas, hr, ar, dr, sinBrazoAtras: db0);
        _luchador(canvas, ha, aa, da, atrasDelante: atras, sinBrazoAtras: da0);
        _luchador(canvas, hr, ar, dr, soloCabeza: true);
      case _Capas.normal:
        _luchador(canvas, hr, ar, dr, sinBrazoAtras: db0);
        _luchador(canvas, ha, aa, da, atrasDelante: atras, sinBrazoAtras: da0);
        if (f.abrazo && f.rodea == null) _luchador(canvas, hr, ar, dr, soloBrazo: true);
    }
    if (f.rodea != null) {
      _luchador(canvas, f.rodea == 0 ? ha : hr, f.rodea == 0 ? aa : ar, 0, soloBrazo: true, soloHombro: true);
    }
    // Las manos que agarran, por encima de lo que agarran.
    for (final (bool delActor, _Parte mano) in f.guantesEncima) {
      _luchador(canvas, delActor ? ha : hr, delActor ? aa : ar, 0, soloGuante: mano);
    }
    // Las estelas, por encima: por detrás las tapa el propio brazo.
    for (final (puntos, alfa) in f.arcos) {
      _arco(canvas, puntos, f.aspectoActor.esquina, alfa);
    }
  }

  /// Lo que va por delante de la jaula: el público, la viñeta, los rayos, la
  /// cámara lenta, el fogonazo, el confeti y la cortinilla.
  static final Paint _vineta = Paint();
  static Size? _vinetaPara;

  void _loDeEncima(Canvas canvas, Size s) {
    final double u = _unidad(s);
    // El público de las primeras filas, a contraluz, por debajo del canto.
    final double zoom = _zoom(s);
    final double bordeLona = s.height * 0.60 + f.temblor.dy + (0.4455 - f.foco.dy) * zoom * u;
    // (El escenario renderizado no lo lleva: sería dibujo sobre foto.)
    _publicoDelante(canvas, s, bordeLona, Offset(-f.foco.dx * u * zoom * 0.45, 0) + f.temblor);

    // Encima de todo: la viñeta, los rayos del rótulo, el fogonazo y el confeti.
    final Rect r = Offset.zero & s;
    // La viñeta se hace una vez por tamaño de pantalla, no en cada fotograma.
    if (_vinetaPara != s) {
      _vinetaPara = s;
      _vineta.shader = RadialGradient(
        center: const Alignment(0, 0.1),
        radius: 0.95,
        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
        stops: const [0.55, 1],
      ).createShader(r);
    }
    canvas.drawRect(r, _vineta);
    if (f.rayos > 0) {
      canvas.save();
      final Offset c = Offset(s.width / 2, s.height * 0.13);
      canvas.translate(c.dx, c.dy);
      canvas.rotate(f.segRotulo * 0.25);
      Marca.rayos(canvas, Offset.zero, s.width * 0.75, Marca.oro.withValues(alpha: 0.10 * f.rayos), cuantos: 18);
      canvas.restore();
    }
    if (f.lento > 0) {
      // La repetición a cámara lenta: el color se apaga un poco y entran las
      // franjas de cine.
      final double k = Curves.easeOut.transform(f.lento);
      canvas.drawRect(r, Paint()..color = const Color(0xFF0A1420).withValues(alpha: 0.16 * k));
      final double franja = s.height * 0.075 * k;
      final Paint negro = Paint()..color = Colors.black.withValues(alpha: 0.9);
      canvas.drawRect(Rect.fromLTWH(0, 0, s.width, franja), negro);
      canvas.drawRect(Rect.fromLTWH(0, s.height - franja, s.width, franja), negro);
    }
    if (f.fogonazo > 0) canvas.drawRect(r, Paint()..color = AppColors.chalk.withValues(alpha: f.fogonazo));
    if (f.confeti >= 0) _confeti(canvas, s);
    if (f.cortinilla >= 0) _pasaLaCortinilla(canvas, s, f.cortinilla);
  }

  /// La del pantalón mide unos píxeles: una imagen hecha una vez, y no doce
  /// trazados en cada fotograma.
  static ui.Image? _emblema;
  static void _emblemaDelCalzon(Canvas c, Offset p, double r) {
    const double lado = 48;
    final ui.Image im = _emblema ??= () {
      final ui.PictureRecorder g = ui.PictureRecorder();
      jaulaDeOro(Canvas(g), const Offset(lado / 2, lado / 2), lado / 2.4);
      final ui.Picture d = g.endRecording();
      final ui.Image i = d.toImageSync(lado.toInt(), lado.toInt());
      d.dispose();
      return i;
    }();
    c.drawImageRect(im, const Rect.fromLTWH(0, 0, lado, lado), Rect.fromCircle(center: p, radius: r * 1.2), _imagenMedia);
  }

  static final Paint _imagenMedia = Paint()..filterQuality = FilterQuality.medium;

  /// La jaula de oro del emblema de la marca, en pequeño.
  static void jaulaDeOro(Canvas canvas, Offset c, double r) {
    final Rect caja = Rect.fromCircle(center: c, radius: r);
    canvas.drawPath(Marca.octogono(c.translate(0, r * 0.07), r), Paint()..color = const Color(0x59000000));
    canvas.drawPath(Marca.octogono(c, r), Paint()..color = Marca.tinta);
    canvas.drawPath(Marca.octogono(c, r * 0.92), Paint()..shader = Marca.metal.createShader(caja));
    canvas.drawPath(Marca.octogono(c, r * 0.8), Paint()..color = Marca.tinta);
    canvas.save();
    canvas.clipPath(Marca.octogono(c, r * 0.74));
    canvas.drawRect(
      caja,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFEF4), Color(0xFFFFE95C), Color(0xFFFFB800)],
          stops: [0, 0.6, 1],
        ).createShader(caja),
    );
    Marca.rayos(canvas, c, r * 0.8, Colors.white.withValues(alpha: 0.5), cuantos: 12);
    canvas.restore();
  }

  /// La cortinilla que abre cada momento, como las de la tele: una banda de
  /// fuego inclinada, con la malla y el emblema, que cruza la pantalla.
  void _pasaLaCortinilla(Canvas canvas, Size s, double k) {
    final double e = Curves.easeInOutCubic.transform(k.clamp(0.0, 1.0));
    final double ancho = s.width * 0.72, inclina = s.height * 0.32;
    final double x = -ancho - inclina + (s.width + 2 * ancho + 2 * inclina) * e;
    final Path banda = Path()
      ..moveTo(x + inclina, 0)
      ..lineTo(x + inclina + ancho, 0)
      ..lineTo(x + ancho, s.height)
      ..lineTo(x, s.height)
      ..close();
    final Rect caja = Rect.fromLTWH(x, 0, ancho + inclina, s.height);
    canvas.drawPath(
      banda,
      Paint()
        ..shader = const LinearGradient(
          colors: [Marca.sangre, Marca.fuego, Marca.brasa, Marca.fuego, Marca.sangre],
          stops: [0, 0.28, 0.5, 0.72, 1],
        ).createShader(caja),
    );
    final Offset centro = Offset(x + inclina / 2 + ancho / 2, s.height / 2);
    canvas.save();
    canvas.clipPath(banda);
    Marca.rayos(canvas, centro, s.height, const Color(0xFFFFB02E).withValues(alpha: 0.2));
    Marca.malla(canvas, s, Colors.white.withValues(alpha: 0.07), paso: 22);
    canvas.restore();
    // Los cantos: tinta y oro.
    for (final (Offset a, Offset b) in [
      (Offset(x + inclina, 0), Offset(x, s.height)),
      (Offset(x + inclina + ancho, 0), Offset(x + ancho, s.height)),
    ]) {
      canvas.drawLine(a, b, Paint()
        ..color = Marca.tinta
        ..strokeWidth = 11);
      canvas.drawLine(a, b, Paint()
        ..color = Marca.oro
        ..strokeWidth = 5);
    }
    jaulaDeOro(canvas, centro, min(s.width, s.height) * 0.16);
  }

  /// Las primeras filas, delante de la cámara: siluetas con la luz del
  /// octógono en el pelo y algún móvil grabando.
  void _publicoDelante(Canvas canvas, Size s, double borde, Offset par) {
    final double arriba = max(borde + s.height * 0.012, s.height * 0.7);
    // Sin sitio para las cabezas solo asomarían los móviles, como cuadros
    // blancos sueltos.
    if (s.height - arriba < s.width * 0.14) return;
    final Rect zona = Rect.fromLTRB(0, arriba - 40, s.width, s.height);
    canvas.drawRect(
      zona,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0), Colors.black.withValues(alpha: 0.6)],
          stops: const [0, 0.4],
        ).createShader(zona),
    );
    // Las siluetas no cambian: una imagen, que se corre con la cámara.
    final ui.Image im = _siluetas(s);
    // Contra el borde la cámara se va mucho de lado: sin dejar hueco.
    canvas.drawImageRect(im, Rect.fromLTWH(0, 0, im.width.toDouble(), im.height.toDouble()),
        Rect.fromLTWH(par.dx.clamp(-_margenPublico, _margenPublico) - _margenPublico, arriba - _margenPublico, s.width + 2 * _margenPublico, _altoPublico(s)),
        _imagenSuave);
  }

  static ui.Image? _publico;
  static Size _publicoDe = Size.zero;
  static const double _margenPublico = 60;
  static double _altoPublico(Size s) => _margenPublico + s.width * 0.42;

  static ui.Image _siluetas(Size s) {
    final ui.Image? hecha = _publico;
    if (hecha != null && (_publicoDe.width - s.width).abs() < 1) return hecha;
    // Tan cerca de la cámara van fuera de foco: a menos resolución no se nota.
    final double k = min(2, _densidad());
    final ui.PictureRecorder grabadora = ui.PictureRecorder();
    final Canvas canvas = Canvas(grabadora)
      ..scale(k)
      ..translate(_margenPublico, _margenPublico);
    _pintarSiluetas(canvas, s);
    final ui.Picture dibujo = grabadora.endRecording();
    final ui.Image imagen =
        dibujo.toImageSync(((s.width + 2 * _margenPublico) * k).ceil(), (_altoPublico(s) * k).ceil());
    dibujo.dispose();
    _publico?.dispose();
    _publico = imagen;
    _publicoDe = s;
    return imagen;
  }

  static void _pintarSiluetas(Canvas canvas, Size s) {
    final Random rnd = Random(23);
    const Color silueta = Color(0xFF080306);
    // Tan cerca de la cámara, fuera de foco.
    // (Sin MaskFilter: el borde a media luz y el halo hacen de desenfoque.)
    final Paint cuerpo = Paint()..color = silueta;
    final Paint cuerpoBorde = Paint()
      ..color = silueta.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4;
    final Paint luzHalo = Paint()
      ..color = Marca.oroClaro.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final Paint luz = Paint()
      ..color = Marca.oroClaro.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 9; i++) {
      final double radio = s.width * (0.05 + rnd.nextDouble() * 0.024);
      final double x = s.width * (-0.06 + i * 0.145) + (rnd.nextDouble() - 0.5) * 18;
      final double y = radio * (1.0 + rnd.nextDouble() * 1.0);
      final bool movil = rnd.nextDouble() < 0.32;
      final double lado = rnd.nextBool() ? 1 : -1;
      final Offset cabeza = Offset(x, y);
      if (movil) {
        // El brazo levantado y el móvil grabando.
        final Offset m = cabeza + Offset(radio * 1.35 * lado, -radio * 1.5);
        canvas.drawLine(m + Offset(0, radio * 0.5), cabeza + Offset(radio * 0.9 * lado, radio * 1.8), Paint()
          ..color = silueta
          ..strokeWidth = radio * 0.5
          ..strokeCap = StrokeCap.round);
        final RRect tel = RRect.fromRectAndRadius(
            Rect.fromCenter(center: m, width: radio * 0.72, height: radio * 1.25), Radius.circular(radio * 0.12));
        canvas.drawRRect(tel.inflate(radio * 0.5), Paint()..color = const Color(0xFFCFE2FF).withValues(alpha: 0.08));
        canvas.drawRRect(tel, Paint()..color = const Color(0xFFDCE9FF).withValues(alpha: 0.85));
      }
      final Rect torso = Rect.fromCenter(center: cabeza + Offset(0, radio * 2.2), width: radio * 4.6, height: radio * 2.8);
      canvas.drawOval(torso, cuerpo);
      canvas.drawOval(torso, cuerpoBorde);
      canvas.drawCircle(cabeza, radio, cuerpo);
      canvas.drawCircle(cabeza, radio, cuerpoBorde);
      final Rect arco = Rect.fromCircle(center: cabeza, radius: radio * 0.96);
      canvas.drawArc(arco, pi * 1.12, pi * 0.76, false, luzHalo);
      canvas.drawArc(arco, pi * 1.12, pi * 0.76, false, luz);
    }
  }

  // Lo que no se mueve, pintado una vez. El pabellón, la lona y la reja no
  // cambian de un fotograma a otro: solo los mueve la cámara. Pintados como
  // vectores en cada fotograma eran más de la mitad de lo que costaba pintar el
  // resumen (medido en diciembre de 2026); ahora son dos imágenes por tamaño de
  // pantalla, y en cada fotograma solo se pinta lo que se mueve encima.

  /// Los píxeles de verdad por punto de pantalla.
  static double _densidad() => ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 2;

  /// Una altura de luchador, en puntos, para una escena de este tamaño.
  static double _unidad(Size s) => min(s.height * 0.40, s.width * 0.46);

  static final Paint _imagenSuave = Paint()..filterQuality = FilterQuality.low;

  /// El color de tele, que se queda grabado en las imágenes de lo quieto al
  /// hacerlas (una vez por tamaño): en cada fotograma no cuesta nada.
  static final Paint _alGrabar = Paint()..colorFilter = const ColorFilter.matrix(_matrizDeTele);

  /// Prepara las imágenes de lo que no se mueve para una escena de este tamaño.
  static void prepararLoQuieto(Size s) {
    _siluetas(s);
    if (_elPabellonVale(s) &&
        _lugarDeLaImagen == _lugarDelOnline &&
        _recintoDeLaJaula == _recinto &&
        (_jaulaDe - _unidad(s)).abs() < 0.5) {
      return;
    }
    _lasGradas(s);
    _elPabellon(s);
    _laJaula(s);
  }

  // ── El pabellón ──

  static ui.Image? _pabellon;
  static Size _pabellonDe = Size.zero;

  /// Lo que sobra por cada lado, para que el paralaje no enseñe el borde.
  static const double _margenPabellon = 48;

  /// Cuánto sigue el pabellón a la cámara (el paralaje).
  static const double _paralajePabellon = 0.5;

  static bool _elPabellonVale(Size s) =>
      _pabellon != null &&
      _recintoDelPabellon == _recinto &&
      (_pabellonDe.width - s.width).abs() < 1 &&
      (_pabellonDe.height - s.height).abs() < 1;

  /// El escenario de las imágenes guardadas.
  static Recinto? _recintoDelPabellon, _recintoDeLaJaula;

  /// El tamaño de verdad de la escena la última vez que se pintó: con él se
  /// preparan las imágenes antes de abrir el resumen.
  static Size? _ultimaEscena;
  static Size? escenaDe(Size pantalla) => _ultimaEscena?.width == pantalla.width ? _ultimaEscena : null;

  static double _sueloDe(Size s) => s.height * 0.60 + 0.45 * _unidad(s);

  static ui.Image _elPabellon(Size s) {
    final ui.Image? hecha = _pabellon;
    if (hecha != null && _elPabellonVale(s)) return hecha;
    final double k = _densidad();
    final ui.PictureRecorder grabadora = ui.PictureRecorder();
    final Canvas c = Canvas(grabadora);
    c.scale(k);
    c.translate(_margenPabellon, _margenPabellon);
    c.saveLayer(null, _alGrabar);
    _pabellonQuieto(c, s, _sueloDe(s));
    c.restore();
    final ui.Picture dibujo = grabadora.endRecording();
    final ui.Image imagen = dibujo.toImageSync(
        ((s.width + 2 * _margenPabellon) * k).ceil(), ((s.height + 2 * _margenPabellon) * k).ceil());
    dibujo.dispose();
    _pabellon?.dispose();
    _pabellon = imagen;
    _pabellonDe = s;
    _recintoDelPabellon = _recinto;
    return imagen;
  }

  void _fondo(Canvas canvas, Size s, double suelo, Offset par) {
    final Offset o = par * _paralajePabellon;
    final ui.Image pabellon = _elPabellon(s);
    canvas.drawImageRect(
      pabellon,
      Rect.fromLTWH(0, 0, pabellon.width.toDouble(), pabellon.height.toDouble()),
      Rect.fromLTWH(-_margenPabellon + o.dx, -_margenPabellon + o.dy, s.width + 2 * _margenPabellon,
          s.height + 2 * _margenPabellon),
      _imagenSuave,
    );
    canvas.save();
    canvas.translate(o.dx, o.dy);
    _pabellonVivo(canvas, s, suelo);
    canvas.restore();
  }

  /// El pabellón quieto: el fondo, el humo, las gradas, el anillo de
  /// pantallas, los haces de los focos y la parrilla del techo.
  static void _pabellonQuieto(Canvas canvas, Size s, double suelo) {
    final Recinto sitio = _recinto;
    if (sitio.tipo == TipoDeArena.calle) {
      pintarCalleDeFondo(canvas, s, suelo, _margenPabellon, sitio);
      return;
    }
    if (sitio.tipo == TipoDeArena.pabellon) {
      pintarPolideportivo(canvas, s, suelo, _margenPabellon, sitio);
      return;
    }
    final double w = s.width, h = s.height;
    final Rect r = (Offset.zero & s).inflate(_margenPabellon);
    // El pabellón a oscuras, con el vino de la marca hacia la jaula.
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF060205),
            Color.lerp(Marca.tinta, Marca.sangre, 0.2)!,
            Color.lerp(Marca.tinta, Marca.sangre, 0.42)!,
            AppColors.bg,
          ],
          stops: const [0, 0.3, 0.52, 1],
        ).createShader(Offset.zero & s),
    );
    // El humo encendido sobre la jaula.
    final Offset brillo = Offset(w / 2, h * 0.44);
    final Rect cajaBrillo = Rect.fromCircle(center: brillo, radius: w * 0.8);
    canvas.drawRect(
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [Marca.brasa.withValues(alpha: 0.16), Marca.fuego.withValues(alpha: 0.05), Colors.transparent],
          stops: const [0, 0.45, 1],
        ).createShader(cajaBrillo),
    );
    // Las gradas, desenfocadas como las saca la cámara que enfoca la jaula.
    final ui.Image gradas = _lasGradas(s);
    canvas.drawImageRect(
      gradas,
      Rect.fromLTWH(0, 0, gradas.width.toDouble(), gradas.height.toDouble()),
      Rect.fromLTWH(-_margenGradas, h * 0.105, w + 2 * _margenGradas, h * _altoGradas),
      _imagenSuave,
    );
    // El anillo de pantallas que rodea la jaula (la marca que corre por
    // encima va en lo que se mueve).
    final double yLed = h * 0.5, alto = max(6.0, h * 0.02);
    final Rect led = Rect.fromLTWH(-_margenPabellon, yLed, w + 2 * _margenPabellon, alto);
    _franjaSuave(canvas, led.inflate(alto * 0.7), Marca.fuego.withValues(alpha: 0.12), alto);
    canvas.drawRect(
      led,
      Paint()
        ..shader = const LinearGradient(
          colors: [Marca.sangre, Marca.fuego, Marca.brasa, Marca.fuego, Marca.sangre],
          stops: [0, 0.3, 0.5, 0.7, 1],
        ).createShader(Rect.fromLTWH(0, yLed, w, alto)),
    );
    canvas.drawLine(Offset(-_margenPabellon, yLed), Offset(w + _margenPabellon, yLed), Paint()
      ..color = Marca.oroClaro.withValues(alpha: 0.45)
      ..strokeWidth = 1);
    // Los haces de los focos, que bajan juntándose sobre el octógono.
    final double yFoco = h * 0.05;
    final List<double> focos = [for (int i = 0; i < 6; i++) w * (0.09 + i * 0.164)];
    for (final double fx in focos) {
      final double cx = w / 2 + (fx - w / 2) * 0.3;
      final Path haz = Path()
        ..moveTo(fx - 4, yFoco)
        ..lineTo(fx + 4, yFoco)
        ..lineTo(cx + w * 0.11, suelo)
        ..lineTo(cx - w * 0.11, suelo)
        ..close();
      canvas.drawPath(
        haz,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Marca.oroClaro.withValues(alpha: 0.13), Marca.oroClaro.withValues(alpha: 0.015)],
          ).createShader(Rect.fromLTRB(0, yFoco, w, suelo)),
      );
    }
    // La parrilla del techo y sus focos.
    canvas.drawRect(
        Rect.fromLTWH(-_margenPabellon, yFoco - 6, w + 2 * _margenPabellon, 12), Paint()..color = const Color(0xFF0A0508));
    final Paint celosia = Paint()
      ..color = const Color(0xFF2B1A21)
      ..strokeWidth = 1;
    for (double x = -_margenPabellon - 12; x < w + _margenPabellon + 12; x += 12) {
      canvas.drawLine(Offset(x, yFoco - 6), Offset(x + 12, yFoco + 6), celosia);
    }
    canvas.drawLine(Offset(-_margenPabellon, yFoco - 6), Offset(w + _margenPabellon, yFoco - 6), celosia);
    canvas.drawLine(Offset(-_margenPabellon, yFoco + 6), Offset(w + _margenPabellon, yFoco + 6), celosia);
    for (final double fx in focos) {
      final Offset l = Offset(fx, yFoco + 3);
      canvas.drawCircle(
        l,
        24,
        Paint()
          ..shader = RadialGradient(colors: [Marca.oroClaro.withValues(alpha: 0.42), Marca.oroClaro.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: l, radius: 24)),
      );
      final Paint destello = Paint()
        ..color = Marca.oroClaro.withValues(alpha: 0.35)
        ..strokeWidth = 1;
      canvas.drawLine(l - const Offset(18, 0), l + const Offset(18, 0), destello);
      canvas.drawLine(l - const Offset(0, 10), l + const Offset(0, 12), destello);
      canvas.drawCircle(l, 6.5, Paint()..color = Marca.tinta);
      canvas.drawCircle(l, 4.2, Paint()..color = const Color(0xFFFFFBE6));
    }
    pintarGala(canvas, s, suelo, _margenPabellon, sitio);
  }

  /// Lo que se mueve en el pabellón: los flashes de los móviles, la marca que
  /// corre por el anillo de pantallas y el polvo en la luz.
  void _pabellonVivo(Canvas canvas, Size s, double suelo) {
    final double w = s.width, h = s.height;
    // Los flashes de los móviles; en lo gordo, más.
    final Random flashes = Random(11);
    // En el polideportivo, cuatro móviles; en la calle, ninguno (van con la gente).
    final TipoDeArena tipo = _recinto.tipo;
    final int cuantos = switch (tipo) { TipoDeArena.calle => 0, TipoDeArena.pabellon => 6, _ => 46 };
    for (int i = 0; i < cuantos; i++) {
      final Offset p = Offset(flashes.nextDouble() * w, h * (0.13 + flashes.nextDouble() * 0.34));
      final double frecuencia = 0.35 + flashes.nextDouble() * 0.9, fase = flashes.nextDouble();
      final double ciclo = (f.seg * frecuencia * (1 + 3 * f.bullicio) + fase) % 1;
      if (ciclo > 0.05 + 0.05 * f.bullicio) continue;
      final double a = 1 - ciclo / (0.05 + 0.05 * f.bullicio);
      // Desenfocado, el flash es un círculo de luz con el borde marcado.
      _Malla.disco(p.dx, p.dy, 6.8, Colors.white.withValues(alpha: 0.18 * a), 1.2);
      _Malla.disco(p.dx, p.dy, 1.8, Colors.white.withValues(alpha: 0.9 * a), 0.7);
    }
    _Malla.volcar(canvas);
    // La marca corriendo por el anillo de pantallas.
    final double yLed = h * 0.5, alto = max(6.0, h * 0.02);
    final double paso = alto * 2.3;
    final double corre = (f.seg * alto * 3) % paso;
    final Path flechas = Path();
    for (double x = -_margenPabellon - paso + corre; x < w + _margenPabellon + paso; x += paso) {
      flechas
        ..moveTo(x, yLed)
        ..lineTo(x + alto * 0.5, yLed)
        ..lineTo(x + alto, yLed + alto / 2)
        ..lineTo(x + alto * 0.5, yLed + alto)
        ..lineTo(x, yLed + alto)
        ..lineTo(x + alto * 0.5, yLed + alto / 2)
        ..close();
    }
    if (_recinto.conGradas) {
      final Color flecha = tipo == TipoDeArena.decagono ? const Color(0xFF7FF0FF) : Marca.oro;
      canvas.drawPath(flechas, Paint()..color = flecha.withValues(alpha: 0.5));
    }
    // El polvo que flota en la luz.
    final double yFoco = h * 0.05;
    final Random motas = Random(5);
    final double altoPolvo = max(1.0, suelo - yFoco - 30);
    for (int i = 0; i < 40; i++) {
      final double x0 = motas.nextDouble() * w, y0 = motas.nextDouble();
      final double vel = 3 + motas.nextDouble() * 7, fase = motas.nextDouble() * 6, tam = 0.6 + motas.nextDouble() * 1.1;
      final double y = yFoco + 30 + (y0 * altoPolvo - f.seg * vel) % altoPolvo;
      final double x = x0 + sin(f.seg * 0.5 + fase) * 7;
      final double cerca = 1 - ((x - w / 2).abs() / (w * 0.5)).clamp(0.0, 1.0);
      _Malla.disco(x, y, tam, Marca.oroClaro.withValues(alpha: 0.08 + 0.26 * cerca), 0.6);
    }
    _Malla.volcar(canvas);
  }

  // ── La lona y la reja ──

  static ui.Image? _jaula;
  static double _jaulaDe = 0;

  /// Lo que ocupan la lona y la reja, en alturas de luchador.
  static const Rect _cajaJaula = Rect.fromLTRB(-1.68, -1.4, 1.68, 0.56);

  /// El zoom más cerrado de los planos (con el empujón de los golpes): la
  /// imagen de la jaula se hace para que ahí tampoco se vea borrosa.
  static const double _zoomMaximo = 1.85;

  /// De dónde es la imagen que hay hecha: una jaula o un ring.
  static LugarDelVideo _lugarDeLaImagen = LugarDelVideo.jaula;

  static ui.Image _laJaula(Size s) {
    final double u = _unidad(s);
    final ui.Image? hecha = _jaula;
    final LugarDelVideo lugar = _lugarDelOnline;
    if (hecha != null && _lugarDeLaImagen == lugar && _recintoDeLaJaula == _recinto && (_jaulaDe - u).abs() < 0.5) {
      return hecha;
    }
    final double k = min(u * _densidad() * _zoomMaximo, 4096 / _cajaJaula.width);
    final ui.PictureRecorder grabadora = ui.PictureRecorder();
    final Canvas c = Canvas(grabadora);
    c.scale(k);
    c.translate(-_cajaJaula.left, -_cajaJaula.top);
    c.saveLayer(null, _alGrabar);
    if (lugar.esRing) {
      _elRing(c);
    } else if (lugar == LugarDelVideo.tapiz) {
      _elTapiz(c);
    } else {
      pintarJaula(c, _recinto, radio: _radioLona, aplaste: _aplaste, alto: _altoReja, emblema: jaulaDeOro);
    }
    c.restore();
    final ui.Picture dibujo = grabadora.endRecording();
    final ui.Image imagen = dibujo.toImageSync((_cajaJaula.width * k).ceil(), (_cajaJaula.height * k).ceil());
    dibujo.dispose();
    _jaula?.dispose();
    _jaula = imagen;
    _jaulaDe = u;
    _lugarDeLaImagen = lugar;
    _recintoDeLaJaula = _recinto;
    return imagen;
  }

  /// La lona y la reja, ya con la cámara puesta.
  static void _laJaulaEn(Canvas canvas, Size s) {
    final ui.Image jaula = _laJaula(s);
    canvas.drawImageRect(
        jaula, Rect.fromLTWH(0, 0, jaula.width.toDouble(), jaula.height.toDouble()), _cajaJaula, _imagenSuave);
  }

  /// Las gradas, pintadas una vez por tamaño de pantalla (son lo más caro del
  /// fondo) y desenfocadas: la cámara enfoca la jaula.
  static ui.Image? _gradas;
  static Size _gradasDe = Size.zero;
  static const double _margenGradas = 60, _altoGradas = 0.44;

  /// Si las gradas ya pintadas sirven para una escena de este tamaño: mismo
  /// ancho y un alto parecido (son una franja desenfocada; estirarla un poco
  /// no se nota, y así las que se preparan antes valen).
  static bool gradasValen(Size s) =>
      _gradas != null && (_gradasDe.width - s.width).abs() < 1 && (_gradasDe.height - s.height).abs() <= s.height * 0.2;


  static ui.Image _lasGradas(Size s) {
    final ui.Image? hecha = _gradas;
    if (hecha != null && gradasValen(s)) return hecha;
    const double escala = 2;
    final double w = s.width + 2 * _margenGradas, h = s.height * _altoGradas;
    final ui.PictureRecorder grabadora = ui.PictureRecorder();
    final Canvas c = Canvas(grabadora);
    c.scale(escala);
    c.saveLayer(Rect.fromLTWH(0, 0, w, h), Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 1.3, sigmaY: 1.3));
    final Random rnd = Random(7);
    const List<Color> ropa = [
      Color(0xFF1C1418), Color(0xFF2E1219), Color(0xFF151A2C), Color(0xFF2A2320),
      Color(0xFF3B3337), Color(0xFF52161F), Color(0xFF232823),
    ];
    // Los pasillos, con sus escaleras iluminadas.
    final List<double> pasillos = [for (final double k in const [0.1, 0.36, 0.64, 0.9]) w * k];
    final Paint p = Paint();
    for (int fila = 0; fila < 11; fila++) {
      final double cerca = fila / 10;
      final double y = h * (0.05 + fila * 0.085);
      final double radio = 1.7 + cerca * 3.1;
      final double paso = radio * 2.85;
      final double hueco = radio * 2.2;
      for (final double px in pasillos) {
        p.color = Marca.brasa.withValues(alpha: 0.35 + 0.3 * cerca);
        c.drawCircle(Offset(px, y + radio * 2.6), 0.6 + cerca * 0.8, p);
      }
      for (double x = (fila.isOdd ? paso / 2 : 0) - paso; x < w + paso; x += paso * (0.9 + rnd.nextDouble() * 0.2)) {
        final int queRopa = rnd.nextInt(ropa.length), quePiel = rnd.nextInt(_pieles.length);
        final double azar = rnd.nextDouble(), jy = (rnd.nextDouble() - 0.5) * radio * 0.6;
        if (pasillos.any((px) => (x - px).abs() < hueco)) continue;
        final double luz = (1 - ((x - w / 2).abs() / (w * 0.6))).clamp(0.0, 1.0);
        final double k = (0.2 + 0.8 * luz) * (0.4 + 0.6 * cerca);
        final Offset cabeza = Offset(x, y + jy);
        // Los brazos arriba, en las filas de cerca.
        if (cerca > 0.4 && azar < 0.09) {
          p
            ..color = Color.lerp(const Color(0xFF0A0507), _pieles[quePiel], 0.25 * k)!
            ..strokeWidth = radio * 0.55
            ..strokeCap = StrokeCap.round;
          c.drawLine(cabeza + Offset(radio * 1.1, radio * 1.2), cabeza + Offset(radio * 1.7, -radio * 1.6), p);
        }
        p.color = Color.lerp(const Color(0xFF080305), ropa[queRopa], 0.25 + 0.6 * k)!;
        c.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: cabeza + Offset(0, radio * 2.1), width: radio * 3.1, height: radio * 2.4),
                Radius.circular(radio * 1.1)),
            p);
        p.color = Color.lerp(const Color(0xFF0A0507), _pieles[quePiel], 0.18 + 0.5 * k)!;
        c.drawCircle(cabeza, radio, p);
        // La luz del octógono en el pelo.
        p.color = Marca.oroClaro.withValues(alpha: 0.25 * k);
        c.drawCircle(cabeza + Offset(0, -radio * 0.45), radio * 0.55, p);
      }
    }
    c.restore();
    final ui.Picture dibujo = grabadora.endRecording();
    final ui.Image imagen = dibujo.toImageSync((w * escala).ceil(), (h * escala).ceil());
    dibujo.dispose();
    _gradas?.dispose();
    _gradas = imagen;
    _gradasDe = s;
    return imagen;
  }

  // ── El ring ──

  /// Las esquinas de la lona del ring: las de delante, más abiertas.
  static const Offset _ringDI = Offset(-1.66, 0.37), _ringDD = Offset(1.66, 0.37);
  static const Offset _ringTI = Offset(-1.22, -0.36), _ringTD = Offset(1.22, -0.36);

  /// A qué altura va cada cuerda, delante (atrás se ven algo más juntas).
  static const List<double> _cuerdas = [0.28, 0.48, 0.68, 0.88];

  /// Un ring de los de siempre, desde dentro de las cuerdas de delante: la
  /// lona, el faldón, los cuatro postes con su protector y las cuerdas del
  /// fondo y de los lados.
  /// La colchoneta: la zona de combate y el borde de seguridad, sin jaula.
  static void _elTapiz(Canvas canvas) {
    Path suelo(double ancho, double fondo) => Path()
      ..addPolygon([
        Offset(-ancho * 0.86, -fondo),
        Offset(ancho * 0.86, -fondo),
        Offset(ancho, fondo),
        Offset(-ancho, fondo),
      ], true);
    final Rect canto = Rect.fromLTRB(-1.85, 0.42, 1.85, 0.54);
    canvas.drawRect(canto, Paint()..color = const Color(0xFF14070C));
    canvas.drawPath(suelo(1.85, 0.42), Paint()..color = const Color(0xFF1F4E8C));
    canvas.drawPath(suelo(1.38, 0.33), Paint()..color = const Color(0xFFC9372C));
    canvas.drawPath(suelo(1.18, 0.28), Paint()..color = const Color(0xFFE7B53B));
    _ovaloSuave(canvas, Rect.fromCenter(center: Offset.zero, width: 2.2, height: 0.45),
        Colors.white.withValues(alpha: 0.16), 0.16);
    final Paint linea = Paint()
      ..color = Colors.black.withValues(alpha: 0.16)
      ..strokeWidth = 0.006;
    for (int i = -3; i <= 3; i++) {
      canvas.drawLine(Offset(i * 0.45 * 0.86, -0.42), Offset(i * 0.45, 0.42), linea);
    }
    canvas.drawLine(const Offset(-1.85, 0.42), const Offset(1.85, 0.42), Paint()
      ..color = Marca.fuego.withValues(alpha: 0.75)
      ..strokeWidth = 0.014);
  }

  static void _elRing(Canvas canvas) {
    // El faldón de delante, con su tira de luz.
    final Rect faldon = Rect.fromLTRB(_ringDI.dx - 0.05, _ringDI.dy, _ringDD.dx + 0.05, 0.56);
    canvas.drawRect(
      faldon,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A0F16), Color(0xFF12060A)],
        ).createShader(faldon),
    );
    final Path lona = Path()..addPolygon(const [_ringTI, _ringTD, _ringDD, _ringDI], true);
    canvas.drawPath(
      lona,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFF8C9AAA), Color(0xFF5D6977), Color(0xFF2C333C)],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCenter(center: Offset.zero, width: 3.4, height: 1.1)),
    );
    // La luz de los focos en el centro.
    _ovaloSuave(canvas, Rect.fromCenter(center: Offset.zero, width: 2.3, height: 0.5),
        Colors.white.withValues(alpha: 0.16), 0.16);
    canvas.save();
    canvas.clipPath(lona);
    canvas.save();
    canvas.scale(1, _aplaste);
    canvas.drawCircle(
      Offset.zero,
      0.62,
      Paint()
        ..color = Marca.sangre.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05,
    );
    final TextPainter letrero = _letreroRing ??= TextPainter(
      text: TextSpan(text: 'BESTAR', style: AppTheme.display(size: 40, color: Marca.tinta.withValues(alpha: 0.5), spacing: 4)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.scale(0.86 / letrero.width);
    letrero.paint(canvas, Offset(-letrero.width / 2, -letrero.height / 2));
    canvas.restore();
    // Las costuras de la lona.
    final Paint costura = Paint()
      ..color = Colors.black.withValues(alpha: 0.14)
      ..strokeWidth = 0.006;
    canvas.drawLine(const Offset(-0.62, -0.4), const Offset(-0.86, 0.4), costura);
    canvas.drawLine(const Offset(0.62, -0.4), const Offset(0.86, 0.4), costura);
    canvas.restore();
    // El canto acolchado de delante.
    canvas.drawLine(_ringDI, _ringDD, Paint()
      ..color = const Color(0xFFB9C2CC)
      ..strokeWidth = 0.03
      ..strokeCap = StrokeCap.round);
    canvas.drawLine(_ringDI + const Offset(0, 0.05), _ringDD + const Offset(0, 0.05), Paint()
      ..color = Marca.fuego.withValues(alpha: 0.75)
      ..strokeWidth = 0.012);

    // Las cuerdas: del poste de delante al del fondo, el fondo y vuelta.
    const double atras = 0.9;
    for (int i = 0; i < _cuerdas.length; i++) {
      final double y = _cuerdas[i];
      final List<Offset> puntos = [
        _ringDI - Offset(0, y),
        _ringTI - Offset(0, y * atras),
        _ringTD - Offset(0, y * atras),
        _ringDD - Offset(0, y),
      ];
      final Color color = const [Color(0xFFE9E4DE), Color(0xFFC22B36), Color(0xFFE9E4DE), Color(0xFFC22B36)][i];
      canvas.drawPoints(ui.PointMode.polygon, [for (final p in puntos) p + const Offset(0, 0.012)], Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..strokeWidth = 0.034
        ..strokeCap = StrokeCap.round);
      canvas.drawPoints(ui.PointMode.polygon, puntos, Paint()
        ..color = color
        ..strokeWidth = 0.027
        ..strokeCap = StrokeCap.round);
      canvas.drawPoints(ui.PointMode.polygon, [for (final p in puntos) p - const Offset(0, 0.007)], Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 0.007);
    }
    // Las cintas que juntan las cuerdas del fondo.
    for (final double x in const [-0.42, 0.42]) {
      canvas.drawLine(Offset(x, _ringTI.dy - _cuerdas.first * atras), Offset(x, _ringTI.dy - _cuerdas.last * atras), Paint()
        ..color = const Color(0xFFD9D3CC).withValues(alpha: 0.7)
        ..strokeWidth = 0.014);
    }
    // Los postes con el protector: rojo, azul y dos blancos, como en la tele.
    void poste(Offset pie, double k, Color color) {
      final Offset arriba = pie - Offset(0, 1.02 * k);
      canvas.drawLine(pie, arriba, Paint()
        ..color = const Color(0xFF15181C)
        ..strokeWidth = 0.05 * k
        ..strokeCap = StrokeCap.round);
      final Rect cojin = Rect.fromLTRB(pie.dx - 0.062 * k, pie.dy - 0.94 * k, pie.dx + 0.062 * k, pie.dy - 0.2 * k);
      canvas.drawRRect(
        RRect.fromRectAndRadius(cojin, Radius.circular(0.03 * k)),
        Paint()
          ..shader = LinearGradient(colors: [
            Color.lerp(color, Colors.white, 0.18)!,
            color,
            Color.lerp(color, Colors.black, 0.5)!,
          ]).createShader(cojin),
      );
    }

    const Color rojo = Color(0xFFB3202C), azul = Color(0xFF2450A6), blanco = Color(0xFFD8D4CE);
    poste(_ringTI, atras, blanco);
    poste(_ringTD, atras, blanco);
    poste(_ringDI, 1, rojo);
    poste(_ringDD, 1, azul);
  }

  static TextPainter? _letreroRing;

  /// Los alambres de la malla, en diagonal, de dos en dos puntos.
  // ── Los luchadores ──

  void _sombra(Canvas canvas, _Huesos h) {
    final double alto = -h.cadera.dy;
    final double fuerza = (1 - ((alto - 0.5).clamp(0.0, 0.6) / 0.6)) * 0.55;
    final double ancho = max(0.4, h.derecha - h.izquierda + 0.12);
    _ovaloSuave(canvas, Rect.fromCenter(center: Offset((h.izquierda + h.derecha) / 2, 0), width: ancho, height: 0.08),
        Colors.black.withValues(alpha: fuerza), 0.025);
    for (final Offset pie in [h.pieD, h.pieT]) {
      final double sobre = -pie.dy;
      if (sobre > 0.12) continue;
      _ovaloSuave(canvas, Rect.fromCenter(center: Offset(pie.dx + 0.012, 0.004), width: 0.15, height: 0.032),
          Colors.black.withValues(alpha: 0.5 * (1 - sobre / 0.12)), 0.01);
    }
  }

  /// Hacia delante del cuerpo, para un hueso que baja de [a] a [b] (el muslo,
  /// la espinilla, el brazo; el tronco, del cuello a la cadera).
  static Offset _delante(Offset a, Offset b, double mira) {
    final Offset d = b - a;
    final double l = d.distance;
    final double lado = mira >= 0 ? 1 : -1;
    if (l < 1e-6) return Offset(lado, 0);
    return Offset(d.dy / l, -d.dx / l) * lado;
  }

  static const double _arco90 = 0.70710678;

  /// Un miembro con forma de miembro: se estrecha de [wa] a [wb] y se abulta
  /// donde está el músculo ([bulto], a la altura [donde] del hueso, por
  /// delante como el cuádriceps y el bíceps o por detrás como el gemelo). Con
  /// [mas], el contorno. Con [plano], el final es recto (el bajo del pantalón).
  static Path _forma(Offset a, Offset b, double wa, double wb, double mira,
      {double bulto = 0, double donde = 0.4, bool porDelante = true, double mas = 0, bool plano = false}) {
    final Offset d = b - a;
    final double l = d.distance;
    if (l < 1e-6) return Path()..addOval(Rect.fromCircle(center: a, radius: max(wa, wb) / 2 + mas));
    final Offset u = d / l, f = _delante(a, b, mira);
    final double ra = wa / 2 + mas, rb = wb / 2 + mas, rm = (wa + (wb - wa) * donde) / 2 + mas;
    final double bf = porDelante ? bulto : bulto * 0.25, bt = porDelante ? bulto * 0.25 : bulto;
    final Offset m = a + d * donde;
    final Offset a1 = a + f * ra, b1 = b + f * rb, a2 = a - f * ra, b2 = b - f * rb;
    final Offset c1 = (m + f * (rm + bf)) * 2 - (a1 + b1) / 2, c2 = (m - f * (rm + bt)) * 2 - (a2 + b2) / 2;
    final Offset pb = b + u * rb, pa = a - u * ra;
    final Offset kb1 = b1 + u * rb, kb2 = b2 + u * rb, ka2 = a2 - u * ra, ka1 = a1 - u * ra;
    final Path p = Path()
      ..moveTo(a1.dx, a1.dy)
      ..quadraticBezierTo(c1.dx, c1.dy, b1.dx, b1.dy);
    if (plano) {
      final Offset e1 = b1 + u * mas, e2 = b2 + u * mas;
      p
        ..lineTo(e1.dx, e1.dy)
        ..lineTo(e2.dx, e2.dy)
        ..lineTo(b2.dx, b2.dy);
    } else {
      p
        ..conicTo(kb1.dx, kb1.dy, pb.dx, pb.dy, _arco90)
        ..conicTo(kb2.dx, kb2.dy, b2.dx, b2.dy, _arco90);
    }
    return p
      ..quadraticBezierTo(c2.dx, c2.dy, a2.dx, a2.dy)
      ..conicTo(ka2.dx, ka2.dy, pa.dx, pa.dy, _arco90)
      ..conicTo(ka1.dx, ka1.dy, a1.dx, a1.dy, _arco90)
      ..close();
  }

  /// Una curva suave (Catmull-Rom) que pasa por [p], ya empezada en p.first.
  static void _suave(Path path, List<Offset> p) {
    for (int i = 0; i < p.length - 1; i++) {
      final Offset p0 = p[max(0, i - 1)], p1 = p[i], p2 = p[i + 1], p3 = p[min(p.length - 1, i + 2)];
      final Offset c1 = p1 + (p2 - p0) / 6, c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
  }

  /// El tronco de perfil: pecho y dorsales anchos, cintura estrecha y el
  /// trapecio que sube hasta el cuello.
  static Path _tronco(_Huesos h, {double mas = 0}) {
    final Offset eje = h.cuello - h.cadera;
    final Offset f = _delante(h.cuello, h.cadera, h.mira);
    const List<(double, double)> pecho = [
      (0, 0.07), (0.22, 0.061), (0.45, 0.07), (0.62, 0.086), (0.77, 0.095), (0.9, 0.078), (1, 0.05),
    ];
    const List<(double, double)> espalda = [
      (0, 0.08), (0.2, 0.066), (0.42, 0.074), (0.64, 0.09), (0.82, 0.098), (0.94, 0.082), (1, 0.06),
    ];
    final List<Offset> delante = [for (final (double s, double w) in pecho) h.cadera + eje * s + f * (w + mas)];
    final List<Offset> detras = [for (final (double s, double w) in espalda.reversed) h.cadera + eje * s - f * (w + mas)];
    final Path p = Path()..moveTo(delante.first.dx, delante.first.dy);
    _suave(p, delante);
    final Offset arriba = h.cuello + eje / eje.distance * (0.03 + mas);
    p.quadraticBezierTo(arriba.dx, arriba.dy, detras.first.dx, detras.first.dy);
    _suave(p, detras);
    final Offset abajo = h.cadera - eje / eje.distance * (0.05 + mas);
    p.quadraticBezierTo(abajo.dx, abajo.dy, delante.first.dx, delante.first.dy);
    return p..close();
  }

  /// Una curva cerrada y suave (Catmull-Rom) que pasa por [p], siempre en el
  /// mismo sentido que los óvalos ([horario]) o en el contrario, para que al
  /// juntarla con otras piezas no se abran agujeros donde se pisan.
  static Path _cerrada(List<Offset> p, {bool horario = true}) {
    double area = 0;
    for (int i = 0; i < p.length; i++) {
      final Offset a = p[i], b = p[(i + 1) % p.length];
      area += a.dx * b.dy - b.dx * a.dy;
    }
    final List<Offset> q = (area >= 0) == horario ? p : p.reversed.toList();
    final int n = q.length;
    final Path path = Path()..moveTo(q.first.dx, q.first.dy);
    for (int i = 0; i < n; i++) {
      final Offset p0 = q[(i - 1 + n) % n], p1 = q[i], p2 = q[(i + 1) % n], p3 = q[(i + 2) % n];
      final Offset c1 = p1 + (p2 - p0) / 6, c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path..close();
  }

  /// La envolvente convexa de [p] (cadena monótona), en orden.
  static List<Offset> _envolvente(List<Offset> p) {
    final List<Offset> s = [...p]..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
    if (s.length < 3) return s;
    double cruz(Offset o, Offset a, Offset b) => (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
    final List<Offset> abajo = [], arriba = [];
    for (final Offset q in s) {
      while (abajo.length >= 2 && cruz(abajo[abajo.length - 2], abajo.last, q) <= 0) {
        abajo.removeLast();
      }
      abajo.add(q);
    }
    for (final Offset q in s.reversed) {
      while (arriba.length >= 2 && cruz(arriba[arriba.length - 2], arriba.last, q) <= 0) {
        arriba.removeLast();
      }
      arriba.add(q);
    }
    return [...abajo.sublist(0, abajo.length - 1), ...arriba.sublist(0, arriba.length - 1)];
  }

  /// [p] engordado [mas] hacia fuera, punto a punto: el contorno de una forma
  /// hecha con [_cerrada].
  static List<Offset> _engordar(List<Offset> p, double mas) {
    double area = 0;
    for (int i = 0; i < p.length; i++) {
      final Offset a = p[i], b = p[(i + 1) % p.length];
      area += a.dx * b.dy - b.dx * a.dy;
    }
    final double s = area >= 0 ? 1 : -1;
    final int n = p.length;
    return [
      for (int i = 0; i < n; i++)
        () {
          final Offset t = p[(i + 1) % n] - p[(i - 1 + n) % n];
          final double l = max(t.distance, 1e-6);
          return p[i] + Offset(t.dy, -t.dx) / l * (mas * s);
        }(),
    ];
  }

  /// El pie descalzo, de perfil: talón, arco, planta, dedos y empeine, con la
  /// planta en la línea del talón a la punta. [rodilla] dice hacia dónde
  /// queda el empeine.
  static const List<Offset> _plantaDelPie = [
    Offset(0.0, -0.013), Offset(0.09, -0.024), Offset(0.5, -0.02), Offset(0.8, -0.025), Offset(0.97, -0.02),
    Offset(1.03, -0.007), Offset(0.96, 0.005), Offset(0.78, 0.011), Offset(0.52, 0.025), Offset(0.36, 0.036),
    Offset(0.18, 0.034), Offset(0.05, 0.022), Offset(-0.03, 0.004),
  ];

  static Path _pie(Offset talon, Offset punta, Offset rodilla, double mira, {double mas = 0}) {
    final Offset d = punta - talon;
    Offset n = Offset(-d.dy, d.dx) / max(d.distance, 1e-6);
    final Offset hacia = rodilla - (talon + punta) / 2;
    if (n.dx * hacia.dx + n.dy * hacia.dy < 0) n = -n;
    List<Offset> p = [for (final Offset o in _plantaDelPie) talon + d * o.dx + n * o.dy];
    if (mas > 0) p = _engordar(p, mas);
    // En el mismo sentido que las piezas de [_forma], que van con la pierna.
    return _cerrada(p, horario: mira >= 0);
  }

  /// Un trazo de pincel de [a] a [b] que pasa por [m]: grueso en medio y
  /// afilado en las puntas, como entintado a mano.
  /// El relieve de un músculo: no una raya, sino la sombra blanda del surco y
  /// la luz que coge el borde de al lado, como el volumen de un juego.
  static void _relieve(Canvas c, Offset a, Offset b, double grueso, Color color, {double comba = 0}) {
    final Offset d = b - a;
    final double l = d.distance;
    if (l < 1e-6) return;
    final Offset m = (a + b) / 2 + Offset(-d.dy, d.dx) / l * comba;
    _relieveTrazo(c, a, m, b, grueso, color);
  }

  static void _relieveTrazo(Canvas c, Offset a, Offset m, Offset b, double grueso, Color color) {
    final Offset luz = _haciaLaLuz * (grueso * 2.2);
    _trazo(c, a + luz, m + luz, b + luz, grueso * 2.2, Colors.white.withValues(alpha: 0.06));
    _trazo(c, a, m, b, grueso * 3.4, color.withValues(alpha: color.a * 0.35));
    _trazo(c, a, m, b, grueso * 1.7, color.withValues(alpha: color.a * 0.5));
  }

  static void _trazo(Canvas c, Offset a, Offset m, Offset b, double grueso, Color color) {
    final Offset d = b - a;
    final double l = d.distance;
    if (l < 1e-6) return;
    final Offset k = m * 2 - (a + b) / 2;
    if (_Malla.abierta) return _Malla.lente(a, k, b, grueso, color);
    final Offset n = Offset(-d.dy, d.dx) / l * grueso;
    c.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(k.dx + n.dx, k.dy + n.dy, b.dx, b.dy)
          ..quadraticBezierTo(k.dx - n.dx, k.dy - n.dy, a.dx, a.dy)
          ..close(),
        Paint()..color = color);
  }

  /// [_trazo] recto, o combado [comba] hacia un lado.
  static void _pincel(Canvas c, Offset a, Offset b, double grueso, Color color, {double comba = 0}) {
    final Offset d = b - a;
    final double l = d.distance;
    if (l < 1e-6) return;
    _trazo(c, a, (a + b) / 2 + Offset(-d.dy, d.dx) / l * comba, b, grueso, color);
  }

  /// Hacia dónde queda la luz de los focos: arriba a la izquierda.
  static const Offset _haciaLaLuz = Offset(-0.6, -0.8);

  /// El contorno se corre hacia la sombra: casi nada del lado de la luz y
  /// grueso del otro, como entintado a mano.
  ///
  /// Fino y medio transparente (diciembre de 2026): el jugador quería que se
  /// viera como un juego realista, «no muñecos animados». El contorno de tinta
  /// grueso era lo que más lo hacía de dibujo; ahora es la sombra del borde.
  static const double _o = 0.0042;
  static const Offset _alContorno = Offset(0.0015, 0.002);

  /// El color en sombra: más oscuro, más saturado y un poco hacia el rojo,
  /// como la piel de verdad (no hacia el gris).
  static Color _enSombra(Color c) => _sombras[c] ??= _haciaLaSombra(c);
  static final Map<Color, Color> _sombras = {};

  static Color _haciaLaSombra(Color c) {
    if (_sombras.length > 400) _sombras.clear();
    final HSLColor h = HSLColor.fromColor(c);
    return h
        .withHue((h.hue - 7) % 360)
        .withSaturation(min(1.0, h.saturation * 1.02 + 0.02))
        .withLightness(h.lightness * 0.52)
        .toColor();
  }

  /// El filo que encienden los focos.
  static Color _enLuz(Color c) => Color.lerp(c, const Color(0xFFFFF0DA), 0.42)!;

  /// La luz de contra: el anillo de fuego del pabellón, por detrás, deja un
  /// filo color brasa en el lado de la sombra.
  static Color _aContraluz(Color c) => Color.lerp(c, Marca.brasa, 0.58)!;

  /// Los focos caen desde arriba: lo que está cerca de la lona queda más oscuro.
  static final Paint _caida = Paint()
    ..shader = ui.Gradient.linear(
        const Offset(0, -0.8), const Offset(0, 0.03), const [Color(0x00000000), Color(0x8C080206)]);

  /// Pinta [u] (con el recorte ya puesto en [u]) con el sombreado de cartel:
  /// el filo de luz de los focos ([brillo]), el color, la sombra que se funde
  /// con él y, en el borde de la sombra, la luz de contra. Cada tono es la
  /// forma entera corrida hacia la luz, así que no hay costuras entre piezas.
  /// [fondo] dice cuánto entra la sombra.
  static void _sombrear(Canvas c, Path u, Color color, {double fondo = 1, bool brillo = true}) {
    final Color sombra = _enSombra(color);
    // Lo más hondo de la sombra, donde ya no llega ni el rebote de la lona.
    final Color hondo = Color.lerp(sombra, Marca.tinta, 0.22)!;
    if (brillo) {
      c.drawPaint(Paint()..color = _enLuz(color));
      c.save();
      c.clipPath(u.shift(_haciaLaLuz * -0.0055));
    }
    c.drawPaint(Paint()..color = Color.lerp(_aContraluz(color), hondo, 0.35)!);
    // El paso de la luz a la sombra en degradado, como el volumen de un juego
    // y no en bloques de cartel: la forma corrida hacia la luz, poco a poco,
    // del tono hondo al de la piel. Sin MaskFilter (una docena por luchador
    // era lo que más costaba pintar del resumen).
    // Cuatro tonos bastan a tamaño de móvil, y se corre el lienzo en vez de
    // hacer un trazado nuevo para cada uno.
    final double hasta = 0.026 * fondo;
    const int pasos = 3;
    for (int i = 0; i <= pasos; i++) {
      final double k = i / pasos;
      final Offset corre = _haciaLaLuz * (0.0035 + (hasta - 0.0035) * k);
      c.translate(corre.dx, corre.dy);
      c.drawPath(u, Paint()..color = Color.lerp(hondo, color, Curves.easeInOutSine.transform(k))!);
      c.translate(-corre.dx, -corre.dy);
    }
    if (brillo) c.restore();
    // El brillo de la piel sudada bajo los focos: un velo claro que cae desde
    // el lado de la luz.
    if (brillo) {
      final Rect r = u.getBounds();
      c.drawRect(
          r,
          Paint()
            ..shader = ui.Gradient.linear(
              r.center + Offset(_haciaLaLuz.dx * r.width, _haciaLaLuz.dy * r.height) * 0.5,
              r.center - Offset(_haciaLaLuz.dx * r.width, _haciaLaLuz.dy * r.height) * 0.1,
              const [Color(0x2EFFF4E6), Color(0x00FFF4E6)],
            ));
    }
  }

  /// La cara: el tono de la piel, la sombra que entra en degradado desde el
  /// lado contrario a los focos, el filo de la luz de contra en ese borde y el
  /// velo de los focos. Todo suave: con [_sombrear] (la forma corrida en
  /// escalones), los salientes pequeños de la nariz y los labios se repetían.
  static void _sombrearCara(Canvas c, Path cara, Color piel, Offset centro) {
    final Color sombra = Color.lerp(_enSombra(piel), Marca.tinta, 0.08)!;
    final Color contra = _aContraluz(piel);
    final Rect r = cara.getBounds().inflate(0.02);
    final double lado = max(r.width, r.height);
    c.drawPaint(Paint()..color = piel);
    c.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.linear(centro - _haciaLaLuz * (lado * 0.5), centro + _haciaLaLuz * (lado * 0.12),
              [sombra.withValues(alpha: 0.9), sombra.withValues(alpha: 0.35), sombra.withValues(alpha: 0)], const [0, 0.45, 1]));
    c.drawPath(
        cara,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.008
          ..shader = ui.Gradient.linear(centro - _haciaLaLuz * (lado * 0.5), centro,
              [contra.withValues(alpha: 0.5), contra.withValues(alpha: 0)]));
    c.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.radial(centro + _haciaLaLuz * (lado * 0.3), lado * 0.6,
              const [Color(0x30FFF4E6), Color(0x00FFF4E6)]));
  }

  /// Una capa del luchador: el contorno de tinta de todas las piezas, y las
  /// piezas pintadas como una sola con [_sombrear], así que no se ven juntas en
  /// las rodillas ni en los codos. [dentro] pinta lo que va encima (músculos,
  /// costuras, tatuajes, brillos), ya recortado a la capa.
  static void _capa(Canvas c, List<(Path, Path)> piezas, Color tinta, Color color,
      {void Function(Path u)? dentro, Path? soloBorde, double fondo = 1, bool brillo = true, _Material? material}) {
    final Paint borde = Paint()..color = tinta;
    if (soloBorde != null) {
      c.save();
      c.clipPath(soloBorde);
    }
    // Todas las piezas en un trazado (van en el mismo sentido: sin agujeros).
    final Path contorno = Path();
    for (final (_, b) in piezas) {
      contorno.addPath(b, _alContorno);
    }
    c.drawPath(contorno, borde);
    if (soloBorde != null) c.restore();
    final Path u = Path();
    for (final (f, _) in piezas) {
      u.addPath(f, Offset.zero);
    }
    c.save();
    c.clipPath(u);
    _sombrear(c, u, color, fondo: fondo, brillo: brillo);
    if (material != null) _Texturas.pintar(c, material, u.getBounds().topLeft);
    if (dentro != null) {
      _Malla.abrir();
      dentro(u);
      _Malla.volcar(c);
    }
    c.drawPaint(_caida);
    c.restore();
  }

  /// La tinta de los tatuajes, azulada como la de verdad sobre la piel.
  static const Color _tintaTatuaje = Color(0xFF12202B);

  /// El tribal del hombro, en coordenadas del brazo: a lo largo (0 el hombro,
  /// 1 el codo) y de lado (-1 detrás, 1 delante). Cada hoja es un trazo de
  /// pincel curvo: inicio, paso y punta, y su grueso.
  static const List<(Offset, Offset, Offset, double)> _tribal = [
    (Offset(0.02, -0.85), Offset(0.3, 0.05), Offset(0.66, 0.9), 0.016),
    (Offset(0.16, -0.95), Offset(0.4, -0.3), Offset(0.52, 0.35), 0.011),
    (Offset(0.5, -0.9), Offset(0.66, -0.35), Offset(0.7, 0.3), 0.008),
    (Offset(0.06, 0.25), Offset(0.16, 0.75), Offset(0.32, 0.8), 0.007),
    (Offset(0.62, 0.95), Offset(0.76, 0.6), Offset(0.84, 0.75), 0.006),
  ];

  /// Un luchador, por capas: lo de lejos, el tronco y la cabeza, lo de cerca.
  /// Con [soloBrazo], solo el brazo de delante (el que pasa por encima del
  /// otro), y con [soloHombro], de ese brazo solo hasta el codo (el que rodea
  /// un cuello); con [soloCabeza], solo la cabeza (la que asoma atrapada entre
  /// las piernas del otro); con [soloGuante], solo ese guante (el que agarra).
  /// [atrasDelante] pinta delante el brazo (1) o la pierna (2) de atrás, el
  /// que pega. [duele] (0-1) se le ve en la cara.
  void _luchador(Canvas c, _Huesos h, _Aspecto a, double duele,
      {bool soloBrazo = false,
      bool soloHombro = false,
      bool soloCabeza = false,
      _Parte? soloGuante,
      bool sinPiernas = false,
      bool sinBrazoAtras = false,
      bool soloBrazoAtras = false,
      int atrasDelante = 0}) {
    final double mira = h.mira;
    final Color tinta = a.contorno;

    // Una pieza: su forma y la misma engordada por el contorno.
    (Path, Path) pieza(Offset p, Offset q, double wa, double wb,
            {double bulto = 0, double donde = 0.4, bool porDelante = true, bool plano = false}) =>
        (
          _forma(p, q, wa, wb, mira, bulto: bulto, donde: donde, porDelante: porDelante, plano: plano),
          _forma(p, q, wa, wb, mira, bulto: bulto, donde: donde, porDelante: porDelante, mas: _o, plano: plano),
        );

    Offset dir(Offset p, Offset q) {
      final Offset d = q - p;
      return d.distance < 1e-6 ? const Offset(0, 1) : d / d.distance;
    }

    // Un punto sobre un hueso: [s] a lo largo (0 en p, 1 en q) y [t] hacia delante.
    Offset en(Offset p, Offset q, double s, double t) => Offset.lerp(p, q, s)! + _delante(p, q, mira) * t;

    // De qué lado del hueso le dan los focos: 1 delante, -1 detrás.
    double alaLuz(Offset p, Offset q) {
      final Offset n = _delante(p, q, mira);
      return n.dx * _haciaLaLuz.dx + n.dy * _haciaLaLuz.dy >= 0 ? 1 : -1;
    }

    // El sudor bajo los focos: una veta de brillo en el lado de la luz.
    void sudor(Offset p, Offset q, double s0, double s1, double t, double grueso, bool lejos) {
      final double l = alaLuz(p, q);
      _pincel(c, en(p, q, s0, t * l), en(p, q, s1, t * l * 0.9), grueso,
          Colors.white.withValues(alpha: lejos ? 0.1 : 0.24), comba: 0.004 * l * mira);
    }

    void tatuar(Offset p, Offset q, double medio, Color color) {
      for (final (Offset a0, Offset m, Offset a1, double g) in _tribal) {
        _trazo(c, en(p, q, a0.dx, a0.dy * medio), en(p, q, m.dx, m.dy * medio), en(p, q, a1.dx, a1.dy * medio), g, color);
      }
    }

    // ── La pierna: muslo, rodilla, gemelo y pie descalzo de una pieza;
    // encima, el pantalón de pelea con su franja y su ribete.
    void pierna(Offset rodilla, Offset pie, Offset punta, bool lejos) {
      if (sinPiernas) return;
      Color tono(Color x) => lejos ? _lejos(x) : x;
      final Offset talon = pie - (punta - pie) * 0.35;
      final (Path, Path) muslo = pieza(h.cadera, rodilla, 0.138, 0.084, bulto: 0.02, donde: 0.36);
      final (Path, Path) espinilla = pieza(rodilla, pie, 0.084, 0.046, bulto: 0.026, donde: 0.3, porDelante: false);
      final (Path, Path) pieP = (_pie(talon, punta, rodilla, mira), _pie(talon, punta, rodilla, mira, mas: _o));
      // Toda la pierna, cortada en la línea recta de la cinturilla: ni el muslo
      // ni la pernera asoman redondos por encima de la cintura al moverse.
      // Solo se quita lo que cae dentro del tronco, para que una pierna que
      // sube (un rodillazo, una llave) no se corte.
      final Offset ejeT = h.ejeTronco, fT = h.delanteTronco;
      final Offset cinturilla = h.cadera + ejeT * (_lTronco * 0.2 - 0.012);
      c.save();
      c.clipPath(Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Rect.fromCircle(center: h.cadera, radius: 6))
        ..addPolygon([
          cinturilla + fT * 0.084,
          cinturilla - fT * 0.094,
          cinturilla - fT * 0.094 + ejeT * 0.16,
          cinturilla + fT * 0.084 + ejeT * 0.16,
        ], true));
      if (a.arbitro) {
        _capa(c, [pieP], tinta, tono(a.pies), fondo: 0.6);
        _capa(c, [muslo, espinilla], tinta, tono(a.piernas), brillo: false, dentro: (_) {
          // La raya del pantalón.
          _pincel(c, en(h.cadera, rodilla, 0.15, 0.012), en(rodilla, pie, 0.92, 0.008), 0.004,
              _enSombra(tono(a.piernas)));
        });
        c.restore();
        return;
      }
      final Color piel = tono(a.piel);
      final Color marca = _enSombra(piel).withValues(alpha: 0.3);
      final Color? largo = a.ropaPiernas;
      if (largo != null) {
        final Color tela = tono(largo);
        final Color? zapato = a.calzado;
        _capa(c, [pieP], tinta, zapato == null ? piel : tono(zapato),
            material: zapato == null ? _Material.piel : _Material.cuero);
        _capa(c, [muslo, espinilla], tinta, tela, material: _Material.tela, brillo: false, dentro: (_) {
          final Color arruga = _enSombra(tela).withValues(alpha: 0.7);
          _pincel(c, en(h.cadera, rodilla, 0.55, 0.05), en(h.cadera, rodilla, 0.98, -0.02), 0.006, arruga);
          _pincel(c, en(rodilla, pie, 0.86, 0.034), en(rodilla, pie, 0.86, -0.034), 0.006, arruga);
        });
        final Color? protege = a.espinillera;
        if (protege != null) {
          final Color cuero = tono(protege);
          _capa(c, [pieza(Offset.lerp(rodilla, pie, 0.2)!, Offset.lerp(rodilla, pie, 0.94)!, 0.084, 0.058)], tinta, cuero,
              material: _Material.cuero, brillo: false);
          _capa(c, [pieP], tinta, cuero, material: _Material.cuero, brillo: false);
        }
        c.restore();
        return;
      }
      _capa(c, [muslo, espinilla, pieP], tinta, piel, material: _Material.piel, dentro: (_) {
        if (a.rojezPiernas > 0 && !lejos) {
          // Las patadas bajas, en el muslo y la espinilla.
          final Color rojo = const Color(0xFFC92A30).withValues(alpha: 0.4 * a.rojezPiernas);
          for (final (Offset p, double r) in [(en(h.cadera, rodilla, 0.72, 0.02), 0.045), (en(rodilla, pie, 0.3, 0.012), 0.028)]) {
            _Malla.disco(p.dx, p.dy, r, rojo, r * 1.7);
          }
        }
        // El cuádriceps: la gota de encima de la rodilla.
        _pincel(c, en(h.cadera, rodilla, 0.64, 0.05), en(h.cadera, rodilla, 0.97, 0.026), 0.006, marca,
            comba: 0.006 * mira);
        // La rótula y el gemelo partido en dos.
        _relieve(c, en(rodilla, pie, -0.04, 0.038), en(rodilla, pie, 0.14, 0.034), 0.005, marca, comba: 0.008 * mira);
        _relieve(c, en(rodilla, pie, 0.12, -0.032), en(rodilla, pie, 0.52, -0.014), 0.005, marca, comba: -0.006 * mira);
        // El tobillo y los dedos.
        final Offset d = punta - talon;
        Offset sobre = Offset(-d.dy, d.dx) / max(d.distance, 1e-6);
        final Offset hacia = rodilla - (talon + punta) / 2;
        if (sobre.dx * hacia.dx + sobre.dy * hacia.dy < 0) sobre = -sobre;
        c.drawCircle(talon + d * 0.3 + sobre * 0.02, 0.0065, Paint()..color = _enSombra(piel).withValues(alpha: 0.35));
        for (final double k in const [0.84, 0.92]) {
          _pincel(c, talon + d * k + sobre * 0.012, talon + d * (k + 0.03), 0.0028, marca);
        }
        sudor(h.cadera, rodilla, 0.62, 0.92, 0.04, 0.006, lejos);
        sudor(rodilla, pie, 0.14, 0.62, 0.026, 0.005, lejos);
      });
      // Las botas, hasta media espinilla, con su tira arriba.
      final Color? deBota = a.calzado;
      if (deBota != null) {
        final Color cuero = tono(deBota);
        _capa(c, [pieza(Offset.lerp(rodilla, pie, 0.62)!, pie, 0.064, 0.051)], tinta, cuero,
            material: _Material.cuero, brillo: false);
        _capa(c, [pieP], tinta, cuero, material: _Material.cuero, brillo: false);
        _pincel(c, en(rodilla, pie, 0.66, 0.036), en(rodilla, pie, 0.66, -0.036), 0.009, tono(const Color(0xFFE9E4DC)));
      }
      // El pantalón: una sola pieza de la cinturilla, recta, al bajo de la
      // pernera, también recto, que envuelve toda la cadera (y el glúteo) sea
      // cual sea el ángulo del muslo. Sin contorno arriba, donde se junta con
      // la cintura.
      final Offset uM = dir(h.cadera, rodilla);
      final Offset bajo = Offset.lerp(h.cadera, rodilla, 0.58)!;
      final Offset n = _delante(h.cadera, rodilla, mira);
      final Offset arribaPantalon = cinturilla - ejeT * 0.002;
      final List<Offset> puntos = [
        arribaPantalon + fT * 0.074,
        arribaPantalon - fT * 0.086,
        bajo + n * 0.077,
        bajo - n * 0.077,
        for (int k = 0; k < 16; k++)
          () {
            final double ang = k * pi / 8;
            return h.cadera + Offset(cos(ang), sin(ang)) * 0.078;
          }(),
      ];
      // Lo de la cadera que quedaría por encima de la cinturilla no cuenta.
      final List<Offset> casco = _envolvente([
        for (final Offset p in puntos)
          if ((p - arribaPantalon).dx * ejeT.dx + (p - arribaPantalon).dy * ejeT.dy <= 1e-6) p,
      ]);
      final Path debajo = Path()
        ..addPolygon([
          arribaPantalon + fT * 2 - ejeT * 0.004,
          arribaPantalon - fT * 2 - ejeT * 0.004,
          arribaPantalon - fT * 2 - ejeT * 3,
          arribaPantalon + fT * 2 - ejeT * 3,
        ], true);
      final Color calzon = tono(a.calzon), luz = tono(a.calzonLuz);
      _capa(c, [(Path()..addPolygon(casco, true), Path()..addPolygon(_engordar(casco, _o), true))], tinta, calzon,
          material: _Material.tela, soloBorde: debajo, brillo: false, fondo: 0.8, dentro: (_) {
        // El panel del lateral, del color claro, con su filo y la abertura del bajo.
        final Paint panel = Paint()
          ..color = luz.withValues(alpha: 0.9)
          ..strokeWidth = 0.016
          ..strokeCap = StrokeCap.butt;
        // A dos colores, la mitad de delante; con la cintura ancha, sin panel.
        if (a.cortePantalon == 3) {
          c.drawPath(
              Path()
                ..addPolygon(
                    [h.cadera - uM * 0.3, bajo + uM * 0.3, bajo + uM * 0.3 + n * 0.3, h.cadera - uM * 0.3 + n * 0.3], true),
              Paint()..color = luz);
        } else if (a.cortePantalon == 2) {
          c.drawLine(
              arribaPantalon + fT * 0.14 - ejeT * 0.024,
              arribaPantalon - fT * 0.14 - ejeT * 0.024,
              Paint()
                ..color = luz
                ..strokeWidth = 0.04);
        } else {
          c.drawLine(h.cadera - uM * 0.04 - n * 0.014, bajo - n * 0.018 + uM * 0.01, panel);
          if (a.cortePantalon == 1) c.drawLine(h.cadera - uM * 0.04 + n * 0.03, bajo + n * 0.026 + uM * 0.01, panel);
        }
        final Paint filo = Paint()
          ..color = _enSombra(calzon)
          ..strokeWidth = 0.0035;
        c.drawLine(h.cadera - uM * 0.04 - n * 0.005, bajo - n * 0.009 + uM * 0.01, filo);
        // La abertura del lateral, abajo.
        _pincel(c, bajo - n * 0.018 - uM * 0.034, bajo - n * 0.018 + uM * 0.01, 0.007, _enSombra(calzon));
        // Las arrugas de la tela, del tiro hacia fuera.
        final Color arruga = _enSombra(calzon).withValues(alpha: 0.75);
        _pincel(c, en(h.cadera, bajo, 0.3, 0.06), en(h.cadera, bajo, 0.75, 0.035), 0.006, arruga, comba: 0.006 * mira);
        _pincel(c, en(h.cadera, bajo, 0.5, -0.06), en(h.cadera, bajo, 0.9, -0.04), 0.005, arruga, comba: -0.005 * mira);
        // El ribete del bajo y el emblema de la marca en la pernera de delante.
        final Offset b = bajo - uM * 0.008;
        c.drawLine(b + n * 0.08, b - n * 0.08, Paint()
          ..color = luz
          ..strokeWidth = 0.008);
        if (!lejos) _emblemaDelCalzon(c, en(h.cadera, bajo, 0.55, 0.045), 0.008);
      });
      c.restore();
    }

    // ── El brazo: hombro, bíceps y antebrazo de una pieza, y el guante de MMA
    // abierto (acolchado en los nudillos, los dedos fuera, la cincha y el
    // brillo del cuero).
    void brazo(Offset codo, Offset puno, bool lejos, {bool hombro = true, bool mano = true}) {
      Color tono(Color x) => lejos ? _lejos(x) : x;
      final Offset u = dir(codo, puno);
      final Offset nG = _delante(codo, puno, mira);
      final Offset uB = dir(h.hombro, codo);
      final (Path, Path) arriba = pieza(h.hombro, codo, 0.106, 0.066, bulto: 0.016, donde: 0.45);
      final (Path, Path) deltoides = pieza(h.hombro - uB * 0.014, en(h.hombro, codo, 0.4, 0.004), 0.12, 0.074);
      final (Path, Path) ante = pieza(codo, puno, 0.072, 0.05, bulto: 0.014, donde: 0.26);
      if (a.arbitro) {
        _capa(c, [ante], tinta, tono(a.piel));
        _capa(c, [arriba, deltoides], tinta, tono(a.camisa), brillo: false);
        _capa(c, [pieza(puno - u * 0.006, puno + u * 0.022, 0.05, 0.048)], tinta, tono(a.guante));
        return;
      }
      final Color piel = tono(a.piel);
      final Color marca = _enSombra(piel).withValues(alpha: 0.3);
      final Color? manga = a.ropaBrazos;
      if (hombro && manga != null) {
        final Color tela = tono(manga);
        _capa(c, [arriba, deltoides, if (mano) ante], tinta, tela, material: _Material.tela, brillo: false, dentro: (_) {
          final Color arruga = _enSombra(tela).withValues(alpha: 0.7);
          _pincel(c, en(h.hombro, codo, 0.6, 0.04), en(h.hombro, codo, 0.95, -0.02), 0.005, arruga);
          _pincel(c, en(codo, puno, 0.82, 0.034), en(codo, puno, 0.82, -0.034), 0.006, arruga);
        });
      } else if (hombro) {
      _capa(c, [arriba, deltoides, if (mano) ante], tinta, piel, material: _Material.piel, dentro: (_) {
        // El borde del deltoides, la raya entre bíceps y tríceps y el antebrazo.
        _relieve(c, en(h.hombro, codo, 0.5, 0.032), en(h.hombro, codo, 0.28, -0.034), 0.006, marca, comba: 0.01 * mira);
        _relieve(c, en(h.hombro, codo, 0.55, -0.004), en(h.hombro, codo, 0.94, -0.008), 0.0042, marca);
        _relieve(c, en(codo, puno, 0.06, 0.024), en(codo, puno, 0.56, 0.004), 0.0042, marca, comba: 0.004 * mira);
        final Color tatuaje = tono(_tintaTatuaje).withValues(alpha: 0.62);
        if (a.tatuajeHombro) tatuar(h.hombro, codo, 0.05, tatuaje);
        if (a.tatuajeAntebrazo) {
          // Una frase en el antebrazo, en letra inclinada.
          for (int i = 0; i < 6; i++) {
            final double s = 0.22 + i * 0.075;
            _pincel(c, en(codo, puno, s, -0.008), en(codo, puno, s + 0.028, 0.012), 0.0042, tatuaje);
          }
          _pincel(c, en(codo, puno, 0.2, -0.016), en(codo, puno, 0.68, -0.012), 0.0024, tatuaje);
        }
        sudor(h.hombro, codo, 0.1, 0.55, 0.036, 0.0065, lejos);
        if (mano) sudor(codo, puno, 0.12, 0.6, 0.022, 0.005, lejos);
      });
      }
      if (!mano) return;
      if (a.manos == null) {
        _capa(c, [pieza(puno - u * 0.012, puno + u * 0.028, 0.052, 0.05, bulto: 0.006, donde: 0.6)], tinta, piel,
            material: _Material.piel, dentro: (_) {
          for (final double k in const [-0.012, 0.002, 0.016]) {
            _pincel(c, puno + u * 0.014 + nG * k, puno + u * 0.032 + nG * k, 0.0026, _enSombra(piel));
          }
        });
        return;
      }
      if (a.manos == 1) {
        // El guante de boxeo: el puño cerrado, redondo, con su pulgar y su
        // cincha, del color de la esquina.
        final Color cuero = tono(_tele(Color.lerp(a.esquina, const Color(0xFF1E1C1D), 0.18)!));
        final Offset atras = Offset(-mira, 1);
        final Offset palma = nG.dx * atras.dx + nG.dy * atras.dy >= 0 ? nG : -nG;
        _capa(c, [
          pieza(puno - u * 0.066, puno - u * 0.02, 0.066, 0.076),
          pieza(puno - u * 0.022, puno + u * 0.034, 0.1, 0.106, bulto: 0.008, donde: 0.6),
          pieza(puno - u * 0.012 - palma * 0.044, puno + u * 0.026 - palma * 0.05, 0.03, 0.028),
        ], tinta, cuero, material: _Material.cuero, dentro: (_) {
          final Offset m = puno - u * 0.046;
          c.drawLine(m + nG * 0.05, m - nG * 0.05, Paint()
            ..color = tono(const Color(0xFFEDE7DF))
            ..strokeWidth = 0.022);
          _pincel(c, puno - u * 0.02 - palma * 0.03, puno + u * 0.03 - palma * 0.034, 0.004, _enSombra(cuero));
          final double l = nG.dx * _haciaLaLuz.dx + nG.dy * _haciaLaLuz.dy >= 0 ? 1 : -1;
          _pincel(c, puno - u * 0.01 + nG * (0.032 * l), puno + u * 0.036 + nG * (0.028 * l), 0.013,
              Colors.white.withValues(alpha: lejos ? 0.14 : 0.34));
        });
        return;
      }
      // En la calle no hay guantes: las manos, vendadas.
      if (_lugarDelOnline == LugarDelVideo.ringSinGuantes ||
          (_lugarDelOnline == LugarDelVideo.jaula && _recinto.tipo == TipoDeArena.calle)) {
        // La mano vendada: la gasa en la muñeca y la palma, los nudillos fuera.
        final Color gasa = tono(const Color(0xFFE6DFD3));
        _capa(c, [pieza(puno - u * 0.008, puno + u * 0.026, 0.056, 0.056, bulto: 0.004, donde: 0.6)], tinta, piel,
            material: _Material.piel, dentro: (_) {
          for (final double k in const [-0.014, 0.0, 0.014]) {
            _pincel(c, puno + u * 0.012 + nG * k, puno + u * 0.032 + nG * k, 0.0026, _enSombra(piel));
          }
        });
        _capa(c, [pieza(puno - u * 0.062, puno + u * 0.002, 0.056, 0.06)], tinta, gasa, material: _Material.tela,
            dentro: (_) {
          for (final double k in const [0.05, 0.034, 0.018]) {
            _pincel(c, puno - u * k + nG * 0.034, puno - u * (k - 0.01) - nG * 0.034, 0.0032, _enSombra(gasa));
          }
        });
        return;
      }
      final Color guante = tono(a.manopla ?? a.guante);
      _capa(c, [
        pieza(puno - u * 0.05, puno - u * 0.012, 0.06, 0.064),
        pieza(puno - u * 0.016, puno + u * 0.03, 0.07, 0.074, bulto: 0.004, donde: 0.6),
      ], tinta, guante, material: _Material.cuero, dentro: (_) {
        final Color costura = _enSombra(guante);
        // Los dedos fuera del guante, doblados hacia la palma.
        final Offset atras = Offset(-mira, 1);
        final Offset palma = nG.dx * atras.dx + nG.dy * atras.dy >= 0 ? nG : -nG;
        c.drawLine(puno + u * 0.004 + palma * 0.038, puno + u * 0.03 + palma * 0.032, Paint()
          ..color = piel
          ..strokeWidth = 0.016
          ..strokeCap = StrokeCap.round);
        for (final double k in const [0.012, 0.022]) {
          _pincel(c, puno + u * k + palma * 0.028, puno + u * k + palma * 0.046, 0.0026, _enSombra(piel));
        }
        // La costura de los nudillos acolchados.
        _pincel(c, puno - u * 0.014 + nG * 0.046, puno - u * 0.01 - nG * 0.046, 0.0045, costura, comba: -0.006);
        // La cincha de velcro, del color claro de la esquina, con su filo.
        final Offset m = puno - u * 0.034;
        c.drawLine(m + nG * 0.05, m - nG * 0.05, Paint()
          ..color = tono(Color.lerp(a.esquina, Marca.tinta, 0.25)!)
          ..strokeWidth = 0.016);
        c.drawLine(m - u * 0.009 + nG * 0.05, m - u * 0.009 - nG * 0.05, Paint()
          ..color = costura
          ..strokeWidth = 0.003);
        // El brillo del cuero, del lado de los focos.
        final double l = nG.dx * _haciaLaLuz.dx + nG.dy * _haciaLaLuz.dy >= 0 ? 1 : -1;
        _pincel(c, puno - u * 0.01 + nG * (0.03 * l), puno + u * 0.026 + nG * (0.026 * l), 0.009,
            Colors.white.withValues(alpha: lejos ? 0.1 : 0.22));
      });
    }

    if (soloGuante != null) {
      final bool d = soloGuante == _Parte.manoD;
      brazo(d ? h.codoD : h.codoT, d ? h.punoD : h.punoT, !d, hombro: false);
      return;
    }
    if (soloBrazoAtras) {
      brazo(h.codoT, h.punoT, true);
      return;
    }
    if (soloBrazo) {
      brazo(h.codoD, h.punoD, false, mano: !soloHombro);
      return;
    }
    if (soloCabeza) {
      _cabeza(c, h, a, duele);
      return;
    }
    // Detrás: la pierna y el brazo de lejos (si no son los que pegan).
    if (atrasDelante != 2) pierna(h.rodillaT, h.pieT, h.puntaT, true);
    if (atrasDelante != 1 && !sinBrazoAtras) brazo(h.codoT, h.punoT, true);
    // El cuello, con el esternocleidomastoideo; el tronco y la cintura del pantalón.
    final Offset ejeCuello = h.cabeza - h.cuello;
    final Offset fT = _delante(h.cuello, h.cadera, mira);
    final Offset eje = h.cuello - h.cadera;
    final Offset frCabeza = Offset(-h.arribaCabeza.dy, h.arribaCabeza.dx) * (mira >= 0 ? 1 : -1);
    _capa(c, [pieza(h.cuello - ejeCuello * 0.4, h.cuello + ejeCuello * 0.5, 0.1, 0.082)], tinta, a.piel,
        material: a.arbitro ? null : _Material.piel, dentro: (_) {
      if (a.arbitro) return;
      _pincel(c, h.cabeza - frCabeza * 0.004 - h.arribaCabeza * 0.05, h.cuello + fT * 0.036 - eje * 0.02, 0.006,
          _enSombra(a.piel).withValues(alpha: 0.5));
    });
    final Offset cintura = Offset.lerp(h.cadera, h.cuello, 0.2)!;
    _capa(c, [(_tronco(h), _tronco(h, mas: _o))], tinta, a.camisa, brillo: !a.arbitro && a.ropaTronco == null,
        material: a.arbitro || a.ropaTronco != null ? _Material.tela : _Material.piel, dentro: (u) {
      if (!a.arbitro && a.ropaTronco != null) {
        Offset t(double s, double w) => h.cadera + eje * s + fT * w;
        final Color tela = a.ropaTronco!;
        final Color? peto = a.peto;
        if (peto != null) {
          c.drawPath(Path()..addPolygon([t(0.82, 0.14), t(0.82, -0.14), t(0.3, -0.14), t(0.3, 0.14)], true), Paint()..color = peto);
          _pincel(c, t(0.56, 0.12), t(0.56, -0.12), 0.012, _enSombra(peto));
        } else {
          // Las solapas cruzadas del kimono o el escote de la camiseta.
          _pincel(c, t(0.98, 0.02), t(0.42, 0.09), 0.016, _enSombra(tela));
          _pincel(c, t(0.96, 0.08), t(0.62, 0.045), 0.012, _enSombra(tela));
        }
        final Color? nudo = a.cinturon;
        if (nudo != null) {
          _pincel(c, t(0.24, 0.13), t(0.24, -0.13), 0.034, nudo);
          _pincel(c, t(0.24, 0.07), t(0.04, 0.095), 0.014, nudo);
          _pincel(c, t(0.24, 0.07), t(0.06, 0.05), 0.012, nudo);
        }
        return;
      }
      if (a.arbitro) {
        // El cuello de la camisa y la botonadura.
        c.drawLine(h.cuello - fT * 0.03, h.cuello + fT * 0.035, Paint()
          ..color = const Color(0xFF30343C)
          ..strokeWidth = 0.02
          ..strokeCap = StrokeCap.round);
        _pincel(c, h.cuello + fT * 0.05, cintura + fT * 0.07, 0.004, const Color(0xFF30343C));
        return;
      }
      final Color marca = _enSombra(a.piel).withValues(alpha: 0.3);
      Offset t(double s, double w) => h.cadera + eje * s + fT * w;
      if (a.rojezCuerpo > 0) {
        // Donde le van cayendo: las costillas y la boca del estómago.
        final Color rojo = const Color(0xFFC92A30).withValues(alpha: 0.34 * a.rojezCuerpo);
        for (final (double s, double w, double r) in const [(0.52, 0.04, 0.05), (0.42, 0.02, 0.038), (0.6, -0.03, 0.034)]) {
          final Offset p = t(s, w);
          _Malla.disco(p.dx, p.dy, r, rojo, r * 1.7);
        }
      }
      // El pectoral, el dorsal, el serrato y los abdominales.
      _relieveTrazo(c, t(0.76, 0.094), t(0.62, 0.076), t(0.6, 0.02), 0.008, marca);
      _relieve(c, t(0.74, -0.05), t(0.46, -0.034), 0.006, marca, comba: 0.006 * mira);
      for (final double s in const [0.47, 0.54, 0.61]) {
        _relieve(c, t(s, 0.03), t(s - 0.035, 0.05), 0.004, marca);
      }
      for (final double s in const [0.3, 0.4, 0.5]) {
        _relieve(c, t(s, 0.052), t(s + 0.012, 0.07), 0.0042, marca);
      }
      // La uve de la cadera, que se mete en el pantalón.
      _relieve(c, t(0.32, 0.03), t(0.18, 0.052), 0.005, marca, comba: 0.004 * mira);
      if (a.tatuajePecho) {
        final Color tatuaje = _tintaTatuaje.withValues(alpha: 0.6);
        for (int i = 0; i < 4; i++) {
          _trazo(c, t(0.66 + i * 0.022, 0.02), t(0.7 + i * 0.026, 0.05 + i * 0.004), t(0.68 + i * 0.03, 0.08), 0.007,
              tatuaje);
        }
      }
      // El sudor en el pecho o la espalda, del lado de la luz.
      final double l = fT.dx * _haciaLaLuz.dx + fT.dy * _haciaLaLuz.dy >= 0 ? 1 : -1;
      _pincel(c, t(0.85, 0.07 * l), t(0.55, 0.074 * l), 0.008, Colors.white.withValues(alpha: 0.2),
          comba: 0.006 * l * mira);
      // La cintura del pantalón, sombreada igual que el tronco (por encima de
      // los músculos).
      _Malla.volcar(c);
      c.save();
      c.clipPath(Path()
        ..addPolygon([
          h.cadera - eje * 0.3 + fT * 0.2,
          h.cadera - eje * 0.3 - fT * 0.2,
          cintura - fT * 0.2,
          cintura + fT * 0.2,
        ], true));
      _sombrear(c, u, a.calzon, brillo: false, fondo: 0.8);
      c.restore();
      c.drawLine(cintura - fT * 0.2, cintura + fT * 0.2, Paint()
        ..color = Color.lerp(a.calzon, const Color(0xFF15110F), 0.45)!
        ..strokeWidth = 0.024);
      c.drawLine(cintura - eje * 0.036 - fT * 0.2, cintura - eje * 0.036 + fT * 0.2, Paint()
        ..color = _enSombra(a.calzon)
        ..strokeWidth = 0.005);
    });
    _cabeza(c, h, a, duele);
    // Delante: la pierna y el brazo que ve la cámara, y el de atrás que pega.
    pierna(h.rodillaD, h.pieD, h.puntaD, false);
    if (atrasDelante == 2) pierna(h.rodillaT, h.pieT, h.puntaT, false);
    brazo(h.codoD, h.punoD, false);
    if (atrasDelante == 1 && !sinBrazoAtras) brazo(h.codoT, h.punoT, false);
  }

  // ── La cabeza, en sus coordenadas: x hacia delante y y hacia arriba,
  // desde el centro del cráneo.

  /// El perfil entero: nuca, cráneo, frente, ceja, nariz, labios, barbilla y
  /// mandíbula.
  static const List<Offset> _perfil = [
    Offset(-0.040, -0.066), Offset(-0.066, -0.034), Offset(-0.075, 0.004), Offset(-0.068, 0.044),
    Offset(-0.046, 0.070), Offset(-0.012, 0.083), Offset(0.022, 0.080), Offset(0.048, 0.066),
    // La frente, el arco de la ceja y el puente de la nariz, sin escalones.
    Offset(0.066, 0.042), Offset(0.074, 0.018), Offset(0.0705, 0.005), Offset(0.079, -0.009),
    // La punta de la nariz, redonda, y por debajo hasta el labio.
    Offset(0.0905, -0.022), Offset(0.0885, -0.029), Offset(0.079, -0.033),
    // Los labios, la barbilla y la mandíbula.
    Offset(0.0805, -0.041), Offset(0.0775, -0.0475), Offset(0.0795, -0.0535), Offset(0.0725, -0.0625),
    Offset(0.0765, -0.0745), Offset(0.066, -0.0865), Offset(0.036, -0.0855), Offset(0.006, -0.0745),
    Offset(-0.014, -0.058),
  ];

  /// El cráneo por fuera, de la nuca a la frente: por donde crece el pelo.
  static const List<Offset> _craneo = [
    Offset(-0.046, -0.062), Offset(-0.066, -0.034), Offset(-0.075, 0.004), Offset(-0.068, 0.044),
    Offset(-0.046, 0.070), Offset(-0.012, 0.083), Offset(0.022, 0.080), Offset(0.048, 0.066),
    Offset(0.064, 0.050),
  ];

  /// Donde nace el pelo por la cara, de la frente a la nuca: la sien, la
  /// patilla y la vuelta a la oreja.
  ///
  /// La patilla, fina y corta delante de la oreja (era una pastilla gorda que
  /// bajaba hasta la mandíbula: el jugador, «los peinados son muy falsos»).
  static const List<Offset> _nacimiento = [
    Offset(0.058, 0.05), Offset(0.047, 0.046), Offset(0.035, 0.036), Offset(0.025, 0.021), Offset(0.017, 0.006),
    Offset(0.014, -0.01), Offset(0.007, -0.011), Offset(0.002, 0.008), Offset(-0.009, 0.019),
    Offset(-0.023, 0.02), Offset(-0.032, 0.009), Offset(-0.035, -0.016), Offset(-0.04, -0.05),
  ];

  static const Offset _centroCraneo = Offset(-0.004, 0.004);

  /// El pelo sobre el cráneo: [grosor], uno por punto de [_craneo]; con
  /// [puntas], un mechón de más entre cada dos, y con [flequillo], el de
  /// delante cae sobre la frente.
  static List<Offset> _melena(List<double> grosor, {double puntas = 0, double flequillo = 0}) {
    Offset fuera(Offset p, double g) {
      final Offset d = p - _centroCraneo;
      return p + d / d.distance * g;
    }

    final List<Offset> l = [];
    for (int i = 0; i < _craneo.length; i++) {
      l.add(fuera(_craneo[i], grosor[i]));
      if (puntas > 0 && i >= 2 && i < _craneo.length - 1) {
        l.add(fuera((_craneo[i] + _craneo[i + 1]) / 2, (grosor[i] + grosor[i + 1]) / 2 + puntas * (i.isEven ? 1 : 0.6)));
      }
    }
    if (flequillo > 0) {
      l
        ..add(Offset(0.074 + flequillo * 0.4, 0.05 + flequillo * 0.2))
        ..add(Offset(0.07 + flequillo * 0.5, 0.036));
    }
    return [...l, ..._nacimiento];
  }

  static const List<double> _rapado = [0.002, 0.003, 0.0035, 0.0035, 0.0035, 0.0035, 0.0035, 0.003, 0.002];
  static const List<double> _peinadoAtras = [0.003, 0.005, 0.007, 0.009, 0.01, 0.01, 0.009, 0.007, 0.004];

  /// Puntos fijos dentro del pelo rapado: el grano de la máquina.
  static final List<Offset> _grano = () {
    final Random r = Random(9);
    return [
      for (int i = 0; i < 220; i++)
        () {
          final double ang = (36 + r.nextDouble() * 196) * _rad;
          final double radio = 0.04 + r.nextDouble() * 0.04;
          return _centroCraneo + Offset(cos(ang), sin(ang)) * radio;
        }(),
    ];
  }();

  /// La barba entera, con el hueco de la boca.
  ///
  /// Por arriba baja en diagonal de la patilla a la comisura, como una barba
  /// de verdad (era una raya recta a la altura de la nariz).
  static const List<Offset> _barbaLlena = [
    Offset(0.011, -0.011), Offset(0.03, -0.029), Offset(0.05, -0.038), Offset(0.064, -0.036), Offset(0.079, -0.034),
    Offset(0.086, -0.04),
    Offset(0.085, -0.047), Offset(0.07, -0.047), Offset(0.067, -0.052), Offset(0.084, -0.058),
    Offset(0.089, -0.08), Offset(0.073, -0.1), Offset(0.034, -0.096), Offset(-0.016, -0.072),
    Offset(-0.008, -0.04), Offset(0.002, -0.022),
  ];
  static const List<Offset> _bigote = [
    Offset(0.06, -0.034), Offset(0.084, -0.038), Offset(0.087, -0.045), Offset(0.074, -0.044), Offset(0.062, -0.046),
  ];
  static const List<Offset> _perilla = [
    Offset(0.066, -0.055), Offset(0.083, -0.057), Offset(0.088, -0.08), Offset(0.074, -0.1), Offset(0.06, -0.09),
    Offset(0.062, -0.068),
  ];
  /// La cabeza de perfil: el perfil de verdad (frente, ceja, nariz, labios y
  /// mandíbula), la oreja, el ojo bajo la ceja, la barba y el pelo de cada uno
  /// hecho de mechones con su brillo. Con dolor, los ojos se aprietan, se
  /// enrojece la mejilla y asoma el protector de la boca.
  /// Cuánto se encoge la cabeza respecto a la del dibujo: el cuerpo de una
  /// persona mide unas siete cabezas y media; con la grande parecía un muñeco.
  static const double _escalaCabeza = 0.86;

  /// Los píxeles que mide una altura de luchador donde más cerca se ve: a ese
  /// tamaño se hacen las cabezas. Lo pone quien pinta.
  static double _pixelesDeCabeza = 700;

  /// Las cabezas ya hechas, la última usada al final. Una cabeza son unos
  /// doscientos trazados (el pelo y la barba, hebra a hebra) y no se dobla:
  /// se hace una vez por cada gesto e inclinación y luego solo se coloca.
  static final Map<Object, ui.Image> _cabezas = {};
  static const int _topeDeCabezas = 128;

  static void _soltarCabezas() {
    for (final ui.Image im in _cabezas.values) {
      im.dispose();
    }
    _cabezas.clear();
  }

  /// Lo que ocupa una cabeza con su pelo, su coleta y su barba, y cada cuánto
  /// giro se hace otra (la luz viene siempre del mismo lado).
  static const double _radioDeCabeza = 0.17, _giroDeCabeza = pi / 18;

  void _cabeza(Canvas c, _Huesos h, _Aspecto a, double duele) {
    final double giro = atan2(h.arribaCabeza.dx, -h.arribaCabeza.dy);
    final int k = (giro / _giroDeCabeza).round();
    // Cuanto más cerca de la lona, más oscura (_caida).
    // Pocos escalones: cada cabeza nueva se dibuja hebra a hebra, y en mitad de
    // un intercambio eso es un tirón.
    final int nivel = (h.cabeza.dy / 0.18).round().clamp(-5, 0);
    final int gesto = (duele.clamp(0.0, 1.0) * 3).round();
    final bool derecha = h.mira >= 0;
    final double px = _pixelesDeCabeza;
    final Object clave = (a.clave, k, nivel, gesto, derecha, px.round(), a.marcas, a.corte, a.sinAire);
    final int lado = (2 * _radioDeCabeza * px).ceil();
    final ui.Image im = _cabezas.remove(clave) ??
        () {
          final double g = k * _giroDeCabeza;
          final Offset arriba = Offset(sin(g), -cos(g)), centro = Offset(0, nivel * 0.18);
          final ui.PictureRecorder grabadora = ui.PictureRecorder();
          final Canvas cc = Canvas(grabadora)
            ..scale(px)
            ..translate(_radioDeCabeza - centro.dx, _radioDeCabeza - centro.dy);
          final Offset base = centro - arriba * (_rCabeza * 0.9);
          cc
            ..translate(base.dx, base.dy)
            ..scale(_escalaCabeza)
            ..translate(-base.dx, -base.dy);
          _cabezaEntera(cc, h.conCabeza(centro, arriba), a, gesto / 3);
          final ui.Picture dibujo = grabadora.endRecording();
          final ui.Image hecha = dibujo.toImageSync(lado, lado);
          dibujo.dispose();
          return hecha;
        }();
    _cabezas[clave] = im;
    if (_cabezas.length > _topeDeCabezas) _cabezas.remove(_cabezas.keys.first)!.dispose();
    c.save();
    c.translate(h.cabeza.dx, h.cabeza.dy);
    c.rotate(giro - k * _giroDeCabeza);
    c.drawImageRect(im, Rect.fromLTWH(0, 0, 2 * _radioDeCabeza * px, 2 * _radioDeCabeza * px),
        const Rect.fromLTWH(-_radioDeCabeza, -_radioDeCabeza, 2 * _radioDeCabeza, 2 * _radioDeCabeza), _imagenMedia);
    c.restore();
  }

  void _cabezaEntera(Canvas c, _Huesos h, _Aspecto a, double duele) {
    final Offset centro = h.cabeza, arriba = h.arribaCabeza;
    final double lado = h.mira >= 0 ? 1 : -1;
    final Offset fr = Offset(-arriba.dy, arriba.dx) * lado;
    Offset en(double x, double y) => centro + fr * x + arriba * y;
    Offset enO(Offset p) => en(p.dx, p.dy);
    List<Offset> todos(List<Offset> l) => [for (final Offset p in l) enO(p)];
    Offset polar(double ang, double radio) => enO(_centroCraneo + Offset(cos(ang), sin(ang)) * radio);
    Path ovalo(double x, double y, double w, double alto) {
      final Offset c0 = en(x, y), fx = fr * (w / 2), fy = arriba * (alto / 2);
      final Offset e = c0 + fx, n = c0 + fy, o = c0 - fx, s = c0 - fy;
      return Path()
        ..moveTo(e.dx, e.dy)
        ..conicTo((e + fy).dx, (e + fy).dy, n.dx, n.dy, _arco90)
        ..conicTo((o + fy).dx, (o + fy).dy, o.dx, o.dy, _arco90)
        ..conicTo((o - fy).dx, (o - fy).dy, s.dx, s.dy, _arco90)
        ..conicTo((e - fy).dx, (e - fy).dy, e.dx, e.dy, _arco90)
        ..close();
    }

    // Hacia dónde quedan los focos, en las coordenadas de la cabeza.
    final double angLuz = atan2(_haciaLaLuz.dx * arriba.dx + _haciaLaLuz.dy * arriba.dy,
        _haciaLaLuz.dx * fr.dx + _haciaLaLuz.dy * fr.dy);
    final Paint borde = Paint()..color = a.contorno;
    final Paint bordeTrazo = Paint()
      ..color = a.contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = _o * 2
      ..strokeJoin = StrokeJoin.round;
    void contorno(Path p) {
      final Path s = p.shift(_alContorno);
      c.drawPath(s, borde);
      c.drawPath(s, bordeTrazo);
    }

    final Color piel = a.piel, sombraPiel = _enSombra(piel);
    // La nariz rota no vuelve recta: el puente hace un caballete.
    final double torcida = 0.0032 * (a.senales?.nariz ?? 0);
    final Path cara = _cerrada(todos(torcida == 0
        ? _perfil
        : [
            for (int i = 0; i < _perfil.length; i++)
              i == 11 ? _perfil[i] + Offset(torcida, torcida * 0.5) : i == 12 ? _perfil[i] - Offset(torcida * 0.3, torcida * 0.6) : _perfil[i]
          ]));

    // El pelo: el casco sobre el cráneo y lo que sale de él.
    Path? casco;
    Color colorCasco = a.pelo;
    final Path encima = Path();
    bool hayEncima = false;
    void sale(Path p) {
      encima.addPath(p, Offset.zero);
      hayEncima = true;
    }

    // Un mechón: una tira que se afila, por una espina suave (en coordenadas
    // de la cabeza) con su ancho en cada punto.
    Path tira(List<Offset> espina, List<double> ancho) {
      final List<Offset> izq = [], der = [];
      for (int i = 0; i < espina.length; i++) {
        final Offset t = espina[min(i + 1, espina.length - 1)] - espina[max(i - 1, 0)];
        final Offset n = Offset(-t.dy, t.dx) / t.distance * (ancho[i] / 2);
        izq.add(enO(espina[i] + n));
        der.add(enO(espina[i] - n));
      }
      return _cerrada([...izq, ...der.reversed]);
    }

    // Un punto del cráneo en coordenadas de la cabeza (ángulo en grados).
    Offset sobre(double grados, double radio) =>
        _centroCraneo + Offset(cos(grados * _rad), sin(grados * _rad)) * radio;

    switch (a.peinado) {
      case _Peinado.calvo:
        break;
      case _Peinado.rapado:
        casco = _cerrada(todos(_melena(_rapado)));
        colorCasco = Color.lerp(piel, a.pelo, 0.58)!;
      case _Peinado.cresta:
        casco = _cerrada(todos(_melena(_rapado)));
        colorCasco = Color.lerp(piel, a.pelo, 0.42)!;
        // La cresta: una base de la frente a la coronilla y encima mechones
        // echados hacia atrás, montados unos sobre otros; más alta en medio.
        sale(tira([sobre(56, 0.07), sobre(90, 0.082), sobre(130, 0.084), sobre(168, 0.076), sobre(186, 0.07)],
            const [0.006, 0.02, 0.022, 0.016, 0.0]));
        for (int k = 0; k < 7; k++) {
          final double g = 62 + k * 17;
          final double alto = 0.022 + 0.014 * sin((k + 0.5) / 7 * pi);
          sale(tira([
            sobre(g - 7, 0.068),
            sobre(g + 4, 0.074 + alto * 0.55),
            sobre(g + 15, 0.074 + alto),
          ], const [0.03, 0.018, 0.0]));
        }
      case _Peinado.corto:
        casco = _cerrada(todos(_melena(const [0.004, 0.006, 0.009, 0.013, 0.017, 0.021, 0.023, 0.022, 0.017],
            flequillo: 0.006)));
      case _Peinado.mono:
        casco = _cerrada(todos(_melena(_peinadoAtras)));
        sale(ovalo(-0.06, 0.07, 0.05, 0.046));
      case _Peinado.coleta:
        casco = _cerrada(todos(_melena(_peinadoAtras)));
        // La coleta nace en la coronilla, por detrás, y cae con su curva.
        sale(tira(const [
          Offset(-0.05, 0.058), Offset(-0.078, 0.04), Offset(-0.094, 0.006), Offset(-0.098, -0.034),
          Offset(-0.093, -0.074), Offset(-0.082, -0.108), Offset(-0.07, -0.13),
        ], const [0.026, 0.032, 0.032, 0.029, 0.023, 0.014, 0.0]));
      case _Peinado.rizado:
        // Una sola masa de rizos con volumen: el borde, ondulado de rizos
        // pequeños que se montan; no un collar de bolas sueltas.
        Path masa = _cerrada(todos(_melena(const [0.012, 0.017, 0.022, 0.026, 0.028, 0.028, 0.026, 0.022, 0.014])));
        for (double g = 34; g <= 228; g += 9.5) {
          final double fuera = 0.086 + (g > 60 && g < 200 ? 0.006 : 0) + 0.002 * sin(g * 0.7);
          final double r = 0.0095 + 0.002 * sin(g * 1.3);
          masa = Path.combine(ui.PathOperation.union, masa,
              Path()..addOval(Rect.fromCircle(center: enO(sobre(g, fuera - r * 0.6)), radius: r)));
        }
        casco = masa;
      case _Peinado.trenzas:
        casco = _cerrada(todos(_melena(const [0.004, 0.006, 0.007, 0.008, 0.008, 0.008, 0.008, 0.007, 0.005])));
    }
    // La barba que sale de la cara.
    Path? barba;
    switch (a.barba) {
      case _Barba.completa:
        barba = _cerrada(todos(_barbaLlena));
      case _Barba.perilla:
        barba = Path()
          ..addPath(_cerrada(todos(_bigote)), Offset.zero)
          ..addPath(_cerrada(todos(_perilla)), Offset.zero);
      case _Barba.nada || _Barba.sombra:
        break;
    }

    // Primero el contorno de todo, para que salga una sola silueta.
    contorno(cara);
    if (casco != null) contorno(casco);
    if (hayEncima) contorno(encima);

    // La cara.
    final double cierra = duele.clamp(0.0, 1.0);
    c.save();
    c.clipPath(cara);
    // La cara con degradados suaves, no con la forma corrida en escalones
    // (en la nariz y los labios dejaba bordes repetidos, como fantasmas: el
    // jugador, «mejora las caras para que sean más naturales»).
    _sombrearCara(c, cara, piel, en(0.02, -0.01));
    // Una mancha suave de [color] en el punto (x, y) de la cabeza.
    void suave(double x, double y, double radio, Color color) {
      final Offset p = en(x, y);
      c.drawCircle(
          p,
          radio,
          Paint()
            ..shader = ui.Gradient.radial(p, radio, [color, color.withValues(alpha: color.a * 0.5), color.withValues(alpha: 0)],
                const [0, 0.45, 1]));
    }

    // La sombra de la barba afeitada, fundida: alrededor de la barbilla y el
    // bigote, sin bordes.
    if (a.barba != _Barba.nada) {
      final Color barbaRasa =
          Color.lerp(piel, a.pelo, 0.55)!.withValues(alpha: a.barba == _Barba.sombra ? 0.42 : 0.3);
      suave(0.055, -0.075, 0.05, barbaRasa);
      suave(0.02, -0.06, 0.04, barbaRasa.withValues(alpha: barbaRasa.a * 0.7));
      suave(0.077, -0.037, 0.011, barbaRasa);
    }
    // La cuenca del ojo bajo el arco de la ceja, la sombra bajo la nariz, el
    // color de los labios, el pómulo, el surco de la nariz a la boca y la
    // línea de la mandíbula.
    suave(0.057, 0.006, 0.024, sombraPiel.withValues(alpha: 0.42));
    suave(0.083, -0.032, 0.009, sombraPiel.withValues(alpha: 0.4));
    suave(0.077, -0.05, 0.012, Color.lerp(piel, const Color(0xFFA8414E), 0.5)!.withValues(alpha: 0.3));
    suave(0.03, -0.03, 0.03, const Color(0xFFD9675A).withValues(alpha: 0.07));
    if (cierra > 0.3) {
      // El golpe enrojece la mejilla y la ceja.
      c.drawPath(
          ovalo(0.05, -0.018, 0.04, 0.03),
          Paint()
            ..color = const Color(0xFFC0303A).withValues(alpha: 0.3 * cierra));
    }
    if (a.marcas > 0) {
      // Lo que ha ido entrando: el pómulo y la ceja se enrojecen, se hincha
      // debajo del ojo y la nariz acaba cargada.
      suave(0.042, -0.016, 0.026, const Color(0xFFC8323C).withValues(alpha: 0.13 * a.marcas));
      suave(0.07, 0.022, 0.014, const Color(0xFFC8323C).withValues(alpha: 0.11 * a.marcas));
      if (a.marcas >= 2) {
        suave(0.056, -0.009, 0.015, const Color(0xFF6E2B55).withValues(alpha: a.marcas >= 3 ? 0.55 : 0.35));
      }
      if (a.marcas >= 3) {
        suave(0.084, -0.02, 0.012, const Color(0xFFB8232C).withValues(alpha: 0.45));
        _pincel(c, en(0.078, -0.033), en(0.076, -0.046), 0.0026, const Color(0xFF9B101A));
      }
    }
    if (a.corte) {
      // La ceja abierta, con el hilo de sangre que baja por delante del ojo.
      const Color sangre = Color(0xFFA30D18);
      _pincel(c, en(0.058, 0.03), en(0.074, 0.022), 0.0045, sangre);
      _trazo(c, en(0.07, 0.022), en(0.073, 0.004), en(0.064, -0.02), 0.0028, sangre.withValues(alpha: 0.9));
      _trazo(c, en(0.064, -0.02), en(0.06, -0.034), en(0.062, -0.046), 0.0017, sangre.withValues(alpha: 0.75));
      c.drawCircle(en(0.0622, -0.047), 0.0027, Paint()..color = sangre);
    }
    _trazo(c, en(0.073, -0.023), en(0.068, -0.033), en(0.068, -0.044), 0.0026, sombraPiel.withValues(alpha: 0.3));
    _trazo(c, en(-0.012, -0.05), en(0.016, -0.075), en(0.054, -0.085), 0.003, sombraPiel.withValues(alpha: 0.2));
    suave(0.046, -0.012, 0.016, Colors.white.withValues(alpha: 0.08));
    // La aleta de la nariz y su ventana, y el brillo del labio de abajo.
    _trazo(c, en(0.074, -0.02), en(0.071, -0.026), en(0.077, -0.03), 0.0018, sombraPiel.withValues(alpha: 0.55));
    _trazo(c, en(0.08, -0.0295), en(0.084, -0.031), en(0.0875, -0.0295), 0.0016, Color.lerp(sombraPiel, Marca.tinta, 0.4)!.withValues(alpha: 0.6));
    _trazo(c, en(0.071, -0.0535), en(0.075, -0.0555), en(0.079, -0.054), 0.0014, Colors.white.withValues(alpha: 0.2));
    // El brillo del sudor: la nariz y, sin pelo, la calva.
    _pincel(c, en(0.076, -0.006), en(0.087, -0.02), 0.0028, Colors.white.withValues(alpha: 0.22));
    final bool calva = a.peinado == _Peinado.calvo;
    _trazo(c, polar(angLuz - 0.42, 0.064), polar(angLuz, 0.068), polar(angLuz + 0.42, 0.064), calva ? 0.012 : 0.007,
        Colors.white.withValues(alpha: calva ? 0.36 : 0.18));
    if (calva) c.drawCircle(polar(angLuz + 0.1, 0.066), 0.004, Paint()..color = Colors.white.withValues(alpha: 0.6));
    c.drawPaint(_caida);
    c.restore();

    // La oreja (de coliflor, la de los luchadores).
    final Path oreja = ovalo(-0.016, -0.006, a.coliflor ? 0.027 : 0.022, a.coliflor ? 0.034 : 0.036);
    c.drawPath(oreja, Paint()..color = Color.lerp(piel, sombraPiel, 0.15)!);
    c.save();
    c.clipPath(oreja);
    c.drawPath(ovalo(-0.019, -0.009, 0.018, 0.03), Paint()..color = sombraPiel.withValues(alpha: 0.55));
    c.drawPath(ovalo(-0.014, -0.004, 0.014, 0.026), Paint()..color = piel);
    c.restore();
    c.drawPath(
        oreja,
        Paint()
          ..color = sombraPiel.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.0016);
    _trazo(c, en(-0.022, 0.006), en(-0.025, -0.008), en(-0.016, -0.019), 0.0035, sombraPiel);
    _pincel(c, en(-0.008, -0.002), en(-0.008, -0.012), 0.003, sombraPiel);
    if (a.coliflor) {
      c.drawCircle(en(-0.019, 0.0), 0.0045, Paint()..color = sombraPiel.withValues(alpha: 0.5));
      c.drawCircle(en(-0.014, -0.011), 0.0035, Paint()..color = sombraPiel.withValues(alpha: 0.45));
    }

    // El ojo, de perfil: la almendra, el iris oscuro, el brillo y el párpado;
    // con el golpe, apretado.
    final Paint tinta = Paint()..color = Marca.tinta;
    if (cierra < 0.5) {
      final Offset ojoA = en(0.047, 0.004), ojoB = en(0.068, 0.001);
      final Offset arribaO = en(0.057, 0.017), abajoO = en(0.058, -0.008);
      final Path ojo = Path()
        ..moveTo(ojoA.dx, ojoA.dy)
        ..quadraticBezierTo(arribaO.dx, arribaO.dy, ojoB.dx, ojoB.dy)
        ..quadraticBezierTo(abajoO.dx, abajoO.dy, ojoA.dx, ojoA.dy)
        ..close();
      c.drawPath(ojo, Paint()..color = Color.lerp(const Color(0xFFCDBDB0), sombraPiel, 0.35)!);
      c.save();
      c.clipPath(ojo);
      c.drawCircle(en(0.0625, 0.0035), 0.0064, Paint()..color = const Color(0xFF3A2416));
      c.drawCircle(en(0.0632, 0.0035), 0.0032, tinta);
      c.drawPath(ovalo(0.057, 0.011, 0.03, 0.01), Paint()..color = sombraPiel.withValues(alpha: 0.35));
      c.restore();
      c.drawCircle(en(0.0645, 0.006), 0.0011, Paint()..color = Colors.white.withValues(alpha: 0.45));
      _trazo(c, en(0.045, 0.006), en(0.057, 0.0135), en(0.0695, 0.0015), 0.0032,
          Color.lerp(sombraPiel, Marca.tinta, 0.5)!);
      _trazo(c, en(0.05, 0.0), en(0.058, -0.0045), en(0.066, -0.0015), 0.0018, sombraPiel);
    } else {
      _trazo(c, en(0.047, 0.005), en(0.057, -0.001), en(0.068, 0.002), 0.0045, tinta.color);
      _trazo(c, en(0.05, 0.012), en(0.058, 0.01), en(0.066, 0.011), 0.0022, sombraPiel);
    }
    // La ceja, gruesa; baja y se frunce con el golpe.
    final double baja = 0.006 * cierra;
    _trazo(c, en(0.043, 0.019 - baja * 0.3), en(0.058, 0.025 - baja), en(0.076, 0.018 - baja * 1.5), 0.0065,
        Color.lerp(a.pelo, sombraPiel, 0.35)!.withValues(alpha: 0.85));
    // Las cicatrices: la ceja partida, sin pelo donde la cosieron, y el pómulo.
    if (a.senales case final Senales s when s.ceja + s.pomulo > 0) {
      final Color nueva = Color.lerp(piel, const Color(0xFFF2C9BC), 0.55)!, borde = sombraPiel.withValues(alpha: 0.55);
      for (int i = 0; i < min(s.ceja, 3); i++) {
        final double x = 0.0615 - i * 0.0085, sube = i == 1 ? 0.004 : 0;
        _pincel(c, en(x + 0.0008, 0.031 + sube), en(x + 0.0048, 0.012), 0.0036, borde);
        _pincel(c, en(x, 0.031 + sube), en(x + 0.004, 0.012), 0.0026, nueva);
      }
      if (s.pomulo > 0) {
        _pincel(c, en(0.032, -0.012), en(0.05, -0.021), 0.003, borde);
        _pincel(c, en(0.032, -0.011), en(0.05, -0.02), 0.002, nueva);
      }
    }

    // La barba de pelo, con sus mechones hacia abajo.
    if (barba != null) {
      final Color colorBarba = Color.lerp(a.pelo, piel, 0.08)!;
      final Color mecha = _enSombra(colorBarba), luzBarba = _enLuz(colorBarba);
      c.save();
      c.clipPath(barba);
      // El tono con su volumen (más oscuro abajo y atrás) y el pelo que cae.
      c.drawPaint(Paint()..color = colorBarba);
      final Rect rb = barba.getBounds();
      c.drawRect(
          rb,
          Paint()
            ..shader = ui.Gradient.linear(en(0.05, -0.1), en(0.06, -0.04),
                [mecha.withValues(alpha: 0.75), mecha.withValues(alpha: 0)]));
      final Random rr = Random(23);
      for (int i = 0; i < 70; i++) {
        final double x = -0.02 + rr.nextDouble() * 0.11, y = -0.03 - rr.nextDouble() * 0.075;
        final double largo = 0.006 + rr.nextDouble() * 0.008;
        _pincel(c, en(x, y), en(x + largo * 0.25, y - largo), 0.0012 + rr.nextDouble() * 0.0008,
            rr.nextInt(3) == 0 ? luzBarba.withValues(alpha: 0.3) : mecha.withValues(alpha: 0.55),
            comba: 0.001);
      }
      c.restore();
      // Por arriba, en la mejilla, pelillos que suben: se funde con la piel.
      if (a.barba == _Barba.completa) {
        for (int i = 0; i < 22; i++) {
          final double t = i / 21;
          final Offset p = Offset.lerp(const Offset(0.012, -0.014), const Offset(0.062, -0.039), t)!;
          final double sube = 0.003 + (i % 3) * 0.0015;
          _pincel(c, en(p.dx - 0.001, p.dy - 0.004), en(p.dx + 0.001, p.dy + sube), 0.0011,
              (i.isEven ? colorBarba : mecha).withValues(alpha: 0.8), comba: 0.0006);
        }
      }
      // Pelos que se escapan por abajo: el borde no es una pegatina.
      for (int i = 0; i < 16; i++) {
        final double t = i / 15;
        final Offset p = a.barba == _Barba.perilla
            ? Offset(0.062 + t * 0.024, -0.093 + sin(t * pi) * -0.006)
            : Offset(-0.01 + t * 0.09, -0.07 - sin(t * pi * 0.9) * 0.028);
        _pincel(c, en(p.dx, p.dy + 0.004), en(p.dx + 0.002, p.dy - 0.004), 0.0014,
            i.isEven ? colorBarba : mecha, comba: 0.0008);
      }
    }
    // La boca; si duele, se abre y asoma el protector del color de su esquina.
    if ((cierra > 0.55 || a.sinAire) && !a.arbitro) {
      c.drawPath(ovalo(0.073, -0.05, 0.02, 0.013), tinta);
      c.drawPath(ovalo(0.075, -0.0495, 0.015, 0.0055), Paint()..color = a.calzonLuz);
    } else {
      _trazo(c, en(0.066, -0.049), en(0.073, -0.0502), en(0.0785, -0.0478), 0.0019,
          Color.lerp(sombraPiel, Marca.tinta, 0.45)!.withValues(alpha: 0.85));
    }

    // El pelo encima de todo: el casco y lo que sale, con sus mechones y el
    // brillo de los focos que corre a lo largo de ellos.
    void mecha(double a0, double a1, double radio, double grueso, Color color, {double comba = 0.004}) {
      final double am = (a0 + a1) / 2;
      _trazo(c, polar(a0, radio), polar(am, radio + comba), polar(a1, radio), grueso, color);
    }

    final Color oscuro = _enSombra(a.pelo), claro = _enLuz(a.pelo);
    // El brillo de los focos: una franja suave sobre el pelo y unas hebras
    // largas de luz; nada de rayitas cortas (parecían dientes).
    void brilloDelPelo(double radio) {
      mecha(angLuz - 0.62, angLuz + 0.62, radio, 0.014, Colors.white.withValues(alpha: 0.07));
      mecha(angLuz - 0.42, angLuz + 0.42, radio + 0.001, 0.007, Colors.white.withValues(alpha: 0.09));
      for (int k = 0; k < 5; k++) {
        final double d = (k - 2) * 0.05;
        mecha(angLuz - 0.36 + d, angLuz + 0.3 + d * 1.5, radio - 0.006 + k * 0.003, 0.0018,
            Colors.white.withValues(alpha: 0.22 - (k - 2).abs() * 0.04),
            comba: 0.003);
      }
    }

    // Hebras que siguen el peinado: de [g0] a [g1] grados (de atrás hacia
    // delante o al revés), entre los radios [r0] y [r1].
    void hebras(int n, int semilla, double g0, double g1, double r0, double r1, {double largo = 0.5}) {
      final Random r = Random(semilla);
      for (int i = 0; i < n; i++) {
        final double ini = g0 + (g1 - g0) * r.nextDouble() * (1 - largo);
        final double fin = ini + (g1 - g0) * largo * (0.6 + 0.4 * r.nextDouble());
        final double radio = r0 + (r1 - r0) * r.nextDouble();
        final bool luz = r.nextInt(3) == 0;
        mecha(ini * _rad, fin * _rad, radio, 0.0012 + r.nextDouble() * 0.0012,
            luz ? claro.withValues(alpha: 0.32) : oscuro.withValues(alpha: 0.55),
            comba: 0.002 + r.nextDouble() * 0.003);
      }
    }

    // Donde el pelo se encuentra con la frente y la sien: unos pelillos
    // sueltos, que el borde no sea una pegatina.
    void pelillos(Color color) {
      final List<Offset> borde = _nacimiento;
      for (int i = 0; i < 5; i++) {
        final Offset p = borde[i], q = borde[i + 1];
        for (int k = 0; k < 3; k++) {
          final Offset m = Offset.lerp(p, q, (k + 0.5) / 3)!;
          final Offset hacia = m - _centroCraneo;
          final Offset fuera = Offset(hacia.dx, hacia.dy * 0.3);
          final Offset u = fuera / fuera.distance;
          _pincel(c, enO(m - u * 0.003), enO(m + u * 0.006), 0.0012, color.withValues(alpha: 0.5));
        }
      }
    }

    if (casco != null) {
      c.save();
      c.clipPath(casco);
      _sombrear(c, casco, colorCasco, fondo: 0.75, brillo: false);
      switch (a.peinado) {
        case _Peinado.rapado || _Peinado.cresta:
          // El grano de la máquina, fino, y el degradado hacia la piel por abajo.
          c.drawPoints(
              ui.PointMode.points,
              todos(_grano),
              Paint()
                ..color = Color.lerp(a.pelo, Marca.tinta, 0.15)!.withValues(alpha: 0.32)
                ..strokeWidth = 0.0019
                ..strokeCap = StrokeCap.round);
          c.drawPaint(Paint()
            ..shader = ui.Gradient.linear(en(0, 0.02), en(0, -0.06), [piel.withValues(alpha: 0), piel.withValues(alpha: 0.5)]));
          mecha(angLuz - 0.5, angLuz + 0.5, 0.074, 0.012, Colors.white.withValues(alpha: 0.08));
        case _Peinado.corto:
          // Peinado hacia delante y arriba.
          hebras(34, 3, 175, 70, 0.056, 0.088, largo: 0.45);
          brilloDelPelo(0.079);
        case _Peinado.mono || _Peinado.coleta:
          // Recogido hacia atrás: las hebras van de la frente a la coronilla.
          hebras(30, 5, 60, 158, 0.06, 0.08, largo: 0.6);
          brilloDelPelo(0.076);
        case _Peinado.rizado:
          // Los rizos por dentro: vueltas pequeñas en sombra con su brillo.
          final Random r = Random(7);
          // Primero la sombra de cada rizo (abajo, lejos de la luz) y luego su
          // brillo arriba: textura prieta, sin círculos huecos.
          // Repartidos por toda la masa (los que caen fuera, fuera).
          final List<(Offset, double, double)> bucles = [];
          for (int i = 0; i < 400 && bucles.length < 150; i++) {
            final Offset q = enO(_centroCraneo + Offset(-0.1 + r.nextDouble() * 0.17, -0.07 + r.nextDouble() * 0.17));
            if (casco.contains(q)) bucles.add((q, 0.0032 + r.nextDouble() * 0.0018, r.nextDouble() * 2 * pi));
          }
          for (final (Offset cen, double rr, double ini) in bucles) {
            c.drawArc(Rect.fromCircle(center: cen, radius: rr), ini, 3.6, false, Paint()
              ..color = oscuro.withValues(alpha: 0.6)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.0022
              ..strokeCap = StrokeCap.round);
          }
          for (final (Offset cen, double rr, double ini) in bucles) {
            c.drawArc(Rect.fromCircle(center: cen + Offset(0, -rr * 0.3), radius: rr * 0.8), ini + 3.8, 1.5, false, Paint()
              ..color = claro.withValues(alpha: 0.3)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.0014
              ..strokeCap = StrokeCap.round);
          }
          mecha(angLuz - 0.5, angLuz + 0.5, 0.08, 0.016, Colors.white.withValues(alpha: 0.06));
        case _Peinado.trenzas:
          // Las filas de trenzas pegadas, con la raya de piel entre ellas.
          for (int f = 0; f < 5; f++) {
            final double radio = 0.077 * (0.98 - f * 0.12);
            for (double ang = 38; ang < 226; ang += 8) {
              final Offset p = polar(ang * _rad, radio), q = polar((ang + 6) * _rad, radio + 0.006);
              _pincel(c, p, q, 0.006, oscuro);
              _pincel(c, p, q, 0.0022, claro.withValues(alpha: 0.4));
            }
            mecha(38 * _rad, 226 * _rad, radio - 0.0075, 0.0018, piel.withValues(alpha: 0.45), comba: 0);
          }
          mecha(angLuz - 0.5, angLuz + 0.5, 0.078, 0.012, Colors.white.withValues(alpha: 0.06));
        case _Peinado.calvo:
          break;
      }
      // La línea del pelo sobre la cara sin ribete: se pinta encima con el
      // color del pelo, que se funda con la frente.
      final Path linea = Path();
      for (int i = 0; i < _nacimiento.length; i++) {
        final Offset q = enO(_nacimiento[i]);
        i == 0 ? linea.moveTo(q.dx, q.dy) : linea.lineTo(q.dx, q.dy);
      }
      c.drawPath(
          linea,
          Paint()
            ..color = Color.lerp(colorCasco, oscuro, 0.25)!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.005
            ..strokeJoin = StrokeJoin.round);
      c.restore();
      if (a.peinado != _Peinado.rapado && a.peinado != _Peinado.cresta && a.peinado != _Peinado.trenzas) {
        pelillos(a.pelo);
      }
      // El borde de arriba, con hebras que se escapan: que no sea un casco.
      if (a.peinado == _Peinado.corto) {
        final Random r = Random(17);
        for (int i = 0; i < 26; i++) {
          final double g = 40 + i * 5.2 + r.nextDouble() * 3;
          _pincel(c, enO(sobre(g + 6, 0.07)), enO(sobre(g - 4, 0.087 + 0.004 * r.nextDouble() + (g < 110 ? 0.003 : 0))),
              0.0026, i.isEven ? a.pelo : oscuro, comba: 0.002);
        }
      }
    }
    if (hayEncima) {
      c.save();
      c.clipPath(encima);
      _sombrear(c, encima, a.pelo, fondo: 0.7, brillo: false);
      switch (a.peinado) {
        case _Peinado.cresta || _Peinado.corto:
          // Cada mechón, con sus hebras a lo largo.
          final Random r = Random(11);
          final bool cresta = a.peinado == _Peinado.cresta;
          for (int k = 0; k < (cresta ? 7 : 4); k++) {
            final double g = cresta ? 62 + k * 17 : 66 + k * 11;
            for (int j = 0; j < 3; j++) {
              final double d = (j - 1) * 3.0 + r.nextDouble() * 2;
              final Offset p0 = cresta ? sobre(g - 6 + d, 0.07) : sobre(g + 11 + d, 0.071);
              final Offset p1 = cresta ? sobre(g + 15 + d * 0.3, 0.096 + 0.01 * sin((k + 0.5) / 7 * pi)) : sobre(g - 8 + d * 0.3, 0.088);
              _pincel(c, enO(p0), enO(p1), 0.0016, j == 1 ? claro.withValues(alpha: 0.35) : oscuro.withValues(alpha: 0.6),
                  comba: 0.002);
            }
          }
        case _Peinado.mono:
          // El moño enrollado y la goma.
          for (int k = 0; k < 4; k++) {
            c.drawArc(
                Rect.fromCircle(center: en(-0.06, 0.07), radius: 0.008 + k * 0.0045),
                0.5 + k,
                3.4,
                false,
                Paint()
                  ..color = k.isEven ? oscuro.withValues(alpha: 0.7) : claro.withValues(alpha: 0.35)
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 0.002
                  ..strokeCap = StrokeCap.round);
          }
          _pincel(c, en(-0.052, 0.047), en(-0.044, 0.06), 0.006, Marca.tinta);
        case _Peinado.coleta:
          // Las hebras a lo largo de la coleta y la goma arriba.
          const List<Offset> espina = [
            Offset(-0.05, 0.058), Offset(-0.078, 0.04), Offset(-0.094, 0.006), Offset(-0.098, -0.034),
            Offset(-0.093, -0.074), Offset(-0.082, -0.108), Offset(-0.07, -0.13),
          ];
          for (int j = 0; j < 7; j++) {
            final double lado = (j - 3) / 3 * 0.011;
            final List<Offset> l = [for (final Offset p in espina) p + Offset(lado * 0.9, lado * 0.3)];
            final Path hebra = Path()..moveTo(enO(l.first).dx, enO(l.first).dy);
            for (int i = 1; i < l.length - 1; i++) {
              final Offset m = enO(l[i]), n = enO((l[i] + l[i + 1]) / 2);
              hebra.quadraticBezierTo(m.dx, m.dy, n.dx, n.dy);
            }
            c.drawPath(
                hebra,
                Paint()
                  ..color = j.isEven ? oscuro.withValues(alpha: 0.6) : claro.withValues(alpha: 0.3)
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 0.0016
                  ..strokeCap = StrokeCap.round);
          }
          _pincel(c, en(-0.057, 0.034), en(-0.075, 0.062), 0.0038, Color.lerp(oscuro, Marca.tinta, 0.6)!);
        default:
          break;
      }
      c.restore();
    }
    // El casco: la banda acolchada de la frente a la nuca, la orejera y la
    // cinta de la barbilla. La cara queda a la vista.
    final Color? protector = a.casco;
    if (protector != null) {
      final List<Offset> cascoFuera = [for (int g = 34; g <= 214; g += 12) polar(g * _rad, 0.089)];
      final List<Offset> cascoDentro = [for (int g = 214; g >= 34; g -= 12) polar(g * _rad, 0.055)];
      final Path cascoBanda = Path()..addPolygon([...cascoFuera, ...cascoDentro], true);
      final Path cascoOreja = ovalo(-0.016, -0.014, 0.052, 0.066);
      final Paint cascoFilo = Paint()
        ..color = a.contorno
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.007
        ..strokeJoin = StrokeJoin.round;
      _pincel(c, en(-0.01, -0.035), en(0.036, -0.066), 0.012, _enSombra(protector));
      for (final Path parte in [cascoBanda, cascoOreja]) {
        c.drawPath(parte, cascoFilo);
        c.drawPath(parte, Paint()..color = protector);
      }
      c.drawCircle(en(-0.016, -0.014), 0.009, Paint()..color = _enSombra(protector));
      _trazo(c, polar(1.0, 0.078), polar(1.55, 0.08), polar(2.1, 0.078), 0.008, Colors.white.withValues(alpha: 0.35));
    }
  }

  /// El rastro de un puño o un pie rápido: una cinta que se afila hacia atrás.
  void _arco(Canvas c, List<Offset> p, Color color, double alfa) {
    // Fina y que se afila hacia atrás: con grosor parecía una mancha.
    final Color claro = Color.lerp(color, Colors.white, 0.85)!;
    // Una sola curva suave por los tres puntos, afilada en las puntas.
    _Malla.lente(p.first, p[1] * 2 - (p.first + p.last) / 2, p.last, 0.024, claro.withValues(alpha: 0.5 * alfa), f: 0.01);
    _Malla.volcar(c);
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

  // ── Los efectos ──

  void _impacto(Canvas c, _Efecto e) {
    final double k = e.edad, vivo = 1 - k;
    final Random r = Random(e.semilla);
    // Como en una retransmisión, no como en un tebeo (diciembre de 2026): un
    // fogonazo corto de los focos sobre la piel mojada y el sudor que salta.
    final double destello = pow(vivo, 3).toDouble();
    final double radio = 0.05 + 0.1 * e.fuerza;
    c.drawCircle(
        e.donde,
        radio,
        Paint()
          ..shader = ui.Gradient.radial(e.donde, radio, [
            Colors.white.withValues(alpha: 0.75 * destello),
            const Color(0xFFFFE9CC).withValues(alpha: 0.25 * destello),
            const Color(0x00FFE9CC),
          ], const [0, 0.35, 1]));
    // El sudor que salta con el golpe, hacia donde va el golpe, y cae: una
    // nube de gotas finas, cada una con su estela.
    final int gotas = (10 + 26 * e.fuerza).round();
    for (int i = 0; i < gotas; i++) {
      final double ang = (r.nextDouble() - 0.5) * 2.2 - 0.3;
      final double vel = (0.4 + r.nextDouble() * 1.1) * (0.45 + e.fuerza);
      final Offset v = Offset(cos(ang) * e.hacia, sin(ang)) * vel;
      final double tt = k * 0.6;
      final Offset p = e.donde + v * tt + Offset(0, 1.6 * tt * tt);
      final double gota = 0.0025 + 0.005 * r.nextDouble() * r.nextDouble();
      final double alfa = (0.55 + 0.4 * r.nextDouble()) * vivo;
      final Offset cola = p - v * 0.03;
      _Malla.lente(cola, (cola + p) / 2, p, gota * 1.3, const Color(0xFFEAF2F8).withValues(alpha: alfa * 0.4));
      _Malla.disco(p.dx, p.dy, gota, const Color(0xFFF2F7FA).withValues(alpha: alfa), 0.0014);
    }
    _Malla.volcar(c);
  }

  void _polvo(Canvas c, _Efecto e) {
    final double k = e.edad, vivo = 1 - k;
    final double sale = Curves.easeOutCubic.transform(k);
    _ovaloSuave(c, Rect.fromCenter(center: e.donde, width: 0.25 + 1.0 * e.fuerza * sale, height: 0.05 + 0.08 * sale),
        AppColors.silver.withValues(alpha: 0.32 * vivo), 0.03);
    final Random r = Random(e.semilla);
    for (int i = 0; i < 12; i++) {
      final double lado = r.nextBool() ? 1 : -1;
      final Offset p = e.donde +
          Offset(lado * (0.1 + r.nextDouble() * 0.5) * sale * e.fuerza, -(0.04 + r.nextDouble() * 0.22) * sale);
      _Malla.disco(p.dx, p.dy, 0.004 + 0.006 * r.nextDouble(), AppColors.silver.withValues(alpha: 0.3 * vivo), 0.002);
    }
    _Malla.volcar(c);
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
    for (int i = 0; i < 70; i++) {
      final double x0 = r.nextDouble() * s.width, y0 = -10 - r.nextDouble() * s.height * 0.7;
      final double cae = s.height * (0.28 + r.nextDouble() * 0.3);
      final double vaiven = 8 + r.nextDouble() * 14, giro = 2 + r.nextDouble() * 5, fase = r.nextDouble() * 6;
      final double y = y0 + f.confeti * cae;
      if (y > s.height + 10) continue;
      final double x = x0 + sin(f.confeti * 3 + fase) * vaiven;
      // Gira sobre sí mismo: se estrecha y se ensancha.
      final double ancho = cos(f.confeti * giro * 1.3 + fase).abs() * 0.8 + 0.2;
      _Malla.papel(x, y, 7, 3.5 * ancho, fase + f.confeti * giro, colores[i % colores.length]);
    }
    _Malla.volcar(canvas);
  }

  @override
  bool shouldRepaint(_Escena o) => true;
}

/// Tu peleador de pie, en guardia, con el aspecto [aspecto]: la vista previa de
/// la creación de carrera. Respira (un rebote suave) salvo con "reducir
/// movimiento". Se pinta con lo mismo que el resumen de la pelea.
class FiguraDeLuchador extends StatefulWidget {
  final AspectoElegido aspecto;
  final Color esquina;
  final double alto;
  const FiguraDeLuchador({super.key, required this.aspecto, required this.esquina, this.alto = 220});

  @override
  State<FiguraDeLuchador> createState() => _FiguraDeLuchadorState();
}

class _FiguraDeLuchadorState extends State<FiguraDeLuchador> {
  /// Respira a treinta por segundo: es un balanceo lento y se ve igual que a
  /// sesenta, y cada fotograma dibuja al luchador entero (6 ms en un PC).
  static const int _cada = 33, _medio = 1400;
  final ValueNotifier<double> _respira = ValueNotifier(0);
  Timer? _pulso;
  int _ms = 0;

  void _late(Timer _) {
    _ms = (_ms + _cada) % (_medio * 2);
    _respira.value = _ms <= _medio ? _ms / _medio : 2 - _ms / _medio;
  }

  @override
  void initState() {
    super.initState();
    _Texturas.cargar().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Quieto con "reducir movimiento" y mientras lo tapa otra pantalla.
    if (AppMotion.of(context, const Duration(milliseconds: _medio)) == Duration.zero || !TickerMode.valuesOf(context).enabled) {
      _pulso?.cancel();
      _pulso = null;
    } else {
      _pulso ??= Timer.periodic(const Duration(milliseconds: _cada), _late);
    }
  }

  @override
  void dispose() {
    _pulso?.cancel();
    _respira.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _Aspecto a = _Aspecto.elegido(widget.aspecto, widget.esquina);
    return SizedBox(
      height: widget.alto,
      width: widget.alto * 0.8,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _respira,
          builder: (_, _) => CustomPaint(
            painter: _Retrato(a, Curves.easeInOut.transform(_respira.value)),
          ),
        ),
      ),
    );
  }
}

/// La cara de un peleador, quieta: con lo que le han dejado las peleas. Una
/// imagen ya hecha por cada cara ([_Escena._cabeza]): no cuesta pintarla.
class CaraDeLuchador extends StatefulWidget {
  final String nombre;
  final Senales senales;
  final Color esquina;
  final double lado;
  const CaraDeLuchador(
      {super.key, required this.nombre, required this.senales, required this.esquina, this.lado = 96});

  @override
  State<CaraDeLuchador> createState() => _CaraDeLuchadorState();
}

class _CaraDeLuchadorState extends State<CaraDeLuchador> {
  @override
  void initState() {
    super.initState();
    _Texturas.cargar().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    Senales.registro[widget.nombre] = widget.senales;
    return RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          size: Size.square(widget.lado),
          painter: _Retrato(_Aspecto.de(widget.nombre, widget.esquina), 0, busto: true),
        ),
      ),
    );
  }
}

/// La misma cara, para enseñar muchas a la vez (lib/cartas_screen.dart): se
/// pinta una vez a su tamaño, una por fotograma como mucho, y se guarda.
class CaraGuardada extends StatefulWidget {
  final String nombre;
  final Senales senales;
  final Color esquina;
  final double lado;
  const CaraGuardada(
      {super.key, required this.nombre, required this.senales, required this.esquina, required this.lado});

  @override
  State<CaraGuardada> createState() => _CaraGuardadaState();
}

class _CaraGuardadaState extends State<CaraGuardada> {
  static const int _tope = 90;
  static final Map<String, ui.Image> _hechas = {};
  static final List<_CaraGuardadaState> _esperan = [];
  static bool _pedido = false;

  ui.Image? _imagen;
  String _clave = '';

  static void _siguientes() {
    if (_pedido || _esperan.isEmpty) return;
    _pedido = true;
    WidgetsBinding.instance.scheduleFrameCallback((_) {
      _pedido = false;
      bool hecha = false;
      // Las que ya están, todas; por hacer, una. Si la lista pasa a toda
      // velocidad, ninguna: se dibujan las que se queden a la vista.
      for (final _CaraGuardadaState e in [..._esperan]) {
        if (!e.mounted) {
          _esperan.remove(e);
          continue;
        }
        if (!_hechas.containsKey(e._clave)) {
          if (hecha || Scrollable.recommendDeferredLoadingForContext(e.context)) continue;
          hecha = true;
        }
        _esperan.remove(e);
        e._ponla();
      }
      _siguientes();
    });
  }

  void _mirar() {
    final int px = (widget.lado * min(2.5, MediaQuery.devicePixelRatioOf(context))).round();
    final String clave = '${widget.nombre}|${widget.senales.clave}|${widget.esquina.toARGB32()}|'
        '${AspectoElegido.registro[widget.nombre]?.toJson().values.join('.') ?? ''}|$px';
    if (clave == _clave && _imagen != null) return;
    _clave = clave;
    if (_hechas[clave] != null && _Texturas.cargadas) {
      _ponla(avisa: false);
      return;
    }
    if (_Texturas.cargadas) return _aLaCola();
    _Texturas.cargar().then((_) => _aLaCola());
  }

  void _aLaCola() {
    if (!mounted || _esperan.contains(this)) return;
    _esperan.add(this);
    _siguientes();
  }

  void _ponla({bool avisa = true}) {
    ui.Image? i = _hechas.remove(_clave);
    if (i == null) {
      final int px = int.parse(_clave.split('|').last);
      Senales.registro[widget.nombre] = widget.senales;
      final ui.PictureRecorder r = ui.PictureRecorder();
      final Size s = Size.square(px.toDouble());
      _Retrato(_Aspecto.de(widget.nombre, widget.esquina), 0, busto: true).paint(Canvas(r), s);
      final ui.Picture p = r.endRecording();
      i = p.toImageSync(px, px);
      p.dispose();
    }
    // La última usada, al final: se tira la que hace más que no se mira.
    _hechas[_clave] = i;
    if (_hechas.length > _tope) _hechas.remove(_hechas.keys.first)?.dispose();
    // Con su propia copia: aunque la guardada se tire, esta sigue valiendo.
    _imagen?.dispose();
    _imagen = i.clone();
    if (avisa) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mirar();
  }

  @override
  void didUpdateWidget(CaraGuardada o) {
    super.didUpdateWidget(o);
    _mirar();
  }

  @override
  void dispose() {
    _esperan.remove(this);
    _imagen?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: widget.lado,
        child: _imagen == null ? null : RawImage(image: _imagen, fit: BoxFit.contain, filterQuality: FilterQuality.low),
      );
}

class _Retrato extends CustomPainter {
  final _Aspecto a;
  final double rebote;

  /// Solo la cabeza y los hombros.
  final bool busto;
  _Retrato(this.a, this.rebote, {this.busto = false});

  @override
  void paint(Canvas canvas, Size s) {
    final _Huesos h = _Huesos.de(_guardia(0, 1, rebote * 0.35));
    final _Escena e = _Escena(_Fotograma(
      seg: 0, lento: 0, cortinilla: -1, dueleActor: 0, dueleReceptor: 0, zoom: 1,
      foco: Offset.zero, temblor: Offset.zero, actor: h, receptor: h, arbitro: null,
      capas: _Capas.normal, atrasDelante: 0, guantesEncima: const [], soloHombro: false,
      arcos: const [], apuro: 0, dondeAprieta: null, aspectoActor: a, aspectoReceptor: a,
      efectos: const [], fogonazo: 0, rayos: 0, segRotulo: 0, confeti: 0,
      colorConfeti: Colors.transparent, bullicio: 0,
    ));
    final double u = busto ? s.height / 0.29 : s.height / 1.04;
    _Escena._pixelesDeCabeza = u * _Escena._densidad();
    canvas.save();
    if (busto) {
      canvas.translate(s.width * 0.46 - h.cabeza.dx * u, s.height * 0.44 - h.cabeza.dy * u);
      canvas.scale(u);
    } else {
      canvas.translate(s.width / 2, s.height * 0.96);
      canvas.scale(u);
      e._sombra(canvas, h);
    }
    e._luchador(canvas, h, a, 0, sinPiernas: busto);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Retrato o) => o.rebote != rebote || !identical(o.a, a) || o.busto != busto;
}

// ── Para las cinemáticas (widgets/figura_de_cine.dart) ──

/// Las texturas de este dibujo, cargadas antes de pintar.
Future<void> cargarTexturasDe2D() => _Texturas.cargar();

/// Un paso de [fase] (de 0 a 1): la rodilla se dobla al adelantar la pierna.
_Postura _pasoDeCine(double fase) {
  final double a = fase * 2 * pi;
  double muslo(double x) => 24 * sin(x);
  double espinilla(double x) => muslo(x) - 6 - 36 * max(0.0, cos(x));
  return _Postura(
      tronco: 5, cabeza: -4,
      hD: -20 * sin(a), cD: -20 * sin(a) + 22, hT: 20 * sin(a), cT: 20 * sin(a) + 22,
      mD: muslo(a), rD: espinilla(a), mT: muslo(a + pi), rT: espinilla(a + pi));
}

/// [nombre] vestido como toca y ya dibujado como imagen: con la ropa de
/// [deporte] o, si se da [camiseta], de calle. [pose]: 0 guardia, 1 victoria,
/// 2 de pie, 3 andando (en su [fase]). Las posiciones, en píxeles de la imagen.
({ui.Image imagen, Offset pies, Offset manoD, Offset manoT, Offset pecho, double u}) dibujarVestidoDeCine(
    String nombre, Color esquina, int pose,
    {required double alto,
    double fase = 0,
    AspectoElegido? aspecto,
    Deporte? deporte,
    bool azul = false,
    Color? camiseta,
    Color? pantalon}) {
  final Color color = deporte == null || camiseta != null ? esquina : (azul ? _esquinaAzul : _esquinaRoja);
  final _Aspecto a = aspecto != null
      ? _Aspecto.elegido(aspecto, color, Senales.registro[nombre], pantalonElegido[nombre])
      : _Aspecto.de(nombre, color);
  if (camiseta != null) {
    // Quien no pelea: camiseta, pantalón largo y zapatillas.
    a.manos = null;
    a.ropaTronco = a.ropaBrazos = camiseta;
    a.ropaPiernas = pantalon ?? const Color(0xFF23222A);
    a.calzado = const Color(0xFF17151A);
  } else if (deporte != null) {
    _vestir(a, deporte, color, azul: azul);
  }
  final _Huesos h = _Huesos.de(switch (pose) {
    1 => _victoriaDeCine,
    2 => _esperaP,
    3 => _pasoDeCine(fase),
    // Quien lleva tu bandera, andando y plantado.
    4 => _pasoDeCine(fase).con(tronco: 1, cabeza: -5, hD: 90, cD: 108, hT: 270, cT: 252),
    5 => _esperaP.con(tronco: 1, cabeza: -5, hD: 90, cD: 108, hT: 270, cT: 252),
    _ => _guardia(0, 1, 0.3),
  });
  final _Escena e = _Escena(_Fotograma(
    seg: 0, lento: 0, cortinilla: -1, dueleActor: 0, dueleReceptor: 0, zoom: 1,
    foco: Offset.zero, temblor: Offset.zero, actor: h, receptor: h, arbitro: null,
    capas: _Capas.normal, atrasDelante: 0, guantesEncima: const [], soloHombro: false,
    arcos: const [], apuro: 0, dondeAprieta: null, aspectoActor: a, aspectoReceptor: a,
    efectos: const [], fogonazo: 0, rayos: 0, segRotulo: 0, confeti: 0,
    colorConfeti: Colors.transparent, bullicio: 0,
  ));
  final double u = alto;
  final int ancho = (u * 1.1).ceil(), largo = (u * 1.5).ceil();
  final Offset pies = Offset(u * 0.55, u * 1.44);
  _Escena._pixelesDeCabeza = u;
  final ui.PictureRecorder grabadora = ui.PictureRecorder();
  final Canvas c = Canvas(grabadora, Rect.fromLTWH(0, 0, ancho.toDouble(), largo.toDouble()));
  c.translate(pies.dx, pies.dy);
  c.scale(u);
  e._luchador(c, h, a, 0);
  final ui.Picture dibujo = grabadora.endRecording();
  final ui.Image imagen = dibujo.toImageSync(ancho, largo);
  dibujo.dispose();
  Offset enImagen(Offset o) => pies + o * u;
  return (
    imagen: imagen,
    pies: pies,
    manoD: enImagen(h.punoD),
    manoT: enImagen(h.punoT),
    pecho: enImagen(Offset.lerp(h.cuello, h.cadera, 0.28)!),
    u: u,
  );
}
