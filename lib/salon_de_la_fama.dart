// ============================================================================
// LA FICHA DE UNA CARRERA — lo que entra en el salón de la fama
//
// El salón guardaba de cada carrera el récord, los títulos y el legado. El
// jugador (diciembre de 2026): "mejora el salón de la fama de peleadores que
// has tenido, con muchos datos y detalles; la pantalla de la retirada, más
// detallada, por ligas y con muchos más datos que se abran".
//
// Esto es la foto completa al retirarse: las peleas, cada liga, los
// cinturones, las estadísticas de la jaula, los premios, el dinero y la
// historia. Se guarda con la carrera (lib/career_legacy.dart), porque la
// partida se borra al retirarse. Sin UI: la pinta lib/salon_de_la_fama_screen.dart.
// ============================================================================
import 'dart:math';

import 'fighter.dart';
import 'hitos.dart';
import 'league.dart';
import 'manager.dart';

/// Cuántas peleas y momentos se guardan de cada carrera: de sobra para una
/// carrera larga sin que el salón (veinte carreras) pese demasiado.
const int kPeleasGuardadas = 120;
const int kHitosGuardados = 60;

/// Una pelea de la carrera, reducida a lo que se enseña.
class PeleaDeCarrera {
  final String rival;

  /// W, L, D o NC.
  final String resultado;
  final String metodo;
  final int asalto;
  final String liga;

  /// Decisión y tarjetas, o la fase de un torneo. Vacío si acabó antes.
  final String detalle;
  final int ano, mes;
  final bool porTitulo;
  final String bono;
  final double nota;
  final int segundos;

  const PeleaDeCarrera({
    required this.rival,
    required this.resultado,
    required this.metodo,
    required this.asalto,
    required this.liga,
    this.detalle = '',
    this.ano = 0,
    this.mes = 0,
    this.porTitulo = false,
    this.bono = '',
    this.nota = 0,
    this.segundos = 0,
  });

  factory PeleaDeCarrera.de(FightRecord r) => PeleaDeCarrera(
        rival: r.opponentName,
        resultado: r.result,
        metodo: r.method,
        asalto: r.round,
        liga: r.leagueName,
        detalle: r.detalle,
        ano: r.ano,
        mes: r.mes,
        porTitulo: r.porTitulo,
        bono: r.bono,
        nota: r.nota,
        segundos: r.segundos,
      );

  bool get gano => resultado == 'W';
  bool get perdio => resultado == 'L';
  bool get porKo => isKoMethod(metodo);
  bool get porSumision => metodo.toUpperCase().contains('SUB');
  bool get antesDelFinal => isFinishMethod(metodo);

  /// Cómo acabó, en palabras (como en el historial de la ficha).
  String get comoAcabo {
    if (detalle.isNotEmpty) return detalle;
    if (resultado == 'NC') return 'Sin resultado';
    if (resultado == 'D') return 'Empate';
    final String m = metodo.toUpperCase();
    if (m == 'DQ') return 'Descalificación';
    if (m.contains('CORTES')) return 'TKO por cortes';
    if (m.contains('TOALLA')) return 'TKO por toalla';
    if (m.contains('LESIÓN')) return 'TKO por lesión';
    if (m == 'DEC') return 'Decisión';
    if (m.contains('SUB')) return 'Sumisión';
    return metodo;
  }

  Map<String, dynamic> toJson() => {
        'r': rival,
        'x': resultado,
        'm': metodo,
        'a': asalto,
        'l': liga,
        if (detalle.isNotEmpty) 'd': detalle,
        if (ano > 0) 'y': ano,
        if (mes > 0) 'mo': mes,
        if (porTitulo) 't': 1,
        if (bono.isNotEmpty) 'b': bono,
        if (nota > 0) 'n': double.parse(nota.toStringAsFixed(1)),
        if (segundos > 0) 's': segundos,
      };

  static PeleaDeCarrera? fromJson(Object? j) {
    if (j is! Map) return null;
    return PeleaDeCarrera(
      rival: j['r'] as String? ?? '',
      resultado: j['x'] as String? ?? '',
      metodo: j['m'] as String? ?? '',
      asalto: (j['a'] as num?)?.toInt() ?? 0,
      liga: j['l'] as String? ?? '',
      detalle: j['d'] as String? ?? '',
      ano: (j['y'] as num?)?.toInt() ?? 0,
      mes: (j['mo'] as num?)?.toInt() ?? 0,
      porTitulo: j['t'] == 1,
      bono: j['b'] as String? ?? '',
      nota: (j['n'] as num?)?.toDouble() ?? 0,
      segundos: (j['s'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Lo que hiciste en una liga: se calcula de las peleas.
class LigaDeCarrera {
  final String nombre;
  final List<PeleaDeCarrera> peleas;

  /// De la más reciente a la primera, como las demás.
  LigaDeCarrera(this.nombre, this.peleas);

  int get victorias => peleas.where((p) => p.gano).length;
  int get derrotas => peleas.where((p) => p.perdio).length;
  int get empates => peleas.where((p) => p.resultado == 'D').length;
  int get sinResultado => peleas.length - victorias - derrotas - empates;
  String get record => empates > 0 ? '$victorias-$derrotas-$empates' : '$victorias-$derrotas';
  int get kos => peleas.where((p) => p.gano && p.porKo).length;
  int get sumisiones => peleas.where((p) => p.gano && p.porSumision).length;
  int get decisiones => victorias - kos - sumisiones;
  int get peleasDeTitulo => peleas.where((p) => p.porTitulo).length;
  int get titulosGanados => peleas.where((p) => p.porTitulo && p.gano).length;
  int get bonos => peleas.where((p) => p.bono.isNotEmpty).length;
  int get desde => peleas.map((p) => p.ano).where((a) => a > 0).fold(0, (a, b) => a == 0 ? b : min(a, b));
  int get hasta => peleas.map((p) => p.ano).fold(0, max);

  /// Porcentaje de victorias; 0 sin peleas.
  int get porcentaje => peleas.isEmpty ? 0 : (victorias * 100 / peleas.length).round();

  double get notaMedia {
    final List<double> n = [for (final p in peleas) if (p.nota > 0) p.nota];
    return n.isEmpty ? 0 : n.reduce((a, b) => a + b) / n.length;
  }

  /// El prestigio de la liga, para ordenarlas: 0 si ya no existe.
  int get prestigio => ligaPorNombre(nombre)?.prestige ?? 0;
}

/// La liga de una pelea guardada, por su nombre o sus siglas.
League? ligaPorNombre(String nombre) =>
    availableLeagues.where((l) => l.name == nombre || l.acronym == nombre).firstOrNull;

/// Un cinturón que llevaste.
class ReinadoDeCarrera {
  final String liga;
  final String peso;
  final int desdeMes, desdeAno, hastaMes, hastaAno;
  final int defensas;

  /// Te retiraste con él puesto.
  final bool alRetirarte;

  const ReinadoDeCarrera({
    required this.liga,
    required this.peso,
    required this.desdeMes,
    required this.desdeAno,
    required this.hastaMes,
    required this.hastaAno,
    required this.defensas,
    this.alRetirarte = false,
  });

  /// Meses con el cinturón.
  int get meses => max(0, (hastaAno * 12 + hastaMes) - (desdeAno * 12 + desdeMes));

  Map<String, dynamic> toJson() => {
        'l': liga,
        'p': peso,
        'dm': desdeMes,
        'da': desdeAno,
        'hm': hastaMes,
        'ha': hastaAno,
        'd': defensas,
        if (alRetirarte) 'v': 1,
      };

  static ReinadoDeCarrera? fromJson(Object? j) {
    if (j is! Map) return null;
    return ReinadoDeCarrera(
      liga: j['l'] as String? ?? '',
      peso: j['p'] as String? ?? '',
      desdeMes: (j['dm'] as num?)?.toInt() ?? 1,
      desdeAno: (j['da'] as num?)?.toInt() ?? 0,
      hastaMes: (j['hm'] as num?)?.toInt() ?? 1,
      hastaAno: (j['ha'] as num?)?.toInt() ?? 0,
      defensas: (j['d'] as num?)?.toInt() ?? 0,
      alRetirarte: j['v'] == 1,
    );
  }
}

/// Un rival con el que te cruzaste más de una vez.
class Cruce {
  final String rival;
  final int victorias, derrotas, empates;
  const Cruce(this.rival, this.victorias, this.derrotas, this.empates);
  int get peleas => victorias + derrotas + empates;
  String get record => empates > 0 ? '$victorias-$derrotas-$empates' : '$victorias-$derrotas';
}

/// Todo lo que se recuerda de una carrera, además de lo de `CareerRecord`.
class DetalleDeCarrera {
  /// De la más reciente a la primera.
  final List<PeleaDeCarrera> peleas;
  final List<ReinadoDeCarrera> reinados;

  /// (año, premio).
  final List<(int, String)> premios;
  final List<Hito> historia;

  /// Las estadísticas oficiales sumadas, de las peleas que las tienen.
  final int peleasConEstadisticas;
  final int golpes, golpesLanzados, golpesRecibidos;
  final int derribos, derribosIntentados, derribosRecibidos;
  final int caidas, caidasRecibidas;
  final int sumisionesIntentadas, controlSeg;

  final int mejorP4P;
  final int seguidores;
  final String peso;
  final String estilo;
  final int edadDebut, anoDebut, anoRetiro;

  /// Lo que eras al final: atributo -> valor.
  final Map<String, int> atributos;

  /// El dinero de la carrera por concepto, y desde qué año se lleva la cuenta
  /// (las partidas de antes de diciembre de 2026 no la llevaban).
  final Map<String, int> dinero;
  final int dineroDesde;

  const DetalleDeCarrera({
    this.peleas = const [],
    this.reinados = const [],
    this.premios = const [],
    this.historia = const [],
    this.peleasConEstadisticas = 0,
    this.golpes = 0,
    this.golpesLanzados = 0,
    this.golpesRecibidos = 0,
    this.derribos = 0,
    this.derribosIntentados = 0,
    this.derribosRecibidos = 0,
    this.caidas = 0,
    this.caidasRecibidas = 0,
    this.sumisionesIntentadas = 0,
    this.controlSeg = 0,
    this.mejorP4P = 99,
    this.seguidores = 0,
    this.peso = '',
    this.estilo = '',
    this.edadDebut = 0,
    this.anoDebut = 0,
    this.anoRetiro = 0,
    this.atributos = const {},
    this.dinero = const {},
    this.dineroDesde = 0,
  });

  /// La foto de la carrera del peleador de [m] al retirarse.
  factory DetalleDeCarrera.de(Manager m) {
    final Fighter f = m.currentFighter;
    final List<FightRecord> h = f.history;
    int peleasStats = 0, golpes = 0, lanzados = 0, recibidos = 0, derribos = 0, intentados = 0;
    int derribosRecibidos = 0, caidas = 0, caidasRecibidas = 0, sumisiones = 0, control = 0;
    for (final r in h) {
      final s = r.stats;
      if (s == null) continue;
      peleasStats++;
      golpes += s.golpes;
      lanzados += s.golpesLanzados;
      recibidos += s.golpesRival;
      derribos += s.derribos;
      intentados += s.derribosIntentados;
      derribosRecibidos += s.derribosRival;
      caidas += s.caidas;
      caidasRecibidas += s.caidasRival;
      sumisiones += s.sumisiones;
      control += s.controlSeg;
    }

    // Los cinturones que llevó: los cerrados y el que tenga puesto.
    final List<ReinadoDeCarrera> reinados = [];
    for (final e in m.historiaTitulos.entries) {
      final int corte = e.key.indexOf('_');
      if (corte < 0) continue;
      final String liga = e.key.substring(0, corte);
      final String peso = e.key.substring(corte + 1);
      for (final r in e.value) {
        if (r.nombre != f.name) continue;
        final bool puesto = r.vigente;
        final int defensas = puesto ? (m.leagueChampions[e.key]?.defenses ?? r.defensas) : r.defensas;
        reinados.add(ReinadoDeCarrera(
          liga: liga,
          peso: peso,
          desdeMes: r.desdeMes,
          desdeAno: r.desdeAno,
          hastaMes: puesto ? m.month : r.hastaMes,
          hastaAno: puesto ? m.year : r.hastaAno,
          defensas: defensas,
          alRetirarte: puesto,
        ));
      }
    }
    // Un campeón de una partida anterior a la historia de los cinturones.
    for (final e in m.leagueChampions.entries) {
      final c = e.value;
      if (c.fighterName != f.name) continue;
      if (reinados.any((r) => '${r.liga}_${r.peso}' == e.key && r.alRetirarte)) continue;
      reinados.add(ReinadoDeCarrera(
        liga: c.leagueAcronym,
        peso: c.weightClass,
        desdeMes: c.monthWon,
        desdeAno: c.yearWon,
        hastaMes: m.month,
        hastaAno: m.year,
        defensas: c.defenses,
        alRetirarte: true,
      ));
    }
    reinados.sort((a, b) => (a.desdeAno * 12 + a.desdeMes).compareTo(b.desdeAno * 12 + b.desdeMes));

    final int primero = h.map((r) => r.ano).where((a) => a > 0).fold(0, (a, b) => a == 0 ? b : min(a, b));
    final int anoRetiro = m.retirementYear == 0 ? m.year : m.retirementYear;
    final int edadRetiro = m.retirementAge == 0 ? f.age : m.retirementAge;

    return DetalleDeCarrera(
      peleas: [for (final r in h.take(kPeleasGuardadas)) PeleaDeCarrera.de(r)],
      reinados: reinados,
      premios: [for (final p in m.palmares) (p.ano, p.titulo)],
      historia: m.hitos.length <= kHitosGuardados ? List.of(m.hitos) : m.hitos.sublist(m.hitos.length - kHitosGuardados),
      peleasConEstadisticas: peleasStats,
      golpes: golpes,
      golpesLanzados: lanzados,
      golpesRecibidos: recibidos,
      derribos: derribos,
      derribosIntentados: intentados,
      derribosRecibidos: derribosRecibidos,
      caidas: caidas,
      caidasRecibidas: caidasRecibidas,
      sumisionesIntentadas: sumisiones,
      controlSeg: control,
      mejorP4P: m.mejorPuestoP4P,
      seguidores: f.socialMediaFollowers,
      peso: f.weightClass,
      estilo: f.fightingStyle.displayName,
      edadDebut: primero == 0 ? 0 : max(0, edadRetiro - (anoRetiro - primero)),
      anoDebut: primero,
      anoRetiro: anoRetiro,
      atributos: {
        // Los mismos nombres que en la ficha del peleador.
        'Golpeo': f.striking,
        'Poder de KO': f.power,
        'Lucha': f.grappling,
        'Sumisiones': f.submissions,
        'Defensa derribo': f.takedownDefense,
        'Cardio': f.cardio,
        'Barbilla': f.chin,
        'Fight IQ': f.fightIq,
      },
      // Entrenando, el dinero es el del entrenador, no el del pupilo.
      dinero: m.entrenador != null ? const {} : Map.of(m.cuentasDeLaCarrera),
      dineroDesde: m.cuentasDesde,
    );
  }

  // ── Lo que se calcula ──────────────────────────────────────────────────

  /// Las ligas, de la de más prestigio a la de menos.
  List<LigaDeCarrera> get ligas {
    final Map<String, List<PeleaDeCarrera>> por = {};
    for (final p in peleas) {
      por.putIfAbsent(p.liga.isEmpty ? 'Sin liga' : p.liga, () => []).add(p);
    }
    final l = [for (final e in por.entries) LigaDeCarrera(e.key, e.value)];
    l.sort((a, b) {
      final int c = b.prestigio.compareTo(a.prestigio);
      return c != 0 ? c : b.peleas.length.compareTo(a.peleas.length);
    });
    return l;
  }

  int get victoriasPorKo => peleas.where((p) => p.gano && p.porKo).length;
  int get victoriasPorSumision => peleas.where((p) => p.gano && p.porSumision).length;
  int get victoriasPorDecision => peleas.where((p) => p.gano && !p.antesDelFinal).length;
  int get derrotasPorKo => peleas.where((p) => p.perdio && p.porKo).length;
  int get derrotasPorSumision => peleas.where((p) => p.perdio && p.porSumision).length;
  int get derrotasPorDecision => peleas.where((p) => p.perdio && !p.antesDelFinal).length;
  int get victoriasEnElPrimero => peleas.where((p) => p.gano && p.antesDelFinal && p.asalto == 1).length;
  int get peleasDeTitulo => peleas.where((p) => p.porTitulo).length;
  int get bonos => peleas.where((p) => p.bono.isNotEmpty).length;

  /// La racha de victorias más larga.
  int get rachaMasLarga {
    int mejor = 0, ahora = 0;
    for (final p in peleas.reversed) {
      ahora = p.gano ? ahora + 1 : 0;
      mejor = max(mejor, ahora);
    }
    return mejor;
  }

  /// El tiempo en la jaula, en segundos (solo las peleas que lo saben).
  int get segundosEnLaJaula => peleas.fold(0, (a, p) => a + p.segundos);

  double get notaMedia {
    final List<double> n = [for (final p in peleas) if (p.nota > 0) p.nota];
    return n.isEmpty ? 0 : n.reduce((a, b) => a + b) / n.length;
  }

  PeleaDeCarrera? get mejorActuacion {
    PeleaDeCarrera? m;
    for (final p in peleas) {
      if (p.nota > 0 && (m == null || p.nota > m.nota)) m = p;
    }
    return m;
  }

  /// El KO más rápido (con el tiempo apuntado).
  PeleaDeCarrera? get finalMasRapido {
    PeleaDeCarrera? m;
    for (final p in peleas) {
      if (p.gano && p.antesDelFinal && p.segundos > 0 && (m == null || p.segundos < m.segundos)) m = p;
    }
    return m;
  }

  /// Los rivales con los que peleaste más de una vez, los más repetidos antes.
  List<Cruce> get cruces {
    final Map<String, List<PeleaDeCarrera>> por = {};
    for (final p in peleas) {
      por.putIfAbsent(p.rival, () => []).add(p);
    }
    final l = [
      for (final e in por.entries)
        if (e.value.length > 1)
          Cruce(e.key, e.value.where((p) => p.gano).length, e.value.where((p) => p.perdio).length,
              e.value.where((p) => p.resultado == 'D').length),
    ];
    l.sort((a, b) => b.peleas.compareTo(a.peleas));
    return l;
  }

  /// Precisión de golpeo, en %; null sin estadísticas.
  int? get precision => golpesLanzados == 0 ? null : (golpes * 100 / golpesLanzados).round();
  int? get exitoEnDerribos => derribosIntentados == 0 ? null : (derribos * 100 / derribosIntentados).round();

  int get dineroGanado => dinero.values.where((v) => v > 0).fold(0, (a, b) => a + b);
  int get dineroGastado => dinero.values.where((v) => v < 0).fold(0, (a, b) => a + b);

  // ── Guardar ────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'p': [for (final x in peleas) x.toJson()],
        'r': [for (final x in reinados) x.toJson()],
        'pr': [for (final x in premios) {'a': x.$1, 't': x.$2}],
        'h': [for (final x in historia) x.toJson()],
        'st': [
          peleasConEstadisticas, golpes, golpesLanzados, golpesRecibidos, derribos, derribosIntentados,
          derribosRecibidos, caidas, caidasRecibidas, sumisionesIntentadas, controlSeg,
        ],
        'p4p': mejorP4P,
        'seg': seguidores,
        'peso': peso,
        'est': estilo,
        'deb': [edadDebut, anoDebut, anoRetiro],
        'at': atributos,
        'din': dinero,
        'dd': dineroDesde,
      };

  static DetalleDeCarrera? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      final List<int> st = [for (final x in (j['st'] as List? ?? const [])) (x as num).toInt()];
      int s(int i) => i < st.length ? st[i] : 0;
      final List<int> deb = [for (final x in (j['deb'] as List? ?? const [])) (x as num).toInt()];
      int d(int i) => i < deb.length ? deb[i] : 0;
      Map<String, int> mapa(Object? o) =>
          o is Map ? {for (final e in o.entries) '${e.key}': (e.value as num).toInt()} : const {};
      return DetalleDeCarrera(
        peleas: [for (final x in (j['p'] as List? ?? const [])) ?PeleaDeCarrera.fromJson(x)],
        reinados: [for (final x in (j['r'] as List? ?? const [])) ?ReinadoDeCarrera.fromJson(x)],
        premios: [
          for (final x in (j['pr'] as List? ?? const []))
            if (x is Map) ((x['a'] as num?)?.toInt() ?? 0, x['t'] as String? ?? ''),
        ],
        historia: [for (final x in (j['h'] as List? ?? const [])) ?Hito.fromJson(x)],
        peleasConEstadisticas: s(0),
        golpes: s(1),
        golpesLanzados: s(2),
        golpesRecibidos: s(3),
        derribos: s(4),
        derribosIntentados: s(5),
        derribosRecibidos: s(6),
        caidas: s(7),
        caidasRecibidas: s(8),
        sumisionesIntentadas: s(9),
        controlSeg: s(10),
        mejorP4P: (j['p4p'] as num?)?.toInt() ?? 99,
        seguidores: (j['seg'] as num?)?.toInt() ?? 0,
        peso: j['peso'] as String? ?? '',
        estilo: j['est'] as String? ?? '',
        edadDebut: d(0),
        anoDebut: d(1),
        anoRetiro: d(2),
        atributos: mapa(j['at']),
        dinero: mapa(j['din']),
        dineroDesde: (j['dd'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      // Una ficha que no se entiende no puede tumbar el salón: la carrera
      // se queda con lo básico.
      return null;
    }
  }
}
