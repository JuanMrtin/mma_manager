/// Las reglas del circuito online, sin interfaz. El servidor manda (la base de
/// datos, en supabase/migrations); esto es lo mismo del lado del juego. Si
/// cambia un número aquí, cambia allí. El modo carrera no usa nada de esto.
library;

/// El orden de los atributos en las listas, igual que en la base de datos.
const List<String> kAtributosOnline = [
  'golpeo', 'lucha', 'sumision', 'def_derribo', 'pegada', 'cardio', 'mandibula', 'iq',
];

const int kPuntosDeSalida = 480;
const int kMinimoDeSalida = 48;
const int kMaximoDeSalida = 80;
const int kTopeDeAtributo = 88;

/// El total de atributos que se puede tener en cada división (1 a 7).
const List<int> kTopeDeDivision = [484, 487, 490, 493, 496, 500, 504];

/// Puntos para pelear por el ascenso en cada división; Leyenda no tiene meta.
const List<int> kMetaDeDivision = [800, 1200, 1600, 2000, 2500, 3000];

/// Lo que resta una derrota en cada división.
const List<int> kPuntosQuePierde = [15, 17, 19, 20, 22, 24, 24];

/// Lo que suma ganar, y el extra si es antes del límite.
const int kPuntosPorGanar = 30, kPuntosExtra = 5;

/// Desde esta división, al acabar la temporada se baja una.
const int kBajaDesde = 5;

/// Con cuántos puntos se llega a [division] al subir.
int puntosAlSubir(int division) =>
    division <= kMetaDeDivision.length ? kMetaDeDivision[division - 1] ~/ 10 : 50;

/// Las marcas del camino: en cada división hay tres, y cada una desbloquea una
/// mejora. En Leyenda, que no tiene meta, una cada [kPuntosPorMarca].
const int kMarcas = 3, kPuntosPorMarca = 300;

/// Los puntos a los que está la marca [n] (1 a 3).
int puntosDeLaMarca(int division, int n) => division <= kMetaDeDivision.length
    ? (kMetaDeDivision[division - 1] * n + kMarcas) ~/ (kMarcas + 1)
    : kPuntosPorMarca * n;

/// Cuántas marcas se alcanzan con [puntos].
int marcaDe(int division, int puntos) {
  int n = 0;
  while (n < kMarcas && puntos >= puntosDeLaMarca(division, n + 1)) {
    n++;
  }
  return n;
}

/// Las mejoras que se pueden tener en total: las de las divisiones de abajo y
/// las que se han ido desbloqueando en esta.
int mejorasAbiertas(int division, int marca) => kTopeDeDivision[division - 1] - kPuntosDeSalida - kMarcas + marca;

/// Los estilos del online. Todos suman lo mismo (+5): cambia dónde eres bueno,
/// no cuánto. Medido con el motor: entre iguales, cada uno gana entre el 48 %
/// y el 51 % contra los demás. Los nombres son los que guarda la base de datos.
enum EstiloOnline {
  completo([1, 1, 1, 1, 0, 0, 0, 1]),
  striker([5, -3, 0, 0, 3, 0, 0, 0]),
  kickboxer([5, -4, 0, 0, 2, 2, 0, 0]),
  wrestler([-2, 4, 0, 0, 0, 3, 0, 0]),
  grappler([0, 6, 2, 0, -3, 0, 0, 0]),
  bjj([0, 4, 7, 0, 0, 0, -6, 0]);

  const EstiloOnline(this.ajustes);

  /// Lo que suma o resta a cada atributo durante el combate.
  final List<int> ajustes;
}

/// Si el reparto de un peleador nuevo vale.
bool repartoValido(List<int> base) =>
    base.length == kAtributosOnline.length &&
    base.every((v) => v >= kMinimoDeSalida && v <= kMaximoDeSalida) &&
    base.fold(0, (s, v) => s + v) == kPuntosDeSalida;

/// Monedas que cuesta la siguiente mejora cuando ya llevas [hechas].
int costeDeLaMejora(int hechas) => 400 + 120 * hechas;

/// Los atributos con los que se pelea: el reparto de salida más las mejoras
/// que caben en la división. [mejoras] son índices de [kAtributosOnline] en el
/// orden en que se compraron; si has bajado, solo cuentan las primeras.
List<int> atributosEfectivos(List<int> base, List<int> mejoras, int division, [int marca = kMarcas]) {
  final List<int> r = [...base];
  for (final i in mejoras.take(mejorasAbiertas(division, marca))) {
    r[i]++;
  }
  return r;
}
