// Más manera de moverse en la jaula online: golpes y defensas que cambian de
// una vez a otra y las posiciones del suelo, cada una con su dibujo. Solo es
// cómo se ve: quién pega, dónde y si entra lo sigue diciendo el guion.
part of 'escena.dart';

// ── Defensas ──
const _Postura _bloqueoP = _Postura(tronco: 16, cabeza: 14, hD: 55, cD: 178, hT: 46, cT: 180, mD: 24, rD: 0, mT: -24, rT: -12);
const _Postura _atrasP = _Postura(tronco: -18, cabeza: -6, hD: 46, cD: 150, hT: 26, cT: 162, mD: 36, rD: 18, mT: -22, rT: -26);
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

/// Cómo están los dos en una posición del suelo, con quien manda a la
/// izquierda.
_Par _enElSuelo(FightState p) => switch (p) {
      FightState.groundGuard => (_enGuardiaP.en(0.05), _guardiaAbajoP.en(0.32, -1)),
      FightState.groundSideControl => (_lateralP.en(0.13), _lateralAbajoP.en(0.28, -1)),
      FightState.groundBack => (_estrangulaP.con(tronco: 6, cabeza: 14, hD: 82, cD: -96).en(0.10), _atrapadoP.en(0.24)),
      _ => (_montadoP.en(0.36), _abajoP.en(0.30, -1)),
    };

/// Un golpe en el suelo desde arriba: cómo se carga, cómo cae y con qué.
({_Par carga, _Par cae, _Parte parte}) _golpeDesdeArriba(FightState p, int v, bool entra) {
  final _Par base = _enElSuelo(p);
  _Postura abajo(_Postura q) => entra ? q.con(cabeza: q.cabeza - 22) : q.con(hD: 165, cD: 176, hT: 158, cT: 172);
  if (p == FightState.groundBack) {
    return (
      carga: (base.$1.con(hD: 150, cD: 205, tronco: 0), base.$2),
      cae: (base.$1.con(hD: 100, cD: 140, tronco: 14), entra ? base.$2.con(cabeza: -34) : base.$2.con(hD: 150, cD: 190)),
      parte: _Parte.manoD,
    );
  }
  if (p == FightState.groundSideControl && v % 3 == 0) {
    // Rodillazo al costado.
    return (
      carga: (base.$1.con(mT: -84, rT: -96, y: 0.24), base.$2),
      cae: (base.$1.con(mT: 46, rT: -80), abajo(base.$2)),
      parte: _Parte.rodillaT,
    );
  }
  final _Postura a = base.$1;
  return switch (v % 3) {
    // Martillazo.
    0 => (
        carga: (a.con(hT: 176, cT: 214, tronco: a.tronco - 16), base.$2),
        cae: (a.con(hT: 66, cT: 62, tronco: a.tronco + 14), abajo(base.$2)),
        parte: _Parte.manoT,
      ),
    // Codo.
    1 => (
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
_Par _bregaEnElSuelo(FightState p, int vez) {
  final _Par base = _enElSuelo(p);
  final _Postura a = base.$1, r = base.$2;
  if (p == FightState.groundBack) {
    return switch (vez % 3) {
      0 => (a.con(tronco: 16, cabeza: 28, hD: 90, cD: -110), r.con(hD: 90, cD: -150, cabeza: 6, tronco: 10)),
      1 => (a.con(tronco: -8, hD: 74, cD: -80, mD: 112, rD: 44), r.con(tronco: -16, cabeza: -30, mD: 80, rD: 40)),
      _ => (a, r.con(y: 0.13, tronco: 18, cabeza: 4, hD: 60, cD: 40, mD: 112, rD: 30)),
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
