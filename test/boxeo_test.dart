// El cruce al boxeo (lib/boxeo.dart): perder es lo normal, ganar es historia,
// y no toca el récord de MMA.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/boxeo.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

Fighter _f({int nivel = 85}) => Fighter(
      name: 'Yo', nickname: '', age: 30, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: 80, submissions: 70, takedownDefense: 80,
      power: nivel, cardio: nivel, chin: nivel, discipline: 80,
      injuryProneness: 75, fightIq: nivel, charisma: 80,
    );

void main() {
  test('una estrella del MMA pierde casi siempre; ganar pasa, pero poco', () {
    final rng = Random(5);
    int gana = 0, antes = 0;
    for (int i = 0; i < 2000; i++) {
      final r = simularBoxeo(_f(), kBoxeadores[i % kBoxeadores.length], rng);
      if (r.gano) gana++;
      if (r.antesDelLimite) antes++;
      expect(r.asaltos, isNotEmpty);
    }
    expect(gana / 2000, inInclusiveRange(0.03, 0.30));
    expect(antes / 2000, inInclusiveRange(0.03, 0.6), reason: 'hay KO y hay decisiones');
    int normal = 0;
    for (int i = 0; i < 2000; i++) {
      if (simularBoxeo(_f(nivel: 70), kBoxeadores[i % kBoxeadores.length], rng).gano) normal++;
    }
    expect(normal, lessThan(gana), reason: 'cuanto mejor pegas, más opciones');
  });

  test('la noche de boxeo paga, suma al récord de boxeo y no al de MMA', () {
    final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final m = Manager(name: 'P', currentFighter: _f()..rank = 1)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = ufa
      ..fightsLeftOnContract = 3
      ..money = 0;
    m.currentLeagueOffer = null;
    m.boxeadorFirmado = 0;
    m.scheduledFight = ScheduledFight(_f(), m.week, m.month, m.year, 5000000)..boxeo = true;
    expect(m.esPeleaPorTitulo(m.scheduledFight!.opponent), isFalse);
    final int victorias = m.currentFighter.wins, derrotas = m.currentFighter.losses;
    const r = ResultadoBoxeo(
        gano: false, empate: false, metodo: 'TKO', asalto: 9, asaltos: ['x'], tarjetas: [(0, 0), (0, 0), (0, 0)],
        caidasTuyas: 2, caidasSuyas: 0, cabeza: 10);
    m.resolverBoxeo(r);
    expect(m.derrotasBoxeo, 1);
    expect(m.currentFighter.wins, victorias);
    expect(m.currentFighter.losses, derrotas);
    expect(m.money, greaterThan(3000000), reason: 'la bolsa, menos lo que se queda la UFA');
    expect(m.money, lessThan(5000000));
    expect(m.suspendido, isTrue, reason: 'un TKO en boxeo también lo suspende la comisión');
    expect(m.scheduledFight, isNull);
  });

  Manager enLa(String acronimo) {
    final m = Manager(name: 'P', currentFighter: _f()..rank = 1)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == acronimo)
      ..fightsLeftOnContract = 3
      ..money = 0;
    m.currentLeagueOffer = null;
    return m;
  }

  // Aviso del jugador: "que la pelea se simule igual que la de MMA pero con
  // reglas de boxeo".
  test('el motor en modo boxeo: doce asaltos de tres minutos, solo puños y la cuenta', () {
    int gana = 0, antes = 0, seLevanta = 0;
    const int n = 300;
    for (int i = 0; i < n; i++) {
      final m = enLa('UFA')..boxeadorFirmado = i % kBoxeadores.length;
      final b = kBoxeadores[m.boxeadorFirmado];
      final rival = Fighter(
        name: b.nombre, nickname: b.apodo, age: 30, weightClass: m.currentFighter.weightClass,
        striking: b.nivel, grappling: 20, submissions: 10, takedownDefense: 30, power: b.pegada, cardio: 90,
        chin: b.mandibula, discipline: 85, injuryProneness: 75, fightIq: b.nivel, charisma: 70,
      );
      m.scheduledFight = ScheduledFight(rival, m.week + 1, m.month, m.year, 5000000)..boxeo = true;
      final int golpeo = m.currentFighter.striking;
      final ResultadoBoxeo r = m.pelearBoxeo(rng: Random(i));
      expect(m.currentFighter.striking, lessThan(golpeo), reason: 'el golpeo de MMA vale menos en el boxeo');
      expect(r.asalto, inInclusiveRange(1, 12));
      expect(r.asaltos.length, lessThanOrEqualTo(12));
      if (r.gano) gana++;
      if (r.antesDelLimite) antes++;
      if (!r.antesDelLimite && r.caidasTuyas + r.caidasSuyas > 0) seLevanta++;
      m.resolverBoxeo(r);
      // Al acabar, el golpeo vuelve a ser el suyo (la semana que pasa puede
      // subirlo entrenando, nunca dejarlo rebajado).
      expect(m.modsDeCorte, isEmpty);
      expect(m.currentFighter.striking, greaterThanOrEqualTo(golpeo));
    }
    expect(gana / n, inInclusiveRange(0.02, 0.40), reason: 'lo normal es perder: $gana de $n');
    expect(antes / n, inInclusiveRange(0.05, 0.85), reason: 'hay KO y hay decisiones: $antes de $n');
    expect(seLevanta, greaterThan(0), reason: 'en boxeo el que cae se levanta a la cuenta');

    // Sin derribos ni suelo, y asaltos de tres minutos.
    final e = FightEngine(rng: Random(1))
      ..boxeo = true
      ..maxRounds = 12;
    final a = _f(), b = _f(nivel: 70)..grappling = 95;
    a.resetFightStatus();
    b.resetFightStatus();
    int minutos = 0;
    while (!e.isFinished) {
      e.playNextMinute(a, Tactic.takedownHeavy, b, Tactic.takedownHeavy);
      minutos++;
      expect(e.isFightOnGround, isFalse);
    }
    expect(e.takedownsA + e.takedownsB, 0);
    expect(e.minutosPorAsalto, 3);
    if (e.winMethod == 'DEC' || e.winMethod == 'DRAW') expect(minutos, 36);
  });

  test('desde la UFA, la llamada es de UFA Boxing y la noche no es de la UFA', () {
    final m = enLa('UFA');
    m.scheduledFight = ScheduledFight(_f(), m.week + 1, m.month, m.year, 5000000)..boxeo = true;
    expect(m.nocheDeBoxeo, startsWith('UFA Boxing '));
    final otra = enLa('PFC');
    otra.scheduledFight = ScheduledFight(_f(), otra.week + 1, otra.month, otra.year, 5000000)..boxeo = true;
    expect(otra.nocheDeBoxeo, 'Noche de boxeo');
  });

  test('solo llaman a las estrellas de las grandes', () {
    expect(leLlamanDelBoxeo(puesto: 0, prestigio: 100, seguidores: 900000, edad: 30), isTrue);
    expect(leLlamanDelBoxeo(puesto: 9, prestigio: 100, seguidores: 900000, edad: 30), isFalse);
    expect(leLlamanDelBoxeo(puesto: 0, prestigio: 30, seguidores: 900000, edad: 30), isFalse);
    expect(leLlamanDelBoxeo(puesto: 0, prestigio: 100, seguidores: 50000, edad: 30), isFalse);
  });
}
