// El dinero de una persona, no de una cuenta: el tren de vida que se pega y
// cuesta soltar, lo que se debe y a quién, el coche, los negocios con otros y
// quién te lleva los papeles. Solo reglas: lo que ocurre en la partida está en
// lib/economia_de_la_partida.dart. (test/economia_personal_test.dart)
//
// Tres cosas que no cambian: nunca se pierde la partida por dinero, siempre hay
// una salida, y nada sale mal sin una causa que se podía ver venir.
import 'dart:math';

// ── EL TREN DE VIDA ─────────────────────────────────────────────────────────

class Tren {
  final String nombre, texto;
  final int coste;

  /// Con cuánto dinero empieza a parecer normal vivir así.
  final int desde;
  const Tren(this.nombre, this.texto, this.coste, this.desde);
}

/// Los cuatro primeros son los de siempre: suben y bajan solos con lo que
/// tienes. De ahí para arriba se sube solo y se baja a mano.
const List<Tren> kTrenes = [
  Tren('Lo justo', 'Cuentas los días hasta la próxima pelea.', 300, 0),
  Tren('Al día', 'Se paga todo, y a fin de mes no sobra.', 700, 10000),
  Tren('Tranquilo', 'Sales a cenar sin mirar la columna de la derecha.', 1500, 50000),
  Tren('Bien', 'Has dejado de saber lo que cuesta la leche.', 4000, 100000),
  Tren('De campeón', 'Alguien te lleva las maletas. Al principio te daba vergüenza.', 9000, 500000),
  Tren('De estrella', 'Doce personas cobran para que a ti no te falte de nada.', 22000, 2000000),
  Tren('Sin mirar', 'Ya no preguntas cuánto. Preguntas cuándo.', 55000, 8000000),
];

/// El último que baja solo.
const int kTrenQueNoSePega = 3;

int trenQuePega(int dinero) {
  int t = 0;
  for (int i = 0; i < kTrenes.length; i++) {
    if (dinero > kTrenes[i].desde || i == 0) t = i;
  }
  return t;
}

/// Meses que tarda en subir un escalón, de los que se pegan.
const int kMesesPorEscalon = 3;

/// Meses entre un recorte y otro: a los tuyos hay que darles tiempo.
const int kMesesEntreRecortes = 2;

/// Lo que da vivir mejor, mientras es nuevo. Al año, ya es lo normal.
int gustoDelTren(int tren, int meses) => tren <= kTrenQueNoSePega ? 0 : (meses < 12 ? 1 : 0);

// ── LO QUE SE DEBE ──────────────────────────────────────────────────────────

enum Acreedor {
  banco('El banco', 0.009), hacienda('Hacienda', 0.004), promotora('Tu promotora', 0), amigo('Un aval', 0.006),
  taller('El concesionario', 0.007);

  const Acreedor(this.nombre, this.interes);
  final String nombre;

  /// Al mes.
  final double interes;
}

class Deuda {
  final Acreedor con;
  int queda, cuota;

  /// Cuotas seguidas sin pagar.
  int impagos;
  final int desde;

  /// Ya se renegoció una vez.
  bool rebajada;
  Deuda(this.con, this.queda, this.cuota, {required this.desde, this.impagos = 0, this.rebajada = false});

  List<dynamic> toRow() => [con.name, queda, cuota, desde, impagos, rebajada ? 1 : 0];
  static Deuda? fromRow(Object? r) {
    if (r is! List || r.length < 6) return null;
    final Acreedor? c = Acreedor.values.where((x) => x.name == r[0]).firstOrNull;
    if (c == null) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Deuda(c, n(1), max(1, n(2)), desde: n(3), impagos: n(4), rebajada: n(5) == 1);
  }
}

/// La cuota para acabar en [meses], con lo que pide cada uno.
int cuotaPara(int deuda, Acreedor con, int meses) {
  if (con.interes == 0) return max(1, (deuda / meses).ceil());
  final double i = con.interes;
  return max(1, (deuda * i / (1 - pow(1 + i, -meses))).ceil());
}

/// Meses para devolver lo que quedó a deber: lo pequeño, en uno o dos años; lo
/// grande, en cinco.
int plazoPara(int deuda) => deuda <= 3000 ? 18 : deuda <= 20000 ? 30 : deuda <= 100000 ? 48 : 60;

/// Impagos seguidos que aguanta quien te prestó antes de ir a por lo tuyo.
const int kImpagosQueAguantan = 3;

/// Lo que se queda de cada bolsa quien tiene un embargo.
const double kParteEmbargada = 0.3;

/// Lo que saca el banco por tu casa: con prisa se vende mal.
const double kVentaForzada = 0.75;

// ── EN QUÉ TE MUEVES ────────────────────────────────────────────────────────

enum Vehiculo {
  segundaMano('Uno con años', 4500, 90, 0.012, 'Arranca a la segunda. Te ahorra una tarde de autobuses al mes.', tardes: 1),
  moto('Una moto', 7500, 70, 0.015, 'Llegas a todo. Tu entrenador no quiere ni verla.', tardes: 1, riesgo: 0.012),
  furgoneta('La furgoneta', 24000, 260, 0.012, 'Cabe la esquina entera, y vuelves tumbado.', tardes: 1, descanso: 0.15),
  berlina('Uno nuevo', 38000, 320, 0.016, 'No suena nada. Se conduce dormido.', tardes: 1, descanso: 0.1),
  deportivo('El de los carteles', 165000, 1300, 0.02, 'Se oye antes de verse. Le hacen más fotos que a ti.', tardes: 1, seguidores: 1200);

  const Vehiculo(this.nombre, this.precio, this.alMes, this.pierde, this.texto,
      {this.tardes = 0, this.descanso = 0, this.seguidores = 0, this.riesgo = 0});
  final String nombre, texto;
  final int precio, alMes, tardes, seguidores;

  /// Lo que pierde de valor cada mes, y las veces que acaba en el suelo.
  final double pierde, descanso, riesgo;
}

/// Lo que te dan por él: nada más salir ya vale menos.
int valorDelVehiculo(Vehiculo v, int meses) =>
    (v.precio * 0.88 * pow(1 - v.pierde, max(0, meses))).round();

// ── A MEDIAS CON OTRO ───────────────────────────────────────────────────────

/// En qué se pone el dinero. Cada uno va bien o mal por algo que se ve.
enum NegocioAMedias {
  gimnasio('Una parte de un gimnasio'), promotora('Una parte de una promotora'), bar('El bar de los tuyos'),
  piso('Un piso para alquilar'), marca('Guantes con tu nombre'), escuela('Una escuela para críos');

  const NegocioAMedias(this.titulo);
  final String titulo;
}

/// Lo que cuesta entrar, lo que da al mes si va bien (en tanto por uno de lo
/// puesto) y las tardes que pide.
({int entrada, double alMes, int tardes}) loQuePide(NegocioAMedias n) => switch (n) {
      NegocioAMedias.piso => (entrada: 60000, alMes: 0.0055, tardes: 0),
      NegocioAMedias.bar => (entrada: 30000, alMes: 0.013, tardes: 1),
      NegocioAMedias.escuela => (entrada: 40000, alMes: 0.006, tardes: 1),
      NegocioAMedias.marca => (entrada: 90000, alMes: 0.018, tardes: 0),
      NegocioAMedias.gimnasio => (entrada: 50000, alMes: 0.009, tardes: 0),
      NegocioAMedias.promotora => (entrada: 250000, alMes: 0.012, tardes: 0),
    };

/// Por qué va como va. Es lo que se lee en su ficha.
enum PorQueVa {
  nuevo('Acaba de abrir. Todavía huele a pintura.'),
  lleno('Está lleno casi todos los días.'),
  normal('Da para pagarse a sí mismo y un poco más.'),
  flojo('Hay más sillas que gente.'),
  tuNombre('Se vende porque es tu nombre, y hoy tu nombre vende.'),
  sinTi('Desde que no se habla de ti, las cajas no salen del almacén.'),
  ausente('Preguntan por ti. Hace meses que no apareces.'),
  buenSocio('Lo lleva alguien que abre antes de la hora.'),
  malSocio('Las cuentas llegan tarde y con tachones.'),
  casaSana('La casa va bien, y lo tuyo con ella.'),
  casaEnferma('La casa debe dinero a todo el mundo. A ti también.'),
  inquilino('Paga el día uno.'),
  sinPagar('Lleva dos meses sin pagar y sin coger el teléfono.'),
  vacio('Está vacío. Una gotera, y luego otra.');

  const PorQueVa(this.texto);
  final String texto;
}

class AMedias {
  final NegocioAMedias que;

  /// Quién o qué hay detrás: el gimnasio, la promotora o la clave de los tuyos.
  final String con;
  final int desde;
  int puesto;

  /// De 0 a 100. No se enseña: se lee en [porque].
  double salud;
  PorQueVa porque;
  int cobrado, malos;

  /// Lo que sabe hacer quien lo lleva (0-100), y si ya te pidió más dinero.
  final int mano;
  bool pidio;

  AMedias(this.que, this.con, this.puesto,
      {required this.desde, this.salud = 55, this.porque = PorQueVa.nuevo, this.cobrado = 0, this.malos = 0, this.mano = 50, this.pidio = false});

  /// Lo que te darían hoy.
  int get valor => (puesto * (0.25 + salud / 100 * 1.1)).round();

  /// Lo que da este mes: bien llevado, su parte; mal, pide.
  int get deEsteMes => (puesto * loQuePide(que).alMes * ((salud - 34) / 30).clamp(-0.9, 1.7)).round();

  List<dynamic> toRow() => [que.name, con, puesto, desde, (salud * 10).round(), porque.name, cobrado, malos, mano, pidio ? 1 : 0];
  static AMedias? fromRow(Object? r) {
    if (r is! List || r.length < 10) return null;
    final NegocioAMedias? q = NegocioAMedias.values.where((x) => x.name == r[0]).firstOrNull;
    if (q == null) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return AMedias(q, '${r[1]}', n(2),
        desde: n(3),
        salud: n(4) / 10,
        porque: PorQueVa.values.where((x) => x.name == r[5]).firstOrNull ?? PorQueVa.normal,
        cobrado: n(6),
        malos: n(7),
        mano: n(8),
        pidio: n(9) == 1);
  }
}

/// Cómo le va, en una palabra.
String comoLeVa(double salud) => salud >= 72
    ? 'Muy bien'
    : salud >= 48
        ? 'Va tirando'
        : salud >= 30
            ? 'Flojo'
            : 'Se hunde';

/// Más de tres cosas a medias no las lleva nadie.
const int kCosasAMedias = 3;

/// Lo hundido que tiene que estar, y cuántos meses, para cerrar.
const double kSeHunde = 14;
const int kMesesHundido = 4;

// ── QUIÉN LLEVA LOS PAPELES ─────────────────────────────────────────────────

enum LosPapeles {
  tu('Tú', 'Una caja de zapatos con recibos. Hacienda también tiene la suya.', 0),
  familiar('Alguien de casa', 'No cobra. Y no se le puede regañar.', 0),
  gestoria('Una gestoría', 'Te llaman dos veces al año. Las dos, a tiempo.', 220),
  despacho('Un despacho', 'Traje, café y una sala con tu nombre. Cada bolsa llega con menos mordisco.', 1800);

  const LosPapeles(this.nombre, this.texto, this.alMes);
  final String nombre, texto;
  final int alMes;
}

/// Lo que rebaja un despacho el impuesto de una noche grande.
const double kAhorroDelDespacho = 0.12;

/// Las veces que el año trae una carta: nadie revisa una caja de zapatos.
double probabilidadDeCarta(LosPapeles p, {required int mano, required bool muchoDinero}) =>
    (muchoDinero ? 1.0 : 0.5) *
    switch (p) {
      LosPapeles.tu => 0.42,
      LosPapeles.familiar => 0.55 - mano / 200,
      LosPapeles.gestoria => 0.08,
      LosPapeles.despacho => 0.03,
    };

// ── DE QUÉ VIVES ────────────────────────────────────────────────────────────

enum Fuente {
  peleas('Pelear'), marcas('Marcas'), negocios('Negocios'), oficio('Tu oficio'), otros('Lo demás');

  const Fuente(this.nombre);
  final String nombre;
}

Fuente? fuenteDe(String concepto) => switch (concepto) {
      'Bolsas' || 'Bonos' || 'Entradas' => Fuente.peleas,
      'Patrocinios' || 'Redes' || 'Marca' || 'Documental' => Fuente.marcas,
      'Academia' || 'Inversiones' || 'A medias' || 'Negocios' || 'Promotora' => Fuente.negocios,
      'Entrenador' || 'Bolsas del establo' || 'Agencia' || 'Comentarista' || 'Mesa' => Fuente.oficio,
      'Anuncios' || 'Préstamo' || 'Tienda' || 'Venta' => null,
      _ => Fuente.otros,
    };

/// Cuánto entra de cada sitio, de lo que entró.
Map<Fuente, double> deQueVives(Map<String, int> cuentas) {
  final Map<Fuente, double> r = {};
  for (final e in cuentas.entries) {
    final Fuente? f = e.value > 0 ? fuenteDe(e.key) : null;
    if (f != null) r[f] = (r[f] ?? 0) + e.value;
  }
  final double total = r.values.fold(0, (a, b) => a + b);
  return total <= 0 ? {} : {for (final f in Fuente.values) if ((r[f] ?? 0) > 0) f: r[f]! / total};
}

/// Cuánto aguantas sin cobrar nada, dicho como se dice.
String loQueAguantas(int? meses) => meses == null
    ? 'Entra más de lo que sale'
    : meses <= 0
        ? 'Nada: ya vives de prestado'
        : meses < 4
            ? 'Hasta la próxima pelea, y justo'
            : meses < 12
                ? 'Medio año, si no se rompe nada'
                : meses < 36
                    ? 'Un par de años'
                    : 'Más de lo que durará tu carrera';

// ── EL ESTADO ───────────────────────────────────────────────────────────────

class Bolsillo {
  /// El tren al que se han hecho los tuyos, desde qué mes, y hasta dónde dejas
  /// que suba (6: lo que venga).
  int tren, trenDesde, tope, ultimoRecorte;

  /// Su suerte, para que dos partidas no tengan el mismo inquilino.
  int semilla, ultimaCarta;
  final List<Deuda> deudas;
  bool embargo;
  Vehiculo? coche;
  int cocheDesde;
  final List<AMedias> aMedias;
  LosPapeles papeles;

  /// Las cartas de Hacienda que esperan, y lo que solo pasa una vez.
  int carta;
  final Set<String> hechas;
  int ultimaDecision;

  /// El aval que firmaste: por quién, cuánto y cuándo se sabrá.
  String avalDe;
  int aval, avalHasta;

  /// El cinturón que vendiste: de qué liga y a cuánto (0: ninguno).
  String vendido;
  int vendidoPor;

  /// Lo más que has tenido.
  int techo;

  Bolsillo({
    this.tren = 0,
    this.trenDesde = 0,
    this.tope = 6,
    this.ultimoRecorte = -99,
    this.semilla = 0,
    this.ultimaCarta = -99,
    List<Deuda>? deudas,
    this.embargo = false,
    this.coche,
    this.cocheDesde = 0,
    List<AMedias>? aMedias,
    this.papeles = LosPapeles.tu,
    this.carta = 0,
    Set<String>? hechas,
    this.ultimaDecision = 0,
    this.avalDe = '',
    this.aval = 0,
    this.avalHasta = 0,
    this.vendido = '',
    this.vendidoPor = 0,
    this.techo = 0,
  })  : deudas = deudas ?? [],
        aMedias = aMedias ?? [],
        hechas = hechas ?? {};

  int get loQueDebes => deudas.fold(0, (a, d) => a + d.queda);
  int get cuotas => deudas.fold(0, (a, d) => a + d.cuota);

  Map<String, dynamic> toJson() => {
        't': [tren, trenDesde, tope, ultimoRecorte, techo, ultimaDecision, semilla, ultimaCarta],
        if (deudas.isNotEmpty) 'd': [for (final d in deudas) d.toRow()],
        if (embargo) 'e': 1,
        if (coche != null) 'v': [coche!.name, cocheDesde],
        if (aMedias.isNotEmpty) 'm': [for (final a in aMedias) a.toRow()],
        'p': papeles.name,
        if (carta > 0) 'c': carta,
        if (hechas.isNotEmpty) 'h': hechas.toList(),
        if (aval > 0) 'a': [avalDe, aval, avalHasta],
        if (vendido.isNotEmpty) 'x': [vendido, vendidoPor],
      };

  static Bolsillo fromJson(Object? raw) {
    if (raw is! Map) return Bolsillo();
    List<dynamic> l(String k) => raw[k] is List ? raw[k] as List : const [];
    int n(List<dynamic> x, int i, [int d = 0]) => i < x.length && x[i] is num ? (x[i] as num).toInt() : d;
    final t = l('t'), v = l('v'), a = l('a'), x = l('x');
    return Bolsillo(
      tren: n(t, 0).clamp(0, kTrenes.length - 1),
      trenDesde: n(t, 1),
      tope: n(t, 2, 6).clamp(0, kTrenes.length - 1),
      ultimoRecorte: n(t, 3, -99),
      techo: n(t, 4),
      ultimaDecision: n(t, 5),
      semilla: n(t, 6),
      ultimaCarta: n(t, 7, -99),
      deudas: [for (final d in l('d')) ?Deuda.fromRow(d)],
      embargo: raw['e'] == 1,
      coche: v.isEmpty ? null : Vehiculo.values.where((c) => c.name == v[0]).firstOrNull,
      cocheDesde: n(v, 1),
      aMedias: [for (final m in l('m')) ?AMedias.fromRow(m)],
      papeles: LosPapeles.values.where((p) => p.name == raw['p']).firstOrNull ?? LosPapeles.tu,
      carta: (raw['c'] as num?)?.toInt() ?? 0,
      hechas: {for (final h in l('h')) '$h'},
      avalDe: a.isEmpty ? '' : '${a[0]}',
      aval: n(a, 1),
      avalHasta: n(a, 2),
      vendido: x.isEmpty ? '' : '${x[0]}',
      vendidoPor: n(x, 1),
    );
  }
}
