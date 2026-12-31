// Contra la reja, las cuerdas o la valla: a quien arrinconan se le lleva hasta
// la que ya está dibujada. Nada se pinta aparte: la jaula es la misma siempre.
// Solo es cómo se ve: quién pega y si entra lo sigue diciendo el guion.
part of 'escena.dart';

/// Dónde cae, a cada lado, la reja de la jaula o las cuerdas del ring a la
/// altura de los pies: los postes del octógono están a 1,57 y las cuerdas del
/// lado, algo más adentro.
double get _xDelBorde => _lugarDelOnline.esRing ? 1.45 : 1.53;

/// Cuánto ocupa, hacia su borde, quien está acorralado: en el suelo, tumbado,
/// mucho más que de pie.
double _hastaElBorde(_Sitio s) => switch (s) {
      _Sitio.pie => 0.46,
      _Sitio.clinch => 0.34,
      _Sitio.suelo => 0.76,
    };

/// Cuánto hay que correr a los dos para que el de [lado] quede contra el borde.
double _correHasta(int lado, _Sitio s) => lado * (_xDelBorde - _hastaElBorde(s));

/// Acorralado contra el borde y de pie: el de [lado] se cubre y el otro le
/// busca. Cada vez, una cosa.
_Par _bregaContraElBorde(int vez, int lado) {
  final _Postura cubre = switch (vez % 7) {
    0 => _bloqueoP.con(tronco: 22, y: 0.44),
    1 => _atrasP.con(tronco: -12, hD: 60, cD: 165),
    2 => _ladeoP,
    3 => _bloqueoP.con(tronco: 34, cabeza: 24, y: 0.42),
    4 => _guardia(0, 1, 1).con(tronco: -4),
    5 => _agacheP.con(tronco: 40),
    _ => _apartaP.con(tronco: -8),
  };
  final _Postura busca = switch (vez % 5) {
    0 => _jabP.con(hD: 76, cD: 128, tronco: 18),
    1 => _agacheP.con(y: 0.42, tronco: 28),
    2 => _cargaP,
    3 => _oblicuaP.con(mD: 34, rD: 24),
    _ => _guardia(0, 1, 1),
  };
  return lado > 0 ? (busca.en(-0.26), cubre.en(0.31, -1)) : (cubre.en(-0.31), busca.en(0.26, -1));
}


/// Lo que se planta cada uno de una manera: mismo movimiento, otra guardia.
_Postura _suPlante(_Postura p, int manera) => switch (manera % 5) {
      // Agachado y metido.
      1 => p.con(tronco: p.tronco + 9, y: p.alto - 0.025, cabeza: p.cabeza + 4),
      // Las manos bajas, a la contra.
      2 => p.con(hD: p.hD - 26, cD: p.cD - 40, tronco: p.tronco - 5),
      // Las piernas abiertas.
      3 => p.con(mD: p.mD + 11, mT: p.mT - 11, y: p.alto - 0.016),
      // Erguido, con las manos altas y largas.
      4 => p.con(tronco: p.tronco - 7, hD: p.hD + 12, cD: p.cD - 16, y: p.alto + 0.01),
      _ => p,
    };

/// Un número de los nombres de los dos, siempre el mismo para la misma pelea:
/// de él salen con qué empieza cada cosa, para que ninguna empiece igual.
int _semillaDeLaPelea(String texto) {
  int h = 7;
  for (final int c in texto.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}
