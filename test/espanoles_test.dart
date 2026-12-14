// Los españoles en todos los pesos (noviembre de 2026). El jugador: "céntrate
// en los españoles, igual que antes, el máximo". En el mosca, el gallo, el
// wélter, el medio, el semipesado y el pesado entran los del circuito español
// (Sherdog) y los españoles de Fight Matrix, con las reglas del ligero y el
// pluma. Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _pesos = [
  'Flyweight (125 lbs)', 'Bantamweight (135 lbs)', 'Featherweight (145 lbs)', 'Lightweight (155 lbs)',
  'Welterweight (170 lbs)', 'Middleweight (185 lbs)', 'Light Heavyweight (205 lbs)', 'Heavyweight (265 lbs)',
];

void main() {
  final base = generateDatabase();
  Fighter uno(String n) => base.firstWhere((f) => f.name == n);
  List<Fighter> de(String liga, String peso) {
    final tags = kEtiquetasPorLiga[liga]!;
    return base.where((f) => f.weightClass == peso && tags.contains(f.leagueTag)).toList();
  }

  test('la AFL es la cantera en todos los pesos, con los amateurs por debajo de los profesionales', () {
    const minimos = {
      'Flyweight (125 lbs)': 60, 'Bantamweight (135 lbs)': 150, 'Welterweight (170 lbs)': 180,
      'Middleweight (185 lbs)': 50, 'Light Heavyweight (205 lbs)': 30, 'Heavyweight (265 lbs)': 15,
    };
    minimos.forEach((peso, minimo) {
      final afl = de('AFL', peso);
      expect(afl.length, greaterThanOrEqualTo(minimo), reason: peso);
      final amateurs = afl.where((f) => f.wins + f.losses == 0).map(_media).toList();
      final pros = afl.where((f) => f.wins + f.losses > 0).map(_media).toList();
      double media(List<double> l) => l.reduce((a, b) => a + b) / l.length;
      expect(media(amateurs), lessThan(media(pros)), reason: peso);
      expect(amateurs.reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(61), reason: peso);
    });
  });

  test('un 0-0 es un amateur real, y los amateurs están todos en la AFL', () {
    for (final f in base.where((f) => f.wins + f.losses + f.draws == 0)) {
      expect(f.leagueTag, 'AFL', reason: f.name);
    }
  });

  test('cada español en su sitio', () {
    // Fabià Sintes, campeón del mosca de WOW, debutó en la UFC en septiembre;
    // Hecher Sosa, el del gallo, en marzo.
    expect(uno('Fabia Sintes').leagueTag, 'UFA');
    expect(uno('Hecher Sosa').leagueTag, 'UFA');
    expect(uno('Enoc Solves Torres').leagueTag, 'WOW');
    expect(uno('Enoc Solves Torres').rank, 0);
    expect(uno('Joan Arastey').leagueTag, 'AFL');
    expect(uno('Joan Arastey').rank, 0);
    // Manuel del Valle pelea en Cage Warriors (la base lo tenía en KSW).
    expect(uno('Manuel del Valle').leagueTag, 'CW');
    // Marco Beltrán: el de la base, 6-4 en el gallo, es el del mosca de 19-11.
    expect(uno('Marco Beltran').weightClass, 'Flyweight (125 lbs)');
    expect(uno('Marco Beltran').wins, 19);
  });

  test('el nivel de un español sale de sus puntos de Fight Matrix, no de su liga de antes', () {
    expect(_media(uno('Fabia Sintes')), greaterThanOrEqualTo(73), reason: 'el suelo de la UFA');
    // Gran prospecto desde diciembre: 81-82, cerca del top 15 de la UFA (lib/prospectos.dart).
    expect(_media(uno('Manuel del Valle')), lessThan(84), reason: 'llevaba el nivel de KSW');
  });

  test('los nombres cambiados del circuito son ya los reales, y los inventados no están', () {
    for (final n in ['Joan Arasteo', 'Juanma Suaréz', 'Daniel Laderas', 'Juanja Falcones', 'Apollo Gomez']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
    for (final n in ['Joan Arastey', 'Juan Manuel Suarez', 'Daniel Ladero Gartner']) {
      expect(base.where((f) => f.name == n), hasLength(1), reason: n);
    }
    // Sin rastro en ningún cartel del circuito desde 2023 ni en Fight Matrix.
    for (final n in ['Daniel Oriolo', 'Lucas Peña', 'Javier Torrente Millan']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });

  test('el juego es de hombres: las mujeres del circuito no entran', () {
    for (final n in ['Aitana Alvarez', 'Patricia Cornea', 'Gissell Diaz', 'Claudia Grau', 'Elina Kallionidou']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });

  test('cada liga tiene un campeón y un ranking sin huecos en todos los pesos', () {
    for (final peso in _pesos) {
      kEtiquetasPorLiga.forEach((liga, _) {
        final d = de(liga, peso);
        if (d.isEmpty) return;
        // Vacantes de salida (diciembre de 2026): el wélter de Cage Warlords y el medio de WOW.
        final bool vacante = (liga == 'CWL' && peso.startsWith('Welter')) || (liga == 'WOW' && peso.startsWith('Middle'));
        if (liga != 'DWC' && !vacante) expect(d.where((f) => f.rank == 0), hasLength(1), reason: '$liga $peso');
        final puestos = d.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
        expect(puestos, List.generate(puestos.length, (i) => i + 1), reason: '$liga $peso');
      });
    }
  });

  test('hay españoles en todos los pesos', () {
    // Contados con las fichas en DATABASE_AUDIT.md; aquí, los de la AFL y WOW.
    for (final peso in _pesos) {
      expect(de('AFL', peso).length + de('WOW', peso).length, greaterThanOrEqualTo(20), reason: peso);
    }
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
