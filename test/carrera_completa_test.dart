// La prueba más parecida a jugar: carreras enteras de 15 años con peleas reales
// del motor, decidiendo como un jugador. Cada test de fallo mira su trozo; este
// comprueba que todos siguen en pie a la vez y a lo largo del tiempo.
//
// Así se encontró que un sin ranking que ganaba a un #2 lo mandaba fuera del
// ranking: ningún test aislado lo veía.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

const _peso = 'Lightweight (155 lbs)';

class _Balance {
  final List<String> fallos = [];
  int anos = 0, lesiones = 0, kots = 0, galas = 0;
  int cinturones = 0, defensas = 0;
  int peleasUfaTop5 = 0, rivalesSinRanking = 0;
  int mejorPatrocinio = 0;
}

Manager _nuevaCarrera() {
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: 22, weightClass: _peso,
    striking: 80, grappling: 80, submissions: 78, takedownDefense: 80,
    power: 80, cardio: 82, chin: 82, discipline: 80,
    injuryProneness: 75, fightIq: 80, charisma: 75,
  )
    ..potentialCap = 95
    ..talent = 90;
  final liga = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 100000
    ..currentLeague = liga
    ..fightsLeftOnContract = 4
    ..contractSize = 4
    ..currentContractPurse = liga.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

void _decidirComoUnJugador(Manager m, Random rng) {
  final yo = m.currentFighter;
  if (m.pendingEvent != null) m.resolveEvent(optionA: rng.nextBool());
  final oferta = m.currentLeagueOffer;
  if (oferta != null) {
    // Dominando una liga menor se rechaza la renovación para que llamen de arriba.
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
  // Con los huecos llenos y dinero de sobra se compra otro: desde que un
  // patrocinio no se rescinde a medias, así se hace sitio para las grandes.
  if (m.precioDelHueco case final int precio when m.marcasLlenas && m.money > precio * 3) m.comprarHuecoDeMarca();
  if (m.pendingSponsorOffer != null) m.acceptSponsorOffer();
  m.pendingAgentOffer = null;
  m.pendingAgentRenewalOffer = null;
  for (final r in m.pendingRenewalOffers.toList()) {
    final idx = m.activeSponsors.indexWhere((c) => c.sponsor.name == r.sponsor.name);
    // Las marcas pequeñas se dejan caer cuando ya se puede aspirar a más.
    if (idx >= 0 && (m.repComercial < 80 || r.sponsor.monthlyIncome >= 8000)) m.renewSponsorContractAt(idx);
    m.pendingRenewalOffers.remove(r);
  }
}

void _pelear(Manager m, ScheduledFight pelea, _Balance b) {
  final yo = m.currentFighter;
  final rival = pelea.opponent;
  final bool porTitulo = m.esPeleaPorTitulo(rival);
  final bool eraCampeon = yo.rank == 0;
  final int rangoYo = yo.rank, rangoRival = rival.rank;
  final int v = yo.wins, d = yo.losses, e = yo.draws;

  if (pelea.boxeo) {
    m.resolverBoxeo(m.pelearBoxeo());
    return;
  }
  yo.resetFightStatus();
  rival.resetFightStatus();
  final motor = FightEngine()..maxRounds = m.asaltosDe(rival);
  while (!motor.isFinished) {
    motor.playNextMinute(
      yo, motor.decidirTactica(yo, rival, esLadoA: true),
      rival, motor.decidirTactica(rival, yo, esLadoA: false),
      cornerA: m.currentCorner, referee: m.assignedReferee,
    );
  }
  final bool gana = motor.wonBy(yo), empate = motor.isDraw;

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
    m.resolveKotsFight(gana, motor.winMethod);
    if (!m.isInKots) m.scheduledFight = null;
    m.advanceWeek();
    return;
  }

  m.resolveProfessionalFight(
    opponent: rival, playerWon: gana, isDraw: empate,
    winMethod: motor.winMethod, round: motor.asaltoFinal,
    finalPurse: pelea.basePurse, originalContractSize: m.contractSize,
    detalle: motor.resumenOficial, decisionPolemica: motor.decisionPolemica,
    bono: motor.bonoDeLaNoche(yo),
  );

  final bool sinResultado = motor.winMethod == 'NC';
  final String esperado = sinResultado ? 'NC' : (empate ? 'D' : (gana ? 'W' : 'L'));
  final registro = yo.history.first;
  if (registro.result != esperado) b.fallos.add('historial: ${registro.result}, debía ser $esperado');
  if (registro.opponentName != rival.name) b.fallos.add('historial con otro rival');
  if (registro.round > motor.maxRounds) b.fallos.add('asalto ${registro.round}');
  if (registro.ano == 0 || registro.media == 0) b.fallos.add('pelea sin fecha o sin nivel');
  if (motor.seLeenTarjetas && registro.detalle.isEmpty) b.fallos.add('decisión sin tarjetas');
  if (yo.wins != v + (gana ? 1 : 0)) b.fallos.add('victorias mal contadas');
  if (yo.losses != d + (!gana && !empate ? 1 : 0)) b.fallos.add('derrotas mal contadas');
  if (yo.draws != e + (empate && !sinResultado ? 1 : 0)) b.fallos.add('empates mal contados');

  if (porTitulo && gana) {
    if (eraCampeon) {
      b.defensas++;
    } else {
      b.cinturones++;
    }
    if (yo.rank != 0) b.fallos.add('ganó el título y su rango es ${yo.rank}');
  }
  if (eraCampeon && !gana && !empate && yo.rank == 0 && !pelea.superpelea) b.fallos.add('perdió y sigue de campeón');
  if (eraCampeon && empate && yo.rank != 0) b.fallos.add('un empate le quitó el cinturón');

  if (rangoYo <= 5 && m.ligaDelJugador?.acronym == 'UFA') {
    b.peleasUfaTop5++;
    if (rangoRival > 15) b.rivalesSinRanking++;
  }
}

void _comprobarCoronas(Manager m, _Balance b) {
  final liga = m.ligaDelJugador;
  if (liga == null || !Manager.ligaTieneTitulo(liga)) return;
  final coronas = m.getLeagueRanking(liga).where((f) => f.rank == 0).toList();
  if (coronas.length != 1) {
    b.fallos.add('${liga.acronym} con ${coronas.length} campeones');
    return;
  }
  // La categoría de hoy: un evento puede bajarte de división a mitad de carrera.
  final registro = m.getChampion(liga.acronym, m.currentFighter.weightClass);
  if (registro != null && registro.fighterName != coronas.first.name) {
    b.fallos.add('registro ${registro.fighterName} y ranking ${coronas.first.name}');
  }
  if (m.currentFighter.rank == 0 && coronas.first.name != m.currentFighter.name) {
    b.fallos.add('soy campeón y el ranking dice ${coronas.first.name}');
  }
}

_Balance _simular(int carreras) {
  final b = _Balance();
  for (int c = 0; c < carreras; c++) {
    // Con semilla: seis carreras son pocas para dejar a la suerte lo raro.
    sembrarAzar(100 + c);
    final rng = Random(100 + c);
    final m = _nuevaCarrera();
    final yo = m.currentFighter;
    final int anoInicial = m.year;
    bool enKots = false;

    for (int paso = 0; paso < 9000 && !m.isRetired && m.year < anoInicial + 15; paso++) {
      final motivo = m.forcedRetirementReason;
      if (motivo != null) {
        m.retire(motivo);
        break;
      }
      _decidirComoUnJugador(m, rng);
      if (m.isInKots && !enKots) b.kots++;
      enKots = m.isInKots;

      if (m.galaPendiente != null) {
        final gala = m.galaPendiente!;
        b.galas++;
        for (final p in gala.premios) {
          if (p.nominados.where((n) => n.eresTu).length != 1) b.fallos.add('gala sin el jugador');
        }
        m.galaPendiente = null;
      }

      final bool eraCampeon = yo.rank == 0 && m.ligaDelJugador != null;
      final int lesion = m.injuredWeeks;
      final pelea = m.scheduledFight;
      final String? ligaDeAntes = m.ligaDelJugador?.acronym;

      if (pelea != null && m.weeksUntilFight() <= 0 && m.injuredWeeks <= 0) {
        _pelear(m, pelea, b);
      } else if (m.injuredWeeks > 0) {
        m.descansarLesionado();
        if (m.injuredWeeks > lesion) b.fallos.add('lesión descansando de baja');
      } else if (m.fatigue > 45) {
        m.restFighter();
        if (m.injuredWeeks > lesion) b.fallos.add('lesión descansando');
      } else if (pelea != null) {
        m.conductCampWeekTrainingMulti([kJab, kCruzado]);
      } else {
        m.trainSubSkills([kJab, kDerribo]);
      }
      if (m.injuredWeeks > lesion && lesion == 0) b.lesiones++;

      final bool peleo = pelea != null && !identical(m.scheduledFight, pelea);
      if (eraCampeon && yo.rank != 0 && !peleo) {
        b.fallos.add('cinturón perdido sin pelear en ${m.year} (carrera $c, paso $paso): $ligaDeAntes -> '
            '${m.ligaDelJugador?.acronym} puesto ${yo.rank}, firmada ${pelea?.opponent.name}, edad ${yo.age}, '
            'noticias ${m.socialNewsFeed.take(6).join(' | ')}');
      }
      if (paso % 25 == 0) _comprobarCoronas(m, b);
      // Lo mejor que llegó a cobrar en la carrera, no lo que le queda al final.
      b.mejorPatrocinio = max(b.mejorPatrocinio, m.activeSponsors.fold(0, (a, s) => a + s.sponsor.monthlyIncome));
    }

    b.anos += m.year - anoInicial;
  }
  return b;
}

void main() {
  tearDown(() => sembrarAzar(null));
  test('los diez arreglos aguantan carreras enteras', () {
    final b = _simular(6);

    expect(b.fallos, isEmpty);
    expect(b.cinturones, greaterThan(0), reason: 'la muestra tiene que llegar al título');
    expect(b.lesiones / b.anos, lessThan(2.5), reason: '${b.lesiones} en ${b.anos} años');
    // Sale algo más que antes (lo pidió el dueño), pero sigue siendo cosa rara.
    expect(b.kots, lessThanOrEqualTo(7), reason: 'KOTS tiene que ser poco frecuente');
    expect(b.rivalesSinRanking, lessThanOrEqualTo(b.peleasUfaTop5 ~/ 20 + 1),
        reason: '${b.rivalesSinRanking} de ${b.peleasUfaTop5} peleas en el top 5 de la UFA');
    expect(b.mejorPatrocinio, greaterThan(50000), reason: 'una estrella cobra como tal');
    expect(b.galas, greaterThan(0), reason: 'quien gana títulos llega a la gala');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
