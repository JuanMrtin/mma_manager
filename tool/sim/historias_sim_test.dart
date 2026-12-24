// Medida, no test: cada cuánto salen las historias (lib/historias.dart) y de qué
// tipo, en carreras enteras de un peleador que decide al azar.
// Uso: flutter test tool/sim/historias_sim_test.dart. ANOS y CARRERAS se cambian
// por variables de entorno.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/de_sparring.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';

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
  // NIVEL: cuánto menos sabe que el de siempre (para carreras más modestas).
  final int menos = int.parse(Platform.environment['NIVEL'] ?? '0');
  yo
    ..striking -= menos
    ..grappling -= menos
    ..submissions -= menos
    ..takedownDefense -= menos
    ..potentialCap -= menos ~/ 2;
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


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final int anos = int.parse(Platform.environment['ANOS'] ?? '12');
  final int carreras = int.parse(Platform.environment['CARRERAS'] ?? '4');
  // OPCION: siempre la misma (0 o 1), para comparar vidas opuestas.
  final int? fijo = int.tryParse(Platform.environment['OPCION'] ?? '');
  // Para medir por partes a la vez.
  final int desde = int.parse(Platform.environment['DESDE'] ?? '1');
  test('cada cuánto salen', () {
    final Map<TipoDeHistoria, int> tipos = {for (final t in TipoDeHistoria.values) t: 0};
    int sucesos = 0, etapas = 0, total = 0;
    final List<int> porAno = [];
    final List<String> niveles = [];
    for (int s = desde; s < desde + carreras; s++) {
      sembrarAzar(s);
      final rng = Random(s);
      final m = _nuevaCarrera();
      final int inicio = m.year;
      int ano = m.year, deEsteAno = 0;
      final Set<Historia> vistas = {};
      Map<Historia, String> antes = {};
      double ritmo = 0;
      // En qué año de carrera pasa cada cosa de tu vida.
      final Map<String, int> vivido = {};
      final Set<String> exs = {};
      int pasos = 0;
      for (int paso = 0; paso < 6000 && !m.isRetired && m.year < inicio + anos; paso++) {
        ritmo += m.ritmoDeMejora;
        void ya(String que, bool si) => si ? vivido.putIfAbsent(que, () => m.year - inicio + 1) : null;
        ya('pareja', m.vida.estado.index >= EstadoSentimental.pareja.index);
        ya('boda', m.vida.estado == EstadoSentimental.casado);
        ya('hijo', m.vida.hijos > 0);
        ya('manutención', m.vida.manutencion > 0);
        if (m.vida.ex.isNotEmpty) exs.add(m.vida.ex);
        pasos++;
        for (final h in m.historias.abiertas) {
          if (vistas.add(h)) tipos[h.tipo] = tipos[h.tipo]! + 1;
        }
        if (m.pendingEvent != null) {
          antes = {for (final h in m.historias.abiertas) h: '${h.etapa} ${h.toca}'};
          m.decidir(fijo ?? rng.nextInt(m.pendingEvent!.optionC == null ? 2 : 3));
          sucesos++;
          deEsteAno++;
          final ahora = {for (final h in m.historias.abiertas) h: '${h.etapa} ${h.toca}'};
          if (antes.entries.any((e) => ahora[e.key] != e.value)) etapas++;
        }
        final oferta = m.currentLeagueOffer;
        if (oferta != null) {
          final yo = m.currentFighter;
          oferta.isRenewal && oferta.league.acronym != 'UFA' && yo.wins - yo.losses >= 3 && yo.rank != 0
              ? m.declineLeagueOffer()
              : m.acceptLeagueOffer();
        }
        if (m.currentOffer != null) m.acceptOffer();
        m
          ..pendingSponsorOffer = null
          ..pendingAgentOffer = null
          ..pendingAgentRenewalOffer = null
          ..galaPendiente = null;
        final pelea = m.scheduledFight;
        if (pelea != null && m.weeksUntilFight() <= 0 && m.injuredWeeks <= 0) {
          _pelear(m, pelea);
        } else if (m.deSparring != null) {
          m.sesionDeSparring(rng.nextBool() ? Ritmo.aTope : Ritmo.conCabeza);
        } else if (m.injuredWeeks > 0) {
          m.descansarLesionado();
        } else if (m.fatigue > 45) {
          m.restFighter();
        } else if (pelea != null) {
          m.conductCampWeekTrainingMulti([kJab, kCruzado]);
        } else {
          m.trainSubSkills([kJab, kDerribo]);
        }
        if (m.year != ano) {
          ano = m.year;
          total++;
          porAno.add(deEsteAno);
          deEsteAno = 0;
        }
      }
      final f = m.currentFighter;
      niveles.add('${f.age} años ${((f.striking + f.grappling + f.submissions + f.takedownDefense + f.fightIq) / 5).toStringAsFixed(1)}'
          ' (techo ${f.potentialCap}, movido ${[for (final t in m.consecuencias.techo) t.cuanto]}; ritmo medio ${(ritmo / pasos).toStringAsFixed(3)}; cerrados ${m.consecuencias.cerrados.length}); cariño ${m.carinoQueDejas}, títulos ${f.titleWins}: ${m.loQueQuedaDeTi}\n  VIDA (año en que pasa): $vivido; rupturas ${exs.length}; hijos ${m.vida.hijos}; confianza ${m.vida.confianza}; ${nombreDelEstado(m.vida.estado)}');
    }
    sembrarAzar(null);
    // ignore: avoid_print
    print('nivel al acabar: ${niveles.join('\n')}');
    // ignore: avoid_print
    print('$total años | sucesos al año ${(sucesos / total).toStringAsFixed(1)} (el que más, ${porAno.reduce(max)}) | '
        'de historias ${(etapas / total).toStringAsFixed(1)} | historias al año '
        '${(tipos.values.reduce((a, b) => a + b) / total).toStringAsFixed(1)}\n${tipos.map((k, v) => MapEntry(k.name, v))}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
