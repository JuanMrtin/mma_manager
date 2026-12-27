// Una carrera empezada y con dinero, para las pruebas de las inversiones.
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

import 'mundo.dart';

Manager carreraConDinero({int dinero = 5000000}) {
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: 26, weightClass: kLigero,
    striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
    power: 70, cardio: 70, chin: 70, discipline: 70,
    injuryProneness: 75, fightIq: 70, charisma: 70,
  )..potentialCap = 90;
  final liga = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..currentLeague = liga
    ..fightsLeftOnContract = 4
    ..contractSize = 4
    ..currentContractPurse = liga.basePurse
    ..money = dinero;
  m.currentLeagueOffer = null;
  return m;
}
