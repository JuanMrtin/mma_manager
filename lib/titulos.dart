// Los cinturones como en la vida real, además del que se pelea: el interino
// cuando el campeón no puede, la eliminatoria que da la siguiente pelea por el
// título y los dos cinturones del doble campeón. Aquí las reglas; quien las
// aplica es el Manager (sección "INTERINOS Y ELIMINATORIAS").
// (test/titulos_test.dart)
import 'dart:math';

/// La marca del cinturón interino en `Fighter.cinturonPorUnificar`: ese
/// cinturón se une con el del campeón cuando vuelva.
const String kInterino = 'INTERINO';

/// El hueco que deja un campeón que no puede pelear, en una división.
class Interino {
  /// El campeón que falta. Si pierde el cinturón peleando, pasa a ser quien
  /// se lo ha quitado.
  String campeon;

  /// El mes en que vuelve (`cuandoEs`).
  int vuelve;

  /// Hasta cuándo se te espera para el combate por el interino; pasado ese mes
  /// lo disputan otros dos.
  int plazo;

  /// El campeón interino; vacío mientras nadie lo ha ganado.
  String nombre;

  Interino({required this.campeon, required this.vuelve, required this.plazo, this.nombre = ''});

  Map<String, dynamic> toJson() => {'c': campeon, 'v': vuelve, 'p': plazo, if (nombre.isNotEmpty) 'n': nombre};

  static Interino? fromJson(Object? d) {
    if (d is! Map) return null;
    final c = d['c'], v = d['v'], p = d['p'];
    if (c is! String || v is! num || p is! num) return null;
    return Interino(campeon: c, vuelve: v.toInt(), plazo: p.toInt(), nombre: d['n'] as String? ?? '');
  }
}

/// De cada mil, cuántos meses se lesiona el campeón de tu división: más o menos
/// una vez cada tres años.
const int kLesionDelCampeonPorMil = 25;

/// Cuánto tarda en volver: de 7 a 12 meses.
int mesesFueraDelCampeon(Random r) => 7 + r.nextInt(6);

/// Meses que tiene que faltarte a ti, de baja, para que pongan un interino.
const int kBajaParaInterino = 6;

/// Con 45 avances de baja o más (unos seis meses; hay 7 avances por quincena).
const int kAvancesDeBajaParaInterino = 6 * 14;

/// Meses sin pelear siendo campeón para que pongan un interino.
const int kParonParaInterino = 14;

/// Los motivos por los que un campeón se queda fuera. Sin sustancias.
const List<String> kLesionesDeCampeon = [
  'se rompe la mano en el gimnasio',
  'se opera del hombro',
  'se rompe el ligamento cruzado',
  'se fractura el pómulo en un sparring',
  'se opera la espalda',
  'se rompe el pie entrenando',
];

/// Cuántas veces de cada cien una pelea entre dos del top 5 se anuncia como
/// eliminatoria por el título.
const int kProbEliminatoria = 35;

/// Meses que vale la promesa de la eliminatoria.
const int kMesesDeLaPromesa = 18;

/// Meses antes de perder el segundo cinturón en que la promotora te pide que
/// decidas: defenderlo o soltarlo.
const int kAvisoDelDobleCinturon = 6;

// --- El Cinturón del Pueblo ---
//
// Fuera del ranking: lo pelean en la UFA los dos golpeadores más seguidos de un
// peso, a cinco asaltos y por una bolsa grande. No mueve puestos ni es el
// cinturón de la división. (test/cinturon_del_pueblo_test.dart)

const String kCinturonDelPueblo = 'Cinturón del Pueblo';

/// Mes en que la UFA lo monta.
const int kMesDelPueblo = 4;

/// De cada cien años en que podrías, los que lo monta.
const int kProbDelPueblo = 60;

/// Avances hasta la pelea: unos dos meses.
const int kAvancesHastaElPueblo = 30;

/// Seguidores que hacen falta como poco para que se hable de ti así.
const int kSeguidoresDelPueblo = 150000;
