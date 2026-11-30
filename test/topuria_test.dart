// Aviso del jugador: "he ganado a Topuria, que era el contendiente #1, y la
// siguiente pelea me lo ofrecen como campeón; no ha pasado ni un mes. Creo que
// es porque hay un Ilia Topuria y un Ilia Topurava".
//
// Eran dos cosas a la vez:
//  1. Las peleas simuladas por el título cogían como aspirante al primero del
//     top 5 que no fueras tú, aunque acabara de perder contigo. Ganaba el
//     cinturón por detrás y, siendo tú el #1, te tocaba él.
//  2. El editor de nombres renombraba a los peleadores del mundo al cargar,
//     pero no el historial ni el registro de campeones: el rival al que
//     acababas de ganar dejaba de contar como reciente.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _aspirante() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: _peso,
    striking: 90, grappling: 90, submissions: 90, takedownDefense: 90,
    power: 90, cardio: 90, chin: 90, discipline: 80,
    injuryProneness: 80, fightIq: 90, charisma: 70,
  )
    ..rank = 2
    ..wins = 20;
  final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = ufa
    ..fightsLeftOnContract = 8
    ..contractSize = 8
    ..currentContractPurse = ufa.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

Fighter _gana(Manager m) {
  final uno = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
  m.resolveProfessionalFight(
    opponent: uno, playerWon: true, isDraw: false, winMethod: 'KO',
    round: 1, finalPurse: 1, originalContractSize: 8,
  );
  return uno;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('quien acaba de perder contigo no gana el cinturón por detrás', () {
    for (int k = 0; k < 25; k++) {
      final m = _aspirante();
      final campeonAntes = m.getChampion('UFA', _peso)!.fighterName;
      final derrotado = _gana(m);
      expect(m.currentFighter.rank, 1);

      // Medio año sin firmar nada: las peleas simuladas siguen corriendo.
      for (int s = 0; s < 26; s++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
        final campeon = m.getChampion('UFA', _peso)!.fighterName;
        expect(campeon, isNot(derrotado.name),
            reason: 'acababa de perder contigo y ya era campeón');
        if (m.currentFighter.rank == 1) {
          expect(campeon, campeonAntes,
              reason: 'siendo tú el aspirante #1, el cinturón no se juega sin ti');
        }
      }
    }
  });

  test('el editor renombra también lo que la partida recuerda', () async {
    final m = _aspirante();
    final derrotado = _gana(m);
    final String antes = derrotado.name;
    final String campeon = m.getChampion('UFA', _peso)!.fighterName;

    // El editor guarda por el nombre del juego: con el paquete de los reales
    // puesto, el que se ve es otro.
    String original(String visible) {
      final f = m.mundo.firstWhere((f) => f.name == visible);
      return f.nombreOriginal ?? f.name;
    }

    await NameOverrides.poner(original(antes), 'Rival Renombrado');
    await NameOverrides.poner(original(campeon), 'Campeón Renombrado');
    m.renombrarPeleadores(NameOverrides.aplicarAPeleadores(m.mundo));

    expect(m.currentFighter.history.first.opponentName, 'Rival Renombrado');
    expect(m.getChampion('UFA', _peso)!.fighterName, 'Campeón Renombrado');
    expect(m.historiaDelCinturon('UFA', _peso).first.nombre, 'Campeón Renombrado');
    expect(m.mundo.where((f) => f.name == antes), isEmpty,
        reason: 'el mismo peleador con dos nombres');

    // Y como rival reciente sigue contando: no te lo vuelven a ofrecer ya.
    for (int i = 0; i < 3; i++) {
      int g = 0;
      m.currentOffer = null;
      while (m.currentOffer == null && g < 60) {
        m.pendingEvent = null;
        m.advanceWeek();
        g++;
      }
      expect(m.currentOffer?.opponent.name, isNot('Rival Renombrado'));
    }
    await NameOverrides.borrarTodo();
  });
}
