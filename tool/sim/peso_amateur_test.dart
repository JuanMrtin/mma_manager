// Cuántos amateurs dan el peso en el Mundial Amateur: el cuerpo de una
// carrera nueva, el aviso corto del torneo y el pesaje. Se corre a mano:
//   flutter test --no-pub tool/sim/peso_amateur_test.dart
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('amateur: dar el peso en el IMAF', () {
    final db = generateDatabase();
    for (final metodo in [0, 1]) {
      for (final peso in [weightClasses[1], weightClasses[3], weightClasses[5]]) {
        int dan = 0, fallan = 0, hospital = 0;
        final pcts = <double>[];
        final rng = Random(7);
        for (int i = 0; i < 120; i++) {
          final yo = Fighter(
            name: 'Yo$i', nickname: '', age: 20 + rng.nextInt(6), weightClass: peso,
            striking: 50, grappling: 50, submissions: 50, takedownDefense: 50,
            power: 50, cardio: 50, chin: 50, discipline: 45 + rng.nextInt(30),
            injuryProneness: 70, fightIq: 50, charisma: 50,
          );
          final m = Manager(name: 'P', currentFighter: yo)..initGlobalFighters(db);
          final imaf = availableLeagues.firstWhere((l) => l.acronym == 'IMAF');
          m.currentLeague = imaf;
          m.isProfessional = false;
          final rival = m.mundo.firstWhere((f) => f.weightClass == peso);
          final int avances = 5 + rng.nextInt(4);
          int w = m.week, mo = m.month, y = m.year;
          for (int k = 0; k < avances; k++) {
            w++;
            if (w > 15) { w = 1; mo++; if (mo > 12) { mo = 1; y++; } }
          }
          m.scheduledFight = ScheduledFight(rival, w, mo, y, 0);
          while (m.scheduledFight != null && m.weeksUntilFight() > 0) {
            m.pendingEvent = null;
            m.currentOffer = null;
            m.advanceWeek();
          }
          if (m.scheduledFight == null) continue;
          pcts.add(m.planDeCorte(metodo).pct);
          final r = m.attemptWeightCut(metodo);
          if (r.startsWith('AL HOSPITAL')) {
            hospital++;
          } else if (r.startsWith('NO DAS EL PESO')) {
            fallan++;
          } else {
            dan++;
          }
        }
        pcts.sort();
        // ignore: avoid_print
        print('metodo $metodo $peso: dan $dan, fallan $fallan, hospital $hospital; '
            'corte mediana ${pcts[pcts.length ~/ 2].toStringAsFixed(1)}% p90 ${pcts[(pcts.length * 0.9).floor()].toStringAsFixed(1)}%');
      }
    }
  });
}
