// El peso gallo, revisado entero en noviembre de 2026 con el criterio de los
// demás pesos. El jugador: "arregla, añade y corrige los pesos que faltan por
// repasar, uno a uno". Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Bantamweight (135 lbs)';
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

  test('el gallo tiene a los de Fight Matrix, en sus ligas', () {
    final m = base.where((f) => f.weightClass == _peso).toList();
    expect(m.length, greaterThan(1100));
    expect(de('UFA').length, greaterThanOrEqualTo(90), reason: 'la UFC tiene un centenar de gallos');
    for (final liga in ['PFC', 'ONI', 'ACL', 'LGA', 'DPT', 'JSK', 'OCG', 'WOW']) {
      expect(de(liga).length, greaterThanOrEqualTo(30), reason: liga);
    }
  });

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Petr Yan',
      'PFC': 'Nawras Abzakh',
      // La ONE llama "flyweight" a sus 135 libras.
      'ONI': 'Avazbek Kholmirzaev',
      'RIZ': 'Danny Sabatello',
      'ACL': 'Josiel Silva',
      'KSV': 'Vitalii Yakymenko',
      'OKT': 'Igor Severino',
      'CWL': 'Weslley Maia',
      'LGA': 'Rafael Pereira',
      // La base lo tenía en el pluma de KSW.
      'FNT': 'Miljan Zdravković',
      'SHO': 'Haruki Kawakita',
      'RFC': 'Hyun Woo Kim',
      'BKC': 'Jae Woong Kim',
      'JSK': 'Jimuwusha',
      'NZF': 'Sairan Sagyndykov',
      'ARS': 'Aboubakar Younousov',
      'ALP': 'Bekzat Zhassiya',
      'SLV': 'Tiago Pereira',
      'OPF': 'Sergey Shishkin',
      'PNK': 'Nahoru Miyagi',
      'CFF': 'Lucas Seibert',
      // La base lo tenía en el mosca.
      'FUR': 'Abdul Kamara',
      'SHB': 'Joshuah Magalhaes',
    };
    campeones.forEach((liga, nombre) {
      expect(de(liga).where((f) => f.rank == 0).map((f) => f.name), [nombre], reason: liga);
    });
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 12-11-2026)', () {
    const oficial = [
      'Merab Dvalishvili', "Sean O'Malley", 'Song Yadong', 'Umar Nurmagomedov', 'Mario Bautista', 'Cory Sandhagen',
      'Payton Talbott', 'David Martinez', 'Aiemann Zahabi', 'Raul Rosas Jr.', 'Marlon Vera', 'Deiveson Figueiredo',
      'Marcus McGhee', 'Raoni Barcelos', 'Bryce Mitchell',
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

  test('el gallo está en la escala del ligero, y la escalera de ligas tiene sentido', () {
    expect((media(de('UFA')) - media(de('UFA', _ligero))).abs(), lessThan(2.5));
    expect(media(de('UFA')), greaterThan(media(de('PFC'))));
    expect(media(de('PFC')), greaterThan(media(de('ONI'))));
    expect(media(de('ONI')), greaterThan(media(de('WOW'))));
    expect(media(de('WOW')), greaterThan(media(de('AFL'))));
  });

  test('cada uno en su peso, con su nombre real y una sola vez', () {
    // Bajó del pluma (ranking de la UFC); subió al pluma de la PFL.
    expect(uno('Bryce Mitchell').weightClass, _peso);
    expect(uno('Marcirley Alves').weightClass, 'Featherweight (145 lbs)');
    // Muhammad Mokaev, campeón mosca de Brave, pelea en el gallo de WOW.
    expect(uno('Muhammad Mokaev').leagueTag, 'WOW');
    // Los nombres de la base cambiados o al revés.
    for (final viejo in [
      'Gouki Nakanoda', 'Kosei Suginoda', 'Koshi Aoyagita', 'Lewis McGrillen', 'Patrick Routledge',
      'Ryuichiro Sumimoto', 'Yong Hu', 'Won Il Kwon', 'Kim Jae Woong', 'Sean OMalley',
    ]) {
      expect(base.where((f) => f.name == viejo), isEmpty, reason: viejo);
    }
    for (final real in ['Goki Nakano', 'Kousei Sugino', 'Koji Aoyagi', 'Lewis McGrillen-Evans', 'Paddy Rutledge']) {
      expect(base.where((f) => f.name == real), hasLength(1), reason: real);
    }
  });

  test('los retirados hace años no están', () {
    for (final n in [
      'Takeya Mizugaki', 'Masakatsu Ueda', 'Tom Duquesnoy', 'Ali Bagautinov', 'Taiyo Nakahara', 'Rodtang Jitmuangnon',
    ]) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });

  test('la AFL sigue siendo la cantera, con los amateurs por debajo', () {
    final afl = de('AFL');
    final amateurs = afl.where((f) => f.wins + f.losses == 0).toList();
    final pros = afl.where((f) => f.wins + f.losses > 0).toList();
    expect(amateurs.length, greaterThanOrEqualTo(100));
    final double mAm = amateurs.map(_media).reduce((a, b) => a + b) / amateurs.length;
    final double mPro = pros.map(_media).reduce((a, b) => a + b) / pros.length;
    expect(mAm, lessThan(mPro - 2));
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
