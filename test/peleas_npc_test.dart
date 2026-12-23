// Aviso del jugador: "los peleadores NPC pelean demasiado, sobre todo las
// estrellas como Topuria; que peleen una vez al año las estrellas y dos o tres
// los normales como mucho". Medido antes del arreglo, en tres años: Topuria
// (#1 del ligero de la UFA) peleaba 4,3 veces al año y los campeones del peso
// del jugador, hasta 5.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('las estrellas pelean una vez al año; los demás, dos de media y como mucho tres', () {
    // Con semilla: en una de cada cincuenta partidas, la estrella que se mira lo
    // deja antes de los tres años.
    sembrarAzar(1);
    addTearDown(() => sembrarAzar(null));
    final yo = Fighter(
      name: 'Yo', nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70,
      discipline: 70, injuryProneness: 80, fightIq: 70, charisma: 60,
    );
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..fightsLeftOnContract = 5;
    final inicio = <String, int>{for (final f in m.mundo) f.name: f.wins + f.losses + f.draws};
    final estrellas = m.mundo.where(esEstrella).map((f) => f.name).toSet();
    final ano0 = m.year;
    for (int s = 0; s < 180 * 3; s++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    final anos = m.year - ano0;
    double alAno(Fighter f) => (f.wins + f.losses + f.draws - inicio[f.name]!) / anos;
    final siguen = m.mundo.where((f) => inicio.containsKey(f.name)).toList();

    final deEstrellas = siguen.where((f) => estrellas.contains(f.name)).map(alAno).toList();
    final media = deEstrellas.reduce((a, b) => a + b) / deEstrellas.length;
    expect(media, lessThan(1.8), reason: 'las estrellas: $media al año');
    final topuria = siguen.firstWhere((f) => f.name == 'Ilia Topuria');
    expect(alAno(topuria), lessThanOrEqualTo(2), reason: 'Topuria, el #1 del peso del jugador');

    final resto = siguen.where((f) => !estrellas.contains(f.name)).map(alAno).toList();
    final mediaResto = resto.reduce((a, b) => a + b) / resto.length;
    expect(mediaResto, inInclusiveRange(1.7, 2.4), reason: 'los demás: $mediaResto al año');
    final pasados = resto.where((x) => x > 3.4).length;
    expect(pasados, lessThan(resto.length * 0.01), reason: '$pasados pasan de tres al año');
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('nadie pelea antes de recuperarse de la anterior', () {
    final f = Fighter(
      name: 'X', nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70,
      discipline: 70, injuryProneness: 80, fightIq: 70, charisma: 60,
    )..leagueTag = 'UFA'
      ..rank = 3;
    f.history.add(FightRecord(opponentName: 'Y', result: 'W', method: 'KO', round: 1, leagueName: 'UFA',
        ano: 2027, mes: 3));
    expect(esEstrella(f), isTrue);
    expect(puedePelear(f, 2027, 9), isFalse, reason: 'una estrella necesita diez meses');
    expect(puedePelear(f, 2028, 1), isTrue);
    f.rank = 12;
    expect(puedePelear(f, 2027, 5), isFalse, reason: 'tres meses como mínimo');
    expect(puedePelear(f, 2027, 6), isTrue);
  });
}
