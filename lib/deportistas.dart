// La gente de los otros deportes y lo que hace sin ti: compiten, ganan y pierden
// cinturones, crecen, se hacen mayores, lo dejan y llegan otros. Son los mejores
// de cada deporte (lib/atletas_banco.dart, con los nombres retocados) y, por
// debajo, gente de cada país.
//
// Cada uno tiene su número de persona (lib/persona.dart): si un día se pasa a la
// jaula, o un peleador se cruza al ring, sigue siendo el mismo.
//
// Sin interfaz (test/deportistas_test.dart).
import 'dart:math';

import 'atletas_banco.dart';
import 'disciplinas.dart';
import 'name_pools.dart';

const Map<String, List<String>> _nombresPropios = {
  'th': ['Somchai', 'Anan', 'Kittisak', 'Niran', 'Prasert', 'Sakda', 'Thanawat', 'Wichai', 'Arthit', 'Chaiya', 'Decha', 'Kasem', 'Montri', 'Pichit', 'Ruang', 'Suwan', 'Phayak', 'Yod', 'Nakrob', 'Rit'],
  'ge': ['Giorgi', 'Luka', 'Levan', 'Irakli', 'Zurab', 'Saba', 'Beka', 'Nika', 'Tornike', 'Vakhtang', 'Davit', 'Otar', 'Shota', 'Mikheil', 'Gela', 'Archil'],
  'ir': ['Reza', 'Mehdi', 'Hossein', 'Amir', 'Saeid', 'Mohsen', 'Farhad', 'Kaveh', 'Behnam', 'Navid', 'Omid', 'Pouya', 'Siavash', 'Milad', 'Arash', 'Hamid'],
  'mn': ['Batbayar', 'Ganzorig', 'Temuulen', 'Erdene', 'Bold', 'Tuvshin', 'Munkhbat', 'Ankhbayar', 'Davaa', 'Enkhtur'],
  'mm': ['Aung', 'Kyaw', 'Zaw', 'Min', 'Htet', 'Ye', 'Thura', 'Nay', 'Soe', 'Win', 'Hein', 'Phyo', 'Naing', 'Ko'],
  'in': ['Arjun', 'Vikram', 'Ravi', 'Deepak', 'Sandeep', 'Manish', 'Yogesh', 'Naveen', 'Sumit', 'Rohit', 'Vishal', 'Ajay'],
};
const Map<String, List<String>> _apellidosPropios = {
  'th': ['Rattanaporn', 'Sithong', 'Chaimongkol', 'Kaewmanee', 'Boonmee', 'Thongchai', 'Saelim', 'Phromsri', 'Wongsuwan', 'Srisai', 'Jantawong', 'Klinhom', 'Nakpan', 'Maneerat', 'Petchsiri', 'Daengdee'],
  'ge': ['Beridze', 'Kapanadze', 'Lomidze', 'Gelashvili', 'Maisashvili', 'Tsiklauri', 'Kobalia', 'Chkheidze', 'Gogoladze', 'Khutsishvili', 'Nozadze', 'Samkharadze', 'Tabatadze', 'Japaridze'],
  'ir': ['Karimi', 'Moradi', 'Hosseini', 'Rahimi', 'Ghaderi', 'Sharifi', 'Bagheri', 'Norouzi', 'Kazemi', 'Rostami', 'Heidari', 'Jafari', 'Mousavi', 'Ebrahimi', 'Tavakoli'],
  'mn': ['Batsukh', 'Gantulga', 'Bayarsaikhan', 'Otgonbaatar', 'Sukhbaatar', 'Dorjsuren', 'Purevdorj', 'Tserendorj'],
  'mm': ['Htun', 'Lwin', 'Oo', 'Myint', 'Khaing', 'Thant', 'Zin', 'Maung', 'Tun', 'Hlaing', 'Aye', 'Moe', 'Shein', 'Latt'],
  'in': ['Kumar', 'Singh', 'Malik', 'Dahiya', 'Rathi', 'Yadav', 'Sharma', 'Chauhan', 'Hooda', 'Tomar'],
};

/// De qué cultura son los nombres de cada país. El que no está, se llama como
/// en inglés.
const Map<String, String> _culturaDelPais = {
  'España': 'es', 'México': 'es', 'Argentina': 'es', 'Colombia': 'es', 'Cuba': 'es', 'Chile': 'es', 'Perú': 'es', 'Venezuela': 'es',
  'Puerto Rico': 'es', 'República Dominicana': 'es', 'Filipinas': 'es', 'Brasil': 'br', 'Portugal': 'pt', 'Francia': 'fr', 'Bélgica': 'fr',
  'Congo': 'fr', 'Costa de Marfil': 'fr', 'Italia': 'it', 'Alemania': 'de', 'Austria': 'de', 'Países Bajos': 'nl', 'Surinam': 'nl', 'Turquía': 'tr',
  'Azerbaiyán': 'tr', 'Polonia': 'pl', 'Chequia': 'pl', 'Rusia': 'sl', 'Ucrania': 'sl', 'Serbia': 'sl', 'Croacia': 'sl', 'Bulgaria': 'sl',
  'Bielorrusia': 'sl', 'Moldavia': 'sl', 'Rumanía': 'sl', 'Hungría': 'sl', 'Armenia': 'ge', 'Georgia': 'ge', 'Suecia': 'sc', 'Noruega': 'sc',
  'Dinamarca': 'sc', 'Finlandia': 'sc', 'Japón': 'jp', 'Corea del Sur': 'kr', 'China': 'cn', 'Vietnam': 'cn', 'Malasia': 'cn', 'Singapur': 'cn',
  'Marruecos': 'ar', 'Argelia': 'ar', 'Túnez': 'ar', 'Egipto': 'ar', 'Emiratos': 'ar', 'Arabia Saudí': 'ar', 'Baréin': 'ar', 'Jordania': 'ar',
  'Kazajistán': 'ar', 'Uzbekistán': 'ar', 'Kirguistán': 'ar', 'Tayikistán': 'ar', 'Irán': 'ir', 'Tailandia': 'th', 'Mongolia': 'mn', 'India': 'in',
  'Birmania': 'mm', 'Panamá': 'es', 'Nicaragua': 'es', 'Suiza': 'de',
};

/// Un nombre de [pais] que no esté en [usados]; lo añade.
String nombreDe(String pais, Random rng, Set<String> usados) {
  final String c = _culturaDelPais[pais] ?? 'en';
  final List<String> n = _nombresPropios[c] ?? kExtraFirstNames[c] ?? kExtraFirstNames['en']!;
  final List<String> a = _apellidosPropios[c] ?? kExtraLastNames[c] ?? kExtraLastNames['en']!;
  String uno(List<String> l) => l[rng.nextInt(l.length)];
  for (int i = 0; i < 60; i++) {
    final x = '${uno(n)} ${uno(a)}';
    if (usados.add(x)) return x;
  }
  for (int i = 0; ; i++) {
    final String p = uno(a), q = uno(a);
    if (p == q) continue;
    final x = '${uno(n)} $p${c == 'es' || c == 'br' ? ' ' : '-'}$q${i > 400 ? ' ${i ~/ 400 + 1}' : ''}';
    if (usados.add(x)) return x;
  }
}

class Atleta {
  final int id;
  String nombre;
  final String pais;
  final Deporte deporte;
  int cat;
  double nivel;
  final int techo, nacio;

  /// La clave de su organización; '' si no tiene.
  String org;
  int v, d, e;

  /// Las que acabó antes del final.
  int antes;
  int racha;
  double puntos;
  int titulos;

  /// También pelea en la jaula (o viene de ella).
  bool enLaJaula;

  Atleta({
    required this.id, required this.nombre, required this.pais, required this.deporte, required this.cat, required this.nivel,
    required this.techo, required this.nacio, required this.org, this.v = 0, this.d = 0, this.e = 0, this.antes = 0, this.racha = 0,
    double? puntos, this.titulos = 0, this.enLaJaula = false,
  }) : puntos = puntos ?? nivel * 10;

  int edad(int ano) => ano - nacio;
  String get record => '$v-$d${e > 0 ? '-$e' : ''}';

  List<Object> toRow(int Function(String) p) =>
      [id, nombre, p(pais), cat, (nivel * 10).round(), techo, nacio, _puestoDeOrg[org] ?? -1, v, d, e, antes, racha, puntos.round(), titulos, if (enLaJaula) 1];

  static Atleta? fromRow(Object? r, Deporte deporte, List<String> paises) {
    if (r is! List || r.length < 15 || r[0] is! num) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Atleta(
      id: n(0), nombre: '${r[1]}', pais: paises.elementAtOrNull(n(2)) ?? '', deporte: deporte, cat: n(3), nivel: n(4) / 10, techo: n(5), nacio: n(6),
      org: _orgs.elementAtOrNull(max(0, n(7))) ?? '', v: n(8), d: n(9), e: n(10), antes: n(11), racha: n(12), puntos: n(13).toDouble(), titulos: n(14),
      enLaJaula: r.length > 15,
    );
  }
}

/// El puesto en la lista es lo que se guarda: lo nuevo, al final.
final List<String> _orgs = ['', for (final o in kOrgsDeDeporte) o.clave];
final Map<String, int> _puestoDeOrg = {for (final (i, x) in _orgs.indexed) x: i};

/// Quien lleva el cinturón (o ganó el último torneo).
class Trono {
  final int id;
  final int desde;
  int defensas;

  /// La última vez que se jugó.
  int ultima;
  Trono(this.id, this.desde, {this.defensas = 0, int? ultima}) : ultima = ultima ?? desde;
  List<int> toRow() => [id, desde, defensas, ultima];
  static Trono? fromRow(Object? r) => r is List && r.length >= 4
      ? Trono((r[0] as num).toInt(), (r[1] as num).toInt(), defensas: (r[2] as num).toInt(), ultima: (r[3] as num).toInt())
      : null;
}

/// Los que lo tuvieron. Se guarda el nombre: puede no quedar nadie que lo diga.
class ExCampeon {
  final int id, desde, hasta, defensas;
  String nombre;
  ExCampeon(this.id, this.nombre, this.desde, this.hasta, this.defensas);
  List<Object> toRow() => [id, nombre, desde, hasta, defensas];
  static ExCampeon? fromRow(Object? r) => r is List && r.length >= 5
      ? ExCampeon((r[0] as num).toInt(), '${r[1]}', (r[2] as num).toInt(), (r[3] as num).toInt(), (r[4] as num).toInt())
      : null;
}

enum QuePaso { campeon, defiende, loDeja, aLaJaula, alRing, noDefiende, juegos }

class SucesoDeDeporte {
  final int cuando;
  final QuePaso que;
  final Deporte deporte;
  final String org;
  final int cat, id;
  String nombre, otro;
  SucesoDeDeporte(this.cuando, this.que, this.deporte, this.org, this.cat, this.id, this.nombre, [this.otro = '']);
  List<Object> toRow() => [cuando, que.name, deporte.name, org, cat, id, nombre, otro];
  static SucesoDeDeporte? fromRow(Object? r) {
    if (r is! List || r.length < 8) return null;
    final q = QuePaso.values.where((x) => x.name == r[1]).firstOrNull;
    final d = Deporte.de(r[2]);
    return q == null || d == null
        ? null
        : SucesoDeDeporte((r[0] as num).toInt(), q, d, '${r[3]}', (r[4] as num).toInt(), (r[5] as num).toInt(), '${r[6]}', '${r[7]}');
  }
}

/// Alguien que mandó en un deporte y ya no compite.
class Leyenda {
  final Deporte deporte;
  final String nombre, pais;

  /// Los años en que compitió; lo más grande de su deporte, cuántas veces; y
  /// los oros en Los Juegos.
  final int desde, hasta, campeonatos, juegos;
  const Leyenda(this.deporte, this.nombre, this.pais, this.desde, this.hasta, this.campeonatos, this.juegos);
}

List<Leyenda> leyendasDe(Deporte d, [String Function(String)? nombreVisible]) => [
      for (final fila in kLeyendasDeDeportes[d.name] ?? const <String>[])
        if (fila.split('|') case final List<String> p)
          Leyenda(d, nombreVisible?.call(p[0]) ?? p[0], p[1], int.parse(p[2]), int.parse(p[3]), int.parse(p[4]), int.parse(p[5])),
    ];

class MundoDeDeportes {
  final Map<Deporte, List<Atleta>> gente;
  final Map<String, Trono> tronos;
  final Map<String, List<ExCampeon>> linaje;

  /// Lo último, lo primero.
  final List<SucesoDeDeporte> sucesos;
  String paisDeCasa;

  /// Hasta qué tanda de lib/atletas_banco.dart han entrado.
  int tanda;

  MundoDeDeportes({Map<Deporte, List<Atleta>>? gente, Map<String, Trono>? tronos, Map<String, List<ExCampeon>>? linaje,
      List<SucesoDeDeporte>? sucesos, this.paisDeCasa = 'España', this.tanda = 1})
      : gente = gente ?? {},
        tronos = tronos ?? {},
        linaje = linaje ?? {},
        sucesos = sucesos ?? [];

  bool get vacio => gente.isEmpty;
  /// Todos los nombres que siguen escritos en algún sitio: también los de
  /// quien ya lo dejó y sale en un palmarés o en una noticia.
  Iterable<String> get nombres => [
        for (final a in todos) a.nombre,
        for (final l in linaje.values) for (final x in l) x.nombre,
        for (final s in sucesos) ...[s.nombre, s.otro],
      ];

  Iterable<Atleta> get todos => gente.values.expand((l) => l);
  Map<int, Atleta> get _indice => _porId[this] ??= {for (final a in todos) a.id: a};
  static final Expando<Map<int, Atleta>> _porId = Expando();
  void _cambia() => _porId[this] = null;

  Atleta? porId(int id) => _indice[id];
  Iterable<Atleta> porNombre(String n) => todos.where((a) => a.nombre == n);

  static String clave(String org, int cat) => '$org|$cat';
  Trono? trono(String org, int cat) => tronos[clave(org, cat)];

  /// La plantilla de una categoría: el campeón delante y, detrás, por puntos.
  List<Atleta> ranking(String org, int cat) {
    final OrgDeporte? o = orgDeDeporte(org);
    if (o == null) return const [];
    final int campeon = trono(org, cat)?.id ?? 0;
    if (o.comparte) return _losQueOptan(o, cat, campeon);
    return [for (final a in gente[o.deporte] ?? const <Atleta>[]) if (a.cat == cat && a.org == org) a]
      ..sort((a, b) => a.id == campeon ? -1 : b.id == campeon ? 1 : b.puntos.compareTo(a.puntos));
  }

  /// Quién se juega un título sin plantilla: los de tu país, los de tu continente
  /// o los mejores que haya.
  List<Atleta> _losQueOptan(OrgDeporte o, int cat, int campeon) {
    final bool velada = o.porVeladas;
    final String suyo = continenteDe(paisDeCasa);
    final l = [
      for (final a in gente[o.deporte] ?? const <Atleta>[])
        if (a.cat == cat && switch (o.deQuien) { DeQuien.pais => a.pais == paisDeCasa, DeQuien.continente => continenteDe(a.pais) == suyo, _ => true })
          // Quien ya se juega un mundial deja los cinturones de abajo, y las copas
          // donde se apunta cualquiera.
          if ((!velada && o.criterio != Acceso.abierta) || o.nivel == NivelDeOrg.mundial || orgDeDeporte(a.org)?.nivel != NivelDeOrg.mundial)
            // En lo del barrio no se apuntan los que ya viajan.
            if (o.nivel.index > NivelDeOrg.regional.index || (orgDeDeporte(a.org)?.nivel.index ?? 0) <= NivelDeOrg.nacional.index) a,
    ]..sort((a, b) => a.id == campeon ? -1 : b.id == campeon ? 1 : b.puntos.compareTo(a.puntos));
    return l.length > o.plazas ? l.sublist(0, o.plazas) : l;
  }

  /// El primer campeón de cada título sin plantilla.
  void _sentarALosDe(OrgDeporte o, int cat, int hoy, Random rng, [int? campeon]) {
    final r = ranking(o.clave, cat);
    if (r.isEmpty) return;
    // No siempre manda el primero de la lista.
    final Atleta a = r.where((a) => a.id == campeon).firstOrNull ?? r[rng.nextInt(min(3, r.length))];
    tronos[clave(o.clave, cat)] = Trono(a.id, hoy - 2 - rng.nextInt(14), defensas: o.porVeladas ? rng.nextInt(3) : 0, ultima: hoy - 1 - rng.nextInt(4));
    a.titulos = max(1, a.titulos);
  }

  /// Quien se va deja también los que se disputan entre todos.
  void _dejaLosCompartidos(Set<int> quienes, int hoy) {
    for (final e in [for (final e in tronos.entries) if (quienes.contains(e.value.id)) e.key]) {
      final p = e.split('|');
      final o = orgDeDeporte(p[0]);
      if (o != null && o.comparte) dejaElTrono(o, int.parse(p[1]), hoy);
    }
  }

  /// En lo de tu país, los de tu país; en lo del continente, los del continente.
  bool cabe(OrgDeporte o, String pais) => o.deCasa ? pais == paisDeCasa : !o.continental || continenteDe(pais) == continenteDe(paisDeCasa);

  // ── EL PRIMER DÍA ─────────────────────────────────────────────────────────

  /// Llena cada deporte. [nuevoId] da el número de cada uno.
  void sembrar({required Random rng, required int ano, required int mes, required int Function() nuevoId, required Set<String> usados, String Function(String)? nombreVisible}) {
    for (final Deporte d in Deporte.values) {
      // En una partida de antes, solo entran los deportes que faltan.
      if (gente.containsKey(d)) continue;
      final Disciplina x = disciplina(d);
      final List<Atleta> l = gente[d] = [];
      // Quien lleva hoy cada cinturón.
      final Map<String, int> campeones = {};
      for (final fila in kAtletasDeSalida[d.name] ?? const <String>[]) {
        final p = fila.split('|');
        final a = _deLaLista(p, d, ano, rng, nuevoId, usados, nombreVisible);
        if (a == null) continue;
        for (final o in _dondeCompite(p)) {
          if (!cabe(o.$1, a.pais)) continue;
          if (!o.$1.comparte && a.org.isEmpty) a.org = o.$1.clave;
          if (o.$2) campeones[clave(o.$1.clave, a.cat)] = a.id;
        }
        l.add(a);
      }
      _cambia();
      final orgs = [for (final o in orgsDe(d)) if (!o.comparte) o]..sort((a, b) => b.nivel.index.compareTo(a.nivel.index));
      // Los mejores, arriba: primero la deportiva o la federación.
      orgs.sort((a, b) => a.nivel != b.nivel ? 0 : (a.criterio == Acceso.taquilla ? 1 : 0) - (b.criterio == Acceso.taquilla ? 1 : 0));
      for (int cat = 0; cat < x.kilos.length; cat++) {
        final libres = [for (final a in l) if (a.cat == cat && a.org.isEmpty) a]..sort((a, b) => b.nivel.compareTo(a.nivel));
        // Los organismos del boxeo se reparten a los mejores de uno en uno: no
        // hay uno con todos los buenos.
        final cuerpos = [for (final o in orgs) if (o.tipo == TipoDeOrg.organismo && o.nivel == NivelDeOrg.mundial) o];
        final hayEn = {for (final o in orgs) o.clave: l.where((a) => a.cat == cat && a.org == o.clave).length};
        for (int i = 0; cuerpos.length > 1 && i < cuerpos.length * cuerpos.first.plazas && libres.isNotEmpty; i++) {
          final o = cuerpos[i % cuerpos.length];
          if (hayEn[o.clave]! >= o.plazas) continue;
          libres.removeAt(0).org = o.clave;
          hayEn[o.clave] = hayEn[o.clave]! + 1;
        }
        for (final o in orgs) {
          int hay = hayEn[o.clave]!;
          if (!o.deCasa) {
            for (final a in [for (final a in libres) if (cabe(o, a.pais)) a].take(max(0, o.plazas - hay)).toList()) {
              libres.remove(a);
              a.org = o.clave;
              hay++;
            }
          }
          for (; hay < o.plazas; hay++) {
            l.add(_nuevo(o, cat, ano, rng, nuevoId, usados));
          }
          hayEn[o.clave] = hay;
        }
        // Quien no cabe se queda en la internacional que tenga menos gente.
        for (final a in libres) {
          a.org = _laQueTengaSitio(orgs, a, hayEn).clave;
        }
        for (final o in orgs) {
          final r = ranking(o.clave, cat);
          if (r.isEmpty) continue;
          tronos[clave(o.clave, cat)] = Trono((campeones[clave(o.clave, cat)] != null ? r.firstWhere((a) => a.id == campeones[clave(o.clave, cat)], orElse: () => r.first) : r.first).id, ano * 12 + mes - 1 - 2 - rng.nextInt(16), defensas: o.criterio == Acceso.seleccion ? 0 : rng.nextInt(4), ultima: ano * 12 + mes - 2 - rng.nextInt(4));
          final suyo = r.firstWhere((a) => a.id == trono(o.clave, cat)!.id);
          suyo.titulos = max(1, suyo.titulos);
        }
        for (final o in orgsDe(d)) {
          if (o.comparte) _sentarALosDe(o, cat, ano * 12 + mes - 1, rng, campeones[clave(o.clave, cat)]);
        }
      }
      _losDeAntes(d, ano, rng, nombreVisible);
    }
    tanda = _ultimaTanda;
    _cambia();
  }

  /// Uno de los de lib/atletas_banco.dart; null si ese nombre ya está cogido.
  Atleta? _deLaLista(List<String> p, Deporte d, int ano, Random rng, int Function() nuevoId, Set<String> usados, String Function(String)? nombreVisible) {
    final String n = nombreVisible?.call(p[0]) ?? p[0];
    if (!usados.add(n)) return null;
    final int nivel = int.parse(p[3]), nacio = int.parse(p[4]);
    final a = Atleta(id: nuevoId(), nombre: n, pais: p[1], deporte: d, cat: int.parse(p[2]), nivel: nivel.toDouble(),
        techo: max(nivel, nivel + (26 - (ano - nacio)).clamp(0, 6)), nacio: nacio, org: '');
    _historial(a, disciplina(d), ano, rng);
    return a;
  }

  /// Dónde compite de verdad, y si es su campeón.
  static List<(OrgDeporte, bool)> _dondeCompite(List<String> p) => [
        if (p.length > 5 && p[5].isNotEmpty)
          for (final x in p[5].split('+'))
            if (orgDeDeporte(x.replaceAll('*', '')) case final OrgDeporte o) (o, x.endsWith('*')),
      ];

  static int _tandaDe(List<String> p) => p.length > 6 ? int.parse(p[6]) : 1;
  static final int _ultimaTanda = kAtletasDeSalida.values.expand((l) => l).fold(1, (m, x) => max(m, _tandaDe(x.split('|'))));

  /// La internacional con menos gente donde pueda estar [a].
  OrgDeporte _laQueTengaSitio(List<OrgDeporte> orgs, Atleta a, Map<String, int> hayEn) {
    final suyas = [for (final o in orgs) if (o.nivel == NivelDeOrg.internacional && cabe(o, a.pais)) o]
      ..sort((x, y) => (hayEn[x.clave] ?? 0) - (hayEn[y.clave] ?? 0));
    final o = suyas.firstOrNull ?? orgs.where((o) => cabe(o, a.pais)).lastOrNull ?? orgs.first;
    hayEn[o.clave] = (hayEn[o.clave] ?? 0) + 1;
    return o;
  }

  /// Los que trae una versión nueva a una partida ya empezada: una sola vez, y
  /// solo quien siga en edad de competir.
  bool _entranLosNuevos(int ano, Random rng, int Function() nuevoId, Set<String> usados, String Function(String)? nombreVisible) {
    if (tanda >= _ultimaTanda) return false;
    for (final MapEntry(key: d, value: l) in gente.entries) {
      final Disciplina x = disciplina(d);
      final orgs = [for (final o in orgsDe(d)) if (!o.comparte && !o.deCasa) o];
      final Map<String, int> hayEn = {};
      for (final a in l) {
        hayEn['${a.org}|${a.cat}'] = (hayEn['${a.org}|${a.cat}'] ?? 0) + 1;
      }
      for (final fila in kAtletasDeSalida[d.name] ?? const <String>[]) {
        final p = fila.split('|');
        if (_tandaDe(p) <= tanda || ano - int.parse(p[4]) > x.declive + 2) continue;
        final a = _deLaLista(p, d, ano, rng, nuevoId, usados, nombreVisible);
        if (a == null) continue;
        final aqui = {for (final o in orgs) o.clave: hayEn['${o.clave}|${a.cat}'] ?? 0};
        a.org = _dondeCompite(p).where((o) => !o.$1.comparte && cabe(o.$1, a.pais)).firstOrNull?.$1.clave ?? _laQueTengaSitio(orgs, a, aqui).clave;
        hayEn['${a.org}|${a.cat}'] = (hayEn['${a.org}|${a.cat}'] ?? 0) + 1;
        l.add(a);
      }
    }
    tanda = _ultimaTanda;
    _cambia();
    return true;
  }

  /// Los que mandaron antes de que empezaras: en el palmarés de lo más alto.
  void _losDeAntes(Deporte d, int ano, Random rng, String Function(String)? nombreVisible) {
    final o = orgsDe(d).where((o) => o.nivel == NivelDeOrg.mundial && o.criterio != Acceso.taquilla).firstOrNull;
    if (o == null) return;
    final int cats = disciplina(d).kilos.length;
    final hoy = {for (final a in gente[d]!) a.nombre};
    int i = 0;
    for (final y in leyendasDe(d, nombreVisible)) {
      if (hoy.contains(y.nombre) || y.hasta >= ano) continue;
      final l = linaje.putIfAbsent(clave(o.clave, i++ % cats), () => []);
      if (l.length >= 4) continue;
      l
        ..add(ExCampeon(0, y.nombre, (y.hasta - 2) * 12, y.hasta * 12, max(0, y.campeonatos - 1)))
        ..sort((a, b) => b.hasta.compareTo(a.hasta));
    }
  }

  /// Llena lo que trae una versión nueva en una partida ya empezada: los
  /// deportes que faltan y las organizaciones sin nadie.
  bool completar({required Random rng, required int ano, required int mes, required int Function() nuevoId, required Set<String> usados, String Function(String)? nombreVisible}) {
    if (vacio) return false;
    bool cambio = Deporte.values.any((d) => !gente.containsKey(d));
    if (cambio) sembrar(rng: rng, ano: ano, mes: mes, nuevoId: nuevoId, usados: usados, nombreVisible: nombreVisible);
    if (_entranLosNuevos(ano, rng, nuevoId, usados, nombreVisible)) cambio = true;
    // Una organización nueva puede llegar con alguno de los suyos: se completa.
    final con = {for (final e in tronos.keys) e.split('|').first};
    for (final o in kOrgsDeDeporte) {
      if (o.comparte) {
        final int cats = disciplina(o.deporte).kilos.length;
        if ([for (int c = 0; c < cats; c++) trono(o.clave, c)].any((t) => t != null)) continue;
        cambio = true;
        for (int c = 0; c < cats; c++) {
          _sentarALosDe(o, c, ano * 12 + mes - 1, rng);
        }
        continue;
      }
      if (con.contains(o.clave)) continue;
      cambio = true;
      for (int cat = 0; cat < disciplina(o.deporte).kilos.length; cat++) {
        for (int i = ranking(o.clave, cat).length; i < o.plazas; i++) {
          gente[o.deporte]!.add(_nuevo(o, cat, ano, rng, nuevoId, usados));
        }
        final r = ranking(o.clave, cat);
        tronos[clave(o.clave, cat)] = Trono(r.first.id, ano * 12 + mes - 2 - rng.nextInt(9));
        r.first.titulos = max(1, r.first.titulos);
      }
    }
    if (cambio) _cambia();
    return cambio;
  }

  void _historial(Atleta a, Disciplina x, int ano, Random rng) {
    final int anos = max(1, a.edad(ano) - 18);
    final int n = (anos * (x.formato == Formato.velada ? 2.6 : 9)).round().clamp(2, x.formato == Formato.velada ? 60 : 160);
    final double p = (0.52 + (max(a.nivel, a.techo - 5) - 60) / 80).clamp(0.45, 0.97);
    a.v = (n * p).round();
    a.d = n - a.v;
    a.antes = (a.v * (0.25 + rng.nextDouble() * 0.35)).round();
  }

  Atleta _nuevo(OrgDeporte o, int cat, int ano, Random rng, int Function() nuevoId, Set<String> usados, {bool joven = false}) {
    final Disciplina x = disciplina(o.deporte);
    final de = [for (final p in x.paises) if (cabe(o, p)) p];
    final String pais = o.deCasa || de.isEmpty ? paisDeCasa : de[rng.nextInt(de.length)];
    final int edad = joven ? 18 + rng.nextInt(5) : 20 + rng.nextInt(max(4, x.declive - 18));
    final double nivel = o.liston - 6 + rng.nextDouble() * (joven ? 5 : 9);
    final int margen = max(0, x.declive - 3 - edad);
    final int techo = (nivel + margen * rng.nextDouble() * (rng.nextInt(12) == 0 ? 3.6 : 1.5)).round().clamp(nivel.ceil(), 97);
    final a = Atleta(id: nuevoId(), nombre: nombreDe(pais, rng, usados), pais: pais, deporte: o.deporte, cat: cat, nivel: nivel, techo: techo, nacio: ano - edad, org: o.clave);
    _historial(a, x, ano, rng);
    return a;
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  void contar(SucesoDeDeporte s) {
    sucesos.insert(0, s);
    if (sucesos.length > 80) sucesos.removeLast();
  }

  /// Gana [g] a [p]. Quien no es del mundo (tú) no entra aquí: ver `teGana`.
  void _resultado(Atleta g, Atleta p, {bool antes = false}) {
    g.v++;
    p.d++;
    if (antes) g.antes++;
    g.racha = g.racha > 0 ? g.racha + 1 : 1;
    p.racha = p.racha < 0 ? p.racha - 1 : -1;
    final double esperado = 1 / (1 + pow(10, (p.puntos - g.puntos) / 120));
    final double paso = 24 * (1 - esperado);
    g.puntos += paso;
    p.puntos -= paso;
  }

  bool _gana(Atleta a, Atleta b, Random r) => r.nextDouble() < 1 / (1 + exp(-(a.nivel - b.nivel) / 6.5));

  /// El trono cambia de manos, o el campeón lo defiende.
  void seSienta(OrgDeporte o, int cat, int id, String nombre, int cuando, {String otro = '', bool torneo = false}) {
    final String k = clave(o.clave, cat);
    final Trono? t = tronos[k];
    if (t != null && t.id == id) {
      t
        ..defensas = t.defensas + 1
        ..ultima = cuando;
      return;
    }
    if (t != null) _pasa(o, k, t, cuando);
    tronos[k] = Trono(id, cuando);
    porId(id)?.titulos++;
    if (o.nivel == NivelDeOrg.mundial) contar(SucesoDeDeporte(cuando, QuePaso.campeon, o.deporte, o.clave, cat, id, nombre, otro));
  }

  void _pasa(OrgDeporte o, String k, Trono t, int cuando) {
    if (o.nivel.index < NivelDeOrg.internacional.index) return;
    final l = linaje.putIfAbsent(k, () => []);
    l.insert(0, ExCampeon(t.id, porId(t.id)?.nombre ?? nombreDeFuera?.call(t.id) ?? '', t.desde, max(t.desde, cuando), t.defensas));
    if (l.length > (o.nivel == NivelDeOrg.mundial ? 10 : 4)) l.removeLast();
  }

  /// El nombre de quien no es de aquí (tú, o un peleador de la jaula).
  String Function(int)? nombreDeFuera;

  /// Se queda sin campeón.
  void dejaElTrono(OrgDeporte o, int cat, int cuando) {
    final String k = clave(o.clave, cat);
    final Trono? t = tronos.remove(k);
    if (t != null) _pasa(o, k, t, cuando);
  }

  /// Un mes de competición. [deFuera]: los números de quien no toca el mundo
  /// (tú): sus cinturones los defiende él.
  void pasarMes({required int ano, required int mes, required Random rng, Set<int> deFuera = const {}}) {
    final int hoy = ano * 12 + mes - 1;
    for (final o in kOrgsDeDeporte) {
      final Disciplina x = disciplina(o.deporte);
      final bool velada = o.porVeladas;
      final bool juegos = hayJuegos(ano) && o.esElOlimpico;
      if (!velada && !(juegos ? mes == kMesDeLosJuegos : o.seCelebraEn(ano) && o.meses.contains(mes))) continue;
      for (int cat = 0; cat < x.kilos.length; cat++) {
        final Trono? t = trono(o.clave, cat);
        if (t != null && deFuera.contains(t.id)) {
          if (velada && hoy - t.ultima > o.mesesSinDefender) {
            contar(SucesoDeDeporte(hoy, QuePaso.noDefiende, o.deporte, o.clave, cat, t.id, nombreDeFuera?.call(t.id) ?? ''));
            dejaElTrono(o, cat, hoy);
          }
          if (velada) continue;
        }
        // Las del tapiz, solo cuando hay noche: unas cuantas al año.
        if (velada && (o.meses.isEmpty ? rng.nextInt(100) >= 34 : !o.meses.contains(mes) || rng.nextInt(100) >= 60)) continue;
        final l = ranking(o.clave, cat);
        if (l.length < 2) continue;
        if (velada) {
          final Trono? t2 = trono(o.clave, cat);
          final bool campeon = t2 != null && l.first.id == t2.id;
          // El título, un par de veces al año; el resto, los demás entre ellos.
          final bool titulo = !campeon || hoy - t2.ultima >= 5;
          if (!titulo && o.comparte) continue;
          final int i = titulo ? 0 : min(l.length - 2, 1 + rng.nextInt(max(1, l.length - 2)));
          final Atleta a = l[i], b = l[titulo ? 1 + rng.nextInt(min(2, l.length - 1)) : i + 1];
          final Atleta g = _gana(a, b, rng) ? a : b;
          final Atleta p = identical(g, a) ? b : a;
          _resultado(g, p, antes: rng.nextInt(100) < 45);
          if (titulo) seSienta(o, cat, g.id, g.nombre, hoy, otro: p.nombre);
        } else {
          Atleta mejor = l.first;
          List<Atleta> quedan = [...l]..shuffle(rng);
          while (quedan.length > 1) {
            final sig = <Atleta>[];
            for (int i = 0; i + 1 < quedan.length; i += 2) {
              final a = quedan[i], b = quedan[i + 1];
              final g = _gana(a, b, rng) ? a : b;
              _resultado(g, identical(g, a) ? b : a, antes: rng.nextInt(100) < 30);
              sig.add(g);
            }
            if (quedan.length.isOdd) sig.add(quedan.last);
            quedan = sig;
          }
          mejor = quedan.first;
          seSienta(o, cat, mejor.id, mejor.nombre, hoy, torneo: true);
          if (juegos) contar(SucesoDeDeporte(hoy, QuePaso.juegos, o.deporte, o.clave, cat, mejor.id, mejor.nombre));
        }
      }
    }
  }

  // ── EL AÑO ────────────────────────────────────────────────────────────────

  /// Un año más para todos: se crece, se baja, se deja y se sube de escalón.
  /// [intocables]: con quien has firmado un combate.
  List<Atleta> pasarAno({required int ano, required Random rng, required int Function() nuevoId, required Set<String> usados, Set<int> intocables = const {}}) {
    final List<Atleta> seVan = [];
    final int hoy = ano * 12;
    for (final d in Deporte.values) {
      final Disciplina x = disciplina(d);
      final l = gente[d];
      if (l == null) continue;
      for (final a in [...l]) {
        final int edad = a.edad(ano);
        if (edad < x.declive - 3) {
          a.nivel = min(a.techo.toDouble(), a.nivel + rng.nextDouble() * 2.4);
        } else if (edad > x.declive) {
          a.nivel -= rng.nextDouble() * (0.6 + (edad - x.declive) * 0.35);
        }
        // Los puntos vuelven poco a poco a lo que uno vale.
        a.puntos += (a.nivel * 10 - a.puntos) * 0.25;
        final int prob = edad >= x.declive + 9 ? 100 : edad > x.declive + 1 ? 10 + (edad - x.declive) * 6 + (a.racha < -2 ? 20 : 0) : (a.racha <= -5 ? 12 : 1);
        if (intocables.contains(a.id) || rng.nextInt(100) >= prob) continue;
        l.remove(a);
        seVan.add(a);
        final o = orgDeDeporte(a.org);
        if (o != null && trono(o.clave, a.cat)?.id == a.id) dejaElTrono(o, a.cat, hoy);
        if (a.nivel >= 86 && a.titulos > 0) contar(SucesoDeDeporte(hoy, QuePaso.loDeja, d, a.org, a.cat, a.id, a.nombre));
      }
      // Los escalones: el mejor de abajo sube a la plaza libre, o se la quita al
      // último. En las de casa y las de fuera se sube igual: así salen al mundo.
      _dejaLosCompartidos({for (final a in seVan) a.id}, hoy);
      final todas = orgsDe(d);
      final orgs = [for (final o in todas) if (!o.comparte) o]..sort((a, b) => b.nivel.index.compareTo(a.nivel.index));
      for (int cat = 0; cat < x.kilos.length; cat++) {
        for (int i = 0; i < orgs.length; i++) {
          final o = orgs[i];
          final abajo = [for (final y in orgs.skip(i + 1)) if (y.nivel.index < o.nivel.index) y];
          var aqui = ranking(o.clave, cat);
          // Quien no tiene escalón de abajo en este país, se va a competir al suyo.
          void baja(Atleta a, List<OrgDeporte> a_) {
            final OrgDeporte? y = a_.where((y) => cabe(y, a.pais)).firstOrNull;
            if (y != null) {
              a.org = y.clave;
              return;
            }
            l.remove(a);
            seVan.add(a);
            _dejaLosCompartidos({a.id}, hoy);
          }

          Atleta? candidato() => abajo.isEmpty
              ? null
              : ([for (final y in abajo) ...ranking(y.clave, cat).take(2)]..removeWhere((a) => intocables.contains(a.id) || !cabe(o, a.pais))
                    ..sort((a, b) => b.nivel.compareTo(a.nivel)))
                  .firstOrNull;
          while (aqui.length < o.plazas) {
            final c = candidato();
            if (c != null && c.nivel >= o.liston - 7) {
              _sube(c, o, hoy);
            } else {
              l.add(_nuevo(o, cat, ano, rng, nuevoId, usados, joven: true));
            }
            aqui = ranking(o.clave, cat);
          }
          final c = candidato();
          final peor = [for (final a in aqui) if (trono(o.clave, cat)?.id != a.id && !intocables.contains(a.id)) a]..sort((a, b) => a.nivel.compareTo(b.nivel));
          if (c != null && peor.isNotEmpty && c.nivel > peor.first.nivel + 2) {
            final OrgDeporte de = orgDeDeporte(c.org)!;
            _sube(c, o, hoy);
            baja(peor.first, [de, ...abajo]);
          }
          // De fuera y sin escalón de abajo, se queda: ya lo dejará.
          if (aqui.length > o.plazas + 3 && peor.isNotEmpty && abajo.any((y) => cabe(y, peor.first.pais))) {
            baja(peor.first, abajo);
          }
        }
        for (final o in todas) {
          if (trono(o.clave, cat) != null) continue;
          final r = ranking(o.clave, cat);
          if (r.length < 2) continue;
          final g = _gana(r[0], r[1], rng) ? r[0] : r[1];
          _resultado(g, identical(g, r[0]) ? r[1] : r[0]);
          seSienta(o, cat, g.id, g.nombre, hoy);
        }
      }
    }
    _cambia();
    return seVan;
  }

  void _sube(Atleta a, OrgDeporte o, int hoy) {
    final de = orgDeDeporte(a.org);
    if (de != null && trono(de.clave, a.cat)?.id == a.id) dejaElTrono(de, a.cat, hoy);
    a.org = o.clave;
  }

  /// Entra alguien con su número de siempre (viene de la jaula).
  /// [a] sube a competir con los de [o].
  void pasaA(Atleta a, OrgDeporte o, int hoy) {
    sale(a, hoy, sigue: true);
    a.org = o.clave;
    entra(a);
  }

  void entra(Atleta a) {
    gente.putIfAbsent(a.deporte, () => []).add(a);
    _cambia();
  }

  void sale(Atleta a, int hoy, {bool sigue = false}) {
    gente[a.deporte]?.remove(a);
    if (!sigue) _dejaLosCompartidos({a.id}, hoy);
    final o = orgDeDeporte(a.org);
    if (o != null && trono(o.clave, a.cat)?.id == a.id) dejaElTrono(o, a.cat, hoy);
    _cambia();
  }

  void renombrar(Map<String, String> cambios) {
    for (final a in todos) {
      a.nombre = cambios[a.nombre] ?? a.nombre;
    }
    for (final l in linaje.values) {
      for (final x in l) {
        x.nombre = cambios[x.nombre] ?? x.nombre;
      }
    }
    for (final s in sucesos) {
      s
        ..nombre = cambios[s.nombre] ?? s.nombre
        ..otro = cambios[s.otro] ?? s.otro;
    }
  }

  Map<String, dynamic> toJson() {
    final List<String> paises = [];
    final Map<String, int> puesto = {};
    int p(String x) => puesto[x] ??= (paises..add(x)).length - 1;

    return {
      'casa': paisDeCasa,
      'tanda': tanda,
      'g': {for (final e in gente.entries) e.key.name: [for (final a in e.value) a.toRow(p)]},
      'p': paises,
      't': {for (final e in tronos.entries) e.key: e.value.toRow()},
      'l': {for (final e in linaje.entries) e.key: [for (final x in e.value) x.toRow()]},
      's': [for (final s in sucesos) s.toRow()],
    };
  }

  static MundoDeDeportes fromJson(Object? raw) {
    if (raw is! Map) return MundoDeDeportes();
    final List<String> paises = [for (final x in (raw['p'] as List? ?? const [])) '$x'];
    Map<Object?, Object?> mapa(Object? x) => x is Map ? x : const {};
    return MundoDeDeportes(
      paisDeCasa: raw['casa'] as String? ?? 'España',
      tanda: (raw['tanda'] as num?)?.toInt() ?? 1,
      gente: {
        for (final e in mapa(raw['g']).entries)
          if (Deporte.de(e.key) case final Deporte d) d: [for (final x in (e.value as List? ?? const [])) ?Atleta.fromRow(x, d, paises)],
      },
      tronos: {for (final e in mapa(raw['t']).entries) '${e.key}': ?Trono.fromRow(e.value)},
      linaje: {for (final e in mapa(raw['l']).entries) '${e.key}': [for (final x in (e.value as List? ?? const [])) ?ExCampeon.fromRow(x)]},
      sucesos: [for (final x in (raw['s'] as List? ?? const [])) ?SucesoDeDeporte.fromRow(x)],
    );
  }
}
