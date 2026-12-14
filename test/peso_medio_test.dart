// El peso medio, revisado entero en noviembre de 2026 con el criterio del
// ligero, el pluma y el wélter. El jugador: "ahora vamos con el peso medio,
// igual que venimos haciendo". Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Middleweight (185 lbs)';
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

  test('el medio tiene a los de Fight Matrix, en sus ligas', () {
    final m = base.where((f) => f.weightClass == _peso).toList();
    expect(m.length, greaterThan(650));
    expect(de('UFA').length, greaterThanOrEqualTo(85), reason: 'la UFC tiene un centenar de medios');
    for (final liga in ['PFC', 'ACL', 'OKT', 'KSV', 'LGA']) {
      expect(de(liga).length, greaterThanOrEqualTo(30), reason: liga);
    }
  });

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Sean Strickland',
      'PFC': 'Johnny Eblen',
      'ACL': 'Malik Abdurakhmanov',
      'KSV': 'Piotr Kuberski',
      // Campeón de Oktagon desde julio; la base lo tenía en KSW con 26-8.
      'OKT': 'Krzysztof Jotko',
      'CWL': 'Gustavo Sousa',
      'LGA': 'Jake Woodley',
      'SLV': 'Oton Jasse',
      'FNT': 'Djani Barbir',
      'SHO': 'Taiga Iwasaki',
      'BKC': 'Il Hak Oh',
      'AFL': 'Joan Arastey',
    };
    campeones.forEach((liga, nombre) {
      expect(de(liga).where((f) => f.rank == 0).map((f) => f.name), [nombre], reason: liga);
    });
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 11-11-2026)', () {
    const oficial = [
      'Khamzat Chimaev', 'Dricus Du Plessis', 'Nassourdine Imavov', 'Brendan Allen', 'Caio Borralho', 'Joe Pyfer',
      'Gregory Rodrigues', 'Anthony Hernandez', 'Israel Adesanya', 'Christian Leroy Duncan', 'Abus Magomedov',
      'Jared Cannonier', 'Ikram Aliskerov', 'Bo Nickal', 'Sharabutdin Magomedov',
    ];
    final top = de('UFA').where((f) => f.rank >= 1 && f.rank <= 15).toList()..sort((a, b) => a.rank.compareTo(b.rank));
    expect(top.map((f) => f.name).toList(), oficial);
  });

  test('cada liga, un campeón y un ranking sin huecos ni repetidos', () {
    kEtiquetasPorLiga.forEach((liga, _) {
      final d = de(liga);
      if (d.isEmpty || liga == 'DWC') return;
      // WOW, sin campeón: Hervías es #1 y sus títulos son amateurs (diciembre de 2026).
      if (liga != 'WOW') expect(d.where((f) => f.rank == 0), hasLength(1), reason: liga);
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

  test('el medio está en la escala del ligero, y la escalera de ligas tiene sentido', () {
    expect((media(de('UFA')) - media(de('UFA', _ligero))).abs(), lessThan(2.5));
    expect(media(de('UFA')), greaterThan(media(de('PFC'))));
    expect(media(de('PFC')), greaterThan(media(de('OKT'))));
    expect(media(de('OKT')), greaterThan(media(de('WOW'))));
    expect(media(de('WOW')), greaterThan(media(de('AFL'))));
  });

  test('los homónimos no se mezclan, y la misma persona no está dos veces', () {
    // El Gustavo Rocha amateur del gallo de la AFL no es el 6-3 de la LFA.
    expect(uno('Gustavo Rocha').weightClass, 'Bantamweight (135 lbs)');
    // Jun Yong Park, el medio de la UFC, una sola vez.
    expect(base.where((f) => f.name == 'Park Jun-yong'), isEmpty);
    expect(uno('Jun Yong Park').leagueTag, 'UFA');
  });

  test('los retirados hace años no están', () {
    for (final n in ['Vladimir Mineev', 'Kiyotaka Shimizu', 'Dmitry Samoilov', 'Yoshiyuki Yoshida']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });

  test('la AFL sigue siendo la cantera, con los amateurs por debajo', () {
    final afl = de('AFL');
    final amateurs = afl.where((f) => f.wins + f.losses == 0).toList();
    final pros = afl.where((f) => f.wins + f.losses > 0).toList();
    expect(amateurs.length, greaterThanOrEqualTo(40));
    final double mAm = amateurs.map(_media).reduce((a, b) => a + b) / amateurs.length;
    final double mPro = pros.map(_media).reduce((a, b) => a + b) / pros.length;
    expect(mAm, lessThan(mPro - 2));
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
