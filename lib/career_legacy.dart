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
  });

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
