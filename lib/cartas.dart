// Tus cartas. El jugador (diciembre de 2026): «una app en el móvil para ver tu
// colección, y que ganes cartas ganando peleas importantes y en los demás
// momentos de tu carrera».
//
//   · Se ganan viviendo: el debut, el primer nocaut, un cinturón, cada año que
//     pasa, y la del rival cuando le ganas a uno de los grandes.
//   · Una vez al mes, David (A Sobre Limpio) abre un directo entre semana y te
//     regala un sobre de tres, de la serie de ese año.
//   · En su tienda compras con dinero del juego la carta que estás viendo:
//     nada se compra a ciegas. Y tres repetidas se cambian por una que también
//     se ve antes.
//
// Cada carta guarda cómo era ese día: la media, el récord y con quién. Sin
// interfaz (test/cartas_test.dart); la app, en lib/cartas_screen.dart.
import 'dart:math';

import 'archivo.dart';
import 'deportes_de_la_partida.dart';
import 'azar.dart';
import 'disciplinas.dart';
import 'fight_engine.dart';
import 'fighter.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'negociacion.dart' show redondearDinero;
import 'random_events.dart' show enDolares;
import 'tu_gente.dart';
import 'ultima_pelea.dart';
import 'world_sim.dart' show ligaDeEtiqueta;

enum Rareza { comun, plata, oro, historica }

String nombreDeRareza(Rareza r) =>
    switch (r) { Rareza.comun => 'Común', Rareza.plata => 'Plata', Rareza.oro => 'Oro', Rareza.historica => 'Histórica' };

/// De cada cien cartas de un sobre. Se enseñan en la app tal cual.
const Map<Rareza, double> kDeCadaCien = {Rareza.comun: 70, Rareza.plata: 23, Rareza.oro: 6, Rareza.historica: 1};

/// Por qué tienes una carta. Las de serie salen de los sobres y la tienda.
enum MotivoDeCarta {
  debut, primeraVictoria, primerKo, primeraSumision, titulo, defensa, revancha, grande, racha, premio, ultima, ano, deporte, rival, serie
}

String tituloDeCarta(MotivoDeCarta m) => switch (m) {
      MotivoDeCarta.debut => 'Debut',
      MotivoDeCarta.primeraVictoria => 'Primera victoria',
      MotivoDeCarta.primerKo => 'Primer nocaut',
      MotivoDeCarta.primeraSumision => 'Primera sumisión',
      MotivoDeCarta.titulo => 'Campeón',
      MotivoDeCarta.defensa => 'Defensa del título',
      MotivoDeCarta.revancha => 'Revancha',
      MotivoDeCarta.grande => 'La gran noche',
      MotivoDeCarta.racha => 'En racha',
      MotivoDeCarta.premio => 'Premio de la noche',
      MotivoDeCarta.ultima => 'La última',
      MotivoDeCarta.ano => 'Tu año',
      MotivoDeCarta.deporte => 'Campeón en otro deporte',
      MotivoDeCarta.rival => 'Rival vencido',
      MotivoDeCarta.serie => 'Serie del año',
    };

class Carta {
  /// La persona (`Fighter.id`) y cómo se llamaba, por si ya no está.
  final int de;
  final String nombre;
  final MotivoDeCarta motivo;
  final Rareza rareza;

  /// El mes: año * 12 + mes - 1.
  final int cuando;

  /// Cómo estaba ese día.
  final int media;
  final String record;

  /// Contra quién fue, o la promotora o el deporte.
  final String dato;
  int veces;

  /// Todavía no la has mirado.
  bool nueva;

  Carta(this.de, this.nombre, this.motivo, this.rareza, this.cuando, this.media, this.record, this.dato,
      {this.veces = 1, this.nueva = true});

  int get ano => cuando ~/ 12;

  bool esIgual(Carta o) => o.de == de && o.motivo == motivo && o.dato == dato && o.ano == ano && o.rareza == rareza;

  List<Object> toRow() =>
      [de, nombre, motivo.name, rareza.index, cuando, media, record, dato, veces, if (nueva) 1];

  static Carta? fromRow(Object? r) {
    if (r is! List || r.length < 9) return null;
    final MotivoDeCarta? m = MotivoDeCarta.values.where((x) => x.name == r[2]).firstOrNull;
    if (m == null) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Carta(n(0), '${r[1]}', m, Rareza.values[n(3).clamp(0, Rareza.values.length - 1)], n(4), n(5), '${r[6]}', '${r[7]}',
        veces: max(1, n(8)), nueva: r.length > 9);
  }
}

/// Un grupo que completar.
enum Coleccion { tuCamino, losQueCayeron, tuCinturon, tusAnos, laSerie, oro }

class EstadoDeColeccion {
  final Coleccion cual;
  final String nombre, que;
  final int llevas, hacen, dinero, seguidores;
  final bool cobrada;
  const EstadoDeColeccion(this.cual, this.nombre, this.que, this.llevas, this.hacen, this.dinero, this.seguidores, this.cobrada);
  bool get completa => llevas >= hacen;
}

class Cartas {
  final List<Carta> todas;

  /// Las dieciocho de este año, iguales todo el año.
  final List<Carta> serie;
  int anoDeLaSerie;

  /// El mes del último sobre abierto y las que ya compraste de la tienda.
  int ultimoSobre;
  int mesDeLaTienda;
  final Set<int> vendidas;
  final Set<String> cobradas;

  Cartas({List<Carta>? todas, List<Carta>? serie, this.anoDeLaSerie = 0, this.ultimoSobre = 0, this.mesDeLaTienda = 0,
      Set<int>? vendidas, Set<String>? cobradas})
      : todas = todas ?? [],
        serie = serie ?? [],
        vendidas = vendidas ?? {},
        cobradas = cobradas ?? {};

  int get nuevas => todas.where((c) => c.nueva).length;
  bool get vacia => todas.isEmpty && ultimoSobre == 0;

  Map<String, dynamic> toJson() => {
        'c': [for (final c in todas) c.toRow()],
        if (serie.isNotEmpty) 's': [for (final c in serie) c.toRow()],
        'a': anoDeLaSerie,
        'u': ultimoSobre,
        't': mesDeLaTienda,
        if (vendidas.isNotEmpty) 'v': vendidas.toList(),
        if (cobradas.isNotEmpty) 'p': cobradas.toList(),
      };

  static Cartas fromJson(Object? raw) {
    if (raw is! Map) return Cartas();
    List<Carta> l(Object? x) => [if (x is List) for (final r in x) ?Carta.fromRow(r)];
    int n(Object? x) => (x as num?)?.toInt() ?? 0;
    return Cartas(
      todas: l(raw['c']),
      serie: l(raw['s']),
      anoDeLaSerie: n(raw['a']),
      ultimoSobre: n(raw['u']),
      mesDeLaTienda: n(raw['t']),
      vendidas: {if (raw['v'] is List) for (final x in raw['v'] as List) n(x)},
      cobradas: {if (raw['p'] is List) for (final x in raw['p'] as List) '$x'},
    );
  }
}

/// Distintas que caben: una carrera entera, con sus sobres, no llega.
const int kTopeDeCartas = 500;
const int kCartasPorSobre = 3;
const int kRepetidasPorUna = 3;

extension TusCartas on Manager {
  Carta _carta(Fighter f, MotivoDeCarta m, Rareza r, [String dato = '']) =>
      Carta(idDe(f), f.name, m, r, mesDeHoy, f.mediaGeneral, '${f.wins}-${f.losses}-${f.draws}', dato);

  /// El nombre de hoy, si le han cambiado el nombre a alguien.
  String nombreEnLaCarta(Carta c) {
    final String n = nombreDeId(c.de);
    return n.isEmpty ? c.nombre : n;
  }

  /// Entra en la colección. Devuelve la que queda (una repetida suma a la suya).
  Carta guardarCarta(Carta c) {
    final Carta? ya = cartas.todas.where(c.esIgual).firstOrNull;
    if (ya != null) {
      ya
        ..veces += 1
        ..nueva = true;
      return ya;
    }
    cartas.todas.insert(0, c);
    if (cartas.todas.length > kTopeDeCartas) {
      final int i = cartas.todas.lastIndexWhere((x) => x.motivo == MotivoDeCarta.serie && x.rareza == Rareza.comun);
      cartas.todas.removeAt(i < 0 ? cartas.todas.length - 1 : i);
    }
    return c;
  }

  // ── Las que ganas ─────────────────────────────────────────────────────────

  /// Lo que deja una pelea: una tuya como mucho, y la del rival si era de los
  /// grandes. [rangoRival] y [titulo], como estaban al empezar.
  List<Carta> cartasDeLaPelea(FightEngine e, Fighter rival,
      {required bool gano, required int rangoRival, required bool titulo, required bool ganoElCinturon, required bool defendio, String bono = ''}) {
    final Fighter f = currentFighter;
    final List<FightRecord> h = f.history;
    final Iterable<FightRecord> ganadas = h.where((r) => r.result == 'W');
    final List<Carta> l = [];
    final String el = rival.name;
    final bool grande = titulo || rangoRival <= 5 || calorCon(el) >= 50;
    final (MotivoDeCarta, Rareza, String)? mia = !gano
        ? (f.proFights <= 1 ? (MotivoDeCarta.debut, Rareza.comun, el) : null)
        : ganoElCinturon
            ? (MotivoDeCarta.titulo, currentLeague?.acronym == 'UFA' ? Rareza.historica : Rareza.oro, currentLeague?.siglas ?? el)
            : ultimaPelea?.estado == EstadoDeLaUltima.decidir
                ? (MotivoDeCarta.ultima, Rareza.historica, el)
                : defendio
                    ? (MotivoDeCarta.defensa, Rareza.oro, el)
                    : f.proFights <= 1
                        ? (MotivoDeCarta.debut, Rareza.plata, el)
                        : ganadas.length == 1
                            ? (MotivoDeCarta.primeraVictoria, Rareza.plata, el)
                            : h.skip(1).where((r) => r.opponentName == el).firstOrNull?.result == 'L'
                                ? (MotivoDeCarta.revancha, Rareza.oro, el)
                                : isKoMethod(e.winMethod) && ganadas.where((r) => isKoMethod(r.method)).length == 1
                                    ? (MotivoDeCarta.primerKo, Rareza.plata, el)
                                    : e.winMethod.toUpperCase().contains('SUB') &&
                                            ganadas.where((r) => r.method.toUpperCase().contains('SUB')).length == 1
                                        ? (MotivoDeCarta.primeraSumision, Rareza.plata, el)
                                        : grande
                                            ? (MotivoDeCarta.grande, rangoRival <= 2 ? Rareza.oro : Rareza.plata, el)
                                            : f.winStreak > 0 && f.winStreak % 5 == 0
                                                ? (MotivoDeCarta.racha, f.winStreak >= 10 ? Rareza.oro : Rareza.plata, '${f.winStreak}')
                                                : bono.isNotEmpty
                                                    ? (MotivoDeCarta.premio, Rareza.plata, el)
                                                    : null;
    if (mia != null) l.add(guardarCarta(_carta(f, mia.$1, mia.$2, mia.$3)));
    if (gano && grande) {
      l.add(guardarCarta(_carta(rival, MotivoDeCarta.rival,
          rangoRival == 0 ? Rareza.historica : rangoRival <= 2 ? Rareza.oro : Rareza.plata, f.name)));
    }
    return l;
  }

  /// Las de una noche en otro deporte, con la media y el récord de allí. El
  /// primer título ya lo cuenta [cartaDelHecho]; aquí, lo demás.
  List<Carta> cartasDeLaNocheDeDeporte(Deporte d, String rival,
      {required bool gano, required bool defendio, required bool titulo, required bool antesDelFinal}) {
    final Fighter f = currentFighter;
    final x = fichaDe(d);
    Carta mia(MotivoDeCarta m, Rareza r, String dato) =>
        Carta(idDe(f), f.name, m, r, mesDeHoy, nivelEn(d).round(), '${x.v}-${x.d}-${x.e}', dato);
    final Carta? suya = !gano
        ? (x.v + x.d + x.e <= 1 ? mia(MotivoDeCarta.debut, Rareza.comun, rival) : null)
        : defendio
            ? mia(MotivoDeCarta.defensa, Rareza.oro, rival)
            : x.v == 1
                ? mia(MotivoDeCarta.primeraVictoria, Rareza.plata, rival)
                : antesDelFinal && x.antes == 1
                    ? mia(MotivoDeCarta.primerKo, Rareza.plata, rival)
                    : x.v % 5 == 0
                        ? mia(MotivoDeCarta.racha, x.v >= 10 ? Rareza.oro : Rareza.plata, '${x.v}')
                        : null;
    return [
      if (suya != null) guardarCarta(suya),
      // La del rival, si lo que había en juego era un título. Su número va en
      // negativo: los de los otros deportes no son los de la jaula.
      if (gano && titulo)
        guardarCarta(Carta(-1 - rival.hashCode.abs(), rival, MotivoDeCarta.rival, Rareza.oro, mesDeHoy, nivelEn(d).round(), '', f.name)),
    ];
  }

  /// Un título en otro deporte: lo cuenta el archivo (lib/memoria.dart).
  void cartaDelHecho(Hecho h) {
    if (h.tipo != TipoDeHecho.vida || h.datos['que'] != 'tituloDeporte' || h.quien.firstOrNull != idDe(currentFighter)) return;
    final OrgDeporte? o = orgDeDeporte('${h.datos['o']}');
    guardarCarta(_carta(currentFighter, MotivoDeCarta.deporte, h.importancia >= 5 ? Rareza.historica : Rareza.oro, o?.nombre ?? ''));
  }

  /// Una partida de antes de las cartas: las de lo ya vivido salen de tu
  /// historial, con la media y el récord que tenías cada noche.
  void cartasDeAntes() {
    final Fighter f = currentFighter;
    if (!isProfessional || entrenando || !cartas.vacia || f.history.isEmpty) return;
    final List<FightRecord> h = [for (final r in f.history.reversed) if (r.result != 'NC') r];
    final int yo = idDe(f);
    // Lo que no está apuntado ya lo llevaba al empezar.
    int g = max(0, f.wins - h.where((r) => r.result == 'W').length), p = max(0, f.losses - h.where((r) => r.result == 'L').length);
    int e = max(0, f.draws - h.where((r) => r.result == 'D').length);
    final bool desdeCero = g + p + e == 0;
    bool campeon = false;
    final Set<MotivoDeCarta> ya = {};
    for (final (int i, FightRecord r) in h.indexed) {
      final bool gana = r.result == 'W';
      gana ? g++ : r.result == 'L' ? p++ : e++;
      final MotivoDeCarta? m = i == 0 && desdeCero
          ? MotivoDeCarta.debut
          : !gana
              ? null
              : r.porTitulo
                  ? (campeon ? MotivoDeCarta.defensa : MotivoDeCarta.titulo)
                  : isKoMethod(r.method) && !ya.contains(MotivoDeCarta.primerKo)
                      ? MotivoDeCarta.primerKo
                      : r.method.toUpperCase().contains('SUB') && !ya.contains(MotivoDeCarta.primeraSumision)
                          ? MotivoDeCarta.primeraSumision
                          : null;
      if (r.porTitulo) campeon = gana || (campeon && r.result != 'L');
      if (m == null) continue;
      ya.add(m);
      final Rareza rara = m == MotivoDeCarta.titulo || m == MotivoDeCarta.defensa ? Rareza.oro : gana ? Rareza.plata : Rareza.comun;
      guardarCarta(Carta(yo, f.name, m, rara, (r.ano > 0 ? r.ano : year) * 12 + (r.mes > 0 ? r.mes - 1 : 0), r.media > 0 ? r.media : f.mediaGeneral,
          '$g-$p-$e', m == MotivoDeCarta.titulo ? r.leagueName : r.opponentName, nueva: false));
    }
  }

  /// La tuya del año que se cierra: dice cómo te ha ido.
  void _laDelAno(int ano) {
    if (isRetired) return;
    final Fighter f = currentFighter;
    final List<FightRecord> suyas = [for (final r in f.history) if (r.ano == ano && r.result != 'NC') r];
    if (suyas.isEmpty) return;
    final int g = suyas.where((r) => r.result == 'W').length, p = suyas.where((r) => r.result == 'L').length;
    final Rareza r = f.rank == 0
        ? Rareza.historica
        : g >= 3 && p == 0
            ? Rareza.oro
            : g > p
                ? Rareza.plata
                : Rareza.comun;
    cartas.todas.removeWhere((c) => c.motivo == MotivoDeCarta.ano && c.dato == '$ano');
    guardarCarta(_carta(f, MotivoDeCarta.ano, r, '$ano'));
  }

  // ── La serie del año ──────────────────────────────────────────────────────

  /// Dieciocho: campeones, gente del ranking y jóvenes. Y tú, si estás.
  void _hacerLaSerie() {
    if (cartas.anoDeLaSerie == year) return;
    final Random r = Random(year * 131 + tuId);
    final List<Fighter> todos = [
      for (final f in mundo)
        if (f.rank <= 10 && ligaDeEtiqueta(f.leagueTag) != null) f,
    ];
    final int Function(Fighter) prestigio = () {
      final Map<String, int> p = {for (final l in availableLeagues) l.acronym: l.prestige};
      return (Fighter f) => p[ligaDeEtiqueta(f.leagueTag)] ?? 0;
    }();
    final Set<String> ya = {};
    List<Fighter> saca(int n, bool Function(Fighter) vale) {
      final List<Fighter> l = [for (final f in todos) if (!ya.contains(f.name) && vale(f)) f]..shuffle(r);
      l.sort((a, b) => prestigio(b).compareTo(prestigio(a)));
      // Entre los de las promotoras más grandes, al azar: que cada año cambie.
      final List<Fighter> s = (l.take(n * 4).toList()..shuffle(r)).take(n).toList();
      ya.addAll(s.map((f) => f.name));
      return s;
    }

    final String el = '$year';
    final List<Fighter> van = [
      ...saca(5, (f) => f.rank == 0),
      ...saca(5, (f) => f.rank <= 6),
      ...saca(8, (f) => f.age <= 28),
    ]..sort((a, b) => b.mediaGeneral.compareTo(a.mediaGeneral));
    Rareza de(int i) => i == 0 ? Rareza.historica : i < 5 ? Rareza.oro : i < 10 ? Rareza.plata : Rareza.comun;
    cartas
      ..anoDeLaSerie = year
      ..serie.clear()
      ..serie.addAll([for (final (int i, Fighter f) in van.indexed) _carta(f, MotivoDeCarta.serie, de(i), el)]);
    if (isProfessional && !isRetired && cartas.serie.isNotEmpty) {
      final int rk = currentFighter.rank;
      final Rareza mia = rk == 0 ? Rareza.oro : rk <= 10 ? Rareza.plata : Rareza.comun;
      final int i = cartas.serie.lastIndexWhere((c) => c.rareza == mia);
      if (i >= 0) cartas.serie[i] = _carta(currentFighter, MotivoDeCarta.serie, mia, el);
    }
  }

  Carta _copia(Carta c) => Carta(c.de, c.nombre, c.motivo, c.rareza, c.cuando, c.media, c.record, c.dato);

  /// Cada mes: la serie nueva en enero, la tuya del año y el aviso del directo.
  void mesDeLasCartas({required bool cambiaElAno}) {
    if (cambiaElAno) _laDelAno(year - 1);
    if (haySobre && (cartas.ultimoSobre > 0 || cartas.todas.isNotEmpty)) {
      alBuzon('A Sobre Limpio', 'Esta semana hay directo de cartas. Tienes un sobre guardado.', tipo: 'cartas');
    }
  }

  // ── El directo, la tienda y los cambios ───────────────────────────────────

  bool get haySobre => cartas.ultimoSobre != mesDeHoy;

  List<Carta> abrirElSobre() {
    if (!haySobre) return const [];
    _hacerLaSerie();
    if (cartas.serie.isEmpty) return const [];
    cartas.ultimoSobre = mesDeHoy;
    final Random r = nuevoAzar();
    final List<Carta> l = [];
    for (int i = 0; i < kCartasPorSobre; i++) {
      double d = r.nextDouble() * 100;
      Rareza sale = Rareza.comun;
      for (final e in kDeCadaCien.entries) {
        sale = e.key;
        if ((d -= e.value) < 0) break;
      }
      // En el mismo sobre, tres distintas; la rareza no cambia.
      final List<Carta> todas = [for (final c in cartas.serie) if (c.rareza == sale) c];
      final List<Carta> otras = [for (final c in todas) if (!l.any(c.esIgual)) c];
      final List<Carta> suyas = otras.isNotEmpty ? otras : (todas.isNotEmpty ? todas : cartas.serie);
      final Carta c = suyas[r.nextInt(suyas.length)];
      l.add(guardarCarta(_copia(c)));
    }
    return l;
  }

  bool _laTengo(Carta c) => cartas.todas.any(c.esIgual);
  bool tengoLaCarta(Carta c) => _laTengo(c);

  int precioDeCarta(Carta c) => redondearDinero(switch (c.rareza) {
        Rareza.comun => 300,
        Rareza.plata => 1500,
        Rareza.oro => 9000,
        Rareza.historica => 40000,
      } *
      (0.7 + c.media / 200));

  /// Las cuatro que tiene David este mes. Se ven: eso es lo que compras.
  List<(int, Carta)> get laTienda {
    _hacerLaSerie();
    if (cartas.mesDeLaTienda != mesDeHoy) {
      cartas
        ..mesDeLaTienda = mesDeHoy
        ..vendidas.clear();
    }
    final List<int> i = [for (int k = 0; k < cartas.serie.length; k++) k]..shuffle(Random(mesDeHoy * 31 + tuId));
    return [for (final k in i.take(4)) (k, cartas.serie[k])];
  }

  String? comprarCarta(int cual) {
    final Carta? c = cual < 0 || cual >= cartas.serie.length ? null : cartas.serie[cual];
    if (c == null || cartas.vendidas.contains(cual)) return null;
    final int precio = precioDeCarta(c);
    if (money < precio) return 'No te llega: cuesta ${enDolares(precio)}.';
    apuntar('Cartas', -precio);
    cartas.vendidas.add(cual);
    guardarCarta(_copia(c));
    return 'Ya es tuya.';
  }

  /// Las que te sobran de esa clase.
  int repetidasDe(Rareza r) => cartas.todas.where((c) => c.rareza == r).fold(0, (n, c) => n + c.veces - 1);

  /// La que te da David por tres repetidas de [r]: una más rara, a la vista.
  Carta? laDelCambio(Rareza r) {
    if (r == Rareza.historica) return null;
    _hacerLaSerie();
    final List<Carta> l = [for (final c in cartas.serie) if (c.rareza.index == r.index + 1) c];
    if (l.isEmpty) return null;
    return l.where((c) => !_laTengo(c)).firstOrNull ?? l[mesDeHoy % l.length];
  }

  Carta? cambiarRepetidas(Rareza r) {
    final Carta? da = laDelCambio(r);
    if (da == null || repetidasDe(r) < kRepetidasPorUna) return null;
    int faltan = kRepetidasPorUna;
    for (final c in cartas.todas) {
      if (c.rareza != r) continue;
      final int quita = min(faltan, c.veces - 1);
      c.veces -= quita;
      if ((faltan -= quita) == 0) break;
    }
    return guardarCarta(_copia(da));
  }

  // ── Las colecciones ───────────────────────────────────────────────────────

  List<EstadoDeColeccion> get colecciones {
    _hacerLaSerie();
    final Set<MotivoDeCarta> hay = {for (final c in cartas.todas) c.motivo};
    int n(MotivoDeCarta m) => cartas.todas.where((c) => c.motivo == m).length;
    const camino = [MotivoDeCarta.debut, MotivoDeCarta.primerKo, MotivoDeCarta.primeraSumision, MotivoDeCarta.titulo];
    EstadoDeColeccion una(Coleccion c, String nombre, String que, int llevas, int hacen, int dinero, int seguidores) {
      return EstadoDeColeccion(c, nombre, que, min(llevas, hacen), hacen, dinero, seguidores, cartas.cobradas.contains(_deCual(c)));
    }

    return [
      una(Coleccion.tuCamino, 'Tu camino', 'El debut, el primer nocaut, la primera sumisión y un cinturón.',
          camino.where(hay.contains).length, camino.length, 5000, 1500),
      una(Coleccion.losQueCayeron, 'Los que cayeron', 'Cinco rivales de los grandes a los que hayas ganado.', n(MotivoDeCarta.rival), 5, 4000, 1000),
      una(Coleccion.tuCinturon, 'Tu cinturón', 'Tres defensas del título.', n(MotivoDeCarta.defensa), 3, 8000, 2500),
      una(Coleccion.tusAnos, 'Tus años', 'Tu carta de cinco años distintos.', n(MotivoDeCarta.ano), 5, 3000, 800),
      una(Coleccion.laSerie, 'La serie de $year', 'Las dieciocho de este año.', cartas.serie.where(_laTengo).length, max(1, cartas.serie.length), 15000, 3000),
      una(Coleccion.oro, 'La vitrina de oro', 'Diez cartas de oro o históricas.',
          cartas.todas.where((c) => c.rareza.index >= Rareza.oro.index).length, 10, 10000, 2000),
    ];
  }

  String _deCual(Coleccion c) => c == Coleccion.laSerie ? '${c.name}.$year' : c.name;

  void cobrarColeccion(EstadoDeColeccion e) {
    if (!e.completa || !cartas.cobradas.add(_deCual(e.cual))) return;
    apuntar('Cartas', e.dinero);
    if (!isRetired) currentFighter.gainFollowers(e.seguidores);
  }
}
