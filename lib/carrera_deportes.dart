// Tu carrera en los otros deportes: un récord por cada uno, combate a combate,
// lo que te has hecho a sus reglas, los títulos y con quién estás hablando para
// competir. Va por número de persona: si entrenas a otro, el suyo es el suyo y
// el tuyo sigue donde lo dejaste.
//
// Sin interfaz (test/deportes_partida_test.dart). Lo que pasa en la partida, en
// lib/deportes_de_la_partida.dart.
import 'dart:math';

import 'azar.dart';
import 'casas.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'universo.dart';

enum Salio { gana, pierde, empata, nulo }

class CombateDeporte {
  final int cuando;

  /// La clave de quien lo organizó ('' si fue una llamada suelta).
  final String org;
  final int cat, rivalId;
  String rival;
  final Salio salio;

  /// "KO", "Decisión unánime", "un uchi-mata", "7-2".
  final String como;
  final int asalto;
  final bool antes;

  /// Con un título en juego.
  final bool titulo;

  /// La ronda del torneo ("Final"), o ''.
  final String ronda;
  final int cobro;
  final String donde;

  CombateDeporte({
    required this.cuando, this.org = '', this.cat = 0, this.rivalId = 0, required this.rival, required this.salio, this.como = '',
    this.asalto = 0, this.antes = false, this.titulo = false, this.ronda = '', this.cobro = 0, this.donde = '',
  });

  List<Object> toRow() => [cuando, org, cat, rivalId, rival, salio.index, como, asalto, antes ? 1 : 0, titulo ? 1 : 0, ronda, cobro, donde];

  static CombateDeporte? fromRow(Object? r) {
    if (r is! List || r.length < 13) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return CombateDeporte(cuando: n(0), org: '${r[1]}', cat: n(2), rivalId: n(3), rival: '${r[4]}', salio: Salio.values[n(5).clamp(0, 3)], como: '${r[6]}',
        asalto: n(7), antes: n(8) == 1, titulo: n(9) == 1, ronda: '${r[10]}', cobro: n(11), donde: '${r[12]}');
  }
}

/// Un cinturón o un oro.
class TituloDeporte {
  final String org;
  final int cat, desde;

  /// 0, sigue siendo tuyo. En un torneo, el oro es de aquel día y ya está.
  int hasta;
  int defensas;
  final bool torneo;

  /// 1 oro, 2 plata, 3 bronce (en las veladas, 1).
  final int puesto;

  /// Fue en los Juegos.
  final bool juegos;
  TituloDeporte(this.org, this.cat, this.desde, {this.hasta = 0, this.defensas = 0, this.torneo = false, this.puesto = 1, this.juegos = false});

  bool get puesto1 => puesto == 1;
  List<int> toRow() => [cat, desde, hasta, defensas, torneo ? 1 : 0, puesto, juegos ? 1 : 0];
  static TituloDeporte? fromRow(Object? r) {
    if (r is! List || r.length < 8) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return TituloDeporte('${r[0]}', n(1), n(2), hasta: n(3), defensas: n(4), torneo: n(5) == 1, puesto: n(6), juegos: n(7) == 1);
  }
}

class ContratoDeporte {
  final String org;
  int quedan;
  int bolsa, prima;

  /// Mientras dure, no puedes competir en este deporte con otros.
  final bool exclusiva;

  /// Hasta cuándo hay que cumplirlo (mes), y desde cuándo corre.
  int hasta;
  final int desde;

  /// Qué clase de papel es (lib/casas.dart).
  final TipoDeContrato tipo;
  ContratoDeporte(this.org, {required this.quedan, required this.bolsa, this.prima = 0, this.exclusiva = false, required this.hasta, this.tipo = TipoDeContrato.serie, this.desde = 0});
  List<Object> toRow() => [org, quedan, bolsa, prima, exclusiva ? 1 : 0, hasta, tipo.name, desde];
  static ContratoDeporte? fromRow(Object? r) {
    if (r is! List || r.length < 6) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return ContratoDeporte('${r[0]}', quedan: n(1), bolsa: n(2), prima: n(3), exclusiva: n(4) == 1, hasta: n(5),
        tipo: r.length > 7 ? TipoDeContrato.values.where((t) => t.name == r[6]).firstOrNull ?? TipoDeContrato.serie : TipoDeContrato.serie, desde: r.length > 7 ? n(7) : 0);
  }
}

class FichaDeporte {
  final Deporte deporte;

  /// Lo hecho que estás a sus reglas (0-100), y lo más que llegaste a estar.
  double hecho, cima;

  /// Cuándo empezaste (mes). 0, nunca.
  int desde;

  /// Media tarde, media semana o todo (0-3).
  int dedicas;

  /// Lo que has subido en la jaula por entrenar esto, este año.
  int subidas, anoDeSubidas;

  /// Peleas de antes de que se llevara la cuenta una a una.
  int vAntes, dAntes, eAntes;
  double puntos;
  final List<CombateDeporte> combates;
  final List<TituloDeporte> titulos;
  ContratoDeporte? contrato;

  /// Lo dejaste (mes); 0, no. Se puede volver.
  int dejado;

  /// 0, tu entrenador se apaña; 1, el maestro del barrio; 2, alguien de nombre.
  int maestro;

  FichaDeporte(this.deporte, {
    this.hecho = 0, this.cima = 0, this.desde = 0, this.dedicas = 0, this.subidas = 0, this.anoDeSubidas = 0, this.vAntes = 0, this.dAntes = 0,
    this.eAntes = 0, this.puntos = 0, List<CombateDeporte>? combates, List<TituloDeporte>? titulos, this.contrato, this.dejado = 0, this.maestro = 0,
  })  : combates = combates ?? [],
        titulos = titulos ?? [];

  int _n(Salio s) => combates.where((c) => c.salio == s).length;
  int get v => vAntes + _n(Salio.gana);
  int get d => dAntes + _n(Salio.pierde);
  int get e => eAntes + _n(Salio.empata);
  int get total => v + d + e;
  int get antes => combates.where((c) => c.salio == Salio.gana && c.antes).length;
  String get record => '$v-$d${e > 0 ? '-$e' : ''}';
  bool get vacia => total == 0 && desde == 0 && titulos.isEmpty;
  bool get campeon => titulos.any((t) => !t.torneo && t.hasta == 0);

  /// Los últimos seguidos: positivos si ganas, negativos si pierdes.
  int get racha {
    int n = 0;
    for (final c in combates.reversed) {
      final int x = c.salio == Salio.gana ? 1 : c.salio == Salio.pierde ? -1 : 0;
      if (x == 0 || (n != 0 && n.sign != x)) break;
      n += x;
    }
    return n;
  }

  void aprende(double n) {
    // Lo que ya supiste vuelve antes.
    if (hecho < cima - 1) n *= 1.8;
    hecho = (hecho + n * (1 - hecho / 125)).clamp(0, 100);
    cima = max(cima, hecho);
  }

  Map<String, dynamic> toJson() => {
        'h': (hecho * 10).round(), 'c': (cima * 10).round(), 'd': desde, 'n': dedicas, 's': [subidas, anoDeSubidas], 'a': [vAntes, dAntes, eAntes],
        'p': puntos.round(), 'x': [for (final c in combates) c.toRow()], 't': [for (final t in titulos) [t.org, ...t.toRow()]],
        if (contrato != null) 'k': contrato!.toRow(), if (dejado > 0) 'j': dejado, if (maestro > 0) 'm': maestro,
      };

  static FichaDeporte fromJson(Deporte d, Object? raw) {
    if (raw is! Map) return FichaDeporte(d);
    int n(Object? x) => (x as num?)?.toInt() ?? 0;
    final List a = raw['a'] as List? ?? const [0, 0, 0], s = raw['s'] as List? ?? const [0, 0];
    return FichaDeporte(d, hecho: n(raw['h']) / 10, cima: n(raw['c']) / 10, desde: n(raw['d']), dedicas: n(raw['n']).clamp(0, 3), subidas: n(s.firstOrNull),
        anoDeSubidas: n(s.elementAtOrNull(1)), vAntes: n(a.elementAtOrNull(0)), dAntes: n(a.elementAtOrNull(1)), eAntes: n(a.elementAtOrNull(2)),
        puntos: n(raw['p']).toDouble(), combates: [for (final x in (raw['x'] as List? ?? const [])) ?CombateDeporte.fromRow(x)],
        titulos: [for (final x in (raw['t'] as List? ?? const [])) ?TituloDeporte.fromRow(x)], contrato: ContratoDeporte.fromRow(raw['k']), dejado: n(raw['j']), maestro: n(raw['m']));
  }
}

// ── HABLAR CON ELLOS ────────────────────────────────────────────────────────

enum Via {
  tu('Por tu cuenta', 'Escribes tú. Tardan, y a veces no contestan.'),
  contacto('Un contacto', 'Alguien que conoces de allí habla por ti.'),
  representante('Tu representante', 'Va más rápido. Se queda lo suyo.'),
  ellos('Te llaman ellos', ''),
  casa('Tu promotora', '');

  const Via(this.titulo, this.texto);
  final String titulo, texto;
}

enum EstadoDeSolicitud {
  enviada('Sin respuesta todavía'),
  prueba('Quieren verte antes'),
  propuesta('Propuesta sobre la mesa'),
  negociando('Negociando'),
  firmada('Firmada'),
  rechazada('Han dicho que no'),
  abandonada('Lo dejaste tú'),
  caducada('Se cansaron de esperar');

  const EstadoDeSolicitud(this.titulo);
  final String titulo;
  bool get abierta => index <= negociando.index;
}

/// Por qué no. Lo que ellos dirían; nunca un número tuyo.
enum PorQueNo {
  verde('Dicen que aún no sabes competir a sus reglas.'),
  nombre('No venden entradas con tu nombre. Todavía.'),
  edad('Buscan a alguien con más años por delante.'),
  hueco('No tienen sitio en tu categoría.'),
  escalon('Hay que venir de ganar en {0}.'),
  permiso('Tu promotora no te deja.'),
  exclusiva('Tienes contrato en este deporte con otros.'),
  racha('Vienes de perder. Que ganes algo y habláis.'),
  silencio('No han contestado.'),
  pais('Los de tu país van por delante, o no hay plaza.'),
  bienal('El próximo es dentro de dos años. Vuelve a escribir cuando se acerque.');

  const PorQueNo(this.texto);
  final String texto;
}

enum Pide {
  dinero('Más dinero'),
  tiempo('Más tiempo para prepararlo'),
  rival('Otro rival para empezar'),
  uno('Firmar solo uno');

  const Pide(this.titulo);
  final String titulo;
}

class PropuestaDeporte {
  int rivalId;
  String rival;
  int bolsa, prima;

  /// Avances hasta el día.
  int dentroDe;
  int combates;
  bool exclusiva;
  bool titulo;

  /// Lo que se firma, si es de tu promotora (lib/tu_casa.dart).
  TipoDeContrato tipo;
  PropuestaDeporte({this.rivalId = 0, this.rival = '', required this.bolsa, this.prima = 0, required this.dentroDe, this.combates = 1, this.exclusiva = false, this.titulo = false, this.tipo = TipoDeContrato.serie});
  List<Object> toRow() => [rivalId, rival, bolsa, prima, dentroDe, combates, exclusiva ? 1 : 0, titulo ? 1 : 0, tipo.name];
  static PropuestaDeporte? fromRow(Object? r) {
    if (r is! List || r.length < 8) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return PropuestaDeporte(rivalId: n(0), rival: '${r[1]}', bolsa: n(2), prima: n(3), dentroDe: n(4), combates: max(1, n(5)), exclusiva: n(6) == 1, titulo: n(7) == 1,
        tipo: r.length > 8 ? TipoDeContrato.values.where((t) => t.name == r[8]).firstOrNull ?? TipoDeContrato.serie : TipoDeContrato.serie);
  }
}

class Solicitud {
  final int id;
  final String org;
  final Via via;

  /// Avances absolutos: cuándo la mandaste y cuándo se mueve sola.
  final int desde;
  int responde;
  EstadoDeSolicitud estado;
  PorQueNo? porque;
  PropuestaDeporte? propuesta;

  /// Las ganas que tienen de ti (0-100) y la paciencia que les queda.
  int interes, paciencia;
  final Set<Pide> pedido;

  /// Lo último que te han dicho.
  String dicen;

  /// Lo que le pediste a tu promotora y lo que ha contestado. Sin ello, es una
  /// conversación con otra casa.
  final PideALaCasa? pide;
  DicenEnLaCasa? dice;
  Solicitud(this.id, this.org, this.via, this.desde, {required this.responde, this.estado = EstadoDeSolicitud.enviada, this.porque, this.propuesta, this.interes = 50, this.paciencia = 3, Set<Pide>? pedido, this.dicen = '', this.pide, this.dice})
      : pedido = pedido ?? {};

  List<Object?> toRow() => [id, org, via.name, desde, responde, estado.name, porque?.name, propuesta?.toRow(), interes, paciencia, [for (final p in pedido) p.name], dicen, if (pide != null) ...[pide!.name, dice?.name]];
  static Solicitud? fromRow(Object? r) {
    if (r is! List || r.length < 12 || orgDeDeporte('${r[1]}') == null) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Solicitud(n(0), '${r[1]}', Via.values.where((v) => v.name == r[2]).firstOrNull ?? Via.tu, n(3), responde: n(4),
        estado: EstadoDeSolicitud.values.where((v) => v.name == r[5]).firstOrNull ?? EstadoDeSolicitud.abandonada,
        porque: PorQueNo.values.where((v) => v.name == r[6]).firstOrNull, propuesta: PropuestaDeporte.fromRow(r[7]), interes: n(8), paciencia: n(9),
        pedido: {for (final x in (r[10] as List? ?? const [])) ?Pide.values.where((p) => p.name == x).firstOrNull}, dicen: '${r[11]}',
        pide: r.length > 12 ? PideALaCasa.values.where((p) => p.name == r[12]).firstOrNull : null, dice: r.length > 13 ? DicenEnLaCasa.values.where((d) => d.name == r[13]).firstOrNull : null);
  }
}

class LosDeportes {
  final Map<int, Map<Deporte, FichaDeporte>> fichas;
  final List<Solicitud> solicitudes;
  int siguiente;

  /// De aquí sale lo que se te da cada deporte: en cada partida, otra cosa.
  final int semilla;

  /// El último mes en que se movió el mundo de los deportes: no se pasa dos veces.
  int ultimoMes, ultimoAno;

  /// Las decisiones ya tomadas y el mes de la última.
  final Set<String> hechas;
  int ultimaDecision;

  /// Vas tocado al torneo: 1, con el freno puesto; 2, a todo.
  int tocado;

  /// Quien te ha tocado en la primera ronda, si se sabe.
  int primero;

  /// Con quién hablas a espaldas de tu promotora.
  String sinPermiso;

  /// Los podios que ya no dan plaza: renunciaste a ella.
  final Set<String> gastados;

  /// El último mes en que te buscaron ellos.
  int ultimaLlamada;

  /// La gente: va con el mundo, aparte de la partida.
  MundoDeDeportes mundo;

  /// De qué vives, permisos, plazas, honores (lib/universo.dart).
  Universo universo;

  LosDeportes({Map<int, Map<Deporte, FichaDeporte>>? fichas, List<Solicitud>? solicitudes, this.siguiente = 1, int? semilla, this.ultimoMes = 0, this.ultimoAno = 0,
      Set<String>? hechas, this.ultimaDecision = 0, this.ultimaLlamada = 0, this.tocado = 0, this.primero = 0, this.sinPermiso = '', Set<String>? gastados, MundoDeDeportes? mundo, Universo? universo})
      : fichas = fichas ?? {},
        solicitudes = solicitudes ?? [],
        semilla = semilla ?? 1 + nuevoAzar().nextInt(1 << 20),
        hechas = hechas ?? {},
        gastados = gastados ?? {},
        mundo = mundo ?? MundoDeDeportes(),
        universo = universo ?? Universo();

  FichaDeporte ficha(int de, Deporte d) => fichas.putIfAbsent(de, () => {}).putIfAbsent(d, () => FichaDeporte(d));
  FichaDeporte? siHay(int de, Deporte d) => fichas[de]?[d];

  /// Los que ha tocado, el que más primero.
  List<FichaDeporte> tocados(int de) => [for (final f in (fichas[de] ?? const <Deporte, FichaDeporte>{}).values) if (!f.vacia) f]
    ..sort((a, b) => b.total != a.total ? b.total.compareTo(a.total) : b.hecho.compareTo(a.hecho));

  void apuntarSolicitud(Solicitud s) {
    solicitudes.insert(0, s);
    if (solicitudes.length > 24) solicitudes.removeLast();
  }

  List<Solicitud> get abiertas => [for (final s in solicitudes) if (s.estado.abierta) s];

  Map<String, dynamic> toJson() => {
        'f': {for (final e in fichas.entries) '${e.key}': {for (final x in e.value.entries) if (!x.value.vacia || x.value.dedicas > 0) x.key.name: x.value.toJson()}},
        's': [for (final s in solicitudes.take(24)) s.toRow()],
        'U': universo.toJson(),
        'n': siguiente, 'z': semilla, 'm': ultimoMes, 'y': ultimoAno, 'x': [...hechas], 'u': ultimaDecision, 'l': ultimaLlamada,
        if (tocado > 0) 'to': tocado, if (primero > 0) 'pr': primero, if (sinPermiso.isNotEmpty) 'sp': sinPermiso, if (gastados.isNotEmpty) 'ga': [...gastados],
      };

  static LosDeportes fromJson(Object? raw) {
    if (raw is! Map) return LosDeportes();
    int n(Object? x) => (x as num?)?.toInt() ?? 0;
    return LosDeportes(
      fichas: {
        for (final e in (raw['f'] as Map? ?? const {}).entries)
          int.tryParse('${e.key}') ?? 0: {
            for (final x in (e.value as Map).entries)
              if (Deporte.de(x.key) case final Deporte d) d: FichaDeporte.fromJson(d, x.value),
          },
      },
      solicitudes: [for (final x in (raw['s'] as List? ?? const [])) ?Solicitud.fromRow(x)],
      siguiente: max(1, n(raw['n'])), semilla: raw['z'] is num ? n(raw['z']) : null, ultimoMes: n(raw['m']), ultimoAno: n(raw['y']), hechas: {for (final x in (raw['x'] as List? ?? const [])) '$x'},
      ultimaDecision: n(raw['u']), ultimaLlamada: n(raw['l']),
      tocado: n(raw['to']), primero: n(raw['pr']), sinPermiso: '${raw['sp'] ?? ''}', universo: Universo.fromJson(raw['U']), gastados: {for (final x in (raw['ga'] as List? ?? const [])) '$x'},
    );
  }

  void renombrar(Map<String, String> cambios) {
    mundo.renombrar(cambios);
    for (final f in fichas.values.expand((m) => m.values)) {
      for (final c in f.combates) {
        c.rival = cambios[c.rival] ?? c.rival;
      }
    }
    for (final s in solicitudes) {
      final p = s.propuesta;
      if (p != null) p.rival = cambios[p.rival] ?? p.rival;
    }
  }
}
