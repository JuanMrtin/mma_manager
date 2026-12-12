// El cruce al kickboxing (lib/kickboxing.dart): la tubería del boxeo con
// patadas, a tres asaltos, y su propio récord. Propuesta elegida por el
// jugador en diciembre de 2026.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/boxeo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/kickboxing.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f({int nivel = 85}) => Fighter(
      name: 'Yo', nickname: '', age: 30, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: 70, submissions: 60, takedownDefense: 80,
      power: nivel, cardio: nivel, chin: nivel, discipline: 80,
      injuryProneness: 75, fightIq: nivel, charisma: 80,
    );

Manager _en(String acronimo) {
  final m = Manager(name: 'P', currentFighter: _f()..rank = 3)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == acronimo)
    ..fightsLeftOnContract = 3
    ..money = 0;
  m.currentLeagueOffer = null;
  return m;
}

Fighter _rival(Boxeador b, String peso) => Fighter(
      name: b.nombre, nickname: b.apodo, age: 30, weightClass: peso,
      striking: b.nivel, grappling: 20, submissions: 10, takedownDefense: 30, power: b.pegada, cardio: 90,
      chin: b.mandibula, discipline: 85, injuryProneness: 75, fightIq: b.nivel, charisma: 70,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a tres asaltos, sin suelo, con patadas; y se gana más que en el boxeo', () {
    int gana = 0;
    const int n = 200;
    for (int i = 0; i < n; i++) {
      final m = _en('UFA')..boxeadorFirmado = i % kKickboxers.length;
      final b = kKickboxers[m.boxeadorFirmado];
      m.scheduledFight = ScheduledFight(_rival(b, m.currentFighter.weightClass), m.week + 1, m.month, m.year, 500000)
        ..boxeo = true
        ..kick = true;
      expect(m.nocheDeBoxeo, 'Noche de kickboxing');
      final ResultadoBoxeo r = m.pelearBoxeo(rng: Random(i));
      expect(r.asalto, inInclusiveRange(1, 3));
      expect(r.asaltos.length, lessThanOrEqualTo(3));
      if (r.gano) gana++;
      m.resolverBoxeo(r);
      expect(m.modsDeCorte, isEmpty);
      expect(m.scheduledFight, isNull);
    }
    expect(gana / n, inInclusiveRange(0.08, 0.6), reason: 'difícil, pero más a tu alcance que el boxeo: $gana de $n');
    // El golpeo de MMA vale más en el kickboxing que en el boxeo.
    final f = _f();
    expect(nivelDeKickboxing(f), greaterThan(nivelDeBoxeo(f)));
  });

  test('suma a su propio récord, no al de MMA ni al de boxeo, y se guarda', () async {
    final m = _en('PFC')..boxeadorFirmado = 0;
    m.scheduledFight = ScheduledFight(_rival(kKickboxers[0], m.currentFighter.weightClass), m.week, m.month, m.year, 400000)
      ..boxeo = true
      ..kick = true;
    final int w = m.currentFighter.wins, l = m.currentFighter.losses;
    const r = ResultadoBoxeo(
        gano: true, empate: false, metodo: 'KO', asalto: 2, asaltos: ['x'], tarjetas: [(0, 0), (0, 0), (0, 0)],
        caidasTuyas: 0, caidasSuyas: 2, cabeza: 80);
    m.resolverBoxeo(r);
    expect(m.victoriasKick, 1);
    expect(m.victoriasBoxeo + m.derrotasBoxeo, 0);
    expect(m.currentFighter.wins, w);
    expect(m.currentFighter.losses, l);
    expect(m.money, greaterThan(0));
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.recordKick, '1-0');
  });

  test('llaman a los pegadores con nombre, no a los luchadores ni a los de abajo', () {
    expect(leLlamanDelKickboxing(puesto: 5, prestigio: 70, seguidores: 80000, edad: 29, striking: 82, grappling: 65),
        isTrue);
    expect(leLlamanDelKickboxing(puesto: 5, prestigio: 70, seguidores: 80000, edad: 29, striking: 75, grappling: 85),
        isFalse, reason: 'un luchador');
    expect(leLlamanDelKickboxing(puesto: 5, prestigio: 40, seguidores: 80000, edad: 29, striking: 82, grappling: 65),
        isFalse, reason: 'liga pequeña');
    expect(bolsaDeKickboxing(0), 250000);
    expect(bolsaDeKickboxing(100000000), 2000000);
  });
}
