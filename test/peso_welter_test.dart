// El peso wélter, revisado entero en noviembre de 2026 con el criterio del
// ligero y el pluma. El jugador: "ahora vamos con el peso wélter, igual que
// los otros dos, añade el máximo, reales los peleadores y no te olvides de los
// españoles". Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Welterweight (170 lbs)';
const _ligero = 'Lightweight (155 lbs)';

void main() {
  final base = generateDatabase();
  List<Fighter> de(String liga, [String peso = _peso]) {
    final tags = kEtiquetasPorLiga[liga]!;
    return base.where((f) => f.weightClass == peso && tags.contains(f.leagueTag)).toList();
  }

  Fighter uno(String n) => base.firstWhere((f) => f.name == n);
  double media(List<Fighter> l) => l.map(_media).reduce((a, b) => a + b) / l.length;

  test('el wélter tiene a los de Fight Matrix: más de mil, en sus ligas', () {
    final w = base.where((f) => f.weightClass == _peso).toList();
    expect(w.length, greaterThan(1100));
    expect(de('UFA').length, greaterThanOrEqualTo(85), reason: 'la UFC tiene un centenar de wélteres');
    for (final liga in ['PFC', 'ACL', 'OKT', 'KSV', 'CWL', 'LGA', 'BCF', 'CFF', 'OPF', 'OCG']) {
      expect(de(liga).length, greaterThanOrEqualTo(20), reason: liga);
    }
  });

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Islam Makhachev',
      'PFC': 'Thad Jean',
      // El "lightweight" de la ONE es a 170 libras: el wélter.
      'ONI': 'Tye Ruotolo',
      'ACL': 'Zhakshylyk Myrzabekov',
      'KSV': 'Adrian Bartosiński',
      'OKT': 'Amiran Gogoladze',
      // Ganó el título del wélter de AMC el 4-11-2026; antes, en el ligero.
      'AMK': 'Alexander Sarnavskiy',
      'BKC': 'Jun Seo Choi',
      'DPT': 'Ibuki Shimada',
      'FNT': 'Kamil Kraska',
      'FUR': 'Dilano Taylor',
      'JSK': 'Mulatebieke Aili',
      'SLV': 'Fabricio Jonas da Silva Martins',
      'RFC': 'Tae Young Yoon',
      'SHO': 'Ryuichiro Sumimura',
    };
    campeones.forEach((liga, nombre) {
      expect(de(liga).where((f) => f.rank == 0).map((f) => f.name), [nombre], reason: liga);
    });
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 11-11-2026)', () {
    const oficial = [
      'Ian Machado Garry', 'Carlos Prates', 'Michael Morales', 'Jack Della Maddalena', 'Gabriel Bonfim',
      'Sean Brady', 'Belal Muhammad', 'Leon Edwards', 'Mike Malott', 'Kamaru Usman', 'Uros Medic',
      'Yaroslav Amosov', 'Joaquin Buckley', 'Daniel Rodriguez', 'Kevin Holland',
    ];
    final top = de('UFA').where((f) => f.rank >= 1 && f.rank <= 15).toList()..sort((a, b) => a.rank.compareTo(b.rank));
    expect(top.map((f) => f.name).toList(), oficial);
  });

  test('cada liga, un campeón y un ranking sin huecos ni repetidos', () {
    kEtiquetasPorLiga.forEach((liga, _) {
      final d = de(liga);
      if (d.isEmpty || liga == 'DWC') return;
      // Cage Warlords, vacante: del Valle y el #2 lo pelean en junio (Manager.kTituloVacanteDeSalida).
      if (liga != 'CWL') expect(d.where((f) => f.rank == 0), hasLength(1), reason: liga);
      final puestos = d.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
      expect(puestos, List.generate(puestos.length, (i) => i + 1), reason: liga);
      expect(d.where((f) => f.rank > 15 && f.rank != 99), isEmpty, reason: liga);
    });
  });

  test('los récords son coherentes y los 0-0 están en la AFL', () {
    for (final f in base.where((f) => f.weightClass == _peso)) {
      expect(f.kos + f.subs, lessThanOrEqualTo(f.wins), reason: f.name);
      if (f.leagueTag != 'AFL') expect(f.wins + f.losses + f.draws, greaterThan(0), reason: f.name);
    }
  });

  test('el wélter está en la escala del ligero', () {
    // La plantilla entera: la UFA del wélter no puede ser mucho mejor que la
    // del ligero. Su top 15 sí sale más alto: en Fight Matrix el wélter de la
    // UFC tiene más puntos arriba.
    expect((media(de('UFA')) - media(de('UFA', _ligero))).abs(), lessThan(2.5));
    expect(media(de('UFA')), greaterThan(media(de('PFC'))));
    expect(media(de('PFC')), greaterThan(media(de('OKT'))));
    expect(media(de('OKT')), greaterThan(media(de('WOW'))));
    expect(media(de('WOW')), greaterThan(media(de('AFL'))));
  });

  test('quien pelea ya en otra parte no está donde lo tenía la base', () {
    // Pasan al wélter: Soldic pelea en el de la UFC; Christian Lee, en el de
    // la ONE (sus 170 libras); Hermansson y Curtis bajaron del medio.
    for (final n in ['Roberto Soldic', 'Christian Lee', 'Jack Hermansson', 'Chris Curtis']) {
      expect(uno(n).weightClass, _peso, reason: n);
    }
    expect(uno('Roberto Soldic').leagueTag, 'UFA');
    // Los campeones que se fueron: Clancy ganó en la Contender y firma con la
    // UFA; Piersma (LFA) y Tandia (Hexagone) pelean en la PFL; Boynazarov
    // (UAE Warriors), en Mangu.
    expect(uno('Sean Clancy Jr.').leagueTag, 'UFA');
    expect(uno('Jonathan Piersma').leagueTag, 'PFL');
    expect(uno('Oualy Tandia').leagueTag, 'PFL');
    expect(uno('Khotam Boynazarov').leagueTag, 'MPL');
    // André Fialho nunca peleó en WOW (la base lo hacía su campeón): sus
    // últimas peleas, en Ice Cage y en Ares.
    expect(uno('André Fialho').leagueTag, 'ARS');
    expect(de('WOW').map((f) => f.name), isNot(contains('André Fialho')));
  });

  test('los homónimos no se mezclan, y la misma persona no está dos veces', () {
    // El David Martinez del gallo de la UFA (14-1) no es el del wélter de la
    // PFL (17-6), ni el Isaac Moreno amateur de la AFL es el de la Contender.
    expect(uno('David Martinez').weightClass, 'Bantamweight (135 lbs)');
    expect(uno('Isaac Moreno').leagueTag, 'AFL');
    // Ok Rae Yoon una sola vez (Fight Matrix lo escribe al revés).
    expect(base.where((f) => f.name == 'Rae Yoon Ok'), isEmpty);
    expect(base.where((f) => f.name == 'Ok Rae Yoon'), hasLength(1));
    // Récords inventados que eran de la misma persona: al día.
    expect(uno('Li Jingliang').wins, 19);
    expect(uno('Masayuki Kikuiri').leagueTag, 'PNK');
  });

  test('las ligas de noviembre tienen ya wélter', () {
    for (final liga in ['BCF', 'CFF', 'OPF', 'OCG', 'RCH', 'MPL', 'SHB', 'ALP', 'ARS']) {
      expect(de(liga).length, greaterThanOrEqualTo(10), reason: liga);
    }
  });

  group('el circuito español', () {
    test('la AFL sigue siendo la cantera grande, con los amateurs por debajo', () {
      final afl = de('AFL');
      final amateurs = afl.where((f) => f.wins + f.losses == 0).toList();
      final pros = afl.where((f) => f.wins + f.losses > 0).toList();
      expect(afl.length, greaterThanOrEqualTo(200));
      expect(amateurs.length, greaterThanOrEqualTo(150));
      expect(media(amateurs), lessThan(media(pros) - 2));
    });

    test('un español que pelea en una liga del juego está en ella', () {
      // Su última pelea, en la Brave CF.
      // El jugador lo movió a WOW (noviembre de 2026): es donde pelea ahora.
      expect(uno('Enrique Marin').leagueTag, 'WOW');
    });
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
