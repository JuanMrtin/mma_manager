import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_lang.dart' show retocarTexto;
import 'fighter.dart';
import 'league.dart';

/// Lo que ponen los paquetes de la comunidad activos, ya fusionados (ver
/// `paquetes.dart`). Las claves son las del juego: el nombre de la base para
/// los peleadores y las siglas del juego para las promotoras.
class CapaDeNombres {
  final Map<String, String> peleadores;
  final Map<String, String> apodos;
  final Map<String, String> ligaNombre;
  final Map<String, String> ligaSiglas;

  const CapaDeNombres({
    this.peleadores = const {},
    this.apodos = const {},
    this.ligaNombre = const {},
    this.ligaSiglas = const {},
  });

  static const CapaDeNombres vacia = CapaDeNombres();

  bool get estaVacia => peleadores.isEmpty && apodos.isEmpty && ligaNombre.isEmpty && ligaSiglas.isEmpty;
}

/// Renombrado local de promotoras y peleadores, al estilo de los editores de
/// World of Mixed Martial Arts.
///
/// El APK que se publica va con los nombres de la base, retocados. Quien juega
/// puede cambiarlos **en su propio móvil** de dos maneras: uno a uno con el
/// editor, o con paquetes de la comunidad (`paquetes.dart`). Los cambios del
/// editor mandan sobre los paquetes. Todo vive aquí, fuera de la partida: no
/// se distribuye con el juego y sobrevive a empezar una carrera nueva o a
/// borrar el guardado.
///
/// Se aplican al generar el mundo (`generateDatabase`) y al cargar una
/// partida, reescribiendo el `name` de las ligas y de los peleadores. Así el
/// resto del juego no se entera de que esto existe: lee los nombres como
/// siempre.
class NameOverrides {
  static const String _clave = 'mma_manager_name_overrides_v1';

  /// original → nombre elegido por el jugador en el editor.
  static Map<String, String> _mapa = {};

  /// Lo que ponen los paquetes activos.
  static CapaDeNombres _capa = CapaDeNombres.vacia;

  static Map<String, String> get todos => Map.unmodifiable(_mapa);
  static bool get hayAlguno => _mapa.isNotEmpty;
  static int get cuantos => _mapa.length;
  static CapaDeNombres get capa => _capa;

  /// Sube cada vez que cambia algún nombre (editor o paquetes): quien guarda
  /// una copia de la base sabe así que tiene que rehacerla.
  static int revision = 0;

  /// Nombre a mostrar para [original] (un peleador o el nombre de una liga).
  static String de(String original) => _mapa[original] ?? _capa.peleadores[original] ?? original;

  /// Los nombres de peleador que hay puestos ahora: el de la base → el que se ve.
  static Map<String, String> get peleadoresPuestos => {..._capa.peleadores, ..._mapa};

  /// Pone la capa de los paquetes. La llama `ServicioPaquetes`.
  static void ponerCapa(CapaDeNombres c) {
    _capa = c;
    _regexTexto = null;
    revision++;
  }

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_clave);
      if (raw == null || raw.isEmpty) {
        _mapa = {};
        return;
      }
      final d = jsonDecode(raw);
      if (d is Map) _mapa = d.map((k, v) => MapEntry(k.toString(), v.toString()));
    } catch (_) {
      // Un JSON corrupto no puede impedir que el juego arranque.
      _mapa = {};
    }
    _regexTexto = null;
  }

  static Future<void> _guardar() async {
    _regexTexto = null;
    revision++;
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

  // ── Promotoras ──────────────────────────────────────────────────────────

  /// Los nombres ORIGINALES de las ligas, para poder editarlas después de
  /// haberlas renombrado ya (si no, se perdería la clave del mapa).
  static final Map<League, String> _ligaOriginal = {};

  /// Todos los nombres que ha llevado cada liga en esta sesión: un historial
  /// apuntado con uno de ellos sigue siendo de esa liga.
  static final Map<League, Set<String>> _alias = {};

  static String originalDeLiga(League l) => _ligaOriginal[l] ?? l.name;

  /// Reescribe el nombre y las siglas visibles de las promotoras.
  /// Idempotente: se puede llamar tantas veces como haga falta.
  static void aplicarALigas() {
    for (final l in availableLeagues) {
      final orig = _ligaOriginal.putIfAbsent(l, () => l.name);
      l.name = _mapa[orig] ?? _capa.ligaNombre[l.acronym] ?? orig;
      l.siglasVisibles = _capa.ligaSiglas[l.acronym];
      (_alias[l] ??= {orig}).add(l.name);
    }
    _regexTexto = null;
    retocarTexto = _capa.ligaNombre.isEmpty && _capa.ligaSiglas.isEmpty && !_ligaRenombrada() ? null : textoVisible;
  }

  static bool _ligaRenombrada() => availableLeagues.any((l) => l.name != originalDeLiga(l));

  /// El nombre con que se guarda una liga en la partida: el de fábrica. Así
  /// una partida no depende de los paquetes que haya puestos al guardarla.
  static String ligaCanonica(String nombre) {
    for (final l in availableLeagues) {
      if (l.name == nombre || (_alias[l]?.contains(nombre) ?? false)) return originalDeLiga(l);
    }
    return nombre;
  }

  /// El nombre que se ve de una liga guardada con su nombre de fábrica.
  static String ligaVisible(String nombre) {
    for (final l in availableLeagues) {
      if (originalDeLiga(l) == nombre) return l.name;
    }
    return nombre;
  }

  static RegExp? _regexTexto;
  static Map<String, String> _cambiosTexto = {};

  /// Un texto del juego con las promotoras como se ven: "la UFA" pasa a "la
  /// UFC" y "Ultimate Fighting Association" al nombre que ponga el paquete o
  /// el editor. Solo palabras enteras. Lo usan las noticias, las redes y las
  /// traducciones (`t`).
  static String textoVisible(String texto) {
    if (_regexTexto == null) {
      _cambiosTexto = {};
      for (final l in availableLeagues) {
        final orig = originalDeLiga(l);
        if (l.name != orig) _cambiosTexto[orig] = l.name;
        if (l.siglas != l.acronym) _cambiosTexto[l.acronym] = l.siglas;
      }
      if (_cambiosTexto.isEmpty) {
        _regexTexto = RegExp(r'(?!)');
      } else {
        final claves = _cambiosTexto.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
        _regexTexto = RegExp('(?<![\\w])(${claves.map(RegExp.escape).join('|')})(?![\\w])');
      }
    }
    if (_cambiosTexto.isEmpty) return texto;
    return texto.replaceAllMapped(_regexTexto!, (m) => _cambiosTexto[m[1]] ?? m[0]!);
  }

  // ── Peleadores ──────────────────────────────────────────────────────────

  /// Reescribe los nombres (y los apodos que traiga algún paquete) de una
  /// lista de peleadores.
  ///
  /// Se llama dentro de `generateDatabase()` y con el mundo de una partida
  /// restaurada: por eso parte de `nombreOriginal` y `apodoOriginal`, y
  /// deshace los cambios que ya no estén.
  ///
  /// Devuelve los cambios de nombre hechos (anterior → nuevo): una partida
  /// guardada tiene que renombrar también lo que recuerda por nombre, o el
  /// mismo peleador queda con dos identidades.
  ///
  /// El editor y los paquetes hablan de la gente de la base. Alguien creado
  /// durante la partida que se llame igual que un nombre de la base es otra
  /// persona: no se renombra (antes cambiaba de nombre al volver a entrar).
  static Map<String, String> aplicarAPeleadores(List<Fighter> fighters) {
    final Map<String, String> cambios = {};
    for (final f in fighters) {
      final String antes = f.name;
      final String base = f.nombreOriginal ?? f.name;
      final String? nuevo =
          f.creado && f.nombreOriginal == null ? null : _mapa[base] ?? _capa.peleadores[base];
      if (nuevo != null) {
        f.nombreOriginal = base;
        f.name = nuevo;
      } else if (f.nombreOriginal != null) {
        f.name = base;
        f.nombreOriginal = null;
      }
      if (f.name != antes) cambios[antes] = f.name;

      final String? apodo = _capa.apodos[base];
      if (apodo != null) {
        f.apodoOriginal ??= f.nickname;
        f.nickname = apodo;
      } else if (f.apodoOriginal != null) {
        f.nickname = f.apodoOriginal!;
        f.apodoOriginal = null;
      }
    }
    return cambios;
  }
}
