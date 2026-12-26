// ============================================================================
// SALÓN DE LA FAMA — lo que sobrevive a una carrera
//
// Hasta ahora retirarse no dejaba poso: colgabas los guantes, veías tu legado
// y al empezar de cero se perdía todo. No había ninguna razón para retirarse
// en vez de simplemente dejar de jugar.
//
// Esto guarda un resumen de cada carrera terminada en su PROPIA clave de
// almacenamiento, separada de la partida. `SaveGame.delete()` borra la partida
// en curso; el salón de la fama no se toca nunca.
// ============================================================================
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'manager.dart';
import 'salon_de_la_fama.dart';

/// Una carrera terminada, reducida a lo que merece recordarse.
class CareerRecord {
  final String nombre;
  final String apodo;
  final String record;
  final int titulos;
  final int defensas;
  final int legacyScore;
  final String legacyRank;
  final int edadRetiro;
  final String ligaFinal;

  // Desde diciembre de 2026: las carreras de antes no los tienen (0 o vacío).
  final int victorias, derrotas, empates, kos, subs;
  final int anosCarrera;
  final String motivo;
  final String veredicto;
  final String amateur;
  final int logros;
  final int dineroFinal;

  /// La ficha completa (lib/salon_de_la_fama.dart). null en las carreras de
  /// antes y en las de entrenador.
  final DetalleDeCarrera? detalle;

  /// El deporte en el que se retiró ('' en MMA): [kos] son entonces las
  /// victorias antes del final.
  final String deporte;

  const CareerRecord({
    required this.nombre,
    required this.apodo,
    required this.record,
    required this.titulos,
    required this.defensas,
    required this.legacyScore,
    required this.legacyRank,
    required this.edadRetiro,
    required this.ligaFinal,
    this.victorias = 0,
    this.derrotas = 0,
    this.empates = 0,
    this.kos = 0,
    this.subs = 0,
    this.anosCarrera = 0,
    this.motivo = '',
    this.veredicto = '',
    this.amateur = '',
    this.logros = 0,
    this.dineroFinal = 0,
    this.detalle,
    this.deporte = '',
  });

  /// Peleas profesionales; de las carreras de antes, sacadas del récord.
  int get peleas {
    if (victorias + derrotas + empates > 0) return victorias + derrotas + empates;
    return record.split('-').map((x) => int.tryParse(x) ?? 0).fold(0, (a, b) => a + b);
  }

  /// Victorias; de las carreras de antes, sacadas del récord.
  int get ganadas => victorias > 0 ? victorias : (int.tryParse(record.split('-').first) ?? 0);

  bool get esEntrenador => ligaFinal == 'Entrenador';

  factory CareerRecord.deResumen(CareerSummary r) => CareerRecord(
        nombre: r.nombre,
        apodo: r.apodo,
        record: r.record,
        titulos: r.titulos,
        defensas: r.defensas,
        legacyScore: r.legacyScore,
        legacyRank: r.legacyRank,
        edadRetiro: r.edadRetiro,
        ligaFinal: r.ligaFinal,
        victorias: r.wins,
        derrotas: r.losses,
        empates: r.draws,
        kos: r.kos,
        subs: r.subs,
        anosCarrera: r.anosCarrera,
        motivo: r.motivo,
        veredicto: r.balance,
        amateur: r.amateur,
        logros: r.logros,
        dineroFinal: r.dineroFinal,
        detalle: r.detalle,
        deporte: r.deporte?.name ?? '',
      );

  Map<String, dynamic> toJson() => {
        'n': nombre,
        'a': apodo,
        'r': record,
        't': titulos,
        'd': defensas,
        'l': legacyScore,
        'k': legacyRank,
        'e': edadRetiro,
        'g': ligaFinal,
        'w': victorias,
        'lo': derrotas,
        'dr': empates,
        'ko': kos,
        'su': subs,
        'an': anosCarrera,
        'mo': motivo,
        've': veredicto,
        'am': amateur,
        'lg': logros,
        'di': dineroFinal,
        if (detalle != null) 'x': detalle!.toJson(),
        if (deporte.isNotEmpty) 'dp': deporte,
      };

  factory CareerRecord.fromJson(Map<String, dynamic> j) => CareerRecord(
        nombre: j['n'] as String? ?? '',
        apodo: j['a'] as String? ?? '',
        record: j['r'] as String? ?? '',
        titulos: j['t'] as int? ?? 0,
        defensas: j['d'] as int? ?? 0,
        legacyScore: j['l'] as int? ?? 0,
        legacyRank: j['k'] as String? ?? 'NOVATO',
        edadRetiro: j['e'] as int? ?? 0,
        ligaFinal: j['g'] as String? ?? '—',
        victorias: j['w'] as int? ?? 0,
        derrotas: j['lo'] as int? ?? 0,
        empates: j['dr'] as int? ?? 0,
        kos: j['ko'] as int? ?? 0,
        subs: j['su'] as int? ?? 0,
        anosCarrera: j['an'] as int? ?? 0,
        motivo: j['mo'] as String? ?? '',
        veredicto: j['ve'] as String? ?? '',
        amateur: j['am'] as String? ?? '',
        logros: j['lg'] as int? ?? 0,
        dineroFinal: j['di'] as int? ?? 0,
        detalle: DetalleDeCarrera.fromJson(j['x']),
        deporte: j['dp'] as String? ?? '',
      );
}

class CareerLegacy {
  // Clave propia: nunca la borra SaveGame.delete().
  static const String _key = 'mma_manager_legacy_v1';
  static const int _maxCarreras = 20;

  /// Carreras terminadas, de la más reciente a la más antigua.
  static Future<List<CareerRecord>> cargar() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final lista = jsonDecode(raw) as List<dynamic>;
      return lista
          .map((e) => CareerRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Un guardado corrupto no puede dejar al jugador sin poder abrir el
      // juego: se descarta y se empieza el salón de la fama de nuevo.
      return const [];
    }
  }

  /// Añade una carrera terminada. La más reciente queda primera.
  static Future<void> registrar(CareerSummary resumen) async {
    final p = await SharedPreferences.getInstance();
    final previas = await cargar();
    // La pantalla de la retirada vuelve a salir si se cierra el juego en ella:
    // la misma carrera no entra dos veces, se pone al día.
    if (previas.isNotEmpty &&
        previas.first.nombre == resumen.nombre &&
        previas.first.record == resumen.record &&
        previas.first.edadRetiro == resumen.edadRetiro) {
      previas.removeAt(0);
    }
    final nuevas = <CareerRecord>[
      CareerRecord.deResumen(resumen),
      ...previas,
    ].take(_maxCarreras).toList();
    await p.setString(
        _key, jsonEncode(nuevas.map((c) => c.toJson()).toList()));
  }

  /// Quita la carrera más reciente de [nombre]: el peleador ha vuelto de la
  /// retirada y la carrera sigue; entrará otra vez, completa, cuando se retire.
  static Future<void> quitarUltima(String nombre) async {
    final p = await SharedPreferences.getInstance();
    final lista = await cargar();
    final int i = lista.indexWhere((c) => c.nombre == nombre);
    if (i < 0) return;
    lista.removeAt(i);
    await p.setString(_key, jsonEncode(lista.map((c) => c.toJson()).toList()));
  }

  /// Resumen de todo lo conseguido en todas las carreras.
  static Future<Map<String, int>> totales() async {
    final c = await cargar();
    int titulos = 0, defensas = 0, mejor = 0;
    for (final x in c) {
      titulos += x.titulos;
      defensas += x.defensas;
      if (x.legacyScore > mejor) mejor = x.legacyScore;
    }
    return {
      'carreras': c.length,
      'titulos': titulos,
      'defensas': defensas,
      'mejorLegado': mejor,
    };
  }

  /// Solo para pruebas y para un borrado explícito del jugador.
  static Future<void> borrarTodo() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }
}
