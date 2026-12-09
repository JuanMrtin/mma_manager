// Tres avisos del jugador con la misma raíz:
//  · "Me he ido de la UFC y he tenido que volver: ninguna otra promotora me
//    ofrece nada. Deberían pelearse por mí, que soy una leyenda."
//  · "Si pierdo mucho en la UFC está bien que no me renueven, pero después solo
//    me ofrece la UFC. Que me tenga que ir a otra promotora y, con una racha,
//    me vuelvan a llamar. Ahora la UFC no me ofrece y ninguna otra tampoco."
//  · "He perdido la Contender Series y ninguna promotora me ofrece contrato."
//
// La regla de "no retroceder de liga con récord positivo" se aplicaba sin
// margen siendo agente libre: tras pisar la UFA no quedaba ninguna otra liga.
// La Contender Series contaba como liga de carrera. Y un corte no dejaba marca.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

Manager _libre({required List<String> ligas, int nivel = 86, int victorias = 20, int derrotas = 3}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 30, weightClass: 'Lightweight (155 lbs)',
    striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
    power: nivel, cardio: nivel, chin: nivel, discipline: 80,
    injuryProneness: 85, fightIq: nivel, charisma: 80,
  )
    ..wins = victorias
    ..losses = derrotas;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..firstLeagueOfferSent = true
    ..currentLeague = null;
  m.currentLeagueOffer = null;
  // Su carrera, de la más reciente a la más antigua.
  for (final ac in ligas) {
    final l = availableLeagues.firstWhere((x) => x.acronym == ac);
    m.currentFighter.history.add(FightRecord(
        opponentName: 'Rival $ac', result: 'W', method: 'KO', round: 1, leagueName: l.name));
  }
  return m;
}

/// Las ligas que le ofrecen contrato en [veces] intentos de quedar libre: la
/// oferta y las que pujan con ella. Solo con la oferta, la UFA salía primero
/// ocho de cada diez veces y, una de cada catorce, las doce eran suyas.
Set<String> _ofertas(Manager Function() crear, {int veces = 12}) {
  final Set<String> ligas = {};
  for (int i = 0; i < veces; i++) {
    final m = crear();
    int g = 0;
    while (m.currentLeagueOffer == null && g < 200) {
      m.pendingEvent = null;
      m.advanceWeek();
      g++;
    }
    final oferta = m.currentLeagueOffer;
    if (oferta != null) ligas.addAll([oferta.league.acronym, for (final o in oferta.otras) o.league.acronym]);
  }
  return ligas;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('una leyenda que deja la UFA recibe ofertas de las grandes, no solo de la UFA', () {
    final ofertas = _ofertas(() {
      final m = _libre(ligas: ['UFA', 'UFA', 'UFA', 'PFC', 'ACL'])..bonusReputation = 160;
      // Se fue: la UFA lo deja en la nevera un tiempo.
      m.rachaParaVolver['UFA'] = 0;
      return m;
    });
    expect(ofertas.difference({'UFA'}), isNotEmpty,
        reason: 'tras pasar por la UFA no quedaba ninguna otra liga posible: $ofertas');
  });

  test('si la UFA te corta, no vuelve hasta que ganes seguido en otra parte', () {
    Manager cortado({required int racha}) {
      final m = _libre(ligas: ['UFA', 'UFA', 'UFA', 'PFC'], victorias: 18, derrotas: 6)
        ..bonusReputation = 160;
      m.rachaParaVolver['UFA'] = 3;
      m.currentFighter.winStreak = racha;
      return m;
    }

    final sinRacha = _ofertas(() => cortado(racha: 0));
    expect(sinRacha, isNot(contains('UFA')), reason: 'te acaba de cortar');
    expect(sinRacha, isNotEmpty, reason: 'y aun así alguien te ficha: $sinRacha');

    final conRacha = _ofertas(() => cortado(racha: 3), veces: 30);
    expect(conRacha, contains('UFA'), reason: 'con tres victorias seguidas te vuelve a llamar: $conRacha');
  });

  test('perder la Contender Series no deja sin ofertas', () {
    final ofertas = _ofertas(() {
      final m = _libre(ligas: ['DWC', 'OKT', 'OKT', 'OKT', 'CWL'], nivel: 76, victorias: 11, derrotas: 2);
      m.currentFighter.history.first.result = 'L';
      m.dwcsCompleted = true;
      return m;
    });
    expect(ofertas, isNotEmpty, reason: 'nadie le ofrecía contrato');
    expect(ofertas, isNot(contains('DWC')));
  });

  test('la marca de la liga que te cortó sobrevive a cerrar la app', () async {
    final m = _libre(ligas: ['UFA']);
    m.rachaParaVolver['UFA'] = 3;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.rachaParaVolver['UFA'], 3);
  });
}
