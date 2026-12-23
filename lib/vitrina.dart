// La vitrina: lo que has ganado, pieza a pieza. No es una lista de medallas:
// cada cinturón tiene su ficha con la noche en que lo ganaste, a quién se lo
// defendiste, cuánto lo llevaste y cómo se fue.
//
//   · Un cinturón por título, no uno por noche: si lo pierdes y lo recuperas,
//     es el mismo, con dos reinados.
//   · Perderlo no lo quita de la pared. Haberlo ganado ya no lo borra nadie.
//   · Cada pieza lleva un número de serie que sale de lo que es. Mirarla dos
//     veces, cargar la partida o rehacer las cuentas no crea otra.
//   · Las piezas pueden no estar en casa: vendidas, prestadas, en tu gimnasio.
//     La ficha se queda contigo.
//
// Sin interfaz (test/vitrina_test.dart). Lo que pasa en la partida, en
// lib/historia_de_la_partida.dart.

import 'grand_prix.dart' show kGrandPrix;

enum TipoDePieza { cinturon, torneo, medalla, premio, placa, recuerdo }

/// Qué clase de título es. Se decide el día que se gana y no cambia, aunque la
/// promotora crezca o se hunda después.
enum Ambito { mundial, internacional, regional, nacional, interino, torneo, especial }

/// Dónde está la pieza hoy.
enum DondeEsta { enCasa, vendida, conLosTuyos, enElGimnasio, enElMuseo, regalada, perdida }

/// Cómo acabó un reinado.
enum FinDelReinado { sigue, perdido, vacante, alRetirarte }

/// Los años × 12 + mes − 1, como en el archivo.
int cuandoEs(int ano, int mes) => ano * 12 + mes.clamp(1, 12) - 1;

/// El ámbito de un cinturón, por lo que es la promotora el día que se gana.
Ambito ambitoDeLaLiga(int prestigio) => prestigio >= 80
    ? Ambito.mundial
    : prestigio >= 40
        ? Ambito.internacional
        : Ambito.regional;

/// Una noche con el cinturón en juego.
class Noche {
  final int cuando;
  final String rival;

  /// Su número (lib/persona.dart), 0 si no se sabe.
  final int id;
  final String metodo;
  final int asalto;

  /// El nombre de la velada y dónde fue, si se apuntaron.
  final String evento, lugar;

  const Noche({this.cuando = 0, this.rival = '', this.id = 0, this.metodo = '', this.asalto = 0, this.evento = '', this.lugar = ''});

  bool get hayDatos => rival.isNotEmpty;

  List<Object> toRow() => [cuando, rival, id, metodo, asalto, evento, lugar];

  static Noche? fromRow(Object? r) {
    if (r is! List || r.length < 7) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Noche(cuando: n(0), rival: '${r[1]}', id: n(2), metodo: '${r[3]}', asalto: n(4), evento: '${r[5]}', lugar: '${r[6]}');
  }
}

/// Una etapa con el cinturón puesto.
class ReinadoTuyo {
  final int desde;

  /// 0: lo llevas puesto.
  int hasta;

  /// La noche en que lo ganaste.
  Noche como;
  List<Noche> defensas;

  /// Las que dice el registro del cinturón: en una partida de antes puede haber
  /// más que noches apuntadas. Nunca se inventa la noche que falta.
  int cuantas;
  FinDelReinado fin;

  /// Quien te lo quitó.
  String aQuien;

  ReinadoTuyo({
    required this.desde,
    this.hasta = 0,
    this.como = const Noche(),
    List<Noche>? defensas,
    this.cuantas = 0,
    this.fin = FinDelReinado.sigue,
    this.aQuien = '',
  }) : defensas = defensas ?? [];

  bool get vigente => hasta == 0;
  int meses(int hoy) => ((vigente ? hoy : hasta) - desde).clamp(0, 1200);

  List<Object> toRow() => [desde, hasta, como.toRow(), [for (final d in defensas) d.toRow()], cuantas, fin.name, aQuien];

  static ReinadoTuyo? fromRow(Object? r) {
    if (r is! List || r.length < 7 || r[0] is! num) return null;
    return ReinadoTuyo(
      desde: (r[0] as num).toInt(),
      hasta: (r[1] as num?)?.toInt() ?? 0,
      como: Noche.fromRow(r[2]) ?? const Noche(),
      defensas: [for (final x in (r[3] as List? ?? const [])) ?Noche.fromRow(x)],
      cuantas: (r[4] as num?)?.toInt() ?? 0,
      fin: FinDelReinado.values.where((e) => e.name == r[5]).firstOrNull ?? FinDelReinado.sigue,
      aQuien: '${r[6]}',
    );
  }
}

class Pieza {
  /// Su número de serie: sale de lo que es, y no se repite.
  final String id;
  final TipoDePieza tipo;
  final Ambito ambito;

  /// 'mma', 'boxeo', 'kickboxing', 'grappling'...
  final String disciplina;

  /// Siglas internas de quien lo da ('' si no es de una promotora) y el peso.
  final String org, peso;

  /// Lo que pone en la placa.
  final String nombre;

  /// De quién es: tu número o el de alguien a quien entrenas.
  final int de;

  /// Cuándo entró en la vitrina.
  final int cuando;

  /// Una línea más, si la hay.
  String detalle;

  /// En los cinturones, sus reinados; en lo que se gana varias veces, cada vez.
  final List<ReinadoTuyo> reinados;
  final List<Noche> veces;

  DondeEsta donde;

  /// Hasta qué mes (un préstamo); 0 si no tiene fecha.
  int hasta;
  String conQuien;

  Pieza({
    required this.id,
    required this.tipo,
    required this.nombre,
    required this.de,
    required this.cuando,
    this.ambito = Ambito.especial,
    this.disciplina = 'mma',
    this.org = '',
    this.peso = '',
    this.detalle = '',
    List<ReinadoTuyo>? reinados,
    List<Noche>? veces,
    this.donde = DondeEsta.enCasa,
    this.hasta = 0,
    this.conQuien = '',
  })  : reinados = reinados ?? [],
        veces = veces ?? [];

  bool get puesto => reinados.isNotEmpty && reinados.last.vigente;
  bool get enCasa => donde == DondeEsta.enCasa;
  int get defensas => reinados.fold(0, (a, r) => a + r.cuantas);
  int mesesConEl(int hoy) => reinados.fold(0, (a, r) => a + r.meses(hoy));

  /// Lo que pesa en la pared, para ordenarla: de lo más grande a lo de andar por
  /// casa. No es una nota de tu carrera.
  int relevancia(int hoy) {
    final int base = switch ((tipo, ambito)) {
      (TipoDePieza.cinturon, Ambito.mundial) => 1000,
      (TipoDePieza.cinturon, Ambito.internacional) => 700,
      (TipoDePieza.torneo, _) => 620,
      (TipoDePieza.cinturon, _) => 500,
      (TipoDePieza.placa, _) => 420,
      (TipoDePieza.medalla, Ambito.mundial) => 400,
      (TipoDePieza.premio, _) => 300,
      (TipoDePieza.medalla, _) => 200,
      (TipoDePieza.recuerdo, _) => 100,
    };
    return base + (defensas * 20).clamp(0, 160) + (mesesConEl(hoy) ~/ 3).clamp(0, 60) + (veces.length * 3).clamp(0, 30);
  }

  List<Object> toRow() => [
        id, tipo.name, ambito.name, disciplina, org, peso, nombre, de, cuando, detalle, //
        [for (final r in reinados) r.toRow()], [for (final v in veces) v.toRow()], donde.name, hasta, conQuien,
      ];

  static Pieza? fromRow(Object? r) {
    if (r is! List || r.length < 15 || r[0] is! String) return null;
    T de<T extends Enum>(List<T> v, Object? x) => v.where((e) => e.name == x).firstOrNull ?? v.last;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Pieza(
      id: r[0] as String,
      tipo: de(TipoDePieza.values, r[1]),
      ambito: de(Ambito.values, r[2]),
      disciplina: '${r[3]}',
      org: '${r[4]}',
      peso: '${r[5]}',
      nombre: '${r[6]}',
      de: n(7),
      cuando: n(8),
      detalle: '${r[9]}',
      reinados: [for (final x in (r[10] as List? ?? const [])) ?ReinadoTuyo.fromRow(x)],
      veces: [for (final x in (r[11] as List? ?? const [])) ?Noche.fromRow(x)],
      donde: DondeEsta.values.where((e) => e.name == r[12]).firstOrNull ?? DondeEsta.enCasa,
      hasta: n(13),
      conQuien: '${r[14]}',
    );
  }
}

/// Lo que se quiere ver. Un campo vacío no filtra.
class FiltroDeVitrina {
  final String disciplina, org, peso;
  final TipoDePieza? tipo;
  final int ano;

  /// Solo lo grande: cinturones, torneos y placas.
  final bool soloLoGrande;
  const FiltroDeVitrina({this.disciplina = '', this.org = '', this.peso = '', this.tipo, this.ano = 0, this.soloLoGrande = false});

  bool pasa(Pieza p) {
    if (disciplina.isNotEmpty && p.disciplina != disciplina) return false;
    if (org.isNotEmpty && p.org != org) return false;
    if (peso.isNotEmpty && p.peso != peso) return false;
    if (tipo != null && p.tipo != tipo) return false;
    if (soloLoGrande && !const {TipoDePieza.cinturon, TipoDePieza.torneo, TipoDePieza.placa}.contains(p.tipo)) return false;
    if (ano == 0) return true;
    bool dentro(int desde, int hasta) => desde ~/ 12 <= ano && ano <= hasta ~/ 12;
    if (p.reinados.isNotEmpty) return p.reinados.any((r) => dentro(r.desde, r.vigente ? 1 << 20 : r.hasta));
    if (p.veces.isNotEmpty) return p.veces.any((v) => v.cuando ~/ 12 == ano);
    return p.cuando ~/ 12 == ano;
  }
}

class Vitrina {
  final Map<String, Pieza> _piezas;

  Vitrina({Map<String, Pieza>? piezas}) : _piezas = piezas ?? {};

  Iterable<Pieza> get todas => _piezas.values;
  bool get vacia => _piezas.isEmpty;
  Pieza? pieza(String id) => _piezas[id];

  /// La mete si no estaba. Devuelve la que hay: nunca habrá dos iguales.
  Pieza meter(Pieza p) => _piezas[p.id] ??= p;

  List<Pieza> de(int quien) => [for (final p in todas) if (p.de == quien) p];

  List<Pieza> enOrden(int hoy, {int? de, FiltroDeVitrina filtro = const FiltroDeVitrina()}) =>
      [for (final p in todas) if ((de == null || p.de == de) && filtro.pasa(p)) p]
        ..sort((a, b) => a.relevancia(hoy) != b.relevancia(hoy) ? b.relevancia(hoy).compareTo(a.relevancia(hoy)) : b.cuando.compareTo(a.cuando));

  /// Un cinturón ganado, defendido o perdido, tal como está en el registro. Se
  /// puede llamar mil veces con lo mismo.
  Pieza reinado({
    required int de,
    required String org,
    required String peso,
    required String nombre,
    required Ambito ambito,
    required int desde,
    required int hasta,
    required int defensas,
    String disciplina = 'mma',
    Noche? como,
    List<Noche> noches = const [],
    FinDelReinado fin = FinDelReinado.sigue,
    String aQuien = '',
  }) {
    final Pieza p = meter(Pieza(
        id: idDelCinturon(disciplina: disciplina, org: org, peso: peso, de: de),
        tipo: TipoDePieza.cinturon, ambito: ambito, disciplina: disciplina, org: org, peso: peso, nombre: nombre, de: de, cuando: desde));
    ReinadoTuyo? r = p.reinados.where((r) => r.desde == desde).firstOrNull;
    if (r == null) {
      p.reinados
        ..add(r = ReinadoTuyo(desde: desde))
        ..sort((a, b) => a.desde.compareTo(b.desde));
    }
    if (como != null && como.hayDatos && !r.como.hayDatos) r.como = como;
    for (final n in noches) {
      if (!r.defensas.any((d) => d.cuando == n.cuando && d.rival == n.rival)) r.defensas.add(n);
    }
    r.defensas.sort((a, b) => a.cuando.compareTo(b.cuando));
    if (defensas > r.cuantas) r.cuantas = defensas;
    if (hasta > 0 && r.vigente) {
      r
        ..hasta = hasta
        ..fin = fin == FinDelReinado.sigue ? FinDelReinado.vacante : fin
        ..aQuien = aQuien;
    }
    return p;
  }

  /// Los que se recuerdan cambian de nombre con los demás.
  void renombrar(Map<String, String> cambios) {
    String n(String s) => cambios[s] ?? s;
    Noche noche(Noche x) => cambios.containsKey(x.rival)
        ? Noche(cuando: x.cuando, rival: n(x.rival), id: x.id, metodo: x.metodo, asalto: x.asalto, evento: x.evento, lugar: x.lugar)
        : x;
    for (final p in todas) {
      p.conQuien = n(p.conQuien);
      for (final r in p.reinados) {
        r
          ..como = noche(r.como)
          ..aQuien = n(r.aQuien)
          ..defensas = [for (final d in r.defensas) noche(d)];
      }
      for (int i = 0; i < p.veces.length; i++) {
        p.veces[i] = noche(p.veces[i]);
      }
    }
  }

  Map<String, dynamic> toJson() => {'p': [for (final p in todas) p.toRow()]};

  static Vitrina fromJson(Object? raw) {
    final Vitrina v = Vitrina();
    if (raw is! Map || raw['p'] is! List) return v;
    for (final x in raw['p'] as List) {
      final Pieza? p = Pieza.fromRow(x);
      if (p != null) v.meter(p);
    }
    return v;
  }
}

String idDelCinturon({String disciplina = 'mma', required String org, required String peso, required int de}) => 'c|$disciplina|$org|$peso|$de';

/// Lo que es una pieza que venía en el palmarés con solo un título y un año.
(TipoDePieza, Ambito, String) queEsElPremio(String titulo) {
  if (titulo.contains('boxeo')) return (TipoDePieza.recuerdo, Ambito.especial, 'boxeo');
  if (titulo.contains('kickboxing')) return (TipoDePieza.recuerdo, Ambito.especial, 'kickboxing');
  if (titulo.startsWith('Ganador de ')) return (TipoDePieza.torneo, Ambito.torneo, 'mma');
  // Los torneos de las promotoras; lo demás es el campeonato de un país.
  if (titulo.startsWith('Campeón de ')) {
    return (TipoDePieza.torneo, kGrandPrix.values.any((g) => titulo.endsWith(g.nombre)) ? Ambito.torneo : Ambito.nacional, 'mma');
  }
  if (titulo.contains('libra por libra')) return (TipoDePieza.placa, Ambito.especial, 'mma');
  return (TipoDePieza.premio, Ambito.especial, 'mma');
}
