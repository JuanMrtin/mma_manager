// Las promotoras del mundo por dentro: quién es el dueño, quién hace los
// combates, a qué juega cada una, cómo va de dinero y qué recuerda de ti.
//
//   · Las cuentas salen o no salen por algo: la tele que no renueva, la figura
//     que se fue, un año sin público, un sitio nuevo que no llenó.
//   · Quiebran, se venden, se juntan y asaltan por esos motivos, y queda
//     escrito cuál fue.
//   · No todas quieren lo mismo: una busca chavales, otra nombres, otra gente
//     de casa. Se nota en a quién fichan y en a quién llaman.
//
// La caja se lleva en meses de gastos (100 = un mes), no en dólares: así vale
// igual para la que llena pabellones que para la que llena polideportivos.
//
// Si una está abierta, cuánto paga y su prestigio siguen en `EstadoDeLiga`
// (lib/mercado.dart), que es lo que mira el resto del juego. Lo que pasa en la
// partida, en lib/promotoras_de_la_partida.dart. Sin interfaz
// (test/promotoras_mundo_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'regreso.dart';
import 'league.dart';
import 'mercado.dart';

/// A qué juega cada una.
enum Estrategia { cantera, estrellas, deCasa, campeones, espectaculo }

enum DuenoDeLiga { fundador, familia, empresario, television, fondo }

/// Por qué no salen las cuentas, o por qué pasa algo.
enum MotivoDeLiga { sinTele, nocheCancelada, sinFiguras, pocoPublico, gastoDeMas, malDirigida, seLasLlevaron, expansion, buenMomento, caprichoDelDueno }

/// Cómo le va, en una palabra.
enum SaludDeLiga { sobrada, bien, justa, enApuros, enLasUltimas }

/// Cómo acabaste la última vez.
enum Salida { ninguna, porContrato, portazo, teEcharon, cerro }

/// Meses seguidos en rojo antes de que haya que decidir algo serio.
const int kRojosDeLiga = 9;

/// Desde cuánto le sobra, y desde cuánto se lo lleva el dueño.
const int kCajaSobrada = 950, kCajaDelDueno = 1200;

/// Cerradas a la vez, como mucho.
const int kLigasCerradasALaVez = 5;

/// Las que tienen que seguir abiertas en cada parte del mundo.
const Map<String, int> kMinimoPorZona = {'Europa': 5, 'Rusia': 5, 'Asia': 5, 'América': 5, 'Golfo': 1, 'África': 1};

String zonaDeLaLiga(String region) => switch (region) {
      'Rusia' || 'Asia Central' => 'Rusia',
      'Japón' || 'Corea del Sur' || 'China' || 'Singapur/Asia' => 'Asia',
      'EE.UU.' || 'Latam/EE.UU.' || 'Brasil' => 'América',
      'Golfo Pérsico' => 'Golfo',
      'África' => 'África',
      _ => 'Europa',
    };

String zonaDelPais(String pais) => switch (pais) {
      'Rusia' || 'Kazajistán' || 'Uzbekistán' || 'Kirguistán' || 'Georgia' || 'Armenia' || 'Azerbaiyán' || 'Bielorrusia' => 'Rusia',
      'Japón' || 'Corea del Sur' || 'China' || 'Tailandia' || 'Filipinas' || 'Indonesia' || 'Mongolia' || 'Vietnam' || 'Singapur' || 'Australia' => 'Asia',
      'Estados Unidos' || 'EE.UU.' || 'Canadá' || 'México' || 'Brasil' || 'Argentina' || 'Chile' || 'Colombia' || 'Perú' || 'Venezuela' ||
      'Ecuador' || 'Uruguay' || 'Cuba' || 'Puerto Rico' || 'Jamaica' => 'América',
      'Emiratos Árabes' || 'Baréin' || 'Egipto' || 'Arabia Saudí' || 'Jordania' => 'Golfo',
      'Nigeria' || 'Sudáfrica' || 'Camerún' || 'Senegal' || 'Congo' || 'Angola' || 'Marruecos' => 'África',
      _ => 'Europa',
    };

/// Los países a los que se lanza una cuando le sobra.
const Map<String, List<String>> kDondeCrecer = {
  'Europa': ['Portugal', 'Italia', 'Alemania', 'Irlanda', 'Suecia', 'Países Bajos'],
  'Rusia': ['Kazajistán', 'Serbia', 'Turquía', 'Uzbekistán'],
  'Asia': ['Tailandia', 'Filipinas', 'Australia', 'Indonesia'],
  'América': ['México', 'Canadá', 'Argentina', 'Colombia'],
  'Golfo': ['Egipto', 'India', 'Marruecos'],
  'África': ['Nigeria', 'Senegal', 'Marruecos'],
};

class PromotoraViva {
  /// `League.acronym`: no cambia nunca.
  final String clave;
  Estrategia estrategia;
  DuenoDeLiga dueno;
  String nombreDelDueno;

  /// Quien hace los combates, y desde qué mes.
  String director;
  int directorDesde;

  /// Lo bien que la lleva (85-115: por cada 100 que entran).
  int gestion;

  /// El público que mueve hoy (0-100); el que le toca es su prestigio.
  double publico;

  /// En centésimas de mes de gastos.
  int caja, deuda;

  /// Lo que entra por la tele, en tanto por ciento de los gastos, y hasta qué
  /// mes está firmado (0: sin tele).
  int tele, teleHasta;

  /// Lo que gasta sobre lo normal: 100 es lo de siempre.
  int gasto;
  int rojos;

  /// Lo que tira su gente de arriba el primer día, para comparar.
  double tironBase;

  /// La moda: sube y baja sola, despacio.
  double moda;

  /// El último golpe: quién se le fue y cuándo; y desde cuándo está en otro sitio.
  int seLasLlevaron, sinTele, expansion, cancelo;
  String donde;

  /// Con quién se lleva mal (de 0 a 100) y con quién bien, por sus siglas.
  final Map<String, int> roces;
  final Set<String> aliadas;

  PromotoraViva(
    this.clave, {
    required this.estrategia,
    required this.dueno,
    required this.nombreDelDueno,
    required this.director,
    required this.directorDesde,
    this.gestion = 100,
    required this.publico,
    this.caja = 600,
    this.deuda = 0,
    this.tele = 0,
    this.teleHasta = 0,
    this.gasto = 100,
    this.rojos = 0,
    this.tironBase = 0,
    this.moda = 0,
    this.seLasLlevaron = 0,
    this.sinTele = 0,
    this.expansion = 0,
    this.cancelo = 0,
    this.donde = '',
    Map<String, int>? roces,
    Set<String>? aliadas,
  })  : roces = roces ?? {},
        aliadas = aliadas ?? {};

  List<Object> toRow() => [
        clave, estrategia.name, dueno.name, nombreDelDueno, director, directorDesde, gestion, (publico * 10).round(), //
        caja, deuda, tele, teleHasta, gasto, rojos, (tironBase * 10).round(), (moda * 10).round(), seLasLlevaron, sinTele,
        expansion, donde, roces, [...aliadas], cancelo,
      ];

  static PromotoraViva? fromRow(Object? r) {
    if (r is! List || r.length < 22 || r[0] is! String) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    T de<T extends Enum>(List<T> v, Object? x) => v.where((e) => e.name == x).firstOrNull ?? v.first;
    return PromotoraViva(
      r[0] as String,
      estrategia: de(Estrategia.values, r[1]),
      dueno: de(DuenoDeLiga.values, r[2]),
      nombreDelDueno: '${r[3]}',
      director: '${r[4]}',
      directorDesde: n(5),
      gestion: n(6),
      publico: n(7) / 10,
      caja: n(8),
      deuda: n(9),
      tele: n(10),
      teleHasta: n(11),
      gasto: n(12),
      rojos: n(13),
      tironBase: n(14) / 10,
      moda: n(15) / 10,
      seLasLlevaron: n(16),
      sinTele: n(17),
      expansion: n(18),
      donde: '${r[19]}',
      roces: {
        if (r[20] is Map)
          for (final e in (r[20] as Map).entries)
            if (e.value is num) '${e.key}': (e.value as num).toInt(),
      },
      cancelo: r.length > 22 ? n(22) : 0,
      aliadas: {if (r[21] is List) for (final x in r[21] as List) '$x'},
    );
  }
}

/// Lo que recuerda de ti una promotora en la que has peleado. Cuántas veces y
/// cómo te fue sale de tu historial.
class LoVuestroCon {
  /// Cómo os lleváis, de -100 a 100. Se queda como estaba cuando te vas.
  double saldo;
  Salida salida;
  int ultimoMes;

  /// El sitio que tenías la última vez que peleaste para ella (lib/regreso.dart).
  ComoTeFuiste? sitio;

  LoVuestroCon({this.saldo = 0, this.salida = Salida.ninguna, this.ultimoMes = 0, this.sitio});

  void mover(double n) => saldo = (saldo + n).clamp(-100, 100);

  List<Object> toRow() => [saldo.round(), salida.name, ultimoMes, ?sitio?.toRow()];

  static LoVuestroCon? fromRow(Object? r) => r is List && r.length >= 3 && r[0] is num && r[2] is num
      ? LoVuestroCon(
          saldo: (r[0] as num).toDouble(),
          salida: Salida.values.where((e) => e.name == r[1]).firstOrNull ?? Salida.ninguna,
          ultimoMes: (r[2] as num).toInt(),
          sitio: r.length > 3 ? ComoTeFuiste.fromRow(r[3]) : null,
        )
      : null;
}

/// Lo que te deben: de quién, cuánto, cuándo te toca y si es una bolsa o tu
/// parte de la empresa. Si cierra antes, no hay a quién reclamar.
typedef BolsaPendiente = ({String org, int cuanto, int mes, bool parte});

class PromotorasDelMundo {
  int semilla = 0;
  final Map<String, PromotoraViva> casas = {};

  /// Tú, con cada una.
  final Map<String, LoVuestroCon> contigo = {};

  /// Donde estabas el mes pasado, para notar que te has ido.
  String tuya = '';

  /// Le dijiste que sí: a qué promotora te vas cuando acabes, y hasta cuándo te espera.
  (String, int)? palabra;

  /// Lo que te deben, y si la próxima bolsa se queda en un «ya te pagaré».
  final List<BolsaPendiente> pendientes = [];
  bool aplazada = false;

  /// El mes de la última decisión que te trajo una promotora.
  int ultimaDecision = -999;

  bool get vacio => casas.isEmpty;

  Map<String, dynamic> toJson() => {
        's': semilla,
        'c': [for (final c in casas.values) c.toRow()],
        if (contigo.isNotEmpty) 't': {for (final e in contigo.entries) e.key: e.value.toRow()},
        if (tuya.isNotEmpty) 'y': tuya,
        if (palabra case (final String a, final int b)) 'p': [a, b],
        if (pendientes.isNotEmpty) 'd': [for (final x in pendientes) [x.org, x.cuanto, x.mes, x.parte ? 1 : 0]],
        if (aplazada) 'a': true,
        'u': ultimaDecision,
      };

  static PromotorasDelMundo fromJson(Object? d) {
    final p = PromotorasDelMundo();
    if (d is! Map) return p;
    p.semilla = (d['s'] as num?)?.toInt() ?? 0;
    for (final x in d['c'] is List ? d['c'] as List : const []) {
      if (PromotoraViva.fromRow(x) case final PromotoraViva c) p.casas[c.clave] = c;
    }
    if (d['t'] is Map) {
      for (final e in (d['t'] as Map).entries) {
        if (LoVuestroCon.fromRow(e.value) case final LoVuestroCon l) p.contigo['${e.key}'] = l;
      }
    }
    p.tuya = d['y'] is String ? d['y'] as String : '';
    if (d['p'] case [final String a, final num b]) p.palabra = (a, b.toInt());
    for (final x in d['d'] is List ? d['d'] as List : const []) {
      if (x case [final String o, final num c, final num m, final num q]) {
        p.pendientes.add((org: o, cuanto: c.toInt(), mes: m.toInt(), parte: q == 1));
      }
    }
    p
      ..aplazada = d['a'] == true
      ..ultimaDecision = (d['u'] as num?)?.toInt() ?? -999;
    return p;
  }
}

// ── LAS CUENTAS ─────────────────────────────────────────────────────────────

/// El público que mueve frente al que le toca (1: lo suyo).
double tironDeLaCasa(PromotoraViva p, int prestigio) => (p.publico / max(8, prestigio)).clamp(0.3, 1.6);

/// Lo que entra al mes, en centésimas de un mes de gastos normales.
int entraAlMes(PromotoraViva p, int prestigio, {bool fondo = false}) {
  final double t = tironDeLaCasa(p, prestigio);
  return ((62 * t + 14 * t) * p.gestion / 100 + p.tele + (fondo ? 58 : 0)).round();
}

/// Lo que se va: con un fondo detrás, las bolsas son el doble.
int saleAlMes(PromotoraViva p, {double bolsas = 1}) =>
    (p.gasto * (0.45 + 0.55 * bolsas)).round() + p.deuda ~/ 150 + (p.expansion > 0 ? 6 : 0);

SaludDeLiga saludDe(PromotoraViva p) {
  final bool cae = p.rojos >= 5;
  if (p.caja < 0 || cae && (p.caja < 120 || p.deuda > 400 && p.caja < 250)) return SaludDeLiga.enLasUltimas;
  if (cae && p.caja < 380 || p.deuda > 250) return SaludDeLiga.enApuros;
  if (p.caja < 260 || cae) return SaludDeLiga.justa;
  return p.caja > kCajaSobrada ? SaludDeLiga.sobrada : SaludDeLiga.bien;
}

/// Por qué le va así.
MotivoDeLiga motivoDe(PromotoraViva p, int prestigio, int mes) {
  if (p.tele == 0 && p.sinTele > 0 && mes - p.sinTele < 30) return MotivoDeLiga.sinTele;
  if (p.seLasLlevaron > 0 && mes - p.seLasLlevaron < 18) return MotivoDeLiga.seLasLlevaron;
  if (p.cancelo > 0 && mes - p.cancelo < 14) return MotivoDeLiga.nocheCancelada;
  if (p.expansion > 0 && mes - p.expansion < 24) return MotivoDeLiga.expansion;
  if (p.gasto > 108) return MotivoDeLiga.gastoDeMas;
  if (p.gestion < 94) return MotivoDeLiga.malDirigida;
  return tironDeLaCasa(p, prestigio) < 0.9 ? MotivoDeLiga.pocoPublico : MotivoDeLiga.sinFiguras;
}

/// Lo que tira la gente de arriba de una promotora.
double tironDeSuGente(Iterable<Fighter> campeones) {
  if (campeones.isEmpty) return 0;
  double s = 0;
  for (final f in campeones) {
    s += f.charisma * 0.6 + min(f.winStreak, 10) * 2.5 + min(f.wins, 25) * 0.6;
  }
  return s / campeones.length;
}

/// Lo que esta promotora ve en [f] que otra no vería (-3 a 3).
double loQueVeEn(Estrategia e, Fighter f, {required String suRegion, required String region}) => switch (e) {
      Estrategia.cantera => f.age <= 23 ? 2.4 : f.age <= 26 ? 1.2 : f.age >= 31 ? -2 : 0,
      Estrategia.estrellas => ((f.charisma - 62) / 12).clamp(-1.5, 2.6),
      Estrategia.deCasa => suRegion == region ? 2.2 : -1,
      Estrategia.campeones => f.rank == 0 ? 2.6 : (f.titleWins > 0 ? 1.8 : (f.rank > 5 ? -0.8 : 0)),
      Estrategia.espectaculo => ((f.kos / max(1, f.wins) - 0.4) * 5).clamp(-1.5, 2.5),
    };

Estrategia estrategiaDeSalida(League l) => switch (l.acronym) {
      'UFA' || 'KSV' => Estrategia.estrellas,
      'PFC' || 'RCH' => Estrategia.campeones,
      'RIZ' || 'BKC' || 'OKT' => Estrategia.espectaculo,
      'ONI' || 'ACL' || 'BCF' => Estrategia.campeones,
      'AFL' || 'LGA' || 'CFF' || 'FUR' || 'WOW' => Estrategia.cantera,
      _ => const [Estrategia.deCasa, Estrategia.cantera, Estrategia.espectaculo, Estrategia.deCasa][l.acronym.codeUnitAt(0) % 4],
    };

/// Si puede quebrar o juntarse con otra sin dejar un hueco en su zona.
bool puedeDesaparecer(League l, bool Function(League) abierta) {
  if (kLigasProtegidas.contains(l.acronym)) return false;
  final String z = zonaDeLaLiga(l.region);
  final int quedan = availableLeagues
      .where((x) => x.acronym != 'IMAF' && x.acronym != 'DWC' && zonaDeLaLiga(x.region) == z && abierta(x))
      .length;
  if (quedan <= (kMinimoPorZona[z] ?? 1)) return false;
  return availableLeagues.where((x) => !abierta(x)).length < kLigasCerradasALaVez;
}

// ── CON PALABRAS ────────────────────────────────────────────────────────────

String nombreDeLaEstrategia(Estrategia e) => switch (e) {
      Estrategia.cantera => 'Cantera',
      Estrategia.estrellas => 'Nombres',
      Estrategia.deCasa => 'Gente de casa',
      Estrategia.campeones => 'Los mejores',
      Estrategia.espectaculo => 'Espectáculo',
    };

String queBusca(Estrategia e) => switch (e) {
      Estrategia.cantera => 'Ficha a chavales antes de que cuesten dinero.',
      Estrategia.estrellas => 'Quiere caras que vendan entradas. Lo demás, luego.',
      Estrategia.deCasa => 'Llena con los de la tierra. Los de fuera vienen a perder.',
      Estrategia.campeones => 'Quiere a los mejores, aunque no los conozca nadie.',
      Estrategia.espectaculo => 'Prefiere una guerra perdida a una decisión aburrida.',
    };

String nombreDelDuenoDeLiga(DuenoDeLiga d) => switch (d) {
      DuenoDeLiga.fundador => 'Quien la fundó',
      DuenoDeLiga.familia => 'Una familia',
      DuenoDeLiga.empresario => 'Un empresario',
      DuenoDeLiga.television => 'Una televisión',
      DuenoDeLiga.fondo => 'Un fondo de inversión',
    };

String nombreDeLaSalud(SaludDeLiga s) => switch (s) {
      SaludDeLiga.sobrada => 'Le sobra',
      SaludDeLiga.bien => 'Va bien',
      SaludDeLiga.justa => 'Va justa',
      SaludDeLiga.enApuros => 'En apuros',
      SaludDeLiga.enLasUltimas => 'En las últimas',
    };

String porQueVaAsi(MotivoDeLiga m) => switch (m) {
      MotivoDeLiga.sinTele => 'se quedó sin tele',
      MotivoDeLiga.nocheCancelada => 'tuvo que devolver las entradas de una noche grande',
      MotivoDeLiga.sinFiguras => 'le faltan nombres arriba',
      MotivoDeLiga.pocoPublico => 'no llena',
      MotivoDeLiga.gastoDeMas => 'gasta más de lo que entra',
      MotivoDeLiga.malDirigida => 'está mal llevada',
      MotivoDeLiga.seLasLlevaron => 'le quitaron a sus figuras',
      MotivoDeLiga.expansion => 'creció más de la cuenta',
      MotivoDeLiga.buenMomento => 'está en su mejor momento',
      MotivoDeLiga.caprichoDelDueno => 'el dueño quiso',
    };

String comoAcabasteis(Salida s) => switch (s) {
      Salida.ninguna => 'Nunca te has ido',
      Salida.porContrato => 'Te fuiste al acabar tu contrato',
      Salida.portazo => 'Te fuiste dando un portazo',
      Salida.teEcharon => 'Te echaron',
      Salida.cerro => 'Cerró contigo dentro',
    };

String comoLlena(double t) => t >= 1.08 ? 'Agota' : t >= 0.96 ? 'Llena' : t >= 0.86 ? 'Con huecos' : 'Medio vacío';

/// Con contrato en vigor.
String comoTeVen(double saldo) => saldo >= 45
    ? 'Eres de la casa. Te preguntan antes de decidir.'
    : saldo >= 15
        ? 'Están contentos contigo.'
        : saldo > -15
            ? 'Cumples y te pagan. Nada más.'
            : saldo > -45
                ? 'Te miran de reojo.'
                : 'Cuentan los días que te quedan.';

String comoTeRecibirian(double saldo) => saldo >= 45
    ? 'Tu foto sigue en la pared.'
    : saldo >= 15
        ? 'Allí te guardan cariño.'
        : saldo > -15
            ? 'Allí eres uno más.'
            : saldo > -45
                ? 'Allí no eres bienvenido.'
                : 'Tu nombre no se dice en voz alta.';
