// ============================================================================
// MI PERFIL — tu cuenta en este móvil, aparte de cada partida
//
// El jugador (diciembre de 2026): "que haya un apartado Mi perfil en la
// pantalla principal y se vean todos tus logros generales (de todas las
// carreras), estadísticas de carreras y de todo; logros dentro de una carrera
// pero también en Mi perfil, que es tu cuenta normal de tu móvil; invitar a
// amigos con enlace y QR, con recompensas especiales; comparar perfiles con tus
// amigos con un QR".
//
// - Cada carrera deja aquí su foto (`FotoDeCarrera`), con su propio id: se
//   pone al día cada vez que se guarda la partida (`SaveGame.save`) y se queda
//   aunque la partida se borre. El salón de la fama solo guarda veinte
//   carreras; la cuenta las recuerda todas. Al crear la cuenta se siembra con
//   el salón y con las ranuras que ya hubiera.
// - Los logros de cuenta (`kLogrosDeCuenta`) suman carreras o miran una sola;
//   los de cada carrera siguen en `Manager` y aquí se cuentan.
// - El nivel sale de lo hecho (nunca se guarda) y da títulos y marcos para el
//   perfil; la racha de días, también.
// - Invitar y comparar no tienen servidor: tu código y tu perfil van en un
//   texto con suma de control (`codificarPerfil`), que cabe en un QR. Se puede
//   falsificar, y por eso lo que da es cosmético o pequeño: una ventaja de
//   salida por carrera nueva (+5.000 y +1.000 seguidores).
//
// Sin interfaz: la pintan lib/mi_perfil_screen.dart y lib/amigos_screen.dart.
// ============================================================================
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'azar.dart';
import 'career_legacy.dart';
import 'crash_log.dart';
import 'huevos.dart' show kLogrosSecretos;
import 'manager.dart';
import 'save_game.dart';
import 'salon_de_la_fama.dart' show ligaPorNombre;

// ── Fechas ────────────────────────────────────────────────────────────────

/// Un día como número: 20261218.
int diaDe(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

DateTime _fechaDe(int dia) => DateTime.utc(dia ~/ 10000, (dia ~/ 100) % 100, dia % 100);

/// Días de [a] a [b] (negativo si [b] es antes).
int diasEntre(int a, int b) => _fechaDe(b).difference(_fechaDe(a)).inDays;

// ── La ventaja de salida ──────────────────────────────────────────────────

/// Lo que da una ventaja al empezar una carrera de peleador: poco, para que
/// hacer trampa con los códigos no rompa nada.
const int kVentajaDinero = 5000;
const int kVentajaSeguidores = 1000;

/// Amigos invitados que dan ventaja: a partir de ahí, solo cuentan.
const int kAmigosConVentaja = 10;

/// Amigos comparados que se recuerdan.
const int kAmigosGuardados = 50;

/// Gasta una ventaja de salida de la cuenta en la carrera nueva de [m]: algo
/// de dinero y de seguidores para empezar. false si no quedaba ninguna.
bool aplicarVentajaDeSalida(Manager m) {
  if (!Cuenta.gastarVentaja()) return false;
  m.apuntar('Ventaja de salida', kVentajaDinero);
  m.currentFighter.socialMediaFollowers += kVentajaSeguidores;
  return true;
}

// ============================================================================
// LA FOTO DE UNA CARRERA
// ============================================================================

/// Lo que la cuenta recuerda de una carrera. Las tres partes (peleador,
/// entrenador, negocios) se ponen al día por separado: al hacerte entrenador,
/// lo que hiciste peleando no se borra.
class FotoDeCarrera {
  final String id;
  final String nombre;

  /// Meses jugados en la partida.
  final int meses;
  final bool retirada;

  /// Los logros de carrera conseguidos (ids de `Manager.achievementDefs`).
  final Set<String> logros;

  /// De las carreras del salón de antes solo se sabe cuántos.
  final int logrosSueltos;

  // Como peleador.
  final bool peleador;
  final int victorias, derrotas, empates, kos, subs;
  final int cinturones, defensas, peleasTitulo, bonos, mejorRacha;
  final int legado, seguidores, edad, dineroGanado;
  final Set<String> ligasConCinturon;
  final bool enLaUfa;

  // Como entrenador.
  final bool entrenador;
  final int victoriasEntrenador, campeonesEntrenador;

  // Fuera de la jaula.
  final bool promotora, agencia;

  const FotoDeCarrera({
    required this.id,
    required this.nombre,
    this.meses = 0,
    this.retirada = false,
    this.logros = const {},
    this.logrosSueltos = 0,
    this.peleador = false,
    this.victorias = 0,
    this.derrotas = 0,
    this.empates = 0,
    this.kos = 0,
    this.subs = 0,
    this.cinturones = 0,
    this.defensas = 0,
    this.peleasTitulo = 0,
    this.bonos = 0,
    this.mejorRacha = 0,
    this.legado = 0,
    this.seguidores = 0,
    this.edad = 0,
    this.dineroGanado = 0,
    this.ligasConCinturon = const {},
    this.enLaUfa = false,
    this.entrenador = false,
    this.victoriasEntrenador = 0,
    this.campeonesEntrenador = 0,
    this.promotora = false,
    this.agencia = false,
  });

  int get peleas => victorias + derrotas + empates;
  int get numeroDeLogros => max(logros.length, logrosSueltos);
  String get record => empates > 0 ? '$victorias-$derrotas-$empates' : '$victorias-$derrotas';

  /// La foto de la partida de [m]. [id] sustituye al suyo (las partidas de
  /// antes no lo tenían).
  factory FotoDeCarrera.de(Manager m, {String? id}) {
    final f = m.currentFighter;
    final bool comoPeleador = m.entrenador == null;
    int racha = 0, ahora = 0, porTitulo = 0, bonos = 0;
    for (final r in f.history.reversed) {
      ahora = r.result == 'W' ? ahora + 1 : 0;
      racha = max(racha, ahora);
      if (r.porTitulo) porTitulo++;
      if (r.bono.isNotEmpty) bonos++;
    }
    final e = m.entrenador;
    final v = m.segundaVida;
    return FotoDeCarrera(
      id: id ?? m.idDeCarrera,
      nombre: comoPeleador ? f.name : (e?.nombre ?? f.name),
      meses: max(0, (m.year - kAnoInicial) * 12 + m.month - 1),
      retirada: m.isRetired,
      logros: {...m.unlockedAchievements},
      peleador: comoPeleador,
      victorias: comoPeleador ? f.wins : 0,
      derrotas: comoPeleador ? f.losses : 0,
      empates: comoPeleador ? f.draws : 0,
      kos: comoPeleador ? f.kos : 0,
      subs: comoPeleador ? f.subs : 0,
      cinturones: comoPeleador ? f.titleWins : 0,
      defensas: comoPeleador ? f.titleDefenses : 0,
      peleasTitulo: comoPeleador ? porTitulo : 0,
      bonos: comoPeleador ? bonos : 0,
      mejorRacha: comoPeleador ? racha : 0,
      legado: comoPeleador ? f.legacyScore : 0,
      seguidores: comoPeleador ? f.socialMediaFollowers : 0,
      edad: comoPeleador ? f.age : 0,
      dineroGanado: comoPeleador ? m.cuentasDeLaCarrera.values.where((x) => x > 0).fold(0, (a, b) => a + b) : 0,
      ligasConCinturon: comoPeleador ? m.ligasConCinturon : const {},
      enLaUfa: comoPeleador &&
          (m.unlockedAchievements.contains('reach_ufa') ||
              m.currentLeague?.acronym == 'UFA' ||
              f.history.any((r) => ligaPorNombre(r.leagueName)?.acronym == 'UFA')),
      entrenador: e != null,
      victoriasEntrenador: e?.victorias ?? 0,
      campeonesEntrenador: e?.campeones.length ?? 0,
      promotora: v?.promotora != null,
      agencia: v?.agencia != null,
    );
  }

  /// Una carrera del salón de la fama de antes de la cuenta.
  factory FotoDeCarrera.delSalon(CareerRecord c) {
    final d = c.detalle;
    final bool ent = c.esEntrenador;
    final List<int> r = [for (final x in c.record.split('-')) int.tryParse(x.trim()) ?? 0];
    int deRecord(int i) => i < r.length ? r[i] : 0;
    final bool sinDesglose = c.victorias + c.derrotas + c.empates == 0;
    return FotoDeCarrera(
      id: idDelSalon(c),
      nombre: c.nombre,
      meses: c.anosCarrera * 12,
      retirada: true,
      logrosSueltos: c.logros,
      peleador: !ent,
      victorias: ent ? 0 : c.ganadas,
      derrotas: ent ? 0 : (sinDesglose ? deRecord(1) : c.derrotas),
      empates: ent ? 0 : (sinDesglose ? deRecord(2) : c.empates),
      kos: ent ? 0 : c.kos,
      subs: ent ? 0 : c.subs,
      cinturones: ent ? 0 : c.titulos,
      defensas: ent ? 0 : c.defensas,
      peleasTitulo: ent ? 0 : (d?.peleasDeTitulo ?? 0),
      bonos: ent ? 0 : (d?.bonos ?? 0),
      mejorRacha: ent ? 0 : (d?.rachaMasLarga ?? 0),
      legado: ent ? 0 : c.legacyScore,
      seguidores: ent ? 0 : (d?.seguidores ?? 0),
      edad: c.edadRetiro,
      dineroGanado: ent ? 0 : (d?.dineroGanado ?? 0),
      ligasConCinturon: ent ? const {} : {for (final x in d?.reinados ?? const []) x.liga},
      enLaUfa: !ent && (d?.peleas.any((p) => ligaPorNombre(p.liga)?.acronym == 'UFA') ?? false),
      entrenador: ent,
      victoriasEntrenador: ent ? c.victorias : 0,
      campeonesEntrenador: ent ? c.titulos : 0,
    );
  }

  static String idDelSalon(CareerRecord c) => 'salon:${c.nombre}:${c.record}:${c.edadRetiro}';

  /// Esta foto, puesta al día con [nueva]: cada parte se queda con la última
  /// que la tenía.
  FotoDeCarrera conLoNuevo(FotoDeCarrera nueva) {
    final FotoDeCarrera p = nueva.peleador || !peleador ? nueva : this;
    final FotoDeCarrera e = nueva.entrenador || !entrenador ? nueva : this;
    return FotoDeCarrera(
      id: nueva.id,
      nombre: p.peleador ? p.nombre : nueva.nombre,
      meses: max(meses, nueva.meses),
      retirada: nueva.retirada,
      logros: {...logros, ...nueva.logros},
      logrosSueltos: max(logrosSueltos, nueva.logrosSueltos),
      peleador: p.peleador,
      victorias: p.victorias,
      derrotas: p.derrotas,
      empates: p.empates,
      kos: p.kos,
      subs: p.subs,
      cinturones: p.cinturones,
      defensas: p.defensas,
      peleasTitulo: p.peleasTitulo,
      bonos: p.bonos,
      mejorRacha: p.mejorRacha,
      legado: p.legado,
      seguidores: p.seguidores,
      edad: p.edad,
      dineroGanado: p.dineroGanado,
      ligasConCinturon: p.ligasConCinturon,
      enLaUfa: p.enLaUfa,
      entrenador: e.entrenador,
      victoriasEntrenador: e.victoriasEntrenador,
      campeonesEntrenador: e.campeonesEntrenador,
      promotora: promotora || nueva.promotora,
      agencia: agencia || nueva.agencia,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': nombre,
        'me': meses,
        if (retirada) 'r': 1,
        if (logros.isNotEmpty) 'lg': (logros.toList()..sort()),
        if (logrosSueltos > 0) 'ls': logrosSueltos,
        if (peleador)
          'p': [
            victorias, derrotas, empates, kos, subs, cinturones, defensas, peleasTitulo, bonos, mejorRacha,
            legado, seguidores, edad, dineroGanado,
          ],
        if (ligasConCinturon.isNotEmpty) 'pl': (ligasConCinturon.toList()..sort()),
        if (enLaUfa) 'u': 1,
        if (entrenador) 'e': [victoriasEntrenador, campeonesEntrenador],
        if (promotora) 'pr': 1,
        if (agencia) 'ag': 1,
      };

  static FotoDeCarrera? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      final List<int> p = [for (final x in (j['p'] as List? ?? const [])) (x as num).toInt()];
      int pe(int i) => i < p.length ? p[i] : 0;
      final List<int> e = [for (final x in (j['e'] as List? ?? const [])) (x as num).toInt()];
      int en(int i) => i < e.length ? e[i] : 0;
      return FotoDeCarrera(
        id: j['id'] as String? ?? '',
        nombre: j['n'] as String? ?? '',
        meses: (j['me'] as num?)?.toInt() ?? 0,
        retirada: j['r'] == 1,
        logros: {for (final x in (j['lg'] as List? ?? const [])) '$x'},
        logrosSueltos: (j['ls'] as num?)?.toInt() ?? 0,
        peleador: j['p'] is List,
        victorias: pe(0),
        derrotas: pe(1),
        empates: pe(2),
        kos: pe(3),
        subs: pe(4),
        cinturones: pe(5),
        defensas: pe(6),
        peleasTitulo: pe(7),
        bonos: pe(8),
        mejorRacha: pe(9),
        legado: pe(10),
        seguidores: pe(11),
        edad: pe(12),
        dineroGanado: pe(13),
        ligasConCinturon: {for (final x in (j['pl'] as List? ?? const [])) '$x'},
        enLaUfa: j['u'] == 1,
        entrenador: j['e'] is List,
        victoriasEntrenador: en(0),
        campeonesEntrenador: en(1),
        promotora: j['pr'] == 1,
        agencia: j['ag'] == 1,
      );
    } catch (_) {
      return null;
    }
  }
}

// ============================================================================
// LO QUE SUMAN TODAS
// ============================================================================

/// Los logros normales de carrera (sin los secretos).
Set<String> get idsDeLogrosDeCarrera => {
      for (final a in Manager.achievementDefs)
        if (a['secreto'] != true) a['id'] as String,
    };

Set<String> get idsDeLogrosSecretos => {for (final a in kLogrosSecretos) a['id'] as String};

class EstadisticasDeCuenta {
  final List<FotoDeCarrera> fotos;
  EstadisticasDeCuenta(Iterable<FotoDeCarrera> f) : fotos = List.unmodifiable(f);

  Iterable<FotoDeCarrera> get _peleadores => fotos.where((f) => f.peleador);
  int _suma(int Function(FotoDeCarrera f) v) => fotos.fold(0, (a, f) => a + v(f));
  int _cuantas(bool Function(FotoDeCarrera f) c) => fotos.where(c).length;
  int _mayor(int Function(FotoDeCarrera f) v) => fotos.fold(0, (a, f) => max(a, v(f)));

  int get carreras => fotos.length;
  int get retiradas => _cuantas((f) => f.retirada && f.peleador && f.peleas > 0);
  int get peleas => _suma((f) => f.peleas);
  int get victorias => _suma((f) => f.victorias);
  int get derrotas => _suma((f) => f.derrotas);
  int get empates => _suma((f) => f.empates);
  int get kos => _suma((f) => f.kos);
  int get subs => _suma((f) => f.subs);
  int get decisiones => max(0, victorias - kos - subs);
  int get cinturones => _suma((f) => f.cinturones);
  int get defensas => _suma((f) => f.defensas);
  int get peleasTitulo => _suma((f) => f.peleasTitulo);
  int get bonos => _suma((f) => f.bonos);
  int get meses => _suma((f) => f.meses);
  int get anos => meses ~/ 12;
  int get dineroGanado => _suma((f) => f.dineroGanado);
  int get mejorLegado => _mayor((f) => f.legado);
  int get mejorRacha => _mayor((f) => f.mejorRacha);
  int get maxSeguidores => _mayor((f) => f.seguidores);
  int get maxDinero => _mayor((f) => f.dineroGanado);
  int get maxAnos => _mayor((f) => f.meses) ~/ 12;
  int get porcentaje => peleas == 0 ? 0 : (victorias * 100 / peleas).round();

  int get carrerasConCinturon => _cuantas((f) => f.cinturones > 0);
  int get carrerasEnLaUfa => _cuantas((f) => f.enLaUfa);
  int get carrerasCampeonUfa => _cuantas((f) => f.ligasConCinturon.contains('UFA'));
  int get carrerasLeyenda => _cuantas((f) => f.legado >= 500);
  Set<String> get ligasConCinturon => {for (final f in fotos) ...f.ligasConCinturon};
  bool get dobleCampeon => fotos.any((f) => f.ligasConCinturon.length >= 2);
  int get mejorInvicto => _mayor((f) => f.derrotas == 0 ? f.victorias : 0);
  bool get retiradoInvicto => fotos.any((f) => f.retirada && f.peleador && f.derrotas == 0 && f.victorias >= 10);
  bool get retiradoA40 => fotos.any((f) => f.retirada && f.peleador && f.peleas > 0 && f.edad >= 40);

  int get logrosDeCarrera => _suma((f) => f.numeroDeLogros);
  Set<String> get logrosDistintos => {for (final f in fotos) ...f.logros};
  int get logrosNormalesDistintos => logrosDistintos.intersection(idsDeLogrosDeCarrera).length;
  int get secretosDistintos => logrosDistintos.intersection(idsDeLogrosSecretos).length;

  int get carrerasEntrenador => _cuantas((f) => f.entrenador);
  int get victoriasEntrenador => _suma((f) => f.victoriasEntrenador);
  int get campeonesEntrenador => _suma((f) => f.campeonesEntrenador);
  int get promotoras => _cuantas((f) => f.promotora);
  int get agencias => _cuantas((f) => f.agencia);

  /// Peleador, entrenador, promotor y mánager: cuántos has probado.
  int get oficios => [
        _peleadores.any((f) => f.peleas > 0),
        carrerasEntrenador > 0,
        promotoras > 0,
        agencias > 0,
      ].where((x) => x).length;

  /// La carrera de peleador con más legado.
  FotoDeCarrera? get mejor {
    FotoDeCarrera? m;
    for (final f in _peleadores) {
      if (f.peleas == 0) continue;
      if (m == null || f.legado > m.legado || (f.legado == m.legado && f.victorias > m.victorias)) m = f;
    }
    return m;
  }
}

// ============================================================================
// LOGROS DE CUENTA
// ============================================================================

/// Lo que miran los logros de cuenta: lo de todas las carreras y lo tuyo.
class ContextoDeLogros {
  final EstadisticasDeCuenta s;
  final EstadoDeCuenta cuenta;
  final int nivel;
  const ContextoDeLogros(this.s, this.cuenta, this.nivel);
}

class LogroDeCuenta {
  final String id, nombre, descripcion;

  /// carreras, jaula, cinturones, hazanas, oficios, coleccion, constancia, amigos.
  final String grupo;
  final int meta;
  final int Function(ContextoDeLogros c) valor;

  /// Da una ventaja de salida al conseguirlo.
  final bool ventaja;

  const LogroDeCuenta(this.id, this.nombre, this.descripcion, this.grupo, this.meta, this.valor, {this.ventaja = false});

  bool cumple(ContextoDeLogros c) => valor(c) >= meta;
}

int _si(bool b) => b ? 1 : 0;

/// Los grupos, en el orden en que se enseñan.
const List<(String, String)> kGruposDeLogros = [
  ('carreras', 'Carreras'),
  ('jaula', 'En la jaula'),
  ('cinturones', 'Cinturones'),
  ('hazanas', 'Hazañas de una carrera'),
  ('oficios', 'Otros oficios'),
  ('coleccion', 'Colección'),
  ('constancia', 'Constancia'),
  ('amigos', 'Amigos'),
];

final List<LogroDeCuenta> kLogrosDeCuenta = [
  // Carreras.
  LogroDeCuenta('carrera_1', 'Primer paso', 'Empieza tu primera carrera.', 'carreras', 1, (c) => c.s.carreras),
  LogroDeCuenta('carreras_3', 'Tres vidas', 'Juega 3 carreras.', 'carreras', 3, (c) => c.s.carreras),
  LogroDeCuenta('carreras_10', 'Diez vidas', 'Juega 10 carreras.', 'carreras', 10, (c) => c.s.carreras, ventaja: true),
  LogroDeCuenta('carreras_25', 'Una vida entera', 'Juega 25 carreras.', 'carreras', 25, (c) => c.s.carreras),
  LogroDeCuenta('retiradas_1', 'Colgar los guantes', 'Retira a uno de tus peleadores.', 'carreras', 1, (c) => c.s.retiradas),
  LogroDeCuenta('retiradas_5', 'Cinco despedidas', 'Retira a cinco peleadores.', 'carreras', 5, (c) => c.s.retiradas),
  LogroDeCuenta('anos_10', 'Una década', 'Suma 10 años de carreras.', 'carreras', 10, (c) => c.s.anos),
  LogroDeCuenta('anos_50', 'Medio siglo', 'Suma 50 años de carreras.', 'carreras', 50, (c) => c.s.anos),
  LogroDeCuenta('carrera_larga', 'Toda una vida', 'Juega una sola carrera de 15 años.', 'carreras', 15, (c) => c.s.maxAnos),

  // En la jaula, sumando carreras.
  LogroDeCuenta('peleas_10', 'Primeras batallas', 'Pelea 10 veces, sumando tus carreras.', 'jaula', 10, (c) => c.s.peleas),
  LogroDeCuenta('peleas_100', 'Cien noches', 'Pelea 100 veces, sumando tus carreras.', 'jaula', 100, (c) => c.s.peleas),
  LogroDeCuenta('peleas_500', 'Quinientas noches', 'Pelea 500 veces, sumando tus carreras.', 'jaula', 500, (c) => c.s.peleas),
  LogroDeCuenta('victorias_25', 'Ganador', 'Gana 25 peleas, sumando tus carreras.', 'jaula', 25, (c) => c.s.victorias),
  LogroDeCuenta('victorias_100', 'Cien victorias', 'Gana 100 peleas, sumando tus carreras.', 'jaula', 100, (c) => c.s.victorias),
  LogroDeCuenta('victorias_300', 'Trescientas', 'Gana 300 peleas, sumando tus carreras.', 'jaula', 300, (c) => c.s.victorias),
  LogroDeCuenta('ko_10', 'Mano pesada', 'Gana 10 peleas por KO o TKO.', 'jaula', 10, (c) => c.s.kos),
  LogroDeCuenta('ko_50', 'Dinamita', 'Gana 50 peleas por KO o TKO.', 'jaula', 50, (c) => c.s.kos),
  LogroDeCuenta('ko_150', 'Rey del KO', 'Gana 150 peleas por KO o TKO.', 'jaula', 150, (c) => c.s.kos),
  LogroDeCuenta('sub_10', 'Llave maestra', 'Gana 10 peleas por sumisión.', 'jaula', 10, (c) => c.s.subs),
  LogroDeCuenta('sub_50', 'Anaconda', 'Gana 50 peleas por sumisión.', 'jaula', 50, (c) => c.s.subs),
  LogroDeCuenta('decision_50', 'A los puntos', 'Gana 50 peleas por decisión.', 'jaula', 50, (c) => c.s.decisiones),
  LogroDeCuenta('bonos_10', 'Actuación de la noche', 'Llévate 10 bonos de la noche.', 'jaula', 10, (c) => c.s.bonos),

  // Cinturones.
  LogroDeCuenta('cinturon_1', 'Campeón', 'Gana un cinturón en cualquier carrera.', 'cinturones', 1, (c) => c.s.cinturones),
  LogroDeCuenta('cinturon_3', 'Escuela de campeones', 'Gana un cinturón con tres carreras distintas.', 'cinturones', 3,
      (c) => c.s.carrerasConCinturon,
      ventaja: true),
  LogroDeCuenta('cinturones_10', 'Vitrina llena', 'Gana 10 cinturones, sumando tus carreras.', 'cinturones', 10,
      (c) => c.s.cinturones),
  LogroDeCuenta('defensas_10', 'Muralla', 'Defiende un título 10 veces, sumando tus carreras.', 'cinturones', 10,
      (c) => c.s.defensas),
  LogroDeCuenta('ligas_5', 'Trotamundos', 'Lleva el cinturón de cinco promotoras distintas, sumando carreras.',
      'cinturones', 5, (c) => c.s.ligasConCinturon.length),
  LogroDeCuenta('doble_campeon', 'Doble campeón', 'Gana el cinturón de dos promotoras con el mismo peleador.',
      'cinturones', 1, (c) => _si(c.s.dobleCampeon)),
  LogroDeCuenta('ufa_1', 'El gran escenario', 'Llega a la UFA con un peleador.', 'cinturones', 1,
      (c) => c.s.carrerasEnLaUfa),
  LogroDeCuenta('ufa_3', 'Fábrica de estrellas', 'Llega a la UFA con tres peleadores distintos.', 'cinturones', 3,
      (c) => c.s.carrerasEnLaUfa),
  LogroDeCuenta('ufa_campeon', 'Campeón de la UFA', 'Gana el cinturón de la UFA en cualquier carrera.', 'cinturones',
      1, (c) => c.s.carrerasCampeonUfa),
  LogroDeCuenta('ufa_campeon_3', 'Dinastía', 'Campeón de la UFA con tres peleadores distintos.', 'cinturones', 3,
      (c) => c.s.carrerasCampeonUfa),

  // Hazañas de una sola carrera.
  LogroDeCuenta('invicto_20', '20-0', 'Llega a 20 victorias sin perder en una carrera.', 'hazanas', 20,
      (c) => c.s.mejorInvicto),
  LogroDeCuenta('invicto_retirado', 'Nadie pudo', 'Retírate invicto, con al menos 10 victorias.', 'hazanas', 1,
      (c) => _si(c.s.retiradoInvicto),
      ventaja: true),
  LogroDeCuenta('racha_15', 'Avalancha', 'Gana 15 peleas seguidas en una carrera.', 'hazanas', 15,
      (c) => c.s.mejorRacha),
  LogroDeCuenta('leyenda_1', 'Leyenda', 'Llega a 500 de legado en una carrera.', 'hazanas', 500, (c) => c.s.mejorLegado),
  LogroDeCuenta('leyenda_3', 'Panteón', 'Tres carreras con 500 de legado.', 'hazanas', 3, (c) => c.s.carrerasLeyenda),
  LogroDeCuenta('veterano_40', 'Hasta los 40', 'Retírate pasados los 40.', 'hazanas', 1, (c) => _si(c.s.retiradoA40)),
  LogroDeCuenta('millonario', 'Millonario', 'Gana un millón en una sola carrera.', 'hazanas', 1000000,
      (c) => c.s.maxDinero),
  LogroDeCuenta('magnate', 'Magnate', 'Gana 10 millones, sumando tus carreras.', 'hazanas', 10000000,
      (c) => c.s.dineroGanado),
  LogroDeCuenta('seguidores_1m', 'Fenómeno de masas', 'Un peleador tuyo llega al millón de seguidores.', 'hazanas',
      1000000, (c) => c.s.maxSeguidores),

  // Otros oficios.
  LogroDeCuenta('entrenador_1', 'Desde la esquina', 'Juega una carrera de entrenador.', 'oficios', 1,
      (c) => c.s.carrerasEntrenador),
  LogroDeCuenta('entrenador_campeon', 'Forjador', 'Un pupilo tuyo gana un cinturón.', 'oficios', 1,
      (c) => c.s.campeonesEntrenador),
  LogroDeCuenta('entrenador_100', 'Cien desde la esquina', 'Gana 100 peleas como entrenador.', 'oficios', 100,
      (c) => c.s.victoriasEntrenador),
  LogroDeCuenta('negocio_1', 'Del otro lado', 'Abre una promotora o una agencia.', 'oficios', 1,
      (c) => c.s.promotoras + c.s.agencias),
  LogroDeCuenta('oficios_4', 'Todoterreno', 'Juega como peleador, entrenador, promotor y mánager.', 'oficios', 4,
      (c) => c.s.oficios),

  // Colección: los logros de cada carrera.
  LogroDeCuenta('logros_25', 'Cazador de logros', 'Consigue 25 logros de carrera, sumando tus carreras.', 'coleccion',
      25, (c) => c.s.logrosDeCarrera),
  LogroDeCuenta('logros_100', 'Vitrina de logros', 'Consigue 100 logros de carrera, sumando tus carreras.',
      'coleccion', 100, (c) => c.s.logrosDeCarrera),
  LogroDeCuenta('coleccionista', 'Coleccionista', 'Consigue cada logro de carrera al menos una vez.', 'coleccion',
      idsDeLogrosDeCarrera.length, (c) => c.s.logrosNormalesDistintos),
  LogroDeCuenta('secreto_1', 'Curioso', 'Encuentra un logro secreto.', 'coleccion', 1, (c) => c.s.secretosDistintos),
  LogroDeCuenta('secretos_5', 'Detective', 'Encuentra cinco logros secretos distintos.', 'coleccion', 5,
      (c) => c.s.secretosDistintos),

  // Constancia.
  LogroDeCuenta('racha_3', 'Constante', 'Juega 3 días seguidos.', 'constancia', 3, (c) => c.cuenta.mejorRacha),
  LogroDeCuenta('racha_7', 'Semana completa', 'Juega 7 días seguidos.', 'constancia', 7, (c) => c.cuenta.mejorRacha,
      ventaja: true),
  LogroDeCuenta('racha_30', 'Un mes sin fallar', 'Juega 30 días seguidos.', 'constancia', 30,
      (c) => c.cuenta.mejorRacha,
      ventaja: true),
  LogroDeCuenta('racha_100', 'Cien días', 'Juega 100 días seguidos.', 'constancia', 100, (c) => c.cuenta.mejorRacha),
  LogroDeCuenta('dias_30', 'Habitual', 'Juega 30 días distintos.', 'constancia', 30, (c) => c.cuenta.diasJugados),
  LogroDeCuenta('dias_365', 'Un año en la jaula', 'Juega 365 días distintos.', 'constancia', 365,
      (c) => c.cuenta.diasJugados),
  LogroDeCuenta('nivel_10', 'Nivel 10', 'Llega al nivel 10 de tu perfil.', 'constancia', 10, (c) => c.nivel),
  LogroDeCuenta('nivel_25', 'Nivel 25', 'Llega al nivel 25 de tu perfil.', 'constancia', 25, (c) => c.nivel),
  LogroDeCuenta('nivel_50', 'Nivel 50', 'Llega al nivel 50 de tu perfil.', 'constancia', 50, (c) => c.nivel),

  // Amigos.
  LogroDeCuenta('canje', 'Recomendado', 'Canjea el código de invitación de un amigo.', 'amigos', 1,
      (c) => _si(c.cuenta.invitadoPor.isNotEmpty)),
  LogroDeCuenta('comparar_1', 'Cara a cara', 'Compara tu perfil con el de un amigo.', 'amigos', 1,
      (c) => c.cuenta.amigos.length),
  LogroDeCuenta('comparar_5', 'Vestuario', 'Compara tu perfil con cinco amigos distintos.', 'amigos', 5,
      (c) => c.cuenta.amigos.length),
  LogroDeCuenta('invita_1', 'Buen compañero', 'Un amigo empieza a jugar con tu código.', 'amigos', 1,
      (c) => c.cuenta.amigosInvitados),
  LogroDeCuenta('invita_3', 'Embajador', 'Tres amigos empiezan a jugar con tu código.', 'amigos', 3,
      (c) => c.cuenta.amigosInvitados),
  LogroDeCuenta('invita_10', 'Capitán del vestuario', 'Diez amigos empiezan a jugar con tu código.', 'amigos', 10,
      (c) => c.cuenta.amigosInvitados),
  LogroDeCuenta('por_delante', 'Por delante', 'Ten más victorias que un amigo con el que te comparas.', 'amigos', 1,
      (c) => _si(c.cuenta.amigos.values.any((a) => c.s.victorias > a.perfil.cifra(CifraDePerfil.victorias)))),
];

LogroDeCuenta? logroDeCuenta(String id) => kLogrosDeCuenta.where((l) => l.id == id).firstOrNull;

// ============================================================================
// NIVEL, TÍTULOS Y MARCOS
// ============================================================================

/// La experiencia que hace falta para llegar al nivel [n].
int xpParaNivel(int n) => 50 * (n - 1) * n;

const int kNivelMaximo = 99;

int nivelDeXp(int xp) {
  int n = 1;
  while (n < kNivelMaximo && xp >= xpParaNivel(n + 1)) {
    n++;
  }
  return n;
}

/// Los niveles que dan una ventaja de salida.
const List<int> kNivelesConVentaja = [10, 25, 50];

/// Un título o un marco para el perfil: se gana con un logro de cuenta o con
/// un nivel. Sin logro ni nivel, se tiene desde el principio.
class Distintivo {
  final String id, nombre;
  final List<String> logros;
  final int nivel;
  const Distintivo(this.id, this.nombre, {this.logros = const [], this.nivel = 0});

  bool ganado(Set<String> conseguidos, int nivelActual) {
    if (logros.isEmpty && nivel == 0) return true;
    if (nivel > 0 && nivelActual >= nivel) return true;
    return logros.any(conseguidos.contains);
  }

  /// Cómo se gana, en una frase.
  String get comoSeGana {
    if (logros.isEmpty && nivel == 0) return 'De serie';
    if (nivel > 0) return 'Nivel $nivel';
    // Partido con ' · ' para que cada trozo se traduzca solo.
    return [for (final id in logros) logroDeCuenta(id)?.nombre ?? id].join(' · ');
  }
}

const List<Distintivo> kTitulos = [
  Distintivo('novato', 'Novato'),
  Distintivo('aspirante', 'Aspirante', nivel: 3),
  Distintivo('profesional', 'Profesional', nivel: 10),
  Distintivo('veterano', 'Veterano', nivel: 20),
  Distintivo('maestro', 'Maestro', nivel: 35),
  Distintivo('eterno', 'Eterno', nivel: 50),
  Distintivo('campeon', 'Campeón', logros: ['cinturon_1']),
  Distintivo('forjador', 'Forjador de campeones', logros: ['cinturon_3']),
  Distintivo('rey_ko', 'Rey del KO', logros: ['ko_150']),
  Distintivo('anaconda', 'Anaconda', logros: ['sub_50']),
  Distintivo('invicto', 'Invicto', logros: ['invicto_retirado']),
  Distintivo('dinastia', 'Dinastía', logros: ['ufa_campeon_3']),
  Distintivo('leyenda_viva', 'Leyenda viva', logros: ['leyenda_3']),
  Distintivo('magnate', 'Magnate', logros: ['magnate']),
  Distintivo('incansable', 'Incansable', logros: ['carreras_10']),
  Distintivo('todoterreno', 'Todoterreno', logros: ['oficios_4']),
  Distintivo('coleccionista', 'Coleccionista', logros: ['coleccionista']),
  Distintivo('constante', 'Constante', logros: ['racha_7']),
  Distintivo('fiel', 'Fiel a la jaula', logros: ['racha_30']),
  Distintivo('centenario', 'Centenario', logros: ['racha_100']),
  Distintivo('recomendado', 'Recomendado', logros: ['canje']),
  Distintivo('embajador', 'Embajador', logros: ['invita_3']),
  Distintivo('capitan', 'Capitán del vestuario', logros: ['invita_10']),
];

const List<Distintivo> kMarcos = [
  Distintivo('tinta', 'Tinta'),
  Distintivo('bronce', 'Bronce', nivel: 5),
  Distintivo('plata', 'Plata', nivel: 15),
  Distintivo('oro', 'Oro', nivel: 25),
  Distintivo('diamante', 'Diamante', nivel: 50),
  Distintivo('amistad', 'Amistad', logros: ['canje', 'invita_1']),
  Distintivo('fuego', 'Fuego', logros: ['racha_30']),
  Distintivo('cinturon', 'Cinturón', logros: ['ufa_campeon']),
  Distintivo('leyenda', 'Leyenda', logros: ['leyenda_3']),
  Distintivo('medianoche', 'Medianoche', logros: ['comparar_5']),
];

Distintivo tituloDe(String id) => kTitulos.where((t) => t.id == id).firstOrNull ?? kTitulos.first;
Distintivo marcoDe(String id) => kMarcos.where((t) => t.id == id).firstOrNull ?? kMarcos.first;

// ============================================================================
// EL CÓDIGO DE INVITACIÓN
// ============================================================================

/// Sin letras que se confundan (ni I, O, 0 ni 1).
const String _alfabeto = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String _letraDeControl(String seis) {
  int s = 0;
  for (int i = 0; i < seis.length; i++) {
    s += (i + 1) * _alfabeto.indexOf(seis[i]) * (i.isEven ? 3 : 7);
  }
  return _alfabeto[s % _alfabeto.length];
}

/// Seis letras al azar y una de control.
String nuevoCodigoDeInvitacion(Random rng) {
  final String seis = String.fromCharCodes([for (int i = 0; i < 6; i++) _alfabeto.codeUnitAt(rng.nextInt(_alfabeto.length))]);
  return seis + _letraDeControl(seis);
}

/// Solo las letras que valen, en mayúsculas.
String normalizarCodigo(String texto) =>
    String.fromCharCodes(texto.toUpperCase().codeUnits.where((c) => _alfabeto.codeUnits.contains(c)));

bool codigoValido(String codigo) =>
    codigo.length == 7 && normalizarCodigo(codigo) == codigo && _letraDeControl(codigo.substring(0, 6)) == codigo[6];

/// ABC-DEFG, para leerlo en voz alta.
String codigoFormateado(String codigo) =>
    codigo.length == 7 ? '${codigo.substring(0, 3)}-${codigo.substring(3)}' : codigo;

/// La ficha del juego en Google Play. Con `referrer`, Google Play se lo pasa
/// al juego cuando se instala desde el enlace (Install Referrer); hoy el juego
/// no lo lee: el amigo escribe el código.
const String kFichaDelJuego = 'https://play.google.com/store/apps/details?id=com.bestar.mma';

/// En un iPhone no se habla de la tienda de Android (norma 2.3.10 de la App
/// Store): se comparte el código, sin el enlace.
bool get enIos => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

String enlaceDeInvitacion(String codigo) => '$kFichaDelJuego&referrer=${Uri.encodeQueryComponent('inv=$codigo')}';

/// El código de invitación que haya en un texto: el código a secas, un
/// enlace de invitación o un perfil entero. null si no hay ninguno válido.
String? leerCodigoDeInvitacion(String texto) {
  final PerfilPublico? p = leerPerfil(texto);
  if (p != null) return codigoValido(p.codigo) ? p.codigo : null;
  final String claro = _sinEscapar(texto);
  // O el mensaje entero, con el código escrito dentro (ABC-DEFG).
  final Match? m = RegExp(r'inv=([A-Za-z0-9-]{7,9})').firstMatch(claro) ?? RegExp(r'\b([A-Z0-9]{3}-[A-Z0-9]{4})\b').firstMatch(claro);
  final String c = normalizarCodigo(m != null ? m.group(1)! : claro);
  return codigoValido(c) ? c : null;
}

String _sinEscapar(String texto) {
  String t = texto.trim();
  // Un enlace puede llegar escapado una o dos veces.
  for (int i = 0; i < 2 && t.contains('%'); i++) {
    try {
      t = Uri.decodeQueryComponent(t);
    } catch (_) {
      break;
    }
  }
  return t;
}

// ============================================================================
// EL PERFIL QUE SE COMPARTE
// ============================================================================

/// Las cifras del perfil compartido, en este orden (no se cambia: los
/// códigos ya repartidos se leen así; las nuevas van al final).
enum CifraDePerfil {
  carreras,
  peleas,
  victorias,
  derrotas,
  kos,
  subs,
  cinturones,
  defensas,
  anos,
  dineroEnMiles,
  mejorLegado,
  mejorRacha,
  logrosDeCuenta,
  rachaDeDias,
  amigosInvitados,
  retiradas,
  nivel,
}

/// Lo tuyo que ve un amigo: sin datos personales (el alias lo escribes tú, y
/// el nombre de tu mejor peleador es el que le pusiste en el juego).
class PerfilPublico {
  final String codigo;
  final String alias;
  final String titulo, marco;
  final List<int> cifras;
  final String mejorNombre, mejorRecord;
  final String invitadoPor;
  final int dia;

  const PerfilPublico({
    required this.codigo,
    this.alias = '',
    this.titulo = 'novato',
    this.marco = 'tinta',
    this.cifras = const [],
    this.mejorNombre = '',
    this.mejorRecord = '',
    this.invitadoPor = '',
    this.dia = 0,
  });

  int cifra(CifraDePerfil c) => c.index < cifras.length ? cifras[c.index] : 0;
  int get nivel => max(1, cifra(CifraDePerfil.nivel));
  String get nombreVisible => alias.isNotEmpty ? alias : codigoFormateado(codigo);

  Map<String, dynamic> toJson() => {
        'c': codigo,
        if (alias.isNotEmpty) 'a': alias,
        't': titulo,
        'm': marco,
        'n': cifras,
        if (mejorNombre.isNotEmpty) 'b': [mejorNombre, mejorRecord],
        if (invitadoPor.isNotEmpty) 'i': invitadoPor,
        'd': dia,
      };

  static PerfilPublico? fromJson(Object? j) {
    if (j is! Map) return null;
    try {
      final List b = j['b'] as List? ?? const [];
      return PerfilPublico(
        codigo: j['c'] as String? ?? '',
        alias: _limpiarAlias(j['a'] as String? ?? ''),
        titulo: j['t'] as String? ?? 'novato',
        marco: j['m'] as String? ?? 'tinta',
        cifras: [for (final x in (j['n'] as List? ?? const [])) max(0, (x as num).toInt())],
        mejorNombre: b.isNotEmpty ? _limpiarAlias('${b[0]}', largo: 40) : '',
        mejorRecord: b.length > 1 ? _limpiarAlias('${b[1]}', largo: 16) : '',
        invitadoPor: j['i'] as String? ?? '',
        dia: (j['d'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }
}

const String kPrefijoDePerfil = 'BSM1';
const int kLargoDelAlias = 18;

String _limpiarAlias(String a, {int largo = kLargoDelAlias}) {
  final String t = a.replaceAll(RegExp(r'[\r\n\t]'), ' ').trim();
  return t.length <= largo ? t : t.substring(0, largo).trim();
}

/// Una suma de control: no es una firma (cualquiera con el juego podría
/// calcularla), pero un código mal copiado o retocado a mano no se lee.
String _suma(String datos) {
  int h = 0x811c9dc5;
  for (final int b in utf8.encode('bestar-mma:$datos')) {
    h ^= b;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(36).padLeft(7, '0').substring(0, 7);
}

/// El perfil en un texto que cabe en un QR: `BSM1.<datos>.<suma>`.
String codificarPerfil(PerfilPublico p) {
  final String datos = base64Url.encode(utf8.encode(jsonEncode(p.toJson()))).replaceAll('=', '');
  return '$kPrefijoDePerfil.$datos.${_suma(datos)}';
}

/// Lo que lleva el QR del perfil: la ficha del juego en Google Play con el
/// perfil dentro. Quien no tiene el juego llega a la ficha; quien lo tiene lo
/// escanea desde Mi perfil.
String qrDelPerfil(PerfilPublico p) =>
    enIos ? codificarPerfil(p) : '$kFichaDelJuego&referrer=${Uri.encodeQueryComponent(codificarPerfil(p))}';

/// El perfil que haya en un texto (el código, un enlace o lo que lee el
/// escáner). null si no hay ninguno o la suma no cuadra.
PerfilPublico? leerPerfil(String texto) {
  final String claro = _sinEscapar(texto);
  final Match? m = RegExp('$kPrefijoDePerfil' r'\.([A-Za-z0-9_-]+)\.([0-9a-z]{7})').firstMatch(claro);
  if (m == null) return null;
  final String datos = m.group(1)!;
  if (_suma(datos) != m.group(2)) return null;
  try {
    final String relleno = datos + '=' * ((4 - datos.length % 4) % 4);
    final PerfilPublico? p = PerfilPublico.fromJson(jsonDecode(utf8.decode(base64Url.decode(relleno))));
    if (p == null || !codigoValido(p.codigo)) return null;
    return p;
  } catch (_) {
    return null;
  }
}

/// Un amigo con el que te has comparado.
class AmigoGuardado {
  final PerfilPublico perfil;
  final int dia;

  /// Canjeó tu código.
  final bool loInvitaste;
  const AmigoGuardado(this.perfil, this.dia, {this.loInvitaste = false});

  Map<String, dynamic> toJson() => {'p': perfil.toJson(), 'd': dia, if (loInvitaste) 'i': 1};

  static AmigoGuardado? fromJson(Object? j) {
    if (j is! Map) return null;
    final PerfilPublico? p = PerfilPublico.fromJson(j['p']);
    if (p == null) return null;
    return AmigoGuardado(p, (j['d'] as num?)?.toInt() ?? 0, loInvitaste: j['i'] == 1);
  }
}

enum ResultadoDelCanje { hecho, yaCanjeaste, esElTuyo, noValido, loInvitasteTu }

/// Lo que pasa al comparar con un amigo.
enum ResultadoDelAmigo { nuevo, puestoAlDia, esElTuyo }

// ============================================================================
// LA CUENTA
// ============================================================================

class EstadoDeCuenta {
  String codigo;
  String alias;
  int creada;

  /// Cada carrera, por su id.
  final Map<String, FotoDeCarrera> fotos;

  /// Ya se sembró con el salón de la fama y las ranuras.
  bool sembrada;

  /// Logros de cuenta conseguidos: id -> día.
  final Map<String, int> logros;

  /// Conseguidos y aún sin ver en Mi perfil.
  final Set<String> sinVer;

  int racha, mejorRacha, ultimoDia, diasJugados, diaDeGracia;

  /// El código que canjeaste (vacío si ninguno).
  String invitadoPor;
  final Map<String, AmigoGuardado> amigos;

  String titulo, marco;

  /// Por qué se ha dado cada ventaja (logro:x, nivel:n, amigo:código, canje):
  /// así nada se da dos veces.
  final Set<String> ventajasConcedidas;
  int ventajasUsadas;

  EstadoDeCuenta({
    required this.codigo,
    this.alias = '',
    this.creada = 0,
    Map<String, FotoDeCarrera>? fotos,
    this.sembrada = false,
    Map<String, int>? logros,
    Set<String>? sinVer,
    this.racha = 0,
    this.mejorRacha = 0,
    this.ultimoDia = 0,
    this.diasJugados = 0,
    this.diaDeGracia = 0,
    this.invitadoPor = '',
    Map<String, AmigoGuardado>? amigos,
    this.titulo = 'novato',
    this.marco = 'tinta',
    Set<String>? ventajasConcedidas,
    this.ventajasUsadas = 0,
  })  : fotos = fotos ?? {},
        logros = logros ?? {},
        sinVer = sinVer ?? {},
        amigos = amigos ?? {},
        ventajasConcedidas = ventajasConcedidas ?? {};

  factory EstadoDeCuenta.nueva(int hoy, Random rng) =>
      EstadoDeCuenta(codigo: nuevoCodigoDeInvitacion(rng), creada: hoy);

  // ── Lo que se calcula ──────────────────────────────────────────────────

  EstadisticasDeCuenta get estadisticas => EstadisticasDeCuenta(fotos.values);

  int get amigosInvitados => amigos.values.where((a) => a.loInvitaste).length;

  int xpDe(EstadisticasDeCuenta s) =>
      s.peleas * 5 +
      s.victorias * 10 +
      (s.kos + s.subs) * 5 +
      s.cinturones * 150 +
      s.defensas * 40 +
      s.carreras * 200 +
      s.retiradas * 150 +
      s.logrosDeCarrera * 25 +
      s.victoriasEntrenador * 10 +
      s.campeonesEntrenador * 150 +
      logros.length * 60 +
      diasJugados * 20 +
      amigosInvitados * 150;

  int get xp => xpDe(estadisticas);
  int get nivel => nivelDeXp(xp);

  int get ventajasDisponibles => max(0, ventajasConcedidas.length - ventajasUsadas);

  Set<String> get conseguidos => logros.keys.toSet();
  List<Distintivo> get titulosGanados => [for (final t in kTitulos) if (t.ganado(conseguidos, nivel)) t];
  List<Distintivo> get marcosGanados => [for (final t in kMarcos) if (t.ganado(conseguidos, nivel)) t];

  /// El título y el marco que lucen: el elegido si sigue ganado.
  Distintivo get tituloPuesto {
    final Distintivo t = tituloDe(titulo);
    return t.ganado(conseguidos, nivel) ? t : kTitulos.first;
  }

  Distintivo get marcoPuesto {
    final Distintivo m = marcoDe(marco);
    return m.ganado(conseguidos, nivel) ? m : kMarcos.first;
  }

  String get nombreVisible => alias.isNotEmpty ? alias : codigoFormateado(codigo);

  /// La racha que cuenta hoy: si ya no se puede salvar, cero.
  int rachaDeHoy(int hoy) {
    if (ultimoDia == 0) return 0;
    final int d = diasEntre(ultimoDia, hoy);
    if (d <= 1) return racha;
    if (d == 2 && _graciaLibre(hoy)) return racha;
    return 0;
  }

  bool _graciaLibre(int hoy) => diaDeGracia == 0 || diasEntre(diaDeGracia, hoy) >= 7;

  // ── Lo que cambia ──────────────────────────────────────────────────────

  /// Has jugado [hoy]. Un día sin jugar se perdona una vez por semana.
  /// Devuelve si ha cambiado algo.
  bool marcarDia(int hoy) {
    if (ultimoDia == hoy) return false;
    if (ultimoDia == 0) {
      racha = 1;
    } else {
      final int d = diasEntre(ultimoDia, hoy);
      // El reloj del móvil ha ido hacia atrás: no se cuenta nada.
      if (d < 0) return false;
      if (d == 1) {
        racha++;
      } else if (d == 2 && _graciaLibre(hoy)) {
        racha++;
        diaDeGracia = hoy;
      } else {
        racha = 1;
      }
    }
    ultimoDia = hoy;
    diasJugados++;
    mejorRacha = max(mejorRacha, racha);
    return true;
  }

  /// Pone al día la foto de una carrera. [ranuraSinId]: la partida es de
  /// antes de la cuenta y estaba en esa ranura (se sembró con otro id).
  /// Devuelve si ha cambiado algo.
  bool anotar(FotoDeCarrera foto, {int? ranuraSinId}) {
    if (foto.id.isEmpty) return false;
    final String antes = jsonEncode(fotos[foto.id]?.toJson());
    bool quitada = false;
    if (ranuraSinId != null) {
      quitada = fotos.remove('ranura:$ranuraSinId:${foto.nombre}') != null;
    }
    // Una carrera retirada que ya estaba en el salón de la fama de antes.
    if (foto.retirada && !fotos.containsKey(foto.id)) {
      final int n = fotos.length;
      fotos.removeWhere((k, v) =>
          k.startsWith('salon:') &&
          v.nombre == foto.nombre &&
          v.victorias == foto.victorias &&
          v.derrotas == foto.derrotas &&
          v.entrenador == foto.entrenador);
      quitada = quitada || fotos.length != n;
    }
    final FotoDeCarrera? previa = fotos[foto.id];
    final FotoDeCarrera nueva = previa == null ? foto : previa.conLoNuevo(foto);
    fotos[foto.id] = nueva;
    return quitada || jsonEncode(nueva.toJson()) != antes;
  }

  /// Mira los logros y las ventajas. Devuelve los logros que se acaban de
  /// conseguir.
  List<LogroDeCuenta> actualizar(int hoy) {
    final List<LogroDeCuenta> nuevos = [];
    // El nivel depende de los logros y algunos logros, del nivel: dos vueltas
    // (tres por si acaso) bastan.
    for (int vuelta = 0; vuelta < 3; vuelta++) {
      final EstadisticasDeCuenta s = estadisticas;
      final ContextoDeLogros c = ContextoDeLogros(s, this, nivelDeXp(xpDe(s)));
      bool alguno = false;
      for (final l in kLogrosDeCuenta) {
        if (logros.containsKey(l.id) || !l.cumple(c)) continue;
        logros[l.id] = hoy;
        sinVer.add(l.id);
        nuevos.add(l);
        alguno = true;
        if (l.ventaja) ventajasConcedidas.add('logro:${l.id}');
      }
      if (!alguno) break;
    }
    final int n = nivel;
    for (final v in kNivelesConVentaja) {
      if (n >= v) ventajasConcedidas.add('nivel:$v');
    }
    if (invitadoPor.isNotEmpty) ventajasConcedidas.add('canje');
    return nuevos;
  }

  /// Canjea el código de un amigo: una sola vez.
  ResultadoDelCanje canjear(String texto, int hoy) {
    final String? c = leerCodigoDeInvitacion(texto);
    if (c == null) return ResultadoDelCanje.noValido;
    if (c == codigo) return ResultadoDelCanje.esElTuyo;
    if (invitadoPor.isNotEmpty) return ResultadoDelCanje.yaCanjeaste;
    // Dos que se canjean el uno al otro no traen a nadie nuevo.
    if (amigos[c]?.loInvitaste ?? false) return ResultadoDelCanje.loInvitasteTu;
    invitadoPor = c;
    actualizar(hoy);
    return ResultadoDelCanje.hecho;
  }

  /// Guarda a un amigo al compararte. Si canjeó tu código, cuenta como
  /// invitado (y da ventaja, hasta [kAmigosConVentaja]).
  ResultadoDelAmigo anotarAmigo(PerfilPublico p, int hoy) {
    if (p.codigo == codigo) return ResultadoDelAmigo.esElTuyo;
    final AmigoGuardado? antes = amigos[p.codigo];
    final bool invitado = (antes?.loInvitaste ?? false) || p.invitadoPor == codigo;
    amigos[p.codigo] = AmigoGuardado(p, hoy, loInvitaste: invitado);
    if (invitado && !ventajasConcedidas.contains('amigo:${p.codigo}')) {
      final int dadas = ventajasConcedidas.where((v) => v.startsWith('amigo:')).length;
      if (dadas < kAmigosConVentaja) ventajasConcedidas.add('amigo:${p.codigo}');
    }
    // Los de hace más tiempo dejan sitio.
    if (amigos.length > kAmigosGuardados) {
      final List<AmigoGuardado> l = amigos.values.toList()..sort((a, b) => a.dia.compareTo(b.dia));
      for (final a in l.take(amigos.length - kAmigosGuardados)) {
        if (!a.loInvitaste) amigos.remove(a.perfil.codigo);
      }
    }
    actualizar(hoy);
    return antes == null ? ResultadoDelAmigo.nuevo : ResultadoDelAmigo.puestoAlDia;
  }

  /// Gasta una ventaja al empezar una carrera.
  bool usarVentaja() {
    if (ventajasDisponibles <= 0) return false;
    ventajasUsadas++;
    return true;
  }

  void ponerAlias(String a) => alias = _limpiarAlias(a);

  /// Tu perfil para compartir.
  PerfilPublico perfilPublico(int hoy) {
    final EstadisticasDeCuenta s = estadisticas;
    final FotoDeCarrera? m = s.mejor;
    final Map<CifraDePerfil, int> v = {
      CifraDePerfil.carreras: s.carreras,
      CifraDePerfil.peleas: s.peleas,
      CifraDePerfil.victorias: s.victorias,
      CifraDePerfil.derrotas: s.derrotas,
      CifraDePerfil.kos: s.kos,
      CifraDePerfil.subs: s.subs,
      CifraDePerfil.cinturones: s.cinturones,
      CifraDePerfil.defensas: s.defensas,
      CifraDePerfil.anos: s.anos,
      CifraDePerfil.dineroEnMiles: s.dineroGanado ~/ 1000,
      CifraDePerfil.mejorLegado: s.mejorLegado,
      CifraDePerfil.mejorRacha: s.mejorRacha,
      CifraDePerfil.logrosDeCuenta: logros.length,
      CifraDePerfil.rachaDeDias: mejorRacha,
      CifraDePerfil.amigosInvitados: amigosInvitados,
      CifraDePerfil.retiradas: s.retiradas,
      CifraDePerfil.nivel: nivelDeXp(xpDe(s)),
    };
    return PerfilPublico(
      codigo: codigo,
      alias: alias,
      titulo: tituloPuesto.id,
      marco: marcoPuesto.id,
      cifras: [for (final c in CifraDePerfil.values) v[c] ?? 0],
      mejorNombre: m == null ? '' : _limpiarAlias(m.nombre, largo: 40),
      mejorRecord: m?.record ?? '',
      invitadoPor: invitadoPor,
      dia: hoy,
    );
  }

  // ── Guardar ────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'v': 1,
        'c': codigo,
        'a': alias,
        'cr': creada,
        'f': [for (final f in fotos.values) f.toJson()],
        's': sembrada ? 1 : 0,
        'l': logros,
        'sv': sinVer.toList(),
        'r': [racha, mejorRacha, ultimoDia, diasJugados, diaDeGracia],
        'i': invitadoPor,
        'am': [for (final a in amigos.values) a.toJson()],
        't': titulo,
        'm': marco,
        'vc': ventajasConcedidas.toList(),
        'vu': ventajasUsadas,
      };

  static EstadoDeCuenta? fromJson(Object? j) {
    if (j is! Map) return null;
    final String codigo = j['c'] as String? ?? '';
    if (!codigoValido(codigo)) return null;
    final List<int> r = [for (final x in (j['r'] as List? ?? const [])) (x as num).toInt()];
    int ra(int i) => i < r.length ? r[i] : 0;
    final Map<String, FotoDeCarrera> fotos = {};
    for (final x in (j['f'] as List? ?? const [])) {
      final FotoDeCarrera? f = FotoDeCarrera.fromJson(x);
      if (f != null && f.id.isNotEmpty) fotos[f.id] = f;
    }
    final Map<String, AmigoGuardado> amigos = {};
    for (final x in (j['am'] as List? ?? const [])) {
      final AmigoGuardado? a = AmigoGuardado.fromJson(x);
      if (a != null) amigos[a.perfil.codigo] = a;
    }
    final Map? l = j['l'] as Map?;
    return EstadoDeCuenta(
      codigo: codigo,
      alias: _limpiarAlias(j['a'] as String? ?? ''),
      creada: (j['cr'] as num?)?.toInt() ?? 0,
      fotos: fotos,
      sembrada: j['s'] == 1,
      logros: {for (final e in (l ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
      sinVer: {for (final x in (j['sv'] as List? ?? const [])) '$x'},
      racha: ra(0),
      mejorRacha: ra(1),
      ultimoDia: ra(2),
      diasJugados: ra(3),
      diaDeGracia: ra(4),
      invitadoPor: j['i'] as String? ?? '',
      amigos: amigos,
      titulo: j['t'] as String? ?? 'novato',
      marco: j['m'] as String? ?? 'tinta',
      ventajasConcedidas: {for (final x in (j['vc'] as List? ?? const [])) '$x'},
      ventajasUsadas: (j['vu'] as num?)?.toInt() ?? 0,
    );
  }
}

// ============================================================================
// GUARDADA EN EL MÓVIL
// ============================================================================

/// La cuenta del móvil: se carga una vez y se guarda en su propia clave, que
/// no borra nada de lo de las partidas.
class Cuenta {
  Cuenta._();

  static const String _clave = 'mma_cuenta_v1';
  static const String _claveRota = 'mma_cuenta_v1_ilegible';

  static EstadoDeCuenta? _estado;
  static Future<EstadoDeCuenta>? _cargando;
  static String? _escrito;

  /// Sube con cada cambio: Mi perfil y el menú se repintan.
  static final ValueNotifier<int> cambios = ValueNotifier(0);

  /// El reloj, cambiable en las pruebas.
  static DateTime Function() reloj = DateTime.now;
  static int get hoy => diaDe(reloj());

  /// Lo que hay ya en memoria (null si aún no se ha cargado).
  static EstadoDeCuenta? get enMemoria => _estado;

  /// Para las pruebas: la próxima vez se lee otra vez del móvil.
  @visibleForTesting
  static void olvidar() {
    _estado = null;
    _cargando = null;
    _escrito = null;
    reloj = DateTime.now;
  }

  static Future<EstadoDeCuenta> cargar() {
    final EstadoDeCuenta? e = _estado;
    if (e != null) return Future.value(e);
    return _cargando ??= _cargar();
  }

  static Future<EstadoDeCuenta> _cargar() async {
    EstadoDeCuenta? e;
    SharedPreferences? p;
    try {
      p = await SharedPreferences.getInstance();
      final String? raw = p.getString(_clave);
      if (raw != null) {
        try {
          e = EstadoDeCuenta.fromJson(jsonDecode(raw));
        } catch (_) {
          e = null;
        }
        // Una cuenta que no se entiende no se pisa sin más: se aparta.
        if (e == null) await p.setString(_claveRota, raw);
      }
    } catch (er, st) {
      CrashLog.record(er, st, source: 'cuenta');
    }
    e ??= EstadoDeCuenta.nueva(hoy, nuevoAzar());
    if (!e.sembrada) {
      try {
        await _sembrar(e);
      } catch (er, st) {
        CrashLog.record(er, st, source: 'cuenta');
      }
      e.sembrada = true;
    }
    e.actualizar(hoy);
    _estado = e;
    _cargando = null;
    await _guardar();
    return e;
  }

  /// La primera vez: las carreras del salón de la fama y las de las ranuras.
  static Future<void> _sembrar(EstadoDeCuenta e) async {
    final List<CareerRecord> salon = await CareerLegacy.cargar();
    for (final c in salon) {
      final FotoDeCarrera f = FotoDeCarrera.delSalon(c);
      e.fotos.putIfAbsent(f.id, () => f);
    }
    for (int r = 0; r < SaveGame.kRanuras; r++) {
      final Manager? m = await SaveGame.partidaDeRanura(r);
      if (m == null) continue;
      final FotoDeCarrera f = FotoDeCarrera.de(
          m, id: m.idDeCarrera.isNotEmpty ? m.idDeCarrera : 'ranura:$r:${m.currentFighter.name}');
      // Ya retirada y en el salón: no se cuenta dos veces.
      final bool enElSalon = f.retirada &&
          e.fotos.values.any((s) =>
              s.id.startsWith('salon:') &&
              s.nombre == f.nombre &&
              s.victorias == f.victorias &&
              s.derrotas == f.derrotas);
      if (!enElSalon) e.fotos.putIfAbsent(f.id, () => f);
    }
  }

  static Future<void> _guardar() async {
    final EstadoDeCuenta? e = _estado;
    if (e == null) return;
    final String texto = jsonEncode(e.toJson());
    if (texto == _escrito) return;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_clave, texto);
      _escrito = texto;
    } catch (er, st) {
      CrashLog.record(er, st, source: 'cuenta');
    }
    cambios.value++;
  }

  /// Hace [cambio] sobre la cuenta y la guarda.
  static Future<T> _con<T>(T Function(EstadoDeCuenta e) cambio) async {
    final EstadoDeCuenta e = await cargar();
    final T r = cambio(e);
    await _guardar();
    return r;
  }

  /// Desde `SaveGame.save`: la carrera de [m] y el día de hoy. Devuelve los
  /// logros de cuenta que se acaban de conseguir. Nunca falla: la cuenta no
  /// puede romper una partida.
  static Future<List<LogroDeCuenta>> anotarPartida(Manager m, {int? ranuraSinId}) async {
    try {
      return await _con((e) {
        e.anotar(FotoDeCarrera.de(m), ranuraSinId: ranuraSinId);
        e.marcarDia(hoy);
        return e.actualizar(hoy);
      });
    } catch (er, st) {
      CrashLog.record(er, st, source: 'cuenta');
      return const [];
    }
  }

  /// Al abrir el juego: cuenta el día.
  static Future<void> marcarDia() async {
    try {
      await _con((e) {
        e.marcarDia(hoy);
        e.actualizar(hoy);
      });
    } catch (er, st) {
      CrashLog.record(er, st, source: 'cuenta');
    }
  }

  static Future<ResultadoDelCanje> canjear(String texto) => _con((e) => e.canjear(texto, hoy));
  static Future<ResultadoDelAmigo> anotarAmigo(PerfilPublico p) => _con((e) => e.anotarAmigo(p, hoy));
  static Future<bool> usarVentaja() => _con((e) => e.usarVentaja());

  /// Gasta una ventaja ya, sin esperar (la cuenta tiene que estar cargada):
  /// al crear la carrera. La cuenta se guarda detrás.
  static bool gastarVentaja() {
    final EstadoDeCuenta? e = _estado;
    if (e == null || !e.usarVentaja()) return false;
    unawaited(_guardar());
    return true;
  }
  static Future<void> ponerAlias(String a) => _con((e) => e.ponerAlias(a));
  static Future<void> ponerTitulo(String id) => _con((e) => e.titulo = id);
  static Future<void> ponerMarco(String id) => _con((e) => e.marco = id);
  static Future<void> marcarVistos() => _con((e) => e.sinVer.clear());
  static Future<void> olvidarAmigo(String codigo) => _con((e) {
        // Quien canjeó tu código se queda: cuenta como invitado.
        if (!(e.amigos[codigo]?.loInvitaste ?? true)) e.amigos.remove(codigo);
      });
}
