// El peso mosca, revisado entero en noviembre de 2026 con el criterio del
// ligero, el pluma, el wélter y el medio. El jugador: "arregla, añade y corrige
// los pesos que faltan por repasar, uno a uno". Fuentes y límites, en
// DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Flyweight (125 lbs)';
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

  test('el mosca tiene a los de Fight Matrix, en sus ligas', () {
    final m = base.where((f) => f.weightClass == _peso).toList();
    expect(m.length, greaterThan(700));
    expect(de('UFA').length, greaterThanOrEqualTo(55), reason: 'la UFC tiene unos sesenta moscas');
    for (final liga in ['ONI', 'RIZ', 'ACL', 'LGA', 'DPT', 'SHO', 'JSK']) {
      expect(de(liga).length, greaterThanOrEqualTo(25), reason: liga);
    }
  });

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Joshua Van',
      // La "paja" de la ONE son 125 libras: es el mosca.
      'ONI': 'Joshua Pacio',
      'RIZ': 'Tony Laramie',
      'ACL': 'Anatoliy Kondratyev',
      // El título mosca de Oktagon de 2026 es femenino; el de hombres, de diciembre.
      'OKT': 'Zhalgas Zhumagulov',
      'CWL': 'Nicolas Leblond',
      // Cayó en el Road to UFC: sigue en Shooto.
      'SHO': 'Ryoga Arimoto',
      'DPT': 'Yutaro Muramoto',
      'BKC': 'Sung Hoon Woo',
      'SLV': 'Wagner Reis',
      'HXM': 'Leopold Goi',
      'GWR': 'Muhidin Abubakar',
      'CFF': 'Xhelal Lleshi',
      'PNK': 'Ryusei Tokida',
      'NZF': 'Elaman Sayassatov',
      'JSK': 'Zayundin Suleymanov',
      'SHB': 'Yan Teixeira',
      'ARS': 'Temerlan Azizov',
      'ALP': 'Aslan Utegaliev',
      'OPF': 'Gadzhimurad Gairbekov',
    };
    campeones.forEach((liga, nombre) {
      expect(de(liga).where((f) => f.rank == 0).map((f) => f.name), [nombre], reason: liga);
    });
  });

  test('un campeón no está por debajo de su liga', () {
    for (final liga in ['GWR', 'HXM', 'ALP']) {
      final d = de(liga).where((f) => f.wins + f.losses > 0).toList()..sort((a, b) => _media(b).compareTo(_media(a)));
      final campeon = d.firstWhere((f) => f.rank == 0);
      expect(d.indexOf(campeon), lessThan(5), reason: '${campeon.name} ($liga)');
    }
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 12-11-2026)', () {
    const oficial = [
      'Alexandre Pantoja', 'Manel Kape', 'Brandon Royval', 'Tatsuro Taira', 'Kyoji Horiguchi', "Lone'er Kavanagh",
      'Asu Almabayev', 'Brandon Moreno', 'Amir Albazi', 'Ramazan Temirov', 'Tim Elliott', 'Steve Erceg',
      'Su Mudaerji', 'Charles Johnson', 'Tagir Ulanbekov',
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

  test('el mosca está en la escala del ligero, y la escalera de ligas tiene sentido', () {
    expect((media(de('UFA')) - media(de('UFA', _ligero))).abs(), lessThan(2.5));
    expect(media(de('UFA')), greaterThan(media(de('ONI'))));
    expect(media(de('UFA')), greaterThan(media(de('PFC'))));
    expect(media(de('ONI')), greaterThan(media(de('WOW'))));
    expect(media(de('WOW')), greaterThan(media(de('AFL'))));
  });

  test('los nombres son los reales, y la misma persona no está dos veces', () {
    const antes = {
      'Assu Almabayev': 'Asu Almabayev',
      'Sumudaerji': 'Su Mudaerji',
      'Hiroba Minowa': 'Koha Minowa',
      'Fabio Henriques': 'Fabio Henrique Dourado',
      'Simon Suzukawa': 'Shimon Suzuki',
      'Anatoliy Kondratiev': 'Anatoliy Kondratyev',
    };
    antes.forEach((viejo, real) {
      expect(base.where((f) => f.name == viejo), isEmpty, reason: viejo);
      expect(base.where((f) => f.name == real), hasLength(1), reason: real);
    });
    // Con el nombre de la UFC, una sola vez.
    expect(base.where((f) => f.name == 'Loneer Kavanagh'), isEmpty);
    expect(base.where((f) => f.name == 'Ramazonbek Temirov'), isEmpty);
  });

  test('cada uno en su peso y su liga', () {
    // Peleó por el título de 125 libras de la ONE en julio.
    expect(uno('Mansur Malachiev').weightClass, _peso);
    expect(uno('Mansur Malachiev').leagueTag, 'ONE');
    // Muhammad Mokaev, campeón mosca de Brave, pelea ya en el gallo de WOW.
    expect(uno('Muhammad Mokaev').weightClass, 'Bantamweight (135 lbs)');
    // Fabià Sintes dejó el título de WOW por la UFC (septiembre de 2026).
    expect(uno('Fabia Sintes').leagueTag, 'UFA');
    // David Dvořák, el mosca de Oktagon; la base lo tenía en el medio.
    expect(uno('David Dvořák').weightClass, _peso);
    expect(uno('David Dvořák').leagueTag, 'OKT');
  });

  test('los retirados hace años no están', () {
    for (final n in [
      'Pongsiri Mitsatit', 'Jeff Molina', 'Jerome Rivera', 'Mamoru Yamaguchi', 'Yasuhiro Urushitani', 'Frankie Saenz',
      'Senzo Ikeda', 'Alexandre Bezerra',
    ]) {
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
