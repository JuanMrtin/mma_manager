// La fase 4 en partidas largas (ESPECIFICACION_REALISMO.md): dos carreras con
// decisiones opuestas dan vidas distintas (escenario B), la partida rápida no
// agobia (I), y sin vida personal lo demás sigue entero (K).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/de_sparring.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/reputaciones.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';

import 'apoyo/mundo.dart';

/// Lo que ha pasado en una partida.
class _Vida {
  final Manager m;
  final Map<TipoDeHistoria, List<int>> empiezan = {};
  int sucesos = 0, maxAlMes = 0, meses = 0;
  _Vida(this.m);
}

void _perfil(Manager m, Perfil p) => m.opciones.realismo
  ..origen = p
  ..frecuencia = frecuenciaDe(p);

_Vida _vivir({required int semilla, required int anos, required bool Function(RandomEvent) decide, void Function(Manager)? antes}) {
  sembrarAzar(semilla);
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: 24, weightClass: kLigero, striking: 78, grappling: 78, submissions: 76, //
    takedownDefense: 78, power: 78, cardio: 80, chin: 80, discipline: 70, injuryProneness: 75, fightIq: 78, charisma: 75,
  );
  final liga = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..money = 90000
    ..currentLeague = liga
    ..fightsLeftOnContract = 99
    ..contractSize = 99
    ..currentContractPurse = liga.basePurse;
  yo.socialMediaFollowers = 60000;
  antes?.call(m);
  final v = _Vida(m);
  final Random r = Random(semilla);
  final int fin = m.year + anos;
  final Set<Historia> vistas = {};
  int mes = -1, esteMes = 0;
  for (int paso = 0; paso < 4000 && !m.isRetired && m.year < fin; paso++) {
    if (m.mesDeHoy != mes) {
      mes = m.mesDeHoy;
      esteMes = 0;
      v.meses++;
    }
    for (final h in m.historias.abiertas) {
      if (vistas.add(h)) (v.empiezan[h.tipo] ??= []).add(mes);
    }
    final RandomEvent? ev = m.pendingEvent;
    if (ev != null) {
      v.sucesos++;
      v.maxAlMes = max(v.maxAlMes, ++esteMes);
      m.resolveEvent(optionA: decide(ev));
    }
    m
      ..currentLeagueOffer = null
      ..pendingSponsorOffer = null
      ..pendingAgentOffer = null
      ..pendingAgentRenewalOffer = null
      ..galaPendiente = null
      ..injuredWeeks = 0;
    if (m.elEquipoTeEspera) {
      m.tecnicos
        ..oferta = null
        ..acabo = null;
    }
    if (m.sinEntrenador && m.tecnicos.aspirantes.isNotEmpty) m.elegirEntrenador(m.tecnicos.aspirantes.first);
    if (m.currentOffer != null) m.acceptOffer();
    final pelea = m.scheduledFight;
    if (pelea != null && m.weeksUntilFight() <= 0) {
      final bool gana = r.nextInt(100) < 62;
      m.resolveProfessionalFight(
        opponent: pelea.opponent, playerWon: gana, isDraw: false, winMethod: r.nextInt(3) == 0 ? 'KO/TKO' : 'Decisión Unánime', //
        round: 3, finalPurse: pelea.basePurse, originalContractSize: 99,
      );
    } else if (m.deSparring != null) {
      m.sesionDeSparring(Ritmo.conCabeza);
    } else {
      m.fatigue > 45 ? m.restFighter() : m.trainSubSkills(const ['jab']);
    }
  }
  sembrarAzar(null);
  return v;
}

void main() {
  test('a quien dice que sí, la vida le llega: pareja, boda e hijos en una carrera', () {
    // Con un 6 % fijo al mes y perdiendo el turno si había pasado otra cosa, en
    // doce años nadie se casaba, y separarse o pagar manutención no salía nunca.
    int casados = 0, padres = 0;
    for (final int s in const [3, 14, 25, 36]) {
      final m = _vivir(semilla: s, anos: 9, decide: (_) => true).m;
      if (m.vida.estado == EstadoSentimental.casado || m.vida.ex.isNotEmpty) casados++;
      if (m.vida.hijos > 0 || m.vida.bebeEnCamino > 0) padres++;
    }
    expect(casados, greaterThanOrEqualTo(3));
    expect(padres, greaterThanOrEqualTo(2));
    expect(ganasDeSeguir(0), lessThan(ganasDeSeguir(5)));
    expect(mesesParaSeguir(EstadoSentimental.casado, hijos: 1), greaterThan(mesesParaSeguir(EstadoSentimental.casado)));
  });

  test('dos carreras con decisiones opuestas acaban en vidas distintas', () {
    final si = _vivir(semilla: 22, anos: 6, decide: (_) => true);
    final no = _vivir(semilla: 22, anos: 6, decide: (_) => false);
    final a = si.m.casa, b = no.m.casa;
    // Lo que se ha ido haciendo de cada uno no se parece.
    int lejos = 0;
    for (final r in Rasgo.values) {
      lejos += ((a.manera[r] ?? 0) - (b.manera[r] ?? 0)).abs();
    }
    expect(lejos, greaterThan(12));
    expect(comoEres(a.manera).map((x) => x.$2).toSet(), isNot(comoEres(b.manera).map((x) => x.$2).toSet()));
    // Nada se repite antes de su enfriamiento.
    for (final v in [si, no]) {
      v.empiezan.forEach((t, l) {
        if (!t.deCasa) return;
        for (int i = 1; i < l.length; i++) {
          expect(l[i] - l[i - 1], greaterThanOrEqualTo(t.cada), reason: t.name);
        }
      });
      expect(v.empiezan.keys.where((t) => t.deCasa).length, greaterThanOrEqualTo(2));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('escenario B: quien toma malas decisiones baja, y puede volver', () {
    final v = _vivir(semilla: 4, anos: 1, decide: (_) => false);
    final m = v.m;
    m.casa.manera[Rasgo.lealtad] = -20;
    m.gestoAnte(Mirada.comercial, -25);
    expect(m.empujonDe(Mirada.comercial), lessThan(0.95));
    for (int i = 0; i < 60; i++) {
      m.month = i % 12 + 1;
      m.mesDeLosTuyos();
    }
    // Lo que se dice de ti se olvida; lo que eres, solo si haces otra cosa.
    expect(m.empujonDe(Mirada.comercial), 1);
    expect(m.casa.manera[Rasgo.lealtad], -20);
    m.asi(Rasgo.lealtad, 9);
    expect(m.casa.manera[Rasgo.lealtad], greaterThan(-20));
  });

  test('escenario I: la partida rápida progresa sin agobiar', () {
    final rapida = _vivir(semilla: 7, anos: 4, decide: (_) => true, antes: (m) => _perfil(m, Perfil.rapida));
    final todo = _vivir(semilla: 7, anos: 4, decide: (_) => true, antes: (m) => _perfil(m, Perfil.hiperrealista));
    expect(rapida.sucesos, lessThan(todo.sucesos));
    expect(rapida.maxAlMes, lessThanOrEqualTo(3));
    expect(todo.maxAlMes, lessThanOrEqualTo(6));
    final f = rapida.m.currentFighter;
    expect(f.history.length, greaterThan(4));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('escenario K: sin vida personal, lo demás sigue entero', () {
    final v = _vivir(semilla: 9, anos: 5, decide: (_) => true, antes: (m) {
      m.opciones.realismo
        ..poner(Sistema.vida, const Ajuste(activo: false))
        ..poner(Sistema.prensa, const Ajuste(profundidad: Profundidad.simple))
        ..poner(Sistema.archivo, const Ajuste());
    });
    expect(v.empiezan.keys.where((t) => t.deCasa), isEmpty);
    expect(v.empiezan, isNotEmpty);
    expect(v.m.vida.estado, EstadoSentimental.soltero);
    expect(v.m.casa.manera, isEmpty);
    expect(v.m.empujonDe(Mirada.comercial), 1);
    expect(v.m.currentFighter.history.length, greaterThan(5));
    expect(v.m.archivo.de(v.m.tuId), isNotEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
