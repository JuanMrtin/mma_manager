// Medida, no test (no está en test/): carreras enteras de quien gasta en el
// servicio médico, los tratamientos y los campamentos frente a quien ahorra.
// Uso: flutter test tool/sim/carrera_dinero_test.dart. Resultados en
// DATABASE_AUDIT.md, "El dinero, con sentido".
//
// Aviso del jugador: "los patrocinios de 5.000 al mes son mucho; el dinero tiene
// que estar apretado, como en la vida real de un peleador". En su partida tenía
// 284.000 dólares en la AFL al segundo año.
//
// Carreras que empiezan en la AFL con lo que trae una carrera nueva, decidiendo
// como un jugador (sin ver anuncios), y las cuentas de cada año por concepto.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fight_engine.dart';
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
  if (m.pendingEvent != null) m.resolveEvent(optionA: rng.nextBool());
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

class _Fin { final int edad; final int w; final int l; final int dinero; final String motivo; final Map<String,int> gastos; _Fin(this.edad,this.w,this.l,this.dinero,this.motivo,this.gastos); }
final List<_Fin> fines = [];

class _Ano {
  final int ano;
  final String liga;
  final int dinero;
  final Map<String, int> cuentas;
  _Ano(this.ano, this.liga, this.dinero, this.cuentas);
}

/// Una carrera de [anos] años. Devuelve las cuentas de cada año cerrado.
List<_Ano> _carrera(int semilla, int anos) {
  final rng = Random(semilla);
  final m = _nuevaCarrera();
  final int inicio = m.year;
  final List<_Ano> out = [];
  int anoVisto = m.year;
  for (int paso = 0; paso < 6000 && !m.isRetired && m.year < inicio + anos; paso++) {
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
    if (m.year != anoVisto) {
      out.add(_Ano(anoVisto, m.ligaDelJugador?.acronym ?? '-', m.money, Map.of(m.cuentasAnoPasado)));
      anoVisto = m.year;
    }
  }
  final Map<String,int> g = {};
  for (final a in out) { for (final k in ['Servicio médico','Tratamientos','Campamento']) { g[k] = (g[k] ?? 0) + (a.cuentas[k] ?? 0); } }
  fines.add(_Fin(m.currentFighter.age, m.currentFighter.wins, m.currentFighter.losses, m.money, m.isRetired ? m.retirementReason : 'sigue', g));
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('gastar o no gastar', () {
    for (final g in [false, true]) {
      gastar = g;
      fines.clear();
      for (final s in [1, 2, 3, 4, 5, 6]) {
        _carrera(s, 20);
      }
      for (final f in fines) {
        // ignore: avoid_print
        print('${g ? "GASTA" : "AHORRA"} edad ${f.edad} ${f.w}-${f.l} saldo ${(f.dinero / 1000).round()}k gastos ${f.gastos.map((k, v) => MapEntry(k, v ~/ 1000))} | ${f.motivo.length > 60 ? f.motivo.substring(0, 60) : f.motivo}');
      }
    }
  });
}
