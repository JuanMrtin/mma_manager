// Aviso del jugador: "si soy doble campeón o campeón con muchas defensas, si
// me quitan el cinturón es normal que me den la revancha automática".
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

const _fw = 'Featherweight (145 lbs)';

/// El jugador, campeón del pluma de la UFA con [defensas] defensas.
Manager _campeon(int defensas) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 29, weightClass: _fw,
    striking: 88, grappling: 88, submissions: 86, takedownDefense: 88, power: 88, cardio: 88, chin: 88,
    discipline: 85, injuryProneness: 85, fightIq: 88, charisma: 70,
  )
    ..wins = 22
    ..losses = 2;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 5;
  for (final f in m.mundo.where((f) => f.weightClass == _fw && f.leagueTag == 'UFA' && f.rank == 0)) {
    f.rank = 1;
  }
  yo.rank = 0;
  m.leagueChampions['UFA_$_fw'] = LeagueChampion('UFA', _fw, 'Yo', monthWon: 1, yearWon: 2025)..defenses = defensas;
  m.getLeagueRanking(m.currentLeague!);
  return m;
}

Fighter _aspirante(Manager m) =>
    m.mundo.firstWhere((f) => f.weightClass == _fw && f.leagueTag == 'UFA' && f.rank == 1);

/// Avanza hasta que llega una oferta de pelea.
void _hastaLaOferta(Manager m) {
  for (int g = 0; g < 400 && m.currentOffer == null; g++) {
    m.pendingEvent = null;
    m.currentLeagueOffer = null;
    m.advanceWeek();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(3);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('el campeón con tres defensas que pierde el cinturón tiene la revancha inmediata', () {
    final m = _campeon(3);
    final rival = _aspirante(m);
    m.checkAndUpdateChampion(false, rival);
    expect(m.currentFighter.rank, isNot(0));
    expect(m.revanchaPorElTitulo, rival.name);
    _hastaLaOferta(m);
    // La revancha, si sigue siendo campeón; si lo perdió entretanto, ya no hay.
    final campeon = m.mundo.firstWhere((f) => f.weightClass == _fw && f.leagueTag == 'UFA' && f.rank == 0);
    if (campeon.name != rival.name) {
      expect(m.revanchaPorElTitulo, isNull);
    } else if (m.interinoDeTuDivision != null) {
      // Con el campeón de baja se pelea por el interino y la revancha espera.
      expect(m.revanchaPorElTitulo, rival.name);
    } else {
      expect(m.currentOffer?.opponent.name, rival.name);
      expect(m.esPeleaPorTitulo(m.currentOffer!.opponent), isTrue);
    }
  });

  test('si antes de la revancha pierde con otro, ya no hay revancha', () {
    final m = _campeon(3);
    final rival = _aspirante(m);
    m.checkAndUpdateChampion(false, rival);
    final otro = m.mundo.firstWhere((f) => f.weightClass == _fw && f.leagueTag == 'UFA' && f.rank == 5);
    m.checkAndUpdateChampion(false, otro);
    expect(m.revanchaPorElTitulo, isNull);
  });

  test('el doble campeón también la tiene', () {
    final m = _campeon(0)..rangosEnOtrosPesos['Lightweight (155 lbs)'] = 0;
    final rival = _aspirante(m);
    m.checkAndUpdateChampion(false, rival);
    expect(m.revanchaPorElTitulo, rival.name);
  });

  test('un campeón con una defensa no: vuelve a la cola', () {
    final m = _campeon(1);
    m.checkAndUpdateChampion(false, _aspirante(m));
    expect(m.revanchaPorElTitulo, isNull);
  });

  test('la revancha pendiente sobrevive a guardar y cargar', () async {
    final m = _campeon(4);
    final rival = _aspirante(m);
    m.checkAndUpdateChampion(false, rival);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.revanchaPorElTitulo, rival.name);
  });
}
