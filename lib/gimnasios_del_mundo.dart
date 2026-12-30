// Los gimnasios del mundo como lo que son: sitios con dueño, cuentas, gente,
// una manera de entrenar y un pasado. No es una lista de bonificaciones: van
// bien o mal por algo que se puede contar, y lo que les pasa queda escrito.
//
//   · Prestigio de hoy y de siempre son cosas distintas: uno legendario puede
//     estar en las últimas, y uno abierto hace tres años, en su mejor momento.
//   · Cada mes, sus cuentas. Una vez al año, sus decisiones: crecer, contratar,
//     recortar, venderse, unirse a otro o cerrar. Ninguna sin motivo.
//   · Un gimnasio que cierra no se borra: siguen ahí sus campeones, quién lo
//     abrió y por qué cayó.
//
// Aquí, qué es cada uno y las reglas. Lo que pasa en la partida, en
// lib/gimnasios_de_la_partida.dart. Sin interfaz (test/gimnasios_mundo_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'gym.dart';

/// La manera de llevarlo.
enum Filosofia { cantera, disciplina, estrellas, familia, laboratorio, combate }

enum Dueno { fundador, familia, entrenador, inversores }

/// Por qué las cuentas no salen, o por qué cambia algo.
enum Apuro { seFueLaFigura, alquiler, crecioDeMas, malLlevado, sinEntrenador, pocaGente }

/// Lo que se quiso y no cupo: dos del mismo gimnasio a por lo mismo.
enum EstadoDelConflicto { abierto, enPaz, seFueUno, sinArreglo }

/// Meses de gastos que tiene que haber en la caja para cada paso.
const int kCajaParaAmpliar = 14, kCajaParaContratar = 7, kCajaParaOtraSede = 26;

/// Meses de gastos que un banco presta antes de decir que no.
const int kDeudaMaxima = 14;

/// Meses seguidos en rojo para que haya que decidir algo serio.
const int kMesesEnRojo = 10;

/// Los que caben, por tamaño (1-5).
int plazasDelNivel(int nivel) => const [8, 12, 16, 22, 28][nivel.clamp(1, 5) - 1];

/// Los que caben en lo más alto: figuras no hay para todos.
const int kGimnasiosDePrimera = 7;

/// Gimnasios abiertos a la vez, como mucho.
const int kGimnasiosAbiertos = 30;

/// Cuánto se mueve el techo de alguien por dónde y cómo entrena: al año y en
/// toda su carrera.
const int kTechoNpcAlAno = 2, kTechoNpcEnTotal = 6;

/// Hasta qué edad puede crecer lo que se espera de alguien.
const int kEdadQueSubeElTecho = 29;

int redondeaCien(num x) => (x / 100).round() * 100;

class GimnasioVivo {
  /// La de `Gym.clave`, o 'casa.x' en los que no estaban en esa lista.
  final String clave;
  final String _nombre;
  String get nombre => nombresCambiados[clave] ?? _nombre;
  final String region;
  final String ciudad;
  final int fundado;
  final String fundador;

  GymSpecialty especialidad;
  Filosofia filosofia;
  Dueno dueno;
  String nombreDelDueno;

  /// De 0 a 100.
  double hoy, siempre;

  int caja, deuda;

  /// Del local del barrio (1) a los mejores del mundo (5).
  int nivel;

  /// Especialistas además del entrenador: físico, lucha, suelo...
  int tecnicos;
  int sedes;

  /// Lo bien que se lleva, en tanto por ciento sobre lo normal.
  int gestion;

  /// Lo que ha subido el alquiler, en tanto por ciento.
  int alquiler;

  /// Los números de los que entrenan allí, y desde qué mes.
  final Map<int, int> gente;

  /// Los que ganaron un cinturón entrenando allí: quién, cuándo y de qué liga.
  final List<(int, int, String)> campeones;

  /// Meses seguidos en rojo, el mes de la última ampliación, el del último
  /// cambio de dueño, el de la última figura que se fue y el del último trimestre
  /// sin entrenador.
  int enRojo, amplio, vendido, sinFigura, sinEntrenador;

  /// El mes en que cerró (0: abierto).
  int cerrado;

  GimnasioVivo({
    required this.clave,
    required String nombre,
    required this.region,
    required this.ciudad,
    required this.fundado,
    required this.fundador,
    required this.especialidad,
    required this.filosofia,
    this.dueno = Dueno.fundador,
    String? nombreDelDueno,
    required this.hoy,
    required this.siempre,
    this.caja = 0,
    this.deuda = 0,
    required this.nivel,
    this.tecnicos = 1,
    this.sedes = 0,
    this.gestion = 100,
    this.alquiler = 0,
    Map<int, int>? gente,
    List<(int, int, String)>? campeones,
    this.enRojo = 0,
    this.amplio = 0,
    this.vendido = 0,
    this.sinFigura = 0,
    this.sinEntrenador = 0,
    this.cerrado = 0,
  })  : _nombre = nombre,
        nombreDelDueno = nombreDelDueno ?? fundador,
        gente = gente ?? {},
        campeones = campeones ?? [];

  bool get abierto => cerrado == 0;
  int get plazas => plazasDelNivel(nivel);

  /// Va cuesta abajo quien fue grande; va hacia arriba quien no lo era.
  bool get enDecadencia => abierto && siempre >= 55 && hoy < siempre - 18;
  bool get enAuge => abierto && hoy > siempre + 2 && hoy >= 24;
  bool get enApuros => abierto && (enRojo >= 4 || deuda > gastoDe(this) * 5);

  GymTier get tier => nivel >= 5
      ? GymTier.legendary
      : nivel >= 4
          ? GymTier.elite
          : nivel >= 2
              ? GymTier.medio
              : GymTier.basico;

  List<Object> toRow() => [
        clave, _nombre, region, ciudad, fundado, fundador, especialidad.name, filosofia.name, dueno.name, nombreDelDueno,
        (hoy * 10).round(), (siempre * 10).round(), caja, deuda, nivel, tecnicos, sedes, gestion, alquiler,
        [for (final e in gente.entries) ...[e.key, e.value]],
        [for (final c in campeones) [c.$1, c.$2, c.$3]],
        [enRojo, amplio, vendido, sinFigura, sinEntrenador, cerrado], //
      ];

  static GimnasioVivo? fromRow(Object? r) {
    if (r is! List || r.length < 22 || r[0] is! String || r[1] is! String) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    T de<T extends Enum>(List<T> v, Object? x) => v.where((e) => e.name == x).firstOrNull ?? v.first;
    final List g = r[19] is List ? r[19] as List : const [];
    final List c = r[20] is List ? r[20] as List : const [];
    final List m = r[21] is List ? r[21] as List : const [];
    int k(int i) => i < m.length && m[i] is num ? (m[i] as num).toInt() : 0;
    return GimnasioVivo(
      clave: r[0] as String,
      nombre: r[1] as String,
      region: '${r[2]}',
      ciudad: '${r[3]}',
      fundado: n(4),
      fundador: '${r[5]}',
      especialidad: de(GymSpecialty.values, r[6]),
      filosofia: de(Filosofia.values, r[7]),
      dueno: de(Dueno.values, r[8]),
      nombreDelDueno: '${r[9]}',
      hoy: n(10) / 10,
      siempre: n(11) / 10,
      caja: n(12),
      deuda: n(13),
      nivel: n(14).clamp(1, 5),
      tecnicos: n(15),
      sedes: n(16),
      gestion: n(17),
      alquiler: n(18),
      gente: {
        for (int i = 0; i + 1 < g.length; i += 2)
          if (g[i] is num && g[i + 1] is num) (g[i] as num).toInt(): (g[i + 1] as num).toInt(),
      },
      campeones: [
        for (final x in c)
          if (x case [final num q, final num cu, final String o]) (q.toInt(), cu.toInt(), o),
      ],
      enRojo: k(0),
      amplio: k(1),
      vendido: k(2),
      sinFigura: k(3),
      sinEntrenador: k(4),
      cerrado: k(5),
    );
  }
}

/// Dos compañeros a por el mismo cinturón.
class ConflictoDeGimnasio {
  final String donde;
  final int a, b;

  /// El mes en que empezó y el hecho que lo cuenta.
  final int desde, origen;

  /// Por quién tira el entrenador (0: por ninguno).
  final int prefiere;
  EstadoDelConflicto estado;

  /// El mes de lo último que pasó.
  int ultimo;

  /// Ya te han preguntado a ti.
  bool preguntado;

  ConflictoDeGimnasio(this.donde, this.a, this.b,
      {required this.desde, required this.origen, this.prefiere = 0, this.estado = EstadoDelConflicto.abierto, int? ultimo, this.preguntado = false})
      : ultimo = ultimo ?? desde;

  bool entre(int x, int y) => (a == x && b == y) || (a == y && b == x);

  List<Object> toRow() => [donde, a, b, desde, origen, prefiere, estado.name, ultimo, preguntado ? 1 : 0];

  static ConflictoDeGimnasio? fromRow(Object? r) {
    if (r is! List || r.length < 9 || r[0] is! String || r.sublist(1, 6).any((x) => x is! num)) return null;
    int n(int i) => (r[i] as num).toInt();
    return ConflictoDeGimnasio(r[0] as String, n(1), n(2),
        desde: n(3),
        origen: n(4),
        prefiere: n(5),
        estado: EstadoDelConflicto.values.where((e) => e.name == r[6]).firstOrNull ?? EstadoDelConflicto.abierto,
        ultimo: n(7),
        preguntado: r[8] == 1);
  }
}

/// Lo que se guarda de todo esto.
class GimnasiosDelMundo {
  int semilla;
  int creados;
  final Map<String, GimnasioVivo> casas;
  final List<ConflictoDeGimnasio> conflictos;

  /// Lo que se ha movido el techo de cada uno: en total, y en qué año y cuánto
  /// la última vez.
  final Map<int, (int, int, int)> techos;

  /// Los que han cambiado de gimnasio: cuántas veces y el mes de la última.
  final Map<int, (int, int)> mudanzas;

  GimnasiosDelMundo({
    this.semilla = 0,
    this.creados = 0,
    Map<String, GimnasioVivo>? casas,
    List<ConflictoDeGimnasio>? conflictos,
    Map<int, (int, int, int)>? techos,
    Map<int, (int, int)>? mudanzas,
  })  : casas = casas ?? {},
        conflictos = conflictos ?? [],
        techos = techos ?? {},
        mudanzas = mudanzas ?? {} {
    rehacerElIndice();
  }

  final Map<int, String> _donde = {};

  void rehacerElIndice() {
    _donde.clear();
    for (final g in casas.values) {
      for (final id in g.gente.keys) {
        _donde[id] = g.clave;
      }
    }
  }

  bool get vacio => casas.isEmpty;
  Iterable<GimnasioVivo> get abiertos => casas.values.where((g) => g.abierto);

  GimnasioVivo? donde(int id) => casas[_donde[id]];

  /// [id] entrena desde hoy en [g] (null: en ninguno de estos).
  void llevar(int id, GimnasioVivo? g, int mes) {
    final String? antes = _donde[id];
    if (antes == g?.clave) return;
    casas[antes]?.gente.remove(id);
    if (g == null) {
      _donde.remove(id);
    } else {
      g.gente[id] = mes;
      _donde[id] = g.clave;
    }
  }

  Map<String, dynamic> toJson() => {
        'semilla': semilla,
        'creados': creados,
        'casas': [for (final g in casas.values) g.toRow()],
        if (conflictos.isNotEmpty) 'conflictos': [for (final c in conflictos) c.toRow()],
        if (techos.isNotEmpty) 'techos': [for (final e in techos.entries) ...[e.key, e.value.$1, e.value.$2, e.value.$3]],
        if (mudanzas.isNotEmpty) 'mudanzas': [for (final e in mudanzas.entries) ...[e.key, e.value.$1, e.value.$2]],
      };

  static GimnasiosDelMundo fromJson(Object? d) {
    if (d is! Map) return GimnasiosDelMundo();
    List l(String k) => d[k] is List ? d[k] as List : const [];
    List<int> cifras(String k) => [for (final x in l(k)) if (x is num) x.toInt()];
    final List<int> t = cifras('techos'), m = cifras('mudanzas');
    return GimnasiosDelMundo(
      semilla: (d['semilla'] as num?)?.toInt() ?? 0,
      creados: (d['creados'] as num?)?.toInt() ?? 0,
      casas: {
        for (final x in l('casas'))
          if (GimnasioVivo.fromRow(x) case final GimnasioVivo g) g.clave: g,
      },
      conflictos: [for (final x in l('conflictos')) ?ConflictoDeGimnasio.fromRow(x)],
      techos: {for (int i = 0; i + 3 < t.length; i += 4) t[i]: (t[i + 1], t[i + 2], t[i + 3])},
      mudanzas: {for (int i = 0; i + 2 < m.length; i += 3) m[i]: (m[i + 1], m[i + 2])},
    );
  }
}

// ── LOS DE SIEMPRE ──────────────────────────────────────────────────────────

/// Lo que había antes de empezar la partida: el gimnasio, su ciudad, cuándo y
/// quién lo abrió, cómo se lleva, lo que ha sido y lo que es. [entrenador]: el
/// que lleva su nombre desde siempre (lib/entrenadores_rivales.dart).
class CasaDeSiempre {
  final String clave, nombre, region, ciudad, fundador;
  final int fundado, siempre, hoy, nivel, tecnicos;
  final Filosofia filosofia;
  final GymSpecialty especialidad;
  final Dueno dueno;
  final String? entrenador;
  const CasaDeSiempre(this.clave, this.nombre, this.region, this.ciudad, this.fundado, this.fundador, this.filosofia,
      this.especialidad, this.siempre, this.hoy, this.nivel, this.tecnicos,
      {this.dueno = Dueno.fundador, this.entrenador});
}

const List<CasaDeSiempre> kCasasDeSiempre = [
  CasaDeSiempre('gimnasio.barrio', 'Gimnasio Local (Tu Barrio)', 'España', 'Tu barrio', 1998, 'Marcelino Ruiz', Filosofia.familia, GymSpecialty.balanced, 12, 12, 1, 0, dueno: Dueno.familia),
  CasaDeSiempre('gimnasio.rincon', 'Club de Boxeo Rincón', 'España', 'Bilbao', 1961, 'Ignacio Rincón', Filosofia.combate, GymSpecialty.striking, 30, 14, 1, 1, dueno: Dueno.familia),
  CasaDeSiempre('gimnasio.zen', 'Dojo Zen (Madrid)', 'España', 'Madrid', 1984, 'Tadeo Olivares', Filosofia.disciplina, GymSpecialty.bjj, 22, 17, 1, 1),
  CasaDeSiempre('gimnasio.iberia', 'Centro MMA Iberia', 'España', 'Madrid', 2009, 'Rafael Montalbán', Filosofia.cantera, GymSpecialty.mma, 38, 38, 3, 3),
  CasaDeSiempre('gimnasio.tiger', 'Tiger Camp Phuket (Tailandia)', 'Asia', 'Phuket', 2003, 'Somkiat Wongrat', Filosofia.combate, GymSpecialty.striking, 52, 46, 3, 3),
  CasaDeSiempre('gimnasio.guardia', 'Nova Guardia (Brasil)', 'Latam', 'São Paulo', 1992, 'Amaro Teixeira', Filosofia.familia, GymSpecialty.bjj, 58, 40, 2, 2, dueno: Dueno.familia),
  CasaDeSiempre('gimnasio.sanda', 'Sanda Academy (Shanghai)', 'Asia', 'Shanghái', 2011, 'Lin Haoran', Filosofia.disciplina, GymSpecialty.wrestling, 34, 39, 3, 2),
  CasaDeSiempre('gimnasio.coloso', 'Coloso Fight Gym (México)', 'Latam', 'Guadalajara', 2006, 'Efraín Tapia', Filosofia.cantera, GymSpecialty.mma, 36, 36, 2, 2),
  CasaDeSiempre('gimnasio.atlantic', 'Atlantic Elite Team (Florida)', 'EE.UU.', 'Florida', 2001, 'Wade Collier', Filosofia.estrellas, GymSpecialty.mma, 84, 76, 4, 5),
  CasaDeSiempre('gimnasio.masters', 'Brazilian Masters (Río)', 'Latam', 'Río de Janeiro', 1979, 'Osmar Figueira', Filosofia.familia, GymSpecialty.grappling, 88, 62, 4, 4, dueno: Dueno.familia),
  CasaDeSiempre('gimnasio.northstar', 'Northstar Gym (Montreal)', 'Canadá', 'Montreal', 1996, 'Édouard Perrault', Filosofia.laboratorio, GymSpecialty.mma, 74, 68, 4, 5),
  CasaDeSiempre('gimnasio.akc', 'AKC (American Kombat Center)', 'EE.UU.', 'San José', 1995, 'Dennis Harrow', Filosofia.disciplina, GymSpecialty.wrestling, 86, 74, 4, 5),
  CasaDeSiempre('gimnasio.desert', 'Desert Mind MMA (Albuquerque)', 'EE.UU.', 'Albuquerque', 1994, 'Milton Graves', Filosofia.laboratorio, GymSpecialty.mma, 90, 80, 5, 6),
  CasaDeSiempre('gimnasio.apex', 'APEX FIGHT LAB (Las Vegas)', 'EE.UU.', 'Las Vegas', 2014, 'Grant Holloway', Filosofia.estrellas, GymSpecialty.mma, 72, 86, 5, 7, dueno: Dueno.inversores),
  CasaDeSiempre('casa.salas', 'Salas Fight Team', 'España', 'Valencia', 2008, 'Víctor Salas', Filosofia.cantera, GymSpecialty.mma, 52, 60, 4, 3, entrenador: 'Víctor Salas'),
  CasaDeSiempre('casa.morrow', 'Morrow MMA', 'EE.UU.', 'Ohio', 2002, 'Duke Morrow', Filosofia.combate, GymSpecialty.wrestling, 64, 58, 4, 3, entrenador: 'Duke Morrow'),
  CasaDeSiempre('casa.vorontsov', 'Escuela Vorontsov', 'Montañas', 'Ekaterimburgo', 1988, 'Anatoli Vorontsov', Filosofia.disciplina, GymSpecialty.wrestling, 70, 66, 4, 4, entrenador: 'Anatoli Vorontsov'),
  CasaDeSiempre('casa.mendes', 'Mendes Jiu-Jitsu', 'Latam', 'Curitiba', 1999, 'Paulo Mendes', Filosofia.familia, GymSpecialty.bjj, 66, 60, 4, 3, entrenador: 'Paulo Mendes'),
  CasaDeSiempre('casa.calloway', 'Calloway Combat Club', 'EE.UU.', 'Chicago', 1990, 'Ray Calloway', Filosofia.estrellas, GymSpecialty.striking, 78, 56, 4, 3, entrenador: 'Ray Calloway'),
  CasaDeSiempre('casa.arata', 'Arata Dojo', 'Asia', 'Osaka', 1986, 'Kenji Arata', Filosofia.disciplina, GymSpecialty.grappling, 72, 57, 4, 3, entrenador: 'Kenji Arata'),
  CasaDeSiempre('casa.lemaire', 'Lemaire Boxe & MMA', 'Canadá', 'Quebec', 2010, 'Hugo Lemaire', Filosofia.combate, GymSpecialty.striking, 48, 56, 4, 3, entrenador: 'Hugo Lemaire'),
  CasaDeSiempre('casa.aliev', 'Aliev Wrestling', 'Montañas', 'Majachkalá', 1997, 'Murad Aliev', Filosofia.disciplina, GymSpecialty.wrestling, 68, 72, 4, 3, entrenador: 'Murad Aliev'),
  CasaDeSiempre('casa.brenner', 'Brenner Performance', 'EE.UU.', 'Denver', 2015, 'Tom Brenner', Filosofia.laboratorio, GymSpecialty.mma, 46, 62, 4, 5, entrenador: 'Tom Brenner'),
  CasaDeSiempre('casa.ortega', 'Ortega Team', 'Latam', 'Tijuana', 2004, 'Ramiro Ortega', Filosofia.cantera, GymSpecialty.striking, 54, 58, 4, 3, entrenador: 'Ramiro Ortega'),
];

/// Las ciudades donde abre alguien que empieza, por región.
const Map<String, List<String>> kCiudadesDeRegion = {
  'España': ['Sevilla', 'Zaragoza', 'Málaga', 'Barcelona', 'Vigo', 'Alicante'],
  'Latam': ['Bogotá', 'Buenos Aires', 'Belo Horizonte', 'Lima', 'Monterrey', 'Santiago'],
  'Asia': ['Tokio', 'Bangkok', 'Seúl', 'Singapur', 'Manila', 'Pekín'],
  'EE.UU.': ['Dallas', 'Phoenix', 'Boston', 'Atlanta', 'Seattle', 'Detroit'],
  'Canadá': ['Toronto', 'Vancouver', 'Calgary', 'Ottawa'],
  'Montañas': ['Grozni', 'Almaty', 'Tiflis', 'Bakú'],
};

// ── LAS CUENTAS ─────────────────────────────────────────────────────────────

/// Lo que cuesta tenerlo abierto un mes.
int gastoDe(GimnasioVivo g, {int entrenador = 2500}) {
  final int local = const [2600, 7000, 17000, 43000, 96000][g.nivel - 1] * (100 + g.alquiler) ~/ 100;
  return local + g.tecnicos * (1300 + 900 * g.nivel) + g.sedes * 9000 + entrenador + g.deuda * 9 ~/ 1000;
}

/// Lo que deja quien va a clase, los que pelean y las marcas. [figuras]: lo que
/// dejan los mejores (ver [loQueDeja]).
int ingresoDe(GimnasioVivo g, {required int figuras}) {
  final double tiron = 0.62 + g.hoy / 100 * 0.72;
  final double clases = const [6400, 14500, 30500, 57000, 100000][g.nivel - 1] * tiron;
  final int cuotas = g.gente.length * 130 * g.nivel;
  // Las estrellas llenan el local y traen marcas; una cantera, menos y siempre.
  final double marcas = g.filosofia == Filosofia.estrellas ? 1.1 : 1.0;
  return ((clases * marcas + cuotas + g.sedes * 11500) * g.gestion / 100 + figuras).round();
}

/// Lo que deja al mes un peleador a su gimnasio: una parte de lo que gana.
int loQueDeja(Fighter f, int prestigio) => prestigio >= 80
    ? (f.rank == 0 ? 6500 : f.rank <= 5 ? 1900 : f.rank <= 15 ? 700 : 250)
    : prestigio >= 48
        ? (f.rank == 0 ? 1500 : f.rank <= 5 ? 500 : 150)
        : 60;

/// Lo que suma cada peleador al nombre del gimnasio.
double loQueSuena(Fighter f, int prestigio) => prestigio >= 80
    ? (f.rank == 0 ? 15 : f.rank <= 5 ? 5.5 : f.rank <= 15 ? 2.6 : 0.4)
    : prestigio >= 48
        ? (f.rank == 0 ? 5 : f.rank <= 5 ? 1.6 : 0.3)
        : (f.rank == 0 ? 1.2 : 0.1);

/// Hacia dónde va su prestigio, con su gente y quien lo lleva.
double prestigioQueMerece(GimnasioVivo g, {required double gente, int ensena = 45, int fama = 10}) {
  // Con muchos figuras, cada uno suma menos.
  final double nombres = 48 * (1 - exp(-gente / 82));
  return (4 + g.nivel * 4 + ensena * 0.13 + fama * 0.10 + nombres + min(6, g.tecnicos) * 0.8).clamp(3, 99);
}

/// Por qué no salen las cuentas: lo que más pesa hoy.
Apuro apuroDe(GimnasioVivo g, int mes, {required bool conEntrenador}) {
  if (!conEntrenador) return Apuro.sinEntrenador;
  if (g.sinFigura > 0 && mes - g.sinFigura <= 20) return Apuro.seFueLaFigura;
  if (g.amplio > 0 && mes - g.amplio <= 30) return Apuro.crecioDeMas;
  if (g.alquiler >= 15) return Apuro.alquiler;
  if (g.gestion < 97) return Apuro.malLlevado;
  return Apuro.pocaGente;
}

String textoDelApuro(Apuro a) => switch (a) {
      Apuro.seFueLaFigura => 'se fue su figura y con ella la gente',
      Apuro.alquiler => 'el alquiler no ha dejado de subir',
      Apuro.crecioDeMas => 'creció más de lo que podía pagar',
      Apuro.malLlevado => 'lleva años mal llevado',
      Apuro.sinEntrenador => 'no tiene quien entrene',
      Apuro.pocaGente => 'cada vez viene menos gente',
    };

/// Cómo va de dinero, sin números.
String comoVaDeDinero(GimnasioVivo g) {
  if (!g.abierto) return 'Cerrado';
  final int gasto = gastoDe(g);
  if (g.enApuros) return 'En apuros';
  if (g.deuda > gasto * 2) return 'Pagando deudas';
  if (g.caja > gasto * 12) return 'Va sobrado';
  if (g.caja > gasto * 3) return 'Al día';
  return 'Va justo';
}

String nombreDeFilosofia(Filosofia f) => switch (f) {
      Filosofia.cantera => 'De la casa',
      Filosofia.disciplina => 'Mano dura',
      Filosofia.estrellas => 'Casa de estrellas',
      Filosofia.familia => 'Una familia',
      Filosofia.laboratorio => 'Todo medido',
      Filosofia.combate => 'Escuela de guerra',
    };

String queEsLaFilosofia(Filosofia f) => switch (f) {
      Filosofia.cantera => 'Prefieren a un chico de dieciocho años que a un campeón hecho.',
      Filosofia.disciplina => 'Se llega antes de la hora. Quien no cumple, no entra.',
      Filosofia.estrellas => 'Buscan nombres. Los demás aprenden mirándoles.',
      Filosofia.familia => 'Se come junto los domingos. Irse cuesta más que en ningún sitio.',
      Filosofia.laboratorio => 'Miden cada sesión, y a nadie se le pide de más.',
      Filosofia.combate => 'Se aprende recibiendo. Sus asaltos no los aguanta cualquiera.',
    };

String nombreDelDuenoDe(GimnasioVivo g) => switch (g.dueno) {
      Dueno.fundador => 'Lo lleva quien lo abrió: ${g.nombreDelDueno}',
      Dueno.familia => 'Es de la familia de ${g.fundador}',
      Dueno.entrenador => 'Es de quien entrena: ${g.nombreDelDueno}',
      Dueno.inversores => 'Es de un grupo inversor',
    };

String loQueSeEnsena(GymSpecialty s) => switch (s) {
      GymSpecialty.striking => 'Golpeo',
      GymSpecialty.grappling => 'Lucha y suelo',
      GymSpecialty.wrestling => 'Lucha',
      GymSpecialty.bjj => 'Suelo',
      GymSpecialty.balanced => 'De todo un poco',
      GymSpecialty.mma => 'MMA completo',
    };

// ── SU GENTE ────────────────────────────────────────────────────────────────

/// Lo que mejor hace un peleador, en el idioma de los gimnasios.
GymSpecialty fuerteDe(Fighter f) {
  final int golpeo = f.striking, lucha = (f.grappling + f.takedownDefense) ~/ 2, suelo = f.submissions;
  final int m = max(golpeo, max(lucha, suelo)), n = min(golpeo, min(lucha, suelo));
  if (m - n <= 6) return GymSpecialty.mma;
  return m == golpeo ? GymSpecialty.striking : (m == lucha ? GymSpecialty.wrestling : GymSpecialty.bjj);
}

/// Si lo que se enseña allí le va: lo que hace bien, o de todo.
bool leEncaja(GymSpecialty casa, Fighter f) {
  if (casa == GymSpecialty.mma || casa == GymSpecialty.balanced) return true;
  final GymSpecialty suyo = fuerteDe(f);
  if (suyo == GymSpecialty.mma) return true;
  if (casa == GymSpecialty.grappling) return suyo != GymSpecialty.striking;
  return casa == suyo;
}

/// Entre qué niveles entrenan allí.
(double, double) nivelDeLaCasa(int nivel) => switch (nivel) {
      1 => (45, 64),
      2 => (52, 70),
      3 => (55, 75),
      4 => (64, 90),
      _ => (68, 99),
    };

/// Lo que cambia en un año lo que se espera de alguien, y por qué. Solo sale de
/// lo que ha vivido ese año: quien le enseña, dónde, su cabeza y sus peleas.
/// Devuelve null si no hay motivo para cambiar nada.
(int, String)? cambioDeTecho(
  Fighter f, {
  required int ensena,
  required bool encaja,
  required bool enApuros,
  required int mesesAlli,
  required int mudanzasRecientes,
  required int kosSeguidos,
  required bool fijo,
  required double nivel,
  required double dado,
}) {
  // Lo que va en contra.
  if (kosSeguidos >= 2 && dado < 0.5) return fijo ? null : (-1, 'golpes');
  if (mudanzasRecientes >= 2 && dado < 0.55) return fijo ? null : (-1, 'mudanzas');
  if (f.age <= kEdadQueSubeElTecho) {
    if (f.discipline < 45 && dado < 0.28) return fijo ? null : (-1, 'cabeza');
    if (enApuros && mesesAlli >= 12 && dado < 0.35) return fijo ? null : (-1, 'apuros');
    if (ensena < 45 && mesesAlli >= 18 && dado < 0.38) return fijo ? null : (-1, 'noEnsena');
    // Y lo que va a favor: hace falta tiempo, alguien que enseñe y poner de tu parte.
    if (ensena >= 72 && mesesAlli >= 18 && f.discipline >= 62 && encaja && nivel < f.potentialCap - 0.5) {
      final double p = 0.16 + (ensena - 72) * 0.011 + (f.discipline - 62) * 0.006;
      if (dado < p) return (dado < p * 0.18 ? 2 : 1, 'ensena');
    }
    if (f.winStreak >= 5 && f.discipline >= 70 && dado > 0.93) return (1, 'manos');
  }
  return null;
}

String porQueCambiaElTecho(String motivo, {String entrenador = '', String gimnasio = ''}) => switch (motivo) {
      'golpes' => 'Dos nocauts seguidos: ya no se le espera donde antes.',
      'mudanzas' => 'De un gimnasio a otro sin acabar nada: se le espera menos.',
      'cabeza' => 'Falta a los entrenamientos y se nota: se le espera menos.',
      'apuros' => '$gimnasio va mal, y quien entrena allí lo paga.',
      'noEnsena' => 'Con $entrenador no avanza: se le espera menos.',
      'ensena' => 'Con $entrenador ha aprendido lo que nadie esperaba: puede llegar más lejos.',
      _ => 'Ha hecho en la jaula lo que nadie le había visto: puede llegar más lejos.',
    };

// ── LOS CONFLICTOS ──────────────────────────────────────────────────────────

/// Cómo acaba un mes una pelea entre compañeros. Quien les entrena ayuda, pero
/// no siempre puede: cuenta su mano, lo que tira por uno y cómo son ellos.
EstadoDelConflicto comoSigue({
  required int mano,
  required bool tiraPorUno,
  required int egoA,
  required int egoB,
  required int meses,
  required double dado,
}) {
  if (meses < 2) return EstadoDelConflicto.abierto;
  final double paz = (0.05 + mano / 100 * 0.13 - (tiraPorUno ? 0.09 : 0) - max(0, max(egoA, egoB) - 55) * 0.0022).clamp(0.02, 0.34);
  final double marcha = (0.04 + (tiraPorUno ? 0.06 : 0) + (egoA + egoB - 100) * 0.0011).clamp(0.01, 0.24);
  if (dado < paz) return EstadoDelConflicto.enPaz;
  if (dado < paz + marcha) return EstadoDelConflicto.seFueUno;
  return meses >= 12 ? EstadoDelConflicto.sinArreglo : EstadoDelConflicto.abierto;
}
