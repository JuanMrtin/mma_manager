// Medida, no test: cada cuánto le hacen una oferta a quien trabaja contigo, por
// qué y cómo acaba (lib/oferta_al_tecnico.dart), en carreras enteras de quien
// decide al azar. Con VER=1, además, la historia de cada una.
// Uso: flutter test tool/sim/tecnicos_sim_test.dart (ANOS, CARRERAS, DESDE, VER).
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/de_sparring.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/oferta_al_tecnico.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';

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
  m.primasDeMarcas(gano: motor.wonBy(yo) && !motor.isDraw, finalizo: false, empate: motor.isDraw);
  m.trasPelearContraSuPeleador(rival, gano: motor.wonBy(yo));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final env = Platform.environment;
  final int anos = int.parse(env['ANOS'] ?? '12');
  final int carreras = int.parse(env['CARRERAS'] ?? '4');
  final int desde = int.parse(env['DESDE'] ?? '1');
  test('cada cuánto y cómo', () {
    final Map<Final, int> finales = {for (final f in Final.values) f: 0};
    final Map<Motivo, int> motivos = {for (final f in Motivo.values) f: 0};
    int total = 0, principal = 0, enfrente = 0, escenas = 0;
    int subidas = 0, subidasQueNoSirven = 0;
    final List<String> diario = [];
    final Set<String> nombres = {}, giros = {}, sucesos = {}, ecos = {};
    final Map<OfertaAlTecnico, String> charlas = {};
    for (int s = desde; s < desde + carreras; s++) {
      sembrarAzar(s);
      final rng = Random(s);
      final m = _nuevaCarrera()
        ..currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia')
        ..currentStaff = availableStaff[1 + s % 3];
      diario.add('--- Carrera $s: ${m.entrenadorPrincipal!.toRow()}');
      nombres.add(m.entrenadorPrincipal!.nombre);
      final int inicio = m.year;
      int ano = m.year;
      String ultimo = '', subido = '';
      for (int paso = 0; paso < 6000 && !m.isRetired && m.year < inicio + anos; paso++) {
        if (m.pendingEvent != null) {
          if (m.pendingEvent!.title.contains('otra esquina')) enfrente++;
          if (m.cuerpoTecnico.any((x) => m.pendingEvent!.title.contains(x.$1)) || m.tecnicos.fuera.any((x) => m.pendingEvent!.title.contains(x.nombre))) {
            sucesos.add(m.pendingEvent!.title);
            escenas++;
          }
          m.resolveEvent(optionA: rng.nextBool());
        }
        // Quien juega cuida el dinero: aquí no se mide la ruina.
        if (m.money < 15000) m.money = 15000;
        final a = m.tecnicos.acabo;
        if (a != null) {
          // «Se va» sale dos veces si espera a la pelea.
          final String cual = '${a.quien}${a.fin}';
          if (cual != ultimo) {
            finales[a.fin] = finales[a.fin]! + 1;
            motivos[a.motivo] = motivos[a.motivo]! + 1;
            if (a.principal) principal++;
            if (subido == a.quien) {
              subidas++;
              if (a.seVa) subidasQueNoSirven++;
            }
            subido = '';
          }
          ultimo = cual;
          diario.add('${m.month}/${m.year} ${a.quien} (${a.papel}) ${a.fin.name} por ${a.motivo.name}: «${a.frase}» '
              '${a.cobraba}->${a.cobra} | ${a.cambia.join(' ')}');
          m.tecnicos.acabo = null;
        }
        final o = m.tecnicos.oferta;
        if (o != null && o.sePuedeHablar) {
          final int que = rng.nextInt(12);
          if (que == 0 && o.rondas == 0) {
            m.darleTuBendicion();
          } else if (que == 1) {
            m.irteTambien();
          } else if (que == 2 && rng.nextInt(3) == 0) {
            m.echarle();
          } else if (que == 3) {
            m.pedirTiempo();
          } else if (que > 4) {
            if (rng.nextBool()) m.preguntarQuePasa();
            if (rng.nextInt(4) == 0) m.llamarALosOtros();
            if (rng.nextInt(4) == 0) m.pedirAUnCompanero();
            if (rng.nextInt(4) == 0) m.recordarleLoVuestro();
            if (m.tecnicos.oferta != null) {
              final t = o.trato.copia();
              if (rng.nextBool()) t.plus = max(t.plus, ((o.ofrecen - o.base) * (0.5 + rng.nextDouble())).round());
              final g = m.gestosPara(o);
              if (g.isNotEmpty && rng.nextBool()) t.gestos.add(g[rng.nextInt(g.length)]);
              if (t.plus > o.antes.plus) subido = o.quien;
              m.ponerSobreLaMesa(t);
              m.dejarQueLoPiense();
            }
          }
          if (o.giros.isNotEmpty || o.fase == Fase.pensando) charlas[o] = o.dicho.map((x) => x.$2).join(' / ');
        }
        if (o != null) for (final g in o.giros) giros.add(g);
        if (m.sinEntrenador && m.tecnicos.aspirantes.isNotEmpty) {
          m.elegirEntrenador(m.tecnicos.aspirantes[rng.nextInt(3)]);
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
        }
      }
      for (final x in m.tecnicos.fuera) {
        ecos.addAll(x.ecos);
      }
      final f = m.currentFighter;
      final double nivel = (f.striking + f.grappling + f.submissions + f.takedownDefense + f.fightIq) / 5;
      diario.add('    acaba en ${m.currentLeague?.acronym}, dinero ${m.money}, nivel ${nivel.toStringAsFixed(1)}, '
          'suena ${m.loQueSuenas.toStringAsFixed(2)}');
    }
    sembrarAzar(null);
    final int n = finales.values.reduce((a, b) => a + b);
    final String detalle = env['VER'] == null ? '' : '${diario.join('\n')}\n${charlas.values.map((x) => '    $x').join('\n')}\n';
    // ignore: avoid_print
    print('$detalle$total años, $n historias (una cada ${(total / max(1, n)).toStringAsFixed(1)} años), '
        '$principal de quien te entrena | con subida se van igual $subidasQueNoSirven de $subidas | '
        'en la otra esquina $enfrente\n${finales.map((k, v) => MapEntry(k.name, v))}\n'
        '${motivos.map((k, v) => MapEntry(k.name, v))}\n${nombres.join(', ')}\n'
        'escenas $escenas: ${sucesos.join(' · ')}\ngiros: ${giros.join(', ')}\necos: ${ecos.join(', ')}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
