// Aviso del jugador: "he ganado al #1 de AFL en mi tercera pelea profesional y
// me han situado el #2; después he ganado a un sin ranking y me han puesto el
// #11". Y: "a principio de la carrera a veces gano y me bajan del ranking".
//
// La AFL se reordenaba por victorias y estadísticas cada vez que se miraba el
// ranking, con el jugador dentro. Ganar al #1 no te hacía #1 si él llevaba más
// victorias en su carrera, y las peleas de fondo de los demás te adelantaban
// aunque tú siguieras ganando. Ahora se gana peleando, como en las demás ligas.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _debutante() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 22, weightClass: _peso,
    striking: 64, grappling: 64, submissions: 62, takedownDefense: 64,
    power: 63, cardio: 65, chin: 64, discipline: 70,
    injuryProneness: 75, fightIq: 63, charisma: 60,
  )
    ..rank = 99
    ..wins = 2;
  final afl = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = afl
    ..fightsLeftOnContract = 8
    ..contractSize = 8
    ..currentContractPurse = afl.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

void _gana(Manager m, Fighter rival) {
  m.resolveProfessionalFight(
    opponent: rival, playerWon: true, isDraw: false, winMethod: 'KO',
    round: 1, finalPurse: 800, originalContractSize: 8,
  );
}

int _miPuesto(Manager m) =>
    m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.name == 'Yo').rank;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('ganar al #1 te hace #1, y mirar el ranking no lo cambia', () {
    final m = _debutante();
    final uno = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
    // El #1 lleva muchas más victorias que el jugador: era lo que le dejaba #2.
    uno.wins = 30;

    _gana(m, uno);

    expect(_miPuesto(m), 1);
    expect(_miPuesto(m), 1, reason: 'volver a mirar el ranking lo reordenaba');
    expect(uno.rank, 2, reason: 'el derrotado baja justo detrás');
  });

  test('ganar a un sin ranking no te baja', () {
    final m = _debutante();
    final uno = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
    _gana(m, uno);

    final sinRanking = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 99);
    _gana(m, sinRanking);

    expect(_miPuesto(m), 1, reason: 'acababa #11 tras ganar a un sin ranking');
  });

  test('las peleas de fondo de los demás no te adelantan', () {
    final m = _debutante();
    final cinco = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 5);
    _gana(m, cinco);
    expect(_miPuesto(m), 5);

    // Los demás suman victorias y mejoran sin pelear contra el jugador.
    for (final f in m.getLeagueRanking(m.currentLeague!)) {
      if (f.name == 'Yo') continue;
      f.wins += 6;
      f.striking += 4;
      f.grappling += 4;
    }

    expect(_miPuesto(m), 5);
  });

  test('la AFL tiene campeón y puestos sin repetir', () {
    // "En AFL no sale campeón, sale 1, 2, 3..."
    final m = _debutante();
    final r = m.getLeagueRanking(m.currentLeague!);
    expect(r.where((f) => f.rank == 0), hasLength(1));
    final puestos = r.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
    expect(puestos, List.generate(puestos.length, (i) => i + 1));
  });

  test('el puesto del rival en la oferta es el mismo que en el ranking', () {
    // "El #1 de la oferta en el ranking en verdad es otro."
    final m = _debutante();
    final cinco = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 5);
    _gana(m, cinco);
    for (int i = 0; i < 6; i++) {
      int g = 0;
      m.currentOffer = null;
      while (m.currentOffer == null && g < 150) {
        m.pendingEvent = null;
        m.advanceWeek();
        g++;
      }
      // Una noche en otro peso trae a alguien de otra categoría, con su puesto.
      if (m.currentOffer!.peso != null) continue;
      final rival = m.currentOffer!.opponent;
      final enRanking = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.name == rival.name);
      expect(rival.rank, enRanking.rank, reason: rival.name);
    }
  });
}
