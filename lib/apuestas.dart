// Las apuestas: la casa (OctoBet, inventada), sus eventos, sus mercados, tus
// boletos y lo que pasa si apuestas en tu propia pelea. Aviso del jugador:
// "haz una app de apuestas a las próximas peleas de las grandes, para todos
// los modos; si te pillan apostando en tu contra y hay indicios de que te has
// dejado, pueden investigarte; que se parezca a las casas de verdad y
// funcione de verdad".
//
// Aquí solo el modelo y las cuentas (sin UI): las probabilidades de cada
// mercado salen del nivel (la misma curva que el motor) y de cómo gana cada
// uno (sus KO y sus sumisiones); las cuotas, de lo que cree la casa con su
// margen y redondeadas a la escalera de siempre (cuotas.dart). `Manager`
// monta la cartelera, disputa las peleas con el motor de verdad, cobra y
// paga, y abre las investigaciones; la app es lib/phone/app_apuestas.dart.
import 'dart:math';

import 'cuotas.dart';
import 'fighter.dart';

/// La casa de apuestas está oculta por ahora. Aviso del jugador (27 de
/// noviembre de 2026): "ocultemos lo de las apuestas, nos puede traer
/// problemas; quizás en el futuro lo pongamos". Con esto en false no sale la
/// app en ningún móvil, la casa no monta veladas (ni se pelean, ni salen en la
/// prensa) y no hay apuestas que liquidar ni investigar. El código sigue
/// entero: para volver a ponerla, true. Los tests la encienden.
bool apuestasActivas = false;

/// El día de la carrera (los meses del juego tienen 30 días).
int diaAbsoluto(int ano, int mes, int dia) => (ano * 12 + mes) * 30 + dia;

/// Año, mes y día de un día de la carrera; el día, par (los avances son de
/// dos días).
(int, int, int) fechaDeDia(int d) {
  final int mesAbs = (d - 1) ~/ 30;
  int dia = d - mesAbs * 30;
  if (dia.isOdd) dia = min(30, dia + 1);
  final int ano = (mesAbs - 1) ~/ 12;
  return (ano, mesAbs - ano * 12, dia);
}

/// La casa de apuestas del juego (inventada).
const String kCasaDeApuestas = 'OctoBet';

/// Lo más que se puede apostar en un boleto, y lo más que paga.
const int kApuestaMaxima = 25000;
const int kPagoMaximo = 250000;

/// Lo menos que se puede apostar.
const int kApuestaMinima = 10;

/// Selecciones como mucho en una combinada.
const int kMaxSeleccionesCombinada = 8;

/// Los mercados de una pelea.
enum Mercado { ganador, metodo, jueces, asalto }

String nombreDelMercado(Mercado m) => switch (m) {
      Mercado.ganador => 'Ganador del combate',
      Mercado.metodo => 'Método de victoria',
      Mercado.jueces => '¿Llega a los jueces?',
      Mercado.asalto => 'Asalto en que termina',
    };

/// El margen de la casa en cada mercado: los de muchas opciones se llevan más.
double margenDelMercado(Mercado m) => switch (m) {
      Mercado.ganador => 0.055,
      Mercado.metodo => 0.14,
      Mercado.jueces => 0.07,
      Mercado.asalto => 0.18,
    };

/// Cómo acabó una pelea, para pagar.
class ResultadoDePelea {
  /// 'A', 'B' o 'X' (empate o sin resultado: se anula).
  final String ganador;

  /// 'KO', 'SUB' o 'DEC'.
  final String metodo;
  final int asalto;
  const ResultadoDePelea(this.ganador, this.metodo, this.asalto);

  bool get nula => ganador == 'X';

  List<Object> toRow() => [ganador, metodo, asalto];

  static ResultadoDePelea? fromRow(Object? raw) =>
      raw is List && raw.length == 3 ? ResultadoDePelea('${raw[0]}', '${raw[1]}', (raw[2] as num).toInt()) : null;
}

/// El método de un resultado del motor, en las tres casillas de las casas.
String metodoDeApuesta(String winMethod) {
  final String m = winMethod.toUpperCase();
  if (m.contains('SUB')) return 'SUB';
  if (m.contains('KO')) return 'KO';
  if (m.contains('DQ')) return 'KO';
  return 'DEC';
}

/// Una pelea en la casa: los dos, sus probabilidades y las cuotas de cada
/// opción de cada mercado.
class PeleaDeApuestas {
  final String id;
  final String a, b;
  final String peso;
  final bool titulo;
  final int asaltos;

  /// Probabilidad (de la casa) de cada opción: 'ganador:A', 'metodo:A-KO',
  /// 'jueces:si', 'asalto:R1'...
  final Map<String, double> cuotas;

  /// null hasta que se pelea.
  ResultadoDePelea? resultado;

  /// Se cayó: las apuestas se anulan.
  bool cancelada;

  PeleaDeApuestas({
    required this.id,
    required this.a,
    required this.b,
    required this.peso,
    required this.titulo,
    required this.asaltos,
    required this.cuotas,
    this.resultado,
    this.cancelada = false,
  });

  bool get cerrada => resultado != null || cancelada;

  double cuota(Mercado m, String opcion) => cuotas['${m.name}:$opcion'] ?? 0;

  /// Las opciones de un mercado, en orden.
  List<String> opcionesDe(Mercado m) => switch (m) {
        Mercado.ganador => ['A', 'B'],
        Mercado.metodo => ['A-KO', 'A-SUB', 'A-DEC', 'B-KO', 'B-SUB', 'B-DEC'],
        Mercado.jueces => ['si', 'no'],
        Mercado.asalto => [for (int r = 1; r <= asaltos; r++) 'R$r', 'DEC'],
      };

  /// Lo que se lee en el boleto: "Pedro Salinas", "Salinas por KO",
  /// "Sí, a los jueces", "Termina en el 2.º asalto".
  String textoDe(Mercado m, String opcion) {
    String quien(String x) => x == 'A' ? a : b;
    switch (m) {
      case Mercado.ganador:
        return quien(opcion);
      case Mercado.metodo:
        final List<String> p = opcion.split('-');
        return switch (p[1]) {
          'KO' => '${quien(p[0])} por KO/TKO',
          'SUB' => '${quien(p[0])} por sumisión',
          _ => '${quien(p[0])} por decisión',
        };
      case Mercado.jueces:
        return opcion == 'si' ? 'Sí, llega a los jueces' : 'No, acaba antes del límite';
      case Mercado.asalto:
        return opcion == 'DEC' ? 'Llega a la decisión' : 'Termina en el asalto ${opcion.substring(1)}';
    }
  }

  /// Si una opción acierta con el resultado; null si se anula.
  bool? acierta(Mercado m, String opcion) {
    final ResultadoDePelea? r = resultado;
    if (cancelada || r == null || r.nula) return null;
    switch (m) {
      case Mercado.ganador:
        return opcion == r.ganador;
      case Mercado.metodo:
        return opcion == '${r.ganador}-${r.metodo}';
      case Mercado.jueces:
        return (opcion == 'si') == (r.metodo == 'DEC');
      case Mercado.asalto:
        return r.metodo == 'DEC' ? opcion == 'DEC' : opcion == 'R${r.asalto}';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'a': a,
        'b': b,
        'p': peso,
        if (titulo) 't': 1,
        'r': asaltos,
        'c': cuotas,
        if (resultado != null) 'res': resultado!.toRow(),
        if (cancelada) 'x': 1,
      };

  static PeleaDeApuestas? fromJson(Object? raw) {
    if (raw is! Map || raw['id'] is! String) return null;
    return PeleaDeApuestas(
      id: raw['id'] as String,
      a: '${raw['a']}',
      b: '${raw['b']}',
      peso: '${raw['p']}',
      titulo: raw['t'] == 1,
      asaltos: (raw['r'] as num?)?.toInt() ?? 3,
      cuotas: {
        for (final e in ((raw['c'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toDouble(),
      },
      resultado: ResultadoDePelea.fromRow(raw['res']),
      cancelada: raw['x'] == 1,
    );
  }
}

/// Una velada en la casa.
class EventoDeApuestas {
  final String id;

  /// Las siglas internas de la promotora (League.acronym).
  final String liga;
  final String nombre;
  final int ano, mes, dia;
  final List<PeleaDeApuestas> peleas;

  /// Tu pelea (o la de tu pupilo): se paga al pelear, no en esta fecha.
  final bool propia;

  EventoDeApuestas({
    required this.id,
    required this.liga,
    required this.nombre,
    required this.ano,
    required this.mes,
    required this.dia,
    required this.peleas,
    this.propia = false,
  });

  /// Para comparar fechas: día dentro de la carrera (meses de 30 días).
  int get momento => diaAbsoluto(ano, mes, dia);

  bool get cerrado => peleas.every((p) => p.cerrada);

  Map<String, dynamic> toJson() => {
        'id': id,
        'l': liga,
        'n': nombre,
        'f': [ano, mes, dia],
        'p': [for (final x in peleas) x.toJson()],
        if (propia) 'pr': 1,
      };

  static EventoDeApuestas? fromJson(Object? raw) {
    if (raw is! Map || raw['id'] is! String || raw['f'] is! List) return null;
    final List f = raw['f'] as List;
    return EventoDeApuestas(
      id: raw['id'] as String,
      liga: '${raw['l']}',
      nombre: '${raw['n']}',
      ano: (f[0] as num).toInt(),
      mes: (f[1] as num).toInt(),
      dia: (f[2] as num).toInt(),
      peleas: [for (final x in (raw['p'] as List? ?? const [])) ?PeleaDeApuestas.fromJson(x)],
      propia: raw['pr'] == 1,
    );
  }
}

/// Una selección del boleto.
class Seleccion {
  final String evento;
  final String pelea;
  final Mercado mercado;
  final String opcion;

  /// La cuota a la que se cogió (no cambia aunque cambie la de la casa).
  final double cuota;

  /// Lo que se lee: "Pedro Salinas por KO/TKO".
  final String texto;

  /// "A vs B", para el boleto.
  final String partido;

  const Seleccion({
    required this.evento,
    required this.pelea,
    required this.mercado,
    required this.opcion,
    required this.cuota,
    required this.texto,
    required this.partido,
  });

  List<Object> toRow() => [evento, pelea, mercado.index, opcion, cuota, texto, partido];

  static Seleccion? fromRow(Object? raw) {
    if (raw is! List || raw.length < 7) return null;
    return Seleccion(
      evento: '${raw[0]}',
      pelea: '${raw[1]}',
      mercado: Mercado.values[((raw[2] as num).toInt()).clamp(0, Mercado.values.length - 1)],
      opcion: '${raw[3]}',
      cuota: (raw[4] as num).toDouble(),
      texto: '${raw[5]}',
      partido: '${raw[6]}',
    );
  }
}

enum EstadoDeApuesta { abierta, ganada, perdida, nula }

/// Un boleto: simple (una selección) o combinada.
class Apuesta {
  final int id;
  final List<Seleccion> selecciones;
  final int importe;
  final int ano, mes, dia;
  EstadoDeApuesta estado;

  /// Lo que se cobró (0 si se perdió).
  int cobrado;

  /// Selecciones anuladas (la pelea se cayó): cuentan a 1,00.
  Set<int> anuladas;

  Apuesta({
    required this.id,
    required this.selecciones,
    required this.importe,
    required this.ano,
    required this.mes,
    required this.dia,
    this.estado = EstadoDeApuesta.abierta,
    this.cobrado = 0,
    Set<int>? anuladas,
  }) : anuladas = anuladas ?? {};

  bool get combinada => selecciones.length > 1;

  /// La cuota del boleto: el producto de las que siguen en pie.
  double get cuotaTotal {
    double c = 1;
    for (final (i, s) in selecciones.indexed) {
      if (!anuladas.contains(i)) c *= s.cuota;
    }
    return c;
  }

  /// Lo que pagaría si gana (con el tope de la casa).
  int get posibleCobro => min(kPagoMaximo, (importe * cuotaTotal).round());

  Map<String, dynamic> toJson() => {
        'id': id,
        's': [for (final x in selecciones) x.toRow()],
        'i': importe,
        'f': [ano, mes, dia],
        'e': estado.index,
        'c': cobrado,
        if (anuladas.isNotEmpty) 'n': [...anuladas],
      };

  static Apuesta? fromJson(Object? raw) {
    if (raw is! Map || raw['s'] is! List || raw['f'] is! List) return null;
    final List f = raw['f'] as List;
    return Apuesta(
      id: (raw['id'] as num?)?.toInt() ?? 0,
      selecciones: [for (final x in raw['s'] as List) ?Seleccion.fromRow(x)],
      importe: (raw['i'] as num?)?.toInt() ?? 0,
      ano: (f[0] as num).toInt(),
      mes: (f[1] as num).toInt(),
      dia: (f[2] as num).toInt(),
      estado: EstadoDeApuesta.values[((raw['e'] as num?)?.toInt() ?? 0).clamp(0, 3)],
      cobrado: (raw['c'] as num?)?.toInt() ?? 0,
      anuladas: {for (final x in (raw['n'] as List? ?? const [])) (x as num).toInt()},
    );
  }
}

// ── LAS CUENTAS DE LA CASA ─────────────────────────────────────────────────

/// Cómo suele ganar un peleador: su parte de KO, de sumisión y de decisión.
/// Parte de la media del deporte (la mitad de las victorias antes del límite)
/// y se mueve con lo que ha hecho: con pocas peleas pesa más la media, y su
/// estilo (pegada o suelo) decide cómo acaba.
(double, double, double) estiloDeVictoria(Fighter f) {
  final double pegada = (f.power + f.striking) / 200;
  final double suelo = (f.submissions + f.grappling) / 200;
  final double finaliza = ((f.kos + f.subs + 0.5 * 6) / (f.wins + 6)).clamp(0.2, 0.8);
  final double ko = f.kos + 1.5 * pegada, sub = f.subs + 1.5 * suelo;
  final double k = ko / (ko + sub);
  return (finaliza * k, finaliza * (1 - k), 1 - finaliza);
}

/// Cómo se reparten las finalizaciones por asalto (más en el primero).
List<double> repartoPorAsalto(int asaltos) =>
    asaltos >= 5 ? const [0.30, 0.24, 0.19, 0.15, 0.12] : const [0.44, 0.33, 0.23];

/// Las cuotas de todos los mercados de una pelea entre [a] y [b], si [a] gana
/// con probabilidad [pA] (la de verdad: la casa la aprieta).
Map<String, double> cuotasDeLaPelea(Fighter a, Fighter b, double pA, {required int asaltos}) {
  final double pa = probabilidadDeLaCasa(pA);
  final double pb = 1 - pa;
  // Cómo gana cada uno, con un poco de la mandíbula y la defensa del otro.
  final (koA0, subA0, decA0) = estiloDeVictoria(a);
  final (koB0, subB0, decB0) = estiloDeVictoria(b);
  final double koA = koA0 * (1.1 - b.chin / 400), koB = koB0 * (1.1 - a.chin / 400);
  final double subA = subA0 * (1.08 - b.takedownDefense / 400), subB = subB0 * (1.08 - a.takedownDefense / 400);
  double norm(double ko, double sub, double dec, double p, String q) {
    final double t = ko + sub + dec;
    return switch (q) { 'KO' => p * ko / t, 'SUB' => p * sub / t, _ => p * dec / t };
  }

  final Map<String, double> prob = {
    'ganador:A': pa,
    'ganador:B': pb,
    for (final q in ['KO', 'SUB', 'DEC']) 'metodo:A-$q': norm(koA, subA, decA0, pa, q),
    for (final q in ['KO', 'SUB', 'DEC']) 'metodo:B-$q': norm(koB, subB, decB0, pb, q),
  };
  // Cinco asaltos: más tiempo para acabar antes.
  double decision = prob['metodo:A-DEC']! + prob['metodo:B-DEC']!;
  final double fin = (1 - decision + (asaltos >= 5 ? 0.07 : 0)).clamp(0.2, 0.85);
  decision = 1 - fin;
  prob['jueces:si'] = decision;
  prob['jueces:no'] = fin;
  final List<double> reparto = repartoPorAsalto(asaltos);
  for (int r = 1; r <= asaltos; r++) {
    prob['asalto:R$r'] = fin * reparto[r - 1];
  }
  prob['asalto:DEC'] = decision;

  final Map<String, double> c = {};
  prob.forEach((k, p) {
    final Mercado m = Mercado.values.byName(k.split(':').first);
    c[k] = max(m == Mercado.ganador ? 1.02 : 1.10, cuotaConMargen(p, margenDelMercado(m)));
  });
  return c;
}

/// La opción de un mercado que pierde si gana [lado] ('A' o 'B'): para saber
/// si alguien ha apostado contra sí mismo.
bool vaContra(Mercado m, String opcion, String lado) {
  final String otro = lado == 'A' ? 'B' : 'A';
  return switch (m) {
    Mercado.ganador => opcion == otro,
    Mercado.metodo => opcion.startsWith('$otro-'),
    _ => false,
  };
}

// ── LA INTEGRIDAD ──────────────────────────────────────────────────────────

/// Lo que mira la unidad de integridad cuando alguien apuesta en su propia
/// pelea. Devuelve la probabilidad de que se abra una investigación.
///
/// Apostar en tu propia pelea está prohibido aunque sea a tu favor (riesgo
/// pequeño). Apostar en tu contra y perder es otra cosa: pesa haber perdido de
/// favorito, tirar la toalla, caer en el primer asalto, perder justo como
/// apostaste y cuánto dinero había en juego frente a tu bolsa.
double probDeInvestigacion({
  required bool enTuContra,
  required bool perdiste,
  required double tuCuota,
  required bool toalla,
  required bool primerAsalto,
  required bool clavado,
  required int apostado,
  required int bolsa,
}) {
  if (!enTuContra) return (0.08 + apostado / max(1, bolsa) * 0.15).clamp(0.08, 0.35);
  if (!perdiste) return 0.15;
  double p = 0.30;
  if (tuCuota <= 1.6) p += 0.2;
  if (tuCuota <= 1.3) p += 0.1;
  if (toalla) p += 0.3;
  if (primerAsalto) p += 0.1;
  if (clavado) p += 0.15;
  p += (apostado / max(1, bolsa)).clamp(0, 2) * 0.15;
  return p.clamp(0.2, 0.97);
}

/// Una investigación abierta por apuestas.
class InvestigacionDeApuestas {
  /// La pelea que se investiga ("Pedro Salinas vs Carlos Vega").
  final String pelea;

  /// Lo que pesan los indicios, de 0 a 1: decide cómo acaba.
  final double indicios;

  /// En tu contra o a tu favor.
  final bool enTuContra;
  final int apostado;
  final int cobrado;

  /// Avances que faltan para la resolución.
  int avances;

  InvestigacionDeApuestas({
    required this.pelea,
    required this.indicios,
    required this.enTuContra,
    required this.apostado,
    required this.cobrado,
    required this.avances,
  });

  Map<String, dynamic> toJson() =>
      {'p': pelea, 'i': indicios, 'c': enTuContra ? 1 : 0, 'a': apostado, 'co': cobrado, 'v': avances};

  static InvestigacionDeApuestas? fromJson(Object? raw) {
    if (raw is! Map || raw['p'] is! String) return null;
    return InvestigacionDeApuestas(
      pelea: raw['p'] as String,
      indicios: (raw['i'] as num?)?.toDouble() ?? 0.5,
      enTuContra: raw['c'] == 1,
      apostado: (raw['a'] as num?)?.toInt() ?? 0,
      cobrado: (raw['co'] as num?)?.toInt() ?? 0,
      avances: (raw['v'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Días de sanción si te declaran culpable de amañar una pelea.
int diasDeSancionPorAmano(double indicios) => indicios >= 0.8 ? 720 : (indicios >= 0.6 ? 365 : 180);
