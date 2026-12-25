/// De dónde salen los datos del online. Dos caras de lo mismo: el servidor
/// (Supabase) y la práctica contra la máquina, que guarda todo en el móvil y
/// sigue las mismas reglas. Las pantallas no saben con cuál hablan.
library;

import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'pelea_online.dart';
import 'reglas_online.dart';
import 'relato.dart';
import 'social.dart';

export 'practica.dart';
export 'social.dart';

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
  List<PeleaAnterior> get ultimas => peleasDeJson(j['ultimas'] as List? ?? const []);

  int? get meta => division <= kMetaDeDivision.length ? kMetaDeDivision[division - 1] : null;
  int get puntos => (j['puntos'] as num).toInt();
  int get victorias => (j['victorias'] as num).toInt();
  int get derrotas => (j['derrotas'] as num).toInt();
  int get empates => (j['empates'] as num).toInt();
  int get racha => (j['racha'] as num?)?.toInt() ?? 0;
  bool get enRacha => racha >= kRacha;
  String get apodo => j['apodo'] as String? ?? '';
  String get titulo => j['titulo'] as String? ?? 'novato';
  List<String> get titulos => [
    for (final t in j['titulos'] as List? ?? const ['novato']) t as String,
  ];
  int get calzon => (j['calzon'] as num?)?.toInt() ?? 0;
  int get entrada => (j['entrada'] as num?)?.toInt() ?? 0;
  List<Mision> get misiones => [for (final m in j['misiones'] as List? ?? const []) Mision(m as Map<String, dynamic>)];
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

  /// liga, reto (con un amigo, sin premio) o guerra (entre gimnasios).
  String get tipo => j['tipo'] as String? ?? 'liga';
  bool get revancha => j['revancha'] as bool? ?? false;
  Cartel get miCartel => Cartel(j['yo'] as Map<String, dynamic>);
  Cartel get cartelRival => Cartel(j['rival'] as Map<String, dynamic>);
  String get yo => j['yo']['nombre'] as String;
  String get rival => j['rival']['nombre'] as String;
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

  List<PeleaAnterior> get ultimasDelRival => peleasDeJson(j['rival']['ultimas'] as List);
}

List<PeleaAnterior> peleasDeJson(List<dynamic> l) => [
  for (final u in l)
    (
      contra: u['contra'] as String,
      resultado: u['resultado'] as String,
      metodo: u['metodo'] as String? ?? '',
      asalto: (u['asalto'] as num?)?.toInt() ?? 0,
      tacticas: [for (final t in u['tacticas'] as List? ?? const []) t as String?],
    ),
];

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
  Future<void> crear(String nombre, EstiloOnline estilo, List<int> base);
  Future<void> cambiarEstilo(EstiloOnline estilo);

  /// Sube un atributo (índice 0-7) con puntos de entrenamiento.
  Future<void> mejorar(int atributo);

  /// Se llama cada pocos segundos; devuelve el id de la pelea cuando la hay.
  Future<String?> buscar();
  Future<VistaPelea> ver(String pelea);
  Future<void> elegir(String pelea, Eleccion eleccion);
  Future<List<FilaClasificacion>> clasificacion();
  Future<void> borrarCuenta();

  Future<void> personalizar(String apodo, String titulo, int calzon, int entrada);
  Future<void> cobrarMision(int n);

  // Retar a un amigo y repeticiones.
  Future<String> miCodigo();

  /// Mientras se espera a un amigo: el id de la pelea si ya ha entrado.
  Future<String?> esperarReto();
  Future<String> retar(String codigo);
  Future<String> compartir(String pelea);
  Future<VistaPelea> repeticion(String codigo);
  Future<List<TemporadaDelSalon>> salon();

  // Gimnasios.
  Future<Gimnasio?> gimnasio();
  Future<List<FilaGimnasio>> buscarGimnasios(String texto);
  Future<void> crearGimnasio(String nombre, int insignia);
  Future<void> unirse(String id);
  Future<void> salirDelGimnasio();
  Future<void> expulsar(String miembro);
  Future<void> declararGuerra(int tamano);
  Future<void> cancelarGuerra();

  /// Ataca al rival [pos] y devuelve la pelea.
  Future<String> atacar(int pos);
}

List<FilaGimnasio> gimnasiosDeJson(List<dynamic> l) => [
  for (final g in l)
    (
      id: g['id'] as String,
      nombre: g['nombre'] as String,
      insignia: (g['insignia'] as num).toInt(),
      trofeos: (g['trofeos'] as num).toInt(),
      miembros: (g['miembros'] as num).toInt(),
    ),
];

/// La repetición se ve como una pelea ya resuelta, desde la esquina de A.
VistaPelea vistaDeRepeticion(Map<String, dynamic> r) => VistaPelea({
  'lado': 'a',
  'estado': 'resuelta',
  'tipo': 'reto',
  'asaltoActual': r['asalto'],
  'quedanMs': 0,
  'elegido': true,
  'yo': r['a'],
  'rival': {...r['b'] as Map<String, dynamic>, 'ultimas': <dynamic>[]},
  'relato': r['relato'],
  'ganador': r['ganador'],
  'metodo': r['metodo'],
  'asalto': r['asalto'],
});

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
  Future<void> crear(String nombre, EstiloOnline estilo, List<int> base) =>
      _rpc('crear_peleador', {'p_nombre': nombre, 'p_estilo': estilo.name, 'p_base': base});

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

  @override
  Future<void> personalizar(String apodo, String titulo, int calzon, int entrada) =>
      _rpc('personalizar', {'p_apodo': apodo, 'p_titulo': titulo, 'p_calzon': calzon, 'p_entrada': entrada});

  @override
  Future<void> cobrarMision(int n) => _rpc('cobrar_mision', {'p_mision': n});

  @override
  Future<String> miCodigo() async => await _rpc('mi_codigo') as String;

  @override
  Future<String?> esperarReto() async => await _rpc('esperar_reto') as String?;

  @override
  Future<String> retar(String codigo) async => await _rpc('retar', {'p_codigo': codigo}) as String;

  @override
  Future<String> compartir(String pelea) async => await _rpc('compartir', {'p_pelea': pelea}) as String;

  @override
  Future<VistaPelea> repeticion(String codigo) async {
    final dynamic j = await _rpc('repeticion', {'p_codigo': codigo});
    if (j == null) throw const ErrorOnline('codigo_no_existe');
    return vistaDeRepeticion(j as Map<String, dynamic>);
  }

  @override
  Future<List<TemporadaDelSalon>> salon() async => salonDeJson(await _rpc('salon') as List);

  @override
  Future<Gimnasio?> gimnasio() async {
    final dynamic j = await _rpc('mi_gimnasio');
    return j == null ? null : Gimnasio(j as Map<String, dynamic>);
  }

  @override
  Future<List<FilaGimnasio>> buscarGimnasios(String texto) async =>
      gimnasiosDeJson(await _rpc('buscar_gimnasios', {'p_texto': texto}) as List);

  @override
  Future<void> crearGimnasio(String nombre, int insignia) =>
      _rpc('crear_gimnasio', {'p_nombre': nombre, 'p_insignia': insignia});

  @override
  Future<void> unirse(String id) => _rpc('unirse_gimnasio', {'p_gimnasio': id});

  @override
  Future<void> salirDelGimnasio() => _rpc('salir_gimnasio');

  @override
  Future<void> expulsar(String miembro) => _rpc('expulsar', {'p_peleador': miembro});

  @override
  Future<void> declararGuerra(int tamano) => _rpc('declarar_guerra', {'p_tamano': tamano});

  @override
  Future<void> cancelarGuerra() => _rpc('cancelar_guerra');

  @override
  Future<String> atacar(int pos) async => await _rpc('atacar', {'p_pos': pos}) as String;
}
