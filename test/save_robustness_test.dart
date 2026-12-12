// Perder una carrera por un guardado roto es lo peor que le puede pasar a este
// juego. Aquí se rompen guardados a propósito.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _clave = 'mma_manager_save_v1';
const _copia = 'mma_manager_save_backup_v1';

Fighter _f(String n) => Fighter(
      name: n, nickname: 'Test', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 65,
      injuryProneness: 70, fightIq: 72, charisma: 60,
    );

Manager _mgr() => Manager(name: 'P', currentFighter: _f('Yo'))
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..money = 12345
  ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la partida lleva la versión del formato', () async {
    await SaveGame.save(_mgr());
    final p = await SharedPreferences.getInstance();
    final d = jsonDecode(p.getString(_clave)!) as Map<String, dynamic>;
    expect(d['v'], SaveGame.version);
  });

  test('un guardado ilegible cae a la copia anterior', () async {
    final m = _mgr();
    await SaveGame.save(m);
    m.money = 99999;
    await SaveGame.save(m);

    final p = await SharedPreferences.getInstance();
    await p.setString(_clave, '{"fighter": {"nam');

    final cargada = await SaveGame.load();
    expect(cargada, isNotNull);
    expect(SaveGame.cargoLaCopia, isTrue);
    expect(cargada!.money, 12345, reason: 'la copia es el guardado anterior');
    expect(await SaveGame.getSummary(), isNotNull);
  });

  test('un guardado roto no pisa la copia buena', () async {
    final m = _mgr();
    await SaveGame.save(m);
    await SaveGame.save(m);
    final p = await SharedPreferences.getInstance();
    await p.setString(_clave, 'basura');

    await SaveGame.save(m);
    final copia = p.getString(_copia)!;
    expect(jsonDecode(copia), isA<Map<String, dynamic>>());
  });

  test('un campo que falta no tira la partida entera', () async {
    await SaveGame.save(_mgr());
    final p = await SharedPreferences.getInstance();
    final d = jsonDecode(p.getString(_clave)!) as Map<String, dynamic>;
    d.remove('cornerIdx');
    d.remove('rejected');
    (d['fighter'] as Map<String, dynamic>).remove('wins');
    await p.setString(_clave, jsonEncode(d));

    final cargada = await SaveGame.load();
    expect(cargada, isNotNull);
    expect(SaveGame.cargoLaCopia, isFalse);
    expect(cargada!.money, 12345);
  });

  test('los efectos del pesaje no se guardan pegados al peleador', () async {
    final m = _mgr();
    m.currentFighter.currentWeightKg = 76.5; // un 7,6% de agua: sin riesgo de hospital
    final int potencia = m.currentFighter.power;
    final int cardio = m.currentFighter.cardio;

    m.attemptWeightCut(1); // sauna: cuesta cardio
    expect(m.currentFighter.cardio, lessThan(cardio));
    await SaveGame.save(m);

    final cargada = (await SaveGame.load())!;
    expect(cargada.currentFighter.power, potencia);
    expect(cargada.currentFighter.cardio, cardio);
  });

  test('la marca de pelea en marcha sobrevive y se borra con la partida', () async {
    expect(await SaveGame.hayPeleaInterrumpida(), isFalse);
    await SaveGame.marcarPelea(true);
    expect(await SaveGame.hayPeleaInterrumpida(), isTrue);
    await SaveGame.marcarPelea(false);
    expect(await SaveGame.hayPeleaInterrumpida(), isFalse);

    await SaveGame.marcarPelea(true);
    await SaveGame.delete();
    expect(await SaveGame.hayPeleaInterrumpida(), isFalse);
  });

  test('una pelea terminada conserva su desenlace al recuperarla', () async {
    final a = _f('A');
    final b = _f('B');
    a.resetFightStatus();
    b.resetFightStatus();
    final e = FightEngine(rng: Random(11));
    while (!e.isFinished) {
      e.playNextMinute(a, Tactic.seekKnockout, b, Tactic.balanced);
    }

    await SaveGame.marcarPelea(true);
    await SaveGame.guardarDesenlace(e.desenlace(a));

    final guardado = await SaveGame.desenlaceGuardado();
    final recuperada = FightEngine()..aplicarDesenlace(guardado!, a, b);
    expect(recuperada.isFinished, isTrue);
    expect(recuperada.wonBy(a), e.wonBy(a));
    expect(recuperada.wonBy(b), e.wonBy(b));
    expect(recuperada.isDraw, e.isDraw);
    expect(recuperada.winMethod, e.winMethod);
    expect(recuperada.detalleFinal, e.detalleFinal);
    expect(recuperada.asaltoFinal, e.asaltoFinal);

    await SaveGame.marcarPelea(false);
    expect(await SaveGame.desenlaceGuardado(), isNull,
        reason: 'el desenlace no puede colarse en la pelea siguiente');
  });

  test('borrar la partida borra también la copia', () async {
    final m = _mgr();
    await SaveGame.save(m);
    await SaveGame.save(m);
    await SaveGame.delete();
    expect(await SaveGame.exists(), isFalse);
    expect(await SaveGame.load(), isNull);
  });

  test('el rival decide su plan según cómo va la pelea', () {
    final grappler = _f('G')..grappling = 90..striking = 60;
    final striker = _f('S')..striking = 90..grappling = 60..power = 90;
    grappler.resetFightStatus();
    striker.resetFightStatus();
    final e = FightEngine();

    expect(e.decidirTactica(grappler, striker, esLadoA: false), Tactic.takedownHeavy);
    expect(e.decidirTactica(striker, grappler, esLadoA: false), Tactic.seekKnockout);

    striker.currentHeadHealth = 20;
    expect(e.decidirTactica(striker, grappler, esLadoA: false), Tactic.keepDistance,
        reason: 'malherido, un striker se aleja');
  });

  test('con semilla una pelea se repite exacta', () {
    List<String> pelea(int semilla) {
      final a = _f('A');
      final b = _f('B');
      a.resetFightStatus();
      b.resetFightStatus();
      final e = FightEngine(rng: Random(semilla));
      final out = <String>[];
      while (!e.isFinished) {
        out.add(e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced));
      }
      return out;
    }

    expect(pelea(7), pelea(7));
  });

  test('una pelea nunca se queda con ganador sin terminar', () {
    for (int i = 0; i < 400; i++) {
      final a = _f('A');
      final b = _f('B');
      a.resetFightStatus();
      b.resetFightStatus();
      final e = FightEngine();
      while (!e.isFinished) {
        e.playNextMinute(a, Tactic.seekKnockout, b, Tactic.seekKnockout);
        expect(e.fightWinner == null || e.isFinished, isTrue);
      }
    }
  });
}
