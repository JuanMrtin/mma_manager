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
      'AMK': 'Alexander Sarnavskiy',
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

  test('el top 15 de la UFA es el del ranking oficial', () {
    const oficial = [
      'Justin Gaethje', 'Ilia Topuria', 'Arman Tsarukyan', 'Charles Oliveira', 'Max Holloway',
      'Paddy Pimblett', 'Benoit Saint Denis', 'Quillan Salkilld', 'Mauricio Ruffy', 'Salahdine Parnasse',
      'Mateusz Gamrot', 'Rafael Fiziev', 'Renato Moicano', 'Dan Hooker', 'Tom Nolan', 'Beneil Dariush',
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
      expect(f.wins + f.losses, greaterThan(0), reason: f.name);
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
    double media(String liga) {
      final d = ligeros(liga);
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
    expect(uno('Diego Visanzaya').leagueTag, 'CW');
    expect(uno('Takeshi Izumi').leagueTag, 'ABYSS');
    // Y los récords vienen de su ficha, no de un cartel viejo.
    expect(uno('Mor Dieng').wins, 5);
    expect(uno('Mor Dieng').losses, 0);
    expect(uno('Patricky Pitbull').losses, 16);
  });
}

double _media(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.fightIq) / 8;
