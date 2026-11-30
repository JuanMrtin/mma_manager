// La promotora a fondo (lib/despues.dart lleva la base): de pabellón de barrio
// a hacerle sombra a la UFA.
//
//  · Ciudades y países: cada sede tiene su aforo, su precio de entrada, su
//    coste, la tasa de su comisión atlética y, en algunas (Abu Dabi, Riad), un
//    gobierno que paga por acoger el evento. Fuera de casa se pagan vuelos y
//    hoteles; los peleadores de allí venden más entradas. La primera vez en un
//    país hay que sacar la licencia.
//  · Los peleadores firman contratos de varias peleas (bolsa y victoria);
//    al acabar piden renovar, más si ganan o tienen el cinturón. Se negocia: o
//    lo hace tu abogado. Un contrato en vigor no se rompe gratis: si una liga
//    grande quiere a tu campeón, paga la rescisión.
//  · El interés de un peleador en firmar depende de tu prestigio, de tu fama,
//    del dinero que pongas y de si pelearía en casa: pagando más se ficha mejor.
//  · La tele, el PPV y los patrocinadores llegan con el nombre; el personal
//    (marketing, abogado, médico, ojeador) cuesta y rinde; el banco presta.
//  · Las series de aspirantes: veladas baratas de promesas sin contrato que se
//    juegan uno en tu plantilla.
//  · El prestigio llega a 100: puedes superar a la UFA.
//
// Sin interfaz (lib/despues_screen.dart; test/promotora_pro_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'world_sim.dart' show nivelDe;

// ── SEDES ─────────────────────────────────────────────────────────────────

class Ciudad {
  final String ciudad;
  final String pais;

  /// Lo que cuesta todo allí (alquiler, producción, hoteles), sobre 1.
  final double coste;

  /// Lo que se paga por una entrada allí, sobre 1.
  final double precio;

  /// La comisión atlética se queda este tanto por ciento de la taquilla.
  final int tasa;

  /// Lo que paga el gobierno por acoger un evento, si tienes nombre.
  final int canon;

  /// Prestigio para que te dejen montar allí.
  final int prestigioMinimo;

  /// Cuánto tira el MMA allí, sobre 1.
  final double aficion;

  const Ciudad(this.ciudad, this.pais,
      {this.coste = 1.0, this.precio = 1.0, this.tasa = 5, this.canon = 0, this.prestigioMinimo = 0, this.aficion = 1.0});

  String get nombre => '$ciudad ($pais)';
}

const List<Ciudad> kCiudades = [
  Ciudad('Madrid', 'España', aficion: 1.0),
  Ciudad('Barcelona', 'España', coste: 1.05, precio: 1.05, aficion: 0.95),
  Ciudad('Valencia', 'España', coste: 0.9, precio: 0.95, aficion: 1.05),
  Ciudad('Sevilla', 'España', coste: 0.85, precio: 0.9, aficion: 0.95),
  Ciudad('Lisboa', 'Portugal', coste: 0.85, precio: 0.85, tasa: 4, prestigioMinimo: 10, aficion: 0.9),
  Ciudad('París', 'Francia', coste: 1.3, precio: 1.3, tasa: 6, prestigioMinimo: 20, aficion: 1.2),
  Ciudad('Londres', 'Reino Unido', coste: 1.4, precio: 1.4, tasa: 6, prestigioMinimo: 25, aficion: 1.25),
  Ciudad('Varsovia', 'Polonia', coste: 0.9, precio: 1.0, tasa: 4, prestigioMinimo: 20, aficion: 1.35),
  Ciudad('Praga', 'Chequia', coste: 0.9, precio: 1.0, tasa: 4, prestigioMinimo: 20, aficion: 1.3),
  Ciudad('Dublín', 'Irlanda', coste: 1.2, precio: 1.2, tasa: 5, prestigioMinimo: 25, aficion: 1.3),
  Ciudad('Río de Janeiro', 'Brasil', coste: 0.8, precio: 0.7, tasa: 6, prestigioMinimo: 30, aficion: 1.4),
  Ciudad('Ciudad de México', 'México', coste: 0.85, precio: 0.8, tasa: 6, prestigioMinimo: 30, aficion: 1.2),
  Ciudad('Las Vegas', 'EE.UU.', coste: 1.6, precio: 1.8, tasa: 8, prestigioMinimo: 50, aficion: 1.4),
  Ciudad('Nueva York', 'EE.UU.', coste: 1.8, precio: 2.0, tasa: 8, prestigioMinimo: 60, aficion: 1.35),
  Ciudad('Abu Dabi', 'Emiratos', coste: 1.3, precio: 1.2, tasa: 0, canon: 400000, prestigioMinimo: 55, aficion: 0.9),
  Ciudad('Riad', 'Arabia Saudí', coste: 1.3, precio: 1.1, tasa: 0, canon: 600000, prestigioMinimo: 65, aficion: 0.8),
  Ciudad('Tokio', 'Japón', coste: 1.5, precio: 1.6, tasa: 5, prestigioMinimo: 55, aficion: 1.2),
];

/// Tu país de casa: el de la primera sede (o el tuyo).
const String kPaisDeCasaPorDefecto = 'España';

/// La licencia para organizar en un país nuevo.
int licenciaDePais(Ciudad s) => (8000 * s.coste).round();

/// Vuelos y hotel de un peleador que pelea fuera de su país.
int viajeDePeleador(Ciudad s) => (900 * s.coste).round();

/// El canon solo se paga a una promotora con nombre.
int canonDeLaSede(Ciudad s, int prestigio) => prestigio >= s.prestigioMinimo + 10 ? s.canon : 0;

// ── LOS RECINTOS, CON NOMBRE ──────────────────────────────────────────────

/// Recinto por tamaño en cualquier ciudad: el aforo y el coste base. El
/// alquiler y la producción se multiplican por el coste de la ciudad.
class TipoDeRecinto {
  final String nombre;
  final int aforo;
  final int alquiler;
  final int produccion;
  final int prestigioMinimo;
  const TipoDeRecinto(this.nombre, this.aforo, this.alquiler, this.produccion, this.prestigioMinimo);
}

const List<TipoDeRecinto> kTiposDeRecinto = [
  TipoDeRecinto('Pabellón', 900, 4000, 6000, 0),
  TipoDeRecinto('Polideportivo', 2500, 12000, 18000, 15),
  TipoDeRecinto('Arena', 7000, 40000, 60000, 35),
  TipoDeRecinto('Gran arena', 15000, 110000, 150000, 60),
  TipoDeRecinto('Estadio', 40000, 350000, 400000, 85),
];

// ── CONTRATOS CON LOS PELEADORES ──────────────────────────────────────────

class ContratoDePeleador {
  /// Peleas que le quedan contigo.
  int peleas;

  /// Lo que cobra por pelear, y otro tanto si gana.
  int bolsa;

  /// Mes (absoluto) en que firmó.
  final int desde;

  /// Lo contento que está contigo, de 0 a 100.
  int animo;

  /// Mes (absoluto) de su última pelea contigo (o de la firma).
  int ultimaPelea;

  /// De baja (lesionado) hasta este mes (absoluto).
  int bajaHasta;

  ContratoDePeleador({
    required this.peleas,
    required this.bolsa,
    required this.desde,
    this.animo = 70,
    int? ultimaPelea,
    this.bajaHasta = -1,
  }) : ultimaPelea = ultimaPelea ?? desde;

  bool lesionado(int mesAbs) => bajaHasta > mesAbs;

  Map<String, dynamic> toJson() =>
      {'p': peleas, 'b': bolsa, 'd': desde, 'a': animo, 'u': ultimaPelea, 'h': bajaHasta};

  static ContratoDePeleador fromJson(Map raw) => ContratoDePeleador(
        peleas: (raw['p'] as num?)?.toInt() ?? 0,
        bolsa: (raw['b'] as num?)?.toInt() ?? 500,
        desde: (raw['d'] as num?)?.toInt() ?? 0,
        animo: (raw['a'] as num?)?.toInt() ?? 70,
        ultimaPelea: (raw['u'] as num?)?.toInt(),
        bajaHasta: (raw['h'] as num?)?.toInt() ?? -1,
      );
}

/// La bolsa de mercado de un peleador: lo que pide por pelea según su nivel y
/// su récord.
int bolsaDeMercado(Fighter f) =>
    (((300 + f.wins * 60 + max(0.0, nivelDe(f) - 50) * 60 + pow(max(0.0, nivelDe(f) - 70), 2) * 40) / 50).round() * 50)
        .clamp(300, 400000);

/// Lo que pide al renovar: su bolsa de mercado, más si viene ganando o tiene
/// el cinturón, y nunca menos de lo que cobraba.
int bolsaQuePideAlRenovar(Fighter f, {required int actual, required bool campeon, required int rachaContigo}) {
  final double extra = 1.0 + (campeon ? 0.35 : 0) + min(rachaContigo, 4) * 0.06;
  return max(actual, ((bolsaDeMercado(f) * extra) / 50).round() * 50);
}

/// Cuánto le interesa firmar contigo, de 0 a 100: prestigio frente a su
/// nivel, tu fama, el dinero que ofreces frente al de mercado, y pelear en
/// casa.
int interesEnFirmar(Fighter f,
    {required int prestigio, required int fama, required int bolsaOfrecida, bool deCasa = false, bool tuyo = false}) {
  final double nivelQuePide = (nivelDe(f) - 55) * 2.2;
  final double porPrestigio = (prestigio - nivelQuePide) * 1.2;
  final double porDinero = ((bolsaOfrecida / max(1, bolsaDeMercado(f))) - 1) * 60;
  final double total = 50 + porPrestigio + fama / 10 + porDinero.clamp(-40, 45) + (deCasa ? 8 : 0) + (tuyo ? 25 : 0);
  return total.round().clamp(0, 100);
}

/// Desde aquí firma.
const int kInteresParaFirmar = 50;

/// Lo que cuesta liberar a alguien con contrato: las peleas que le quedan por
/// su bolsa, el doble.
int rescisionDe(ContratoDePeleador c) => c.peleas * c.bolsa * 2;

// ── LA TELE, EL PPV Y LOS PATROCINADORES ──────────────────────────────────

class ContratoDeTele {
  final String cadena;
  final int porEvento;

  /// Eventos que te comprometes a dar cada año.
  final int eventosAlAno;

  /// Mes (absoluto) en que acaba.
  final int hasta;

  /// Si emite en PPV tus grandes noches.
  final bool ppv;

  const ContratoDeTele(this.cadena, this.porEvento, this.eventosAlAno, this.hasta, {this.ppv = false});

  Map<String, dynamic> toJson() => {'c': cadena, 'e': porEvento, 'n': eventosAlAno, 'h': hasta, 'p': ppv};

  static ContratoDeTele fromJson(Map raw) => ContratoDeTele('${raw['c']}', (raw['e'] as num?)?.toInt() ?? 0,
      (raw['n'] as num?)?.toInt() ?? 0, (raw['h'] as num?)?.toInt() ?? 0,
      ppv: raw['p'] == true);
}

/// Las cadenas que te pueden querer, por prestigio.
class Cadena {
  final String nombre;
  final int prestigioMinimo;
  final int base;
  final int eventosAlAno;
  final bool ppv;
  const Cadena(this.nombre, this.prestigioMinimo, this.base, this.eventosAlAno, {this.ppv = false});
}

const List<Cadena> kCadenas = [
  Cadena('Televisión regional', 20, 3000, 6),
  Cadena('Canal deportivo nacional', 40, 15000, 8),
  Cadena('Plataforma de streaming', 55, 60000, 10, ppv: true),
  Cadena('Gran cadena internacional', 75, 250000, 12, ppv: true),
];

/// Lo que ofrece una cadena según tu prestigio.
int ofertaDeTele(Cadena c, int prestigio) => ((c.base * (1 + (prestigio - c.prestigioMinimo) / 40)) / 500).round() * 500;

/// Compras de PPV de un evento: tus estrellas, tu nombre y tus aficionados.
int comprasDePpv({required int tironDelCartel, required int prestigio, required int fans, required Random rng}) {
  final double base = tironDelCartel * 250 + max(0, prestigio - 50) * 900 + fans / 40;
  return (base * (0.8 + rng.nextDouble() * 0.4)).round();
}

/// Lo que te queda por compra de PPV (la cadena se lleva la mitad).
const int kPpvPorCompra = 25;

enum SectorDeMarca { bebida, apuestas, ropa, banco, coche, tecnologia }

String nombreDelSector(SectorDeMarca s) => switch (s) {
      SectorDeMarca.bebida => 'Bebida energética',
      SectorDeMarca.apuestas => 'Casa de apuestas',
      SectorDeMarca.ropa => 'Ropa deportiva',
      SectorDeMarca.banco => 'Banco',
      SectorDeMarca.coche => 'Coches',
      SectorDeMarca.tecnologia => 'Tecnología',
    };

const Map<SectorDeMarca, List<String>> kMarcasPorSector = {
  SectorDeMarca.bebida: ['Voltio', 'Rayo Drink', 'Tritón'],
  SectorDeMarca.apuestas: ['ApuestaYa', 'Golpe Bet', 'Cuota Max'],
  SectorDeMarca.ropa: ['Kimura Wear', 'Guante Rojo', 'Octo Sport'],
  SectorDeMarca.banco: ['Banco Ibérico', 'Caja Norte'],
  SectorDeMarca.coche: ['Motores Sur', 'Vértice'],
  SectorDeMarca.tecnologia: ['Pixel One', 'Nubia Tech'],
};

class PatrocinioDePromotora {
  final String marca;
  final SectorDeMarca sector;
  final int porEvento;

  /// Eventos que exige al año.
  final int eventosAlAno;
  final int hasta;

  const PatrocinioDePromotora(this.marca, this.sector, this.porEvento, this.eventosAlAno, this.hasta);

  Map<String, dynamic> toJson() => {'m': marca, 's': sector.name, 'e': porEvento, 'n': eventosAlAno, 'h': hasta};

  static PatrocinioDePromotora fromJson(Map raw) => PatrocinioDePromotora(
        '${raw['m']}',
        SectorDeMarca.values.firstWhere((s) => s.name == raw['s'], orElse: () => SectorDeMarca.bebida),
        (raw['e'] as num?)?.toInt() ?? 0,
        (raw['n'] as num?)?.toInt() ?? 0,
        (raw['h'] as num?)?.toInt() ?? 0,
      );
}

/// Una oferta de patrocinio para tu promotora, según tu prestigio y tus
/// aficionados. Las apuestas pagan más.
PatrocinioDePromotora ofertaDePatrocinio(int prestigio, int fans, int mesAbs, Random rng,
    {Set<SectorDeMarca> ocupados = const {}}) {
  final List<SectorDeMarca> libres = SectorDeMarca.values.where((s) => !ocupados.contains(s)).toList();
  final SectorDeMarca s = libres.isEmpty ? SectorDeMarca.values[rng.nextInt(SectorDeMarca.values.length)] : libres[rng.nextInt(libres.length)];
  final List<String> marcas = kMarcasPorSector[s]!;
  final double mult = s == SectorDeMarca.apuestas ? 1.4 : (s == SectorDeMarca.banco || s == SectorDeMarca.coche ? 1.2 : 1.0);
  final int porEvento = (((400 + prestigio * prestigio * 3 + fans / 30) * mult) / 100).round() * 100;
  final int meses = 6 + rng.nextInt(3) * 6;
  return PatrocinioDePromotora(marcas[rng.nextInt(marcas.length)], s, porEvento, 4 + prestigio ~/ 20, mesAbs + meses);
}

// ── EL PERSONAL ───────────────────────────────────────────────────────────

enum PuestoDePersonal { marketing, abogado, medico, ojeador }

String nombreDelPuesto(PuestoDePersonal p) => switch (p) {
      PuestoDePersonal.marketing => 'Director de marketing',
      PuestoDePersonal.abogado => 'Abogado negociador',
      PuestoDePersonal.medico => 'Servicio médico propio',
      PuestoDePersonal.ojeador => 'Ojeador de talento',
    };

String queHaceElPuesto(PuestoDePersonal p) => switch (p) {
      PuestoDePersonal.marketing => 'Más público y más aficionados cada evento.',
      PuestoDePersonal.abogado => 'Lleva las renovaciones por ti y saca mejores condiciones.',
      PuestoDePersonal.medico => 'Menos lesiones y menos bajas a última hora.',
      PuestoDePersonal.ojeador => 'Trae promesas para tus series de aspirantes.',
    };

int sueldoDelPuesto(PuestoDePersonal p) => switch (p) {
      PuestoDePersonal.marketing => 3000,
      PuestoDePersonal.abogado => 2500,
      PuestoDePersonal.medico => 2000,
      PuestoDePersonal.ojeador => 1500,
    };

// ── EL BANCO ──────────────────────────────────────────────────────────────

/// Lo que te presta el banco: más cuanto más prestigio.
int creditoMaximo(int prestigio) => 30000 + prestigio * 4000;

/// Interés mensual de la deuda.
const double kInteresMensual = 0.012;

// ── LAS SERIES DE ASPIRANTES ──────────────────────────────────────────────

/// Bolsa de un aspirante en tus series.
const int kBolsaDeAspirante = 400;

/// Peleas de cada velada de aspirantes.
const int kPeleasDeLasSeries = 5;

// ── EL PRESTIGIO HASTA ARRIBA ─────────────────────────────────────────────

/// El techo del prestigio de una promotora: el de la UFA y más allá.
const int kPrestigioMaximo = 100;

/// Lo que cuesta subir: cuanto más arriba, menos probable.
bool subeElPrestigio(int prestigio, Random rng) => rng.nextInt(110) >= prestigio;

/// El nombre de lo que eres, según el prestigio.
String categoriaDePromotora(int prestigio) => prestigio >= 95
    ? 'La mayor del mundo'
    : prestigio >= 80
        ? 'De élite mundial'
        : prestigio >= 60
            ? 'Internacional'
            : prestigio >= 40
                ? 'Nacional'
                : prestigio >= 20
                    ? 'Regional'
                    : 'De barrio';

// ── EL OFICIO DE PROMOTOR A FONDO ──────────────────────────────────────────
//
// Lo que hace un promotor de verdad además del cartel: la semana de pelea
// (rueda de prensa y cara a cara), el precio de las entradas, el pesaje y lo
// que pasa con quien no da el peso, el antidopaje y los positivos, los
// cinturones interinos, las decisiones polémicas y las revanchas, su propia
// plataforma, los fan fest, la co-promoción con otra empresa y el contenido.

/// El precio de las entradas.
enum PrecioDeEntradas { popular, normal, premium }

String nombreDelPrecio(PrecioDeEntradas p) => switch (p) {
      PrecioDeEntradas.popular => 'Popular',
      PrecioDeEntradas.normal => 'Normal',
      PrecioDeEntradas.premium => 'Premium',
    };

String descripcionDelPrecio(PrecioDeEntradas p) => switch (p) {
      PrecioDeEntradas.popular => 'Un 25% más barato: más público.',
      PrecioDeEntradas.normal => 'El de siempre.',
      PrecioDeEntradas.premium => 'Un 35% más caro: menos público.',
    };

double factorDePrecio(PrecioDeEntradas p) => switch (p) {
      PrecioDeEntradas.popular => 0.75,
      PrecioDeEntradas.normal => 1.0,
      PrecioDeEntradas.premium => 1.35,
    };

double demandaPorPrecio(PrecioDeEntradas p) => switch (p) {
      PrecioDeEntradas.popular => 1.2,
      PrecioDeEntradas.normal => 1.0,
      PrecioDeEntradas.premium => 0.82,
    };

/// La semana de pelea: lo que cuesta la rueda de prensa y lo que vende.
int costeDeLaRuedaDePrensa(int prestigio) => 2000 + prestigio * 60;
const double kDemandaPorRueda = 1.12;
const double kDemandaPorCaraACara = 1.08;
const double kProbDeTangana = 0.2;
const int kMultaDeTangana = 5000;

/// Qué se hace con quien no da el peso.
enum PoliticaDePeso { multa, cancelar }

String nombreDeLaPoliticaDePeso(PoliticaDePeso p) => switch (p) {
      PoliticaDePeso.multa => 'Multa y se pelea',
      PoliticaDePeso.cancelar => 'Se cancela la pelea',
    };

/// Probabilidad de que alguien no dé el peso en una pelea; con médico, menos.
double probDeFallarElPeso({required bool medico}) => medico ? 0.035 : 0.06;

/// Lo que cuesta al mes el antidopaje propio.
int costeDelAntidopaje(int prestigio) => 1500 + prestigio * 30;

/// Sin antidopaje, la probabilidad de que un ganador dé positivo.
const double kProbDePositivo = 0.03;

/// La plataforma propia: lo que cuesta, lo que pide y lo que deja.
const int kCosteDeLaPlataforma = 50000;
const int kPrestigioParaPlataforma = 45;
const int kCuotaDeSuscripcion = 6;
const int kGastoDeLaPlataforma = 4000;

/// Los suscriptores a los que tiende tu plataforma con [fans] aficionados.
int suscriptoresObjetivo(int fans) => (fans * 0.05).round();

/// El contenido (documentales de la semana de pelea, redes): cada mes.
const int kCosteDelContenido = 2500;

/// El fan fest en una ciudad.
const int kCosteDelFanFest = 8000;
const int kMesesEntreFanFests = 3;

/// La co-promoción: más público, y el socio se lleva su parte del beneficio.
const double kDemandaPorCoPromocion = 1.35;
const double kParteDelSocio = 0.4;

/// Probabilidad de una decisión polémica, y lo que vende la revancha.
const double kProbDePolemica = 0.12;
const double kDemandaPorRevancha = 1.15;

// ── CINCO MÁS: PATROCINADOR DEL EVENTO, GALA, DERECHOS, GUERRAS Y CENTRO ──
//
// Aviso del jugador: "cinco nuevas para cada modo". El promotor busca un
// patrocinador principal que ponga nombre al evento, celebra su gala anual de
// premios, vende los derechos internacionales, sufre la guerra de otras
// promotoras que le contraprograman en su país y construye un centro de alto
// rendimiento para su plantilla.

/// Lo que paga el patrocinador principal de un evento.
int pagoDelPatrocinadorPrincipal(int prestigio) => 3000 + prestigio * 250;
const int kPrestigioParaPatrocinadorPrincipal = 30;

/// La gala anual de premios, en diciembre.
const int kCosteDeLaGala = 15000;

/// Los derechos internacionales: lo que piden y lo que pagan por evento.
const int kPrestigioParaDerechos = 55;
int derechosPorEvento(int prestigio) => prestigio * 150;
const int kMesesDeDerechos = 12;

/// La guerra de promotoras: otra monta evento en tu país el mismo mes.
const double kDemandaConRival = 0.85;
const double kDemandaContraprogramando = 1.05;
const int kCosteDeContraprogramar = 4000;
const double kProbDeEventoRival = 0.1;

/// El centro de alto rendimiento para tu plantilla.
const int kCosteDelCentro = 80000;
const int kMantenimientoDelCentro = 3000;
const double kMejoraEnElCentro = 0.12;
