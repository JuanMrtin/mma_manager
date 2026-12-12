// Medida, no test (no está en test/): diez años del mundo con la Contender por
// méritos (lib/world_sim.dart, `temporadaDeLaContender`) y la lista de los más
// ricos del MMA (lib/patrimonio.dart). Uso:
// flutter test tool/sim/contender_y_ricos_test.dart. Resultados en
// DATABASE_AUDIT.md, "La Contender por méritos y el patrimonio".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('diez años de Contender y de fortunas', () {
    final yo = Fighter(
      name: 'Medida', nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70,
      discipline: 70, injuryProneness: 70, fightIq: 70, charisma: 70,
    );
    final m = Manager(name: 'P', currentFighter: yo)..initGlobalFighters(generateDatabase());
    final mundo = m.mundo;
    String ricos() {
      final (lista, _) = m.listaDeLosMasRicos();
      return lista.map((f) => '${(f.dinero / 1000).round()}K').join(' ');
    }

    // ignore: avoid_print
    print('Año 0, los diez más ricos: ${ricos()}');
    final rng = Random(2026);
    final Map<String, int> origen = {};
    int noches = 0, contratos = 0;
    for (int a = 0; a < 10; a++) {
      final b = simularAno(
        mundo: mundo,
        objetivos: m.objetivosActivos,
        intocables: const {},
        yaRegistradosFuera: const {},
        rng: rng,
        nivelesBase: m.nivelesMundo,
        ano: 2027 + a,
      );
      noches += b.contender.length;
      contratos += b.contender.where((c) => c.contrato).length;
      for (final c in b.contender) {
        origen[c.ligaGanador] = (origen[c.ligaGanador] ?? 0) + 1;
      }
      // ignore: avoid_print
      print('${2027 + a}: ${b.contender.length} noches, ${b.contender.where((c) => c.contrato).length} contratos, '
          '${b.fichados.where((f) => b.destinos[f]?.acronym == 'UFA').length} fichajes de la UFA en total');
    }
    final top = origen.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    // ignore: avoid_print
    print('En diez años: $noches noches, $contratos contratos (${(100 * contratos / max(1, noches)).round()}%).');
    // ignore: avoid_print
    print('De dónde vienen los ganadores: ${top.take(8).map((e) => '${e.key} ${e.value}').join(', ')}');
    // ignore: avoid_print
    print('Año 10, los diez más ricos: ${ricos()}');
    expect(mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'DWC'), isEmpty);
  });
}
