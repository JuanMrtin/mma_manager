// La gente del mundo también cambia de peso y vuelve de la retirada, siempre
// por algo: el campeón que va a por el segundo cinturón, el que ya no llega al
// límite, el que perdió dos veces con el mismo dueño, el que no sabe parar o el
// que tiene una cuenta pendiente.
//
//   · Nadie que tenga algo contigo (contrato, pelea, historia a medias) se mueve
//     solo: eso lo decidís los dos.
//   · Cambiar de peso cuesta: se empieza sin puesto, salvo el campeón, y el
//     cuerpo lo nota.
//   · Los que lo dejan esperan unos años en la reserva: si vuelven son ellos,
//     con su récord, los años que han pasado y algo menos de todo.
//
// Queda en el archivo con su causa. Sin interfaz (test/idas_y_vueltas_test.dart).
import 'promotoras_de_la_partida.dart';
import 'dart:math';

import 'aficion.dart';
import 'archivo.dart';
import 'caracter.dart';
import 'consecuencias.dart';
import 'fighter.dart';
import 'gimnasios_de_la_partida.dart';
import 'historia_de_la_partida.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'peso.dart';
import 'tu_gente.dart';
import 'world_sim.dart';

/// Cuántos esperan en la reserva y cuántos años.
const int kEnReserva = 24, kAnosEnReserva = 5;

/// Con más años ya no le firma nadie.
const int kEdadParaVolver = 42;

/// Meses entre dos campeones que dejan su cinturón por otro peso.
const int kMesesEntreDobles = 14;

enum PorQueCambia { otroCinturon, elPesoCuesta, sinHueco, masLigero }

enum PorQueVuelve { cuentaPendiente, dinero, noSabeParar, porTi }

/// Alguien que lo dejó hace poco.
class EnReserva {
  final Fighter f;

  /// El mes en que lo dejó, y cuántas veces había vuelto ya.
  int desde, veces;
  EnReserva(this.f, this.desde, {this.veces = 0});
}

extension IdasYVueltas on Manager {
  Random _azarDeIdas(int que) => Random((archivo.siguiente * 6151) ^ (mesDeHoy * 104729) ^ (que * 7919) ^ mundo.length);

  /// Ni lo tuyo ni quien tiene algo a medias contigo.
  bool vaPorSuCuenta(Fighter f) =>
      f.id > 0 &&
      f.name != currentFighter.name &&
      !rivalesFirmados.contains(f.name) &&
      f.name != currentOffer?.opponent.name &&
      f.name != ahijado &&
      !esTuHijo(f.name) &&
      !companeros.contains(f.name) &&
      !peleaHablada(f.name) &&
      !tieneAlgoContigo(f.name) &&
      !historias.abiertas.any((h) => h.quien == f.id);

  void mesDeIdasYVueltas() {
    if (mundo.isEmpty) return;
    _alguienCambiaDePeso(_azarDeIdas(1));
    _alguienVuelve(_azarDeIdas(2));
  }

  // ── CAMBIAR DE PESO ───────────────────────────────────────────────────────

  bool _hayDivision(String org, String peso) => (objetivosMundo['$org|$peso'] ?? 0) >= 8;

  /// Las dos últimas, perdidas.
  bool _malRato(Fighter f) => f.wins + f.losses >= 8 && f.history.length >= 2 && f.history[0].result == 'L' && f.history[1].result == 'L';

  /// Por qué cambiaría hoy [f] y adónde. Null si está bien donde está.
  (PorQueCambia, String)? motivoParaMoverse(Fighter f, League l) {
    final String? arriba = categoriaVecina(f.weightClass, 1), abajo = categoriaVecina(f.weightClass, -1);
    final bool sube = arriba != null && _hayDivision(l.acronym, arriba), baja = abajo != null && _hayDivision(l.acronym, abajo);
    if (f.rank == 0) {
      final c = leagueChampions['${l.acronym}_${f.weightClass}'];
      if (!sube || c == null || c.fighterName != f.name || c.defenses < 3 || l.prestige < 55 || f.age > 34) return null;
      return personalidad(f.id)[Rasgo.ambicion] < 46 ? null : (PorQueCambia.otroCinturon, arriba);
    }
    // Dos noches por el cinturón, y las dos perdidas: ahí ya no hay sitio.
    final int intentos = f.history.take(8).where((h) => h.porTitulo && h.result == 'L').length;
    if (f.rank >= 1 && f.rank <= 6 && intentos >= 2) {
      if (sube || baja) return (PorQueCambia.sinHueco, sube && (!baja || f.power >= f.cardio) ? arriba : abajo!);
    }
    if (!_malRato(f)) return null;
    if (f.age >= 31 && sube) return (PorQueCambia.elPesoCuesta, arriba);
    if (f.age <= 27 && baja && f.power < f.cardio) return (PorQueCambia.masLigero, abajo);
    return null;
  }

  void _alguienCambiaDePeso(Random r) {
    if (r.nextInt(100) >= 60) return;
    final Map<String, League> ligas = {for (final l in availableLeagues) if (l.prestige >= 35 && ligaActiva(l) && !const {'IMAF', 'DWC'}.contains(l.acronym)) l.acronym: l};
    final bool cabeUnDoble = huellaDe('dosPesos', kMesesEntreDobles) != null || !consecuencias.huellas.containsKey('dosPesos');
    final List<(Fighter, League, PorQueCambia, String)> l = [];
    for (final f in mundo) {
      if (f.rank < 0 || (f.rank > 15 && r.nextInt(4) > 0)) continue;
      final League? liga = ligas[ligaDeEtiqueta(f.leagueTag)];
      if (liga == null) continue;
      final m = motivoParaMoverse(f, liga);
      if (m == null || (m.$1 == PorQueCambia.otroCinturon && !cabeUnDoble) || !vaPorSuCuenta(f)) continue;
      // Hace menos de dos años que ya se movió: ahora le toca quedarse.
      if (archivo.de(f.id).any((h) => h.tipo == TipoDeHecho.cambio && h.datos['que'] == 'peso' && mesDeHoy - h.cuando < 24)) continue;
      l.add((f, liga, m.$1, m.$2));
    }
    if (l.isEmpty) return;
    final (f, liga, porque, a) = l[r.nextInt(l.length)];
    cambiaDePesoSolo(f, liga, porque, a);
  }

  /// [f] pasa a [a]: deja lo que tenía, el cuerpo lo nota y se cuenta.
  void cambiaDePesoSolo(Fighter f, League liga, PorQueCambia porque, String a) {
    final String de = f.weightClass;
    final bool campeon = f.rank == 0, sube = limiteKg(a) > limiteKg(de);
    if (campeon) dejarHuella('dosPesos', f.id);
    moverDePeso(f, a, puesto: campeon ? 3 : 99);
    f
      ..cardio = (f.cardio + (sube ? 2 : -2)).clamp(35, 97)
      ..power = (f.power + (sube ? -1 : 1)).clamp(35, 97)
      ..chin = (f.chin + (sube ? -1 : 0)).clamp(35, 97);
    recordar(TipoDeHecho.cambio,
        quien: [f], org: liga.acronym, peso: a, importancia: campeon ? 4 : 2, datos: {'que': 'peso', 'de': de, 'por': porque.name});
    final String tuyo = currentFighter.weightClass;
    final bool teToca = peleasTu && currentLeague?.acronym == liga.acronym && (tuyo == de || tuyo == a);
    if (!campeon && !teToca && liga.prestige < 85) return;
    noticia(contarCambioDePeso(f.name, porque, a));
    if (teToca && tuyo == a && (campeon || f.history.length > 15) && nivelDe(f) >= nivelDe(currentFighter) - 6) {
      alBuzon('Prensa', '${f.name} llega a tu peso. Los que mandan ya le están buscando sitio.', tipo: 'gente');
    }
  }

  // ── VOLVER ────────────────────────────────────────────────────────────────

  /// Los que lo dejan, por si un día vuelven: los que fueron alguien y los que
  /// se cruzaron contigo.
  void aLaReserva(Iterable<Fighter> retirados) {
    final Map<int, int> antes = {for (final e in reserva) e.f.id: e.veces};
    for (final f in retirados) {
      final int id = idDe(f);
      reserva.removeWhere((e) => e.f.id == id);
      if (f.age > 40 || esTuHijo(f.name)) continue;
      final bool tuyo = archivo.entre(tuId, id).isNotEmpty;
      if (!tuyo && !(f.wins >= 8 && f.rank <= 12)) continue;
      final int veces = archivo.de(id).where((h) => h.tipo == TipoDeHecho.fichaje && h.datos['que'] == 'vuelve').length;
      reserva.add(EnReserva(f, mesDeHoy, veces: max(veces, antes[id] ?? 0)));
    }
    reserva.removeWhere((e) => mesDeHoy - e.desde > kAnosEnReserva * 12 || edadDeHoy(e) > kEdadParaVolver);
    if (reserva.length <= kEnReserva) return;
    // Los tuyos esperan los últimos en irse.
    int cuenta(EnReserva e) => (archivo.entre(tuId, e.f.id).isNotEmpty ? 1000 : 0) + e.desde - mesDeHoy + (e.f.titleWins > 0 || e.f.rank == 0 ? 24 : 0);
    reserva.sort((a, b) => cuenta(b).compareTo(cuenta(a)));
    reserva.removeRange(kEnReserva, reserva.length);
  }

  int edadDeHoy(EnReserva e) => e.f.age + (mesDeHoy - e.desde) ~/ 12;

  /// Por qué volvería [e] hoy. Null si está bien en casa.
  PorQueVuelve? motivoParaVolver(EnReserva e) {
    final int hace = mesDeHoy - e.desde;
    if (hace < 8 || hace > kAnosEnReserva * 12 || edadDeHoy(e) > kEdadParaVolver || e.veces >= 2) return null;
    final Personalidad p = personalidad(e.f.id);
    final FightRecord? ultima = e.f.history.firstOrNull;
    if (ultima != null && ultima.result == 'L' && p[Rasgo.competitividad] >= 55) {
      final Fighter? el = delMundo(ultima.opponentName);
      if (el != null && el.rank >= 0 && el.rank <= 5 && el.weightClass == e.f.weightClass) return PorQueVuelve.cuentaPendiente;
    }
    if (p[Rasgo.materialismo] >= 62 && p[Rasgo.prudencia] <= 50) return PorQueVuelve.dinero;
    if (p[Rasgo.competitividad] >= 62 || p[Rasgo.ego] >= 70) return PorQueVuelve.noSabeParar;
    return null;
  }

  /// Quien lleva un gimnasio o una oficina tiene otra vida.
  bool _tieneOtraVida(Fighter f) =>
      gimnasiosDelMundo.casas.values.any((g) => g.abierto && g.nombreDelDueno == f.name) ||
      representantes.oficinas.values.any((o) => o.nombre == f.name) ||
      tecnicos.porNombre(f.name) != null;

  void _alguienVuelve(Random r) {
    if (reserva.isEmpty || r.nextInt(100) >= 9) return;
    final l = [
      for (final e in reserva)
        if (!historias.abiertas.any((h) => h.quien == e.f.id) && !_tieneOtraVida(e.f))
          if (motivoParaVolver(e) case final PorQueVuelve p) (e, p),
    ];
    if (l.isEmpty) return;
    final (e, porque) = l[r.nextInt(l.length)];
    vuelveALaJaula(e, porque, r);
  }

  /// Dónde le firman a esta edad: su casa si aún puede, o un sitio más pequeño.
  League? dondeVuelve(EnReserva e) {
    final League? suya = availableLeagues.where((l) => l.acronym == ligaDeEtiqueta(e.f.leagueTag)).firstOrNull;
    final int tope = (suya?.prestige ?? 50) - (edadDeHoy(e) >= 38 ? 12 : 0);
    final l = [
      for (final x in availableLeagues)
        if (ligaActiva(x) && !const {'IMAF', 'DWC'}.contains(x.acronym) && x.prestige <= tope && _hayDivision(x.acronym, e.f.weightClass)) x,
    ]..sort((a, b) => b.prestige.compareTo(a.prestige));
    return l.where((x) => x.acronym == suya?.acronym).firstOrNull ?? l.firstOrNull;
  }

  /// Vuelve: el mismo, con los años que han pasado. False si nadie le firma.
  bool vuelveALaJaula(EnReserva e, PorQueVuelve porque, Random r, {League? en}) {
    final Fighter f = e.f;
    final League? liga = en ?? dondeVuelve(e);
    if (liga == null || delMundo(f.name) != null || persona(f.id) != null) return false;
    final int hace = mesDeHoy - e.desde;
    for (int i = 0; i < hace ~/ 12; i++) {
      f.age++;
      evolucionar(f, r);
    }
    f
      ..cardio = max(35, f.cardio - 3)
      ..chin = max(35, f.chin - 2)
      ..rank = 99
      ..leagueTag = etiquetaPrincipal(liga.acronym);
    reserva.remove(e);
    f.rank = puestoAlLlegar(f, liga);
    entraEnElMundo(f);
    leyendasRetiradas.removeWhere((x) => x.nombre == f.name);
    archivo.fichas[f.id]?.fin = 0;
    archivo.sucio = true;
    eternos.vuelveAPelear(f.id);
    aficion.de(TipoDePena.persona, '${f.id}')?.recuerdo = false;
    final Hecho? adios = archivo.de(f.id).where((h) => h.tipo == TipoDeHecho.retirada).lastOrNull;
    recordar(TipoDeHecho.fichaje,
        quien: [f], org: liga.acronym, peso: f.weightClass, importancia: 3, causa: adios, datos: {'que': 'vuelve', 'n': hace, 'por': porque.name});
    if (liga.prestige >= 60 || archivo.entre(tuId, f.id).isNotEmpty || (peleasTu && f.weightClass == currentFighter.weightClass)) {
      noticia(contarVuelta(f.name, porque, f.age, liga.siglas, contra: f.history.firstOrNull?.opponentName ?? ''));
    }
    return true;
  }
}

/// La noticia de un cambio de peso.
String contarCambioDePeso(String quien, PorQueCambia porque, String a) {
  final String peso = nombrePeso(a).toLowerCase();
  return switch (porque) {
    PorQueCambia.otroCinturon => '$quien deja su cinturón encima de la mesa y se va al $peso. Quiere otro.',
    PorQueCambia.elPesoCuesta => '$quien se pasa al $peso: «Ya no me quedaba nada que perder en la báscula».',
    PorQueCambia.sinHueco => '$quien ha perdido dos veces por el cinturón y prueba en el $peso.',
    PorQueCambia.masLigero => '$quien baja al $peso. Dice que hasta ahora peleaba con gente más grande que él.',
  };
}

String contarVuelta(String quien, PorQueVuelve porque, int edad, String org, {String contra = ''}) => switch (porque) {
      PorQueVuelve.cuentaPendiente when contra.isNotEmpty => '$quien vuelve a pelear a los $edad años y firma con $org. Solo ha dado un nombre: $contra.',
      PorQueVuelve.dinero => '$quien vuelve a pelear a los $edad años y firma con $org. «Las facturas no se retiran», ha dicho.',
      PorQueVuelve.porTi => '$quien vuelve a pelear a los $edad años y firma con $org. Todo el mundo sabe a por quién viene.',
      _ => '$quien vuelve a pelear a los $edad años y firma con $org. Le preguntan por qué y se encoge de hombros.',
    };
