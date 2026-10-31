// Regresión de la integridad de los rankings por liga.
//
// Antes no existía ninguna normalización: cada liga arrastraba los rangos que
// vinieran de la base de datos y de las peleas simuladas de fondo. Medido en
// una partida recién creada, la AFL tenía el #11 CINCO veces, el #12 y el #13
// cuatro veces cada uno, ningún campeón y ningún #1; RISING tenía el #1
// duplicado. Además, el "arreglo" de campeones duplicados les asignaba #1 y #2
// encima de quienes ya ocupaban esos puestos, y cualquier peleador con rango
// 16-98 desaparecía de la lista.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Manager _mgr() {
  final f = Fighter(
    name: 'Probe', nickname: '', age: 24, weightClass: 'Lightweight (155 lbs)',
    striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
    power: 70, cardio: 70, chin: 70, discipline: 60,
    injuryProneness: 65, fightIq: 70, charisma: 60,
  );
  return Manager(name: 'P', currentFighter: f)
    ..initGlobalFighters(generateDatabase());
}

/// Comprueba las tres reglas en todas las ligas con ranking.
void _verificarTodasLasLigas(Manager m, String cuando) {
  for (final liga in availableLeagues) {
    final r = m.getLeagueRanking(liga);
    if (r.isEmpty) continue;

    final campeones = r.where((f) => f.rank == 0).length;
    expect(campeones, lessThanOrEqualTo(1),
        reason: '$cuando: ${liga.acronym} tiene $campeones campeones');

    final posiciones = r
        .where((f) => f.rank >= 1 && f.rank <= 15)
        .map((f) => f.rank)
        .toList()
      ..sort();

    // Sin repetidos
    expect(posiciones.toSet().length, posiciones.length,
        reason: '$cuando: ${liga.acronym} tiene puestos repetidos '
            '-> $posiciones');

    // Sin huecos: 1,2,3...N seguidos
    for (int i = 0; i < posiciones.length; i++) {
      expect(posiciones[i], i + 1,
          reason: '$cuando: ${liga.acronym} salta del ${i == 0 ? 0 : posiciones[i - 1]} '
              'al ${posiciones[i]} -> $posiciones');
    }
  }
}

void main() {
  test('en partida nueva no hay duplicados ni huecos', () {
    _verificarTodasLasLigas(_mgr(), 'partida nueva');
  });

  test('sigue limpio tras años de peleas simuladas de fondo', () {
    final m = _mgr();
    for (int i = 0; i < 540; i++) {
      m.pendingEvent = null;
      m.advanceWeek(); // ~3 años
    }
    _verificarTodasLasLigas(m, 'tras 3 años');
  });

  test('nadie desaparece del ranking', () {
    // El filtro viejo solo dejaba pasar rangos 0, 1-15 y 99: cualquiera con
    // 16-98 se esfumaba de la lista sin más.
    final m = _mgr();
    final liga = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final antes = m.getLeagueRanking(liga).length;
    // Ensuciamos a mano con rangos imposibles
    for (final f in m.getLeagueRanking(liga).take(5)) {
      f.rank = 40;
    }
    final despues = m.getLeagueRanking(liga).length;
    expect(despues, antes,
        reason: 'un rango corrupto no puede hacer desaparecer peleadores');
  });

  test('normalizar dos veces no reordena la liga', () {
    // Se llama en cada rebuild de la pantalla: tiene que ser estable o el
    // ranking bailaría solo delante del jugador.
    final m = _mgr();
    final liga = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final primera = m.getLeagueRanking(liga).map((f) => f.name).toList();
    final segunda = m.getLeagueRanking(liga).map((f) => f.name).toList();
    expect(segunda, primera);
  });

  test('el campeón de la tarjeta es el mismo que el #0 de la lista', () {
    final m = _mgr();
    for (final liga in availableLeagues) {
      final r = m.getLeagueRanking(liga);
      if (r.isEmpty || r.first.rank != 0) continue;
      final champ = m.getChampion(liga.acronym, m.currentFighter.weightClass);
      if (champ == null) continue;
      expect(champ.fighterName, r.first.name,
          reason: '${liga.acronym}: la tarjeta de campeón y el ranking no '
              'pueden decir cosas distintas');
    }
  });
}
