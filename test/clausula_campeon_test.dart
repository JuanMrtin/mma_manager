// La cláusula de campeón. Avisos del jugador: "voy 17-0 y soy campeón de
// Cage Warlords, cada vez que gano me suman una pelea restante de contrato" y
// "entonces solo puedo salir de la liga si pierdo, eso no debe ser así".
// Ahora: solo viene de serie en las grandes, no se ejerce sola (decides tú),
// sube la bolsa, como mucho dos veces, y siempre puedes dejar el cinturón
// vacante para irte.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/negociacion.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _peso = 'Lightweight (155 lbs)';

Manager _campeon() {
  final liga = availableLeagues.firstWhere((l) => l.acronym == 'PFC');
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 28, weightClass: _peso,
    striking: 85, grappling: 85, submissions: 85, takedownDefense: 85,
    power: 85, cardio: 85, chin: 85, discipline: 85,
    injuryProneness: 85, fightIq: 85, charisma: 70,
  )
    ..rank = 0
    ..wins = 17;
  for (int i = 0; i < 2; i++) {
    yo.history.insert(0, FightRecord(opponentName: 'R$i', result: 'W', method: 'KO', round: 1, leagueName: liga.name));
  }
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = liga
    ..fightsLeftOnContract = 0
    ..contractSize = 2
    ..currentContractPurse = 40000
    ..mercadoVivo = false;
  m.contrato = aperturaDeContrato(liga: liga.acronym, prestigio: liga.prestige, peleas: 2, total: 40000, tieneTitulo: true);
  m.leagueChampions['PFC_$_peso'] = LeagueChampion('PFC', _peso, 'Yo');
  return m;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('de serie solo en las grandes', () {
    expect(aperturaDeContrato(liga: 'CWL', prestigio: 62, peleas: 2, total: 12000, tieneTitulo: true).campeon, 0);
    expect(aperturaDeContrato(liga: 'PFC', prestigio: 88, peleas: 2, total: 40000, tieneTitulo: true).campeon, 1);
  });

  test('no se ejerce sola: decides tú; seguir sube la bolsa, y como mucho dos veces', () {
    final m = _campeon();
    m.evaluateContractRenewal(2);
    expect(m.clausulaPendiente, isTrue);
    expect(m.fightsLeftOnContract, 0, reason: 'no se alarga hasta que decides');
    m.aceptarClausulaDeCampeon();
    expect(m.clausulaPendiente, isFalse);
    expect(m.fightsLeftOnContract, 1);
    expect(m.currentContractPurse, 44000);
    m.fightsLeftOnContract = 0;
    m.evaluateContractRenewal(3);
    m.aceptarClausulaDeCampeon();
    m.fightsLeftOnContract = 0;
    m.evaluateContractRenewal(4);
    expect(m.clausulaPendiente, isFalse, reason: 'a la tercera toca negociar');
  });

  test('o dejas el cinturón vacante y te vas: el contrato acaba como cualquier otro', () {
    final m = _campeon();
    m.evaluateContractRenewal(2);
    final String t = m.dejarElCinturonEIrte();
    expect(t, contains('vacante'));
    expect(m.clausulaPendiente, isFalse);
    expect(m.currentFighter.rank, isNot(0));
    expect(m.leagueChampions['PFC_$_peso']?.fighterName, isNot('Yo'));
    // Te ofrecen renovar (o no); si dices que no, eres libre.
    if (m.currentLeagueOffer != null) {
      m.declineLeagueOffer();
    }
    expect(m.currentLeagueOffer?.league.acronym == 'PFC' && m.currentLeagueOffer!.isRenewal, isFalse);
  });

  test('la decisión pendiente se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _campeon();
    m.evaluateContractRenewal(2);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.clausulaPendiente, isTrue);
    expect(c.tamanoParaRenovar, 2);
  });
}
