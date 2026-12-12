// Aviso del jugador: "que las ligas mantengan todos los años aún más plantilla,
// 40-70 es poco, y que se vayan retirando los más viejos con el paso de los
// años".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';

Map<String, int> _porDivision(List<Fighter> mundo) {
  final out = <String, int>{};
  for (final f in mundo) {
    final a = ligaDeEtiqueta(f.leagueTag);
    if (a == null) continue;
    out['$a|${f.weightClass}'] = (out['$a|${f.weightClass}'] ?? 0) + 1;
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('un mundo nuevo nace con plantillas de 50 por división, salvo la UFA y las ligas nuevas (30)', () {
    final mundo = generateDatabase();
    final ufa = mundo.where((f) => f.leagueTag == 'UFA').length;
    final objetivos = objetivosDeDivision(mundo);
    rellenarPlantillasDelMundo(mundo, objetivos, Random(1));
    final cuenta = _porDivision(mundo);
    for (final e in cuenta.entries) {
      if (e.key.startsWith('UFA|') || e.key.startsWith('DWC|')) continue;
      expect(e.value, greaterThanOrEqualTo(minimoDePlantilla(e.key)), reason: e.key);
    }
    expect(mundo.where((f) => f.leagueTag == 'UFA').length, ufa, reason: 'nadie inventado entra en la UFA');
    final nombres = mundo.map((f) => f.name).toList();
    expect(nombres.toSet().length, nombres.length);
    final nuevos = mundo.skip(2983).toList();
    expect(nuevos.where((f) => f.wins + f.losses > 0).length, greaterThan(nuevos.length ~/ 2),
        reason: 'con carrera hecha, no una hornada de debutantes');
  });

  test('las plantillas se mantienen cada año y los veteranos se van retirando', () {
    final mundo = generateDatabase();
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(7);
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    final veteranos = mundo.where((f) => f.age >= 38).map((f) => f.name).toSet();
    for (int a = 0; a < 10; a++) {
      simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base, ano: 2027 + a);
      final cuenta = _porDivision(mundo);
      for (final e in objetivos.entries) {
        if (e.key.startsWith('UFA|') || e.key.startsWith('DWC|')) continue;
        // Un 10% de margen, y nunca menos de tres. Con las plantillas del ligero
        // de la tercera pasada (la PFC, 89) tres eran el 3%. Medido con seis
        // semillas en diez años: lo peor es un 9% (la PFC en 81 de 89, el pluma
        // de M-2 en 46 de 50), y se reponen. Una plantilla que se hunde de verdad
        // sigue cayendo.
        //
        // Las grandes (diciembre de 2026) ya no se rellenan con inventados: su
        // plantilla es la de la base y se repone fichando. En los pesos con
        // poca gente real (el pesado de la ACL) baja algo más antes de
        // reponerse: un 15%.
        final bool grande = availableLeagues
            .any((l) => l.acronym == e.key.split('|').first && l.prestige >= kPrestigioLigaDeEntrada);
        final int margen = max(3, (e.value * (grande ? 0.15 : 0.10)).ceil());
        expect(cuenta[e.key] ?? 0, greaterThanOrEqualTo(e.value - margen), reason: '${e.key} en ${2027 + a}');
      }
    }
    final siguen = mundo.where((f) => veteranos.contains(f.name)).length;
    expect(siguen, lessThan(veteranos.length * 0.05), reason: '$siguen de ${veteranos.length} veteranos siguen diez años después');
    // Con el wélter entero (noviembre de 2026) la base empieza con un 5,4% de
    // 38 años o más, veteranos reales en activo (Keita Nakamura, Norman
    // Parke...): en diez años baja al 3,2%. Antes se partía de menos y el tope
    // era el 3%.
    expect(mundo.where((f) => f.age >= 38).length, lessThan(mundo.length * 0.035));
  });

  test('una partida de cuando el mínimo era 18 se amplía al cargar, y el guardado aguanta', () async {
    final yo = Fighter(
      name: 'Yo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 80, fightIq: 70, charisma: 60,
    );
    final m = Manager(name: 'P', currentFighter: yo)
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    m.currentLeagueOffer = null;
    // Como una partida de antes: objetivos con el mínimo viejo.
    final mundo = generateDatabase();
    m.objetivosMundo = objetivosDeDivision(mundo).map((k, v) => MapEntry(k, min(v, 30)));
    m.initGlobalFighters(mundo);
    m.rellenarPlantillas();
    expect(m.objetivosMundo['AFL|Lightweight (155 lbs)'], greaterThanOrEqualTo(kPlantillaMinima));
    expect(m.getLeagueRanking(m.currentLeague!).length, greaterThanOrEqualTo(kPlantillaMinima));
    expect(m.mundo.length, greaterThan(6000));

    m.pedirGuardadoDelMundo();
    await SaveGame.save(m);
    final p = await SharedPreferences.getInstance();
    final int mayor = p.getKeys().map((k) => p.get(k)).whereType<String>().map((s) => s.length).reduce(max);
    // ignore: avoid_print
    print('mundo guardado: ${(mayor / 1024).round()} KB con ${m.mundo.length} peleadores');
    expect(mayor, lessThan(2500 * 1024));
    final c = (await SaveGame.load())!;
    expect(c.mundo.length, m.mundo.length);
  });
}
