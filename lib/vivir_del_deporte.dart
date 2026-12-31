// Vivir de un deporte de combate que no es la jaula: empezar en él, el mes a mes,
// lo que falta para el siguiente escalón, lo que se aprende y se olvida, y cómo se
// llega a la jaula viniendo de otro sitio. Los datos, en lib/universo.dart; las
// cuentas entre deportes, en lib/transferencias.dart.
//
//   · Mientras vives de otro deporte, la jaula no llama: ni el Mundial Amateur ni
//     el primer contrato. Vas tú cuando quieras (lib/cambio_de_deporte.dart).
//   · Se entrena lo tuyo. Lo que no sale en tu deporte se oxida, con un suelo, y
//     vuelve antes que la primera vez.
//   · Con menos de 18 no hay contratos ni nada de lo que pasa fuera del tatami.
//
// (test/universo_test.dart)
import 'dart:math';

import 'cambio_de_deporte.dart';
import 'carrera_deportes.dart';
import 'consecuencias.dart';
import 'creadores.dart';
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'familias.dart';
import 'deberes.dart';
import 'fighter.dart';
import 'manager.dart';
import 'medios.dart';
import 'objetivos.dart';
import 'random_events.dart' show enDolares;
import 'permisos.dart';
import 'transferencias.dart';
import 'tu_gente.dart';
import 'universo.dart';

/// Desde qué edad se puede empezar en cada deporte: donde se cobra por pelear, 18.
int edadMinimaEn(Deporte d) => disciplina(d).formato == Formato.velada || d == Deporte.universitaria || d == Deporte.combateDeSuelo || d == Deporte.soloSumision ? 18 : 16;

/// La universidad se acaba.
const int kUltimoAnoDeUniversidad = 24;

/// Lo que entra al mes de una beca, según hasta dónde has llegado.
const Map<NivelDeOrg, int> kBeca = {NivelDeOrg.nacional: 500, NivelDeOrg.internacional: 1300, NivelDeOrg.mundial: 3000};

/// El siguiente escalón: a dónde y qué falta.
class SiguientePaso {
  final OrgDeporte org;
  final String que;

  /// Se puede ir ya a por ello.
  final bool ya;
  const SiguientePaso(this.org, this.que, {this.ya = false});
}

/// Lo que se trabaja en cada deporte (nada de estrangulaciones a un boxeador).
const Map<Deporte, Set<String>> kSeEntrenaEn = {
  Deporte.boxeo: {kJab, kCruzado, kGancho, kMovimiento},
  Deporte.boxeoAmateur: {kJab, kCruzado, kGancho, kMovimiento},
  Deporte.sinGuantes: {kJab, kCruzado, kGancho, kMovimiento},
  Deporte.callejera: {kJab, kCruzado, kGancho, kPatadas, kMovimiento, kDerribo, kSprawl, kClinch, kDefClinch, kControlSuelo, kGuardWork, kEstrang, kDefSub},
  Deporte.kickboxing: {kJab, kCruzado, kGancho, kPatadas, kMovimiento},
  Deporte.fullContact: {kJab, kCruzado, kGancho, kPatadas, kMovimiento},
  Deporte.muayThai: {kJab, kCruzado, kGancho, kPatadas, kMovimiento, kClinch, kDefClinch},
  Deporte.muayAmateur: {kJab, kCruzado, kGancho, kPatadas, kMovimiento, kClinch, kDefClinch},
  Deporte.lethwei: {kJab, kCruzado, kGancho, kPatadas, kMovimiento, kClinch, kDefClinch},
  Deporte.karate: {kJab, kCruzado, kPatadas, kMovimiento},
  Deporte.taekwondo: {kCruzado, kPatadas, kMovimiento},
  Deporte.sanda: {kJab, kCruzado, kGancho, kPatadas, kMovimiento, kDerribo, kSprawl, kClinch, kDefClinch},
  Deporte.judo: {kDerribo, kSprawl, kClinch, kDefClinch, kControlSuelo, kEstrang, kLlaves, kDefSub},
  Deporte.libre: {kDerribo, kSprawl, kClinch, kDefClinch, kControlSuelo},
  Deporte.greco: {kDerribo, kSprawl, kClinch, kDefClinch, kControlSuelo},
  Deporte.universitaria: {kDerribo, kSprawl, kClinch, kDefClinch, kControlSuelo},
  Deporte.jiujitsu: {kDerribo, kSprawl, kControlSuelo, kGuardWork, kEstrang, kLlaves, kDefSub},
  Deporte.sinGi: {kDerribo, kSprawl, kControlSuelo, kGuardWork, kEstrang, kLlaves, kDefSub},
  Deporte.soloSumision: {kDerribo, kSprawl, kControlSuelo, kGuardWork, kEstrang, kLlaves, kDefSub},
  Deporte.combateDeSuelo: {kDerribo, kSprawl, kControlSuelo, kGuardWork, kEstrang, kLlaves, kDefSub},
  Deporte.sambo: {kDerribo, kSprawl, kClinch, kDefClinch, kControlSuelo, kLlaves, kDefSub},
  Deporte.combatSambo: {kJab, kCruzado, kGancho, kPatadas, kMovimiento, kDerribo, kSprawl, kClinch, kDefClinch, kControlSuelo, kGuardWork, kEstrang, kLlaves, kDefSub},
};

extension VivirDelDeporte on Manager {
  Universo get universo => losDeportes.universo;

  /// El deporte del que vive quien pelea; null, la jaula.
  Deporte? get deportePrincipal => universo.principalDe == idDe(currentFighter) ? universo.principal : null;

  /// Ni la jaula llama ni hace falta que llame.
  bool get viveDeOtroDeporte => deportePrincipal != null && !entrenando;

  /// Quien aún no tiene 18: solo el tatami.
  bool get esMenor => !entrenando && !isRetired && currentFighter.age < 18;

  /// Compite en serio: en la jaula de profesional o viviendo de otro deporte.
  bool get compiteDeVerdad => isProfessional || (viveDeOtroDeporte && !esMenor);

  /// El primer día de una carrera en [d].
  void empezarEn(Deporte d) {
    abrirLosDeportes();
    final f = currentFighter;
    nacerEn(f, d);
    final x = fichaDe(d);
    // Ya venías de un club: se empieza sabiendo competir en casa.
    final double base = (34 + (f.age - 16) * 3.0).clamp(34, 64);
    x
      ..desde = mesDeHoy - (f.age - 9) * 12
      ..hecho = base
      ..cima = base
      ..dedicas = 3;
    universo
      ..principal = d
      ..principalDe = idDe(f)
      ..etapas.add(Etapa(d, mesDeHoy))
      ..jaula = pasaALaJaula(d) * 60;
    sinLaJaula();
    objetivos = [];
    pressRating = min(pressRating, 20);
    _entrenarLoDe(d);
    _apuntarPicos();
  }

  /// Vas por otro camino: ni la invitación del Mundial Amateur que trae toda
  /// carrera nueva, ni el primer contrato de la AFL. También al cargar: las
  /// partidas de antes pueden traerlos, o a ti de profesional sin haber peleado.
  void sinLaJaula() {
    if (!viveDeOtroDeporte) return;
    final f = currentFighter;
    currentLeagueOffer = null;
    final bool sinPelear = amateurFightsCompleted == 0 && f.wins + f.losses + f.draws == 0;
    // Un contrato de entrada que se coló y se aceptó sin haber querido nunca la
    // jaula (partidas de antes): se rompe solo, que no es lo suyo.
    if (sinPelear && const {'AFL', 'IMAF'}.contains(currentLeague?.acronym) && universo.etapas.every((e) => e.deporte != null)) {
      currentLeague = null;
      contrato = null;
      fightsLeftOnContract = 0;
      currentContractPurse = 0;
      currentOffer = null;
      if (scheduledFight?.boxeo == false) scheduledFight = null;
      f.rank = 99;
    }
    if (currentLeague != null) return;
    // Quien nunca ha pisado la jaula, ni la noticia de que le seleccionaron.
    // Quien entró de profesional y se volvió antes de pelear, sigue siéndolo.
    // Ya retirado, lo que nombra esas promotoras es de los tuyos (un cliente, un
    // hijo que debuta), no tuyo: eso se queda.
    if (sinPelear && !isRetired && universo.etapas.every((e) => e.deporte != null)) {
      bool sobra(String s) =>
          RegExp(r'IMAF|Ansgard|\bAFL\b').hasMatch(s) && s.contains(f.name) && !s.contains('se hace peleador');
      socialNewsFeed.removeWhere(sobra);
      socialFeed.removeWhere((p) => sobra(p.content));
      noticias.removeWhere((n) => sobra('${n.toJson()}'));
      isProfessional = false;
      firstLeagueOfferSent = false;
    }
  }

  /// Lo que trabajas mientras no elijas otra cosa: lo que más cuenta en [d].
  void _entrenarLoDe(Deporte d) {
    final c = disciplina(d).cuenta.entries.where((e) => kSubSkillNames.containsKey(e.key)).toList()..sort((a, b) => b.value.compareTo(a.value));
    campTrainSkills = {for (final e in c.take(2)) e.key};
    selectedTrainSkills = {for (final e in c.take(2)) e.key};
  }

  /// Lo que tiene sentido entrenar. Viviendo de otro deporte, solo lo que se
  /// hace en él; si te preparas para la jaula, todo.
  /// Cómo se llama una habilidad en lo tuyo.
  String nombreDeHabilidad(String k) => nombreDeHabilidadEn(k, deportePrincipal);

  bool seEntrena(String k) {
    final Deporte? d = deportePrincipal;
    if (!viveDeOtroDeporte || d == null || universo.jaulaDedicas > 0) return true;
    return kSeEntrenaEn[d]!.contains(k);
  }

  /// Vivir de [d] a partir de hoy; null, de la jaula.
  void pasarAVivirDe(Deporte? d) {
    final f = currentFighter;
    // Quien siempre fue de la jaula no tiene nada que aprender de ella.
    if (universo.principalDe != idDe(f)) {
      universo
        ..jaula = isProfessional ? 100 : universo.jaula
        ..picos.clear();
    }
    for (final e in universo.etapas) {
      if (e.hasta == 0) e.hasta = mesDeHoy;
    }
    // Quien empezó en la jaula no tenía ninguna etapa apuntada: sin ella, al
    // cargar se le tomaba por alguien que nunca la había querido.
    if (universo.etapas.isEmpty && d != null) universo.etapas.add(Etapa(null, mesDeHoy, hasta: mesDeHoy));
    universo.etapas.add(Etapa(d, mesDeHoy));
    universo
      ..principal = d
      ..principalDe = idDe(f)
      ..jaulaDedicas = 0;
    olvidarLoDeOtroDeporte();
    // Lo marcado para entrenar que aquí no se hace, se desmarca.
    selectedTrainSkills.removeWhere((k) => !seEntrena(k));
    campTrainSkills.removeWhere((k) => !seEntrena(k));
    // Ni los deberes que dejó la última pelea de otra cosa.
    if (deberes case final x? when !x.claves.every(seEntrena)) {
      final List<String> c = [for (final k in x.claves) if (seEntrena(k)) k];
      deberes = c.isEmpty ? null : Deberes(foco: x.foco, motivo: x.motivo, claves: c, quedan: x.quedan, sesiones: x.sesiones);
    }
    // Otro deporte, otras metas: las de antes ni se cobran ni pesan.
    objetivos = [];
    if (d != null) {
      llegarA(d);
      dedicarA(d, 3);
      _entrenarLoDe(d);
      currentLeagueOffer = null;
      currentOffer = null;
      // El amateur que se va deja el torneo: volverán a invitarle si vuelve.
      // Y el profesional que se quedó en él, también.
      if (currentLeague?.acronym == 'IMAF') {
        currentLeague = null;
        contrato = null;
        fightsLeftOnContract = 0;
        contractSize = 0;
        currentContractPurse = 0;
      }
    } else {
      // Un profesional que vuelve ya debutó.
      if (isProfessional) firstLeagueOfferSent = true;
      for (final x in deportesTocados) {
        if (x.dedicas > 1) x.dedicas = 1;
      }
      if (universo.jaula < 0) universo.jaula = isProfessional ? 100 : 20;
    }
    _apuntarPicos();
  }

  /// La primera vez que pisas [d]: lo que traes de los otros ya cuenta algo.
  void llegarA(Deporte d) {
    final x = fichaDe(d);
    if (x.desde != 0 || x.hecho > 0) return;
    double traes = 0;
    for (final y in deportesTocados) {
      if (y.deporte != d) traes = max(traes, sonFamilia(y.deporte, d) ? llegadaALaHermana(y.deporte, d, y.hecho) : llegadaA(y.deporte, d, y.hecho));
    }
    x
      ..hecho = traes
      ..cima = traes
      ..desde = mesDeHoy;
  }

  /// Lo que más se parece de lo que ya has hecho: aprendes antes.
  double empujeAlAprender(Deporte d) {
    double t = 0;
    for (final y in deportesTocados) {
      if (y.deporte != d) t = max(t, pasaDe(y.deporte, d) * y.cima / 100);
    }
    return 1 + t * 0.7;
  }

  /// De dónde vienes a [d]: el deporte que más te sirve, si alguno.
  Deporte? deDondeVienes(Deporte? d) {
    final l = [for (final y in deportesTocados) if (y.deporte != d && y.cima >= 25) y.deporte]
      ..sort((a, b) => d == null ? pasaALaJaula(b).compareTo(pasaALaJaula(a)) : pasaDe(b, d).compareTo(pasaDe(a, d)));
    return l.firstOrNull;
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  void _apuntarPicos() {
    final f = currentFighter;
    if (f.subSkills.isEmpty) return;
    for (final e in f.subSkills.entries) {
      if (e.value > (universo.picos[e.key] ?? 0)) universo.picos[e.key] = e.value;
    }
  }

  void mesDeVivirDelDeporte(Random r) {
    if (isRetired && !entrenando) return;
    if (universo.principalDe != idDe(currentFighter)) return;
    _apuntarPicos();
    _lasSancionesSeCumplen();
    limpiarPermisos();
    if (deportePrincipal case final Deporte d) {
      _elSueldoDelMes(d);
      subeLaFamilia();
      _seOxida(d, r);
    }
    _adaptarseALaJaula();
    if (seAcabaLaUniversidad) {
      if (pendingEvent == null) traer(ultimoCurso());
    } else {
      quizaTeQuiereLaJaula(r);
    }
  }

  void _lasSancionesSeCumplen() {
    for (final d in universo.sanciones.keys.toList()) {
      if (universo.sanciones[d]! > mesDeHoy) continue;
      universo.sanciones.remove(d);
      alBuzon('La federación', 'Se acabó la suspensión: puedes volver a competir en ${disciplina(d).nombre.toLowerCase()}.', tipo: 'aviso');
    }
  }

  /// De qué se vive cuando todavía no se vive de esto.
  ({String que, int cuanto}) loQueEntraAlMes(Deporte d) {
    final x = fichaDe(d);
    NivelDeOrg? mejor;
    for (final t in x.titulos) {
      if (t.puesto > 3 || mesDeHoy - t.desde > 24) continue;
      final o = orgDeDeporte(t.org);
      if (o == null || !o.federativa) continue;
      if (mejor == null || o.nivel.index > mejor.index) mejor = o.nivel;
    }
    final int beca = kBeca[mejor] ?? 0;
    if (esMenor) return (que: 'Tu casa', cuanto: costeDeVida + (currentGym == null ? 0 : cuotaDe(currentGym!)) + beca);
    if (beca >= 1300) return (que: 'Beca deportiva', cuanto: beca + (d == Deporte.universitaria ? costeDeVida : 0));
    if (d == Deporte.universitaria) return (que: 'Beca de la universidad', cuanto: costeDeVida + 300);
    if (x.contrato != null) return (que: '', cuanto: 0);
    // Media jornada dando clases: da para vivir y poco más.
    return (que: 'Clases en el gimnasio', cuanto: beca + max(0, costeDeVida + 250 - x.total * 4));
  }

  void _elSueldoDelMes(Deporte d) {
    final s = loQueEntraAlMes(d);
    if (s.cuanto > 0) apuntar(s.que, s.cuanto);
  }

  /// Lo que no sale en tu deporte se va yendo, muy despacio y con un suelo.
  void _seOxida(Deporte d, Random r) {
    universo.olvido += kOlvidoAlMes * (1 - universo.jaulaDedicas * 0.33).clamp(0, 1);
    if (universo.olvido < 1) return;
    universo.olvido -= 1;
    final f = currentFighter;
    final c = disciplina(d).cuenta;
    final l = [for (final e in f.subSkills.entries) if (!c.containsKey(e.key) && e.value > (universo.picos[e.key] ?? e.value) * kSueloDelOlvido) e.key];
    if (l.isNotEmpty) f.moverUnaHabilidad(l, -1, r);
  }

  /// En la jaula se aprende estando en ella.
  void _adaptarseALaJaula() {
    final u = universo;
    if (u.jaula < 0 || (u.jaula >= 100 && deportePrincipal == null)) return;
    final double n = deportePrincipal == null ? 4.0 : const [0.0, 0.9, 2.0, 3.2][u.jaulaDedicas];
    if (n > 0 && injuredWeeks <= 3) {
      u.jaula = min(100, u.jaula + n * (1 - u.jaula / 140) * (0.75 + currentFighter.fightIq / 250));
      if (deportePrincipal != null) fatigue = (fatigue + u.jaulaDedicas * 2).clamp(0, 100);
    } else if (deportePrincipal != null && u.jaula > 15) {
      u.jaula -= 0.3;
    }
  }

  /// Cuánto le das a prepararte para la jaula. Sale de la misma semana.
  void prepararLaJaula(int cuanto) {
    universo.jaulaDedicas = cuanto.clamp(0, 3);
    final Deporte? d = deportePrincipal;
    if (d != null) fichaDe(d).dedicas = max(1, 3 - (universo.jaulaDedicas == 3 ? 2 : universo.jaulaDedicas == 2 ? 1 : 0));
  }

  /// Lo que rinde entrenar [clave] viviendo de otro deporte: lo tuyo, entero; lo
  /// demás, según lo que le des. Y lo que ya se tuvo vuelve antes.
  double factorDeTuDeporte(String? clave) {
    double x = 1;
    final Deporte? d = deportePrincipal;
    if (d != null && clave != null) {
      x = disciplina(d).cuenta.containsKey(clave) ? 0.85 : const [0.18, 0.4, 0.65, 0.9][universo.jaulaDedicas];
      // Quien solo hace una cosa no llega más lejos por eso: su techo es el suyo.
      final int sobra = (currentFighter.subSkills[clave] ?? 0) - currentFighter.potentialCap;
      if (sobra >= 0) x *= sobra >= 7 ? 0.02 : sobra >= 3 ? 0.2 : 0.5;
    }
    if (clave != null && universo.principalDe == idDe(currentFighter)) {
      final int pico = universo.picos[clave] ?? 0;
      if ((currentFighter.subSkills[clave] ?? 0) < pico) x *= kMemoriaMotora;
    }
    return x;
  }

  // ── LA JAULA, VINIENDO DE FUERA ───────────────────────────────────────────

  /// Todavía te falta jaula.
  bool get teFaltaJaula => universo.principalDe == idDe(currentFighter) && universo.jaula >= 0 && universo.jaula < 85;

  /// Lo que pierdes esta noche por venir de otro sitio, en parte de lo tuyo.
  double get castigoPorVenirDeFuera => teFaltaJaula ? (85 - universo.jaula) / 85 * 0.13 : 0;

  /// Cada pelea en la jaula enseña más que tres meses de gimnasio.
  void trasPelearEnLaJaula() {
    if (teFaltaJaula) universo.jaula = min(100, universo.jaula + 9);
    if (isProfessional) universo.rivalAsequible = false;
  }

  String comoVasEnLaJaula() {
    final double j = universo.jaula;
    if (j < 0 || j >= 85) return 'Te mueves como en casa.';
    if (j < 20) return 'Todo te pilla de nuevo: la reja, las distancias, los golpes que tu deporte no tiene.';
    if (j < 45) return 'Sabes lo que hay que hacer. Llegas medio segundo tarde.';
    if (j < 65) return 'Ya juntas unas cosas con otras. Cansado, vuelves a lo de siempre.';
    return 'Se te nota de dónde vienes, y cada vez para bien.';
  }

  // ── A DÓNDE VAS ───────────────────────────────────────────────────────────

  /// El siguiente escalón de tu deporte.
  SiguientePaso? siguientePasoEn(Deporte d) {
    final f = losDeportes.siHay(idDe(currentFighter), d);
    if (f == null) return null;
    // De abajo arriba, el primero que aún no tienes hecho.
    final l = [for (final n in NivelDeOrg.values) for (final o in orgsDe(d)) if (o.nivel == n && o.criterio != Acceso.taquilla) o];
    OrgDeporte? mejor;
    for (final o in l) {
      final bool hecho = f.titulos.any((t) => t.org == o.clave && t.puesto == 1);
      final double dif = nivelEn(d) - o.liston;
      if (hecho && o.nivel != NivelDeOrg.mundial) continue;
      // Lo que ya te queda pequeño se salta, si hay otra cosa.
      if (dif > 9 && o.nivel.index < NivelDeOrg.nacional.index) continue;
      mejor = o;
      if (dif < 6 || o.criterio == Acceso.seleccion) break;
    }
    mejor ??= l.lastOrNull;
    if (mejor == null) return null;
    if (vienesDeCaer(mejor)) {
      final sale = l.where((o) => !vienesDeCaer(o) && trabaPara(o) == null && loQuePide(o).every((r) => r.tienes)).toList();
      // Se vuelve ganando pronto, no dentro de un año.
      final abajo = sale.where((o) => cuantoFaltaPara(o) <= kPronto).lastOrNull ?? sale.lastOrNull;
      return abajo == null ? SiguientePaso(mejor, 'Vienes de perder tres seguidas.') : SiguientePaso(abajo, 'Vienes de perder tres. Gana aquí y te volverán a coger el teléfono.', ya: true);
    }
    final falta = loQuePide(mejor).where((r) => !r.tienes).firstOrNull;
    final String? traba = trabaPara(mejor);
    if (traba != null) return SiguientePaso(mejor, traba);
    if (falta != null) return SiguientePaso(mejor, falta.que);
    return SiguientePaso(mejor, mejor.criterio == Acceso.abierta ? 'Puedes apuntarte ya.' : 'Ya puedes hablar con ellos.', ya: true);
  }

  /// Tu puesto entre los de tu categoría, de verdad: por puntos, contra todos.
  int? tuPuestoEn(Deporte d) {
    final f = losDeportes.siHay(idDe(currentFighter), d);
    if (f == null || f.total < 3) return null;
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass);
    return 1 + (mundoDeDeportes.gente[d] ?? const <Atleta>[]).where((a) => a.cat == cat && a.id != idDe(currentFighter) && a.puntos > f.puntos).length;
  }

  /// Cómo se te ve desde fuera en [d] (`Manager.escaparate`): lo más alto donde
  /// has competido en año y medio, con lo que mueve cada deporte, y tu puesto.
  ({int prestigio, int puesto, int v, int d, int racha, int titulos, double finales}) escaparateEn(Deporte d) {
    final f = fichaDe(d);
    int alto = -1;
    void mira(String org) => alto = max(alto, orgDeDeporte(org)?.nivel.index ?? -1);
    for (final c in f.combates.reversed) {
      if (mesDeHoy - c.cuando > 18) break;
      mira(c.org);
    }
    if (f.contrato != null) mira(f.contrato!.org);
    int prestigio = alto < 0 ? 5 : const [8, 18, 34, 54, 72][alto];
    // Un campeón del mundo de boxeo y uno de lucha no llenan lo mismo.
    if (alto >= NivelDeOrg.nacional.index) {
      prestigio += switch (d) {
        Deporte.boxeo => 22,
        Deporte.kickboxing || Deporte.muayThai => 6,
        Deporte.sinGuantes || Deporte.judo || Deporte.taekwondo || Deporte.libre => 3,
        Deporte.jiujitsu || Deporte.sinGi => 0,
        _ => -6,
      };
    }
    final bool manda = f.titulos.any((t) =>
        t.puesto1 && (t.torneo ? mesDeHoy - t.desde <= 14 : t.hasta == 0) && (orgDeDeporte(t.org)?.nivel.index ?? -1) >= max(alto, NivelDeOrg.nacional.index));
    return (
      prestigio: prestigio,
      puesto: manda ? 0 : max(1, tuPuestoEn(d) ?? 99),
      v: f.v,
      d: f.d,
      racha: f.racha,
      titulos: f.titulos.where((t) => t.puesto1).length,
      finales: (f.antes / max(1, f.v)).clamp(0, 1).toDouble(),
    );
  }

  /// Lo que se dice de ti en las redes cuando vives de otro deporte: quién, su @,
  /// sus seguidores y la frase. Todo lo que afirma es verdad hoy.
  List<(String, String, int, String)> loQueDicenDeTiEnTuDeporte(Random rng) {
    final String yo = currentFighter.name;
    final Deporte d = deportePrincipal!;
    final f = fichaDe(d);
    final e = escaparate;
    final String deporte = disciplina(d).nombre.toLowerCase();
    final Medio datos = medioDe('datos');
    final Creador gonzalo = creadorDe('gonzalocampos')!;
    final String fan = kAficionados[rng.nextInt(kAficionados.length)];
    final String fanHandle = '@${fan.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}${rng.nextInt(90) + 10}';
    (String, String, int, String) delFan(String s) => (fan, fanHandle, 200 + rng.nextInt(1800), s);
    (String, String, int, String) deGonzalo(String s) => (gonzalo.nombreX, gonzalo.handleX, gonzalo.seguidoresX, s);
    (String, String, int, String) delAnalista(String s) => (kAnalista.nombre, kAnalista.handle, kAnalista.seguidores, s);
    (String, String, int, String) delPodcast(String s) => (kPodcast.nombre, kPodcast.handle, kPodcast.seguidores, s);
    (String, String, int, String) deDatos(String s) => (datos.nombre, datos.handle, datos.seguidores, s);
    final sf = scheduledFight;
    final OrgDeporte? o = orgDeLaNoche;
    final bool torneo = esDiaDeTorneo;
    return [
      if (sf != null && o != null && torneo) ...[
        delFan('Este año voy a ver a $yo en ${o.nombre}. Ya tengo el billete.'),
        deGonzalo('Mañana publico la entrevista con $yo. Habla de ${o.nombre} y no se deja nada dentro.'),
        delFan('$yo en ${o.nombre}. Lo tengo apuntado en la nevera.'),
        delAnalista('¿Hasta dónde llega $yo en ${o.nombre}? Depende del cuadro, y el cuadro no lo elige nadie.'),
        delPodcast('Repasamos ${o.nombre} peso por peso. De $yo hablamos veinte minutos. Nos pasamos quince.'),
      ] else if (sf != null && sf.atleta > 0) ...[
        delFan('Ya tengo la entrada para ver a $yo contra ${sf.opponent.name}. Que nadie me diga que no va a ser una guerra.'),
        deGonzalo('Mañana publico la entrevista con $yo. Habla de ${sf.opponent.name} y no se deja nada dentro.'),
        delAnalista('Hilo: por qué $yo contra ${sf.opponent.name} es más igualada de lo que dicen los expertos. 1/7'),
        delPodcast('Claves de $yo contra ${sf.opponent.name}. Hoy previa en el canal, y hay mucho que contar.'),
        delFan('$yo contra ${sf.opponent.name}. Ese día no me llaméis.'),
      ] else
        delFan('¿Alguien sabe cuándo vuelve a competir $yo? Se le echa de menos.'),
      if (f.total > 0) deDatos('$yo: ${f.record} en $deporte.'),
      if (f.racha >= 3) deDatos('${f.racha} victorias seguidas para $yo. Pocos llevan una racha así ahora mismo en su peso.'),
      if (e.puesto == 0)
        deGonzalo('Le he preguntado a $yo qué se hace después de ganarlo todo. Me ha dicho a qué hora entrena mañana.')
      else if (e.puesto <= 15) ...[
        deDatos('$yo es ahora mismo el número ${e.puesto} de su peso en $deporte.'),
        delFan('Número ${e.puesto} y subiendo. Yo a $yo ya lo seguía antes.'),
      ] else
        delFan('Llevo tiempo siguiendo a $yo y cada vez está mejor. Acordaos de este nombre.'),
      delFan('Me he cruzado con $yo en el súper. Llevaba tres kilos de pollo y nada más.'),
      delFan('Mi hija se ha apuntado a $deporte por $yo. Yo solo pago la cuota.'),
      delPodcast('Pregunta de un oyente: ¿cuánto entrena $yo al día? Se lo preguntamos. Se rio.'),
    ];
  }

  /// Lo que llevas de año en el deporte del que vives, para los objetivos.
  MarcadorDeTemporada get marcadorDeTuDeporte {
    final Deporte d = deportePrincipal!;
    final f = fichaDe(d);
    final l = [for (final c in f.combates.skip(objetivosBaseHistorial.clamp(0, f.combates.length))) if (c.cuando ~/ 12 == objetivosAno && c.salio != Salio.nulo) c];
    int de(bool Function(CombateDeporte) que) => l.where(que).length;
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass);
    final bool manda = f.campeon || orgsDe(d).any((o) => o.nivel.index >= NivelDeOrg.nacional.index && mundoDeDeportes.trono(o.clave, cat)?.id == idDe(currentFighter));
    int alto = 0;
    for (final c in f.combates) {
      if (mesDeHoy - c.cuando <= 24) alto = max(alto, (orgDeDeporte(c.org)?.nivel.index ?? 0) + 1);
    }
    return MarcadorDeTemporada(
      victorias: de((c) => c.salio == Salio.gana),
      derrotas: de((c) => c.salio == Salio.pierde),
      peleas: l.length,
      finalizaciones: de((c) => c.salio == Salio.gana && c.antes),
      titulosGanados: de((c) => c.salio == Salio.gana && c.titulo),
      rango: manda ? 0 : tuPuestoEn(d) ?? 99,
      seguidores: currentFighter.socialMediaFollowers,
      prestigio: alto,
    );
  }

  /// Lo que se gana en el deporte del que vives. La usa `bolsaDeReferencia`: aquí
  /// había otra con ese nombre y, dentro de la partida, mandaba siempre la de la
  /// jaula.
  int get bolsaDeOtroDeporte => max(
      500, fichaDe(deportePrincipal!).contrato?.bolsa ?? siguientePasoEn(deportePrincipal!)?.org.paga ?? 2000);

  /// La universidad se acaba: hay que decidir.
  bool get seAcabaLaUniversidad => deportePrincipal == Deporte.universitaria && currentFighter.age >= kUltimoAnoDeUniversidad && scheduledFight == null;

  /// Una línea de cómo es la vida del que vive de esto.
  String comoSeViveDe(Deporte d) {
    final s = loQueEntraAlMes(d);
    if (s.cuanto > 0) return '${s.que}: ${enDolares(s.cuanto)} al mes.';
    return 'Vives de lo que cobras por combate.';
  }
}
