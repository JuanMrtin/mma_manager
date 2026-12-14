// Medida, no test (no está en test/): una estrella de la UFA que negocia a
// tope, año a año: bolsa por pelea, lo cobrado y su patrimonio contra el de los
// más ricos del mundo. Uso: flutter test tool/sim/estrella_dinero_test.dart.
// Resultados en DATABASE_AUDIT.md, "Las bolsas de las estrellas".
//
// Aviso del jugador (diciembre de 2026): "los sueldos de UFC cuando eres una
// estrella son demasiado altos; Topuria cobrará 3-4 millones por pelea, no
// mucho más; que no deje negociar tanto; los más ricos tienen 2-3 millones y
// yo 1000 millones".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/negociacion.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _estrella() {
  final yo = Fighter(
    name: 'Estrella Prueba', nickname: '', age: 24, weightClass: _peso,
    striking: 92, grappling: 92, submissions: 90, takedownDefense: 92,
    power: 92, cardio: 92, chin: 92, discipline: 90,
    injuryProneness: 85, fightIq: 92, charisma: 92,
  )
    ..potentialCap = 98
    ..talent = 95
    ..wins = 12
    ..socialMediaFollowers = 800000;
  final liga = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = liga
    ..fightsLeftOnContract = 4
    ..contractSize = 4
    ..currentContractPurse = liga.basePurse
    ..money = 50000;
  yo.leagueTag = liga.acronym;
  m.currentLeagueOffer = null;
  return m;
}

void _decidir(Manager m, Random rng) {
  if (m.pendingEvent != null) m.resolveEvent(optionA: rng.nextBool());
  final o = m.currentLeagueOffer;
  if (o != null) {
    // Negocia a tope: pide lo máximo razonable cada ronda.
    if (Manager.sePuedeNegociar(o)) {
      for (int i = 0; i < 5; i++) {
        final mesa = m.mesaDe(o);
        if (mesa.cerrada) break;
        m.proponerEnLaMesa(maximoRazonable(mesa));
      }
    }
    m.acceptLeagueOffer();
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

int _maxBolsa = 0;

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
  if (pelea.isKotsFight || pelea.nacional || pelea.reality) {
    m.scheduledFight = null;
    return;
  }
  _maxBolsa = max(_maxBolsa, pelea.basePurse);
  final int comision = pelea.basePurse * m.currentAgent.feePercentage ~/ 100;
  m.resolveProfessionalFight(
    opponent: rival, playerWon: motor.wonBy(yo), isDraw: motor.isDraw,
    winMethod: motor.winMethod, round: motor.asaltoFinal,
    finalPurse: pelea.basePurse - comision, originalContractSize: m.contractSize,
    detalle: motor.resumenOficial, decisionPolemica: motor.decisionPolemica,
    bono: motor.bonoDeLaNoche(yo),
  );
}

String _m(int v) => '${(v / 1e6).toStringAsFixed(2)}M';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('una estrella de la UFA, doce años', () {
    for (final semilla in [1, 2, 3]) {
      final rng = Random(semilla);
      final m = _estrella();
      _maxBolsa = 0;
      final int inicio = m.year;
      int anoVisto = m.year;
      for (int paso = 0; paso < 8000 && !m.isRetired && m.year < inicio + 12; paso++) {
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
          final c = m.cuentasAnoPasado;
          final (lista, puesto) = m.listaDeLosMasRicos(cuantos: 3);
          final otros = lista.where((f) => !f.tuya).map((f) => _m(f.dinero)).join(' ');
          // ignore: avoid_print
          print('s$semilla ${anoVisto - inicio + 1}º ${m.ligaDelJugador?.acronym ?? '-'} #${m.currentFighter.rank} '
              '${m.currentFighter.wins}-${m.currentFighter.losses} contrato ${_m(m.currentContractPurse)} '
              'max ${_m(_maxBolsa)} | bolsas ${_m(c['Bolsas'] ?? 0)} bonos ${_m(c['Bonos'] ?? 0)} '
              'marcas ${_m(c['Patrocinios'] ?? 0)} | patrimonio ${_m(m.patrimonioNeto)} (#$puesto) | ricos $otros');
          if (semilla == 1 && anoVisto - inicio + 1 == 10) {
            // ignore: avoid_print
            print('  cuentas: ${c.map((k, v) => MapEntry(k, (v / 1000).round()))}');
          }
          anoVisto = m.year;
        }
      }
    }
  });
}
