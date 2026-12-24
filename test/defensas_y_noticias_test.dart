// Dos avisos del jugador:
//  · "He hecho dos defensas y en el ranking pone que he hecho 0; al retirarme sí."
//    La defensa se sumaba a la ficha, no al registro del cinturón que enseña
//    el ranking.
//  · "En una noticia dicen que pierdo y caigo al #4, y en el ranking salgo el #3."
//    Al perder se empujaba a los de detrás sin cerrar el hueco que dejabas.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _en(String liga, {int rank = 2}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: _peso,
    striking: 90, grappling: 90, submissions: 90, takedownDefense: 90,
    power: 90, cardio: 90, chin: 90, discipline: 80,
    injuryProneness: 80, fightIq: 90, charisma: 70,
  )
    ..rank = rank
    ..wins = 20;
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 8
    ..contractSize = 8
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

void _pelea(Manager m, Fighter rival, {required bool gana}) {
  m.resolveProfessionalFight(
    opponent: rival, playerWon: gana, isDraw: false, winMethod: gana ? 'KO' : 'DEC',
    round: 3, finalPurse: 1, originalContractSize: 8,
  );
}

Fighter _puesto(Manager m, int r) =>
    m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == r && f.name != 'Yo');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('las defensas del jugador salen en el ranking', () {
    final m = _en('UFA', rank: 1);
    _pelea(m, _puesto(m, 0), gana: true);
    expect(m.currentFighter.rank, 0);
    _pelea(m, _puesto(m, 1), gana: true);
    _pelea(m, _puesto(m, 2), gana: true);

    expect(m.currentFighter.titleDefenses, 2);
    expect(m.getChampion('UFA', _peso)!.defenses, 2, reason: 'el ranking decía 0');
    expect(m.historiaDelCinturon('UFA', _peso).first.defensas, 2);
  });

  test('una partida anterior recupera sus defensas al cargar', () async {
    final m = _en('UFA', rank: 1);
    _pelea(m, _puesto(m, 0), gana: true);
    _pelea(m, _puesto(m, 1), gana: true);
    _pelea(m, _puesto(m, 2), gana: true);
    // Como quedaban las partidas de antes del arreglo.
    m.getChampion('UFA', _peso)!.defenses = 0;

    m.pedirGuardadoDelMundo();
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.getChampion('UFA', _peso)!.defenses, 2);
  });

  test('la noticia de la derrota dice el puesto en el que quedas', () {
    // Otra pelea del mundo esa misma semana puede mover el ranking: con semilla.
    sembrarAzar(2);
    addTearDown(() => sembrarAzar(null));
    for (final (puesto, rival) in [(2, 6), (5, 3), (4, 99), (14, 9)]) {
      final m = _en('UFA', rank: puesto);
      // El puesto de verdad, ya colocado en la lista (puede haber otro con el mismo).
      final int antes = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.name == 'Yo').rank;
      String foto() => m.getLeagueRanking(m.currentLeague!).where((f) => f.rank <= 16)
          .map((f) => '${f.rank}:${f.name}').join(', ');
      final String antesTxt = foto();
      final r = rival == 99
          ? m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 99)
          : _puesto(m, rival);
      _pelea(m, r, gana: false);

      final ranking = m.getLeagueRanking(m.currentLeague!);
      final yo = ranking.firstWhere((f) => f.name == 'Yo').rank;
      final noticia = m.socialNewsFeed.firstWhere((n) => n.contains(yo == 99 ? 'sale del ranking' : 'cae al puesto'));
      final String det = 'era #$antes y perdió con ${r.name} (#$rival) | ANTES $antesTxt | DESPUÉS ${foto()}';
      if (yo != 99) expect(noticia, contains('#$yo'), reason: det);
      expect(yo, (antes + 2) > 15 ? 99 : antes + 2, reason: 'baja dos puestos. $det');

      final puestos = ranking.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
      expect(puestos, List.generate(puestos.length, (i) => i + 1));
      if (rival == 99 || rival > antes) {
        expect(r.rank, antes, reason: 'quien te gana desde atrás se queda tu puesto. $det');
      }
    }
  });
}
