// La memoria del mundo: qué pasó, cuándo, quién estaba y por qué. Un hecho se
// escribe una vez y no se cambia; quien quiera contarlo (una noticia, vuestra
// historia antes de la pelea, más adelante la vitrina y los documentales) lo
// lee de aquí.
//
//   · Los hechos van por el número de cada uno (lib/persona.dart): se puede
//     cambiar de nombre sin perder el pasado.
//   · De cada persona nombrada queda una ficha, para que siga teniendo nombre
//     cuando ya no esté en el mundo.
//   · No se inventa nada: una partida de antes empieza con lo que ya tenía
//     guardado (tus peleas y los campeones) y recuerda el resto desde hoy.
//
// Se guarda aparte de la partida (SaveGame, 'mma_manager_archivo_v1'). Sin
// interfaz (test/archivo_test.dart).

import 'dart:collection' show UnmodifiableListView;

enum TipoDeHecho {
  /// Una pelea tuya o de los tuyos: gana el primero (o empate, dato 'r': 'D').
  pelea,

  /// El primero gana el cinturón; el segundo, si lo hay, lo pierde con él.
  titulo,

  /// Se queda sin campeón: el primero lo deja.
  tituloVacante,
  defensa,
  retirada,

  /// Ficha por [Hecho.org].
  fichaje,

  /// Una promotora cierra, se vende o vuelve.
  organizacion,

  /// Empiezan y dejan de trabajar juntos (técnico, agente, pupilo).
  juntos,
  separados,

  /// Entrena en otro gimnasio.
  gimnasio,

  /// Lo personal: pareja, boda, hijos, rupturas.
  vida,

  /// El primero ayuda, falla, provoca o respeta al segundo.
  ayuda,
  desplante,
  provocacion,
  respeto,

  /// Se vuelven a cruzar después de mucho tiempo.
  reencuentro,

  /// Alguien cambia de meta en la vida.
  cambio,

  /// El primero acude al segundo por algo que no viene de ningún hecho anterior.
  contacto,

  /// Algo que le pasa a un gimnasio (dato 'gim'): abre, crece, cierra. Se cuenta
  /// en lib/gimnasios_de_la_partida.dart.
  institucion,

  /// Cambia lo que se espera de alguien (dato 'n'), y por qué.
  proyeccion,

  /// Un reconocimiento que queda: entrar en los Eternos (dato 'muro').
  honor,
}

/// Años que se recuerda un hecho según su importancia; los demás, siempre.
const Map<int, int> kAnosDeMemoria = {1: 5, 2: 10};

class Hecho {
  final int id;

  /// Meses desde el año 0 (año × 12 + mes − 1).
  final int cuando;
  final TipoDeHecho tipo;

  /// Los números de los que estaban, el protagonista primero.
  final List<int> quien;

  /// Siglas internas de la promotora ('' si no va con ninguna).
  final String org;
  final String peso;

  /// El hecho que lo provocó (0: ninguno conocido).
  final int causa;

  /// De 1 (se olvida) a 5 (historia del deporte).
  final int importancia;

  /// Lo que hace falta para contarlo: método ('m'), asalto ('a'), récord...
  final Map<String, Object> datos;

  const Hecho({
    required this.id,
    required this.cuando,
    required this.tipo,
    this.quien = const [],
    this.org = '',
    this.peso = '',
    this.causa = 0,
    this.importancia = 2,
    this.datos = const {},
  });

  int get ano => cuando ~/ 12;
  int get mes => cuando % 12 + 1;

  bool estaban(int a, int b) => quien.contains(a) && quien.contains(b);

  /// Lo que no puede pasar dos veces el mismo mes.
  String get huella => [tipo.name, cuando, org, peso, quien.join(','), datos['que'] ?? ''].join('|');

  List<Object> toRow() => [
        id, cuando, tipo.name, quien, org, peso, causa, importancia, //
        if (datos.isNotEmpty) datos,
      ];

  static Hecho? fromRow(Object? r) {
    if (r is! List || r.length < 8 || r[0] is! int || r[1] is! int || r[3] is! List) return null;
    final TipoDeHecho? t = TipoDeHecho.values.where((x) => x.name == r[2]).firstOrNull;
    if (t == null) return null;
    return Hecho(
      id: r[0] as int,
      cuando: r[1] as int,
      tipo: t,
      quien: [for (final x in r[3] as List) if (x is num) x.toInt()],
      org: '${r[4]}',
      peso: '${r[5]}',
      causa: (r[6] as num).toInt(),
      importancia: (r[7] as num).toInt(),
      datos: {
        if (r.length > 8 && r[8] is Map)
          for (final e in (r[8] as Map).entries)
            if (e.value != null) '${e.key}': e.value as Object,
      },
    );
  }
}

/// Lo justo para saber de quién se habla cuando ya no está.
class Ficha {
  String nombre;

  /// Su nombre en la base, si se ve con otro (editor o paquetes); vacío si no
  /// viene de la base y ningún paquete habla de él.
  String? base;
  String peso;
  String pais;

  /// Año en que lo dejó (0: sigue).
  int fin;

  /// Con cuánto se retiró.
  String record;

  Ficha(this.nombre, {this.base, this.peso = '', this.pais = '', this.fin = 0, this.record = ''});

  List<Object> toRow() => [nombre, base ?? 0, peso, pais, fin, record];

  static Ficha? fromRow(Object? r) => r is List && r.length >= 6 && r[0] is String
      ? Ficha(r[0] as String,
          base: r[1] is String ? r[1] as String : null,
          peso: '${r[2]}', pais: '${r[3]}', fin: (r[4] as num).toInt(), record: '${r[5]}')
      : null;
}

/// Cuánto se apunta (la configuración de realismo): solo lo tuyo, lo
/// importante o todo.
enum Detalle { soloLoTuyo, loImportante, todo }

class Archivo {
  int _siguiente = 1;
  final List<Hecho> _hechos = [];
  final Map<int, Ficha> fichas = {};

  final Map<int, List<Hecho>> _de = {};
  final Set<String> _huellas = {};

  /// Hay algo que no se ha guardado.
  bool sucio = false;

  /// Se mira, no se copia: con treinta años de mundo son miles, y cada mes se
  /// recorren varias veces.
  late final List<Hecho> hechos = UnmodifiableListView(_hechos);

  /// El número que llevará el próximo hecho. La partida lo guarda: si se vuelve
  /// atrás (la copia, la segunda oportunidad), lo de después no ha pasado.
  int get siguiente => _siguiente;

  void _meter(Hecho h) {
    _hechos.add(h);
    for (final q in h.quien.toSet()) {
      (_de[q] ??= []).add(h);
    }
    _huellas.add(h.huella);
  }

  /// Apunta un hecho y lo devuelve; null si ya estaba o si no toca apuntarlo.
  Hecho? apuntar(
    TipoDeHecho tipo, {
    required int ano,
    required int mes,
    List<int> quien = const [],
    String org = '',
    String peso = '',
    int causa = 0,
    int importancia = 2,
    Map<String, Object> datos = const {},
    int tu = 0,
    Detalle detalle = Detalle.todo,
  }) {
    final bool tuyo = tu > 0 && quien.contains(tu);
    if (!tuyo) {
      if (detalle == Detalle.soloLoTuyo) return null;
      if (detalle == Detalle.loImportante && importancia < 3) return null;
    }
    final Hecho h = Hecho(
      id: _siguiente,
      cuando: ano * 12 + mes - 1,
      tipo: tipo,
      quien: quien,
      org: org,
      peso: peso,
      causa: causa,
      importancia: importancia.clamp(1, 5),
      datos: datos,
    );
    if (_huellas.contains(h.huella)) return null;
    _siguiente++;
    _meter(h);
    sucio = true;
    return h;
  }

  Hecho? hecho(int id) {
    int a = 0, b = _hechos.length - 1;
    while (a <= b) {
      final int m = (a + b) ~/ 2;
      final int x = _hechos[m].id;
      if (x == id) return _hechos[m];
      x < id ? a = m + 1 : b = m - 1;
    }
    return null;
  }

  /// Lo de alguien, en orden.
  List<Hecho> de(int id) => List.unmodifiable(_de[id] ?? const <Hecho>[]);

  /// Lo que han vivido juntos, en orden: es lo que se recuerda al reencontrarse.
  List<Hecho> entre(int a, int b) {
    final List<Hecho> x = _de[a] ?? const [], y = _de[b] ?? const [];
    final corto = x.length <= y.length ? x : y;
    return [for (final h in corto) if (h.estaban(a, b)) h];
  }

  /// De un hecho hacia atrás, hasta lo que empezó todo.
  List<Hecho> porQue(Hecho h) {
    final List<Hecho> cadena = [];
    int c = h.causa;
    while (c > 0 && cadena.length < 20) {
      final Hecho? x = hecho(c);
      if (x == null) break;
      cadena.add(x);
      // Una causa es siempre anterior: así no hay círculos.
      c = x.causa < x.id ? x.causa : 0;
    }
    return cadena;
  }

  /// Olvida lo pequeño que ya queda lejos (los títulos de una liga pequeña
  /// también: el reinado queda en la historia de su cinturón). Nunca lo tuyo ni
  /// lo que explica algo que sí se recuerda.
  int olvidar({required int ano, required int tu}) {
    final Set<int> hacenFalta = {for (final h in _hechos) if (h.causa > 0) h.causa};
    bool fuera(Hecho h) {
      final int? anos = kAnosDeMemoria[h.importancia];
      if (anos == null || ano - h.ano <= anos) return false;
      return !h.quien.contains(tu) && !hacenFalta.contains(h.id);
    }

    final int antes = _hechos.length;
    final List<Hecho> quedan = [for (final h in _hechos) if (!fuera(h)) h];
    if (quedan.length == antes) return 0;
    _rehacer(quedan);
    _limpiarFichas();
    sucio = true;
    return antes - quedan.length;
  }

  void _rehacer(List<Hecho> con) {
    _hechos.clear();
    _de.clear();
    _huellas.clear();
    con.forEach(_meter);
  }

  void _limpiarFichas() => fichas.removeWhere((id, _) => !_de.containsKey(id));

  /// Vuelve a como estaba cuando el próximo hecho era [hasta].
  void volverA(int hasta) {
    if (hasta <= 0 || hasta == _siguiente) return;
    // Se cortó al guardar: los números que faltan no se reutilizan.
    if (hasta > _siguiente) {
      _siguiente = hasta;
      return;
    }
    _rehacer([for (final h in _hechos) if (h.id < hasta) h]);
    _siguiente = hasta;
    _limpiarFichas();
    sucio = true;
  }

  /// La comisión anula una pelea: pasa a "sin resultado" también en la memoria
  /// del mundo. Es la última de ese mes entre los dos.
  void anularPelea(int a, int b, {required int cuando}) {
    for (final h in de(a).reversed) {
      if (h.tipo != TipoDeHecho.pelea || h.cuando != cuando || !h.quien.contains(b)) continue;
      h.datos['r'] = 'NC';
      sucio = true;
      return;
    }
  }

  /// Los que se recuerdan cambian de nombre con los demás.
  void renombrar(Map<String, String> cambios) {
    for (final f in fichas.values) {
      final String? nuevo = cambios[f.nombre];
      if (nuevo == null) continue;
      f.base ??= f.nombre;
      f.nombre = nuevo;
      if (f.base == nuevo) f.base = null;
      sucio = true;
    }
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'sig': _siguiente,
        'hechos': [for (final h in _hechos) h.toRow()],
        'fichas': {for (final e in fichas.entries) '${e.key}': e.value.toRow()},
      };

  static Archivo fromJson(Object? raw) {
    final a = Archivo();
    if (raw is! Map) return a;
    final Object? hs = raw['hechos'], fs = raw['fichas'];
    if (hs is List) {
      for (final r in hs) {
        final Hecho? h = Hecho.fromRow(r);
        if (h != null && (a._hechos.isEmpty || h.id > a._hechos.last.id)) a._meter(h);
      }
    }
    if (fs is Map) {
      for (final e in fs.entries) {
        final int? id = int.tryParse('${e.key}');
        final Ficha? f = Ficha.fromRow(e.value);
        if (id != null && f != null) a.fichas[id] = f;
      }
    }
    final int ultimo = a._hechos.isEmpty ? 0 : a._hechos.last.id;
    final int sig = (raw['sig'] as num?)?.toInt() ?? 1;
    a._siguiente = sig > ultimo ? sig : ultimo + 1;
    return a;
  }
}
