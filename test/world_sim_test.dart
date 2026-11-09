// Aviso del jugador: "los peleadores a medida que pasan los años deben
// retirarse y que aparezcan nuevas promesas; no es normal Gaethje en 2040".
//
// La base era una foto fija de 2026. Estos tests avanzan el mundo décadas y
// exigen que siga siendo un mundo creíble: gente de edad razonable, divisiones
// llenas, nivel estable y caras nuevas arriba.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Lightweight (155 lbs)';

Fighter _yo({int rank = 8}) => Fighter(
      name: 'Yo', nickname: '', age: 26, weightClass: _peso,
      striking: 84, grappling: 84, submissions: 84, takedownDefense: 84,
      power: 84, cardio: 84, chin: 84, discipline: 80,
      injuryProneness: 80, fightIq: 84, charisma: 70,
    )..rank = rank;

Manager _en(String liga, {int rank = 8}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _yo(rank: rank))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 500
    ..contractSize = 500
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

/// Avanza el calendario [anos] años enteros, sin que el jugador pelee.
void _pasarAnos(Manager m, int anos) {
  for (int i = 0; i < anos * 180; i++) {
    m.pendingEvent = null;
    m.currentOffer = null;
    m.injuredWeeks = 0;
    m.currentFighter.age = 26; // el jugador no se retira en esta prueba
    m.advanceWeek();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('el paso del tiempo', () {
    test('en 15 años la generación de 2026 ya no domina', () {
      final m = _en('UFA');
      final originales = m.mundo.map((f) => f.name).toSet();

      _pasarAnos(m, 15);

      final siguen = m.mundo.where((f) => originales.contains(f.name)).length;
      expect(siguen / originales.length, lessThan(0.35),
          reason: 'quedan $siguen de ${originales.length}: siguen compitiendo '
              'demasiados de 2026 en ${m.year}');

      final ufa = m.getLeagueRanking(m.currentLeague!);
      final topNuevos = ufa
          .where((f) => f.rank <= 15 && !originales.contains(f.name) && f.name != 'Yo')
          .length;
      expect(topNuevos, greaterThan(5),
          reason: 'solo $topNuevos caras nuevas en el top 15 de la UFA: las '
              'promesas tienen que llegar arriba de verdad');
    });

    test('en 2050 no queda nadie imposible', () {
      final m = _en('UFA');
      _pasarAnos(m, 24);

      final edades = m.mundo.map((f) => f.age).toList()..sort();
      expect(edades.last, lessThanOrEqualTo(47),
          reason: 'el más viejo tiene ${edades.last} años');
      final media = edades.reduce((a, b) => a + b) / edades.length;
      expect(media, inInclusiveRange(25.0, 34.0),
          reason: 'edad media del mundo: $media');
    });

    test('las divisiones no se vacían ni se inflan', () {
      final m = _en('UFA');
      // Como una carrera nueva: el mundo nace con su plantilla mínima.
      m.rellenarPlantillas();
      final antes = m.mundo.length;

      _pasarAnos(m, 20);

      final despues = m.mundo.length;
      expect(despues, inInclusiveRange(antes * 0.9, antes * 1.15),
          reason: 'mundo de $antes a $despues peleadores');

      final divisionUfa = m.mundo
          .where((f) => f.leagueTag == 'UFA' && f.weightClass == _peso)
          .length;
      expect(divisionUfa, greaterThanOrEqualTo(16),
          reason: 'la división del jugador tiene $divisionUfa peleadores');
    });

    test('el nivel de la UFA se mantiene: los relevos dan la talla', () {
      final m = _en('UFA');
      double mediaUfa() {
        final v = m.mundo.where((f) => f.leagueTag == 'UFA').map(nivelDe).toList();
        return v.reduce((a, b) => a + b) / v.length;
      }

      final antes = mediaUfa();
      _pasarAnos(m, 20);
      final despues = mediaUfa();

      expect((despues - antes).abs(), lessThan(7),
          reason: 'la UFA pasa de $antes a $despues de media');
    });

    test('ninguna liga pierde nivel con los años, tampoco las de entrada', () {
      // Medido: las promesas se calibraban contra la media del momento. Como
      // los mejores suben cada año y las promesas entran por debajo, WOW
      // perdía 8 puntos en 20 años y AFL otros 8. Ahora se miden contra el
      // nivel con el que nació el mundo.
      final m = _en('UFA');
      double media(String acr) {
        final tags = kEtiquetasPorLiga[acr]!;
        final v = m.mundo.where((f) => tags.contains(f.leagueTag)).map(nivelDe).toList();
        return v.reduce((a, b) => a + b) / v.length;
      }

      const ligas = ['UFA', 'PFC', 'ACL', 'OKT', 'CBC', 'WOW', 'AFL'];
      final antes = {for (final l in ligas) l: media(l)};
      _pasarAnos(m, 20);
      for (final l in ligas) {
        expect((media(l) - antes[l]!).abs(), lessThan(3),
            reason: '$l pasa de ${antes[l]} a ${media(l)}');
      }
    });

    test('la escalera de ligas sigue teniendo sentido', () {
      final m = _en('UFA');
      _pasarAnos(m, 20);

      double media(String tag) {
        final v = m.mundo.where((f) => f.leagueTag == tag).map(nivelDe).toList();
        return v.reduce((a, b) => a + b) / v.length;
      }

      expect(media('UFA'), greaterThan(media('KOC')));
      expect(media('KOC'), greaterThan(media('WOW')));
      expect(media('WOW'), greaterThan(media('AFL')));
    });

    test('nunca se repite un nombre, ni con mil promesas', () {
      final m = _en('UFA');
      _pasarAnos(m, 25);

      final nombres = m.mundo.map((f) => f.name).toList();
      expect(nombres.toSet().length, nombres.length,
          reason: 'el juego identifica a los peleadores por nombre');
    });

    test('todo el mundo pertenece a una liga', () {
      final m = _en('UFA');
      _pasarAnos(m, 10);
      for (final f in m.mundo) {
        expect(ligaDeEtiqueta(f.leagueTag), isNotNull,
            reason: '${f.name} lleva la etiqueta "${f.leagueTag}"');
      }
    });

    test('los récords crecen con los años', () {
      final m = _en('UFA');
      final veterano = m.mundo.firstWhere((f) => f.age == 27 && f.leagueTag == 'UFA');
      final antes = veterano.wins + veterano.losses;

      _pasarAnos(m, 4);

      expect(veterano.wins + veterano.losses, greaterThan(antes),
          reason: 'cuatro años compitiendo tienen que notarse en el récord');
    });

    test('se queda memoria de quienes se fueron', () {
      final m = _en('UFA');
      _pasarAnos(m, 8);
      expect(m.leyendasRetiradas, isNotEmpty);
      expect(m.leyendasRetiradas.first.ano, greaterThan(2026));
    });
  });

  group('el jugador no se ve arrastrado', () {
    test('su puesto no cambia por el recálculo anual', () {
      final m = _en('UFA', rank: 6);
      for (int i = 0; i < 400; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.currentFighter.rank, inInclusiveRange(1, 15),
          reason: 'sigue clasificado');
      final ranking = m.getLeagueRanking(m.currentLeague!);
      final puestos = ranking.where((f) => f.rank <= 15).map((f) => f.rank).toList();
      expect(puestos.toSet().length, puestos.length, reason: 'sin duplicados');
    });

    test('siendo campeón, los años pasan y el cinturón sigue siendo suyo', () {
      final m = _en('UFA', rank: 1);
      final campeon = m
          .getLeagueRanking(m.currentLeague!)
          .firstWhere((f) => f.rank == 0);
      m.resolveProfessionalFight(
        opponent: campeon, playerWon: true, isDraw: false, winMethod: 'KO',
        round: 1, finalPurse: 5000, originalContractSize: 500,
      );

      _pasarAnos(m, 6);

      expect(m.currentFighter.rank, 0);
      expect(m.getChampion('UFA', _peso)!.fighterName, 'Yo');
    });

    test('si se retira el campeón NPC, el título pasa a otro', () {
      final m = _en('UFA');
      final campeon = m.getChampion('UFA', _peso)!.fighterName;
      m.mundo.firstWhere((f) => f.name == campeon).age = 44;

      _pasarAnos(m, 6);

      final ranking = m.getLeagueRanking(m.currentLeague!);
      expect(ranking.where((f) => f.rank == 0), hasLength(1));
      expect(m.getChampion('UFA', _peso), isNotNull);
    });

    test('el rival de la pelea firmada no se retira antes de la pelea', () {
      final m = _en('UFA');
      final rival = m.mundo.firstWhere((f) => f.leagueTag == 'UFA');
      rival.age = 45;
      m.scheduledFight = ScheduledFight(rival, 4, 6, 2099, 1000);
      m.month = 12;
      m.week = 15;

      m.advanceWeek();

      expect(m.mundo.contains(rival), isTrue);
      expect(rival.age, 45, reason: 'es intocable hasta que pelee');
    });
  });

  group('guardar y cargar', () {
    test('el mundo vuelve exactamente como estaba', () async {
      final m = _en('UFA');
      _pasarAnos(m, 5);
      final peleador = m.mundo.firstWhere((f) => f.rank == 1);
      final nombres = m.mundo.map((f) => f.name).toSet();
      final campeon = m.getChampion('UFA', _peso)!.fighterName;
      final edad = peleador.age;
      final victorias = peleador.wins;

      m.pedirGuardadoDelMundo();
      await SaveGame.save(m);

      final c = (await SaveGame.load())!;
      expect(c.tieneMundo, isTrue);
      expect(c.mundo.map((f) => f.name).toSet(), nombres);
      expect(c.getChampion('UFA', _peso)!.fighterName, campeon,
          reason: 'el campeón no vuelve a ser el de 2026 al recargar');
      final mismo = c.mundo.firstWhere((f) => f.name == peleador.name);
      expect(mismo.age, edad);
      expect(mismo.wins, victorias);
      // El nivel de partida no se recalcula al cargar: si no, la deriva volvería.
      expect(c.nivelesMundo, m.nivelesMundo);
    });

    test('tu cinturón sobrevive a cerrar la app', () async {
      final m = _en('UFA', rank: 1);
      final campeon = m
          .getLeagueRanking(m.currentLeague!)
          .firstWhere((f) => f.rank == 0);
      m.resolveProfessionalFight(
        opponent: campeon, playerWon: true, isDraw: false, winMethod: 'KO',
        round: 1, finalPurse: 5000, originalContractSize: 500,
      );
      await SaveGame.save(m);

      final c = (await SaveGame.load())!;
      expect(c.getChampion('UFA', _peso)!.fighterName, 'Yo');
      expect(c.currentFighter.rank, 0);
      expect(c.getLeagueRanking(c.currentLeague!).first.name, 'Yo');
    });

    test('un mundo corrupto no se lleva la carrera por delante', () async {
      final m = _en('UFA');
      await SaveGame.save(m);
      final p = await SharedPreferences.getInstance();
      await p.setString('mma_manager_world_v1', '{esto no es json');

      final c = await SaveGame.load();

      expect(c, isNotNull, reason: 'la carrera tiene que cargar igual');
      expect(c!.currentFighter.name, 'Yo');
      expect(c.tieneMundo, isFalse, reason: 'se regenera al entrar');
    });

    test('una partida antigua sin mundo se pone al día al cargar', () {
      final m = Manager(name: 'P', currentFighter: _yo())
        ..isProfessional = true
        ..year = 2036
        ..initGlobalFighters(generateDatabase());

      m.ponerMundoAlDia();

      final viejo = m.mundo.map((f) => f.age).reduce(max);
      expect(viejo, lessThan(60));
      expect(m.mundo.any((f) => f.age <= 23), isTrue,
          reason: 'tras diez años tiene que haber gente joven nueva');
    });

    test('renombrar a alguien funciona sobre un mundo guardado', () async {
      await NameOverrides.cargar();
      final f = generateDatabase().first;
      final original = f.name;

      await NameOverrides.poner(original, 'Otro Nombre');
      NameOverrides.aplicarAPeleadores([f]);
      expect(f.name, 'Otro Nombre');
      expect(f.nombreOriginal, original);

      await NameOverrides.quitar(original);
      NameOverrides.aplicarAPeleadores([f]);
      expect(f.name, original, reason: 'quitar el cambio devuelve el original');
      expect(f.nombreOriginal, isNull);
    });
  });
}

