// Medida, no test: cómo acaba el bolsillo de carreras enteras con la economía
// encendida y apagada (lib/economia.dart). Uso:
//   SEMILLAS=1,2,3 flutter test tool/sim/bolsillo_sim_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/economia.dart';
import 'package:mma_manager/economia_de_la_partida.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/eventos_texto.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'dart:convert';
import 'package:mma_manager/cuerpo.dart';
import 'package:mma_manager/campamento_de_elite.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _nuevaCarrera() {
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: 22, weightClass: _peso,
    striking: 78, grappling: 78, submissions: 76, takedownDefense: 78,
    power: 78, cardio: 80, chin: 80, discipline: 80,
    injuryProneness: 75, fightIq: 78, charisma: 75,
  )
    ..potentialCap = 92
    ..talent = 85;
  final liga = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = liga
    ..fightsLeftOnContract = 4
    ..contractSize = 4
    ..currentContractPurse = liga.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

bool gastar = false;
final Map<String, int> _salen = {};

void _gastar(Manager m) {
  if (m.isRetired) return;
  if (m.money > 300000 && m.servicioMedico != ServicioMedico.altoRendimiento) m.contratarServicio(ServicioMedico.altoRendimiento);
  if (m.puedePrepararElCampamento) {
    for (final n in [NivelDeCampamento.total, NivelDeCampamento.elite, NivelDeCampamento.profesional]) {
      if (n.index > m.nivelDelCampamento.index && m.money > 3 * m.costeDeSubirCampamento(n)) { m.elegirCampamento(n); break; }
    }
  }
  if (m.scheduledFight == null && m.currentFighter.age >= 31) {
    for (final t in [Tratamiento.cuello, Tratamiento.fisico]) {
      if (m.puedeTratamiento(t) && m.money > 4 * m.precioDe(t)) { m.hacerTratamiento(t); break; }
    }
  }
}

void _decidir(Manager m, Random rng) {
  if (gastar) _gastar(m);
  final yo = m.currentFighter;
  if (m.pendingEvent != null) {
    _salen[m.pendingEvent!.title] = (_salen[m.pendingEvent!.title] ?? 0) + 1;
    m.resolveEvent(optionA: rng.nextBool());
  }
  final oferta = m.currentLeagueOffer;
  if (oferta != null) {
    final bool dominaAbajo = oferta.isRenewal &&
        oferta.league.acronym != 'UFA' &&
        yo.wins - yo.losses >= 3 &&
        yo.rank != 0;
    if (dominaAbajo) {
      m.declineLeagueOffer();
    } else {
      m.acceptLeagueOffer();
    }
  }
  if (m.currentOffer != null) m.acceptOffer();
  if (m.pendingSponsorOffer != null) m.acceptSponsorOffer();
  m.pendingAgentOffer = null;
  m.pendingAgentRenewalOffer = null;
  for (final r in m.pendingRenewalOffers.toList()) {
    final idx = m.activeSponsors.indexWhere((c) => c.sponsor.name == r.sponsor.name);
    if (idx >= 0) m.renewSponsorContractAt(idx);
    m.pendingRenewalOffers.remove(r);
  }
}

void _pelear(Manager m, ScheduledFight pelea) {
  final yo = m.currentFighter;
  final rival = pelea.opponent;
  yo.resetFightStatus();
  rival.resetFightStatus();
  if (pelea.boxeo) {
    m.resolverBoxeo(m.pelearBoxeo());
    return;
  }
  final motor = FightEngine()..maxRounds = m.asaltosDe(rival);
  while (!motor.isFinished) {
    motor.playNextMinute(
      yo, motor.decidirTactica(yo, rival, esLadoA: true),
      rival, motor.decidirTactica(rival, yo, esLadoA: false),
      cornerA: m.currentCorner, referee: m.assignedReferee,
    );
  }
  if (pelea.nacional) {
    m.resolverPeleaNacional(
        gano: motor.wonBy(yo) && !motor.isDraw, empate: motor.isDraw, metodo: motor.winMethod, asalto: motor.asaltoFinal, rival: rival);
    return;
  }
  if (pelea.reality) {
    m.resolverPeleaDelReality(
        gano: motor.wonBy(yo) && !motor.isDraw, metodo: motor.winMethod, asalto: motor.asaltoFinal, rival: rival);
    return;
  }
  if (pelea.isKotsFight) {
    m.resolveKotsFight(motor.wonBy(yo), motor.winMethod);
    if (!m.isInKots) m.scheduledFight = null;
    m.advanceWeek();
    return;
  }
  final int comision = pelea.basePurse * m.currentAgent.feePercentage ~/ 100;
  m.resolveProfessionalFight(
    opponent: rival, playerWon: motor.wonBy(yo), isDraw: motor.isDraw,
    winMethod: motor.winMethod, round: motor.asaltoFinal,
    finalPurse: pelea.basePurse - comision, originalContractSize: m.contractSize,
    detalle: motor.resumenOficial, decisionPolemica: motor.decisionPolemica,
    bono: motor.bonoDeLaNoche(yo),
  );
}


void _carrera(int semilla, bool conEconomia) {
  sembrarAzar(semilla);
  final rng = Random(semilla);
  final m = _nuevaCarrera();
  if (!conEconomia) m.opciones.realismo.poner(Sistema.economia, const Ajuste(activo: false));
  _salen.clear();
  int ano = m.year, maxDeuda = 0, embargos = 0;
  final int fin = m.year + 16;
  final List<String> filas = [];
  for (int paso = 0; paso < 6000 && !m.isRetired && m.year < fin; paso++) {
    _decidir(m, rng);
    m.galaPendiente = null;
    final pelea = m.scheduledFight;
    if (pelea != null && m.weeksUntilFight() <= 0 && m.injuredWeeks <= 0) {
      _pelear(m, pelea);
    } else if (m.injuredWeeks > 0) {
      m.descansarLesionado();
    } else if (m.fatigue > 45) {
      m.restFighter();
    } else if (pelea != null) {
      m.conductCampWeekTrainingMulti([kJab, kCruzado]);
    } else {
      m.trainSubSkills([kJab, kDerribo]);
    }
    maxDeuda = max(maxDeuda, m.bolsillo.loQueDebes);
    if (m.bolsillo.embargo) embargos++;
    if (m.year != ano) {
      ano = m.year;
      filas.add('${(m.money / 1000).round()}k/${m.bolsillo.tren}/${m.mesesQueAguantas ?? "-"}');
    }
  }
  const mias = {'Un número que no conoces', 'Un sobre con ventanita', 'La cuenta', 'Un local en la esquina', 'Solo es una firma', 'Quién se queda', 'El que tenías en la pared', 'Un hombre con guantes blancos', 'El clavo sigue ahí'};
  // ignore: avoid_print
  print('s$semilla ${conEconomia ? "CON" : "SIN"} ${m.currentFighter.wins}-${m.currentFighter.losses} edad ${m.currentFighter.age} deuda máx ${maxDeuda ~/ 1000}k embargo $embargos | ${filas.join(" ")} | ${{for (final e in _salen.entries) if (mias.contains(e.key)) e.key: e.value}}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('el bolsillo de una carrera', () {
    for (final s in (Platform.environment['SEMILLAS'] ?? '1,2').split(',').map(int.parse)) {
      for (final bool con in [false, true]) {
        _carrera(s, con);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 8)));
}
