/// De dónde salen los datos del online. Dos caras de lo mismo: el servidor
/// (Supabase) y la práctica contra la máquina, que guarda todo en el móvil y
/// sigue las mismas reglas. Las pantallas no saben con cuál hablan.
library;

import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../azar.dart';
import 'pelea_online.dart';
import 'reglas_online.dart';
import 'relato.dart';

/// Un fallo con un código corto, el mismo que lanza la base de datos.
class ErrorOnline implements Exception {
  const ErrorOnline(this.codigo);
  final String codigo;
  @override
  String toString() => 'ErrorOnline($codigo)';
}

/// Tu peleador y cómo va en la temporada.
class EstadoOnline {
  EstadoOnline(this.j);

  /// Con la forma de `estado_online()` de la base de datos.
  final Map<String, dynamic> j;

  String get nombre => j['nombre'] as String;

  /// El retrato elegido al crear el peleador.
  int? get retrato => (j['retrato'] as num?)?.toInt();
  EstiloOnline get estilo => EstiloOnline.values.byName(j['estilo'] as String);
  List<int> get base => [for (final v in j['base'] as List) (v as num).toInt()];

  /// Índices 0-7 de lo comprado, en orden.
  List<int> get mejoras => [for (final v in j['mejoras'] as List) (v as num).toInt() - 1];
  int get monedas => (j['monedas'] as num).toInt();
  int get division => (j['division'] as num).toInt();

  /// Temporadas acabadas en el 10 % mejor de Leyenda.
  int get coronas => (j['coronas'] as num?)?.toInt() ?? 0;

  /// La siguiente pelea es por subir de división.
  bool get peleaPorElAscenso => meta != null && puntos >= meta!;

  /// Los puntos para pelear por el ascenso; en Leyenda, ninguno.
  int? get meta => division <= kMetaDeDivision.length ? kMetaDeDivision[division - 1] : null;
  int get puntos => (j['puntos'] as num).toInt();
  int get victorias => (j['victorias'] as num).toInt();
  int get derrotas => (j['derrotas'] as num).toInt();
  int get empates => (j['empates'] as num).toInt();
  bool get puedeCambiarEstilo => j['puedeCambiarEstilo'] as bool;
  Duration get acabaEn => Duration(seconds: (j['acabaEnSegundos'] as num).toInt());

  List<int> get atributos => atributosEfectivos(base, mejoras, division, marca);

  /// Marcas del camino alcanzadas en esta división.
  int get marca => (j['marca'] as num?)?.toInt() ?? 0;

  /// Mejoras que aún caben en tu división.
  int get huecos => max(0, mejorasAbiertas(division, marca) - mejoras.length);
  int get coste => costeDeLaMejora(mejoras.length);
}

typedef PeleaAnterior = ({String contra, String resultado, String metodo, int asalto, List<String?> tacticas});

/// Lo que ves de una pelea tuya ahora mismo.
class VistaPelea {
  VistaPelea(this.j);

  /// Con la forma de lo que devuelve la función `pelea` del servidor.
  final Map<String, dynamic> j;

  bool get soyB => j['lado'] == 'b';
  bool get resuelta => j['estado'] == 'resuelta';
  int get asaltoActual => (j['asaltoActual'] as num).toInt();
  Duration get quedan => Duration(milliseconds: (j['quedanMs'] as num).toInt());
  bool get elegido => j['elegido'] as bool;
  String get yo => j['yo']['nombre'] as String;
  String get rival => j['rival']['nombre'] as String;
  int? get retratoMio => (j['yo']['retrato'] as num?)?.toInt();
  int? get retratoRival => (j['rival']['retrato'] as num?)?.toInt();
  EstiloOnline get estiloRival => EstiloOnline.values.byName(j['rival']['estilo'] as String);
  String? get ganador => j['ganador'] as String?;
  String get metodo => j['metodo'] as String? ?? '';
  int get asalto => (j['asalto'] as num?)?.toInt() ?? 0;
  Map<String, dynamic>? get relato => j['relato'] as Map<String, dynamic>?;

  /// Asaltos ya calculados, o sea, que se pueden ver.
  int get asaltosCalculados => relato == null ? 0 : (resuelta ? asalto : asaltoActual - 1);

  /// V, D o E desde tu lado; null si no ha terminado.
  String? get miResultado => ganador == null
      ? null
      : ganador == 'empate'
      ? 'E'
      : (ganador == (soyB ? 'b' : 'a') ? 'V' : 'D');

  List<PeleaAnterior> get ultimasDelRival => [
    for (final u in j['rival']['ultimas'] as List)
      (
        contra: u['contra'] as String,
        resultado: u['resultado'] as String,
        metodo: u['metodo'] as String? ?? '',
        asalto: (u['asalto'] as num?)?.toInt() ?? 0,
        tacticas: [for (final t in u['tacticas'] as List) t as String?],
      ),
  ];
}

typedef FilaClasificacion = ({String nombre, int puntos, int victorias, int derrotas, bool yo});

List<FilaClasificacion> _filas(List<dynamic> l) => [
  for (final f in l)
    (
      nombre: f['nombre'] as String,
      puntos: (f['puntos'] as num).toInt(),
      victorias: (f['victorias'] as num).toInt(),
      derrotas: (f['derrotas'] as num).toInt(),
      yo: f['yo'] as bool,
    ),
];

abstract class ServicioOnline {
  /// Contra la máquina y sin internet.
  bool get practica;

  /// null: todavía no tienes peleador.
  Future<EstadoOnline?> estado();
  Future<void> crear(String nombre, EstiloOnline estilo, List<int> base, {int retrato = 0});
  Future<void> cambiarEstilo(EstiloOnline estilo);

  /// Sube un atributo (índice 0-7) con puntos de entrenamiento.
  Future<void> mejorar(int atributo);

  /// Se llama cada pocos segundos; devuelve el id de la pelea cuando la hay.
  Future<String?> buscar();
  Future<VistaPelea> ver(String pelea);
  Future<void> elegir(String pelea, Eleccion eleccion);
  Future<List<FilaClasificacion>> clasificacion();
  Future<void> borrarCuenta();
}

/// El servidor de verdad. Sesión anónima de Supabase, guardada en el móvil.
class ServicioSupabase implements ServicioOnline {
  ServicioSupabase(this.url, this.clave, {http.Client? cliente}) : _red = cliente ?? http.Client();

  /// Se compilan dentro: --dart-define=SUPABASE_URL=... y SUPABASE_ANON_KEY=...
  static const String kUrl = String.fromEnvironment('SUPABASE_URL');
  static const String kClave = String.fromEnvironment('SUPABASE_ANON_KEY');

  final String url, clave;
  final http.Client _red;
  static const String _guardado = 'mma_online_sesion';
  String? _token, _refresco;
  DateTime _caduca = DateTime(0);

  @override
  bool get practica => false;

  Future<dynamic> _post(String ruta, Object cuerpo, {bool conSesion = true}) async {
    final String token = conSesion ? await _sesion() : clave;
    final http.Response r;
    try {
      r = await _red
          .post(
            Uri.parse('$url$ruta'),
            headers: {'apikey': clave, 'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode(cuerpo),
          )
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      throw const ErrorOnline('sin_conexion');
    }
    final dynamic j = r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    if (r.statusCode >= 400) {
      final String m = j is Map ? '${j['message'] ?? j['error'] ?? j['msg'] ?? r.statusCode}' : '${r.statusCode}';
      // Un nombre repetido llega como error del índice.
      throw ErrorOnline(m.contains('nombre_unico') ? 'nombre_repetido' : m);
    }
    return j;
  }

  Future<String> _sesion() async {
    if (_token != null && DateTime.now().isBefore(_caduca)) return _token!;
    final SharedPreferences p = await SharedPreferences.getInstance();
    _refresco ??= p.getString(_guardado);
    Map<String, dynamic>? s;
    if (_refresco != null) {
      s = await _post('/auth/v1/token?grant_type=refresh_token', {
        'refresh_token': _refresco,
      }, conSesion: false) as Map<String, dynamic>;
    } else {
      s = await _post('/auth/v1/signup', const <String, dynamic>{}, conSesion: false) as Map<String, dynamic>;
    }
    _token = s['access_token'] as String;
    _refresco = s['refresh_token'] as String;
    _caduca = DateTime.now().add(Duration(seconds: (s['expires_in'] as num).toInt() - 60));
    await p.setString(_guardado, _refresco!);
    return _token!;
  }

  Future<dynamic> _rpc(String nombre, [Map<String, dynamic> args = const {}]) => _post('/rest/v1/rpc/$nombre', args);

  @override
  Future<EstadoOnline?> estado() async {
    final dynamic j = await _rpc('estado_online');
    return j == null ? null : EstadoOnline(j as Map<String, dynamic>);
  }

  @override
  Future<void> crear(String nombre, EstiloOnline estilo, List<int> base, {int retrato = 0}) =>
      _rpc('crear_peleador', {'p_nombre': nombre, 'p_estilo': estilo.name, 'p_base': base, 'p_retrato': retrato});

  @override
  Future<void> cambiarEstilo(EstiloOnline estilo) => _rpc('cambiar_estilo', {'p_estilo': estilo.name});

  @override
  Future<void> mejorar(int atributo) => _rpc('mejorar', {'p_atributo': atributo + 1});

  @override
  Future<String?> buscar() async => await _rpc('buscar_pelea') as String?;

  @override
  Future<VistaPelea> ver(String pelea) async =>
      VistaPelea(await _post('/functions/v1/pelea', {'pelea': pelea}) as Map<String, dynamic>);

  @override
  Future<void> elegir(String pelea, Eleccion e) {
    final Map<String, String> j = eleccionAJson(e);
    return _rpc('elegir', {'p_pelea': pelea, 'p_tactica': j['tactica'], 'p_consejo': j['consejo']});
  }

  @override
  Future<List<FilaClasificacion>> clasificacion() async => _filas(await _rpc('clasificacion') as List);

  @override
  Future<void> borrarCuenta() async {
    await _rpc('borrar_cuenta');
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.remove(_guardado);
    _token = _refresco = null;
  }
}

const List<String> _nombres = [
  'Toro Vega',
  'Iván Roca',
  'Nico Salas',
  'Bruno Faria',
  'Rafa Lince',
  'Dani Coloso',
  'Leo Bastos',
  'Marco Trueno',
  'Saúl Yunque',
  'Pablo Ceniza',
  'Hugo Marea',
  'Teo Barros',
  'Gael Fierro',
  'Adri Roble',
];

/// La práctica: las mismas cuentas que el servidor, guardadas en el móvil, con
/// rivales inventados que decide la máquina.
class ServicioPractica implements ServicioOnline {
  ServicioPractica({DateTime Function()? reloj, this.esperaDeRival = const Duration(seconds: 2)})
    : _ahora = reloj ?? DateTime.now;

  final DateTime Function() _ahora;
  final Duration esperaDeRival;
  static const String _guardado = 'mma_online_practica';
  Map<String, dynamic>? _yo, _pelea;
  bool _leido = false;
  DateTime? _buscando;

  @override
  bool get practica => true;

  Future<void> _leer() async {
    if (_leido) return;
    final SharedPreferences p = await SharedPreferences.getInstance();
    final String? s = p.getString(_guardado);
    if (s != null) {
      final Map<String, dynamic> j = jsonDecode(s) as Map<String, dynamic>;
      _yo = j['yo'] as Map<String, dynamic>?;
      _pelea = j['pelea'] as Map<String, dynamic>?;
    }
    _leido = true;
  }

  Future<void> _escribir() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.setString(_guardado, jsonEncode({'yo': _yo, 'pelea': _pelea}));
  }

  Map<String, dynamic> get _mio => _yo ?? (throw const ErrorOnline('sin_peleador'));

  @override
  Future<EstadoOnline?> estado() async {
    await _leer();
    final Map<String, dynamic>? y = _yo;
    if (y == null) return null;
    DateTime acaba = DateTime.parse(y['acaba'] as String);
    if (!_ahora().isBefore(acaba)) {
      if ((y['division'] as int) >= kBajaDesde) {
        y['division'] = (y['division'] as int) - 1;
        y['puntos'] = 0;
        y['descensos'] = 0;
        y['marca'] = kMarcas;
      }
      y['puedeCambiarEstilo'] = true;
      acaba = _ahora().add(const Duration(days: 14));
      y['acaba'] = acaba.toIso8601String();
      await _escribir();
    }
    return EstadoOnline({...y, 'acabaEnSegundos': acaba.difference(_ahora()).inSeconds});
  }

  @override
  Future<void> crear(String nombre, EstiloOnline estilo, List<int> base, {int retrato = 0}) async {
    await _leer();
    final String n = nombre.trim();
    if (n.length < 3 || n.length > 20) throw const ErrorOnline('nombre_no_valido');
    if (!repartoValido(base)) throw const ErrorOnline('reparto_invalido');
    _yo = {
      'nombre': n,
      'retrato': retrato,
      'estilo': estilo.name,
      'base': base,
      'mejoras': <int>[],
      'monedas': 0,
      'division': 1,
      'puntos': 0,
      'marca': 0,
      'descensos': 0,
      'victorias': 0,
      'derrotas': 0,
      'empates': 0,
      'peleasDeLaSemana': 0,
      'semana': 0,
      'puedeCambiarEstilo': true,
      'acaba': _ahora().add(const Duration(days: 14)).toIso8601String(),
    };
    await _escribir();
  }

  @override
  Future<void> cambiarEstilo(EstiloOnline estilo) async {
    await _leer();
    if (_mio['puedeCambiarEstilo'] != true) throw const ErrorOnline('ya_cambiado');
    _mio['estilo'] = estilo.name;
    _mio['puedeCambiarEstilo'] = false;
    await _escribir();
  }

  @override
  Future<void> mejorar(int atributo) async {
    await _leer();
    final EstadoOnline e = (await estado()) ?? (throw const ErrorOnline('sin_peleador'));
    if (e.huecos == 0) throw const ErrorOnline('tope_de_division');
    if (e.base[atributo] + e.mejoras.where((i) => i == atributo).length >= kTopeDeAtributo) {
      throw const ErrorOnline('tope_de_atributo');
    }
    if (e.monedas < e.coste) throw const ErrorOnline('sin_monedas');
    _mio['monedas'] = e.monedas - e.coste;
    (_mio['mejoras'] as List).add(atributo + 1);
    await _escribir();
  }

  @override
  Future<String?> buscar() async {
    await _leer();
    final Map<String, dynamic>? p = _pelea;
    if (p != null && p['estado'] == 'pendiente') return p['id'] as String;
    final DateTime desde = _buscando ??= _ahora();
    if (_ahora().difference(desde) < esperaDeRival) return null;
    _buscando = null;
    final EstadoOnline e = (await estado())!;
    final Random azar = nuevoAzar();
    final EstiloOnline estilo = EstiloOnline.values[azar.nextInt(EstiloOnline.values.length)];
    // Un reparto movido, con las mejoras propias de tu división.
    final List<int> base = List.filled(kAtributosOnline.length, kPuntosDeSalida ~/ kAtributosOnline.length);
    for (int i = 0; i < 40; i++) {
      final int sube = azar.nextInt(8), baja = azar.nextInt(8);
      if (base[sube] >= kMaximoDeSalida || base[baja] <= kMinimoDeSalida || sube == baja) continue;
      base[sube]++;
      base[baja]--;
    }
    for (int i = kPuntosDeSalida; i < kPuntosDeSalida + mejorasAbiertas(e.division, e.marca) - azar.nextInt(2); i++) {
      base[azar.nextInt(8)]++;
    }
    final String id = '${_ahora().microsecondsSinceEpoch}';
    _pelea = {
      'id': id,
      'estado': 'pendiente',
      'semilla': azar.nextInt(1 << 31),
      'asaltoActual': 1,
      'plazo': _ahora().add(const Duration(seconds: 15)).toIso8601String(),
      'elecciones': <dynamic>[],
      'elegida': null,
      'relato': null,
      'a': {...fichaAJson(FichaOnline(e.nombre, e.estilo, e.atributos)), 'retrato': e.retrato ?? 0},
      'b': {
        ...fichaAJson(FichaOnline(_nombres[azar.nextInt(_nombres.length)], estilo, base)),
        // Que no salga con tu misma cara.
        'retrato': ((e.retrato ?? 0) + 1 + azar.nextInt(6)) % 7,
      },
    };
    await _escribir();
    return id;
  }

  Map<String, dynamic> _la(String id) => _pelea?['id'] == id ? _pelea! : (throw const ErrorOnline('no_es_tu_pelea'));

  @override
  Future<VistaPelea> ver(String pelea) async {
    await _leer();
    final Map<String, dynamic> p = _la(pelea);
    final DateTime plazo = DateTime.parse(p['plazo'] as String);
    if (p['estado'] == 'pendiente' && (p['elegida'] != null || !_ahora().isBefore(plazo))) {
      await _calcular(p);
    }
    final DateTime ahoraPlazo = DateTime.parse(p['plazo'] as String);
    return VistaPelea({
      'lado': 'a',
      'estado': p['estado'],
      'asaltoActual': p['asaltoActual'],
      'quedanMs': max(0, ahoraPlazo.difference(_ahora()).inMilliseconds),
      'elegido': p['elegida'] != null,
      'yo': {'nombre': p['a']['nombre'], 'estilo': p['a']['estilo'], 'retrato': p['a']['retrato']},
      'rival': {
        'nombre': p['b']['nombre'],
        'estilo': p['b']['estilo'],
        'retrato': p['b']['retrato'],
        'ultimas': <dynamic>[],
      },
      'relato': p['relato'],
      'ganador': p['ganador'],
      'metodo': p['metodo'],
      'asalto': p['asalto'],
    });
  }

  Future<void> _calcular(Map<String, dynamic> p) async {
    final int n = p['asaltoActual'] as int;
    (p['elecciones'] as List).add(p['elegida']);
    p['elegida'] = null;
    final Map<String, dynamic> relato = calcularPelea({
      'a': p['a'],
      'b': p['b'],
      'semilla': p['semilla'],
      'ladoA': {'elecciones': p['elecciones']},
      'ladoB': {'maquinaDesde': 1},
      'hasta': n,
    });
    final Map<String, dynamic> r = relato['resultado'] as Map<String, dynamic>;
    p['relato'] = relato;
    if (r['terminada'] == true || n == 3) {
      p['estado'] = 'resuelta';
      p['ganador'] = r['ganador'];
      p['metodo'] = r['metodo'];
      p['asalto'] = r['asalto'];
      _cobrar(r['ganador'] as String, r['metodo'] as String);
    } else {
      p['asaltoActual'] = n + 1;
      p['plazo'] = _ahora().add(const Duration(seconds: 75)).toIso8601String();
    }
    await _escribir();
  }

  /// Lo mismo que `aplicar_resultado` en la base de datos.
  void _cobrar(String ganador, String metodo) {
    final Map<String, dynamic> y = _mio;
    final int res = ganador == 'a' ? 1 : (ganador == 'b' ? -1 : 0);
    final int semana = _ahora().difference(DateTime.utc(2024)).inDays ~/ 7;
    if (y['semana'] != semana) {
      y['semana'] = semana;
      y['peleasDeLaSemana'] = 0;
    }
    y['peleasDeLaSemana'] = (y['peleasDeLaSemana'] as int) + 1;
    int premio = res == 1 ? 60 : (res == 0 ? 50 : 40);
    if ((y['peleasDeLaSemana'] as int) > 8) premio ~/= 4;
    y['monedas'] = (y['monedas'] as int) + premio;
    int puntos = y['puntos'] as int;
    int division = y['division'] as int, descensos = y['descensos'] as int;
    final int antes = division;
    final int? meta = division <= kMetaDeDivision.length ? kMetaDeDivision[division - 1] : null;
    if (meta != null && puntos >= meta) {
      // Combate de ascenso.
      if (res == 1) {
        division++;
        puntos = puntosAlSubir(division);
        descensos = 0;
      } else if (res == -1) {
        puntos = meta * 7 ~/ 10;
      }
    } else {
      puntos += res == 1
          ? kPuntosPorGanar + (metodo != 'DEC' ? kPuntosExtra : 0)
          : (res == -1 ? -kPuntosQuePierde[division - 1] : 0);
      if (res == 1) descensos = 0;
      if (meta != null && puntos >= meta) {
        puntos = meta;
      } else if (puntos < 0) {
        puntos = 0;
        descensos++;
        if (descensos >= 2 && division > 1) {
          division--;
          puntos = kMetaDeDivision[division - 1] * 6 ~/ 10;
          descensos = 0;
        }
      }
    }
    y['puntos'] = puntos;
    y['division'] = division;
    y['marca'] = division > antes
        ? 0
        : (division < antes ? kMarcas : max((y['marca'] as int?) ?? 0, marcaDe(division, puntos)));
    y['descensos'] = descensos;
    final String campo = res == 1 ? 'victorias' : (res == -1 ? 'derrotas' : 'empates');
    y[campo] = (y[campo] as int) + 1;
  }

  @override
  Future<void> elegir(String pelea, Eleccion eleccion) async {
    await _leer();
    final Map<String, dynamic> p = _la(pelea);
    if (p['estado'] != 'pendiente') throw const ErrorOnline('pelea_acabada');
    p['elegida'] = eleccionAJson(eleccion);
    await _escribir();
  }

  @override
  Future<List<FilaClasificacion>> clasificacion() async {
    final EstadoOnline? e = await estado();
    if (e == null) return const [];
    return [(nombre: e.nombre, puntos: e.puntos, victorias: e.victorias, derrotas: e.derrotas, yo: true)];
  }

  @override
  Future<void> borrarCuenta() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.remove(_guardado);
    _yo = _pelea = null;
  }
}
