// Una carrera que se juega sola viviendo de cualquier deporte: entrena, se
// apunta a lo siguiente, firma y compite. La usan las pruebas y las medidas.
import 'dart:math';

import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/vivir_del_deporte.dart';

import 'mundo.dart';

/// Un chaval que empieza en [d].
Manager vidaEn(Deporte d, {int edad = 18, String pais = 'España', int talento = 88, String peso = kLigero, int base = 60}) {
  final yo = Fighter(name: 'Juan Prueba', nickname: '', age: edad, weightClass: peso, striking: base, grappling: base, submissions: base,
      takedownDefense: base, power: base + 4, cardio: base + 8, chin: 72, discipline: 78, injuryProneness: 72, fightIq: base, charisma: 60)
    ..potentialCap = talento
    ..socialMediaFollowers = 500;
  final m = Manager(name: 'P', currentFighter: yo)
    ..paisDelJugador = pais
    ..initGlobalFighters(mundoDe({peso}))
    ..money = 3000;
  m.empezarEn(d);
  return m;
}

/// Lo que decide quien juega solo. [alSuceso] puede contestar por su cuenta.
class JuegaSolo {
  final Manager m;
  final Random r;
  final Map<String, int> sucesos = {};
  final bool Function(RandomEvent e)? alSuceso;
  /// Si busca lo siguiente, o solo cumple lo que ya tiene firmado.
  final bool busca;
  int parados = 0;
  JuegaSolo(this.m, int semilla, {this.alSuceso, this.busca = true}) : r = Random(semilla);

  void peleaDeMma() {
    final sf = m.scheduledFight!;
    final f = m.currentFighter;
    if (sf.nacional || sf.reality || sf.isKotsFight) {
      m.scheduledFight = null;
      return;
    }
    f.resetFightStatus();
    sf.opponent.resetFightStatus();
    m.prepararRival();
    final e = FightEngine()..maxRounds = m.asaltosDe(sf.opponent);
    while (!e.isFinished) {
      e.playNextMinute(f, e.decidirTactica(f, sf.opponent, esLadoA: true), sf.opponent, e.decidirTactica(sf.opponent, f, esLadoA: false), cornerA: m.currentCorner, referee: m.assignedReferee);
    }
    final bool gano = e.wonBy(f);
    if (!m.isProfessional) {
      m.scheduledFight = null;
      m.resolveAmateurFight(gano, FightRecord(opponentName: sf.opponent.name, result: gano ? 'W' : 'L', method: e.winMethod, round: e.asaltoFinal, leagueName: m.currentLeague?.name ?? ''));
      return;
    }
    m.resolveProfessionalFight(opponent: sf.opponent, playerWon: gano, isDraw: e.isDraw, winMethod: e.winMethod, round: e.asaltoFinal, finalPurse: sf.basePurse, originalContractSize: m.contractSize,
        detalle: e.resumenOficial, decisionPolemica: e.decisionPolemica, bono: e.bonoDeLaNoche(f));
    m.scheduledFight = null;
  }

  /// Un paso: lo que toque hoy.
  void paso({void Function()? antes}) {
    antes?.call();
    if (m.pendingEvent case final RandomEvent e) {
      sucesos[e.title] = (sucesos[e.title] ?? 0) + 1;
      if (alSuceso?.call(e) ?? false) return;
      m.decidir(e.orden[r.nextInt(e.orden.length)]);
      return;
    }
    if (m.currentLeagueOffer != null) m.acceptLeagueOffer();
    if (m.currentOffer != null) m.acceptOffer();
    m
      ..pendingSponsorOffer = null
      ..pendingAgentOffer = null
      ..pendingAgentRenewalOffer = null;
    if (m.scheduledFight case final sf? when m.weeksUntilFight() <= 0) {
      sf.boxeo ? m.resolverBoxeo(m.pelearBoxeo(rng: r)) : peleaDeMma();
      return;
    }
    if (m.deportePrincipal case final Deporte d?) {
      for (final x in m.losDeportes.abiertas) {
        if (x.estado == EstadoDeSolicitud.prueba && m.injuredWeeks == 0) m.hacerLaPrueba(x, rng: r);
        if (x.propuesta != null && m.trabaParaFirmar(x) == null) m.firmarPropuesta(x);
      }
      if (busca && m.scheduledFight == null && m.losDeportes.abiertas.isEmpty && m.injuredWeeks == 0) {
        final p = m.siguientePasoEn(d);
        if (p != null && p.ya) {
          m.buscarEn(p.org, Via.tu, rng: r);
        } else {
          // Mientras tanto, lo que haya por debajo.
          final o = [for (final o in orgsDe(d)) if (o.criterio != Acceso.taquilla && m.trabaPara(o) == null && m.loQuePide(o).every((q) => q.tienes)) o]..sort((a, b) => b.nivel.index.compareTo(a.nivel.index));
          if (o.isNotEmpty) m.buscarEn(o.first, Via.tu, rng: r);
        }
      }
    }
    final int hoy = m.currentAbsWeek;
    final Deporte? d = m.deportePrincipal;
    final claves = d == null ? [kJab, kDerribo, kSprawl] : [for (final k in disciplina(d).cuenta.keys) if (m.currentFighter.subSkills.containsKey(k)) k]..shuffle(r);
    if (m.injuredWeeks > 0) {
      m.descansarLesionado();
    } else if (m.fatigue > 50) {
      m.restFighter();
    } else {
      m.trainSubSkills(claves.take(2).toList());
    }
    if (m.currentAbsWeek == hoy) {
      parados++;
      m.advanceWeek();
    }
    if (m.money < -4000) m.money = 500;
  }

  void anos(int n, {void Function()? cadaPaso}) {
    final int fin = m.currentAbsWeek + n * 180;
    int igual = 0, antes = -1;
    while (m.currentAbsWeek < fin && !m.isRetired) {
      igual = m.currentAbsWeek == antes ? igual + 1 : 0;
      antes = m.currentAbsWeek;
      if (igual > 60) throw StateError('parado en ${m.month}/${m.year}: ${m.pendingEvent?.title} ${m.scheduledFight?.opponent.name}');
      paso(antes: cadaPaso);
    }
  }
}
