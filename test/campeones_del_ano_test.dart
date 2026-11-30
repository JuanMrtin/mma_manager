// Los campeones al cerrar el año. Aviso del jugador: "al final de todos los
// años los campeones de las promotoras se van muchas veces y queda vacante el
// título; no tiene por qué ser así: algunos se irán, o a lo mejor un #5 que es
// promesa y joven; realista, depende del peleador y su potencial".
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _yo() => Fighter(
      name: 'Jugador Prueba', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

/// Campeón de cada división con cinturón: "liga|peso" → peleador.
Map<String, Fighter> _campeones(Manager m) => {
      for (final f in m.mundo)
        if (f.rank == 0 && ligaDeEtiqueta(f.leagueTag) != null && f.name != m.currentFighter.name)
          '${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}': f,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('al cerrar el año, la mayoría de campeones sigue en su liga', () {
    final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
    final m = Manager(name: 'P', currentFighter: _yo())
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = l
      ..fightsLeftOnContract = 500
      ..contractSize = 500
      ..currentContractPurse = l.basePurse
      ..mercadoVivo = false;
    m.currentLeagueOffer = null;
    int total = 0, siguen = 0, fichados = 0, retirados = 0, pierden = 0;
    for (int ano = 0; ano < 4; ano++) {
      final antes = _campeones(m);
      for (int i = 0; i < 180; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.injuredWeeks = 0;
        m.currentFighter.age = 26;
        m.advanceWeek();
      }
      for (final e in antes.entries) {
        final f = e.value;
        total++;
        final String liga = e.key.split('|').first;
        if (!m.mundo.contains(f)) {
          retirados++;
        } else if (ligaDeEtiqueta(f.leagueTag) != liga) {
          fichados++;
        } else if (f.rank == 0) {
          siguen++;
        } else {
          pierden++;
        }
      }
    }
    // ignore: avoid_print
    print('campeones: $total; siguen $siguen, pierden el cinturón $pierden, fichados $fichados, retirados $retirados');
    expect(fichados / total, lessThan(0.25), reason: 'se iban casi todos al cerrar el año');
    expect(retirados / total, lessThan(0.12));
    expect(fichados, greaterThan(0), reason: 'alguno sí da el salto');
  });
}
