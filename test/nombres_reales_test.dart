// El jugador: "pon todos los nombres reales de los peleadores y ya los
// cambiaremos más adelante". La base vuelve a los reales (tool/nombres) y las
// partidas empezadas con los cambiados se renombran al cargar.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/nombres_reales.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la base lleva los nombres reales, sin repetir ninguno', () {
    final nombres = generateDatabase().map((f) => f.name).toList();
    for (final n in ['Ilia Topuria', 'Justin Gaethje', 'Tom Aspinall', 'Conor McGregor',
        'Islam Makhachev', 'Alexander Volkanovski', 'Leon Edwards']) {
      expect(nombres, contains(n));
    }
    expect(nombres, isNot(contains('Ilia Topurava')));
    expect(nombres.toSet().length, nombres.length, reason: 'el juego distingue por nombre');
    final Set<String> enBase = nombres.toSet();
    for (final e in kNombresReales.entries) {
      expect(enBase, contains(e.value), reason: e.key);
      expect(enBase, isNot(contains(e.key)), reason: 'queda el nombre de antes: ${e.key}');
    }
  });

  test('una partida con los nombres de antes pasa a los reales, con su historia', () {
    final antes = {for (final e in kNombresReales.entries) e.value: e.key};
    final mundo = generateDatabase();
    for (final f in mundo) {
      f.name = antes[f.name] ?? f.name;
    }
    final yo = Fighter(
      name: 'Yo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 80,
      injuryProneness: 85, fightIq: 80, charisma: 70,
    );
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(mundo)
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    yo.history.add(FightRecord(
        opponentName: 'Ilia Topurava', result: 'W', method: 'KO', round: 1, leagueName: 'UFA'));
    final topurava = m.mundo.firstWhere((f) => f.name == 'Ilia Topurava');
    topurava.history.add(FightRecord(
        opponentName: 'Justin Gaetzen', result: 'L', method: 'DEC', round: 5, leagueName: 'UFA'));

    m.ponerNombresReales();

    expect(m.delMundo('Ilia Topuria'), same(topurava));
    expect(m.delMundo('Ilia Topurava'), isNull);
    expect(yo.history.single.opponentName, 'Ilia Topuria');
    expect(topurava.history.single.opponentName, 'Justin Gaethje');
    final campeones = [
      for (final l in availableLeagues) m.getChampion(l.acronym, 'Lightweight (155 lbs)')?.fighterName,
    ].whereType<String>();
    expect(campeones.where(kNombresReales.containsKey), isEmpty,
        reason: 'el registro de campeones también se renombra');
  });

  test('los renombrados del editor hechos sobre los nombres de antes se conservan', () async {
    SharedPreferences.setMockInitialValues({
      'mma_manager_name_overrides_v1': jsonEncode({'Ilia Topurava': 'El Toro de Halkidiki'}),
    });
    await NameOverrides.cargar();
    expect(NameOverrides.de('Ilia Topuria'), 'El Toro de Halkidiki');
    final base = generateDatabase();
    NameOverrides.aplicarAPeleadores(base);
    expect(base.any((f) => f.name == 'El Toro de Halkidiki' && f.nombreOriginal == 'Ilia Topuria'), isTrue);
  });
}
