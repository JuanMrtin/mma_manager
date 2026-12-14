// La mesa de negociación de un contrato, como la de Draft to Glory (noviembre
// de 2026). El jugador: "pon una mesa de negociaciones como la de Draft to
// Glory, detallada y que se pueda negociar el contrato, muy realista".
//
// Antes un contrato era "N peleas a X por pelea", mitad por pelear y mitad por
// ganar, y se firmaba o no. Ahora es lo que se firma en el MMA de verdad, y
// cada término tiene efecto en el juego (ver `Manager.firmarContrato` y
// `Manager.resolveProfessionalFight`):
//
//   · Bolsa por pelear y bonus por ganar (el "12/12" de un debutante en la
//     UFC), la subida tras cada victoria (+2/+2) y la prima de firma.
//   · Taquilla: en el circuito regional se cobra un 5-10% de las entradas que
//     vende cada uno. PPV: solo en la UFA, y solo para quien encabeza.
//   · Cláusula de campeón: si acabas el contrato con el cinturón, se alarga.
//   · Negociación exclusiva: al acabar, unos días en los que solo puedes
//     hablar con tu promotora (la UFC se reserva 60 o 90).
//   · Lo que paga la promotora: el viaje de tu esquina (la UFC, el tuyo y el
//     de uno), las pruebas médicas (en la UFC las paga el peleador), el seguro
//     de lesiones entrenando y si puedes llevar tus marcas a la jaula.
//
// La mesa es determinista, como la de Draft to Glory: lo que se avisa antes de
// proponer es exactamente lo que pasa al proponer. Esta parte no pinta nada.

import 'dart:math';

/// El prestigio desde el que una liga deja de ser regional. Es el mismo que
/// `kPrestigioLigaDeEntrada` de `world_sim.dart` (lo comprueba el test).
const int kPrestigioNoRegional = 48;

/// Desde este prestigio el contrato trae de serie la cláusula de campeón.
const int kPrestigioClausulaCampeon = 80;

/// Veces que la cláusula alarga el contrato antes de que toque renegociar.
const int kAlarguesPorCinturon = 2;

/// Lo que se firma. `-1` en un término = esta liga no lo tiene.
class Contrato {
  int peleas;

  /// Por pelear, ganes o pierdas (el "show").
  int bolsa;

  /// Solo si ganas (el "win").
  int bonus;

  /// Pago único al firmar.
  int prima;

  /// % que suben bolsa y bonus tras cada victoria del contrato.
  int escalada;

  /// % de las entradas que vendes tú. -1: la liga no reparte taquilla.
  int taquilla;

  /// Puntos de PPV (0-3). -1: la liga no tiene PPV.
  int ppv;

  /// 1, con cláusula de campeón; 0, sin ella; -1, la liga no tiene cinturón.
  int campeon;

  /// Días de negociación exclusiva al acabar el contrato.
  int exclusividad;

  /// Cuántos de tu esquina viajan a cuenta de la promotora (0-3).
  int esquina;

  /// La promotora paga las pruebas médicas de cada pelea.
  bool pruebas;

  /// La promotora te asegura las lesiones entrenando.
  bool seguro;

  /// Tus marcas en la jaula: 0, solo las de la promotora; 1, con límites; 2,
  /// libres. -1: marca oficial (la UFA), que paga por pelea.
  int patrocinio;

  Contrato({
    required this.peleas,
    required this.bolsa,
    required this.bonus,
    this.prima = 0,
    this.escalada = 0,
    this.taquilla = -1,
    this.ppv = -1,
    this.campeon = -1,
    this.exclusividad = 0,
    this.esquina = 0,
    this.pruebas = false,
    this.seguro = false,
    this.patrocinio = 2,
  });

  Contrato copia() => Contrato.fromJson(toJson());

  /// Lo que cobras por pelea si ganas: bolsa y bonus.
  int get total => bolsa + bonus;

  /// La parte de la bolsa que se cobra aunque pierdas.
  double get parteFija => total <= 0 ? 0.5 : bolsa / total;

  Map<String, dynamic> toJson() => {
        'peleas': peleas, 'bolsa': bolsa, 'bonus': bonus, 'prima': prima, 'escalada': escalada,
        'taquilla': taquilla, 'ppv': ppv, 'campeon': campeon, 'exclusividad': exclusividad,
        'esquina': esquina, 'pruebas': pruebas, 'seguro': seguro, 'patrocinio': patrocinio,
      };

  factory Contrato.fromJson(Map<String, dynamic> j) => Contrato(
        peleas: j['peleas'] as int? ?? 1,
        bolsa: j['bolsa'] as int? ?? 0,
        bonus: j['bonus'] as int? ?? 0,
        prima: j['prima'] as int? ?? 0,
        escalada: j['escalada'] as int? ?? 0,
        taquilla: j['taquilla'] as int? ?? -1,
        ppv: j['ppv'] as int? ?? -1,
        campeon: j['campeon'] as int? ?? -1,
        exclusividad: j['exclusividad'] as int? ?? 0,
        esquina: j['esquina'] as int? ?? 0,
        pruebas: j['pruebas'] as bool? ?? false,
        seguro: j['seguro'] as bool? ?? false,
        patrocinio: j['patrocinio'] as int? ?? 2,
      );

  /// Valor del contrato si se cumple entero: [pGanar] de las peleas ganadas, y
  /// con ellas la subida pactada. [extraPorPelea] es lo que no depende de la
  /// bolsa (taquilla, marca oficial), y [gastosPorPelea] lo que pagas tú.
  int valorEstimado({double pGanar = 0.55, int extraPorPelea = 0, int gastosPorPelea = 0}) {
    double b = bolsa.toDouble(), w = bonus.toDouble(), v = prima.toDouble();
    for (int i = 0; i < peleas; i++) {
      v += b + w * pGanar + extraPorPelea - gastosPorPelea;
      final double sube = 1 + escalada / 100 * pGanar;
      b *= sube;
      w *= sube;
    }
    return v.round();
  }
}

/// Redondeo de dinero a lo que se escribe en un contrato.
int redondearDinero(num v) {
  if (v <= 0) return 0;
  if (v < 2000) return (v / 50).round() * 50;
  if (v < 20000) return (v / 100).round() * 100;
  return (v / 500).round() * 500;
}

/// La oferta de apertura de una promotora: lo que pone cada una sobre la mesa,
/// según su tamaño. [total] es la bolsa entera por pelea (bolsa y bonus).
Contrato aperturaDeContrato({
  required String liga,
  required int prestigio,
  required int peleas,
  required int total,
  required bool tieneTitulo,
  bool campeon = false,
}) {
  final bool ufa = liga == 'UFA';
  final bool regional = prestigio < kPrestigioNoRegional;
  final bool grande = prestigio >= 72;
  // A un campeón se le garantiza más; en el regional se paga casi todo por
  // pelear, y en las grandes, la mitad por ganar.
  final double fija = campeon ? 0.7 : (regional ? 0.6 : 0.5);
  final int bolsa = redondearDinero(total * fija);
  return Contrato(
    peleas: peleas,
    bolsa: bolsa,
    bonus: max(0, redondearDinero(total - bolsa)),
    // Al campeón que llega o renueva le cae algo por firmar.
    prima: campeon ? redondearDinero(total * 0.25) : 0,
    // UFC: 12/12 que pasa a 14/14 tras ganar, un 16%.
    escalada: ufa ? 15 : (grande ? 10 : (regional ? 0 : 6)),
    taquilla: regional ? 8 : (grande ? -1 : 3),
    ppv: ufa ? (campeon ? 1 : 0) : -1,
    // La cláusula de campeón es cosa de las grandes (UFC, PFL, ONE): en las de
    // nivel medio no viene en el contrato, aunque se puede pedir.
    campeon: !tieneTitulo ? -1 : (prestigio >= kPrestigioClausulaCampeon ? 1 : 0),
    exclusividad: ufa ? 90 : (grande ? 60 : (regional ? 0 : 30)),
    esquina: grande ? 1 : 0,
    pruebas: false,
    seguro: ufa,
    patrocinio: ufa ? -1 : (grande ? 1 : 2),
  );
}

/// Lo que paga la marca oficial de la UFA por pelea (la marca oficial real, 2025): según las
/// peleas que llevas en la UFA, y más al campeón y al aspirante.
int pagoMarcaOficial(int peleasEnLaUfa, {bool campeon = false, bool aspirante = false}) {
  if (campeon) return 42000;
  if (aspirante) return 32000;
  if (peleasEnLaUfa >= 21) return 21000;
  if (peleasEnLaUfa >= 16) return 16000;
  if (peleasEnLaUfa >= 11) return 11000;
  if (peleasEnLaUfa >= 6) return 6000;
  if (peleasEnLaUfa >= 4) return 4500;
  return 4000;
}

/// Tu poder en la mesa (5-95) y de dónde sale, para enseñarlo.
class Palanca {
  final int valor;
  final List<(String, int)> motivos;
  const Palanca(this.valor, this.motivos);
}

/// Cómo está la mesa con la petición puesta.
enum Temperatura { hecho, bien, tenso, alFilo }

/// La mesa: la oferta de la promotora, su humor, las rondas y el registro.
class Mesa {
  /// La primera oferta. Los topes de la promotora se miden siempre sobre
  /// ella: medidos sobre la última contraoferta subían cada ronda y la mesa no
  /// tenía techo (lo que avisa el motor de Draft to Glory).
  final Contrato apertura;

  /// Lo último que puso la promotora.
  Contrato oferta;
  int ronda;
  final int maxRondas;
  int humor;
  final int palanca;

  /// Lo más que puede pagar por pelea, tengas la palanca que tengas.
  final int techoTotal;

  /// En el primer contrato no se levantan: no hay prisa, pero tampoco más.
  final bool puedenLevantarse;

  /// Un fichaje nuevo, no una renovación ni el primer contrato: hay prima.
  final bool fichaje;

  bool cerrada;
  bool acuerdo;
  bool seLevantan;
  bool ultimaOferta;

  /// Se reabrió con un anuncio: una ronda más que las de [maxRondas].
  bool rondaExtra;
  final List<String> registro;

  /// Las rondas que tiene la mesa, con la extra si se pidió.
  int get rondasMax => maxRondas + (rondaExtra ? 1 : 0);

  Mesa({
    required this.apertura,
    Contrato? oferta,
    this.ronda = 0,
    this.maxRondas = 4,
    this.humor = 70,
    required this.palanca,
    required this.techoTotal,
    this.puedenLevantarse = true,
    this.fichaje = true,
    this.cerrada = false,
    this.acuerdo = false,
    this.seLevantan = false,
    this.ultimaOferta = false,
    this.rondaExtra = false,
    List<String>? registro,
  })  : oferta = oferta ?? apertura.copia(),
        registro = registro ?? [];

  Mesa copia() => Mesa.fromJson(toJson());

  Map<String, dynamic> toJson() => {
        'apertura': apertura.toJson(), 'oferta': oferta.toJson(), 'ronda': ronda,
        'maxRondas': maxRondas, 'humor': humor, 'palanca': palanca, 'techoTotal': techoTotal,
        'puedenLevantarse': puedenLevantarse, 'fichaje': fichaje, 'cerrada': cerrada,
        'acuerdo': acuerdo, 'seLevantan': seLevantan, 'ultimaOferta': ultimaOferta,
        'rondaExtra': rondaExtra, 'registro': registro,
      };

  factory Mesa.fromJson(Map<String, dynamic> j) => Mesa(
        apertura: Contrato.fromJson(Map<String, dynamic>.from(j['apertura'] as Map)),
        oferta: Contrato.fromJson(Map<String, dynamic>.from(j['oferta'] as Map)),
        ronda: j['ronda'] as int? ?? 0,
        maxRondas: j['maxRondas'] as int? ?? 4,
        humor: j['humor'] as int? ?? 70,
        palanca: j['palanca'] as int? ?? 30,
        techoTotal: j['techoTotal'] as int? ?? 0,
        puedenLevantarse: j['puedenLevantarse'] as bool? ?? true,
        fichaje: j['fichaje'] as bool? ?? true,
        cerrada: j['cerrada'] as bool? ?? false,
        acuerdo: j['acuerdo'] as bool? ?? false,
        seLevantan: j['seLevantan'] as bool? ?? false,
        ultimaOferta: j['ultimaOferta'] as bool? ?? false,
        rondaExtra: j['rondaExtra'] as bool? ?? false,
        registro: [for (final r in (j['registro'] as List? ?? const [])) r as String],
      );
}

/// Lo más (o lo menos) que la promotora concede en cada término con tu
/// palanca. Lo usan la ronda, el aviso y "pedir el máximo razonable": si cada
/// uno lo calculara a su manera, el aviso podría no coincidir con lo que pasa.
class Topes {
  final int bolsa, bonus, prima, escalada, peleasMin, peleasMax, taquilla, ppv;
  final int campeonMin, exclusividadMin, esquina, patrocinio;
  final bool pruebas, seguro;
  final int techoTotal;
  const Topes({
    required this.bolsa,
    required this.bonus,
    required this.prima,
    required this.escalada,
    required this.peleasMin,
    required this.peleasMax,
    required this.taquilla,
    required this.ppv,
    required this.campeonMin,
    required this.exclusividadMin,
    required this.esquina,
    required this.patrocinio,
    required this.pruebas,
    required this.seguro,
    required this.techoTotal,
  });
}

Topes topesDe(Mesa m) {
  final a = m.apertura;
  final double lev = m.palanca / 100;
  final int primaBase = a.prima;
  // Por firmar se paga a quien tiene a otras promotoras detrás: un fichaje
  // con palanca, o una renovación con mucha.
  final int prima = m.fichaje
      ? primaBase + (a.total * (lev - 0.35).clamp(0.0, 1.0) * 0.8).round()
      : primaBase + (a.total * (lev - 0.6).clamp(0.0, 1.0) * 0.6).round();
  return Topes(
    // Menos margen que antes (era 0,6 y 0,8): las promotoras no se dejan
    // subir tanto de golpe.
    bolsa: min((a.bolsa * (1 + lev * 0.35)).round(), m.techoTotal),
    bonus: (a.bonus * (1 + lev * 0.45)).round(),
    prima: m.puedenLevantarse ? prima : 0,
    escalada: min(20, a.escalada + (lev * 6).round()),
    // Menos peleas es llegar antes a ser libre: eso lo da la palanca. Más
    // peleas a un prospecto barato las firman encantados; a uno caro, no.
    peleasMin: max(1, a.peleas - (lev * 3).round()),
    peleasMax: min(8, a.peleas + (lev >= 0.6 ? 0 : 2)),
    taquilla: a.taquilla < 0 ? -1 : min(20, a.taquilla + (lev * 8).round()),
    ppv: a.ppv < 0 ? -1 : min(3, a.ppv + (lev >= 0.85 ? 2 : (lev >= 0.6 ? 1 : 0))),
    // Quitar la cláusula de campeón solo se lo dan a quien tiene la sartén.
    campeonMin: a.campeon < 0 ? -1 : (lev >= 0.85 ? 0 : a.campeon),
    exclusividadMin: max(0, a.exclusividad - 30 * (lev * 3).floor()),
    esquina: min(3, a.esquina + (lev >= 0.8 ? 2 : (lev >= 0.45 ? 1 : 0))),
    patrocinio: a.patrocinio < 0 ? -1 : min(2, a.patrocinio + (lev >= 0.7 ? 2 : (lev >= 0.4 ? 1 : 0))),
    pruebas: a.pruebas || lev >= 0.35,
    seguro: a.seguro || lev >= 0.55,
    techoTotal: m.techoTotal,
  );
}

double _sobre(num pedido, num tope) => tope <= 0 ? (pedido > 0 ? 1.0 : 0.0) : ((pedido - tope) / tope).clamp(0, 3).toDouble();
double _sobreEscala(num pedido, num tope, num escala) => ((pedido - tope) / escala).clamp(0, 3).toDouble();
double _bajoEscala(num pedido, num suelo, num escala) => ((suelo - pedido) / escala).clamp(0, 3).toDouble();

/// Lo que cuesta a la promotora cada pelea, de media: la bolsa entera, la
/// mitad del bonus (no siempre ganas) y la prima repartida. Así bolsa y bonus
/// se pueden cambiar uno por otro: pedir más bonus y menos bolsa no aprieta.
double _coste(int bolsa, int bonus, int prima, int peleas) => bolsa + bonus * 0.5 + prima / max(1, peleas);

/// Cuánto aprieta cada término, de más a menos. La suma es el exceso total.
List<(String, double)> desgloseDelExceso(Mesa m, Contrato p) {
  final t = topesDe(m);
  final double costeTope = _coste(t.bolsa, t.bonus, t.prima, p.peleas);
  final partes = <(String, double)>[
    ('Dinero por pelea', _sobre(_coste(p.bolsa, p.bonus, p.prima, p.peleas), costeTope) * 1.2),
    ('Más de lo que pueden pagar', _sobre(p.total, t.techoTotal) * 1.0),
    ('Bolsa garantizada', _sobre(p.bolsa, t.bolsa) * 0.4),
    ('Subida por victoria', _sobreEscala(p.escalada, t.escalada, 10) * 0.4),
    ('Pocas peleas', _bajoEscala(p.peleas, t.peleasMin, 3) * 0.4),
    ('Demasiadas peleas', _sobreEscala(p.peleas, t.peleasMax, 3) * 0.3),
    if (p.taquilla >= 0) ('Parte de la taquilla', _sobreEscala(p.taquilla, t.taquilla, 10) * 0.4),
    if (p.ppv >= 0) ('Puntos de PPV', _sobreEscala(p.ppv, t.ppv, 2) * 0.8),
    if (p.campeon >= 0) ('Quitar la cláusula de campeón', p.campeon < t.campeonMin ? 0.9 : 0.0),
    ('Menos exclusividad', _bajoEscala(p.exclusividad, t.exclusividadMin, 90) * 0.35),
    ('Viajes de la esquina', _sobreEscala(p.esquina, t.esquina, 2) * 0.25),
    ('Pruebas médicas', p.pruebas && !t.pruebas ? 0.3 : 0.0),
    ('Seguro de lesiones', p.seguro && !t.seguro ? 0.35 : 0.0),
    if (p.patrocinio >= 0) ('Marcas en la jaula', _sobreEscala(p.patrocinio, t.patrocinio, 2) * 0.3),
  ];
  partes.sort((a, b) => b.$2.compareTo(a.$2));
  return partes.where((e) => e.$2 > 0.001).toList();
}

double excesoDe(Mesa m, Contrato p) => desgloseDelExceso(m, p).fold(0.0, (a, e) => a + e.$2);

/// Por debajo de esto, lo firman tal cual.
const double kExcesoQueFirman = 0.12;

int _humorTras(Mesa m, double exceso) => (m.humor - (8 + exceso * 12)).clamp(0, 100).round();

/// Una ronda: propones [p] y la promotora acepta, contraoferta o se levanta.
void proponer(Mesa m, Contrato p) {
  if (m.cerrada) return;
  m.ronda++;
  final t = topesDe(m);
  final double exceso = excesoDe(m, p);
  m.humor = _humorTras(m, exceso);

  if (exceso < kExcesoQueFirman) {
    m.oferta = p.copia();
    m.cerrada = true;
    m.acuerdo = true;
    m.registro.add('Aceptan tus condiciones: hay acuerdo.');
    return;
  }
  if (m.humor <= 0 && m.puedenLevantarse) {
    m.cerrada = true;
    m.seLevantan = true;
    m.registro.add('Se levantan de la mesa: "Con estas pretensiones no hay acuerdo posible".');
    return;
  }

  // Contraoferta: se mueven algo más de la mitad del camino hacia lo pedido,
  // y nunca más allá de su tope.
  final o = m.oferta;
  int hacia(int de, num a) => (de + (a - de) * 0.55).round();
  final nueva = o.copia()
    ..bolsa = redondearDinero(hacia(o.bolsa, min(p.bolsa, t.bolsa)))
    ..bonus = redondearDinero(hacia(o.bonus, min(p.bonus, t.bonus)))
    ..prima = redondearDinero(hacia(o.prima, min(p.prima, t.prima)))
    ..escalada = hacia(o.escalada, min(p.escalada, t.escalada))
    ..peleas = hacia(o.peleas, p.peleas.clamp(t.peleasMin, t.peleasMax)).clamp(1, 8).toInt()
    ..exclusividad = (hacia(o.exclusividad, max(p.exclusividad, t.exclusividadMin)) / 15).round() * 15
    ..esquina = hacia(o.esquina, min(p.esquina, t.esquina)).clamp(0, 3).toInt()
    ..pruebas = o.pruebas || (p.pruebas && t.pruebas)
    ..seguro = o.seguro || (p.seguro && t.seguro);
  if (o.taquilla >= 0) nueva.taquilla = hacia(o.taquilla, min(p.taquilla, t.taquilla)).clamp(0, 20).toInt();
  if (o.ppv >= 0) nueva.ppv = hacia(o.ppv, min(p.ppv, t.ppv)).clamp(0, 3).toInt();
  if (o.campeon >= 0) nueva.campeon = max(p.campeon, t.campeonMin);
  if (o.patrocinio >= 0) nueva.patrocinio = hacia(o.patrocinio, min(p.patrocinio, t.patrocinio)).clamp(0, 2).toInt();
  // La bolsa entera no pasa de lo que pueden pagar.
  if (nueva.total > t.techoTotal && nueva.total > 0) {
    final double k = t.techoTotal / nueva.total;
    nueva
      ..bolsa = redondearDinero(nueva.bolsa * k)
      ..bonus = redondearDinero(nueva.bonus * k);
  }
  m.oferta = nueva;

  m.registro.add(_sobre(p.total, t.techoTotal) > 0
      ? '"No es que no queramos: no podemos pagar eso. Este es nuestro techo."'
      : (exceso > 1.2
          ? 'Les parece excesivo, pero hacen un último gesto.'
          : 'Se acercan a tu posición, pero no del todo.'));

  if (m.ronda >= m.rondasMax) {
    m.cerrada = true;
    m.ultimaOferta = true;
    m.registro.add('"Hasta aquí podemos llegar. Esta es nuestra última oferta: tú decides."');
  }
}

/// Se puede pedir una ronda más (con un anuncio): la mesa se ha cerrado sin
/// acuerdo y aún no se ha pedido.
bool sePuedeReabrir(Mesa m) => m.cerrada && !m.acuerdo && !m.rondaExtra;

/// Tu agente pide un último café: la mesa se reabre una ronda. Si se habían
/// levantado vuelven, pero con poca paciencia: pedir lo mismo los vuelve a
/// levantar.
void reabrirLaMesa(Mesa m) {
  if (!sePuedeReabrir(m)) return;
  m
    ..rondaExtra = true
    ..cerrada = false
    ..ultimaOferta = false;
  if (m.seLevantan) {
    m
      ..seLevantan = false
      ..humor = max(m.humor, 20);
    m.registro.add('Tu agente les convence para volver a sentarse: una ronda más, y sin tirar de la cuerda.');
  } else {
    m.humor = max(m.humor, 30);
    m.registro.add('Tu agente consigue un último café con la promotora: una ronda más.');
  }
}

/// Qué pasaría si insistes en [p] hasta el final (la mesa no tiene azar: es
/// exacto): 'acuerdo', 'ultima' (se acaban las rondas) o 'levantan'.
(String, int) siInsistes(Mesa m, Contrato p) {
  final sim = m.copia();
  int rondas = 0;
  while (!sim.cerrada && rondas < 8) {
    proponer(sim, p);
    rondas++;
  }
  return (sim.acuerdo ? 'acuerdo' : (sim.seLevantan ? 'levantan' : 'ultima'), rondas);
}

/// El aviso antes de proponer: cómo se lo tomarían y qué probabilidad hay de
/// cerrar si mantienes la petición.
class Pulso {
  final Temperatura temperatura;
  final String titulo;
  final String detalle;
  final int humorTras;
  final bool firman;
  final bool seLevantarian;
  final bool sobreElTecho;
  final double probabilidad;
  final String siInsiste;
  final int rondas;
  const Pulso({
    required this.temperatura,
    required this.titulo,
    required this.detalle,
    required this.humorTras,
    required this.firman,
    required this.seLevantarian,
    required this.sobreElTecho,
    required this.probabilidad,
    required this.siInsiste,
    required this.rondas,
  });
}

Pulso pulsoDe(Mesa m, Contrato p) {
  final t = topesDe(m);
  final double exceso = excesoDe(m, p);
  final int humor = _humorTras(m, exceso);
  final bool firman = exceso < kExcesoQueFirman;
  final bool levantan = !firman && humor <= 0 && m.puedenLevantarse;
  final (String fin, int rondas) = siInsistes(m, p);
  final double prob = firman
      ? 0.98
      : switch (fin) {
          'acuerdo' => (0.97 - 0.14 * (rondas - 1)).clamp(0.45, 0.97).toDouble(),
          'ultima' => (0.22 + humor / 400).clamp(0.2, 0.45).toDouble(),
          _ => (0.04 + humor / 600).clamp(0.02, 0.12).toDouble(),
        };
  final bool ultima = m.ronda + 1 >= m.rondasMax;
  final (Temperatura temp, String titulo, String detalle) = firman
      ? (Temperatura.hecho, 'Lo firman', 'Estás dentro de lo que pueden dar: si propones esto, hay acuerdo.')
      : levantan
          ? (Temperatura.alFilo, 'Se levantan', 'Con esta petición retiran la oferta. Baja lo que pides antes de proponer.')
          : (humor <= 22 || exceso > 1.2)
              ? (
                  Temperatura.alFilo,
                  'Al filo',
                  ultima
                      ? 'Última ronda y pides mucho: contestarán con su oferta final.'
                      : 'Les pides bastante de más. Otra ronda así y retiran la oferta.'
                )
              : (humor <= 45 || exceso > 0.5)
                  ? (Temperatura.tenso, 'Tenso', 'Van a contraofertar, pero la promotora se está incomodando.')
                  : (Temperatura.bien, 'Va bien', 'Pides por encima de su oferta, pero dentro de lo razonable: contraofertarán.');
  return Pulso(
    temperatura: temp,
    titulo: titulo,
    detalle: detalle,
    humorTras: humor,
    firman: firman,
    seLevantarian: levantan,
    sobreElTecho: p.total > t.techoTotal,
    probabilidad: prob,
    siInsiste: fin,
    rondas: rondas,
  );
}

/// La petición en los topes exactos de la promotora: "pedir el máximo
/// razonable" de un toque.
Contrato maximoRazonable(Mesa m) {
  final t = topesDe(m);
  final o = m.oferta;
  final c = o.copia()
    ..bolsa = t.bolsa
    ..bonus = t.bonus
    ..prima = redondearDinero(t.prima)
    ..escalada = t.escalada
    ..exclusividad = t.exclusividadMin
    ..esquina = t.esquina
    ..pruebas = t.pruebas
    ..seguro = t.seguro;
  if (o.taquilla >= 0) c.taquilla = t.taquilla;
  if (o.ppv >= 0) c.ppv = t.ppv;
  if (o.campeon >= 0) c.campeon = t.campeonMin;
  if (o.patrocinio >= 0) c.patrocinio = t.patrocinio;
  // Lo que más aprieta es el dinero todo junto: si la bolsa y el bonus en sus
  // topes se pasan de lo que pueden pagar, se recortan a la vez.
  if (c.total > t.techoTotal && c.total > 0) {
    final double k = t.techoTotal / c.total;
    c
      ..bolsa = redondearDinero(c.bolsa * k)
      ..bonus = redondearDinero(c.bonus * k);
  }
  // Si el máximo aún aprieta (la prima y el dinero suman), se baja la prima.
  while (excesoDe(m, c) >= kExcesoQueFirman && c.prima > 0) {
    c.prima = redondearDinero(c.prima * 0.8);
    if (c.prima < 100) c.prima = 0;
  }
  return c;
}

/// Lo que le pides a tu agente cuando negocia por ti.
enum EstiloAgente { dinero, seguridad, libertad, alLimite }

/// Lo fino que afina cada agente: el mejor pide justo por debajo de lo que la
/// promotora da; uno local, de más, y la mesa se tensa.
double precisionDelAgente(String tier) => switch (tier) {
      'elite' => 0.96,
      'internacional' => 1.0,
      'regional' => 1.06,
      'local' => 1.14,
      _ => 1.2,
    };

/// La petición de tu agente en esta ronda: hacia los topes, con su precisión.
Contrato peticionDelAgente(Mesa m, EstiloAgente estilo, String tier) {
  final t = topesDe(m);
  final double k = precisionDelAgente(tier);
  final o = m.oferta;
  int hasta(int tope) => (tope * k).round();
  final c = o.copia();
  switch (estilo) {
    case EstiloAgente.dinero:
      c
        ..bolsa = redondearDinero(hasta(t.bolsa))
        ..bonus = redondearDinero(hasta(t.bonus))
        ..prima = redondearDinero(hasta(t.prima))
        ..escalada = hasta(t.escalada);
      if (o.taquilla >= 0) c.taquilla = hasta(t.taquilla);
      if (o.ppv >= 0) c.ppv = t.ppv;
    case EstiloAgente.seguridad:
      // Más peleas, más parte garantizada y que la promotora pague los gastos.
      c
        ..peleas = t.peleasMax
        ..bolsa = redondearDinero(hasta(t.bolsa))
        ..bonus = o.bonus
        ..esquina = t.esquina
        ..pruebas = t.pruebas
        ..seguro = t.seguro;
    case EstiloAgente.libertad:
      // Menos peleas, sin ataduras al acabar y tus marcas en la jaula.
      c
        ..peleas = t.peleasMin
        ..exclusividad = t.exclusividadMin
        ..bolsa = redondearDinero(o.bolsa + (t.bolsa - o.bolsa) * 0.5);
      if (o.campeon >= 0) c.campeon = t.campeonMin;
      if (o.patrocinio >= 0) c.patrocinio = t.patrocinio;
    case EstiloAgente.alLimite:
      final tope = maximoRazonable(m);
      c
        ..bolsa = redondearDinero(tope.bolsa * k * 1.05)
        ..bonus = redondearDinero(tope.bonus * k * 1.05)
        ..prima = redondearDinero(tope.prima * k * 1.05)
        ..escalada = tope.escalada
        ..peleas = t.peleasMin
        ..exclusividad = tope.exclusividad
        ..esquina = tope.esquina
        ..pruebas = tope.pruebas
        ..seguro = tope.seguro
        ..taquilla = tope.taquilla
        ..ppv = tope.ppv
        ..campeon = tope.campeon
        ..patrocinio = tope.patrocinio;
  }
  return c;
}

/// Tu agente negocia por ti hasta que la mesa se cierra.
void negociaElAgente(Mesa m, EstiloAgente estilo, String tier, String nombre) {
  m.registro.add(switch (estilo) {
    EstiloAgente.dinero => '$nombre va a por el dinero: bolsa, bonus y prima.',
    EstiloAgente.seguridad => '$nombre busca seguridad: más peleas, más bolsa fija y los gastos pagados.',
    EstiloAgente.libertad => '$nombre busca libertad: menos peleas y sin ataduras al acabar.',
    EstiloAgente.alLimite => '$nombre aprieta en todo.',
  });
  int vueltas = 0;
  while (!m.cerrada && vueltas < 8) {
    Contrato p = peticionDelAgente(m, estilo, tier);
    // Un buen agente no rompe una mesa: si con esto se levantarían, afloja.
    if (tier == 'elite' || tier == 'internacional') {
      int intentos = 0;
      while (pulsoDe(m, p).seLevantarian && intentos < 6) {
        p = p
          ..bolsa = redondearDinero(m.oferta.bolsa + (p.bolsa - m.oferta.bolsa) * 0.7)
          ..bonus = redondearDinero(m.oferta.bonus + (p.bonus - m.oferta.bonus) * 0.7)
          ..prima = redondearDinero(m.oferta.prima + (p.prima - m.oferta.prima) * 0.7);
        intentos++;
      }
    }
    proponer(m, p);
    vueltas++;
  }
}
