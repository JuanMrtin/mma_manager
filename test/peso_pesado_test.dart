// El peso pesado, revisado entero en noviembre de 2026 con el criterio de los
// demás pesos. El jugador: "arregla, añade y corrige los pesos que faltan por
// repasar, uno a uno". Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Heavyweight (265 lbs)';
const _ligero = 'Lightweight (155 lbs)';

void main() {
  final base = generateDatabase();
  List<Fighter> de(String liga, [String peso = _peso]) {
    final tags = kEtiquetasPorLiga[liga]!;
    return base.where((f) => f.weightClass == peso && tags.contains(f.leagueTag)).toList();
  }

  Fighter uno(String n) => base.firstWhere((f) => f.name == n);
  double media(List<Fighter> l) {
    final pros = l.where((f) => f.wins + f.losses > 0).toList();
    return pros.map(_media).reduce((a, b) => a + b) / pros.length;
  }

  test('el pesado tiene a los de Fight Matrix, en sus ligas', () {
    final m = base.where((f) => f.weightClass == _peso).toList();
    expect(m.length, greaterThan(400));
    expect(de('UFA').length, greaterThanOrEqualTo(50), reason: 'la UFC tiene medio centenar de pesados');
    for (final liga in ['PFC', 'ACL', 'KSV', 'AMK', 'RIZ']) {
      expect(de(liga).length, greaterThanOrEqualTo(20), reason: liga);
    }
  });

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Ciryl Gane',
      'PFC': 'Vadim Nemkov',
      'ONI': 'Anatoly Malykhin',
      'ACL': 'Alikhan Vakhaev',
      'KSV': 'Stefan Vojcak',
      // Campeón del pesado de Oktagon desde 2025; la base lo tenía en el semipesado.
      'OKT': 'Will Fleury',
      'FNT': 'Darko Stosic',
      'DPT': 'Taisei Sekino',
      'ALP': 'Rassul Khatayev',
      'SLV': 'Andre Miranda',
      'CFF': 'Bevon Lewis',
      'BCF': 'Pavel Dailidko',
      'NZF': 'Hali Shalawati',
      'RFC': 'Tae In Kim',
      'LGA': 'Arslan Bilalov',
      'ARS': 'Xavier Lessou',
    };
    campeones.forEach((liga, nombre) {
      expect(de(liga).where((f) => f.rank == 0).map((f) => f.name), [nombre], reason: liga);
    });
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 12-11-2026)', () {
    const oficial = [
      'Tom Aspinall', 'Alexander Volkov', 'Sergei Pavlovich', 'Josh Hokit', 'Curtis Blaydes', 'Rizvan Kuniev',
      'Johnny Walker', 'Waldo Cortes-Acosta', 'Vitor Petrino', 'Serghei Spivac', 'Ante Delija', 'Valter Walker',
      'Tyrell Fortune', 'Derrick Lewis', 'Aleksandar Rakić',
    ];
    final top = de('UFA').where((f) => f.rank >= 1 && f.rank <= 15).toList()..sort((a, b) => a.rank.compareTo(b.rank));
    expect(top.map((f) => f.name).toList(), oficial);
  });

  test('cada liga, un campeón y un ranking sin huecos ni repetidos', () {
    kEtiquetasPorLiga.forEach((liga, _) {
      final d = de(liga);
      if (d.isEmpty || liga == 'DWC') return;
      expect(d.where((f) => f.rank == 0), hasLength(1), reason: liga);
      final puestos = d.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
      expect(puestos, List.generate(puestos.length, (i) => i + 1), reason: liga);
    });
  });

  test('los récords son coherentes y los 0-0 están en la AFL', () {
    for (final f in base.where((f) => f.weightClass == _peso)) {
      expect(f.kos + f.subs, lessThanOrEqualTo(f.wins), reason: f.name);
      if (f.leagueTag != 'AFL') expect(f.wins + f.losses + f.draws, greaterThan(0), reason: f.name);
    }
  });

  test('el pesado está en la escala del ligero, y la escalera de ligas tiene sentido', () {
    expect((media(de('UFA')) - media(de('UFA', _ligero))).abs(), lessThan(2.5));
    expect(media(de('UFA')), greaterThan(media(de('PFC'))));
    expect(media(de('PFC')), greaterThan(media(de('OKT'))));
    expect(media(de('OKT')), greaterThan(media(de('AFL'))));
  });

  test('cada uno en su peso, con su nombre real y una sola vez', () {
    expect(uno('Ciryl Gane').leagueTag, 'UFA');
    expect(base.where((f) => f.name == 'Cyril Gane'), isEmpty);
    // Sherdog los pone en otro peso: la base los tenía de pesados.
    expect(uno('Pavel Vitruk').weightClass, 'Featherweight (145 lbs)');
    expect(uno('Azamat Kerefov').weightClass, 'Flyweight (125 lbs)');
    // "Super Heavyweight" en Sherdog: en el juego, pesado.
    expect(uno('Mariusz Pudzianowski').weightClass, _peso);
    // Repetidos con el nombre cambiado o al revés.
    for (final n in ['Sergey Spivan', 'Tom Aspinwall', 'Maksim Tsyupko', 'Ji Won Kang', 'Yadong Song']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });

  test('los retirados hace años no están', () {
    for (final n in [
      'Fedor Emelianenko', 'Jeff Monson', 'Kazuyuki Fujita', 'Karol Bedorf', 'Damian Grabowski', 'Shamil Abdurakhimov',
      'Minowa 3000',
    ]) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
