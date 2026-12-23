// La vida después de la jaula. Al colgar los guantes no se acaba nada: puedes
// entrenar, sentarte en la mesa de comentaristas, montar tu propia promotora y
// llevar la carrera de otros como mánager, todo a la vez, como tantos ex
// campeones de verdad.
//
// Comentarista: una cadena te ficha según tu fama. Cada mes narras la estelar
// de su liga y te mojas con un pronóstico (quién y cómo). La pelea se disputa
// de verdad, con el motor, entre peleadores del mundo, y queda en su récord.
// Acertar contra las casas da credibilidad; fallar con el gran favorito la
// quita. Con credibilidad te renuevan o te ficha una cadena mayor; sin ella, a
// la calle. Si no narras tú, la narras sin mojarte.
//
// Promotor: la promotora es una empresa con su propia caja. Pagas la licencia,
// la jaula y el seguro, pones el capital, y de la caja salen las bolsas, el
// recinto, la producción, la oficina, tu equipo y tu sueldo; entran las
// entradas, la tele y el patrocinio. Montas tú los carteles o contratas a un
// matchmaker (y un equipo entero) que los propone o los organiza solo. Fichas
// a peleadores de las ligas pequeñas, a los de tu establo y a tus
// representados si quieren. Todo queda apuntado en las cuentas. Si la caja se
// hunde, cierras.
//
// Mánager: representas a peleadores del mundo y te llevas una comisión de lo
// que cobran. Viajas a ojear promesas (Brasil, Daguestán, Tailandia...), les
// buscas promotoras mejores y, si no les consigues peleas, se van.
//
// Sin interfaz (lib/despues_screen.dart; test/despues_test.dart).
import 'dart:math';

import 'agencia_pro.dart';
import 'fighter.dart';
import 'promotora_pro.dart';
import 'world_sim.dart' show nivelDe;

export 'agencia_pro.dart';
export 'promotora_pro.dart';

/// La fama con la que sales de la jaula, de 3 a 95: el legado, los cinturones y
/// los seguidores.
int famaAlRetirarte({required int legado, required int titulos, required int seguidores}) {
  final double redes = seguidores > 0 ? log(seguidores) / ln10 : 0;
  return (6 + legado / 5 + titulos * 7 + redes * 3).round().clamp(3, 95);
}

/// El mes absoluto (año * 12 + mes): para contar meses entre fechas.
int mesAbsoluto(int ano, int mes) => ano * 12 + mes;

// ── COMENTARISTA ──────────────────────────────────────────────────────────

enum MetodoPronosticado { ko, sumision, decision }

String nombreDelMetodoPronosticado(MetodoPronosticado m) => switch (m) {
      MetodoPronosticado.ko => 'KO/TKO',
      MetodoPronosticado.sumision => 'Sumisión',
      MetodoPronosticado.decision => 'Decisión',
    };

/// Cómo acabó, en los tres cajones del pronóstico.
MetodoPronosticado metodoDe(String winMethod) {
  // La descalificación va con el KO/TKO, como en los récords.
  if (isKoMethod(winMethod) || winMethod.toUpperCase().contains('DQ')) return MetodoPronosticado.ko;
  if (winMethod.toUpperCase().contains('SUB')) return MetodoPronosticado.sumision;
  return MetodoPronosticado.decision;
}

/// El código con el que se anota en el récord de un peleador del mundo.
String codigoDeMetodo(MetodoPronosticado m) => switch (m) {
      MetodoPronosticado.ko => 'KO',
      MetodoPronosticado.sumision => 'SUB',
      MetodoPronosticado.decision => 'DEC',
    };

/// Eventos de cada contrato con una cadena.
const int kEventosPorContrato = 12;

/// La pelea estelar que te toca narrar.
class PeleaComentada {
  final String a;
  final String b;
  final String peso;
  final String liga;
  final bool titulo;

  /// Probabilidad de que gane [a] según las casas, al firmarse.
  final double pA;

  const PeleaComentada(this.a, this.b, this.peso, this.liga, {this.titulo = false, this.pA = 0.5});

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 'w': peso, 'l': liga, 't': titulo, 'p': pA};

  static PeleaComentada fromJson(Map raw) => PeleaComentada(
        '${raw['a']}',
        '${raw['b']}',
        '${raw['w']}',
        '${raw['l']}',
        titulo: raw['t'] == true,
        pA: (raw['p'] as num?)?.toDouble() ?? 0.5,
      );
}

/// Lo que se mueve la credibilidad con un pronóstico. Acertar con el tapado
/// vale más; fallar con el gran favorito duele más; mojarse lo duplica todo.
int credibilidadPorPronostico({
  required bool acierto,
  required bool metodo,
  required double probDelElegido,
  required bool teMojas,
}) {
  final int d = acierto
      ? 4 + (probDelElegido < 0.4 ? 4 : 0) + (metodo ? 2 : 0)
      : -(3 + (probDelElegido > 0.7 ? 2 : 0));
  return teMojas ? d * 2 : d;
}

/// Lo que cobras por evento: según la liga y tu nombre.
int sueldoDeComentarista({required int prestigioLiga, required int fama}) =>
    (((prestigioLiga * 40 + fama * 25) / 50).round() * 50).clamp(800, 12000);

/// Qué pasa al acabar el contrato.
enum Renovacion { teSuben, renuevas, fuera }

Renovacion renovacionDeComentarista({required int credibilidad, required int relacion}) {
  if (credibilidad >= 70 && relacion >= 40) return Renovacion.teSuben;
  if (credibilidad >= 45 && relacion >= 30) return Renovacion.renuevas;
  return Renovacion.fuera;
}

class MesaDeComentarista {
  String cadena;
  int credibilidad;
  int relacion;
  int aciertos;
  int fallos;
  int eventosQueQuedan;
  int sueldo;
  PeleaComentada? proxima;

  /// Si la estelar de este mes ya está narrada.
  bool narradaEsteMes;

  /// Si la dejaste o no te renovaron.
  String? fin;

  MesaDeComentarista({
    required this.cadena,
    required this.sueldo,
    this.credibilidad = 50,
    this.relacion = 60,
    this.aciertos = 0,
    this.fallos = 0,
    this.eventosQueQuedan = kEventosPorContrato,
    this.proxima,
    this.narradaEsteMes = false,
    this.fin,
  });

  bool get activa => fin == null;

  Map<String, dynamic> toJson() => {
        'c': cadena,
        'cr': credibilidad,
        're': relacion,
        'a': aciertos,
        'fa': fallos,
        'q': eventosQueQuedan,
        's': sueldo,
        if (proxima != null) 'px': proxima!.toJson(),
        'n': narradaEsteMes,
        if (fin != null) 'fin': fin,
      };

  static MesaDeComentarista fromJson(Map raw) => MesaDeComentarista(
        cadena: '${raw['c'] ?? ''}',
        credibilidad: (raw['cr'] as num?)?.toInt() ?? 50,
        relacion: (raw['re'] as num?)?.toInt() ?? 60,
        aciertos: (raw['a'] as num?)?.toInt() ?? 0,
        fallos: (raw['fa'] as num?)?.toInt() ?? 0,
        eventosQueQuedan: (raw['q'] as num?)?.toInt() ?? kEventosPorContrato,
        sueldo: (raw['s'] as num?)?.toInt() ?? 0,
        proxima: raw['px'] is Map ? PeleaComentada.fromJson(raw['px'] as Map) : null,
        narradaEsteMes: raw['n'] == true,
        fin: raw['fin'] as String?,
      );
}

// ── PROMOTOR ──────────────────────────────────────────────────────────────

/// La licencia, la jaula y el seguro: se pagan una vez, de tu bolsillo.
const int kCosteDeArranque = 40000;

/// El capital con el que nace la caja de la promotora, también tuyo.
const int kCapitalInicial = 20000;

/// Lo que necesitas para montarla.
const int kParaMontarPromotora = kCosteDeArranque + kCapitalInicial;

/// Más de esto en números rojos al cerrar el mes y la promotora cierra.
const int kQuiebraDeLaPromotora = -20000;

/// La oficina, la gestoría y el seguro de la empresa, cada mes.
const int kGastosDeOficina = 1000;

/// Plantilla máxima.
const int kPlantillaMaxima = 40;

/// Peleas como mucho en un cartel.
const int kPeleasPorCartel = 7;

/// Lo que puedes gastar en promoción por evento.
const List<int> kPromocion = [0, 3000, 10000];

/// Quién te ayuda a llevar la promotora.
enum EquipoDePromotora { ninguno, matchmaker, completo }

String nombreDelEquipo(EquipoDePromotora e) => switch (e) {
      EquipoDePromotora.ninguno => 'Tú solo',
      EquipoDePromotora.matchmaker => 'Un matchmaker',
      EquipoDePromotora.completo => 'Equipo completo',
    };

String descripcionDelEquipo(EquipoDePromotora e) => switch (e) {
      EquipoDePromotora.ninguno => 'Montas tú los carteles y lo organizas todo.',
      EquipoDePromotora.matchmaker =>
        'Propone carteles equilibrados y, si se lo pides, organiza el evento del mes, renueva y ficha. Las buenas peleas venden algo más.',
      EquipoDePromotora.completo =>
        'Matchmaker, jefe de prensa y productor: elige recinto y promoción, vende más y abarata la producción.',
    };

/// Lo que cuesta al mes.
int costeDelEquipo(EquipoDePromotora e) => switch (e) {
      EquipoDePromotora.ninguno => 0,
      EquipoDePromotora.matchmaker => 2500,
      EquipoDePromotora.completo => 7000,
    };

/// Cuánto más se vende con él.
double demandaPorEquipo(EquipoDePromotora e) => switch (e) {
      EquipoDePromotora.ninguno => 1.0,
      EquipoDePromotora.matchmaker => 1.05,
      EquipoDePromotora.completo => 1.12,
    };

/// Lo que se ahorra en producción.
double produccionPorEquipo(EquipoDePromotora e) => e == EquipoDePromotora.completo ? 0.9 : 1.0;

/// El precio de la entrada.
int precioDeLaEntrada(int prestigio) => 20 + prestigio ~/ 2;

/// Los patrocinadores locales.
int patrocinioDelEvento(int prestigio) => 800 + prestigio * 120;

/// Lo que deja cada espectador en el bar y el merchandising.
const int kBarPorEspectador = 5;

/// El seguro médico de cada peleador que pisa la jaula.
const int kSeguroPorPeleador = 250;

/// Cuánta gente quiere ir: la promotora, el cartel, la promoción y si hay
/// cinturón en juego.
int demandaDelEvento({
  required int prestigio,
  required int tironDelCartel,
  required int promocion,
  required bool titulo,
  required Random rng,
}) {
  final double base = 200 + prestigio * 35 + tironDelCartel * 10 + promocion / 8 + (titulo ? 400 : 0);
  return (base * (0.85 + rng.nextDouble() * 0.3)).round();
}

/// El tirón de un peleador para vender entradas.
int tironDe(Fighter f) => (f.wins + f.kos * 0.6 + f.subs * 0.4 + (f.winStreak >= 3 ? 4 : 0)).round();

/// Una pelea del cartel.
class PeleaDelCartel {
  final String a;
  final String b;
  final bool titulo;
  const PeleaDelCartel(this.a, this.b, {this.titulo = false});

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 't': titulo};

  static PeleaDelCartel fromJson(Map raw) => PeleaDelCartel('${raw['a']}', '${raw['b']}', titulo: raw['t'] == true);
}

/// Una línea de las cuentas de la promotora.
class ApunteDeCaja {
  final int ano;
  final int mes;
  final String concepto;
  final int importe;
  const ApunteDeCaja(this.ano, this.mes, this.concepto, this.importe);

  Map<String, dynamic> toJson() => {'a': ano, 'm': mes, 'c': concepto, 'i': importe};

  static ApunteDeCaja fromJson(Map raw) => ApunteDeCaja((raw['a'] as num?)?.toInt() ?? 0,
      (raw['m'] as num?)?.toInt() ?? 0, '${raw['c']}', (raw['i'] as num?)?.toInt() ?? 0);
}

/// Los conceptos que son tuyos (no del negocio): no cuentan en el resultado.
/// El préstamo y su devolución son financiación, no negocio: los intereses sí.
const Set<String> kConceptosDelDueno = {'Capital', 'Retirada', 'Préstamo', 'Devolución'};

class Promotora {
  String nombre;
  String siglas;
  int prestigio;

  /// Los contratos con cada peleador (el orden es el de la plantilla).
  Map<String, ContratoDePeleador> contratos;

  /// Victorias seguidas en tu promotora.
  Map<String, int> rachas;

  /// Tus cinturones: peso → campeón.
  Map<String, String> campeones;
  int eventos;
  int mejorEntrada;

  /// La caja de la empresa (aparte de tu dinero).
  int caja;

  /// Lo que te pagas cada mes de la caja.
  int sueldoPropio;

  EquipoDePromotora equipo;

  /// Si el equipo organiza solo el evento de cada mes.
  bool organizaElEquipo;

  /// El cartel que estás montando para el próximo evento.
  List<PeleaDelCartel> cartel;

  /// El mes (absoluto) del último evento: uno al mes como mucho.
  int ultimoEvento;

  /// Las cuentas, lo más reciente al final.
  List<ApunteDeCaja> cuentas;

  /// Cerrada: quebró o la cerraste.
  String? fin;

  /// Tus aficionados, y por país.
  int fans;
  Map<String, int> fansPorPais;

  /// El país de casa y los países donde ya tienes licencia.
  String paisDeCasa;
  Set<String> licencias;

  /// La tele que te emite, y la oferta que tienes encima de la mesa.
  ContratoDeTele? tele;
  ContratoDeTele? ofertaDeTele;

  /// Eventos de este año (para la tele y los patrocinadores) y de qué año.
  int eventosDelAno;
  int anoDeLosEventos;

  List<PatrocinioDePromotora> patrocinios;
  PatrocinioDePromotora? ofertaDePatrocinio;

  Set<PuestoDePersonal> personal;

  /// Lo que debes al banco.
  int deuda;

  /// El bono de la pelea de la noche y de la actuación de la noche.
  int bonoDeLaNoche;

  /// Ligas grandes que quieren a uno de los tuyos: nombre → (siglas, rescisión).
  Map<String, (String, int)> ofertasDeFuera;

  /// Los ganadores de tus series de aspirantes, esperando contrato.
  List<String> ganadoresDeLasSeries;

  /// Si ya superaste a la UFA en prestigio.
  bool superasteALaUfa;

  /// Las categorías de peso en las que montas peleas. Vacío en las partidas de
  /// antes: entonces cuentan los pesos de tu plantilla.
  List<String> pesos;

  /// La cara de la promotora: la estrella con la que vendes todo.
  String? cara;

  /// Los que se van a una grande tras una última pelea en casa: nombre →
  /// (siglas, rescisión, mes absoluto límite).
  Map<String, (String, int, int)> despedidas;

  /// Tu torneo, si hay uno en marcha.
  TorneoDePromotora? torneo;

  /// Torneos que has terminado y peleadores que vendiste a la UFA.
  int torneosCelebrados;
  int vendidosALaUfa;

  /// El récord de campeones a la vez.
  int masCampeones;

  Promotora({
    required this.nombre,
    required this.siglas,
    this.prestigio = 5,
    Map<String, ContratoDePeleador>? contratos,
    Map<String, int>? rachas,
    Map<String, String>? campeones,
    this.eventos = 0,
    this.mejorEntrada = 0,
    this.caja = 0,
    this.sueldoPropio = 0,
    this.equipo = EquipoDePromotora.ninguno,
    this.organizaElEquipo = false,
    List<PeleaDelCartel>? cartel,
    this.ultimoEvento = -1,
    List<ApunteDeCaja>? cuentas,
    this.fin,
    this.fans = 300,
    Map<String, int>? fansPorPais,
    this.paisDeCasa = kPaisDeCasaPorDefecto,
    Set<String>? licencias,
    this.tele,
    this.ofertaDeTele,
    this.eventosDelAno = 0,
    this.anoDeLosEventos = 0,
    List<PatrocinioDePromotora>? patrocinios,
    this.ofertaDePatrocinio,
    Set<PuestoDePersonal>? personal,
    this.deuda = 0,
    this.bonoDeLaNoche = 0,
    Map<String, (String, int)>? ofertasDeFuera,
    List<String>? ganadoresDeLasSeries,
    this.superasteALaUfa = false,
    List<String>? pesos,
    this.cara,
    Map<String, (String, int, int)>? despedidas,
    this.torneo,
    this.torneosCelebrados = 0,
    this.vendidosALaUfa = 0,
    this.masCampeones = 0,
  })  : contratos = contratos ?? {},
        despedidas = despedidas ?? {},
        pesos = pesos ?? [],
        rachas = rachas ?? {},
        campeones = campeones ?? {},
        cartel = cartel ?? [],
        cuentas = cuentas ?? [],
        fansPorPais = fansPorPais ?? {},
        licencias = licencias ?? {paisDeCasa},
        patrocinios = patrocinios ?? [],
        personal = personal ?? {},
        ofertasDeFuera = ofertasDeFuera ?? {},
        ganadoresDeLasSeries = ganadoresDeLasSeries ?? [];

  bool get activa => fin == null;

  /// La plantilla, por orden de firma.
  List<String> get plantilla => contratos.keys.toList();

  /// Lo pactado por pelea con cada uno.
  Map<String, int> get bolsas => {for (final e in contratos.entries) e.key: e.value.bolsa};

  bool tiene(PuestoDePersonal p) => personal.contains(p);

  /// Apunta un movimiento de caja.
  void apuntar(int ano, int mes, String concepto, int importe) {
    if (importe == 0) return;
    caja += importe;
    cuentas.add(ApunteDeCaja(ano, mes, concepto, importe));
    if (cuentas.length > 600) cuentas.removeRange(0, cuentas.length - 600);
  }

  /// Lo que dejó el negocio (sin tu capital ni tus retiradas) en un año, por
  /// concepto.
  Map<String, int> resumenDelAno(int ano) {
    final Map<String, int> r = {};
    for (final c in cuentas.where((c) => c.ano == ano)) {
      r[c.concepto] = (r[c.concepto] ?? 0) + c.importe;
    }
    return r;
  }

  /// El resultado del negocio en un año: ingresos menos gastos.
  int resultadoDelAno(int ano) => cuentas
      .where((c) => c.ano == ano && !kConceptosDelDueno.contains(c.concepto))
      .fold(0, (a, c) => a + c.importe);

  /// Lo que ha dejado el negocio desde que existe.
  int get balance => cuentas.where((c) => !kConceptosDelDueno.contains(c.concepto)).fold(0, (a, c) => a + c.importe);

  Map<String, dynamic> toJson() => {
        'n': nombre,
        's': siglas,
        'p': prestigio,
        'k': {for (final e in contratos.entries) e.key: e.value.toJson()},
        'r': rachas,
        'c': campeones,
        'e': eventos,
        'm': mejorEntrada,
        'caja': caja,
        'su': sueldoPropio,
        'eq': equipo.name,
        'auto': organizaElEquipo,
        'ca': [for (final p in cartel) p.toJson()],
        'ue': ultimoEvento,
        'cu': [for (final c in cuentas) c.toJson()],
        if (fin != null) 'fin': fin,
        'fa': fans,
        'fp': fansPorPais,
        'pc': paisDeCasa,
        'li': licencias.toList(),
        if (tele != null) 'tv': tele!.toJson(),
        if (ofertaDeTele != null) 'otv': ofertaDeTele!.toJson(),
        'ea': eventosDelAno,
        'aa': anoDeLosEventos,
        'pa': [for (final x in patrocinios) x.toJson()],
        if (ofertaDePatrocinio != null) 'opa': ofertaDePatrocinio!.toJson(),
        'pe': [for (final x in personal) x.name],
        'de': deuda,
        'bo': bonoDeLaNoche,
        'of': {for (final e in ofertasDeFuera.entries) e.key: [e.value.$1, e.value.$2]},
        'gs': ganadoresDeLasSeries,
        'ufa': superasteALaUfa,
        'ps': pesos,
        if (cara != null) 'cara': cara,
        'dsp': {for (final e in despedidas.entries) e.key: [e.value.$1, e.value.$2, e.value.$3]},
        if (torneo != null) 'tor': torneo!.toJson(),
        'tc': torneosCelebrados,
        'vu': vendidosALaUfa,
        'mc': masCampeones,
      };

  static Promotora fromJson(Map raw) {
    final Map<String, ContratoDePeleador> contratos = {
      for (final e in ((raw['k'] as Map?) ?? const {}).entries)
        if (e.value is Map) '${e.key}': ContratoDePeleador.fromJson(e.value as Map),
    };
    // La primera versión guardaba la plantilla y las bolsas sueltas.
    if (contratos.isEmpty) {
      final Map bolsas = (raw['b'] as Map?) ?? const {};
      for (final x in (raw['pl'] as List? ?? const [])) {
        contratos['$x'] = ContratoDePeleador(peleas: 2, bolsa: (bolsas['$x'] as num?)?.toInt() ?? 500, desde: 0);
      }
    }
    return Promotora(
      nombre: '${raw['n']}',
      siglas: '${raw['s']}',
      prestigio: (raw['p'] as num?)?.toInt() ?? 5,
      contratos: contratos,
      rachas: {for (final e in ((raw['r'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
      campeones: {for (final e in ((raw['c'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'},
      eventos: (raw['e'] as num?)?.toInt() ?? 0,
      mejorEntrada: (raw['m'] as num?)?.toInt() ?? 0,
      caja: (raw['caja'] as num?)?.toInt() ?? 0,
      sueldoPropio: (raw['su'] as num?)?.toInt() ?? 0,
      equipo: EquipoDePromotora.values.firstWhere((e) => e.name == raw['eq'], orElse: () => EquipoDePromotora.ninguno),
      organizaElEquipo: raw['auto'] == true,
      cartel: [
        for (final x in (raw['ca'] as List? ?? const []))
          if (x is Map) PeleaDelCartel.fromJson(x),
      ],
      ultimoEvento: (raw['ue'] as num?)?.toInt() ?? -1,
      cuentas: [
        for (final x in (raw['cu'] as List? ?? const []))
          if (x is Map) ApunteDeCaja.fromJson(x),
      ],
      fin: raw['fin'] as String?,
      fans: (raw['fa'] as num?)?.toInt() ?? 300,
      fansPorPais: {for (final e in ((raw['fp'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
      paisDeCasa: (raw['pc'] as String?) ?? kPaisDeCasaPorDefecto,
      licencias: raw['li'] is List ? {for (final x in raw['li'] as List) '$x'} : null,
      tele: raw['tv'] is Map ? ContratoDeTele.fromJson(raw['tv'] as Map) : null,
      ofertaDeTele: raw['otv'] is Map ? ContratoDeTele.fromJson(raw['otv'] as Map) : null,
      eventosDelAno: (raw['ea'] as num?)?.toInt() ?? 0,
      anoDeLosEventos: (raw['aa'] as num?)?.toInt() ?? 0,
      patrocinios: [
        for (final x in (raw['pa'] as List? ?? const []))
          if (x is Map) PatrocinioDePromotora.fromJson(x),
      ],
      ofertaDePatrocinio: raw['opa'] is Map ? PatrocinioDePromotora.fromJson(raw['opa'] as Map) : null,
      personal: {
        for (final x in (raw['pe'] as List? ?? const []))
          ...PuestoDePersonal.values.where((p) => p.name == x),
      },
      deuda: (raw['de'] as num?)?.toInt() ?? 0,
      bonoDeLaNoche: (raw['bo'] as num?)?.toInt() ?? 0,
      ofertasDeFuera: {
        for (final e in ((raw['of'] as Map?) ?? const {}).entries)
          if (e.value is List && (e.value as List).length == 2)
            '${e.key}': ('${(e.value as List)[0]}', ((e.value as List)[1] as num).toInt()),
      },
      ganadoresDeLasSeries: [for (final x in (raw['gs'] as List? ?? const [])) '$x'],
      superasteALaUfa: raw['ufa'] == true,
      pesos: [for (final x in (raw['ps'] as List? ?? const [])) '$x'],
      cara: raw['cara'] as String?,
      despedidas: {
        for (final e in ((raw['dsp'] as Map?) ?? const {}).entries)
          if (e.value is List && (e.value as List).length == 3)
            '${e.key}': (
              '${(e.value as List)[0]}',
              ((e.value as List)[1] as num).toInt(),
              ((e.value as List)[2] as num).toInt(),
            ),
      },
      torneo: raw['tor'] is Map ? TorneoDePromotora.fromJson(raw['tor'] as Map) : null,
      torneosCelebrados: (raw['tc'] as num?)?.toInt() ?? 0,
      vendidosALaUfa: (raw['vu'] as num?)?.toInt() ?? 0,
      masCampeones: (raw['mc'] as num?)?.toInt() ?? 0,
    );
  }
}

/// El premio de un torneo de [cuantos] para una promotora de [prestigio]: lo
/// que se lleva el ganador, de tu caja.
int premioDelTorneo(int prestigio, int cuantos) =>
    ((cuantos * 1500 + prestigio * prestigio * 3 * cuantos) / 500).round() * 500;

/// Lo que vende la cara de la promotora cuando pelea: un 10%, y un 5% más por
/// cada victoria seguida contigo (hasta un 25% más).
double tironDeLaCara(int racha) => 1.10 + (racha * 0.05).clamp(0.0, 0.25);

/// La última pelea en casa de quien se va a una grande vende un 25% más.
const double kDemandaPorDespedida = 1.25;

/// Las peleas del torneo venden un 15% más; la final, un 30%.
const double kDemandaPorTorneo = 1.15;
const double kDemandaPorFinalDelTorneo = 1.30;

/// El torneo de tu promotora: un cuadro de cuatro u ocho en un peso, ronda a
/// ronda en tus eventos. Quien lo gana se lleva el premio y pide el título.
class TorneoDePromotora {
  final String peso;

  /// El cuadro en orden: 1 contra 2, 3 contra 4...
  final List<String> cuadro;

  /// Los que siguen vivos en la ronda de ahora, en orden de cuadro.
  List<String> vivos;

  /// Los que ya han ganado su pelea de esta ronda.
  List<String> pasan;

  /// Ronda 1 = la primera; con ocho, 1 cuartos, 2 semifinales, 3 final.
  int ronda;

  final int premio;
  final int desde;

  /// Las rondas ya jugadas, para el cuadro: "A gana a B".
  List<String> resultados;

  TorneoDePromotora({
    required this.peso,
    required this.cuadro,
    List<String>? vivos,
    List<String>? pasan,
    this.ronda = 1,
    required this.premio,
    required this.desde,
    List<String>? resultados,
  })  : vivos = vivos ?? [...cuadro],
        pasan = pasan ?? [],
        resultados = resultados ?? [];

  int get rondas => cuadro.length == 8 ? 3 : 2;

  bool get enLaFinal => vivos.length == 2;

  String get nombreDeLaRonda => vivos.length == 2 ? 'Final' : (vivos.length == 4 ? 'Semifinales' : 'Cuartos');

  /// Los cruces de la ronda de ahora que faltan por pelear.
  List<(String, String)> get crucesPendientes => [
        for (int i = 0; i + 1 < vivos.length; i += 2)
          if (!pasan.contains(vivos[i]) && !pasan.contains(vivos[i + 1])) (vivos[i], vivos[i + 1]),
      ];

  /// El campeón, cuando ya no queda nadie más.
  String? get ganador => vivos.length == 1 ? vivos.first : null;

  /// Si [a] contra [b] es un cruce pendiente del torneo.
  bool esCruce(String a, String b) => crucesPendientes.any((c) => (c.$1 == a && c.$2 == b) || (c.$1 == b && c.$2 == a));

  Map<String, dynamic> toJson() => {
        'p': peso,
        'c': cuadro,
        'v': vivos,
        'pa': pasan,
        'r': ronda,
        'pr': premio,
        'd': desde,
        're': resultados,
      };

  static TorneoDePromotora fromJson(Map raw) => TorneoDePromotora(
        peso: '${raw['p']}',
        cuadro: [for (final x in (raw['c'] as List? ?? const [])) '$x'],
        vivos: [for (final x in (raw['v'] as List? ?? const [])) '$x'],
        pasan: [for (final x in (raw['pa'] as List? ?? const [])) '$x'],
        ronda: (raw['r'] as num?)?.toInt() ?? 1,
        premio: (raw['pr'] as num?)?.toInt() ?? 0,
        desde: (raw['d'] as num?)?.toInt() ?? 0,
        resultados: [for (final x in (raw['re'] as List? ?? const [])) '$x'],
      );
}

/// El nombre de tu promotora: tu apellido.
(String, String) nombreDePromotora(String tuNombre) {
  final List<String> partes = tuNombre.trim().split(RegExp(r'\s+'));
  final String apellido = partes.length > 1 ? partes.last : partes.first;
  final String nombre = '$apellido Fighting Championship';
  final String inicial = apellido.isEmpty ? 'X' : apellido[0].toUpperCase();
  return (nombre, '${inicial}FC');
}

/// Lo que dejó un evento de tu promotora.
class CuentasDelEvento {
  final int publico;
  final int entradas;
  final int tv;
  final int patrocinio;
  final int bar;
  final int bolsas;
  final int recinto;
  final int produccion;
  final int promocion;
  final int seguro;
  final int comision;
  final int viajes;
  final int licencia;
  final int canon;
  final int ppv;
  final int bonos;
  final List<String> peleas;
  final List<String> avisos;

  const CuentasDelEvento({
    required this.publico,
    required this.entradas,
    required this.tv,
    required this.patrocinio,
    required this.bar,
    required this.bolsas,
    required this.recinto,
    required this.produccion,
    required this.promocion,
    required this.seguro,
    this.comision = 0,
    this.viajes = 0,
    this.licencia = 0,
    this.canon = 0,
    this.ppv = 0,
    this.bonos = 0,
    required this.peleas,
    required this.avisos,
  });

  int get ingresos => entradas + tv + patrocinio + bar + canon + ppv;
  int get gastos => bolsas + recinto + produccion + promocion + seguro + comision + viajes + licencia + bonos;
  int get resultado => ingresos - gastos;

  Map<String, dynamic> toJson() => {
        'n': [publico, entradas, tv, patrocinio, bar, bolsas, recinto, produccion, promocion, seguro, comision, viajes,
          licencia, canon, ppv, bonos],
        'p': peleas,
        'a': avisos,
      };

  static CuentasDelEvento? fromJson(Object? raw) {
    if (raw is! Map || raw['n'] is! List || (raw['n'] as List).length < 16) return null;
    final List<int> n = [for (final x in raw['n'] as List) (x as num).toInt()];
    return CuentasDelEvento(
      publico: n[0],
      entradas: n[1],
      tv: n[2],
      patrocinio: n[3],
      bar: n[4],
      bolsas: n[5],
      recinto: n[6],
      produccion: n[7],
      promocion: n[8],
      seguro: n[9],
      comision: n[10],
      viajes: n[11],
      licencia: n[12],
      canon: n[13],
      ppv: n[14],
      bonos: n[15],
      peleas: [for (final x in (raw['p'] as List? ?? const [])) '$x'],
      avisos: [for (final x in (raw['a'] as List? ?? const [])) '$x'],
    );
  }
}

// ── MÁNAGER DE PELEADORES ─────────────────────────────────────────────────

/// Comisiones que puedes cobrar: cuanto más alta, menos quieren firmar.
const List<int> kComisiones = [10, 15, 20];

/// Meses sin pelear tras los que tu representado busca otro mánager.
const int kMesesSinPelearParaIrse = 8;

/// Meses entre un viaje de ojeo y el siguiente.
const int kMesesEntreViajes = 3;

/// Peleadores que puedes llevar a la vez, según tu fama.
int representadosMaximos(int fama) => (4 + fama ~/ 15).clamp(4, 10);

/// La fama que necesitas para que alguien firme contigo como mánager.
int famaQuePide(Fighter f) => ((nivelDe(f) - 56) * 2.5).round().clamp(0, 70);

class Representado {
  /// Mes (absoluto) en que firmó contigo.
  final int desde;
  int comision;
  int mesesSinPelear;

  /// El último mes (absoluto) en que le intentaste subir de liga.
  int ultimoIntento;

  /// Mes (absoluto) en que acaba vuestro contrato.
  int hasta;

  /// Lo contento que está contigo, de 0 a 100.
  int satisfaccion;

  /// Últimos meses (absolutos) en que le buscaste pelea, patrocinio,
  /// campamento o medios.
  int ultimaBusqueda;
  int ultimoPatrocinio;
  int ultimoCampamento;
  int ultimosMedios;

  Representado({
    required this.desde,
    this.comision = 10,
    this.mesesSinPelear = 0,
    this.ultimoIntento = -99,
    int? hasta,
    this.satisfaccion = 65,
    this.ultimaBusqueda = -99,
    this.ultimoPatrocinio = -99,
    this.ultimoCampamento = -99,
    this.ultimosMedios = -99,
  }) : hasta = hasta ?? desde + kMesesDeRepresentacion;

  Map<String, dynamic> toJson() => {
        'd': desde,
        'c': comision,
        'm': mesesSinPelear,
        'u': ultimoIntento,
        'h': hasta,
        's': satisfaccion,
        'b': ultimaBusqueda,
        'p': ultimoPatrocinio,
        'k': ultimoCampamento,
        'x': ultimosMedios,
      };

  static Representado fromJson(Map raw) {
    final int desde = (raw['d'] as num?)?.toInt() ?? 0;
    return Representado(
      desde: desde,
      comision: (raw['c'] as num?)?.toInt() ?? 10,
      mesesSinPelear: (raw['m'] as num?)?.toInt() ?? 0,
      ultimoIntento: (raw['u'] as num?)?.toInt() ?? -99,
      hasta: (raw['h'] as num?)?.toInt() ?? desde + kMesesDeRepresentacion,
      satisfaccion: (raw['s'] as num?)?.toInt() ?? 65,
      ultimaBusqueda: (raw['b'] as num?)?.toInt() ?? -99,
      ultimoPatrocinio: (raw['p'] as num?)?.toInt() ?? -99,
      ultimoCampamento: (raw['k'] as num?)?.toInt() ?? -99,
      ultimosMedios: (raw['x'] as num?)?.toInt() ?? -99,
    );
  }
}

/// A dónde se puede ir a ojear.
class DestinoDeOjeo {
  final String nombre;
  final List<String> paises;
  final int coste;
  const DestinoDeOjeo(this.nombre, this.paises, this.coste);
}

const List<DestinoDeOjeo> kDestinosDeOjeo = [
  DestinoDeOjeo('España y Portugal', ['España', 'Portugal'], 1500),
  DestinoDeOjeo('Europa', [
    'Francia', 'Reino Unido', 'Irlanda', 'Polonia', 'Italia', 'Alemania', 'Suecia', 'Países Bajos',
    'Chequia', 'Croacia', 'Serbia', 'Bélgica', 'Austria', 'Noruega', 'Dinamarca', 'Bosnia', 'Ucrania',
  ], 3500),
  DestinoDeOjeo('Brasil', ['Brasil'], 5000),
  DestinoDeOjeo('Daguestán y el Cáucaso', ['Rusia', 'Georgia', 'Armenia', 'Kazajistán', 'Uzbekistán', 'Azerbaiyán'], 5500),
  DestinoDeOjeo('Estados Unidos y México', ['EE.UU.', 'México', 'Canadá'], 6000),
  DestinoDeOjeo('Asia', ['Japón', 'China', 'Tailandia', 'Corea del Sur', 'Filipinas', 'Kirguistán'], 6500),
];

class Agencia {
  Map<String, Representado> representados;

  /// Las promesas que viste en tus viajes, para ficharlas.
  List<String> ojeados;

  /// Mes (absoluto) del último viaje.
  int ultimoViaje;

  /// Lo que has ganado en comisiones.
  int ganado;

  /// La comisión que ofreces a los nuevos.
  int comision;

  String? fin;

  /// El nombre de tu agencia, de 0 a 100.
  int fama;

  Map<PuestoDeAgencia, int> personal;

  /// Destinos con un ojeador fijo.
  Set<String> ojeadoresFijos;

  /// Ofertas de pelea encima de la mesa y peleas ya pactadas.
  List<OfertaDePelea> ofertas;
  List<OfertaDePelea> pactadas;

  List<PatrocinioDeCliente> patrocinios;

  /// Las cuentas de la agencia (el dinero es tuyo; esto es el detalle).
  List<ApunteDeCaja> cuentas;

  /// Cinturones que han ganado los tuyos.
  int titulos;

  Agencia({
    Map<String, Representado>? representados,
    List<String>? ojeados,
    this.ultimoViaje = -99,
    this.ganado = 0,
    this.comision = 10,
    this.fin,
    this.fama = 10,
    Map<PuestoDeAgencia, int>? personal,
    Set<String>? ojeadoresFijos,
    List<OfertaDePelea>? ofertas,
    List<OfertaDePelea>? pactadas,
    List<PatrocinioDeCliente>? patrocinios,
    List<ApunteDeCaja>? cuentas,
    this.titulos = 0,
  })  : representados = representados ?? {},
        ojeados = ojeados ?? [],
        personal = personal ?? {},
        ojeadoresFijos = ojeadoresFijos ?? {},
        ofertas = ofertas ?? [],
        pactadas = pactadas ?? [],
        patrocinios = patrocinios ?? [],
        cuentas = cuentas ?? [];

  bool get activa => fin == null;

  int cuantos(PuestoDeAgencia p) => personal[p] ?? 0;

  void apuntar(int ano, int mes, String concepto, int importe) {
    if (importe == 0) return;
    cuentas.add(ApunteDeCaja(ano, mes, concepto, importe));
    if (cuentas.length > 600) cuentas.removeRange(0, cuentas.length - 600);
  }

  Map<String, int> resumenDelAno(int ano) {
    final Map<String, int> r = {};
    for (final c in cuentas.where((c) => c.ano == ano)) {
      r[c.concepto] = (r[c.concepto] ?? 0) + c.importe;
    }
    return r;
  }

  int resultadoDelAno(int ano) => cuentas.where((c) => c.ano == ano).fold(0, (a, c) => a + c.importe);

  Map<String, dynamic> toJson() => {
        'r': {for (final e in representados.entries) e.key: e.value.toJson()},
        'o': ojeados,
        'v': ultimoViaje,
        'g': ganado,
        'c': comision,
        if (fin != null) 'fin': fin,
        'f': fama,
        'pe': {for (final e in personal.entries) e.key.name: e.value},
        'oj': ojeadoresFijos.toList(),
        'of': [for (final x in ofertas) x.toJson()],
        'pa': [for (final x in pactadas) x.toJson()],
        'pt': [for (final x in patrocinios) x.toJson()],
        'cu': [for (final x in cuentas) x.toJson()],
        't': titulos,
      };

  static Agencia fromJson(Map raw) => Agencia(
        representados: {
          for (final e in ((raw['r'] as Map?) ?? const {}).entries)
            if (e.value is Map) '${e.key}': Representado.fromJson(e.value as Map),
        },
        ojeados: [for (final x in (raw['o'] as List? ?? const [])) '$x'],
        ultimoViaje: (raw['v'] as num?)?.toInt() ?? -99,
        ganado: (raw['g'] as num?)?.toInt() ?? 0,
        comision: (raw['c'] as num?)?.toInt() ?? 10,
        fin: raw['fin'] as String?,
        fama: (raw['f'] as num?)?.toInt() ?? 10,
        personal: {
          for (final e in ((raw['pe'] as Map?) ?? const {}).entries)
            for (final p in PuestoDeAgencia.values.where((p) => p.name == e.key)) p: (e.value as num).toInt(),
        },
        ojeadoresFijos: {for (final x in (raw['oj'] as List? ?? const [])) '$x'},
        ofertas: [
          for (final x in (raw['of'] as List? ?? const []))
            if (x is Map) OfertaDePelea.fromJson(x),
        ],
        pactadas: [
          for (final x in (raw['pa'] as List? ?? const []))
            if (x is Map) OfertaDePelea.fromJson(x),
        ],
        patrocinios: [
          for (final x in (raw['pt'] as List? ?? const []))
            if (x is Map) PatrocinioDeCliente.fromJson(x),
        ],
        cuentas: [
          for (final x in (raw['cu'] as List? ?? const []))
            if (x is Map) ApunteDeCaja.fromJson(x),
        ],
        titulos: (raw['t'] as num?)?.toInt() ?? 0,
      );
}

// ── LA SEGUNDA VIDA ───────────────────────────────────────────────────────

class SegundaVida {
  int desde;
  int fama;
  MesaDeComentarista? mesa;
  Promotora? promotora;
  Agencia? agencia;

  /// Lo último que ha pasado, lo más reciente primero.
  List<String> diario;

  /// Lo que ha entrado en tu bolsillo (sueldos, comisiones, retiradas) menos
  /// lo que has puesto.
  int ganado;

  /// Las metas de tus negocios ya cumplidas (lib/metas_de_negocio.dart).
  Set<String> logros;

  /// Tu legado: los negocios que cerraste o vendiste, en una línea cada uno.
  List<String> legado;

  SegundaVida({
    required this.desde,
    required this.fama,
    this.mesa,
    this.promotora,
    this.agencia,
    List<String>? diario,
    this.ganado = 0,
    Set<String>? logros,
    List<String>? legado,
  })  : diario = diario ?? [],
        logros = logros ?? {},
        legado = legado ?? [];

  /// Si tienes algún oficio en marcha.
  bool get algoEnMarcha => (mesa?.activa ?? false) || (promotora?.activa ?? false) || (agencia?.activa ?? false);

  void apunta(String linea) {
    diario.insert(0, linea);
    if (diario.length > 40) diario.removeRange(40, diario.length);
  }

  Map<String, dynamic> toJson() => {
        'd': desde,
        'f': fama,
        if (mesa != null) 'mesa': mesa!.toJson(),
        if (promotora != null) 'pr': promotora!.toJson(),
        if (agencia != null) 'ag': agencia!.toJson(),
        'di': diario,
        'g': ganado,
        'lo': logros.toList(),
        'le': legado,
      };

  static SegundaVida fromJson(Map raw) {
    final v = SegundaVida(
      desde: (raw['d'] as num?)?.toInt() ?? 0,
      fama: (raw['f'] as num?)?.toInt() ?? 10,
      mesa: raw['mesa'] is Map ? MesaDeComentarista.fromJson(raw['mesa'] as Map) : null,
      promotora: raw['pr'] is Map ? Promotora.fromJson(raw['pr'] as Map) : null,
      agencia: raw['ag'] is Map ? Agencia.fromJson(raw['ag'] as Map) : null,
      diario: [for (final x in (raw['di'] as List? ?? const [])) '$x'],
      ganado: (raw['g'] as num?)?.toInt() ?? 0,
      logros: {for (final x in (raw['lo'] as List? ?? const [])) '$x'},
      legado: [for (final x in (raw['le'] as List? ?? const [])) '$x'],
    );
    // Las partidas de la primera versión tenían un solo oficio, con los datos
    // de la mesa en la raíz y la promotora sin caja propia.
    if (raw['o'] == 'comentarista' && v.mesa == null) {
      v.mesa = MesaDeComentarista.fromJson(raw)..fin = raw['fin'] as String?;
    }
    if (raw['o'] == 'promotor' && v.promotora != null && raw['fin'] is String) {
      v.promotora!.fin ??= raw['fin'] as String;
    }
    return v;
  }
}

/// Lo que pasó en la pelea que narraste.
class PeleaNarrada {
  final String ganador;
  final String perdedor;
  final MetodoPronosticado metodo;
  final int asalto;
  final bool acertaste;
  final bool clavasteElMetodo;
  final int credibilidad;
  final String? momento;
  final String? renovacion;

  const PeleaNarrada({
    required this.ganador,
    required this.perdedor,
    required this.metodo,
    required this.asalto,
    required this.acertaste,
    required this.clavasteElMetodo,
    required this.credibilidad,
    this.momento,
    this.renovacion,
  });
}
