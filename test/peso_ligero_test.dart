// El peso ligero, revisado liga a liga contra fuentes reales en noviembre de 2026.
// Los nombres son los del juego. Fuentes y límites, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Lightweight (155 lbs)';

void main() {
  final base = generateDatabase();
  List<Fighter> ligeros(String liga) {
    final tags = kEtiquetasPorLiga[liga]!;
    return base.where((f) => f.weightClass == _peso && tags.contains(f.leagueTag)).toList();
  }

  test('el campeón de cada liga es el real', () {
    const campeones = {
      'UFA': 'Justin Gaethje',
      'PFC': 'Usman Nurmagomedov',
      'ONI': 'Tang Kai',
      'RIZ': 'Luiz Gustavo',
      'ACL': 'Daud Shaikhaev',
      'OKT': 'Mateusz Legierski',
      'CWL': 'Ieuan Davies',
      // Sarnavskiy ganó el título del wélter de AMC el 4-11-2026 y pasó a ese
      // peso: el del ligero es del número uno.
      'AMK': 'Andrey Goncharov',
      'SHO': 'Yuji Yannick Ephoevi',
      'DPT': 'Juri Ohara',
      'RFC': 'Kamil Magomedov',
      // Título vacante: hace de campeón su número uno oficial.
      'KSV': 'Valeriu Mircea',
      // Las promotoras nuevas: quien ganó su última pelea por el título profesional.
      'LGA': 'Ansar Khamzaev',
      'FUR': 'Hector Saenz',
      'FNT': 'Marko Bojkovic',
      'JSK': 'Rustambek Nurzhanov',
      'GWR': 'Vladyslav Rudniev',
      'SLV': 'Marcelo Medeiros',
    };
    campeones.forEach((liga, nombre) {
      final coronas = ligeros(liga).where((f) => f.rank == 0).map((f) => f.name);
      expect(coronas, [nombre], reason: liga);
    });
  });

  test('el top 15 de la UFA es el del ranking oficial (ufc.com, 11-11-2026)', () {
    const oficial = [
      'Justin Gaethje', 'Ilia Topuria', 'Arman Tsarukyan', 'Charles Oliveira', 'Max Holloway',
      'Paddy Pimblett', 'Benoit Saint Denis', 'Quillan Salkilld', 'Mauricio Ruffy', 'Salahdine Parnasse',
      'Mateusz Gamrot', 'Rafael Fiziev', 'Tom Nolan', 'Renato Moicano', 'Dan Hooker', 'Grant Dawson',
    ];
    final top = ligeros('UFA').where((f) => f.rank <= 15).toList()
      ..sort((a, b) => a.rank.compareTo(b.rank));
    expect(top.map((f) => f.name).toList(), oficial);
  });

  test('ningún ranking tiene huecos ni puestos repetidos', () {
    kEtiquetasPorLiga.forEach((liga, _) {
      final d = ligeros(liga);
      if (d.isEmpty) return;
      final puestos = d.where((f) => f.rank <= 15).map((f) => f.rank).toList()..sort();
      final inicio = puestos.isEmpty ? 0 : puestos.first;
      expect(puestos, List.generate(puestos.length, (i) => inicio + i), reason: liga);
    });
  });

  test('los récords son coherentes', () {
    for (final f in base.where((f) => f.weightClass == _peso)) {
      expect(f.kos + f.subs, lessThanOrEqualTo(f.wins), reason: f.name);
    }
    // Un 0-0 es un amateur de verdad, y los amateurs están todos en la AFL, la
    // cantera. Una exhibición no cuenta como debut: Jordi Nacher pasaba por
    // profesional de WOW con una.
    for (final f in base.where((f) => f.weightClass == _peso && f.leagueTag != 'AFL')) {
      expect(f.wins + f.losses + f.draws, greaterThan(0), reason: f.name);
    }
  });

  test('ningún apellido sale en minúscula', () {
    // Lo cazó el emulador: "Jefferson dos santoro".
    const particulas = {
      'de', 'da', 'do', 'dos', 'das', 'del', 'la', 'van', 'von', 'el', 'al', 'ben', 'bin', 'uulu', 'kyzy',
      'y', 'e', 'der', 'den', 'le', 'di', 'du',
    };
    for (final f in base) {
      final palabras = f.name.split(' ');
      for (final p in palabras.skip(1)) {
        if (particulas.contains(p)) continue;
        expect(p[0], p[0].toUpperCase(), reason: f.name);
      }
    }
  });

  test('nadie está dos veces en la base', () {
    final nombres = base.map((f) => f.name).toList();
    expect(nombres.toSet().length, nombres.length);
  });

  test('quien cambió de promotora ya no está en la antigua', () {
    Fighter uno(String n) => base.firstWhere((f) => f.name == n);
    expect(uno('Salahdine Parnasse').leagueTag, 'UFA');
    expect(uno('Akbar Abdullaev').leagueTag, 'UFA');
    expect(uno('Mateusz Legierski').leagueTag, 'OKT');
    expect(uno('Sidney Outlaw').leagueTag, 'ACA');
    expect(uno('Juri Ohara').leagueTag, 'ABYSS');
    expect(uno('Shinya Aoki').leagueTag, 'RIZIN');
  });

  test('cada liga sigue en su peldaño de nivel', () {
    // Medido en su ranking (campeón y top 15). La media de toda la plantilla
    // baja con cada peleador de fondo que entra: el rescate por historial metió
    // en la ACA a nueve que ya pelean por debajo, y la dejó 0,2 por debajo de
    // KSW con el mismo ranking de antes.
    double media(String liga) {
      final d = ligeros(liga).where((f) => f.rank <= 15).toList();
      final suma = d.fold<int>(
          0,
          (a, f) =>
              a + f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq);
      return suma / (d.length * 8);
    }

    expect(media('UFA'), greaterThan(media('ACL')));
    expect(media('ACL'), greaterThan(media('KSV')));
    expect(media('KSV'), greaterThan(media('OKT')));
    expect(media('OKT'), greaterThan(media('WOW')));
    expect(media('WOW'), greaterThan(media('AFL')));
  });

  test('el nivel se compara entre ligas: lo mejor de WOW roza lo último de la UFA', () {
    final ufa = ligeros('UFA').map(_media).toList()..sort();
    final wow = ligeros('WOW').map(_media).toList()..sort();
    expect(wow.last, greaterThan(ufa.first));
    final superados = ufa.where((m) => m < wow.last).length;
    expect(superados, lessThan(ufa.length * 0.2), reason: '$superados de ${ufa.length}');
  });

  test('un veterano de media tabla no tiene números de campeón', () {
    Fighter uno(String n) => base.firstWhere((f) => f.name == n);
    expect(_media(uno('Drakkar Klose')), lessThan(78));
    expect(uno('Drakkar Klose').submissions, lessThan(70));
    expect(_media(uno('Ilia Topuria')), greaterThan(_media(uno('Drakkar Klose')) + 15));
  });

  test('una liga nueva no queda vacía en ligero y no deja sin rivales a los demás pesos', () {
    for (final liga in ['LGA', 'FUR', 'FNT', 'JSK', 'GWR', 'SLV', 'BKC', 'HXM']) {
      expect(ligeros(liga).length, greaterThanOrEqualTo(18), reason: liga);
    }
    final wc = Fighter(
      name: 'Yo', nickname: '', age: 26, weightClass: 'Welterweight (170 lbs)',
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70, power: 69, cardio: 71, chin: 70,
      discipline: 70, injuryProneness: 70, fightIq: 70, charisma: 65,
    );
    final m = Manager(name: 'P', currentFighter: wc)..initGlobalFighters(generateDatabase());
    final gulf = availableLeagues.firstWhere((l) => l.acronym == 'GWR');
    expect(m.getLeagueRanking(gulf), isNotEmpty);
  });

  test('quien pelea fuera del juego está en la última liga del juego que pisó desde 2023', () {
    // El jugador: "mete esto como en el pluma". Su última promotora no está;
    // su historial de Fight Matrix dice dónde estuvo.
    Fighter uno(String n) => base.firstWhere((f) => f.name == n);
    expect(uno('Kegan Gennrich').leagueTag, 'LGA');
    expect(uno('Niko Aikonen').leagueTag, 'ONE');
    expect(uno('Iler Bakhtiyar Uulu').leagueTag, 'FUR');
    expect(uno('Javier Garcia').leagueTag, 'CW');
    // Fight Matrix llama "UFC" al Road to UFC: no son de la UFA.
    for (final n in ['Maheshate Hayisaer', 'Darrius Flowers', 'Victor Martinez']) {
      expect(uno(n).leagueTag, 'DWCS', reason: n);
    }
  });

  test('nadie está dos veces con el nombre en otro orden', () {
    // "Kai Tang" era el campeón Tang Kai otra vez; "Kyung Pyo Kim", Kim Kyung-pyo.
    for (final n in ['Kai Tang', 'Kyung Pyo Kim', 'Oh Ho Taek', 'Hayisaer Maheshat']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
    // Dos personas: récords distintos (25-7 y 15-4; 11-6 en el medio y 13-11
    // en el ligero). Y del repaso del mosca y el gallo: el mosca Seong Jae Kim
    // (9-10) no es el ligero Kim Seong-jae (3-2), ni Rui Chen (19-11, JCK) el
    // pluma de la ONE Chen Rui (10-5), ni Sung Hyun Park (4-2, Black Combat) el
    // Hyun Sung Park de la UFC (10-2). tool/ligero/al_reves.py junta a los que
    // tienen el mismo récord.
    const distintos = {'Douglas Felipe', 'Jin Tae Ho', 'Seong Jae Kim', 'Rui Chen', 'Sung Hyun Park'};
    final vistos = <String, String>{};
    for (final f in base.where((f) => !distintos.contains(f.name))) {
      final clave = (f.name.toLowerCase().split(RegExp(r'[\s-]+'))..sort()).join(' ');
      expect(vistos[clave], isNull, reason: '${f.name} / ${vistos[clave]}');
      vistos[clave] = f.name;
    }
  });

  test('nadie entra en una liga que no ha pisado', () {
    // Regionales de Rusia y Kazajistán: su promotora no está y nunca pisaron una liga del juego.
    for (final n in ['Dmitry Klimayev', 'Sayat Abdualia']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });

  test('la lista de Fight Matrix está en la base, cada uno en su última promotora', () {
    Fighter uno(String n) => base.firstWhere((f) => f.name == n);
    expect(base.where((f) => f.weightClass == _peso).length, greaterThan(900));
    // Se quedaron fuera del roster en la primera pasada.
    expect(uno('Salah Eddine Hamli').leagueTag, 'PFL');
    expect(uno('Diego Visanzay').leagueTag, 'CW');
    expect(uno('Takeshi Izumi').leagueTag, 'ABYSS');
    // Y los récords vienen de su ficha, no de un cartel viejo.
    expect(uno('Mor Dieye').wins, 5);
    expect(uno('Mor Dieye').losses, 0);
    expect(uno('Patricky Pitbull').losses, 16);
  });

  // Tercera pasada (noviembre de 2026). El jugador: "pon todos en su última
  // promotora, los que sean amateurs en la vida real ponlos con 0-0 en
  // profesional, incluye muchos españoles" y "AFL debe ser una gran cantera".
  group('el circuito español', () {
    Fighter uno(String n) => base.firstWhere((f) => f.name == n);

    test('la AFL es una cantera grande, con los amateurs por debajo de los profesionales', () {
      final afl = ligeros('AFL');
      final amateurs = afl.where((f) => f.wins + f.losses == 0).toList();
      final pros = afl.where((f) => f.wins + f.losses > 0).toList();
      expect(afl.length, greaterThanOrEqualTo(200));
      expect(amateurs.length, greaterThanOrEqualTo(150));
      double media(List<Fighter> l) => l.map(_media).reduce((a, b) => a + b) / l.length;
      expect(media(amateurs), lessThan(media(pros) - 4));
      expect(amateurs.map(_media).reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(61));
    });

    test('quien es amateur en la vida real entra con 0-0', () {
      // Sus cinturones de la AFL son amateur; antes llevaban su récord amateur
      // como si fuera profesional.
      for (final n in ['Samuel Tabi', 'Valentin Nifanti', 'Freddy Anthony Villena', 'Avel Santos']) {
        expect(uno(n).wins + uno(n).losses, 0, reason: n);
        expect(uno(n).leagueTag, 'AFL', reason: n);
      }
    });

    test('cada español en su sitio', () {
      expect(uno('Ilia Topuria').leagueTag, 'UFA');
      // Pelea en The Battle Championship, que no está, con una suelta en la ONE.
      expect(uno('Kevin Perdomo').leagueTag, 'AFL');
      // Peleó por el título de WOW en mayo de 2026.
      expect(uno('Zebenzui Ruiz').leagueTag, 'WOW');
      expect(uno('Oriol Arenas').leagueTag, 'AFL');
      expect(uno('Miguel Angel Lozano').leagueTag, 'WOW');
    });

    test('la AFL no tiene campeón profesional del ligero: hace de campeón el mejor', () {
      final afl = ligeros('AFL');
      final campeon = afl.singleWhere((f) => f.rank == 0);
      expect(campeon.wins, greaterThan(0), reason: 'un profesional, no un amateur');
      for (final f in afl.where((f) => f.wins + f.losses > 0)) {
        expect(_media(f), lessThanOrEqualTo(_media(campeon)), reason: f.name);
      }
    });

    test('los nombres cambiados de la AFL y WOW son ya los reales', () {
      for (final n in ['Samuel Tabia', 'Avel Santoro', 'Isaac de Jesurun', 'Ignacio Capellán', 'Corneliu Rotarel']) {
        expect(base.where((f) => f.name == n), isEmpty, reason: n);
      }
      for (final n in ['Isaac de Jesus', 'Ignacio Capella', 'Corneliu Lascar Rotaru']) {
        expect(base.where((f) => f.name == n), hasLength(1), reason: n);
      }
    });

    test('Hombres de Honor ya no está', () {
      expect(availableLeagues.where((l) => l.acronym == 'HDH'), isEmpty);
      expect(kEtiquetasPorLiga.containsKey('HDH'), isFalse);
    });
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
