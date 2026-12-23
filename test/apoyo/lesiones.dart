// Lo que comparten las pruebas de lesiones, partidas en varios archivos para
// que corran a la vez.
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

Fighter peleador(int resistencia) => Fighter(
      name: 'Yo', nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70,
      power: 69, cardio: 71, chin: 70, discipline: 70,
      injuryProneness: resistencia, fightIq: 70, charisma: 65,
    );

Manager profesional(int resistencia, List<Fighter> db) {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: peleador(resistencia))
    ..initGlobalFighters(db)
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 99
    ..currentContractPurse = l.basePurse
    ..money = 900000;
  m.currentLeagueOffer = null;
  m.currentGym = starterGym;
  m.currentFighter.initSubSkills();
  return m;
}

/// Lesiones por año entrenando hasta [umbral] de fatiga y descansando después.
double lesionesPorAno(int resistencia, double umbral, List<Fighter> db,
    {int anos = 30}) {
  int lesiones = 0;
  for (int c = 0; c < anos; c++) {
    final m = profesional(resistencia, db);
    for (int i = 0; i < 180; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      final antes = m.injuredWeeks;
      if (m.injuredWeeks > 0 || m.fatigue >= umbral) {
        m.restFighter();
      } else {
        m.trainSubSkills(['jab']);
      }
      if (m.injuredWeeks > antes) lesiones++;
    }
  }
  return lesiones / anos;
}
