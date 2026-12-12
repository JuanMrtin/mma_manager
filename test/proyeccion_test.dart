// La proyección de los peleadores del mundo. El jugador (noviembre de 2026):
// "haz que los peleadores tengan proyección, algunos más, otros menos, pero
// que vayan mejorando; no me vale que uno aparezca con 4-1 y 95 de media".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _en(String liga, {String peso = _peso}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 26, weightClass: peso,
    striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
    power: 75, cardio: 75, chin: 75, discipline: 75, injuryProneness: 80, fightIq: 75, charisma: 60,
  );
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 500
    ..contractSize = 500
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

void _pasarAnos(Manager m, int anos) {
  for (int i = 0; i < anos * 180; i++) {
    m.pendingEvent = null;
    m.currentOffer = null;
    m.injuredWeeks = 0;
    m.currentFighter.age = 26;
    m.advanceWeek();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cada peleador de la base tiene su techo: unos mucho, otros poco', () {
    final base = generateDatabase();
    final jovenes = base.where((f) => f.age <= 23 && f.wins + f.losses > 0).toList();
    final margenes = jovenes.map((f) => f.potentialCap - nivelDe(f)).toList()..sort();
    expect(margenes.first, lessThan(4), reason: 'hay jóvenes que ya están cerca de su techo');
    expect(margenes.last, greaterThan(14), reason: 'y joyas con mucho por crecer');
    // Siempre el mismo techo para el mismo peleador.
    final otra = {for (final f in generateDatabase()) f.name: f.potentialCap};
    for (final f in base.take(500)) {
      expect(otra[f.name], f.potentialCap, reason: f.name);
    }
    // Nadie por encima del mejor de la historia.
    expect(base.every((f) => f.potentialCap <= max(kTechoDelMundo, nivelDe(f).round())), isTrue);
  });

  test('los jóvenes mejoran poco a poco; los veteranos no', () {
    final rng = Random(3);
    final base = generateDatabase();
    final jovenes = base.where((f) => f.age <= 23).take(400).toList();
    final veteranos = base.where((f) => f.age >= 35).take(200).toList();
    final antesJ = {for (final f in jovenes) f.name: nivelDe(f)};
    final antesV = {for (final f in veteranos) f.name: nivelDe(f)};
    for (int a = 0; a < 3; a++) {
      for (final f in [...jovenes, ...veteranos]) {
        evolucionar(f, rng);
        f.age++;
      }
    }
    final subidas = [for (final f in jovenes) nivelDe(f) - antesJ[f.name]!];
    final media = subidas.reduce((a, b) => a + b) / subidas.length;
    expect(media, greaterThan(1.0), reason: 'en tres años los jóvenes mejoran');
    expect(subidas.reduce(max), lessThanOrEqualTo(12.5), reason: 'nadie da un salto de golpe (máximo 4 por año)');
    final bajadas = [for (final f in veteranos) nivelDe(f) - antesV[f.name]!];
    expect(bajadas.reduce((a, b) => a + b) / bajadas.length, lessThan(0));
  });

  test('el relleno de una división corta entra a su nivel, no a 90', () {
    // Pancrase no tiene pesados en la base: el juego rellena la división.
    final m = _en('PNK', peso: 'Heavyweight (265 lbs)');
    final pnk = availableLeagues.firstWhere((l) => l.acronym == 'PNK');
    final ranking = m.getLeagueRanking(pnk);
    expect(ranking, isNotEmpty);
    for (final f in ranking) {
      expect(f.mediaGeneral, lessThan(80), reason: '${f.name} ${f.wins}-${f.losses} con ${f.mediaGeneral}');
    }
    // Y en la UFA, una división llena, no se inventa a nadie.
    final m2 = _en('UFA');
    final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final reales = {...generateDatabase().map((f) => f.name), 'Yo'};
    expect(m2.getLeagueRanking(ufa).every((f) => reales.contains(f.name)), isTrue);
  });

  test('tras diez años, nadie con pocas peleas está en la élite', () {
    final m = _en('UFA');
    _pasarAnos(m, 10);
    final novatosElite = m.mundo.where((f) => f.wins + f.losses <= 6 && nivelDe(f) >= 88).toList();
    expect(novatosElite, isEmpty, reason: novatosElite.map((f) => '${f.name} ${f.wins}-${f.losses} ${nivelDe(f).round()}').join(', '));
    expect(m.mundo.map(nivelDe).reduce(max), lessThanOrEqualTo(kTechoDelMundo + 3));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
