// El azar con semilla: una partida de prueba se puede repetir igual.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _huella(int semilla) {
  sembrarAzar(semilla);
  final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
  final yo = Fighter(
    name: 'Jugador Prueba', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
    striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70,
    discipline: 70, injuryProneness: 75, fightIq: 70, charisma: 60,
  );
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 5
    ..contractSize = 5
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  for (int i = 0; i < 200; i++) {
    m.pendingEvent = null;
    m.currentOffer = null;
    m.advanceWeek();
  }
  int suma = 7;
  for (final f in m.mundo) {
    suma = (suma * 31 + f.wins * 7 + f.losses * 3 + f.rank + f.name.length) & 0x3fffffff;
  }
  return '$suma ${m.money} ${m.socialNewsFeed.take(5).join('|')}';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));

  test('con la misma semilla sale el mismo mundo; con otra, otro', () {
    final uno = _huella(7);
    expect(_huella(7), uno);
    expect(_huella(8), isNot(uno));
  });

  test('nadie pide azar por su cuenta', () {
    final malos = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final ruta = f.path.replaceAll('\\', '/');
      if (!ruta.endsWith('.dart') || ruta.endsWith('lib/azar.dart') || ruta.contains('/traduccion/')) continue;
      final lineas = f.readAsLinesSync();
      for (int i = 0; i < lineas.length; i++) {
        if (lineas[i].trimLeft().startsWith('//')) continue;
        if (RegExp(r'(?<![\w.])Random\(\)|\.shuffle\(\)').hasMatch(lineas[i])) malos.add('$ruta:${i + 1}');
      }
    }
    expect(malos, isEmpty, reason: 'usar nuevoAzar() (lib/azar.dart)');
  });
}
