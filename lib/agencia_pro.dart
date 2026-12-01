// La agencia a fondo (lib/despues.dart lleva la base): de llevar a un par de
// chavales a ser la superagencia que negocia los cinturones.
//
//  · A tus representados les llegan ofertas de pelea de su promotora (o las
//    buscas tú): rival, fecha y bolsa. Puedes pedir más (con riesgo de que la
//    retiren) o aceptarla; la pelea se disputa de verdad cuando llega su mes.
//  · Para el #1-#3, una campaña por el título: si sale, pelea por el cinturón.
//  · Les buscas patrocinadores (te llevas tu parte cada mes), les pagas un
//    campamento de élite (mejoran un poco) o una ronda de medios (seguidores).
//  · Su contrato contigo dura lo que firmasteis; al acabar, renuevan si están
//    contentos (y una estrella pide pagar menos comisión). Si no les mueves,
//    se enfrían, y otras agencias se los llevan.
//  · Ojeadores fijos en el extranjero te mandan una promesa al mes.
//  · Personal: asistentes (más clientes), abogado (mejores bolsas), prensa
//    (más patrocinios). Oficina y sueldos, en sus cuentas.
//  · El nombre de la agencia sube con las victorias y los cinturones de los
//    tuyos.
//
// Sin interfaz (lib/despues_screen.dart; test/agencia_pro_test.dart).
import 'fighter.dart';
import 'world_sim.dart' show nivelDe;

/// Una oferta de pelea para uno de tus representados.
class OfertaDePelea {
  final String cliente;
  final String rival;
  final String liga;
  int bolsa;

  /// Mes (absoluto) de la pelea.
  final int mes;

  final bool titulo;

  /// Veces que ya has pedido más.
  int pedidas;

  /// Cómo se cobra la bolsa: lo negocias al aceptar.
  ClausulaDeBolsa clausula;

  /// El rival también es cliente tuyo: conflicto de intereses.
  bool conflicto;

  OfertaDePelea(this.cliente, this.rival, this.liga, this.bolsa, this.mes,
      {this.titulo = false, this.pedidas = 0, this.clausula = ClausulaDeBolsa.porVictoria, this.conflicto = false});

  Map<String, dynamic> toJson() => {
        'c': cliente,
        'r': rival,
        'l': liga,
        'b': bolsa,
        'm': mes,
        't': titulo,
        'p': pedidas,
        if (clausula != ClausulaDeBolsa.porVictoria) 'k': clausula.name,
        if (conflicto) 'x': true,
      };

  static OfertaDePelea fromJson(Map raw) => OfertaDePelea('${raw['c']}', '${raw['r']}', '${raw['l']}',
      (raw['b'] as num?)?.toInt() ?? 0, (raw['m'] as num?)?.toInt() ?? 0,
      titulo: raw['t'] == true,
      pedidas: (raw['p'] as num?)?.toInt() ?? 0,
      clausula: ClausulaDeBolsa.values.where((c) => c.name == raw['k']).firstOrNull ?? ClausulaDeBolsa.porVictoria,
      conflicto: raw['x'] == true);
}

/// Un patrocinio que le conseguiste a un representado.
class PatrocinioDeCliente {
  final String cliente;
  final String marca;
  final int mensual;
  final int hasta;
  const PatrocinioDeCliente(this.cliente, this.marca, this.mensual, this.hasta);

  Map<String, dynamic> toJson() => {'c': cliente, 'm': marca, 'e': mensual, 'h': hasta};

  static PatrocinioDeCliente fromJson(Map raw) => PatrocinioDeCliente(
      '${raw['c']}', '${raw['m']}', (raw['e'] as num?)?.toInt() ?? 0, (raw['h'] as num?)?.toInt() ?? 0);
}

/// Lo que te llevas de los patrocinios que consigues.
const int kComisionDePatrocinio = 20;

enum PuestoDeAgencia { asistente, abogado, prensa }

String nombreDelPuestoDeAgencia(PuestoDeAgencia p) => switch (p) {
      PuestoDeAgencia.asistente => 'Agente asistente',
      PuestoDeAgencia.abogado => 'Abogado',
      PuestoDeAgencia.prensa => 'Jefe de prensa',
    };

String queHaceElPuestoDeAgencia(PuestoDeAgencia p) => switch (p) {
      PuestoDeAgencia.asistente => 'Tres representados más.',
      PuestoDeAgencia.abogado => 'Pedir más bolsa sale mejor y las retiran menos.',
      PuestoDeAgencia.prensa => 'Más patrocinios y más ofertas para los tuyos.',
    };

int sueldoDelPuestoDeAgencia(PuestoDeAgencia p) => switch (p) {
      PuestoDeAgencia.asistente => 2000,
      PuestoDeAgencia.abogado => 2500,
      PuestoDeAgencia.prensa => 1800,
    };

/// La oficina de la agencia, cada mes.
const int kOficinaDeAgencia = 600;

/// Un ojeador fijo en un destino, cada mes.
const int kSueldoDeOjeador = 1200;

/// Meses de un contrato de representación.
const int kMesesDeRepresentacion = 24;

/// Lo que vale en el mercado un peleador: bolsa, seguidores y ranking.
int valorDeMercado(Fighter f) {
  final double nivel = nivelDe(f);
  final double porNivel = (nivel - 50).clamp(0, 50) * (nivel - 50).clamp(0, 50) * 120;
  final double porSeguidores = f.socialMediaFollowers / 5;
  final double porPuesto = f.rank == 0 ? 150000 : (f.rank >= 1 && f.rank <= 5 ? 60000 : (f.rank <= 15 ? 15000 : 0));
  return (((porNivel + porSeguidores + porPuesto + f.wins * 1500) / 1000).round() * 1000).toInt();
}

/// El nombre de tu agencia, según su fama.
String categoriaDeAgencia(int fama) => fama >= 85
    ? 'Superagencia'
    : fama >= 65
        ? 'Agencia internacional'
        : fama >= 40
            ? 'Agencia nacional'
            : fama >= 20
                ? 'Agencia regional'
                : 'Agencia boutique';

/// Las marcas que patrocinan a peleadores.
const List<String> kMarcasDePeleadores = [
  'Kimura Wear', 'Guante Rojo', 'Voltio', 'Rayo Drink', 'Octo Sport', 'Proteína Max', 'Barbería Norte',
  'Gimnasios Titán', 'Suplementos Forja', 'Relojes Lince',
];

// ── EL OFICIO DE AGENTE A FONDO ─────────────────────────────────────────────
//
// Aviso del jugador: "el agente y el entrenador tienen que ser diferentes
// porque hacen cosas diferentes". Un agente no entrena: negocia (la cláusula
// de cada bolsa), cuida la relación con cada promotora, traza el plan de
// carrera de cada cliente, decide un cambio de categoría, monta una provocación
// en redes, apaga las crisis de imagen, vende la imagen (línea de ropa),
// gestiona los conflictos de intereses entre sus clientes, adelanta dinero y
// se pelea con los visados.

/// Cómo se cobra una bolsa.
enum ClausulaDeBolsa { porVictoria, porFinalizacion, fija }

String nombreDeLaClausula(ClausulaDeBolsa c) => switch (c) {
      ClausulaDeBolsa.porVictoria => 'Doble si gana',
      ClausulaDeBolsa.porFinalizacion => 'Prima por finalizar',
      ClausulaDeBolsa.fija => 'Bolsa fija',
    };

String descripcionDeLaClausula(ClausulaDeBolsa c) => switch (c) {
      ClausulaDeBolsa.porVictoria => 'Lo de siempre: el doble si gana.',
      ClausulaDeBolsa.porFinalizacion => 'Ganando por KO o sumisión, casi dos veces y media; a los puntos, algo más de lo normal; perdiendo, menos.',
      ClausulaDeBolsa.fija => 'Un 45% más pase lo que pase: lo seguro.',
    };

/// Lo que cobra el cliente de una bolsa [bolsa] según la cláusula.
int bolsaSegunClausula(int bolsa, ClausulaDeBolsa c, {required bool gano, required bool finalizo}) {
  final double k = switch (c) {
    ClausulaDeBolsa.porVictoria => gano ? 2.0 : 1.0,
    ClausulaDeBolsa.porFinalizacion => gano ? (finalizo ? 2.4 : 1.6) : 0.9,
    ClausulaDeBolsa.fija => 1.45,
  };
  return (bolsa * k).round();
}

/// El plan de carrera de cada cliente.
enum PlanDeCarrera { titulo, dinero, rodaje }

String nombreDelPlanDeCarrera(PlanDeCarrera p) => switch (p) {
      PlanDeCarrera.titulo => 'A por el título',
      PlanDeCarrera.dinero => 'Hacer caja',
      PlanDeCarrera.rodaje => 'Rodaje',
    };

String descripcionDelPlanDeCarrera(PlanDeCarrera p) => switch (p) {
      PlanDeCarrera.titulo => 'Rivales de más arriba: se sube rápido o se cae.',
      PlanDeCarrera.dinero => 'Las bolsas mejores, aunque no acerquen al cinturón.',
      PlanDeCarrera.rodaje => 'Rivales a su alcance para ganar experiencia sin riesgos.',
    };

/// Cuántos puestos más arriba (negativo) o más abajo se busca al rival.
int desplazamientoPorPlan(PlanDeCarrera p) => switch (p) {
      PlanDeCarrera.titulo => -3,
      PlanDeCarrera.dinero => 0,
      PlanDeCarrera.rodaje => 3,
    };

/// Lo que multiplica el plan la bolsa que se ofrece.
double bolsaPorPlan(PlanDeCarrera p) => switch (p) {
      PlanDeCarrera.titulo => 1.0,
      PlanDeCarrera.dinero => 1.2,
      PlanDeCarrera.rodaje => 0.85,
    };

/// La relación con cada promotora, 0-100, empieza en 50.
const int kRelacionInicial = 50;

/// Lo que multiplica la relación las bolsas que te ofrecen: de ×0,8 a ×1,2.
double bolsaPorRelacion(int relacion) => 1 + (relacion.clamp(0, 100) - 50) / 250;

/// Las crisis de imagen de un cliente.
enum TipoDeCrisis { bar, redes, entrevista }

String nombreDeLaCrisis(TipoDeCrisis t) => switch (t) {
      TipoDeCrisis.bar => 'Pelea en un bar',
      TipoDeCrisis.redes => 'Polémica en redes',
      TipoDeCrisis.entrevista => 'Entrevista desafortunada',
    };

class CrisisDeCliente {
  final String cliente;
  final TipoDeCrisis tipo;
  final int mes;

  const CrisisDeCliente(this.cliente, this.tipo, this.mes);

  Map<String, dynamic> toJson() => {'c': cliente, 't': tipo.name, 'm': mes};

  static CrisisDeCliente? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final TipoDeCrisis? t = TipoDeCrisis.values.where((x) => x.name == raw['t']).firstOrNull;
    if (t == null) return null;
    return CrisisDeCliente('${raw['c']}', t, (raw['m'] as num?)?.toInt() ?? 0);
  }
}

enum RespuestaACrisis { comunicado, abogado, silencio }

String nombreDeLaRespuesta(RespuestaACrisis r) => switch (r) {
      RespuestaACrisis.comunicado => 'Comunicado y disculpa',
      RespuestaACrisis.abogado => 'Abogado',
      RespuestaACrisis.silencio => 'Silencio',
    };

const int kCosteDelComunicado = 2000;
const int kCosteDelAbogadoDeCrisis = 5000;

/// Probabilidad al mes de que un cliente se meta en un lío.
const double kProbDeCrisis = 0.015;

/// Seguidores que hacen falta para sacar una línea de ropa, lo que cuesta y
/// la parte de la agencia.
const int kSeguidoresParaRopa = 150000;
const int kCosteDeLaLineaDeRopa = 10000;
const int kParteDeLaRopa = 30;

/// Lo que vende al mes una línea de ropa de alguien con [seguidores].
int ventasDeRopa(int seguidores) => (seguidores / 1000 * 12).round();

/// El adelanto de bolsa que puedes dar a un cliente.
const int kAdelantoDeBolsa = 5000;

/// Probabilidad de que un visado no llegue a tiempo para una pelea fuera, sin
/// asistente.
const double kProbDeVisadoFallido = 0.15;

/// Meses entre dos cambios de categoría de un cliente.
const int kMesesEntreCambiosDePeso = 12;

// ── CINCO MÁS: CONTACTOS, AGENCIA LIBRE, REDES, EXHIBICIONES Y FISCALIDAD ──
//
// Aviso del jugador: "cinco nuevas para cada modo". El agente cena con los
// matchmakers, abre la agencia libre de un cliente a las pujas, le pone
// community manager, le consigue exhibiciones de grappling (dinero sin tocar
// el récord) y contrata un asesor fiscal que les deja más dinero a todos.

/// La cena con el matchmaker de una promotora: lo que cuesta, lo que sube la
/// relación y cada cuánto.
const int kCosteDeLaCena = 1500;
const int kRelacionPorCena = 8;
const int kMesesEntreCenas = 2;

/// Una puja de otra promotora por un cliente en la agencia libre.
class PujaPorCliente {
  final String liga;
  final int prima;
  const PujaPorCliente(this.liga, this.prima);

  Map<String, dynamic> toJson() => {'l': liga, 'p': prima};

  static PujaPorCliente fromJson(Map raw) => PujaPorCliente('${raw['l']}', (raw['p'] as num?)?.toInt() ?? 0);
}

/// Meses entre dos agencias libres de un mismo cliente.
const int kMesesEntreAgenciasLibres = 12;

/// La prima de fichaje que ofrece una promotora de [prestigio] por alguien
/// de [valor].
int primaDeFichaje(int valor, int prestigio) => ((valor * 0.2 * (0.6 + prestigio / 100)) / 50).round() * 50;

/// El community manager de un cliente: lo que cuesta al mes y lo que crece.
const int kSueldoDelCommunity = 800;
const double kCrecimientoPorCommunity = 0.04;

/// Una exhibición (grappling, una noche aparte): bolsa y sin récord.
class Exhibicion {
  final String cliente;
  final int bolsa;
  final int mes;
  const Exhibicion(this.cliente, this.bolsa, this.mes);

  Map<String, dynamic> toJson() => {'c': cliente, 'b': bolsa, 'm': mes};

  static Exhibicion fromJson(Map raw) =>
      Exhibicion('${raw['c']}', (raw['b'] as num?)?.toInt() ?? 0, (raw['m'] as num?)?.toInt() ?? 0);
}

/// Seguidores a partir de los que llegan exhibiciones, y la bolsa que pagan.
const int kSeguidoresParaExhibicion = 100000;
int bolsaDeExhibicion(int seguidores) => (5000 + seguidores / 40).round().clamp(5000, 40000);

/// El asesor fiscal: sueldo al mes.
const int kSueldoDelAsesorFiscal = 1500;
