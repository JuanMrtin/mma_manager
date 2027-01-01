// Más manera de moverse en la jaula online: golpes y defensas que cambian de
// una vez a otra y las posiciones del suelo, cada una con su dibujo. Solo es
// cómo se ve: quién pega, dónde y si entra lo sigue diciendo el guion.
part of 'escena.dart';

// ── Defensas ──
const _Postura _bloqueoP = _Postura(tronco: 16, cabeza: 14, hD: 55, cD: 178, hT: 46, cT: 180, mD: 24, rD: 0, mT: -24, rT: -12);
const _Postura _atrasP = _Postura(tronco: -18, cabeza: -6, hD: 46, cD: 150, hT: 26, cT: 162, mD: 36, rD: 18, mT: -22, rT: -26);
/// Empujar con los dos brazos, sin doblarse.
const _Postura _empujaP = _Postura(tronco: 10, cabeza: 4, hD: 84, cD: 96, hT: 78, cT: 102, mD: 34, rD: -4, mT: -30, rT: -8);
const _Postura _agacheP =
    _Postura(y: 0.38, tronco: 46, cabeza: 4, hD: 52, cD: 168, hT: 36, cT: 168, mD: 56, rD: -16, mT: -10, rT: -46);
const _Postura _frenaPataP = _Postura(tronco: 8, cabeza: -4, hD: 44, cD: 168, hT: 30, cT: 170, mD: 82, rD: -8, mT: -8, rT: -8);

// ── Golpes ──
const _Postura _frontalP =
    _Postura(y: 0.47, tronco: -22, cabeza: 10, hD: 55, cD: 150, hT: -15, cT: 80, mD: -6, rD: -2, mT: 92, rT: 82);
const _Postura _voleaP = _Postura(tronco: 36, cabeza: 8, hD: 30, cD: 168, hT: 132, cT: 72, mD: 36, rD: -2, mT: -36, rT: -8);
const _Postura _supermanP =
    _Postura(y: 0.56, tronco: 30, cabeza: -10, hD: -22, cD: 40, hT: 96, cT: 92, mD: 44, rD: -22, mT: -58, rT: -86);
const _Postura _voladoraP =
    _Postura(y: 0.64, tronco: -10, cabeza: 14, hD: 72, cD: 130, hT: 62, cT: 140, mD: 6, rD: -42, mT: 112, rT: -8);
const _Postura _revesP = _Postura(tronco: 4, cabeza: -10, hD: 42, cD: 158, hT: 94, cT: 90, mD: 24, rD: 0, mT: -28, rT: -10);

const _Postura _jabLargoP = _Postura(tronco: 28, cabeza: -6, hD: 94, cD: 94, hT: 30, cT: 168, mD: 46, rD: -4, mT: -36, rT: -16);
const _Postura _directoBajoP =
    _Postura(y: 0.40, tronco: 40, cabeza: -18, hD: 40, cD: 165, hT: 90, cT: 92, mD: 52, rD: -14, mT: -38, rT: -34);
const _Postura _voladoP = _Postura(tronco: 22, cabeza: -18, hD: 34, cD: 165, hT: 108, cT: 138, mD: 34, rD: -4, mT: -30, rT: -12);
const _Postura _ganchoDelanteP = _Postura(tronco: 8, cabeza: -8, hD: 78, cD: 158, hT: 36, cT: 166, mD: 30, rD: -2, mT: -24, rT: -10);
const _Postura _upperDelanteP =
    _Postura(y: 0.45, tronco: 12, cabeza: -8, hD: 74, cD: 168, hT: 34, cT: 166, mD: 30, rD: -10, mT: -20, rT: -24);
const _Postura _codoCaeP = _Postura(tronco: 30, cabeza: -6, hD: 38, cD: 164, hT: 128, cT: 236, mD: 28, rD: 0, mT: -28, rT: -10);
const _Postura _rodillaAltaP =
    _Postura(y: 0.49, tronco: -14, cabeza: 16, hD: 30, cD: 130, hT: 44, cT: 112, mD: 4, rD: -2, mT: 134, rT: 12);
const _Postura _bajaDelanteP =
    _Postura(y: 0.47, tronco: -8, cabeza: 0, hD: 60, cD: 150, hT: 20, cT: 165, mD: 52, rD: 72, mT: -14, rT: -10);
const _Postura _bajaHondaP =
    _Postura(y: 0.42, tronco: -24, cabeza: 8, hD: 80, cD: 130, hT: -60, cT: 10, mD: 34, rD: -6, mT: 58, rT: 70);
const _Postura _frontalDelanteP =
    _Postura(y: 0.47, tronco: -16, cabeza: 8, hD: 40, cD: 160, hT: 20, cT: 165, mD: 88, rD: 74, mT: -8, rT: -4);
const _Postura _altaDelanteP =
    _Postura(y: 0.49, tronco: -30, cabeza: 14, hD: 20, cD: 110, hT: 60, cT: 150, mD: 130, rD: 122, mT: -6, rT: -2);
const _Postura _hachaP =
    _Postura(y: 0.50, tronco: -30, cabeza: 18, hD: 50, cD: 130, hT: -30, cT: -10, mD: -6, rD: 0, mT: 158, rT: 154);

const _Postura _ladoP =
    _Postura(y: 0.48, tronco: -40, cabeza: 26, hD: 60, cD: 130, hT: 30, cT: 150, mD: -8, rD: -4, mT: 98, rT: 98);
const _Postura _tornadoP =
    _Postura(y: 0.66, tronco: -24, cabeza: 12, hD: 110, cD: 130, hT: -40, cT: -10, mD: 30, rD: -60, mT: 108, rT: 104);
const _Postura _talonP =
    _Postura(y: 0.50, tronco: -46, cabeza: 24, hD: 30, cD: 90, hT: -60, cT: -30, mD: -10, rD: -4, mT: 126, rT: 70);
const _Postura _oblicuaP = _Postura(y: 0.47, tronco: -14, cabeza: 4, hD: 50, cD: 160, hT: 30, cT: 165, mD: 48, rD: 46, mT: -12, rT: -10);
const _Postura _pantorrillaP =
    _Postura(y: 0.40, tronco: -20, cabeza: 6, hD: 74, cD: 130, hT: -50, cT: 20, mD: 46, rD: -20, mT: 44, rT: 78);
const _Postura _rodillaSaltoP =
    _Postura(y: 0.70, tronco: -20, cabeza: 18, hD: 130, cD: 160, hT: -30, cT: 40, mD: 118, rD: -20, mT: -12, rT: -60);
const _Postura _gacelaP = _Postura(y: 0.55, tronco: 20, cabeza: -10, hD: 40, cD: 165, hT: 70, cT: 140, mD: 50, rD: -30, mT: -50, rT: -80);
const _Postura _upperSaltoP =
    _Postura(y: 0.60, tronco: -6, cabeza: -14, hD: 36, cD: 165, hT: 168, cT: 140, mD: 24, rD: -30, mT: -20, rT: -50);
const _Postura _martilloP = _Postura(tronco: 14, cabeza: -10, hD: 40, cD: 165, hT: 126, cT: 100, mD: 28, rD: 0, mT: -28, rT: -10);
const _Postura _jabPasoP =
    _Postura(y: 0.44, tronco: 30, cabeza: -12, hD: 96, cD: 96, hT: 28, cT: 168, mD: 64, rD: 4, mT: -50, rT: -34);
const _Postura _directoPasoP =
    _Postura(y: 0.43, tronco: 36, cabeza: -16, hD: 40, cD: 160, hT: 94, cT: 96, mD: 66, rD: -2, mT: -54, rT: -44);
// El gancho saliéndose: pivota hacia atrás mientras pega.
const _Postura _checkP = _Postura(tronco: -10, cabeza: -6, hD: 84, cD: 172, hT: 40, cT: 162, mD: 12, rD: 0, mT: -48, rT: -22);
// El de pala, a medio camino entre gancho y uppercut, al costado.
const _Postura _palaP =
    _Postura(y: 0.42, tronco: 24, cabeza: -10, hD: 40, cD: 164, hT: 62, cT: 118, mD: 36, rD: -6, mT: -28, rT: -32);
const _Postura _upperLargoP =
    _Postura(y: 0.46, tronco: -2, cabeza: -12, hD: 118, cD: 112, hT: 32, cT: 166, mD: 36, rD: 0, mT: -30, rT: -18);
const _Postura _codoEmpujaP = _Postura(tronco: 30, cabeza: 4, hD: 44, cD: 168, hT: 92, cT: 262, mD: 40, rD: -2, mT: -38, rT: -24);
const _Postura _rodillaCurvaP =
    _Postura(y: 0.47, tronco: -22, cabeza: 8, hD: 56, cD: 140, hT: -20, cT: 40, mD: 2, rD: -4, mT: 88, rT: -56);
// El barrido girando, agachado.
const _Postura _barridoP =
    _Postura(y: 0.30, tronco: 42, cabeza: -10, hD: 30, cD: 60, hT: 10, cT: 30, mD: 66, rD: -60, mT: 58, rT: 62);
// La patada cambiando el pie: sale la de delante.
const _Postura _cambioPieP =
    _Postura(y: 0.47, tronco: -28, cabeza: 12, hD: -30, cD: 10, hT: 66, cT: 145, mD: 98, rD: 94, mT: -8, rT: -4);
const _Postura _empujeSaltoP =
    _Postura(y: 0.60, tronco: -20, cabeza: 10, hD: 70, cD: 130, hT: -10, cT: 40, mD: 10, rD: -56, mT: 100, rT: 92);
// Amaga al cuerpo y sube: la rodilla alta y el pie que cae desde arriba.
const _Postura _preguntaP =
    _Postura(y: 0.50, tronco: -40, cabeza: 22, hD: 56, cD: 130, hT: -30, cT: 10, mD: -6, rD: 0, mT: 142, rT: 98);
const _Postura _altaSaltoP =
    _Postura(y: 0.66, tronco: -26, cabeza: 14, hD: 90, cD: 140, hT: -40, cT: -10, mD: 24, rD: -68, mT: 134, rT: 126);
const _Postura _codoSubeP = _Postura(tronco: 2, cabeza: -10, hD: 40, cD: 164, hT: 140, cT: 270, mD: 30, rD: -6, mT: -24, rT: -18);

// ── Cómo encaja ──
const _Postura _caraGiradaP = _Postura(tronco: -8, cabeza: -30, hD: 18, cD: 60, hT: 60, cT: 90, mD: 20, rD: 0, mT: -34, rT: -20);
const _Postura _cojeaP = _Postura(y: 0.42, tronco: 22, cabeza: 14, hD: 34, cD: 110, hT: 12, cT: 100, mD: 54, rD: -30, mT: -20, rT: -30);
const _Postura _apartaP = _Postura(tronco: 2, cabeza: -4, hD: 88, cD: 120, hT: 34, cT: 166, mD: 26, rD: 2, mT: -26, rT: -14);
const _Postura _ladeoP =
    _Postura(y: 0.43, tronco: -30, cabeza: 26, hD: 42, cD: 165, hT: 28, cT: 170, mD: 40, rD: 6, mT: -28, rT: -40);

// ── Las propias de cada disciplina ──
// La estocada larga del kárate: cadera baja, pierna de atrás estirada.
const _Postura _estocadaP =
    _Postura(y: 0.37, tronco: 12, cabeza: -6, hD: 90, cD: 90, hT: -20, cT: 120, mD: 74, rD: 2, mT: -56, rT: -52);
// Osoto-gari: la pierna sube por delante y siega hacia atrás.
const _Postura _siegaArribaP =
    _Postura(y: 0.48, tronco: 24, cabeza: 4, hD: 80, cD: 100, hT: 60, cT: 110, mD: 74, rD: 60, mT: -12, rT: -6);
const _Postura _siegaAtrasP =
    _Postura(y: 0.46, tronco: 62, cabeza: 20, hD: 76, cD: 90, hT: 56, cT: 100, mD: -62, rD: -76, mT: 10, rT: -14);
// Uchi-mata: el tronco abajo y la pierna hacia atrás y arriba.
const _Postura _uchimataP =
    _Postura(y: 0.46, tronco: 66, cabeza: 24, hD: 96, cD: 70, hT: 66, cT: 90, mD: -104, rD: -112, mT: 18, rT: -12);
// El puente del suplex.
const _Postura _puenteP =
    _Postura(y: 0.34, tronco: -96, cabeza: -34, hD: 190, cD: 210, hT: 170, cT: 196, mD: 58, rD: -26, mT: 40, rT: -34);
// El agarre de judo en el suelo: sentado a su costado, con el brazo al cuello.
const _Postura _kesaP =
    _Postura(y: 0.10, tronco: 40, cabeza: 26, hD: 74, cD: 30, hT: 56, cT: 90, mD: 92, rD: 14, mT: -58, rT: -84);
// Los saludos.
const _Postura _reverenciaP = _Postura(tronco: 52, cabeza: 26, hD: 12, cD: 8, hT: 4, cT: 6, mD: 4, rD: 0, mT: -4, rT: 0);
const _Postura _chocaP = _Postura(tronco: 8, cabeza: -6, hD: 84, cD: 92, hT: 30, cT: 160, mD: 24, rD: 2, mT: -22, rT: -8);
const _Postura _palmadaP = _Postura(y: 0.44, tronco: 24, cabeza: -8, hD: 70, cD: 80, hT: 20, cT: 90, mD: 36, rD: -8, mT: -28, rT: -30);
const _Postura _manoP = _Postura(tronco: 14, cabeza: -2, hD: 62, cD: 88, hT: 4, cT: 20, mD: 20, rD: 0, mT: -18, rT: -8);

// ── Gestos ──
const _Postura _sueltaP = _Postura(tronco: 4, cabeza: -6, hD: 14, cD: 34, hT: 6, cT: 30, mD: 20, rD: 4, mT: -18, rT: -12);
const _Postura _retaP = _Postura(tronco: -8, cabeza: -10, hD: 70, cD: 100, hT: -20, cT: 30, mD: 24, rD: 4, mT: -24, rT: -8);

/// Un golpe dibujado: la postura, con qué pega y si antes da la espalda.
typedef _Manera = ({_Postura pose, _Parte parte, bool giro});

_Manera _m(_Postura pose, _Parte parte, [bool giro = false]) => (pose: pose, parte: parte, giro: giro);

/// Todas las maneras de dar cada golpe de pie; se van turnando. En el clinch
/// solo las que se pueden dar pegado.
List<_Manera> _manerasDe(Accion a, Zona zona, {required bool dePie}) => switch (a) {
      Accion.jab => [
          _m(zona == Zona.cuerpo ? _directoBajoP : _jabP, zona == Zona.cuerpo ? _Parte.manoT : _Parte.manoD),
          _m(_jabLargoP, _Parte.manoD),
          _m(_jabP, _Parte.manoD),
          if (dePie && zona == Zona.cabeza) _m(_supermanP, _Parte.manoT),
          if (dePie) _m(_jabP.con(tronco: 4, y: 0.44, mD: 40, rD: -8), _Parte.manoD),
          if (dePie) _m(_jabPasoP, _Parte.manoD),
        ],
      Accion.directo => [
          _m(_directoP, _Parte.manoT),
          if (dePie) _m(_voleaP, _Parte.manoT),
          _m(_directoBajoP, _Parte.manoT),
          _m(_jabLargoP, _Parte.manoD),
          if (dePie) _m(_martilloP, _Parte.manoT, true),
          _m(_directoP.con(tronco: 14, mD: 20, mT: -44, rT: -20), _Parte.manoT),
          if (dePie) _m(_directoPasoP, _Parte.manoT),
          if (dePie && zona == Zona.cabeza) _m(_supermanP.con(hT: 104, cT: 96), _Parte.manoT),
        ],
      Accion.gancho => [
          _m(_ganchoP, _Parte.manoT),
          _m(_ganchoDelanteP, _Parte.manoD),
          if (dePie) _m(_voladoP, _Parte.manoT),
          if (dePie && zona == Zona.cabeza) _m(_revesP, _Parte.manoT, true),
          if (zona == Zona.cuerpo) _m(_higadoP, _Parte.manoT),
          if (dePie) _m(_gacelaP, _Parte.manoD),
          if (dePie) _m(_martilloP.con(hT: 140, cT: 130), _Parte.manoT, true),
          if (dePie && zona == Zona.cabeza) _m(_checkP, _Parte.manoD),
          if (zona == Zona.cuerpo) _m(_palaP, _Parte.manoT),
          // El gancho saltando, sin haber tirado antes el jab.
          if (dePie && zona == Zona.cabeza) _m(_ganchoDelanteP.con(y: 0.57, mD: 52, rD: -34), _Parte.manoD),
        ],
      Accion.uppercut => [
          _m(_uppercutP, _Parte.manoT),
          _m(_upperDelanteP, _Parte.manoD),
          if (dePie) _m(_upperSaltoP, _Parte.manoT),
          _m(_uppercutP.con(tronco: 34, y: 0.40), _Parte.manoT),
          if (dePie) _m(_upperLargoP, _Parte.manoD),
        ],
      Accion.codo => [
          _m(_codoP, _Parte.codoT),
          _m(_codoCaeP, _Parte.codoT),
          _m(_codoP, _Parte.codoT, true),
          _m(_codoSubeP, _Parte.codoT),
          _m(_codoEmpujaP, _Parte.codoT),
        ],
      Accion.rodilla => [
          _m(_rodillazoP, _Parte.rodillaT),
          if (dePie) _m(_voladoraP, _Parte.rodillaT),
          _m(zona == Zona.cabeza ? _rodillaAltaP : _rodillazoP.con(tronco: -14, mT: 84, rT: -40), _Parte.rodillaT),
          if (dePie) _m(_rodillaSaltoP, _Parte.rodillaT),
          if (dePie) _m(_rodillaCurvaP, _Parte.rodillaT),
          if (dePie) _m(_rodillazoP.con(y: 0.53, tronco: -6, mT: 114, rT: -10), _Parte.rodillaT),
        ],
      Accion.patadaBaja => [
          _m(_patadaBajaP, _Parte.pieT),
          _m(_bajaDelanteP, _Parte.pieD),
          _m(_bajaHondaP, _Parte.pieT),
          _m(_oblicuaP, _Parte.pieD),
          _m(_pantorrillaP, _Parte.pieT),
          if (dePie) _m(_barridoP, _Parte.pieT, true),
        ],
      Accion.patadaCuerpo => [
          _m(_patadaP, _Parte.pieT),
          _m(_frontalP, _Parte.pieT),
          _m(_frontalDelanteP, _Parte.pieD),
          _m(_patadaP, _Parte.pieT, true),
          _m(_ladoP, _Parte.pieT),
          _m(_ladoP, _Parte.pieT, true),
          _m(_cambioPieP, _Parte.pieD),
          if (dePie) _m(_empujeSaltoP, _Parte.pieT),
        ],
      Accion.patadaAlta => [
          _m(_patadaAltaP, _Parte.pieT),
          _m(_altaDelanteP, _Parte.pieD),
          _m(_hachaP, _Parte.pieT),
          _m(_patadaAltaP, _Parte.pieT, true),
          _m(_tornadoP, _Parte.pieT, true),
          _m(_talonP, _Parte.pieT, true),
          _m(_preguntaP, _Parte.pieT),
          if (dePie) _m(_altaSaltoP, _Parte.pieT),
          // La frontal a la cara.
          if (dePie) _m(_frontalP.con(mT: 132, rT: 124, tronco: -32), _Parte.pieT),
        ],
      _ => [_m(_golpeAbajoP, _Parte.manoT)],
    };

/// Cómo encaja un golpe que entra.
_Postura _encaja(Zona zona, double x, double fuerza, int v) => switch (zona) {
      Zona.piernas => v.isEven ? _pataTocadaP.en(x, -1) : _cojeaP.en(x, -1),
      Zona.cuerpo => _Postura.lerp(_guardia(x, -1), (v.isEven ? _dobladoP : _dolorP).en(x, -1), 0.5),
      Zona.cabeza => switch (v % 3) {
          0 => _tocado(x, -1, fuerza),
          1 => _Postura.lerp(_guardia(x, -1), _caraGiradaP.en(x, -1), fuerza),
          _ => _Postura.lerp(_guardia(x + 0.03, -1), _tambaleoP.en(x + 0.03, -1), fuerza),
        },
    };

/// Cómo se libra de uno que no entra.
_Postura _defiende(Zona zona, double x, int v, {required bool dePie}) => switch (v % 13) {
      // Se hunde por debajo de lo que va a la cabeza.
      9 => zona == Zona.cabeza && dePie ? _agacheP.con(tronco: 66, y: 0.34, cabeza: 10).en(x, -1) : _bloqueoP.en(x + 0.02, -1),
      // Se echa atrás del todo y le pasa rozando.
      10 => zona == Zona.cabeza && dePie ? _atrasP.con(tronco: -56, cabeza: -4, y: 0.43, mD: 46, rD: 4).en(x + 0.04, -1) : _atrasP.en(x + 0.09, -1),
      // Gira el hombro y lo deja resbalar.
      11 => zona == Zona.piernas ? _frenaPataP.en(x, -1) : _ladeoP.con(tronco: -14, hD: 20, cD: 60).en(x + 0.02, -1),
      // Lo desvía con la mano.
      12 => _apartaP.con(hD: 98, cD: 128, tronco: -6).en(x + 0.01, -1),
      // Muralla con los dos antebrazos, se echa muy atrás o pivota fuera.
      6 => _bloqueoP.con(tronco: 30, y: 0.43, cabeza: 24).en(x, -1),
      7 => dePie && zona == Zona.cabeza
          ? _atrasP.con(tronco: -44, cabeza: -10, mD: 48, rD: 6).en(x + 0.03, -1)
          : _frenaPataP.en(x, -1),
      8 => _cargaP.con(tronco: 8, hD: 70, cD: 150).en(x + 0.10, -1),
      0 => zona == Zona.piernas ? _frenaPataP.en(x, -1) : _bloqueoP.en(x, -1),
      1 => _atrasP.en(x + 0.07, -1),
      // Agacharse solo vale contra lo que va arriba.
      2 => zona == Zona.cabeza && dePie ? _agacheP.en(x - 0.02, -1) : _bloqueoP.en(x + 0.01, -1),
      3 => _guardia(x + 0.06, -1, 1),
      4 => _apartaP.en(x, -1),
      _ => zona == Zona.cabeza && dePie ? _ladeoP.en(x + 0.02, -1) : _atrasP.en(x + 0.08, -1),
    };

/// Los que se miden sin pegar: cada vez una cosa.
_Par _bregaDePie(int vez) => switch (vez % 28) {
      // Dan vueltas: hacia un lado y hacia el otro.
      18 => (_guardia(-0.23, 1, 1), _guardia(0.42, -1)),
      19 => (_guardia(-0.43), _guardia(0.23, -1, 1)),
      // Se tocan los guantes buscando el hueco.
      20 => (_jabP.con(hD: 82, cD: 112, tronco: 8).en(-0.26), _jabP.con(hD: 82, cD: 112, tronco: 8).en(0.26, -1)),
      // Amaga la patada y el otro levanta la pierna.
      21 => (_oblicuaP.con(mD: 30, rD: 20).en(-0.30), _frenaPataP.con(mD: 58).en(0.33, -1)),
      // Los dos cambian de nivel a la vez.
      22 => (_agacheP.en(-0.32), _agacheP.con(tronco: 30).en(0.33, -1)),
      // Uno suelta los brazos para descansarlos.
      23 => (_sueltaP.con(hD: 40, cD: 60, tronco: -6).en(-0.38), _guardia(0.30, -1, 1)),
      // Avanza tapado y el otro sale de lado.
      24 => (_guardia(-0.27).con(tronco: 22, cabeza: 16), _ladeoP.en(0.34, -1)),
      // Cara a cara: ninguno da un paso atrás.
      25 => (_retaP.en(-0.31), _retaP.en(0.31, -1)),
      // Lo aparta de un empujón.
      26 => (_empujaP.con(hD: 70, cD: 110).en(-0.24), _atrasP.en(0.43, -1)),
      // Vuelven los dos a su distancia, rebotando.
      27 => (_guardia(-0.41, 1, 1), _guardia(0.41, -1, 1)),
      // Cambia de guardia, rebota hondo, baja las manos, avanza cerrado...
      11 => (_guardia(-0.31, 1, 1).con(hD: 24, cD: 165, hT: 44, cT: 158, mD: -20, rD: -10, mT: 24, rT: 4), _guardia(0.34, -1)),
      12 => (_guardia(-0.34).con(y: 0.42, mD: 48, rD: -14, mT: -14, rT: -40), _guardia(0.33, -1, 1)),
      13 => (_sueltaP.con(tronco: 14, cabeza: -16).en(-0.29), _atrasP.en(0.37, -1)),
      14 => (_bloqueoP.en(-0.24), _atrasP.en(0.40, -1)),
      15 => (_cargaP.en(-0.33), _jabLargoP.con(hD: 80, cD: 120, tronco: 18).en(0.31, -1)),
      16 => (_frenaPataP.con(mD: 66, rD: 20).en(-0.31), _agacheP.en(0.32, -1)),
      17 => (_retaP.con(hD: 120, cD: 150).en(-0.36), _bloqueoP.en(0.34, -1)),
      0 => (_guardia(-0.36, 1, 1), _guardia(0.33, -1)),
      // Amago de jab y el otro se cubre.
      1 => (_jabP.con(hD: 72, cD: 130, tronco: 16).en(-0.27), _bloqueoP.en(0.35, -1)),
      2 => (_guardia(-0.25), _guardia(0.37, -1, 1)),
      // Amago de ir a las piernas.
      3 => (_agacheP.en(-0.26), _atrasP.en(0.36, -1)),
      4 => (_guardia(-0.33), _jabP.con(hD: 70, cD: 135).en(0.29, -1)),
      // Tantea con la pierna y el otro la frena.
      5 => (_patadaBajaP.con(mT: 26, rT: 40, tronco: 0).en(-0.29), _frenaPataP.en(0.33, -1)),
      // Uno suelta los brazos, el otro no baja la guardia.
      6 => (_sueltaP.en(-0.38), _guardia(0.34, -1)),
      7 => (_guardia(-0.30), _ladeoP.en(0.34, -1)),
      // Le invita a entrar.
      8 => (_guardia(-0.34, 1, 1), _retaP.en(0.34, -1)),
      9 => (_ladeoP.en(-0.28), _apartaP.en(0.30, -1)),
      _ => (_apartaP.en(-0.26), _apartaP.en(0.28, -1)),
    };

_Par _bregaEnElClinch(int vez) => switch (vez % 10) {
      // Frente contra frente, uno tira de la nuca y el otro, pisotón.
      7 => (_clinchP.con(tronco: 30, cabeza: 30).en(-0.17), _clinchP.con(tronco: 30, cabeza: 30).en(0.17, -1)),
      8 => (_clinchP.con(tronco: 2, hD: 74, cD: 130, hT: 70, cT: 134).en(-0.15), _clinchP.con(tronco: 48, y: 0.40).en(0.20, -1)),
      9 => (_clinchP.con(mT: 16, rT: -60, y: 0.47).en(-0.16), _clinchP.en(0.17, -1)),
      0 => (_clinchP.en(-0.11), _clinchP.con(tronco: 4).en(0.23, -1)),
      1 => (_clinchP.con(tronco: 36, y: 0.42).en(-0.18), _clinchP.con(tronco: 30, y: 0.43).en(0.16, -1)),
      2 => (_rodillazoP.con(mT: 62, rT: -30).en(-0.18), _clinchP.en(0.18, -1)),
      3 => (_clinchP.en(-0.21), _clinchP.con(tronco: 26).en(0.11, -1)),
      // Uno baja a por las piernas y el otro le aplasta.
      4 => (_shootP.con(y: 0.30, tronco: 52).en(-0.12), _estampaP.con(tronco: 40).en(0.18, -1)),
      // Se sueltan un brazo y buscan el otro lado.
      5 => (_clinchP.con(hD: 70, cD: 100).en(-0.16), _clinchP.con(hT: 72, cT: 96).en(0.18, -1)),
      _ => (_clinchP.con(tronco: 4, y: 0.47).en(-0.14), _clinchP.con(tronco: 34, y: 0.40).en(0.20, -1)),
    };

// ── El suelo ──
// En la guardia: el de arriba de rodillas entre las piernas del otro.
const _Postura _enGuardiaP =
    _Postura(y: 0.24, tronco: 26, cabeza: 14, hD: 52, cD: 66, hT: 64, cT: 78, mD: 42, rD: -88, mT: 22, rT: -88);
const _Postura _guardiaAbajoP =
    _Postura(y: 0.085, tronco: -88, cabeza: 38, hD: 132, cD: 152, hT: 118, cT: 140, mD: 164, rD: 84, mT: 148, rT: 100);
// El control lateral: el de arriba cruzado, con el pecho encima.
const _Postura _lateralP =
    _Postura(y: 0.2, tronco: 80, cabeza: 28, hD: 18, cD: 62, hT: 36, cT: 76, mD: -34, rD: -88, mT: -50, rT: -88);
const _Postura _lateralAbajoP =
    _Postura(y: 0.075, tronco: -91, cabeza: 14, hD: 112, cD: 162, hT: 96, cT: 148, mD: 112, rD: 58, mT: 94, rT: 84);

// Por la espalda: el de abajo boca abajo y el otro a caballo, con el pecho en
// su espalda.
const _Postura _porLaEspaldaP =
    _Postura(y: 0.20, tronco: 68, cabeza: 22, hD: 46, cD: 80, hT: 56, cT: 92, mD: 34, rD: -84, mT: 26, rT: -86);

// Otras maneras de estar en la misma posición.
const _Postura _mariposaP =
    _Postura(y: 0.10, tronco: -52, cabeza: 34, hD: 96, cD: 118, hT: 82, cT: 104, mD: 128, rD: -6, mT: 108, rT: -18);
const _Postura _porEncimaP =
    _Postura(y: 0.40, tronco: 38, cabeza: 26, hD: 40, cD: 96, hT: 56, cT: 112, mD: 36, rD: -14, mT: -26, rT: -44);
/// Incorporado y agachado, a media vuelta entre un lado y otro.
const _Postura _girandoP =
    _Postura(y: 0.40, tronco: 24, cabeza: 6, hD: 44, cD: 96, hT: 32, cT: 100, mD: 40, rD: -20, mT: -26, rT: -40);
const _Postura _rodillaPechoP =
    _Postura(y: 0.29, tronco: 30, cabeza: 24, hD: 58, cD: 70, hT: 66, cT: 90, mD: 66, rD: -80, mT: -38, rT: -38);
const _Postura _norteSurP =
    _Postura(y: 0.19, tronco: 84, cabeza: 30, hD: 30, cD: 70, hT: 46, cT: 84, mD: -46, rD: -88, mT: -62, rT: -88);
const _Postura _pechoAPechoP =
    _Postura(y: 0.18, tronco: 72, cabeza: 26, hD: 40, cD: 100, hT: 52, cT: 112, mD: 4, rD: -88, mT: -8, rT: -88);

/// Cómo están los dos en una posición del suelo, con quien manda a la
/// izquierda. [ver] cambia la manera de estar sin cambiar de posición.
_Par _enElSuelo(FightState p, [int ver = 0]) => switch (p) {
      FightState.groundGuard => switch (ver % 3) {
          0 => (_enGuardiaP.en(0.05), _guardiaAbajoP.en(0.32, -1)),
          // Con los pies por dentro (mariposa).
          1 => (_enGuardiaP.con(tronco: 40, mD: 58, mT: 30).en(-0.02), _mariposaP.en(0.33, -1)),
          // El de arriba de pie, pegando desde las alturas.
          _ => (_porEncimaP.en(-0.06), _guardiaAbajoP.con(mD: 150, rD: 120, mT: 134, rT: 112).en(0.32, -1)),
        },
      FightState.groundSideControl => switch (ver % 3) {
          0 => (_lateralP.en(0.13), _lateralAbajoP.en(0.28, -1)),
          // La rodilla en el pecho.
          1 => (_rodillaPechoP.en(0.20), _lateralAbajoP.con(hD: 96, cD: 130, mD: 126, rD: 30).en(0.28, -1)),
          // Norte-sur: por la cabeza.
          _ => (_norteSurP.en(0.58, -1), _lateralAbajoP.en(0.26, -1)),
        },
      FightState.groundBack => switch (ver % 2) {
          0 => (_porLaEspaldaP.en(-0.02), _bocaAbajoP.en(0.02)),
          // A cuatro patas, con el otro encima.
          _ => (_porLaEspaldaP.con(y: 0.36, tronco: 30).en(-0.06), _tortugaP.con(y: 0.22).en(0.06)),
        },
      _ => switch (ver % 2) {
          0 => (_montadoP.en(0.36), _abajoP.en(0.30, -1)),
          // Montada baja, pecho contra pecho.
          _ => (_pechoAPechoP.en(0.26), _abajoP.con(hD: 96, cD: 150, hT: 84, cT: 140, mD: 108, rD: 40).en(0.30, -1)),
        },
    };

/// Un golpe en el suelo desde arriba: cómo se carga, cómo cae y con qué.
({_Par carga, _Par cae, _Parte parte}) _golpeDesdeArriba(FightState p, int v, bool entra, [int ver = 0]) {
  final _Par normal = _enElSuelo(p, ver);
  final bool rendido = v >= 10;
  final _Par base = rendido ? (normal.$1, normal.$2.con(hD: -96, cD: -104, hT: -74, cT: -58)) : normal;
  _Postura abajo(_Postura q) => entra ? q.con(cabeza: q.cabeza - 22) : q.con(hD: 165, cD: 176, hT: 158, cT: 172);
  if (p == FightState.groundSideControl && v % 3 == 0) {
    // Rodillazo al costado.
    return (
      carga: (base.$1.con(mT: -84, rT: -96, y: 0.24), base.$2),
      cae: (base.$1.con(mT: 46, rT: -80), abajo(base.$2)),
      parte: _Parte.rodillaT,
    );
  }
  final _Postura a = base.$1;
  return switch (v % 5) {
    // Con los dos puños a la vez.
    3 => (
        carga: (a.con(hD: 170, cD: 206, hT: 176, cT: 212, tronco: a.tronco - 20), base.$2),
        cae: (a.con(hD: 62, cD: 58, hT: 70, cT: 66, tronco: a.tronco + 18), abajo(base.$2)),
        parte: _Parte.manoT,
      ),
    // Gancho corto con la mano de delante.
    4 => (
        carga: (a.con(hD: 20, cD: 150, tronco: a.tronco - 6), base.$2),
        cae: (a.con(hD: 56, cD: 70, tronco: a.tronco + 18, cabeza: 34), abajo(base.$2)),
        parte: _Parte.manoD,
      ),
    // Martillazo.
    0 => (
        carga: (a.con(hT: 176, cT: 214, tronco: a.tronco - 16), base.$2),
        cae: (a.con(hT: 66, cT: 62, tronco: a.tronco + 14), abajo(base.$2)),
        parte: _Parte.manoT,
      ),
    // Codo (desde la espalda no llega: ahí va el puño).
    1 when p != FightState.groundBack => (
        carga: (a.con(hT: 150, cT: 272, tronco: a.tronco - 8), base.$2),
        cae: (a.con(hT: 62, cT: 208, tronco: a.tronco + 24, cabeza: 30), abajo(base.$2)),
        parte: _Parte.codoT,
      ),
    // Directo desde arriba.
    _ => (
        carga: (a.con(hT: 20, cT: 160, tronco: a.tronco - 6), base.$2),
        cae: (a.con(hT: 40, cT: 24, tronco: a.tronco + 20), abajo(base.$2)),
        parte: _Parte.manoT,
      ),
  };
}

/// Lo que se hace en el suelo cuando no hay golpes: cambia con la posición.
_Par _bregaEnElSuelo(FightState p, int vez, [int ver = 0]) {
  final _Par base = _enElSuelo(p, ver);
  // Las otras maneras de estar se mueven sobre su propia postura.
  final int cuantas = p == FightState.groundGuard || p == FightState.groundSideControl ? 3 : 2;
  if (ver % cuantas != 0) {
    final _Postura a = base.$1, r = base.$2;
    return switch (vez % 4) {
      0 => (a.con(tronco: a.tronco + 16, cabeza: 34), r.con(hD: 112, cD: 110, cabeza: 30)),
      1 => (a.con(tronco: a.tronco - 18, hD: 110, cD: 150), r.con(hD: 160, cD: 140, hT: 148, cT: 130)),
      // A cuatro patas o boca abajo, las piernas no se despegan de la lona.
      2 when p == FightState.groundBack => (a.con(hT: a.hT + 40, cT: a.cT + 30), r.con(cabeza: r.cabeza - 16, hD: r.hD + 20)),
      2 => (a.con(hT: a.hT + 40, cT: a.cT + 30), r.con(mD: r.mD + 18, rD: r.rD - 24)),
      _ => (a, r.con(tronco: r.tronco + 10, mT: r.mT - 20)),
    };
  }
  final _Postura a = base.$1, r = base.$2;
  if (p == FightState.groundBack) {
    return switch (vez % 4) {
      // Le rodea el cuello; el de abajo se protege con las manos.
      0 => (a.con(tronco: 62, cabeza: 26, hD: 92, cD: -60), r.con(hD: 120, cD: -150)),
      // El de abajo intenta ponerse a cuatro patas.
      1 => (a.con(y: 0.32, tronco: 28), _tortugaP.con(y: 0.19).en(0.04)),
      2 => (a.con(tronco: 8, hD: 100, cD: 130), r.con(cabeza: -26, hD: 140, cD: 160)),
      _ => (a.con(tronco: 48, mD: 52, rD: -60), r.con(tronco: 84, mD: -66, rD: -96)),
    };
  }
  if (p == FightState.groundSideControl) {
    return switch (vez % 3) {
      0 => (a.con(tronco: 90, cabeza: 34, hD: 4, cD: 44), r.con(hD: 90, cD: 130, mD: 135, rD: 40)),
      // El de abajo mete la cadera para escapar.
      1 => (a.con(y: 0.26, tronco: 64, mD: -20, mT: -36), r.con(y: 0.13, tronco: -78, mD: 130, rD: 20, hD: 70, cD: 110)),
      _ => (a.con(tronco: 72, cabeza: 18, hT: 110, cT: 130), r),
    };
  }
  if (p == FightState.groundGuard) {
    return switch (vez % 4) {
      // Cierra la guardia y le rompe la postura.
      0 => (a.con(tronco: 56, cabeza: 30), r.con(hD: 112, cD: 96, mD: 150, rD: 56, mT: 132, rT: 70)),
      // El de arriba se levanta a pegar.
      1 => (a.con(y: 0.3, tronco: 4, cabeza: 8, hD: 100, cD: 130), r.con(mD: 178, rD: 120, mT: 160, rT: 110)),
      // Intenta pasar.
      2 => (_shootP.con(y: 0.18, tronco: 62).en(0.14), r.con(mD: 140, rD: 30, mT: 116, rT: 24)),
      _ => (a, r.con(y: 0.11, tronco: -80, hD: 150, cD: 100)),
    };
  }
  return switch (vez % 4) {
    0 => (a.con(tronco: 74, cabeza: 34, hD: 30, cD: 55, hT: 40, cT: 70).en(0.40), r.con(hD: 100, cD: 60, hT: 92, cT: 70, cabeza: 30)),
    1 => (a.con(tronco: -8, cabeza: 14, hD: 130, cD: 150, hT: 35, cT: 110).en(0.32), _abajo2P.en(0.30, -1)),
    // El de abajo hace el puente para quitárselo de encima.
    2 => (a.con(y: 0.27, tronco: 48, hD: 20, cD: 20), r.con(y: 0.17, tronco: -106, mD: 118, rD: 20, mT: 100, rT: 6)),
    _ => (a.con(tronco: 34, cabeza: 30, hD: 45, cD: 20, hT: 70, cT: 35).en(0.37), r.con(y: 0.09, tronco: -84, hD: 120, cD: 100)),
  };
}

/// En el clinch contra la reja: el que la tiene detrás aguanta y el otro aprieta.
_Par _contraLaReja(int vez, int lado) {
  final _Postura aguanta = switch (vez % 3) {
    0 => _clinchP.con(tronco: -6, cabeza: 14, mD: 20, rD: 14),
    1 => _clinchP.con(tronco: 2, y: 0.42, hD: 60, cD: 120),
    _ => _clinchP.con(tronco: -12, cabeza: -6, mT: -16, rT: -30),
  };
  final _Postura aprieta = switch (vez % 4) {
    0 => _clinchP.con(tronco: 30),
    1 => _clinchP.con(tronco: 44, y: 0.40, mT: -44, rT: -20),
    2 => _rodillazoP.con(tronco: 16, mT: 66, rT: -34),
    _ => _shootP.con(y: 0.34, tronco: 46),
  };
  // Con la reja a la derecha, el de la derecha es el que aguanta.
  return lado > 0 ? (aprieta.en(-0.14), aguanta.en(0.18, -1)) : (aguanta.en(-0.18), aprieta.en(0.14, -1));
}

// Las llaves que solo salen en los intentos.
final _Llave _llaveBrazoYCabeza = _Llave(
    (_lateralP.con(cabeza: 40, hD: 70, cD: -20).en(0.14), _lateralAbajoP.con(hT: 158, cT: 206).en(0.28, -1)),
    (_lateralP.con(tronco: 90, cabeza: 48, y: 0.18, hD: 76, cD: -34).en(0.16), _lateralAbajoP.con(hT: 162, cT: 214, cabeza: 34).en(0.28, -1)),
    _Capas.normal,
    _Junta.cuello,
    const [_Agarre(_Parte.manoD, _Blanco.nuca), _Agarre(_Parte.manoT, _Blanco.nuca, encima: false)]);

final _Llave _llaveNorteSur = _Llave(
    (_norteSurP.con(hD: 60, cD: -30).en(0.56, -1), _lateralAbajoP.en(0.26, -1)),
    (_norteSurP.con(tronco: 92, y: 0.17, hD: 66, cD: -50).en(0.54, -1), _lateralAbajoP.con(cabeza: 36, mD: 130, rD: 20).en(0.26, -1)),
    _Capas.normal,
    _Junta.cuello,
    const [_Agarre(_Parte.manoD, _Blanco.nuca), _Agarre(_Parte.manoT, _Blanco.nuca, encima: false)]);

/// Cómo se está de pie donde no se pega: el kumikata del judo, la postura
/// baja de la lucha y la guardia de perfil del kárate y el taekwondo.
const _Postura _agarreP = _Postura(y: 0.47, tronco: 14, cabeza: 4, hD: 66, cD: 104, hT: 52, cT: 112, mD: 22, rD: -4, mT: -22, rT: -16);
const _Postura _luchaP = _Postura(y: 0.40, tronco: 42, cabeza: 6, hD: 52, cD: 96, hT: 40, cT: 104, mD: 50, rD: -14, mT: -28, rT: -40);
const _Postura _perfilP = _Postura(y: 0.47, tronco: -2, cabeza: -2, hD: 58, cD: 130, hT: 22, cT: 112, mD: 34, rD: 4, mT: -34, rT: -12);
