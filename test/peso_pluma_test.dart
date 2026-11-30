// El peso pluma, revisado liga a liga contra fuentes reales en noviembre de 2026,
// con el mismo criterio que el ligero. Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Featherweight (145 lbs)';

void main() {
  final base = generateDatabase();
  List<Fighter> plumas(String liga) {
    final tags = kEtiquetasPorLiga[liga]!;
    return base.where((f) => f.weightClass == _peso && tags.contains(f.leagueTag)).toList();
  }

  Fighter uno(String n) => base.firstWhere((f) => f.name == n);

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Alexander Volkanovski',
      'PFC': 'Timur Khizriev',
      'ONI': 'Elbek Alyshov',
      'RIZ': 'Rajabali Shaidullaev',
      'ACL': 'Islam Omarov',
      'KSV': 'Patryk Kaczmarczyk',
      'OKT': 'Mochamed Machaev',
      'CWL': 'Nik Bagley',
      'SHO': 'Tateo Iida',
      // Ganó en Rizin en agosto, pero el cinturón de DEEP es suyo.
      'DPT': 'Arata Mizuno',
      'RFC': 'Yryskeldi Duisheev',
      'WOW': 'Ze Machado',
      'FNT': 'Eduard Kexel',
      'SLV': 'Emerson Augusto',
      'BKC': 'Seong Hyeok Bang',
      'HXM': 'Nika Kobakhidze',
      'JSK': 'Jizheng Wang',
      'GWR': 'Sylvester Chipfumbu',
    };
    campeones.forEach((liga, nombre) {
      final coronas = plumas(liga).where((f) => f.rank == 0).map((f) => f.name);
      expect(coronas, [nombre], reason: liga);
    });
  });

  test('cada liga con cinturón tiene un solo campeón', () {
    kEtiquetasPorLiga.forEach((liga, _) {
      final d = plumas(liga);
      if (d.isEmpty || liga == 'DWC') return;
      expect(d.where((f) => f.rank == 0), hasLength(1), reason: liga);
    });
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 11-11-2026)', () {
    const oficial = [
      'Movsar Evloev', 'Diego Lopes', 'Lerone Murphy', 'Aljamain Sterling', 'Jean Silva', 'Arnold Allen',
      'Yair Rodriguez', 'Youssef Zalal', 'Kevin Vallejos', 'Steve Garcia', 'Aaron Pico', 'Melquizael Costa',
      'Brian Ortega', 'Patricio Freire', 'David Onama',
    ];
    final top = plumas('UFA').where((f) => f.rank >= 1 && f.rank <= 15).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    expect(top.map((f) => f.name).toList(), oficial);
  });

  test('ningún ranking tiene huecos, puestos repetidos ni más de quince', () {
    kEtiquetasPorLiga.forEach((liga, _) {
      final d = plumas(liga);
      if (d.isEmpty) return;
      final puestos = d.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
      expect(puestos, List.generate(puestos.length, (i) => i + 1), reason: liga);
      expect(d.where((f) => f.rank > 15 && f.rank != 99), isEmpty, reason: liga);
    });
  });

  test('los récords son coherentes y los 0-0 están en la AFL', () {
    for (final f in base.where((f) => f.weightClass == _peso)) {
      expect(f.kos + f.subs, lessThanOrEqualTo(f.wins), reason: f.name);
    }
    for (final f in base.where((f) => f.weightClass == _peso && f.leagueTag != 'AFL')) {
      expect(f.wins + f.losses + f.draws, greaterThan(0), reason: f.name);
    }
  });

  test('el pluma está en la escala del ligero', () {
    double media(String liga) => plumas(liga).map(_media).reduce((a, b) => a + b) / plumas(liga).length;
    // Antes, la UFA tenía 85 de media en el pluma y 80 en el ligero: la misma
    // liga no puede ser mucho mejor en un peso que en otro.
    final ligeroUfa = base
        .where((f) => f.weightClass == 'Lightweight (155 lbs)' && f.leagueTag == 'UFA')
        .map(_media)
        .toList();
    final mediaLigero = ligeroUfa.reduce((a, b) => a + b) / ligeroUfa.length;
    expect((media('UFA') - mediaLigero).abs(), lessThan(2.5));
    expect(media('UFA'), greaterThan(media('ACL')));
    expect(media('ACL'), greaterThan(media('OKT')));
    expect(media('OKT'), greaterThan(media('WOW')));
    expect(media('WOW'), greaterThan(media('AFL')));
  });

  test('los nombres cambiados son ya los reales, y los retirados de RISING no están', () {
    for (final n in [
      'Razhabali Shaydullaev', 'Daniel Requejo', 'Theo Bashfield', 'Juan Carlos Izquierdas',
      'Daisuke Yamamura', 'Kazuyuki Miyata', 'Yuichiro Nagashima',
    ]) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
    for (final n in ['Rajabali Shaidullaev', 'Daniel Requeijo', 'Theodore Bashford', 'Juan Izquierdo']) {
      expect(base.where((f) => f.name == n), hasLength(1), reason: n);
    }
  });

  test('quien cambió de promotora ya no está en la antigua', () {
    // Campeón de Fury en octubre, debutó en la UFC en noviembre.
    expect(uno('Carlos Calderon').leagueTag, 'UFA');
    // Campeón de la LFA, ganó en la Contender Series en octubre.
    expect(uno('Erick Visconde').leagueTag, 'UFA');
    // Campeones del pluma que la base tenía en el ligero, y Antun Racic, en el pesado.
    expect(uno('Eduard Kexel').weightClass, _peso);
    expect(uno('Emerson Augusto').weightClass, _peso);
    expect(uno('Antun Racic').weightClass, _peso);
    // Los campeones de la base que ya no lo son se van con su promotora: Keita
    // perdió el de Oktagon y pelea en la UFC; Khabibullin pelea en la ACA.
    expect(uno('Losene Keita').leagueTag, 'UFA');
    expect(uno('Gleb Khabibullin').leagueTag, 'ACA');
  });

  test('el Road to UFC no es la UFC', () {
    // Fight Matrix lo llama "UFC", pero solo el ganador del torneo firma.
    for (final n in ['Bin Xie', 'Yuito Yanagawa', 'Gwan Woo Lim']) {
      expect(uno(n).leagueTag, 'DWCS', reason: n);
    }
    // Quien cayó en el torneo vuelve a su liga.
    expect(uno('Jin Aoi').leagueTag, 'ABYSS');
  });

  test('quien pelea fuera del juego va a la última liga del juego que pisó desde 2023', () {
    // Su última promotora no está; su historial de Fight Matrix dice dónde estuvo.
    expect(uno('Jair Perez').leagueTag, 'GC');
    expect(uno('Wilson Reis').leagueTag, 'CW');
    // Su última promotora es la RCC: desde noviembre de 2026 está en el juego.
    expect(uno('Edgar Sargsyan').leagueTag, 'RCH');
    // Un "AFL" de fuera (Arequipa, Azteca, Kirguistán, Egipto) no es la Ansgar:
    // quien solo pisó esas se queda fuera, y Hassan Mandour va a los UAE
    // Warriors, donde también peleó.
    for (final n in ['Lucas Daniel Padilha Nunes', 'Ivan Cuayla', 'Juan Carlos Navarro']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
    // Zhanbolot Uzenov tampoco entra en la AFL española: peleó en la Alash
    // Pride, que desde noviembre de 2026 está en el juego.
    expect(uno('Zhanbolot Uzenov').leagueTag, 'ALP');
    expect(uno('Hassan Mandour').leagueTag, 'GWR');
  });

  test('las ligas nuevas tienen pluma', () {
    for (final liga in ['LGA', 'FUR', 'FNT', 'JSK', 'GWR', 'SLV', 'BKC', 'HXM']) {
      expect(plumas(liga).length, greaterThanOrEqualTo(10), reason: liga);
    }
  });

  test('los inventados no están', () {
    // Futbolistas sudafricanos en la liga africana, y nombres retocados sin
    // nadie real detrás.
    for (final n in [
      'Katlego Mphela', 'Thulani Serero', 'Jabulani Mokoena', 'Jeongjun Parkk', 'Kim Jong-mann',
      'Marcus De La Cruzado', 'Joji Subarano', 'Gamid Gasanbek', 'Tobiasz Lem',
    ]) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });

  test('ningún apodo es el apellido cambiado de antes', () {
    expect(uno('Theodore Bashford').nickname, isNot('Bashfield'));
    expect(uno('Kevin Cordero').nickname, isNot('Corderas'));
    expect(uno('Josh Hokit').nickname, isNot('Hokum'));
  });

  // El jugador: "comienza con el peso pluma igual que todo lo que hemos hecho
  // en el ligero, incluye el máximo de peleadores en general y de españoles".
  group('el circuito español', () {
    test('la AFL es una cantera grande, con los amateurs por debajo de los profesionales', () {
      final afl = plumas('AFL');
      final amateurs = afl.where((f) => f.wins + f.losses == 0).toList();
      final pros = afl.where((f) => f.wins + f.losses > 0).toList();
      expect(afl.length, greaterThanOrEqualTo(180));
      expect(amateurs.length, greaterThanOrEqualTo(150));
      double media(List<Fighter> l) => l.map(_media).reduce((a, b) => a + b) / l.length;
      expect(media(amateurs), lessThan(media(pros) - 2));
      expect(amateurs.map(_media).reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(61));
    });

    test('la AFL no tiene campeón profesional del pluma: hace de campeón el mejor', () {
      final afl = plumas('AFL');
      final campeon = afl.singleWhere((f) => f.rank == 0);
      expect(campeon.wins, greaterThan(0));
      for (final f in afl.where((f) => f.wins + f.losses > 0)) {
        expect(_media(f), lessThanOrEqualTo(_media(campeon)), reason: f.name);
      }
    });

    test('cada español en su sitio', () {
      // En la PFL (PFL Africa) y en WOW, donde pelean.
      expect(uno('Ignacio Campos').leagueTag, 'PFL');
      expect(uno('Kevin Cordero').leagueTag, 'PFL');
      expect(uno('Jose Torres').leagueTag, 'WOW');
      expect(uno('Theodore Bashford').leagueTag, 'WOW');
      // Amateur en la vida real: de WOW con un récord inventado a la AFL con 0-0.
      expect(uno('Marc Cervera').leagueTag, 'AFL');
      expect(uno('Marc Cervera').wins + uno('Marc Cervera').losses, 0);
    });

    test('los duplicados del ligero no entran otra vez', () {
      // Nicolas Medina, Iker Davila... ya estaban en el ligero desde su pasada.
      for (final n in ['Nicolas Medina', 'Iker Davila', 'Diego Mejias', 'Bernardo dos Passos']) {
        expect(base.where((f) => f.name == n), hasLength(1), reason: n);
      }
    });
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
