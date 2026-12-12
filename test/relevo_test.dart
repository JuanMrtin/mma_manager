// Aviso del jugador: "han pasado seis años y las ligas ya están casi
// totalmente reemplazadas, sobre todo WOW; que vaya aún más lento". Medido
// antes del arreglo, en seis años: se retiraba el 44% de la base, en WOW seguía
// el 40-43% de su gente y solo un 30-33% de su plantilla era de la base.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

void main() {
  test('en seis años las ligas se renuevan poco a poco, y WOW tira de la AFL', () {
    // Lo que sigue en WOW varía con la tirada: con el medio entero (noviembre de
    // 2026), un 49%, un 41% y un 48% en tres semillas. Antes del arreglo, un
    // 40-43%. Se pide un 40% en cada una y un 44% de media.
    final List<double> enWow = [];
    for (final semilla in [1, 2, 3]) {
      final mundo = generateDatabase();
      final objetivos = objetivosDeDivision(mundo);
      final base = nivelesDeDivision(mundo);
      final originales = mundo.map((f) => f.name).toSet();
      final deWow = mundo.where((f) => f.leagueTag == 'WOW').map((f) => f.name).toSet();
      final rng = Random(semilla);
      int retirados = 0;
      for (int a = 0; a < 6; a++) {
        retirados += simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
                rng: rng, nivelesBase: base, ano: 2027 + a)
            .retirados
            .where((f) => originales.contains(f.name))
            .length;
      }
      expect(retirados, lessThan(originales.length * 0.38), reason: 'semilla $semilla: $retirados retirados');
      final wow = mundo.where((f) => f.leagueTag == 'WOW').toList();
      final siguen = wow.where((f) => deWow.contains(f.name)).length;
      expect(siguen, greaterThanOrEqualTo(deWow.length * 0.40), reason: 'semilla $semilla: $siguen de ${deWow.length}');
      enWow.add(siguen / deWow.length);
      final deLaBase = wow.where((f) => originales.contains(f.name)).length;
      expect(deLaBase, greaterThanOrEqualTo(wow.length * 0.36), reason: 'semilla $semilla: $deLaBase de ${wow.length}');
    }
    expect(enWow.reduce((a, b) => a + b) / enWow.length, greaterThanOrEqualTo(0.44), reason: '$enWow');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
