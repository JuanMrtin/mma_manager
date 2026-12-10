// Veinte más de realismo, cinco por oficio. Aviso del jugador: "dime 5 cosas
// que añadir para dar realismo a cada modo" y, de la lista, "haz todos menos
// el 3: que te castiguen si fallas mucho pero que no te rescindan salvo un
// caso extremo, que no des 4 o 5 veces".
//
//  · Peleador: envergadura, estatura y guardia; pelear lesionado a
//    escondidas; el peso con memoria (castigos que suben y rescisión solo al
//    quinto peso fallado con la misma promotora); la ropa obligatoria de las
//    grandes; y el idioma al pelear fuera.
//  · Entrenador: dos de tu establo en el mismo peso; el circuito amateur;
//    las becas; el patrocinador del gimnasio; y los visados de los de fuera.
//  · Promotor: la asociación de peleadores; la piratería del PPV; el ranking
//    oficial votado por periodistas; la estelar que se cae; y el acuerdo de
//    ropa con una marca.
//  · Agente: agencias rivales que tientan a tus clientes (y tú a los suyos);
//    la licencia de agente por país; la ley de protección del peleador; tu
//    agenda; y la retirada de cada cliente.
//
// Sin interfaz: `Manager` lo engancha (sección "VEINTE MÁS DE REALISMO") y las
// apps de cada oficio lo enseñan. Pruebas: test/realismo_test.dart.
import 'dart:math';

import 'fighter.dart';

// ── PELEADOR: ENVERGADURA, ESTATURA Y GUARDIA ───────────────────────────────

/// La semilla de un peleador: sale de su nombre de siempre, así que es la
/// misma en todas las partidas y no hace falta guardarla.
int _semilla(Fighter f) {
  int h = 17;
  for (final int c in (f.nombreOriginal ?? f.name).trim().toLowerCase().codeUnits) {
    h = (h * 37 + c) & 0x3fffffff;
  }
  return h;
}

/// La estatura media de cada categoría, en centímetros.
int estaturaMediaDe(String peso) {
  final String p = peso.toLowerCase();
  if (p.contains('heavy') && !p.contains('light')) return 192;
  if (p.contains('light heavy')) return 188;
  if (p.contains('middle')) return 185;
  if (p.contains('welter')) return 181;
  if (p.contains('feather')) return 174;
  if (p.contains('bantam')) return 171;
  if (p.contains('fly')) return 167;
  if (p.contains('straw')) return 163;
  return 177; // ligero
}

/// Lo que mide de alto, en centímetros.
int estaturaDe(Fighter f) => f.estaturaCm ?? estaturaMediaDe(f.weightClass) + (_semilla(f) % 13) - 6;

/// Lo normal en cada categoría, para no pelearse con la báscula: cuatro
/// centímetros arriba o abajo de la media.
const int kRangoDeEstatura = 4;

/// Lo que se puede elegir al crear el peleador: catorce arriba o abajo.
const int kEstaturaExtrema = 8;

/// El músculo que lleva encima quien mide [estatura] en [peso], frente al
/// típico de la categoría: cada centímetro, un 1,2%. Más alto, más kilos que
/// cortar y más campamento; más bajo, corte fácil y menos alcance.
double factorDeEstatura(int estatura, String peso) =>
    (1 + (estatura - estaturaMediaDe(peso)) * 0.004).clamp(0.968, 1.032);

/// Los avances de campamento de más que necesita quien es alto para su peso:
/// más kilos que bajar, campamentos más largos y menos peleas al año. Uno por
/// cada centímetro pasado de lo normal (unos dos días).
int campamentoExtraPorEstatura(int estatura, String peso) =>
    (estatura - estaturaMediaDe(peso) - kRangoDeEstatura).clamp(0, kEstaturaExtrema);

/// Su envergadura: de brazo a brazo, en centímetros. Casi siempre algo más que
/// la estatura; algunos, mucho más.
int envergaduraDe(Fighter f) => estaturaDe(f) + ((_semilla(f) ~/ 13) % 14) - 3;

/// Zurdo: uno de cada cinco.
bool esZurdo(Fighter f) => (_semilla(f) ~/ 211) % 5 == 0;

String guardiaDe(Fighter f) => esZurdo(f) ? 'Zurdo' : 'Diestro';

/// Lo que da la envergadura en el golpeo, en puntos: cada cuatro centímetros
/// más que el rival, uno (hasta tres).
int ventajaDeAlcance(Fighter yo, Fighter rival) =>
    ((envergaduraDe(yo) - envergaduraDe(rival)) / 4).round().clamp(-3, 3);

/// Lo que da la guardia: un zurdo incomoda a un diestro, que no está
/// acostumbrado (al revés, poco: los zurdos ven diestros todos los días).
int ventajaDeGuardia(Fighter yo, Fighter rival) {
  if (esZurdo(yo) == esZurdo(rival)) return 0;
  return esZurdo(yo) ? 2 : -1;
}

/// Lo mismo para las peleas del mundo, en puntos de nivel a favor de [a].
double alcanceYGuardiaEnElMundo(Fighter a, Fighter b) {
  double d = (envergaduraDe(a) - envergaduraDe(b)) / 10 * 0.15;
  if (esZurdo(a) != esZurdo(b)) d += esZurdo(a) ? 0.2 : -0.2;
  return d;
}

// ── PELEADOR: PELEAR LESIONADO A ESCONDIDAS ─────────────────────────────────

/// Hasta cuántos avances de baja se puede esconder una lesión: más, y no se
/// sostiene en pie.
const int kBajaQueSeEsconde = 6;

/// Probabilidad de que el médico de la comisión lo vea en la revisión.
const double kProbDeQueLoVeanEnLaRevision = 0.25;

/// Lo que se pierde pelear tocado: puntos de striking, cardio y barbilla.
int castigoPorPelearTocado(int baja) => (2 + baja).clamp(3, 8);

/// Probabilidad de que la lesión empeore en la jaula.
double probDeQueEmpeore(int baja) => (0.25 + baja * 0.05).clamp(0.25, 0.6);

// ── PELEADOR: EL PESO CON MEMORIA ───────────────────────────────────────────

/// Pesos fallados con la misma promotora a partir de los que rescinde: solo
/// en un caso extremo.
const int kFallosParaRescindir = 5;

/// La multa extra que pone la promotora, en % de la bolsa, según los pesos
/// fallados con ella: el primero y el segundo, lo de siempre; luego sube.
int multaExtraPorReincidir(int fallosConLaPromotora) => switch (fallosConLaPromotora) {
      <= 2 => 0,
      3 => 15,
      _ => 25,
    };

/// Lo que dice la promotora tras cada peso fallado.
String avisoDeLaPromotora(int fallos, String siglas) => switch (fallos) {
      1 => '',
      2 => 'La $siglas toma nota: es tu segundo peso fallado con ella.',
      3 => 'Tercer peso fallado con la $siglas: multa extra del 15% y te quedas sin pelea por el título hasta '
          'que des el peso dos veces seguidas.',
      4 => 'Cuarto peso fallado con la $siglas: último aviso. Multa extra del 25%; al próximo, rescinden.',
      _ => 'Quinto peso fallado con la $siglas: rescinde tu contrato.',
    };

/// Pesajes buenos seguidos que hacen falta para que te vuelvan a dar el título.
const int kPesosBuenosParaElTitulo = 2;

// ── PELEADOR: LA ROPA OBLIGATORIA DE LAS GRANDES ────────────────────────────

/// Las promotoras que te visten con su marca.
const Set<String> kLigasConRopaOficial = {'UFA', 'PFC'};

/// Lo que pagan tus patrocinadores cuando no salen en la jaula.
const double kMarcasConRopaOficial = 0.75;

/// Lo que paga la promotora por vestir su ropa en cada pelea, según las peleas
/// que llevas con ella. El campeón cobra el escalón más alto.
int pagoPorVestimenta(int peleasEnLaLiga, {bool campeon = false, String liga = 'UFA'}) {
  final int base = campeon
      ? 40000
      : switch (peleasEnLaLiga) {
          <= 3 => 4000,
          <= 5 => 5000,
          <= 10 => 10000,
          <= 15 => 15000,
          <= 20 => 20000,
          _ => 30000,
        };
  return liga == 'UFA' ? base : (base * 0.4 / 50).round() * 50;
}

// ── PELEADOR: EL IDIOMA AL PELEAR FUERA ─────────────────────────────────────

const String kIngles = 'Inglés';
const String kPortugues = 'Portugués';
const String kEspanol = 'Español';

/// El idioma de un país.
String idiomaDe(String pais) => switch (pais) {
      'EE.UU.' || 'Reino Unido' || 'Irlanda' || 'Canadá' || 'Australia' || 'Nueva Zelanda' => kIngles,
      'Brasil' || 'Portugal' => kPortugues,
      'España' || 'México' || 'Argentina' || 'Colombia' || 'Chile' || 'Perú' || 'Venezuela' || 'Cuba' => kEspanol,
      _ => '',
    };

/// Lo que cuesta al mes la academia de idiomas.
const int kCosteDeLasClases = 180;

/// Lo que se avanza cada mes, de 0 a 100 (más con carisma).
int avanceDelIdioma(int carisma) => (10 + carisma ~/ 12).clamp(10, 18);

/// El traductor de una pelea fuera, si no hablas su idioma.
const int kCosteDelTraductor = 400;

/// Lo que cambian los seguidores ganados en una pelea fuera según hables o no
/// su idioma: las entrevistas llegan, o se pierden en la traducción.
double seguidoresPorIdioma({required bool hablas}) => hablas ? 1.25 : 0.8;

// ── ENTRENADOR: DOS DE TU ESTABLO EN EL MISMO PESO ──────────────────────────

/// Una promotora quiere enfrentar a dos de tu establo.
class CruceEnElEstablo {
  final String a, b;
  final String liga;
  final int mes;
  const CruceEnElEstablo(this.a, this.b, this.liga, this.mes);

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 'l': liga, 'm': mes};

  static CruceEnElEstablo? fromJson(Object? raw) {
    if (raw is! Map || raw['a'] is! String || raw['b'] is! String) return null;
    return CruceEnElEstablo(raw['a'] as String, raw['b'] as String, '${raw['l']}', (raw['m'] as num?)?.toInt() ?? 0);
  }
}

/// Cómo respondes al cruce.
enum RespuestaAlCruce { aceptar, cambiarDePeso, negarte }

/// Lo que baja la química del vestuario si se pelean entre ellos.
const int kQuimicaPorCruce = 12;

// ── ENTRENADOR: EL CIRCUITO AMATEUR ─────────────────────────────────────────

/// Lo que cuesta inscribir a alguien en un torneo amateur.
const int kInscripcionAmateur = 250;

/// El palmarés amateur de alguien de tu establo.
class PalmaresAmateur {
  int victorias, derrotas, oros, platas, bronces;
  PalmaresAmateur({this.victorias = 0, this.derrotas = 0, this.oros = 0, this.platas = 0, this.bronces = 0});

  int get medallas => oros + platas + bronces;

  /// El crédito que le da ante las promotoras: cada oro vale más que una plata.
  int get credito => oros * 3 + platas * 2 + bronces;

  String get texto => '$victorias-$derrotas amateur'
      '${medallas > 0 ? ' · ${[if (oros > 0) '$oros oro', if (platas > 0) '$platas plata', if (bronces > 0) '$bronces bronce'].join(', ')}' : ''}';

  Map<String, dynamic> toJson() => {'v': victorias, 'd': derrotas, 'o': oros, 'p': platas, 'b': bronces};

  static PalmaresAmateur fromJson(Object? raw) {
    if (raw is! Map) return PalmaresAmateur();
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return PalmaresAmateur(victorias: i('v'), derrotas: i('d'), oros: i('o'), platas: i('p'), bronces: i('b'));
  }
}

/// Quién puede ir al circuito amateur: sin peleas como profesional.
bool puedeIrAlAmateur(Fighter f) => f.wins + f.losses + f.draws == 0;

/// Un torneo amateur de cuatro rondas: hasta dónde llega según su nivel.
/// Devuelve las victorias (0-4): 4 es oro, 3 plata, 2 bronce.
int rondasGanadasEnElAmateur(double nivel, Random r) {
  int ganadas = 0;
  for (int ronda = 0; ronda < 4; ronda++) {
    // Cada ronda el rival es mejor.
    final double p = (0.5 + (nivel - 52 - ronda * 3) / 30).clamp(0.12, 0.9);
    if (r.nextDouble() >= p) break;
    ganadas++;
  }
  return ganadas;
}

// ── ENTRENADOR: LAS BECAS ───────────────────────────────────────────────────

/// Lo que te cuesta al mes cada becado (comida, viajes, material).
const int kCosteDeUnaBeca = 300;

/// Becas que puedes dar a la vez.
const int kBecasMaximas = 3;

/// Socios que te trae cada becado que triunfa (top 15 o campeón).
int sociosPorBecado({required bool campeon}) => campeon ? 40 : 12;

// ── ENTRENADOR: EL PATROCINADOR DEL GIMNASIO ────────────────────────────────

const List<String> kMarcasDeGimnasio = ['Forja Fightwear', 'Nocaut Nutrition', 'Titán Gear', 'Brava Sport'];

/// Lo que paga al mes una marca por tu gimnasio, según tu nivel y tus
/// campeones.
int pagoDelPatrocinadorDelGimnasio(int nivel, int campeones) => ((400 + nivel * 250 + campeones * 600) / 50).round() * 50;

/// Nivel de entrenador desde el que una marca se interesa.
const int kNivelParaPatrocinio = 2;

/// Lo que se mueve su contento con cada pelea de los tuyos.
int contentoDelPatrocinador({required bool gana, required bool titulo}) => gana ? (titulo ? 10 : 4) : -6;

/// Por debajo de esto, la marca se va.
const int kContentoParaIrse = 25;

// ── ENTRENADOR: LOS VISADOS DE LOS DE FUERA ─────────────────────────────────

/// Meses que tarda un visado deportivo, sin gestor y con él.
int mesesDelVisado({required bool gestor}) => gestor ? 1 : 3;

/// Lo que cuesta el gestor de extranjería.
const int kCosteDelGestor = 900;

/// Lo que se entrena sin el visado, por los viajes y los permisos.
const double kEntrenoSinVisado = 0.5;

/// Entre estos no hace falta visado.
const Set<String> kUnionEuropea = {
  'España', 'Portugal', 'Francia', 'Italia', 'Alemania', 'Irlanda', 'Países Bajos', 'Bélgica', 'Polonia',
  'Suecia', 'Austria', 'Chequia', 'Croacia', 'Rumanía', 'Grecia', 'Dinamarca', 'Finlandia', 'Lituania',
  'Letonia', 'Estonia', 'Eslovaquia', 'Eslovenia', 'Hungría', 'Bulgaria', 'Luxemburgo', 'Malta', 'Chipre',
};

/// Si alguien de [desde] necesita visado para entrenar en [en].
bool necesitaVisado(String desde, String en) =>
    desde.isNotEmpty && desde != en && !(kUnionEuropea.contains(desde) && kUnionEuropea.contains(en));

// ── PROMOTOR: LA ASOCIACIÓN DE PELEADORES ───────────────────────────────────

/// Plantilla y prestigio a partir de los que se organizan.
const int kPlantillaParaAsociacion = 8;
const int kPrestigioParaAsociacion = 25;

/// Cómo respondes a lo que pide la asociación.
enum RespuestaALaAsociacion { aceptar, negociar, ignorar }

/// Lo que suben las bolsas al aceptar (en %) y al negociar.
int subidaPorAsociacion(RespuestaALaAsociacion r) => switch (r) {
      RespuestaALaAsociacion.aceptar => 8,
      RespuestaALaAsociacion.negociar => 4,
      RespuestaALaAsociacion.ignorar => 0,
    };

/// Probabilidad, en huelga, de que una pelea se caiga porque uno se niega.
const double kProbDeNegarseEnHuelga = 0.22;

/// Meses de huelga si los ignoras.
const int kMesesDeHuelga = 2;

// ── PROMOTOR: LA PIRATERÍA DEL PPV ──────────────────────────────────────────

/// Lo que se come la piratería de las compras: menos con el servicio que la
/// persigue.
double perdidaPorPirateria({required bool servicio}) => servicio ? 0.06 : 0.2;

/// Lo que cuesta al mes el servicio contra la piratería.
const int kCosteAntipirateria = 2500;

// ── PROMOTOR: EL RANKING OFICIAL VOTADO POR PERIODISTAS ─────────────────────

/// La credibilidad de tu ranking con la que empieza una promotora.
const int kCredibilidadInicial = 60;

/// Lo que se pierde dando el título a quien no es el número uno (o dos).
const int kCredibilidadPorSaltarse = 12;

/// Lo que pesa la credibilidad en la demanda: de ×0,9 (nadie se lo cree) a
/// ×1,1.
double demandaPorCredibilidad(int c) => 0.9 + c.clamp(0, 100) / 500;

/// La puntuación de un peleador para el ranking que votan los periodistas:
/// nivel, racha y victorias.
double puntosParaElRanking(Fighter f, int racha) => f.mediaGeneral + racha * 3 + min(f.wins, 20) * 0.5;

// ── PROMOTOR: LA ESTELAR QUE SE CAE ─────────────────────────────────────────

/// La estelar tiene más presión: se cae más que las demás.
const double kBajaDeLaEstelar = 1.6;

/// Lo que la cadena rebaja si cambia la estelar, y las entradas que se
/// devuelven.
const double kTeleSinEstelar = 0.7;
const double kDevolucionesSinEstelar = 0.12;

// ── PROMOTOR: EL ACUERDO DE ROPA CON UNA MARCA ──────────────────────────────

/// Prestigio desde el que una marca quiere vestir a tu plantilla.
const int kPrestigioParaRopa = 30;

/// Lo que paga al mes.
int pagoDelAcuerdoDeRopa(int prestigio, int plantilla) => ((prestigio * 120 + plantilla * 150) / 50).round() * 50;

/// Lo que baja cada mes el ánimo de los de arriba, que pierden sus marcas.
const int kAnimoPorRopa = 2;

// ── AGENTE: LAS AGENCIAS RIVALES ────────────────────────────────────────────

const List<String> kAgenciasRivales = [
  'Apex Fight Group',
  'Vértice Management',
  'Iron Mind Agency',
  'Norte Fight Management',
  'Cumbre Sports',
];

/// La agencia que lleva a alguien que no es tuyo: siempre la misma.
String agenciaRivalDe(Fighter f) => kAgenciasRivales[_semilla(f) % kAgenciasRivales.length];

/// Otra agencia tienta a uno de tus clientes.
class Tentacion {
  final String cliente;
  final String agencia;
  final int mes;
  const Tentacion(this.cliente, this.agencia, this.mes);

  Map<String, dynamic> toJson() => {'c': cliente, 'a': agencia, 'm': mes};

  static Tentacion? fromJson(Object? raw) {
    if (raw is! Map || raw['c'] is! String) return null;
    return Tentacion(raw['c'] as String, '${raw['a']}', (raw['m'] as num?)?.toInt() ?? 0);
  }
}

/// Cómo respondes a una agencia que tienta a tu cliente.
enum RespuestaATentacion { atencion, rebajarComision, ignorar }

/// Lo que cuesta tener un detalle con el cliente (cena, regalo).
const int kCosteDelDetalle = 1500;

/// Probabilidad al mes de que otra agencia tiente a alguien, según lo
/// contento que esté.
double probDeTentacion(int satisfaccion) => satisfaccion >= 70 ? 0.02 : (satisfaccion >= 50 ? 0.06 : 0.14);

/// Probabilidad de que se vaya si ignoras la tentación.
double probDeIrseSiIgnoras(int satisfaccion) => (0.75 - satisfaccion / 150).clamp(0.15, 0.7);

/// Lo que cuesta tentar a alguien de otra agencia.
const int kCosteDeTentar = 3000;

/// Probabilidad de que te salga tentar a alguien: tu fama contra lo que pide.
double probDeTentarBien(int fama, int pide) => (0.35 + (fama - pide) / 100).clamp(0.05, 0.75);

// ── AGENTE: LA LICENCIA POR PAÍS ────────────────────────────────────────────

/// Los países que piden licencia de agente, lo que cuesta el examen y la
/// cuota al año.
const Map<String, (int, int)> kLicenciasDeAgente = {
  'EE.UU.': (4000, 1200),
  'Brasil': (1500, 500),
  'Reino Unido': (2000, 600),
};

/// Lo que se lleva el agente de allí que intermedia si no tienes licencia.
const double kParteDelIntermediario = 0.35;

// ── AGENTE: LA LEY DE PROTECCIÓN DEL PELEADOR ───────────────────────────────

/// Los países con ley de protección, y el tope de comisión que marca.
const Map<String, int> kTopeDeComision = {'EE.UU.': 20, 'Reino Unido': 20};

/// Con la bolsa pública, el cliente ve lo que ganó la promotora: si su bolsa
/// está por debajo de lo que cobra la gente de su puesto, se enfada; si está
/// por encima, te lo agradece.
int satisfaccionPorTransparencia(int bolsa, int bolsaDeSuPuesto) {
  if (bolsaDeSuPuesto <= 0) return 0;
  final double k = bolsa / bolsaDeSuPuesto;
  return k >= 1.15 ? 3 : (k < 0.85 ? -4 : 0);
}

// ── AGENTE: TU AGENDA ───────────────────────────────────────────────────────

/// Lo que cuesta ir a la semana de pelea de un cliente.
const int kCosteDeAcompanar = 1200;

/// Lo que sube su ánimo que vayas, y su rendimiento en la jaula.
const int kSatisfaccionPorAcompanar = 6;
const double kVentajaPorAcompanar = 0.25;

/// Lo que baja si faltas a su noche grande (por el título).
const int kSatisfaccionPorFaltar = 8;

// ── AGENTE: LA RETIRADA DEL CLIENTE ─────────────────────────────────────────

/// Lo que cuesta al mes el plan de retirada (asesor, ahorro, cursos).
const int kCosteDelPlanDeRetirada = 250;

/// Lo que suma o resta a tu fama cómo acaba un cliente al retirarse.
int famaPorLaRetirada({required bool conPlan}) => conPlan ? 3 : -2;

/// Probabilidad de acabar sin nada sin plan, según lo que ganó.
double probDeAcabarSinNada(int valor) => valor > 200000 ? 0.35 : 0.2;
