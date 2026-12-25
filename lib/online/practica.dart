/// La práctica: las mismas cuentas que el servidor, guardadas en el móvil, con
/// rivales, gimnasios y compañeros inventados que decide la máquina.
library;

import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../azar.dart';
import 'pelea_online.dart';
import 'red.dart';
import 'reglas_online.dart';
import 'relato.dart';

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
const List<String> _pilas = [
  'Toro',
  'Iván',
  'Nico',
  'Bruno',
  'Rafa',
  'Dani',
  'Leo',
  'Marco',
  'Saúl',
  'Pablo',
  'Hugo',
  'Teo',
  'Gael',
  'Adri',
  'Izan',
  'Mario',
  'Lucas',
  'Álex',
  'Javi',
  'Óscar',
  'Kike',
  'Raúl',
  'Unai',
  'Aitor',
  'Diego',
  'Joel',
  'Erik',
  'Samu',
  'Ciro',
  'Enzo',
  'Noel',
  'Rubén',
];
const List<String> _apellidos = [
  'Vega',
  'Roca',
  'Salas',
  'Faria',
  'Lince',
  'Coloso',
  'Bastos',
  'Trueno',
  'Yunque',
  'Ceniza',
  'Marea',
  'Barros',
  'Fierro',
  'Roble',
  'Lobo',
  'Cuervo',
  'Brasa',
  'Peña',
  'Sierra',
  'Galán',
  'Duarte',
  'Ferro',
  'Molina',
  'Sol',
  'Navaja',
  'Puma',
  'Arena',
  'Volcán',
  'Norte',
  'Halcón',
  'Piedra',
];
const List<(String, int, int, int)> _gimnasiosDePrueba = [
  ('Dojo Cobra', 2, 210, 18),
  ('Team Yunque', 5, 165, 24),
  ('La Forja', 7, 120, 11),
  ('Jaula Norte', 9, 90, 29),
  ('Barrio Fight', 1, 45, 7),
];

String _nombreInventado(int n) => '${_pilas[n % _pilas.length]} ${_apellidos[(n * 7 + 3) % _apellidos.length]}';

class ServicioPractica implements ServicioOnline {
  ServicioPractica({DateTime Function()? reloj, this.esperaDeRival = const Duration(seconds: 2)})
    : _ahora = reloj ?? DateTime.now;

  final DateTime Function() _ahora;
  final Duration esperaDeRival;
  static const String _guardado = 'mma_online_practica';
  Map<String, dynamic>? _yo, _pelea, _gim;

  /// Lo que se guarda aparte: repeticiones compartidas, salón e historial de la semana.
  Map<String, dynamic> _extra = {};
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
      _gim = j['gim'] as Map<String, dynamic>?;
      _extra = (j['extra'] as Map<String, dynamic>?) ?? {};
    }
    _leido = true;
  }

  Future<void> _escribir() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.setString(_guardado, jsonEncode({'yo': _yo, 'pelea': _pelea, 'gim': _gim, 'extra': _extra}));
  }

  Map<String, dynamic> get _mio => _yo ?? (throw const ErrorOnline('sin_peleador'));

  int get _semana => _ahora().difference(DateTime.utc(2024)).inDays ~/ 7;

  /// Las peleas resueltas de esta semana: para las misiones.
  List<dynamic> get _deLaSemana {
    if (_extra['semana'] != _semana) {
      _extra['semana'] = _semana;
      _extra['peleas'] = <dynamic>[];
      _extra['cobradas'] = <dynamic>[];
    }
    return _extra['peleas'] as List;
  }

  // ── Peleador ──────────────────────────────────────────────────────
  @override
  Future<EstadoOnline?> estado() async {
    await _leer();
    final Map<String, dynamic>? y = _yo;
    if (y == null) return null;
    DateTime acaba = DateTime.parse(y['acaba'] as String);
    if (!_ahora().isBefore(acaba)) {
      _cerrarTemporada(y);
      acaba = _ahora().add(const Duration(days: 14));
      y['acaba'] = acaba.toIso8601String();
      await _escribir();
    }
    return EstadoOnline({
      ...y,
      'titulos': _titulos(y),
      'misiones': _misiones(),
      'acabaEnSegundos': acaba.difference(_ahora()).inSeconds,
    });
  }

  void _cerrarTemporada(Map<String, dynamic> y) {
    final List<dynamic> salon = _extra['salon'] as List? ?? <dynamic>[];
    final int temporada = (_extra['temporada'] as int?) ?? 1;
    if ((y['victorias'] as int) + (y['derrotas'] as int) + (y['empates'] as int) > 0) {
      salon.insert(0, {
        'temporada': temporada,
        'filas': [
          {
            'puesto': 1,
            'nombre': y['nombre'],
            'apodo': y['apodo'] ?? '',
            'division': y['division'],
            'puntos': y['puntos'],
          },
        ],
        'gimnasios': [
          if (_gim != null && (_gim!['trofeos'] as int) > 0)
            {'nombre': _gim!['nombre'], 'insignia': _gim!['insignia'], 'trofeos': _gim!['trofeos']},
        ],
      });
    }
    _extra['salon'] = salon.take(6).toList();
    _extra['temporada'] = temporada + 1;
    if ((y['division'] as int) >= kBajaDesde) {
      y['division'] = (y['division'] as int) - 1;
      y['puntos'] = 0;
      y['descensos'] = 0;
      y['marca'] = kMarcas;
    }
    y['puedeCambiarEstilo'] = true;
  }

  @override
  Future<void> crear(String nombre, EstiloOnline estilo, List<int> base) async {
    await _leer();
    final String n = nombre.trim();
    if (n.length < 3 || n.length > 20) throw const ErrorOnline('nombre_no_valido');
    if (!repartoValido(base)) throw const ErrorOnline('reparto_invalido');
    _yo = {
      'nombre': n,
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
      'racha': 0,
      'mejorRacha': 0,
      'apodo': '',
      'titulo': 'novato',
      'calzon': 0,
      'entrada': 0,
      'kos': 0,
      'sumisiones': 0,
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

  List<String> _titulos(Map<String, dynamic> y) => [
    'novato',
    if ((y['kos'] as int? ?? 0) >= 10) 'noqueador',
    if ((y['sumisiones'] as int? ?? 0) >= 10) 'sumisionador',
    if ((y['mejorRacha'] as int? ?? 0) >= 5) 'imparable',
    if ((y['victorias'] as int) + (y['derrotas'] as int) + (y['empates'] as int) >= 50) 'veterano',
    if ((y['division'] as int) >= 5) 'mundialista',
    if ((y['coronas'] as int? ?? 0) > 0) 'campeon',
  ];

  @override
  Future<void> personalizar(String apodo, String titulo, int calzon, int entrada) async {
    await _leer();
    final String a = apodo.trim();
    if (a.length > 16) throw const ErrorOnline('nombre_no_valido');
    if (!_titulos(_mio).contains(titulo)) throw const ErrorOnline('titulo_no_ganado');
    if ((_mio['division'] as int) < kDivisionDelCalzon[calzon]) throw const ErrorOnline('color_bloqueado');
    _mio.addAll({'apodo': a, 'titulo': titulo, 'calzon': calzon, 'entrada': entrada});
    await _escribir();
  }

  // ── Misiones ──────────────────────────────────────────────────────
  List<Map<String, dynamic>> _misiones() {
    final List<dynamic> mias = _deLaSemana;
    int cuenta(bool Function(dynamic) si) => mias.where(si).length;
    int racha = 0, mejor = 0;
    for (final p in mias) {
      if (p['tipo'] != 'liga') continue;
      racha = p['res'] == 1 ? racha + 1 : 0;
      mejor = max(mejor, racha);
    }
    final int k = _semana;
    final List<int> tres = [k % 8, (k + 3) % 8, (k + 5) % 8]..sort();
    return [
      for (final int n in tres)
        {
          'n': n,
          'tipo': kMisiones[n].$1,
          'meta': kMisiones[n].$2,
          'premio': kMisiones[n].$3,
          'hecho': min(kMisiones[n].$2, switch (kMisiones[n].$1) {
            'ganar' => cuenta((p) => p['res'] == 1),
            'antes' => cuenta((p) => p['res'] == 1 && p['metodo'] != 'DEC' && p['metodo'] != 'DRAW'),
            'pelear' => cuenta((p) => p['tipo'] == 'liga'),
            'sumision' => cuenta((p) => p['res'] == 1 && p['metodo'] == 'SUB'),
            'ko' => cuenta((p) => p['res'] == 1 && '${p['metodo']}'.contains('KO')),
            'puntos' => cuenta((p) => p['res'] == 1 && p['metodo'] == 'DEC'),
            'guerra' => cuenta((p) => p['tipo'] == 'guerra'),
            _ => mejor,
          }),
          'cobrada': (_extra['cobradas'] as List).contains(n),
        },
    ];
  }

  @override
  Future<void> cobrarMision(int n) async {
    await _leer();
    final Map<String, dynamic> y = _mio;
    final Map<String, dynamic> m = _misiones().firstWhere(
      (m) => m['n'] == n,
      orElse: () => throw const ErrorOnline('mision_no_disponible'),
    );
    if (m['cobrada'] == true) throw const ErrorOnline('ya_cobrada');
    if ((m['hecho'] as int) < (m['meta'] as int)) throw const ErrorOnline('mision_sin_acabar');
    (_extra['cobradas'] as List).add(n);
    y['monedas'] = (y['monedas'] as int) + (m['premio'] as int);
    await _escribir();
  }

  // ── Peleas ────────────────────────────────────────────────────────
  Map<String, dynamic> _ficha(EstadoOnline e) => {
    ...fichaAJson(FichaOnline(e.nombre, e.estilo, e.atributos)),
    'apodo': e.apodo,
    'titulo': e.titulo,
    'calzon': e.calzon,
    'entrada': e.entrada,
  };

  /// Un peleador inventado con ese total de atributos.
  Map<String, dynamic> _inventado(String nombre, int total, Random azar) {
    final List<int> a = List.filled(8, total ~/ 8);
    for (int i = 0; i < total % 8; i++) {
      a[i]++;
    }
    for (int i = 0; i < 30; i++) {
      final int sube = azar.nextInt(8), baja = azar.nextInt(8);
      if (sube == baja || a[sube] >= 85 || a[baja] <= kMinimoDeSalida) continue;
      a[sube]++;
      a[baja]--;
    }
    return {'nombre': nombre, 'estilo': EstiloOnline.values[azar.nextInt(6)].name, 'atributos': a};
  }

  String _nuevaPelea(
    Map<String, dynamic> mia,
    Map<String, dynamic> suya,
    String tipo, {
    bool revancha = false,
    int? objetivo,
  }) {
    final String id = '${_ahora().microsecondsSinceEpoch}';
    _pelea = {
      'id': id,
      'estado': 'pendiente',
      'tipo': tipo,
      'revancha': revancha,
      'objetivo': objetivo,
      'semilla': nuevoAzar().nextInt(1 << 31),
      'asaltoActual': 1,
      'plazo': _ahora().add(const Duration(seconds: 15)).toIso8601String(),
      'elecciones': <dynamic>[],
      'elegida': null,
      'relato': null,
      'a': mia,
      'b': suya,
    };
    return id;
  }

  bool get _pendiente => _pelea?['estado'] == 'pendiente';

  @override
  Future<String?> buscar() async {
    await _leer();
    if (_pendiente) return _pelea!['id'] as String;
    final DateTime desde = _buscando ??= _ahora();
    if (_ahora().difference(desde) < esperaDeRival) return null;
    _buscando = null;
    final EstadoOnline e = (await estado())!;
    final Random azar = nuevoAzar();
    // A veces vuelve alguien que te ganó: la revancha.
    final String? cuenta = _extra['teGano'] as String?;
    final bool revancha = cuenta != null && azar.nextInt(3) == 0;
    final int total = kPuntosDeSalida + mejorasAbiertas(e.division, e.marca) - azar.nextInt(2);
    final String id = _nuevaPelea(
      _ficha(e),
      _inventado(revancha ? cuenta : _nombres[azar.nextInt(_nombres.length)], total, azar),
      'liga',
      revancha: revancha,
    );
    await _escribir();
    return id;
  }

  Map<String, dynamic> _la(String id) => _pelea?['id'] == id ? _pelea! : (throw const ErrorOnline('no_es_tu_pelea'));

  Map<String, dynamic> _cartel(Map<String, dynamic> f) => {...f}..remove('atributos');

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
      'tipo': p['tipo'] ?? 'liga',
      'revancha': p['revancha'] ?? false,
      'asaltoActual': p['asaltoActual'],
      'quedanMs': max(0, ahoraPlazo.difference(_ahora()).inMilliseconds),
      'elegido': p['elegida'] != null,
      'yo': _cartel(p['a'] as Map<String, dynamic>),
      'rival': {..._cartel(p['b'] as Map<String, dynamic>), 'ultimas': <dynamic>[]},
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
      _resuelta(p, r['ganador'] as String, r['metodo'] as String);
    } else {
      p['asaltoActual'] = n + 1;
      p['plazo'] = _ahora().add(const Duration(seconds: 75)).toIso8601String();
    }
    await _escribir();
  }

  /// Lo mismo que `resolver_pelea` en la base de datos.
  void _resuelta(Map<String, dynamic> p, String ganador, String metodo) {
    final int res = ganador == 'a' ? 1 : (ganador == 'b' ? -1 : 0);
    final String tipo = p['tipo'] as String? ?? 'liga';
    if (tipo == 'reto') return;
    final List<dynamic> semana = _deLaSemana;
    semana.add({'tipo': tipo, 'res': res, 'metodo': metodo});
    final Map<String, dynamic> y = _mio;
    if (res == 1) {
      if (metodo.contains('KO')) y['kos'] = (y['kos'] as int? ?? 0) + 1;
      if (metodo == 'SUB') y['sumisiones'] = (y['sumisiones'] as int? ?? 0) + 1;
    }
    if (tipo == 'guerra') {
      _ataqueResuelto(p['objetivo'] as int, res, metodo);
      y['monedas'] = (y['monedas'] as int) + (res == 1 ? 40 : 25);
      return;
    }
    _cobrar(res, metodo, p['revancha'] == true);
    if (res == -1) {
      _extra['teGano'] = p['b']['nombre'];
    } else if (res == 1 && _extra['teGano'] == p['b']['nombre']) {
      _extra.remove('teGano');
    }
    y['ultimas'] = <dynamic>[
      {
        'contra': p['b']['nombre'],
        'resultado': res == 1 ? 'V' : (res == -1 ? 'D' : 'E'),
        'metodo': metodo,
        'asalto': p['asalto'],
      },
      ...(y['ultimas'] as List? ?? const []).take(4),
    ];
  }

  /// Lo mismo que `aplicar_resultado` en la base de datos.
  void _cobrar(int res, String metodo, bool revancha) {
    final Map<String, dynamic> y = _mio;
    if (y['semana'] != _semana) {
      y['semana'] = _semana;
      y['peleasDeLaSemana'] = 0;
    }
    y['peleasDeLaSemana'] = (y['peleasDeLaSemana'] as int) + 1;
    int premio = res == 1 ? 60 : (res == 0 ? 50 : 40);
    if ((y['peleasDeLaSemana'] as int) > 8) premio ~/= 4;
    y['monedas'] = (y['monedas'] as int) + premio;
    int racha = y['racha'] as int? ?? 0;
    if (res == 1) racha++;
    if (res == -1) racha = 0;
    y['racha'] = racha;
    y['mejorRacha'] = max(y['mejorRacha'] as int? ?? 0, racha);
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
          ? kPuntosPorGanar +
                (metodo != 'DEC' ? kPuntosExtra : 0) +
                (racha >= kRacha ? kPuntosDeRacha : 0) +
                (revancha ? kPuntosDeRevancha : 0)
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
    _yo = _pelea = _gim = null;
    _extra = {};
  }

  // ── Retos, repeticiones y salón ───────────────────────────────────
  static const String _letras = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  String _codigo() {
    final Random azar = nuevoAzar();
    return [for (int i = 0; i < 6; i++) _letras[azar.nextInt(_letras.length)]].join();
  }

  @override
  Future<String> miCodigo() async {
    await _leer();
    final String c = (_mio['codigo'] as String?) ?? _codigo();
    _mio['codigo'] = c;
    await _escribir();
    return c;
  }

  @override
  Future<String?> esperarReto() async => null;

  @override
  Future<String> retar(String codigo) async {
    final EstadoOnline e = (await estado()) ?? (throw const ErrorOnline('sin_peleador'));
    final String c = codigo.trim().toUpperCase();
    if (c == _mio['codigo']) throw const ErrorOnline('eres_tu');
    if (c.length != 6 || c.split('').any((l) => !_letras.contains(l))) throw const ErrorOnline('codigo_no_existe');
    if (_pendiente) throw const ErrorOnline('pelea_pendiente');
    // En la práctica, cada código es siempre el mismo amigo inventado.
    final int h = c.codeUnits.fold(7, (s, u) => (s * 31 + u) & 0x3fffffff);
    final String id = _nuevaPelea(_ficha(e), _inventado(_nombreInventado(h), kPuntosDeSalida + 4, Random(h)), 'reto');
    await _escribir();
    return id;
  }

  @override
  Future<String> compartir(String pelea) async {
    await _leer();
    final Map<String, dynamic> p = _la(pelea);
    if (p['estado'] != 'resuelta') throw const ErrorOnline('no_es_tu_pelea');
    final String c = (p['codigo'] as String?) ?? _codigo();
    p['codigo'] = c;
    final Map<String, dynamic> guardadas = (_extra['repeticiones'] as Map<String, dynamic>?) ?? {};
    guardadas[c] = {
      'a': _cartel(p['a'] as Map<String, dynamic>),
      'b': _cartel(p['b'] as Map<String, dynamic>),
      'ganador': p['ganador'],
      'metodo': p['metodo'],
      'asalto': p['asalto'],
      'relato': p['relato'],
    };
    // Solo las cinco últimas: ocupan.
    while (guardadas.length > 5) {
      guardadas.remove(guardadas.keys.first);
    }
    _extra['repeticiones'] = guardadas;
    await _escribir();
    return c;
  }

  @override
  Future<VistaPelea> repeticion(String codigo) async {
    await _leer();
    final dynamic r = (_extra['repeticiones'] as Map<String, dynamic>?)?[codigo.trim().toUpperCase()];
    if (r == null) throw const ErrorOnline('codigo_no_existe');
    return vistaDeRepeticion(r as Map<String, dynamic>);
  }

  @override
  Future<List<TemporadaDelSalon>> salon() async {
    await estado();
    return salonDeJson(_extra['salon'] as List? ?? const []);
  }

  // ── Gimnasios ─────────────────────────────────────────────────────
  @override
  Future<List<FilaGimnasio>> buscarGimnasios(String texto) async => [
    for (final (i, g) in _gimnasiosDePrueba.indexed)
      if (g.$1.toLowerCase().contains(texto.trim().toLowerCase()))
        (id: '$i', nombre: g.$1, insignia: g.$2, trofeos: g.$3, miembros: g.$4),
  ];

  List<Map<String, dynamic>> _companeros(int cuantos, int semilla) {
    final Random azar = Random(semilla);
    return [
      for (int i = 0; i < cuantos; i++)
        {
          'id': 'c$i',
          'nombre': _nombreInventado(semilla + i * 5),
          'division': 1 + azar.nextInt(3),
          'victorias': azar.nextInt(30),
          'derrotas': azar.nextInt(18),
        },
    ];
  }

  @override
  Future<void> crearGimnasio(String nombre, int insignia) async {
    await _leer();
    if (_gim != null) throw const ErrorOnline('ya_tienes_gimnasio');
    final String n = nombre.trim();
    if (n.length < 3 || n.length > 20) throw const ErrorOnline('nombre_no_valido');
    if (_gimnasiosDePrueba.any((g) => g.$1.toLowerCase() == n.toLowerCase())) {
      throw const ErrorOnline('nombre_repetido');
    }
    _mio;
    _gim = {
      'nombre': n,
      'insignia': insignia,
      'trofeos': 0,
      'ganadas': 0,
      'perdidas': 0,
      'soyLider': true,
      'otros': <dynamic>[],
      'guerra': null,
    };
    await _escribir();
  }

  @override
  Future<void> unirse(String id) async {
    await _leer();
    if (_gim != null) throw const ErrorOnline('ya_tienes_gimnasio');
    final (String nombre, int insignia, int trofeos, int miembros) = _gimnasiosDePrueba[int.parse(id)];
    _mio;
    _gim = {
      'nombre': nombre,
      'insignia': insignia,
      'trofeos': trofeos,
      'ganadas': trofeos ~/ 30,
      'perdidas': 3,
      'soyLider': false,
      'otros': _companeros(miembros, 40 + insignia),
      'guerra': null,
    };
    await _escribir();
  }

  @override
  Future<void> salirDelGimnasio() async {
    await _leer();
    _gim = null;
    await _escribir();
  }

  @override
  Future<void> expulsar(String miembro) async {
    await _leer();
    if (_gim?['soyLider'] != true) throw const ErrorOnline('no_eres_el_lider');
    (_gim!['otros'] as List).removeWhere((m) => m['id'] == miembro);
    await _escribir();
  }

  static int _media(Map<String, dynamic> f) => (f['atributos'] as List).fold(0, (s, v) => s + (v as num).toInt());

  @override
  Future<void> declararGuerra(int tamano) async {
    final EstadoOnline e = (await estado()) ?? (throw const ErrorOnline('sin_peleador'));
    final Map<String, dynamic> g = _gim ?? (throw const ErrorOnline('no_eres_el_lider'));
    final Map<String, dynamic>? vieja = g['guerra'] as Map<String, dynamic>?;
    if (vieja != null && vieja['estado'] != 'acabada') throw const ErrorOnline('ya_hay_guerra');
    // En la práctica declara cualquiera: así se puede probar en un gimnasio ajeno.
    if (![10, 20, 30].contains(tamano)) throw const ErrorOnline('tamano_no_valido');
    g['guerra'] = <String, dynamic>{
      'estado': 'buscando',
      'tamano': tamano,
      'creada': _ahora().toIso8601String(),
      'mia': _ficha(e),
    };
    await _escribir();
  }

  @override
  Future<void> cancelarGuerra() async {
    await _leer();
    if (_gim?['guerra']?['estado'] == 'buscando') _gim!['guerra'] = null;
    await _escribir();
  }

  /// Monta los dos planteles y programa a quienes pelean solos.
  void _empezar(Map<String, dynamic> w) {
    final Random azar = nuevoAzar();
    final int n = w['tamano'] as int;
    final Map<String, dynamic> mia = w['mia'] as Map<String, dynamic>;
    final int total = _media(mia);
    final List<dynamic> otros = _gim!['otros'] as List;
    final List<dynamic> a = [
      {'nombre': mia['nombre'], 'ficha': mia, 'yo': true, 'sparring': false},
      for (int i = 0; i < n - 1; i++)
        {
          'nombre': i < otros.length ? otros[i]['nombre'] : _nombreInventado(azar.nextInt(900) + i),
          'ficha': _inventado(
            i < otros.length ? otros[i]['nombre'] as String : 'Sparring',
            total - azar.nextInt(3),
            azar,
          ),
          'yo': false,
          'sparring': i >= otros.length,
        },
    ];
    final List<dynamic> b = [
      for (int i = 0; i < n; i++)
        {'ficha': _inventado(_nombreInventado(azar.nextInt(900) + i * 3), _media(a[i]['ficha']), azar)},
    ];
    final (String nombre, int insignia, int _, int _) = _gimnasiosDePrueba
        .where((x) => x.$1 != _gim!['nombre'])
        .toList()[azar.nextInt(4)];
    final DateTime ahora = _ahora();
    w.addAll({
      'estado': 'en_curso',
      'acaba': ahora.add(const Duration(hours: 24)).toIso8601String(),
      'rival': {'nombre': nombre, 'insignia': insignia, 'bot': true},
      'a': a,
      'b': b,
      'ataques': <dynamic>[
        for (final String lado in ['a', 'b'])
          for (int i = 0; i < n; i++)
            if (lado == 'b' || i > 0)
              for (int k = 0; k < 2; k++)
                {
                  'lado': lado,
                  'atacante': i,
                  'defensor': null,
                  'estrellas': null,
                  'cuando': ahora.add(Duration(minutes: 2 + azar.nextInt(22 * 60))).toIso8601String(),
                },
      ],
    });
  }

  static int _estrellasDe(List<dynamic> ataques, String lado, int defensor) => ataques
      .where((t) => t['lado'] == lado && t['defensor'] == defensor && t['estrellas'] != null)
      .fold(0, (m, t) => max(m, t['estrellas'] as int));

  static int _total(Map<String, dynamic> w, String lado) =>
      [for (int i = 0; i < (w['tamano'] as int); i++) _estrellasDe(w['ataques'] as List, lado, i)]
          .fold(0, (s, v) => s + v);

  void _ataqueResuelto(int defensor, int res, String metodo) {
    final Map<String, dynamic>? w = _gim?['guerra'] as Map<String, dynamic>?;
    if (w == null || w['estado'] != 'en_curso') return;
    (w['ataques'] as List).add({
      'lado': 'a',
      'atacante': 0,
      'defensor': defensor,
      'estrellas': res == 1 && metodo != 'DEC' ? 3 : (res == 1 ? 2 : (res == 0 ? 1 : 0)),
      'cuando': null,
    });
  }

  /// Lo mismo que `avanzar_guerra` en la base de datos.
  void _avanzarGuerra() {
    final Map<String, dynamic>? w = _gim?['guerra'] as Map<String, dynamic>?;
    if (w == null) return;
    if (w['estado'] == 'buscando' && _ahora().difference(DateTime.parse(w['creada'] as String)) >= esperaDeRival) {
      _empezar(w);
    }
    if (w['estado'] != 'en_curso') return;
    final Random azar = nuevoAzar();
    final DateTime acaba = DateTime.parse(w['acaba'] as String);
    final DateTime tope = _ahora().isBefore(acaba) ? _ahora() : acaba;
    final List<dynamic> ataques = w['ataques'] as List;
    for (final t in ataques) {
      if (t['estrellas'] != null || t['cuando'] == null || DateTime.parse(t['cuando'] as String).isAfter(tope)) {
        continue;
      }
      final String lado = t['lado'] as String;
      final List<dynamic> suyos = w[lado == 'a' ? 'b' : 'a'] as List;
      final int yo = _media(w[lado][t['atacante'] as int]['ficha'] as Map<String, dynamic>);
      final Set<int> ya = {
        for (final x in ataques)
          if (x['lado'] == lado && x['atacante'] == t['atacante'] && x['defensor'] != null) x['defensor'] as int,
      };
      final List<(int, int, double)> posibles = [
        for (int i = 0; i < suyos.length; i++)
          if (!ya.contains(i))
            (
              i,
              _estrellasDe(ataques, lado, i),
              (_media(suyos[i]['ficha'] as Map<String, dynamic>) - yo).abs() + azar.nextDouble(),
            ),
      ]..sort((x, y) => x.$2 != y.$2 ? x.$2 - y.$2 : x.$3.compareTo(y.$3));
      final int d = posibles.first.$1;
      final double prob = 1 / (1 + exp(-(yo - _media(suyos[d]['ficha'] as Map<String, dynamic>)) * 0.026));
      final double r = azar.nextDouble();
      t['defensor'] = d;
      t['estrellas'] = r < prob * 0.45 ? 3 : (r < prob ? 2 : (r < prob + 0.03 ? 1 : 0));
    }
    final int hechos = ataques.where((t) => t['estrellas'] != null).length;
    if (_ahora().isBefore(acaba) && hechos < (w['tamano'] as int) * 4) return;
    final int mias = _total(w, 'a'), suyas = _total(w, 'b');
    w['estado'] = 'acabada';
    w['resultado'] = mias > suyas ? 'V' : (mias < suyas ? 'D' : 'E');
    final Map<String, dynamic> g = _gim!;
    g['trofeos'] = max(0, (g['trofeos'] as int) + (mias > suyas ? 15 : (mias < suyas ? -7 : 2)));
    if (mias > suyas) g['ganadas'] = (g['ganadas'] as int) + 1;
    if (mias < suyas) g['perdidas'] = (g['perdidas'] as int) + 1;
    if (ataques.any((t) => t['lado'] == 'a' && t['atacante'] == 0 && t['estrellas'] != null)) {
      _mio['monedas'] = (_mio['monedas'] as int) + (mias > suyas ? 150 : (mias == suyas ? 100 : 60));
    }
  }

  @override
  Future<Gimnasio?> gimnasio() async {
    final EstadoOnline? e = await estado();
    final Map<String, dynamic>? g = _gim;
    if (e == null || g == null) return null;
    _avanzarGuerra();
    await _escribir();
    final Map<String, dynamic>? w = g['guerra'] as Map<String, dynamic>?;
    return Gimnasio({
      ...g,
      'miembros': [
        {
          'id': 'yo',
          'nombre': e.nombre,
          'apodo': e.apodo,
          'division': e.division,
          'victorias': e.victorias,
          'derrotas': e.derrotas,
          'yo': true,
          'lider': g['soyLider'],
        },
        for (final (i, m) in (g['otros'] as List).indexed)
          {...m as Map<String, dynamic>, 'lider': i == 0 && g['soyLider'] != true},
      ],
      'guerra': w == null ? null : _vistaDeGuerra(w),
    });
  }

  Map<String, dynamic> _vistaDeGuerra(Map<String, dynamic> w) {
    if (w['estado'] == 'buscando') return {'estado': 'buscando', 'tamano': w['tamano']};
    final List<dynamic> t = w['ataques'] as List;
    final List<dynamic> mios = t.where((x) => x['lado'] == 'a' && x['atacante'] == 0 && x['cuando'] == null).toList();
    return {
      'estado': w['estado'],
      'tamano': w['tamano'],
      'quedanSegundos': max(0, DateTime.parse(w['acaba'] as String).difference(_ahora()).inSeconds),
      'rival': w['rival'],
      'estrellas': _total(w, 'a'),
      'suyas': _total(w, 'b'),
      'resultado': w['resultado'],
      'ataques': mios.length,
      'alineado': true,
      'rivales': [
        for (final (i, r) in (w['b'] as List).indexed)
          {
            'pos': i + 1,
            'nombre': r['ficha']['nombre'],
            'media': (_media(r['ficha'] as Map<String, dynamic>) / 8).round(),
            'estilo': r['ficha']['estilo'],
            'estrellas': _estrellasDe(t, 'a', i),
            'atacado': mios.any((x) => x['defensor'] == i),
          },
      ],
      'mios': [
        for (final (i, m) in (w['a'] as List).indexed)
          {
            'nombre': m['nombre'],
            'sparring': m['sparring'],
            'hechos': t.where((x) => x['lado'] == 'a' && x['atacante'] == i && x['estrellas'] != null).length,
            'estrellas': t
                .where((x) => x['lado'] == 'a' && x['atacante'] == i)
                .fold(0, (s, x) => s + (x['estrellas'] as int? ?? 0)),
          },
      ],
    };
  }

  @override
  Future<String> atacar(int pos) async {
    final EstadoOnline e = (await estado()) ?? (throw const ErrorOnline('sin_peleador'));
    _avanzarGuerra();
    final Map<String, dynamic>? w = _gim?['guerra'] as Map<String, dynamic>?;
    if (w == null || w['estado'] != 'en_curso') throw const ErrorOnline('sin_guerra');
    if (_pendiente) throw const ErrorOnline('pelea_pendiente');
    final List<dynamic> mios = (w['ataques'] as List)
        .where((x) => x['lado'] == 'a' && x['atacante'] == 0 && x['cuando'] == null)
        .toList();
    if (mios.length >= 2) throw const ErrorOnline('sin_ataques');
    if (mios.any((x) => x['defensor'] == pos - 1)) throw const ErrorOnline('ya_atacado');
    final String id = _nuevaPelea(
      _ficha(e),
      Map<String, dynamic>.from(w['b'][pos - 1]['ficha'] as Map),
      'guerra',
      objetivo: pos - 1,
    );
    await _escribir();
    return id;
  }
}
