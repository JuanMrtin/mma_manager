import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

const _lw = 'Lightweight (155 lbs)';

void main() {
  for (final (v, rank) in [(6, 5), (9, 7), (15, 4)]) {
    test('ganar al #2 en la UFA ($v victorias, #$rank): el #2 queda detrás de ti', () {
      final yo = Fighter(name: 'Yo', nickname: '', age: 24, weightClass: _lw,
          striking: 85, grappling: 85, submissions: 84, takedownDefense: 85, power: 85, cardio: 85, chin: 85,
          discipline: 80, injuryProneness: 85, fightIq: 85, charisma: 70)
        ..wins = v ..losses = 1 ..rank = rank;
      final m = Manager(name: 'P', currentFighter: yo)
        ..initGlobalFighters(generateDatabase())
        ..isProfessional = true
        ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
        ..fightsLeftOnContract = 4;
      m.getLeagueRanking(m.currentLeague!);
      yo.rank = rank;
      final dos = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 2);
      m.checkAndUpdateChampion(true, dos);
      final l = m.getLeagueRanking(m.currentLeague!);
      final a = l.firstWhere((f) => f.name == 'Yo').rank;
      final b = l.firstWhere((f) => f.name == dos.name).rank;
      // ignore: avoid_print
      print('yo #$a, ${dos.name} #$b');
      expect(b, greaterThan(a));
      final ranks = [for (final f in l) if (f.rank >= 0 && f.rank <= 15) f.rank];
      expect(ranks.toSet().length, ranks.length, reason: 'puestos repetidos');
    });
  }
}
