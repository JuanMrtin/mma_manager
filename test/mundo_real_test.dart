// El mundo que evoluciona con gente de verdad.
//
// El jugador (diciembre de 2026): "que todos los que lleguen a la UFC y a las
// ligas grandes vengan de otras y no sean inventados, al menos hasta que tenga
// que crearlos la máquina porque todos los de verdad ya se han retirado; que
// tengan potencial y se muevan de ligas realistamente".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';

bool _grande(String? acr) {
  final l = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
  return l != null && l.prestige >= kPrestigioLigaDeEntrada;
}

Fighter _f(String nombre, {int nivel = 70, int edad = 22, int w = 0, int l = 0}) => Fighter(
      name: nombre, nickname: '', age: edad,
      weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 65,
    )
      ..wins = w
      ..losses = l;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la base es gente real; en las grandes no nace nadie creado: se asciende a gente de abajo', () {
    final mundo = generateDatabase();
    expect(mundo.where((f) => f.creado), isEmpty, reason: 'nadie de la base es creado');
    final antes = <String, int>{};
    for (final f in mundo) {
      final k = '${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}';
      antes[k] = (antes[k] ?? 0) + 1;
    }
    final objetivos = objetivosDeDivision(mundo);
    rellenarPlantillasDelMundo(mundo, objetivos, Random(1), nivelesBase: nivelesDeDivision(mundo));
    final creados = <String, int>{};
    for (final f in mundo.where((f) => f.creado)) {
      final k = '${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}';
      creados[k] = (creados[k] ?? 0) + 1;
    }
    for (final e in creados.entries) {
      expect(_grande(e.key.split('|').first), isFalse, reason: '${e.value} creados en ${e.key}');
    }
    // Las divisiones grandes pequeñas (la M-2) llegan a 18 con gente real de abajo.
    final ahora = <String, int>{};
    for (final f in mundo) {
      final k = '${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}';
      ahora[k] = (ahora[k] ?? 0) + 1;
    }
    for (final k in antes.keys.where((k) => _grande(k.split('|').first) && !k.startsWith('UFA|') && !k.startsWith('DWC|'))) {
      expect(ahora[k], greaterThanOrEqualTo(min(kPlantillaMinimaUfa, objetivos[k]!)), reason: k);
    }
  });

  test('las grandes se llenan fichando de otras ligas y la UFA mantiene su plantilla', () {
    final mundo = generateDatabase();
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(3);
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    final int ufaObjetivo =
        objetivos.entries.where((e) => e.key.startsWith('UFA|')).fold(0, (s, e) => s + e.value);
    int inventadosArriba = 0, fichadosArriba = 0;
    for (int a = 0; a < 4; a++) {
      final b = simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base, ano: 2027 + a);
      inventadosArriba += b.debutantes.where((f) => _grande(ligaDeEtiqueta(f.leagueTag))).length;
      fichadosArriba += b.destinos.values.where((l) => _grande(l.acronym)).length;
      for (final e in b.destinos.entries.where((e) => e.value.acronym == 'UFA')) {
        expect(e.key.losses, lessThanOrEqualTo(e.key.wins), reason: '${e.key.name}: récord negativo a la UFA');
      }
    }
    expect(inventadosArriba, 0, reason: 'nadie se crea en una liga grande');
    expect(fichadosArriba, greaterThan(800), reason: 'las grandes fichan de otras ligas');
    final int ufa = mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'UFA').length;
    expect(ufa, greaterThan(ufaObjetivo * 0.85), reason: 'la UFA con $ufa de $ufaObjetivo');
  });

  test('las promesas que debutan las crea el juego, con 0-0', () {
    final liga = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    final f = nuevaPromesa(liga, 'Lightweight (155 lbs)', 60, Random(1), <String>{});
    expect(f.creado, isTrue);
    expect(f.wins + f.losses, 0);
  });

  test('de las ligas menores salen grandes prospectos invictos que escalan', () {
    final mundo = generateDatabase();
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(4);
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    final Set<String> debutantes = {};
    for (int a = 0; a < 8; a++) {
      final b = simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base, ano: 2027 + a);
      debutantes.addAll(b.debutantes.map((f) => f.name));
    }
    final nacidos = mundo.where((f) => debutantes.contains(f.name)).toList();
    final invictos = nacidos.where((f) => f.losses == 0 && f.wins >= 5).toList();
    final arriba = nacidos.where((f) => _grande(ligaDeEtiqueta(f.leagueTag))).toList();
    expect(invictos.length, greaterThan(20), reason: 'invictos con 5 o más victorias: ${invictos.length}');
    expect(arriba.length, greaterThan(50), reason: 'debutaron abajo y ya están en una grande: ${arriba.length}');
    expect(nacidos.where((f) => ligaDeEtiqueta(f.leagueTag) == 'UFA'), isNotEmpty,
        reason: 'alguno ha llegado a la UFA');
    // Y la élite no se apaga: el mejor de cada peso de la UFA sigue siendo de
    // campeón. El jugador: "no quiero un campeón de la UFC con 77".
    for (final w in weightClasses) {
      final l = mundo.where((f) => f.leagueTag == 'UFA' && f.weightClass == w).map(nivelDe).toList();
      if (l.length < 5) continue;
      expect(l.reduce(max), greaterThanOrEqualTo(88), reason: 'el mejor de $w en la UFA');
    }
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('una joya nace con techo de campeón aunque sea en la AFL', () {
    final liga = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    int joyas = 0;
    for (int i = 0; i < 3000; i++) {
      final f = nuevaPromesa(liga, 'Lightweight (155 lbs)', 55, Random(i), <String>{});
      if (f.talent >= 85) {
        joyas++;
        expect(f.potentialCap, greaterThanOrEqualTo(87), reason: 'joya con techo ${f.potentialCap}');
      }
    }
    expect(joyas, inInclusiveRange(60, 150), reason: 'una de cada treinta');
  });

  test('el perfil cuenta para el techo: el invicto que ya destaca promete más', () {
    double media(Fighter Function(int) hacer) {
      double s = 0;
      for (int i = 0; i < 400; i++) {
        final f = hacer(i);
        asignarProyeccion(f, Random(i));
        s += f.potentialCap;
      }
      return s / 400;
    }

    final invicto = media((i) => _f('A$i', nivel: 70, edad: 22, w: 8, l: 0));
    final perdedor = media((i) => _f('B$i', nivel: 70, edad: 22, w: 4, l: 6));
    expect(invicto, greaterThan(perdedor + 1.5), reason: 'invicto $invicto, perdedor $perdedor');
  });

  test('saber quién es creado sobrevive a guardar y cargar', () async {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))..initGlobalFighters(generateDatabase());
    final marcados = m.mundo.take(5).map((f) => f.name).toSet();
    for (final f in m.mundo.take(5)) {
      f.creado = true;
    }
    await SaveGame.save(m);
    final c = await SaveGame.load();
    expect(c, isNotNull);
    expect({for (final f in c!.mundo) if (f.creado) f.name}, containsAll(marcados));
    expect(c.mundo.where((f) => f.creado && !marcados.contains(f.name)).length,
        lessThan(c.mundo.length ~/ 2));
  });
}
