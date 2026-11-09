// Aviso del jugador: "en 2030 en WOW ya son casi todos nuevos; que las ligas
// metan jóvenes poco a poco" y "que los creados desde cero no aparezcan
// directamente en la UFC; que empiecen en una liga normal con 0-0".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

void main() {
  test('en cuatro años cada liga conserva al menos la mitad larga de su gente', () {
    final mundo = generateDatabase();
    final ligaInicial = {for (final f in mundo) f.name: f.leagueTag};
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(11);
    // Como una carrera nueva: el mundo nace con su plantilla mínima.
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    final List<String> debutantesUfa = [];
    for (int a = 0; a < 4; a++) {
      final b = simularAno(
          mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base);
      for (final f in b.debutantes) {
        if (f.leagueTag == 'UFA') debutantesUfa.add(f.name);
        if (f.leagueTag == 'WOW' || f.leagueTag == 'AFL') {
          expect(f.wins + f.losses, 0, reason: 'una promesa debuta con 0-0');
        }
      }
    }
    expect(debutantesUfa, isEmpty, reason: 'nadie inventado aparece directamente en la UFA');
    for (final tag in ['WOW', 'AFL', 'UFA', 'PFL']) {
      final inicial = ligaInicial.values.where((t) => t == tag).length;
      final siguen = mundo.where((f) => f.leagueTag == tag && ligaInicial[f.name] == tag).length;
      expect(siguen / inicial, greaterThan(0.45), reason: '$tag conserva $siguen de $inicial');
    }
  });
}
