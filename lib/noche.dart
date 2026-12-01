// La noche de un evento de tu promotora: la fecha que eliges, el cartel que
// se pelea esa noche pelea a pelea, y lo que quedó. Aviso del jugador: "que
// hacer los eventos y carteles sea más fácil: que puedas poner una fecha y
// vayas avanzando días; una pantalla de simulación de tus eventos más
// elaborada, que se vea bien el evento; si pelean los tuyos, puedes ir a la
// esquina o mandar a tu ayudante".
//
// Sin interfaz: `Manager` programa, prepara la noche, resuelve cada pelea y
// cierra las cuentas (sección "LA NOCHE DEL EVENTO"); la pantalla es
// lib/noche_screen.dart.
import 'despues.dart' show CuentasDelEvento;

/// Un evento con fecha, aún por celebrar.
class EventoProgramado {
  final int ano, mes, dia;

  /// Índice en `kTiposDeRecinto`.
  final int recinto;
  final String ciudad;

  /// Lo que se gasta en promoción.
  final int promocion;
  final bool ppv;
  final String nombre;

  /// Los tuyos (establo) a cuya esquina vas tú; al resto va tu ayudante.
  final Set<String> esquinaPropia;

  /// Con campaña en redes: algo más de público.
  bool campana;

  EventoProgramado({
    required this.ano,
    required this.mes,
    required this.dia,
    required this.recinto,
    required this.ciudad,
    required this.promocion,
    required this.ppv,
    required this.nombre,
    this.campana = false,
    Set<String>? esquinaPropia,
  }) : esquinaPropia = esquinaPropia ?? {};

  /// Día de la carrera (meses de 30 días).
  int get momento => (ano * 12 + mes) * 30 + dia;

  Map<String, dynamic> toJson() => {
        'f': [ano, mes, dia],
        'r': recinto,
        'c': ciudad,
        'p': promocion,
        if (ppv) 'v': 1,
        if (campana) 'a': 1,
        'n': nombre,
        if (esquinaPropia.isNotEmpty) 'e': [...esquinaPropia],
      };

  static EventoProgramado? fromJson(Object? raw) {
    if (raw is! Map || raw['f'] is! List) return null;
    final List f = raw['f'] as List;
    return EventoProgramado(
      ano: (f[0] as num).toInt(),
      mes: (f[1] as num).toInt(),
      dia: (f[2] as num).toInt(),
      recinto: (raw['r'] as num?)?.toInt() ?? 0,
      ciudad: '${raw['c']}',
      promocion: (raw['p'] as num?)?.toInt() ?? 0,
      ppv: raw['v'] == 1,
      campana: raw['a'] == 1,
      nombre: '${raw['n']}',
      esquinaPropia: {for (final x in (raw['e'] as List? ?? const [])) '$x'},
    );
  }
}

/// Una pelea de la noche y cómo acabó.
class PeleaDeLaNoche {
  final String a, b;
  final bool titulo;

  /// Vas tú a la esquina (de uno de los tuyos).
  bool esquina;

  /// Se cayó (peso o baja): no se pelea.
  bool cancelada;

  /// Lo que pasó antes (el pesaje).
  String aviso;

  String? ganador;

  /// 'KO', 'SUB' o 'DEC'.
  String metodo;
  int asalto;

  /// La última frase de la pelea, si acabó antes del límite.
  String? momento;

  /// Lo que quedó apuntado de esa pelea (cinturón, polémica...).
  List<String> notas;

  /// Los récords antes de pelear, para el cartel.
  final String recordA, recordB;

  PeleaDeLaNoche({
    required this.a,
    required this.b,
    required this.titulo,
    required this.recordA,
    required this.recordB,
    this.esquina = false,
    this.cancelada = false,
    this.aviso = '',
    this.ganador,
    this.metodo = '',
    this.asalto = 0,
    this.momento,
    List<String>? notas,
  }) : notas = notas ?? [];

  bool get resuelta => ganador != null || cancelada;

  Map<String, dynamic> toJson() => {
        'a': a,
        'b': b,
        if (titulo) 't': 1,
        if (esquina) 'e': 1,
        if (cancelada) 'x': 1,
        if (aviso.isNotEmpty) 'v': aviso,
        if (ganador != null) 'g': ganador,
        if (metodo.isNotEmpty) 'm': metodo,
        if (asalto > 0) 's': asalto,
        if (momento != null) 'o': momento,
        if (notas.isNotEmpty) 'n': notas,
        'ra': recordA,
        'rb': recordB,
      };

  static PeleaDeLaNoche? fromJson(Object? raw) {
    if (raw is! Map || raw['a'] is! String) return null;
    return PeleaDeLaNoche(
      a: raw['a'] as String,
      b: '${raw['b']}',
      titulo: raw['t'] == 1,
      esquina: raw['e'] == 1,
      cancelada: raw['x'] == 1,
      aviso: raw['v'] as String? ?? '',
      ganador: raw['g'] as String?,
      metodo: raw['m'] as String? ?? '',
      asalto: (raw['s'] as num?)?.toInt() ?? 0,
      momento: raw['o'] as String?,
      notas: [for (final x in (raw['n'] as List? ?? const [])) '$x'],
      recordA: raw['ra'] as String? ?? '',
      recordB: raw['rb'] as String? ?? '',
    );
  }
}

/// La noche en marcha: el cartel, el público y lo que se va sumando.
class NocheEnCurso {
  final EventoProgramado evento;
  final List<PeleaDeLaNoche> peleas;
  final int publico, aforo, entradas, comision, bar, tiron;
  final bool hayTitulo;
  final List<String> avisos;
  int bolsas, finales;

  NocheEnCurso({
    required this.evento,
    required this.peleas,
    required this.publico,
    required this.aforo,
    required this.entradas,
    required this.comision,
    required this.bar,
    required this.tiron,
    required this.hayTitulo,
    List<String>? avisos,
    this.bolsas = 0,
    this.finales = 0,
  }) : avisos = avisos ?? [];

  /// La siguiente por pelear (de la primera del cartel, la que abre, a la
  /// estelar, que es la primera de la lista y se pelea la última).
  int? get siguiente {
    for (int i = peleas.length - 1; i >= 0; i--) {
      if (!peleas[i].resuelta) return i;
    }
    return null;
  }

  bool get terminada => peleas.every((p) => p.resuelta);

  Map<String, dynamic> toJson() => {
        'e': evento.toJson(),
        'p': [for (final x in peleas) x.toJson()],
        'pu': publico,
        'af': aforo,
        'en': entradas,
        'co': comision,
        'ba': bar,
        'ti': tiron,
        if (hayTitulo) 'ht': 1,
        'av': avisos,
        'bo': bolsas,
        'fi': finales,
      };

  static NocheEnCurso? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final EventoProgramado? e = EventoProgramado.fromJson(raw['e']);
    if (e == null) return null;
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return NocheEnCurso(
      evento: e,
      peleas: [for (final x in (raw['p'] as List? ?? const [])) ?PeleaDeLaNoche.fromJson(x)],
      publico: i('pu'),
      aforo: i('af'),
      entradas: i('en'),
      comision: i('co'),
      bar: i('ba'),
      tiron: i('ti'),
      hayTitulo: raw['ht'] == 1,
      avisos: [for (final x in (raw['av'] as List? ?? const [])) '$x'],
      bolsas: i('bo'),
      finales: i('fi'),
    );
  }
}

/// Lo que quedó de la última noche: para verla otra vez.
class NocheDelEvento {
  final String nombre;
  final String ciudad;
  final String recinto;
  final int ano, mes, dia;
  final int publico, aforo;
  final int prestigioAntes, prestigioDespues;
  final int fansNuevos;
  final List<PeleaDeLaNoche> peleas;
  final CuentasDelEvento cuentas;

  const NocheDelEvento({
    required this.nombre,
    required this.ciudad,
    required this.recinto,
    required this.ano,
    required this.mes,
    required this.dia,
    required this.publico,
    required this.aforo,
    required this.prestigioAntes,
    required this.prestigioDespues,
    required this.fansNuevos,
    required this.peleas,
    required this.cuentas,
  });

  Map<String, dynamic> toJson() => {
        'n': nombre,
        'c': ciudad,
        'r': recinto,
        'f': [ano, mes, dia],
        'pu': publico,
        'af': aforo,
        'pa': prestigioAntes,
        'pd': prestigioDespues,
        'fn': fansNuevos,
        'p': [for (final x in peleas) x.toJson()],
        'cu': cuentas.toJson(),
      };

  static NocheDelEvento? fromJson(Object? raw) {
    if (raw is! Map || raw['f'] is! List) return null;
    final CuentasDelEvento? c = CuentasDelEvento.fromJson(raw['cu']);
    if (c == null) return null;
    final List f = raw['f'] as List;
    int i(String k) => (raw[k] as num?)?.toInt() ?? 0;
    return NocheDelEvento(
      nombre: '${raw['n']}',
      ciudad: '${raw['c']}',
      recinto: '${raw['r']}',
      ano: (f[0] as num).toInt(),
      mes: (f[1] as num).toInt(),
      dia: (f[2] as num).toInt(),
      publico: i('pu'),
      aforo: i('af'),
      prestigioAntes: i('pa'),
      prestigioDespues: i('pd'),
      fansNuevos: i('fn'),
      peleas: [for (final x in (raw['p'] as List? ?? const [])) ?PeleaDeLaNoche.fromJson(x)],
      cuentas: c,
    );
  }
}

/// Lo que pasa hoy y no se puede saltar avanzando el tiempo.
enum AlgoDeHoy {
  /// La noche de tu evento: se vive pelea a pelea.
  nocheDelEvento,

  /// Pelea alguien de tu establo: decides quién va a su esquina.
  peleaDelEstablo,

  /// Peleas tú (o tu pupilo principal): pesaje y jaula.
  peleaPropia,
}
