// Una estrella de la UFA con pegada y mucho tirón, para el cinturón simbólico y
// el entrenador de La Casa.
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

import 'mundo.dart';

Manager estrellaDeLaUfa({int rank = 4}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 29, weightClass: kLigero,
    striking: 88, grappling: 70, submissions: 68, takedownDefense: 82, power: 85, cardio: 82, chin: 82,
    discipline: 80, injuryProneness: 100, fightIq: 82, charisma: 90,
  )
    ..wins = 22
    ..losses = 2
    ..socialMediaFollowers = 50000000;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 10
    ..contractSize = 10
    ..currentContractPurse = 300000
    ..money = 1000000;
  m.currentLeagueOffer = null;
  m.getLeagueRanking(m.currentLeague!);
  yo.rank = rank;
  return m;
}

/// Avanza hasta que se cumpla [hasta], sin contestar lo demás. Si sube el
/// ranking o baja mucho, se le deja en [rank].
bool avanzarHasta(Manager m, bool Function() hasta, {int tope = 900, int rank = 4}) {
  for (int g = 0; g < tope; g++) {
    if (hasta()) return true;
    m.pendingEvent = null;
    m.historias.abiertas.clear();
    m.currentOffer = null;
    m.currentFighter.rank = rank;
    m.interinosDeLiga.clear();
    m.advanceWeek();
  }
  return hasta();
}
