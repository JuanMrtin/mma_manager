import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'fighter.dart';
import 'league.dart';
import 'nombres_reales.dart';

/// Renombrado local de promotoras y peleadores, al estilo de los editores de
/// World of Mixed Martial Arts.
///
/// El APK que se publica va con los nombres de la base. Quien juega puede
/// cambiar el que quiera **en su propio móvil**, y esos cambios viven aquí,
/// fuera de la partida: no se distribuyen con el juego y sobreviven a empezar
/// una carrera nueva o a borrar el guardado.
///
/// Se aplican una sola vez al arrancar, reescribiendo el `name` de las ligas
/// y de los peleadores generados. Así el resto del juego no se entera de que
/// esto existe: lee los nombres como siempre.
class NameOverrides {
  static const String _clave = 'mma_manager_name_overrides_v1';

  /// original → nombre elegido por el jugador.
  static Map<String, String> _mapa = {};

  static Map<String, String> get todos => Map.unmodifiable(_mapa);
  static bool get hayAlguno => _mapa.isNotEmpty;
  static int get cuantos => _mapa.length;

  /// Nombre a mostrar para [original].
  static String de(String original) => _mapa[original] ?? original;

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_clave);
      if (raw == null || raw.isEmpty) {
        _mapa = {};
        return;
      }
      final d = jsonDecode(raw);
      if (d is Map) {
        // Los renombrados hechos sobre los nombres cambiados por derechos
        // apuntan ahora al nombre real.
        _mapa = d.map((k, v) =>
            MapEntry(kNombresReales[k.toString()] ?? k.toString(), v.toString()));
      }
    } catch (_) {
      // Un JSON corrupto no puede impedir que el juego arranque.
      _mapa = {};
    }
  }

  static Future<void> _guardar() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_clave, jsonEncode(_mapa));
  }

  /// Renombra. Con [nuevo] vacío o igual al original se borra la excepción.
  static Future<void> poner(String original, String nuevo) async {
    final limpio = nuevo.trim();
    if (limpio.isEmpty || limpio == original) {
      _mapa.remove(original);
    } else {
      _mapa[original] = limpio;
    }
    await _guardar();
  }

  static Future<void> quitar(String original) async {
    _mapa.remove(original);
    await _guardar();
  }

  static Future<void> borrarTodo() async {
    _mapa.clear();
    await _guardar();
  }

  // ── Aplicación ──────────────────────────────────────────────────────────

  /// Los nombres ORIGINALES de las ligas, para poder editarlas después de
  /// haberlas renombrado ya (si no, se perdería la clave del mapa).
  static final Map<League, String> _ligaOriginal = {};

  static String originalDeLiga(League l) => _ligaOriginal[l] ?? l.name;

  /// Reescribe los nombres de las promotoras. Idempotente: se puede llamar
  /// tantas veces como haga falta.
  static void aplicarALigas() {
    for (final l in availableLeagues) {
      final orig = _ligaOriginal.putIfAbsent(l, () => l.name);
      l.name = de(orig);
    }
  }

  /// Reescribe los nombres de una lista de peleadores recién generada.
  ///
  /// Se llama con la salida de `generateDatabase()`, antes de que el Manager
  /// la reparta por ligas.
  ///
  /// También vale para un mundo restaurado de una partida: por eso parte de
  /// `nombreOriginal` y deshace los renombrados que el jugador haya quitado.
  ///
  /// Devuelve los cambios hechos (nombre anterior → nombre nuevo): una partida
  /// guardada tiene que renombrar también lo que recuerda por nombre, o el
  /// mismo peleador queda con dos identidades.
  static Map<String, String> aplicarAPeleadores(List<Fighter> fighters) {
    final Map<String, String> cambios = {};
    for (final f in fighters) {
      final String antes = f.name;
      final String base = f.nombreOriginal ?? f.name;
      final String? nuevo = _mapa[base];
      if (nuevo != null) {
        f.nombreOriginal = base;
        f.name = nuevo;
      } else if (f.nombreOriginal != null) {
        f.name = base;
        f.nombreOriginal = null;
      }
      if (f.name != antes) cambios[antes] = f.name;
    }
    return cambios;
  }
}
