// En qué se gasta el dinero quien lo gana (diciembre de 2026). El jugador:
// "mejora el dinero y la economía, quiero que metas más usos para el dinero,
// más gastos, que el dinero realmente sirva; tira de imaginación para que
// quieran ganar el máximo posible".
//
// Sin UI (la app Patrimonio del móvil, en home/movil.dart). Cada gasto hace
// algo en el juego, y la lista de los más ricos del MMA sirve para medirse:
//
//  · Tu casa: de alquiler a mansión. Se descansa mejor (fatiga), la carrera pesa
//    menos en casa (tensión) y, sin alquiler, el coste de vida baja. Mantenerla
//    cuesta cada mes, y se vende al 85%.
//  · Lo que pones en ella: sauna, cámara hiperbárica y jaula propia.
//  · Tu gente: la casa de tus padres, un viaje en pareja, el fondo de tus hijos.
//  · Tu fundación: donaciones que dan reputación, seguidores y prensa.
//  · Tu documental: se paga por adelantado y devuelve según lo famoso que seas
//    al hacerlo. Con pocos seguidores se pierde dinero.
//  · La lista de los más ricos del MMA: tu patrimonio contra el de las estrellas.

import 'dart:math';

import 'fighter.dart';
import 'league.dart';

// ── TU CASA ─────────────────────────────────────────────────────────────────

class Casa {
  final String nombre;
  final int precio;

  /// Lo que cuesta al mes: comunidad, seguros, mantenimiento.
  final int mantenimiento;

  /// Fatiga de más que se recupera en cada avance de dos días.
  final double descanso;

  /// Tensión en casa que baja cada mes (lib/vida.dart).
  final int calma;

  /// Lo que pone en el juego, para enseñarlo.
  final String efecto;

  const Casa(this.nombre, this.precio, this.mantenimiento, this.descanso, this.calma, this.efecto);
}

const List<Casa> kCasas = [
  Casa('Piso de alquiler', 0, 0, 0, 0, 'Pagas alquiler: el coste de vida, entero.'),
  Casa('Piso en propiedad', 45000, 200, 0.3, 1, 'Sin alquiler: el coste de vida baja un 30%. Descansas algo mejor.'),
  Casa('Casa con jardín', 160000, 600, 0.6, 2, 'Descansas mejor y en casa se respira: la carrera pesa menos.'),
  Casa('Casa con gimnasio', 480000, 1500, 0.9, 3, 'Recuperas mucho mejor y tu familia te tiene más cerca.'),
  Casa('Mansión', 1600000, 4500, 1.2, 4, 'La mejor recuperación, y la casa que sale en las revistas: seguidores cada mes.'),
];

/// Lo que se recupera al vender (y al cambiar a una mejor, que se vende la de antes).
const double kVentaDeCasa = 0.85;

/// El coste de vida con casa propia: sin alquiler.
const double kCosteDeVidaConCasa = 0.7;

/// Seguidores al mes que da la mansión (reportajes, visitas, redes).
const int kSeguidoresDeLaMansion = 2500;

/// Lo que cuesta pasar de la casa [actual] a la [nueva]: su precio menos lo
/// que te dan por la de ahora.
int costeDelCambioDeCasa(int actual, int nueva) =>
    kCasas[nueva].precio - (kCasas[actual].precio * kVentaDeCasa).round();

enum ExtraDeCasa { sauna, camara, jaula }

class DatosDeExtra {
  final String nombre;
  final int precio;

  /// La casa que hace falta para ponerlo (índice de [kCasas]).
  final int casaMinima;
  final String efecto;
  const DatosDeExtra(this.nombre, this.precio, this.casaMinima, this.efecto);
}

const Map<ExtraDeCasa, DatosDeExtra> kExtras = {
  ExtraDeCasa.sauna: DatosDeExtra('Sauna', 9000, 1, 'Descansas algo mejor cada día.'),
  ExtraDeCasa.jaula: DatosDeExtra('Jaula y tatami en casa', 35000, 2, 'Entrenas también en casa: más opciones de mejorar.'),
  ExtraDeCasa.camara: DatosDeExtra('Cámara hiperbárica', 70000, 2, 'Las lesiones se curan un tercio antes.'),
};

const double kDescansoDeLaSauna = 0.2;

/// Cuánto más se aprovecha el entrenamiento con jaula en casa (multiplica).
const double kBonoDeLaJaula = 1.08;

/// Al vender la casa, lo que se recupera de lo que hay dentro.
const double kVentaDeExtras = 0.5;

// ── TU GENTE ────────────────────────────────────────────────────────────────

const int kCasaDeTusPadres = 90000;
const int kViajeEnPareja = 12000;
const int kMesesEntreViajesEnPareja = 6;
const int kFondoPorHijo = 30000;

// ── TU FUNDACIÓN ────────────────────────────────────────────────────────────

class Donacion {
  final String nombre;
  final int cantidad;
  final int reputacion;
  final int seguidores;
  final int prensa;
  const Donacion(this.nombre, this.cantidad, this.reputacion, this.seguidores, this.prensa);
}

/// Una de cada tamaño al año.
const List<Donacion> kDonaciones = [
  Donacion('Material para un club de barrio', 10000, 1, 2000, 1),
  Donacion('Becas para chavales sin recursos', 50000, 4, 12000, 3),
  Donacion('Un gimnasio para tu barrio', 250000, 12, 60000, 6),
];

/// Lo donado en la carrera desde el que se habla de "tu fundación".
const int kDonadoParaFundacion = 50000;

// ── TU DOCUMENTAL ───────────────────────────────────────────────────────────

class Documental {
  final String nombre;
  final int coste;

  /// Seguidores que hacen falta para que alguien lo produzca.
  final int seguidoresMinimos;

  /// Seguidores que gana al estrenarse, en parte de los que tienes, y como poco.
  final double parteDeSeguidores;
  final int seguidoresComoPoco;
  final int carisma;
  const Documental(this.nombre, this.coste, this.seguidoresMinimos, this.parteDeSeguidores,
      this.seguidoresComoPoco, this.carisma);
}

const List<Documental> kDocumentales = [
  Documental('Serie para redes', 25000, 20000, 0.08, 5000, 1),
  Documental('Documental', 150000, 250000, 0.15, 40000, 2),
  Documental('Serie en una plataforma', 600000, 1000000, 0.25, 150000, 3),
];

const int kMesesDeRegalias = 12;
const int kMesesEntreDocumentales = 24;

/// Lo que devuelve un documental, en parte de lo que costó: entre un 60% (si
/// apenas llegas a los seguidores que pide) y un 170% (con cinco veces más).
/// Con el doble, recuperas lo puesto y un 10%.
double rendimientoDelDocumental(int seguidores, int minimos) {
  final double r = max(1.0, seguidores / max(1, minimos));
  return (0.6 + 0.5 * log(r) / ln2).clamp(0.6, 1.7);
}

// ── EL ESTADO ───────────────────────────────────────────────────────────────

class Patrimonio {
  /// Índice en [kCasas].
  int casa;
  Set<ExtraDeCasa> extras;
  bool casaDeTusPadres;

  /// Mes absoluto del último viaje en pareja.
  int ultimoViaje;
  int hijosConFondo;

  /// El año de la última donación de cada tamaño (0, nunca).
  List<int> ultimaDonacion;
  int donado;

  /// El documental en marcha: índice en [kDocumentales] o -1.
  int documental;
  int regaliaMensual;
  int mesesDeRegalias;

  /// Mes absoluto del último documental.
  int ultimoDocumental;
  int documentalesHechos;

  /// El mejor puesto en la lista de los más ricos (0, nunca has entrado).
  int mejorPuesto;

  Patrimonio({
    this.casa = 0,
    Set<ExtraDeCasa>? extras,
    this.casaDeTusPadres = false,
    this.ultimoViaje = -999,
    this.hijosConFondo = 0,
    List<int>? ultimaDonacion,
    this.donado = 0,
    this.documental = -1,
    this.regaliaMensual = 0,
    this.mesesDeRegalias = 0,
    this.ultimoDocumental = -999,
    this.documentalesHechos = 0,
    this.mejorPuesto = 0,
  })  : extras = extras ?? {},
        ultimaDonacion = ultimaDonacion ?? List.filled(kDonaciones.length, 0);

  Casa get laCasa => kCasas[casa];

  /// Lo que valen la casa y lo de dentro si se vendiera hoy.
  int get valorDeLaCasa =>
      (laCasa.precio * kVentaDeCasa).round() +
      extras.fold(0, (s, e) => s + (kExtras[e]!.precio * kVentaDeExtras).round());

  double get descanso => laCasa.descanso + (extras.contains(ExtraDeCasa.sauna) ? kDescansoDeLaSauna : 0);

  Map<String, dynamic> toJson() => {
        'c': casa,
        'x': [for (final e in extras) e.index],
        'p': casaDeTusPadres,
        'v': ultimoViaje,
        'h': hijosConFondo,
        'd': ultimaDonacion,
        'dn': donado,
        'doc': documental,
        'rm': regaliaMensual,
        'mr': mesesDeRegalias,
        'ud': ultimoDocumental,
        'dh': documentalesHechos,
        'mp': mejorPuesto,
      };

  static Patrimonio fromJson(Object? raw) {
    if (raw is! Map) return Patrimonio();
    int i(String k, [int d = 0]) => (raw[k] as num?)?.toInt() ?? d;
    final List<int> donaciones = [for (final x in (raw['d'] as List? ?? const [])) (x as num).toInt()];
    while (donaciones.length < kDonaciones.length) {
      donaciones.add(0);
    }
    return Patrimonio(
      casa: i('c').clamp(0, kCasas.length - 1),
      extras: {
        for (final x in (raw['x'] as List? ?? const []))
          if ((x as num).toInt() >= 0 && x.toInt() < ExtraDeCasa.values.length) ExtraDeCasa.values[x.toInt()],
      },
      casaDeTusPadres: raw['p'] == true,
      ultimoViaje: i('v', -999),
      hijosConFondo: i('h'),
      ultimaDonacion: donaciones,
      donado: i('dn'),
      documental: i('doc', -1),
      regaliaMensual: i('rm'),
      mesesDeRegalias: i('mr'),
      ultimoDocumental: i('ud', -999),
      documentalesHechos: i('dh'),
      mejorPuesto: i('mp'),
    );
  }
}

// ── LA LISTA DE LOS MÁS RICOS DEL MMA ───────────────────────────────────────

class Fortuna {
  final String nombre;
  final int dinero;
  final bool tuya;

  /// Las siglas de su liga.
  final String liga;
  const Fortuna(this.nombre, this.dinero, this.liga, {this.tuya = false});
}

/// Lo que tiene un peleador del mundo, estimado por lo que ha cobrado: las
/// peleas de arriba a la bolsa de su puesto ([techo] es lo más que paga su
/// liga por pelea), las de antes a la de abajo, lo que se queda tras
/// impuestos y equipo, lo que le dan las marcas según su carisma y lo que
/// rinde con los años. Crece con cada pelea y cada año que pasa.
///
/// Aviso del jugador (diciembre de 2026): "los más ricos tienen 2-3 millones y
/// yo 1000; ellos deben tener algo más y que su patrimonio vaya aumentando".
/// Las cifras reales: McGregor, unos 200 millones (con sus negocios); Khabib,
/// unos 40; GSP o Lesnar, unos 20; un campeón de los de ahora, de 5 a 15.
int fortunaEstimada(Fighter f, League? liga, {int? techo}) {
  if (liga == null || liga.basePurse <= 0) return 0;
  final double tope = (techo ?? liga.basePurse * 10).toDouble();
  final double campeon = tope * 0.65;
  final double arriba = f.rank == 0
      ? campeon
      : (f.rank >= 1 && f.rank <= 5 ? tope * 0.22 : (f.rank <= 15 ? tope * 0.08 : liga.basePurse * 1.3));
  final double abajo = liga.basePurse * 1.0;
  final int peleas = f.wins + f.losses;
  // Las últimas, ya arriba (como mucho doce); el resto, subiendo. Quien ganó
  // el cinturón y lo perdió no devuelve lo que cobró de campeón: cada título
  // ganado cuenta dos noches a la bolsa del campeón.
  final int deArriba = min(peleas, f.rank <= 15 ? 12 : 6);
  final int titulos = max(f.titleWins, f.history.where((r) => r.porTitulo && r.result == 'W').length);
  final int deCampeon = f.rank == 0 ? deArriba : min(deArriba, titulos * 2);
  final double bolsas =
      (deCampeon * campeon + (deArriba - deCampeon) * arriba + (peleas - deArriba) * abajo) * 0.4;
  // Las marcas: solo el carisma de verdad vende (ropa, bebidas, cine); con
  // 99, cuatro veces lo de las bolsas, como quien tiene su propia marca.
  final double carisma = ((f.charisma - 85) / 14).clamp(0.0, 1.0);
  final double marcas = bolsas * carisma * carisma * 3 + min(f.socialMediaFollowers, 3000000) * 0.4;
  // Lo que rinde lo ahorrado: un 4% al año desde los 27.
  final double anos = (f.age - 27).clamp(0, 20).toDouble();
  return ((bolsas + marcas) * pow(1.04, anos)).round();
}

/// Las ligas desde las que se puede estar en la lista: las que pagan de verdad.
const int kBolsaParaLaLista = 10000;

/// Una cantidad de dinero para los avisos: "$45K", "$1,6M".
String fmtCifra(int v) => '\$${cifraCorta(v)}';
