// El jugador (diciembre de 2026): "Manuel del Valle está a la espera de
// disputar el título vacante de Cage Warriors peso wélter; que cuando empiece
// el juego esté así, disputando el cinturón con otro". Ver
// `Manager.kTituloVacanteDeSalida` y lib/fighter_database.dart
// (`kProspectosFijos`).
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/prospectos.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

const String _peso = 'Welterweight (170 lbs)';

Manager _m() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
    striking: 80, grappling: 80, submissions: 78, takedownDefense: 80, power: 80, cardio: 80, chin: 80,
    discipline: 80, injuryProneness: 80, fightIq: 80, charisma: 70,
  );
  return Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
}

void _unMes(Manager m) {
  m
    ..week = 15
    ..pendingEvent = null
    ..advanceWeek();
}

List<Fighter> _welterDeCageWarlords(Manager m) =>
    m.mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'CWL' && f.weightClass == _peso).toList();

Fighter _delValle(Manager m) =>
    m.mundo.firstWhere((f) => (f.nombreOriginal ?? f.name) == 'Manuel del Vallejo');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('empieza vacante, con del Valle de #1', () {
    final m = _m();
    expect(m.month, 4);
    expect(m.year, Manager.kAnoBaseMundo);
    expect(_welterDeCageWarlords(m).where((f) => f.rank == 0), isEmpty);
    expect(_delValle(m).rank, 1);
    expect(m.tituloVacanteDeSalidaPendiente('CWL', _peso), isTrue);
    expect(m.tituloVacanteDeSalidaPendiente('CWL', 'Lightweight (155 lbs)'), isFalse);
  });

  test('se anuncia en mayo y se pelea en junio: el campeón sale de los dos primeros', () {
    final m = _m();
    final List<String> aspirantes = (_welterDeCageWarlords(m)
          ..retainWhere((f) => f.rank == 1 || f.rank == 2))
        .map((f) => f.name)
        .toList();
    expect(aspirantes, hasLength(2));
    while (m.month < 5) {
      _unMes(m);
    }
    expect(m.socialNewsFeed.any((n) => n.contains('cinturón vacante del peso wélter')), isTrue);
    expect(_welterDeCageWarlords(m).where((f) => f.rank == 0), isEmpty, reason: 'nadie lo hereda sin pelear');
    while (m.month < 6) {
      _unMes(m);
    }
    final campeones = _welterDeCageWarlords(m).where((f) => f.rank == 0).toList();
    expect(campeones, hasLength(1));
    expect(aspirantes, contains(campeones.first.name));
    expect(m.leagueChampions['CWL_$_peso']?.fighterName, campeones.first.name);
    expect(m.tituloVacanteDeSalidaPendiente('CWL', _peso), isFalse);
  });

  test('los prospectos señalados tienen techo de top 15 de la UFA', () {
    final base = generateDatabase(conNombresVisibles: false);
    for (final e in kProspectosFijos.entries) {
      final f = base.firstWhere((x) => x.name == e.key);
      final List<double> ufa = base
          .where((x) => ligaDeEtiqueta(x.leagueTag) == 'UFA' && x.weightClass == f.weightClass)
          .map(nivelDe)
          .toList()
        ..sort((a, b) => b.compareTo(a));
      final double liston = ufa[14];
      if (e.value == 2) {
        expect(f.potentialCap, greaterThanOrEqualTo(liston.round() + 2), reason: e.key);
      } else {
        expect(f.potentialCap, greaterThanOrEqualTo(liston.round() - 2), reason: e.key);
        expect(f.potentialCap, lessThanOrEqualTo(liston.round()), reason: e.key);
      }
    }
  });
}
