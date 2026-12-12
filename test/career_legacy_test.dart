// Regresión del salón de la fama.
//
// Retirarse no dejaba poso: colgabas los guantes, veías tu legado y al empezar
// de cero se perdía todo, así que no había ninguna razón para retirarse en vez
// de simplemente dejar de jugar. Ahora cada carrera terminada se guarda en su
// PROPIA clave, separada de la partida: `SaveGame.delete()` borra el guardado
// en curso y el salón de la fama sobrevive.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/career_legacy.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/save_game.dart';

Manager _mgr(String nombre) => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: nombre, nickname: 'El Test', age: 34,
        weightClass: 'Lightweight (155 lbs)',
        striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
        power: 80, cardio: 80, chin: 80, discipline: 70,
        injuryProneness: 70, fightIq: 80, charisma: 70,
      ),
    )
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('una carrera terminada se guarda con lo que importa', () async {
    final m = _mgr('Marcos Delgado');
    m.currentFighter
      ..wins = 24
      ..losses = 5
      ..kos = 14
      ..titleWins = 2
      ..titleDefenses = 4;
    m.retire('Fin', voluntaria: true);

    await CareerLegacy.registrar(m.buildCareerSummary());
    final guardadas = await CareerLegacy.cargar();

    expect(guardadas, hasLength(1));
    expect(guardadas.first.nombre, 'Marcos Delgado');
    expect(guardadas.first.record, '24-5');
    expect(guardadas.first.titulos, 2);
    expect(guardadas.first.defensas, 4);
    expect(guardadas.first.edadRetiro, 34);
    expect(guardadas.first.legacyRank, isNotEmpty);
  });

  test('la más reciente queda primera', () async {
    for (final n in ['Primero', 'Segundo', 'Tercero']) {
      final m = _mgr(n)..currentFighter.wins = 10;
      m.retire('Fin');
      await CareerLegacy.registrar(m.buildCareerSummary());
    }
    final c = await CareerLegacy.cargar();
    expect(c.map((x) => x.nombre).toList(), ['Tercero', 'Segundo', 'Primero']);
  });

  test('borrar la partida NO borra el salón de la fama', () async {
    final m = _mgr('Superviviente')..currentFighter.wins = 12;
    m.retire('Fin');
    await CareerLegacy.registrar(m.buildCareerSummary());
    await SaveGame.save(m);

    await SaveGame.delete();

    expect(await SaveGame.exists(), isFalse,
        reason: 'la partida sí se borra');
    final c = await CareerLegacy.cargar();
    expect(c, hasLength(1),
        reason: 'pero la carrera terminada tiene que sobrevivir: es justo lo '
            'que le da sentido a retirarse');
    expect(c.first.nombre, 'Superviviente');
  });

  test('los totales suman todas las carreras', () async {
    for (int i = 0; i < 3; i++) {
      final m = _mgr('Peleador $i');
      m.currentFighter
        ..wins = 10
        ..titleWins = 1
        ..titleDefenses = 2;
      m.retire('Fin');
      await CareerLegacy.registrar(m.buildCareerSummary());
    }
    final t = await CareerLegacy.totales();
    expect(t['carreras'], 3);
    expect(t['titulos'], 3);
    expect(t['defensas'], 6);
    expect(t['mejorLegado'], greaterThan(0));
  });

  test('no crece sin límite', () async {
    for (int i = 0; i < 25; i++) {
      final m = _mgr('P$i')..currentFighter.wins = 5;
      m.retire('Fin');
      await CareerLegacy.registrar(m.buildCareerSummary());
    }
    final c = await CareerLegacy.cargar();
    expect(c.length, lessThanOrEqualTo(20),
        reason: 'guardar carreras sin tope acabaría inflando el almacenamiento');
    expect(c.first.nombre, 'P24', reason: 'y se conservan las más recientes');
  });

  test('un guardado corrupto no deja al jugador sin juego', () async {
    SharedPreferences.setMockInitialValues(
        {'mma_manager_legacy_v1': 'esto no es json'});
    expect(await CareerLegacy.cargar(), isEmpty);
    // Y se puede seguir escribiendo encima.
    final m = _mgr('Nuevo')..currentFighter.wins = 3;
    m.retire('Fin');
    await CareerLegacy.registrar(m.buildCareerSummary());
    expect(await CareerLegacy.cargar(), hasLength(1));
  });
}
