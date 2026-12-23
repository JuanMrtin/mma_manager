// El mercado de promotoras vivo. Las ligas no son eternas: una se hunde y deja
// a todos sus peleadores en la calle, a otra la compra un fondo y durante unos
// años paga el doble y ficha a los mejores de las demás, dos pequeñas de la
// misma región se fusionan, y las ricas asaltan las plantillas de otras. Tu
// contrato y tu plan de carrera dependen de eso.
//
// Es opcional: se elige al crear la partida (opciones avanzadas). Las ligas
// que sostienen el juego —la amateur, las de entrada, la Contender, la UFA y
// las del Grand Prix— no quiebran ni se fusionan. Sin interfaz
// (test/mercado_test.dart).
import 'dart:math';

import 'league.dart';

/// Las que no quiebran ni se fusionan: la carrera pasa por ellas.
const Set<String> kLigasProtegidas = {'IMAF', 'AFL', 'WOW', 'DWC', 'UFA', 'PFC', 'RIZ', 'ONI'};

/// Las que no puede comprar un fondo (la amateur, la Contender y la cima).
const Set<String> kLigasNoComprables = {'IMAF', 'AFL', 'DWC', 'UFA'};

/// Probabilidad al mes de que se mueva algo en el mercado.
const double kMovimientoPorMes = 0.035;

enum TipoDeMovimiento { quiebra, relanzamiento, fondo, finDelDinero, fusion, guerraDeFichajes }

class EstadoDeLiga {
  bool activa;

  /// El año en que vuelve una liga quebrada (0 si no vuelve: absorbida).
  int vuelve;

  /// Lo que gana (o pierde) de prestigio sobre el suyo, y por cuánto se
  /// multiplican sus bolsas.
  int bonusPrestigio;
  double multBolsa;

  /// Hasta qué año dura el dinero del fondo, o la penitencia tras volver.
  int hasta;

  /// En quién se fusionó, si la absorbieron.
  String? absorbidaPor;

  /// Tocada: se le acabó el dinero y puede hundirse.
  bool tocada;

  EstadoDeLiga({
    this.activa = true,
    this.vuelve = 0,
    this.bonusPrestigio = 0,
    this.multBolsa = 1.0,
    this.hasta = 0,
    this.absorbidaPor,
    this.tocada = false,
  });

  Map<String, dynamic> toJson() => {
        if (!activa) 'a': false,
        if (vuelve != 0) 'v': vuelve,
        if (bonusPrestigio != 0) 'p': bonusPrestigio,
        if (multBolsa != 1.0) 'b': multBolsa,
        if (hasta != 0) 'h': hasta,
        if (absorbidaPor != null) 'f': absorbidaPor,
        if (tocada) 't': true,
      };

  static EstadoDeLiga fromJson(Map raw) => EstadoDeLiga(
        activa: raw['a'] != false,
        vuelve: (raw['v'] as num?)?.toInt() ?? 0,
        bonusPrestigio: (raw['p'] as num?)?.toInt() ?? 0,
        multBolsa: (raw['b'] as num?)?.toDouble() ?? 1.0,
        hasta: (raw['h'] as num?)?.toInt() ?? 0,
        absorbidaPor: raw['f'] as String?,
        tocada: raw['t'] == true,
      );
}

class MovimientoDelMercado {
  final TipoDeMovimiento tipo;
  final String liga;
  final String otra;
  final int ano, mes;
  final String texto;

  /// Como en las noticias, enero podía llegar (y está guardado) como mes 13.
  const MovimientoDelMercado(this.tipo, this.liga, this.otra, int ano, int mes, this.texto)
      : ano = mes > 12 ? ano + 1 : ano,
        mes = mes > 12 ? mes - 12 : mes;

  Map<String, dynamic> toJson() => {'t': tipo.name, 'l': liga, 'o': otra, 'a': ano, 'm': mes, 'x': texto};

  static MovimientoDelMercado? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final TipoDeMovimiento? t = TipoDeMovimiento.values.where((x) => x.name == raw['t']).firstOrNull;
    if (t == null) return null;
    return MovimientoDelMercado(t, raw['l'] as String? ?? '', raw['o'] as String? ?? '',
        (raw['a'] as num?)?.toInt() ?? 0, (raw['m'] as num?)?.toInt() ?? 0, raw['x'] as String? ?? '');
  }
}

// ── Las ligas con su estado ────────────────────────────────────────────────

/// El prestigio y la bolsa de fábrica de cada liga, para poder volver a ellos.
final Map<String, (int, int)> _deFabrica = {};

void _anotarDeFabrica() {
  for (final l in availableLeagues) {
    _deFabrica.putIfAbsent(l.acronym, () => (l.prestige, l.basePurse));
  }
}

/// Pone a cada liga el prestigio y la bolsa que le da el mercado de esta
/// partida (o los de fábrica, con el mercado vacío). Hay que llamarlo al
/// empezar o cargar una partida: las ligas son las mismas para todas.
void aplicarMercado(Map<String, EstadoDeLiga> estado, {double factorBolsas = 1.0}) {
  _anotarDeFabrica();
  for (final l in availableLeagues) {
    final (int p, int b) = _deFabrica[l.acronym]!;
    final EstadoDeLiga? e = estado[l.acronym];
    l.prestige = (p + (e?.bonusPrestigio ?? 0)).clamp(1, max(p, 98));
    l.basePurse = (b * (e?.multBolsa ?? 1.0) * factorBolsas).round();
  }
}

/// El prestigio de fábrica de una liga.
int prestigioDeFabrica(League l) {
  if (_deFabrica[l.acronym] == null) _anotarDeFabrica();
  return _deFabrica[l.acronym]?.$1 ?? l.prestige;
}

bool ligaActivaEn(Map<String, EstadoDeLiga> estado, String acronimo) => estado[acronimo]?.activa ?? true;

/// Qué se mueve este mes, si algo. [ligaJugador] es la tuya, que también
/// puede caer.
(TipoDeMovimiento, League, League?)? elegirMovimiento(Map<String, EstadoDeLiga> estado, Random rng) {
  final List<League> activas = [
    for (final l in availableLeagues)
      if (ligaActivaEn(estado, l.acronym) && l.acronym != 'IMAF') l,
  ];
  List<League> quebrables() => [
        for (final l in activas)
          if (!kLigasProtegidas.contains(l.acronym) && prestigioDeFabrica(l) >= 15 && prestigioDeFabrica(l) <= 70 &&
              (estado[l.acronym]?.multBolsa ?? 1) == 1.0)
            l,
      ];
  final int tirada = rng.nextInt(100);
  if (tirada < 25) {
    // Quiebra: las tocadas, mucho más.
    final List<League> c = quebrables();
    if (c.isEmpty) return null;
    final List<League> tocadas = c.where((l) => estado[l.acronym]?.tocada == true).toList();
    final League l = tocadas.isNotEmpty && rng.nextBool() ? tocadas[rng.nextInt(tocadas.length)] : c[rng.nextInt(c.length)];
    return (TipoDeMovimiento.quiebra, l, null);
  }
  if (tirada < 50) {
    // Un fondo compra una liga con nombre.
    final List<League> c = [
      for (final l in activas)
        if (!kLigasNoComprables.contains(l.acronym) && prestigioDeFabrica(l) >= 25 && prestigioDeFabrica(l) <= 85 &&
            (estado[l.acronym]?.multBolsa ?? 1) == 1.0)
          l,
    ];
    if (c.isEmpty) return null;
    return (TipoDeMovimiento.fondo, c[rng.nextInt(c.length)], null);
  }
  if (tirada < 70) {
    // Fusión de dos pequeñas de la misma región: la grande absorbe a la otra.
    final List<League> c = quebrables().where((l) => prestigioDeFabrica(l) < 60).toList()..shuffle(rng);
    for (final a in c) {
      for (final b in c) {
        if (a == b || a.region != b.region) continue;
        final (League grande, League chica) = a.prestige >= b.prestige ? (a, b) : (b, a);
        return (TipoDeMovimiento.fusion, chica, grande);
      }
    }
    return null;
  }
  // Guerra de fichajes: una rica asalta a otra de cerca de su nivel.
  final List<League> ricas = [
    for (final l in activas)
      if (l.acronym != 'DWC' && l.acronym != 'UFA' && (l.prestige >= 60 || (estado[l.acronym]?.multBolsa ?? 1) > 1)) l,
  ];
  if (ricas.isEmpty) return null;
  final League rica = ricas[rng.nextInt(ricas.length)];
  final List<League> victimas = [
    for (final l in activas)
      if (l != rica && l.acronym != 'DWC' && l.acronym != 'UFA' && l.acronym != 'AFL' &&
          (l.prestige - rica.prestige).abs() <= 20 && l.prestige <= rica.prestige)
        l,
  ];
  if (victimas.isEmpty) return null;
  return (TipoDeMovimiento.guerraDeFichajes, rica, victimas[rng.nextInt(victimas.length)]);
}
