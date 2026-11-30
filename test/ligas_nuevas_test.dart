// Las promotoras que faltaban (noviembre de 2026). El jugador pidió meter a
// todos los de Fight Matrix del ligero y el pluma "en las ligas
// correspondientes" y eligió crear las que faltaban: las once donde pelea más
// gente (de 25 a 47 cada una en los dos pesos).
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/world_sim.dart';

const _lw = 'Lightweight (155 lbs)';
const _fw = 'Featherweight (145 lbs)';

void main() {
  final base = generateDatabase();

  test('las once están en el juego, con su color y en su escalón', () {
    for (final a in kLigasDeNoviembre) {
      final liga = availableLeagues.where((l) => l.acronym == a);
      expect(liga, hasLength(1), reason: a);
      expect(kEtiquetasPorLiga[a], [a]);
      expect(PromoSkin.of(a), isNot(same(PromoSkin.brand)), reason: '$a sin color');
      // Regionales: por debajo de la LFA (47).
      expect(liga.first.prestige, lessThan(kPrestigioLigaDeEntrada), reason: a);
    }
    final prestigios = availableLeagues.where((l) => l.acronym != 'DWC').map((l) => l.prestige).toList();
    expect(prestigios.toSet().length, prestigios.length, reason: 'cada liga en su escalón');
  });

  test('cada una tiene ligero y pluma con gente real, un campeón y su top 15', () {
    for (final a in kLigasDeNoviembre) {
      for (final peso in [_lw, _fw]) {
        final d = base.where((f) => f.leagueTag == a && f.weightClass == peso).toList();
        expect(d.length, greaterThanOrEqualTo(10), reason: '$a $peso');
        expect(d.where((f) => f.rank == 0), hasLength(1), reason: '$a $peso');
        final puestos = d.where((f) => f.rank >= 1 && f.rank <= 15).map((f) => f.rank).toList()..sort();
        expect(puestos, List.generate(puestos.length, (i) => i + 1), reason: '$a $peso');
        for (final f in d) {
          expect(f.wins + f.losses, greaterThan(0), reason: '${f.name}: los amateurs, en la AFL');
        }
      }
    }
  });

  test('quien pelea allí ya no está en la liga de antes', () {
    Fighter uno(String n) => base.firstWhere((f) => f.name == n);
    // Richie Lewis pelea en la Cage Fury FC; la pasada del ligero lo dejó en LGA
    // por su última pelea en la LFA.
    expect(uno('Richie Lewis').leagueTag, 'CFF');
    // Rafael Barbosa pelea en Pancrase.
    expect(uno('Rafael Barbosa').leagueTag, 'PNK');
  });

  test('una carrera en una liga nueva tiene rivales en todos los pesos', () {
    for (final peso in ['Welterweight (170 lbs)', _lw]) {
      final yo = Fighter(
        name: 'Yo', nickname: '', age: 26, weightClass: peso,
        striking: 70, grappling: 70, submissions: 68, takedownDefense: 70, power: 69, cardio: 71, chin: 70,
        discipline: 70, injuryProneness: 70, fightIq: 70, charisma: 65,
      );
      final m = Manager(name: 'P', currentFighter: yo)..initGlobalFighters(generateDatabase());
      final ocg = availableLeagues.firstWhere((l) => l.acronym == 'OCG');
      expect(m.getLeagueRanking(ocg), isNotEmpty, reason: peso);
    }
  });

  test('sus plantillas mínimas son de 30: se llenan sobre todo con gente real', () {
    expect(minimoDePlantilla('OCG|$_lw'), kPlantillaMinimaNuevas);
    expect(kPlantillaMinimaNuevas, 30);
    expect(minimoDePlantilla('LGA|$_lw'), kPlantillaMinima);
  });
}
