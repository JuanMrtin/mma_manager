// El semipesado, revisado entero en noviembre de 2026 con el criterio de los
// demás pesos. El jugador: "arregla, añade y corrige los pesos que faltan por
// repasar, uno a uno". Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Light Heavyweight (205 lbs)';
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

  test('el semipesado tiene a los de Fight Matrix, en sus ligas', () {
    final m = base.where((f) => f.weightClass == _peso).toList();
    expect(m.length, greaterThan(400));
    expect(de('UFA').length, greaterThanOrEqualTo(50), reason: 'la UFC tiene medio centenar de semipesados');
    for (final liga in ['PFC', 'ACL', 'KSV', 'OKT', 'AMK', 'LGA']) {
      expect(de(liga).length, greaterThanOrEqualTo(20), reason: liga);
    }
  });

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Carlos Ulberg',
      'PFC': 'Corey Anderson',
      'ACL': 'Muslim Magomedov',
      'KSV': 'Bartosz Leśko',
      // Ganó el título en agosto de 2026; la base lo tenía en el medio.
      'OKT': 'Makhmud Muradov',
      // En la base estaba como "James Webber".
      'CWL': 'James Webb',
      'FNT': 'Jakob Nedoh',
      'BCF': 'Mohamed Said Maalem',
      'HXM': 'Bafode Gassama',
      'OPF': 'Evgeny Shalomaev',
      'CFF': 'Jon Cunningham',
      'SLV': 'Luis Henrique',
      'NZF': 'Saykhan Dzhemukhaev',
      'WOW': 'Enoc Solves Torres',
    };
    campeones.forEach((liga, nombre) {
      expect(de(liga).where((f) => f.rank == 0).map((f) => f.name), [nombre], reason: liga);
    });
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 12-11-2026)', () {
    const oficial = [
      'Magomed Ankalaev', 'Jiri Prochazka', 'Alex Pereira', 'Khalil Rountree Jr.', 'Navajo Stirling', 'Paulo Costa',
      'Dominick Reyes', 'Bogdan Guskov', 'Azamat Murzakanov', 'Robert Whittaker', 'Jan Blachowicz',
      'Abdul-Rakhman Yakhyaev', 'Alonzo Menifield', 'Reinier de Ridder', 'Nikita Krylov',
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

  test('el semipesado está en la escala del ligero, y la escalera de ligas tiene sentido', () {
    expect((media(de('UFA')) - media(de('UFA', _ligero))).abs(), lessThan(2.5));
    expect(media(de('UFA')), greaterThan(media(de('PFC'))));
    expect(media(de('PFC')), greaterThan(media(de('OKT'))));
    expect(media(de('OKT')), greaterThan(media(de('WOW'))));
    expect(media(de('WOW')), greaterThan(media(de('AFL'))));
  });

  test('cada uno en su peso, con su nombre real y una sola vez', () {
    // Subieron al pesado de la UFC, o bajaron al medio, según su ficha de hoy.
    for (final n in ['Johnny Walker', 'Vitor Petrino', 'Kennedy Nzechukwu', 'Ryan Spann', 'Alexander Poppeck']) {
      expect(uno(n).weightClass, 'Heavyweight (265 lbs)', reason: n);
    }
    expect(uno('Reinier de Ridder').weightClass, _peso);
    expect(uno('Rashid Magomedov').weightClass, 'Lightweight (155 lbs)');
    // Paul Craig pelea en la UFC; la base lo tenía de campeón de KSW.
    expect(uno('Paul Craig').leagueTag, 'UFA');
    const antes = {
      'Modestas Bukaus': 'Modestas Bukauskas',
      'Robert Wilkinson': 'Rob Wilkinson',
      'Marthin Hamlin': 'Marthin Hamlet',
      'Lee Chadwicke': 'Lee Chadwick',
    };
    antes.forEach((viejo, real) {
      expect(base.where((f) => f.name == viejo), isEmpty, reason: viejo);
      expect(base.where((f) => f.name == real), hasLength(1), reason: real);
    });
    expect(base.where((f) => f.name == 'Mingyang Zhang'), isEmpty);
    expect(base.where((f) => f.name == 'Khalil Rountree'), isEmpty);
  });

  test('los retirados hace años no están', () {
    for (final n in [
      'Shogun Ruano', 'King Moh', 'Kazushi Sakuraba', 'Liam McGeary', 'Tyree Fortune', 'Katsuyori Shibata',
      'Tsuyoshi Kosaka',
    ]) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
