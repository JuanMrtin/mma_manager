// Las novedades de la base llegan a las partidas ya empezadas (su mundo va
// aparte): Pepe Torres y los del Climent Club entran, Enrique Marín se muda a
// WOW; una sola vez, y quedan apuntadas al guardar.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/novedades_base.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _yo() => Fighter(
      name: 'Jugador Prueba', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

String _id(Fighter f) => f.nombreOriginal ?? f.name;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('en la base: Pepe Torres en WOW, 11-1, y Enrique Marín en WOW', () {
    final base = generateDatabase();
    final pepe = base.firstWhere((f) => _id(f) == 'Pepe Torrejón');
    expect(ligaDeEtiqueta(pepe.leagueTag), 'WOW');
    expect(pepe.weightClass, 'Featherweight (145 lbs)');
    expect((pepe.wins, pepe.losses), (12, 1)); // 12-1 desde diciembre
    expect(ligaDeEtiqueta(base.firstWhere((f) => _id(f) == 'Enrique Marinas').leagueTag), 'WOW');
    for (final n in kNovedadesDeLaBase.expand((n) => n.altas)) {
      expect(base.where((f) => _id(f) == n), hasLength(1), reason: '$n, una vez');
    }
  });

  test('una partida de antes las recibe al cargar, una sola vez', () async {
    SharedPreferences.setMockInitialValues({});
    // Un mundo como el de una partida empezada antes: sin ellos y con Marín
    // en su liga de entonces.
    final mundo = generateDatabase()
      ..removeWhere((f) => kNovedadesDeLaBase.first.altas.contains(_id(f)));
    mundo.firstWhere((f) => _id(f) == 'Enrique Marinas').leagueTag = 'BCF';
    final m = Manager(name: 'P', currentFighter: _yo())..initGlobalFighters(mundo);
    final int antes = m.mundo.length;
    expect(m.aplicarNovedadesDeLaBase(), kNovedadesDeLaBase.first.altas.length + 1);
    expect(m.mundo.length, antes + kNovedadesDeLaBase.first.altas.length);
    expect(ligaDeEtiqueta(m.mundo.firstWhere((f) => _id(f) == 'Pepe Torrejón').leagueTag), 'WOW');
    expect(ligaDeEtiqueta(m.mundo.firstWhere((f) => _id(f) == 'Enrique Marinas').leagueTag), 'WOW');
    expect(m.aplicarNovedadesDeLaBase(), 0, reason: 'una sola vez');
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.novedadesAplicadas, containsAll(kNovedadesDeLaBase.map((n) => n.clave)));
  });

  test('una partida nueva nace al día: no aplica nada', () {
    final m = Manager(name: 'P', currentFighter: _yo())
      ..initGlobalFighters(generateDatabase())
      ..marcarNovedadesAlDia();
    expect(m.aplicarNovedadesDeLaBase(), 0);
  });
}
