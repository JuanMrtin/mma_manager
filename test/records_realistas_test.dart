// Récords realistas con los años (lib/world_sim.dart). Aviso del jugador
// (diciembre de 2026): "la mayoría de peleadores tienen récord regular, incluso
// en la UFC; que echen y fichen según nivel y récord, que haya invictos,
// prospectos y de todo, no solo 15-11. Depende de la liga". Medido antes: en
// veinte años la mediana de la UFA era 11-7, el 58% estaba entre el 50 y el 65%
// de victorias y el 41% de la PFC tenía récord negativo.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/world_sim.dart';

Fighter _f({int w = 10, int l = 2, int rank = 99, List<String> ultimas = const []}) {
  final f = Fighter(
    name: 'X', nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
    striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
    power: 80, cardio: 80, chin: 80, discipline: 70,
    injuryProneness: 75, fightIq: 80, charisma: 60,
  )
    ..wins = w
    ..losses = l
    ..rank = rank;
  for (final r in ultimas) {
    f.history.add(FightRecord(opponentName: 'R', result: r, method: 'DEC', round: 3, leagueName: 'UFA'));
  }
  return f;
}

League _liga(String acr) => availableLeagues.firstWhere((l) => l.acronym == acr);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la UFA corta como la de verdad', () {
    expect(cortaLaUfa(_f(w: 12, l: 13)), isTrue, reason: 'más derrotas que victorias');
    expect(cortaLaUfa(_f(w: 14, l: 4, ultimas: ['L', 'L'])), isTrue, reason: 'dos seguidas sin clasificar');
    expect(cortaLaUfa(_f(w: 14, l: 4, rank: 9, ultimas: ['L', 'L'])), isFalse, reason: 'clasificado aguanta dos');
    expect(cortaLaUfa(_f(w: 14, l: 4, rank: 9, ultimas: ['L', 'L', 'L'])), isTrue, reason: 'tres seguidas fuera del top 5');
    expect(cortaLaUfa(_f(w: 14, l: 10, ultimas: ['L', 'W'])), isTrue, reason: 'récord flojo y viene de perder');
    expect(cortaLaUfa(_f(w: 14, l: 10, rank: 0, ultimas: ['L', 'L', 'L'])), isFalse, reason: 'el campeón no');
    expect(cortaLaUfa(_f(w: 18, l: 3, ultimas: ['L', 'W'])), isFalse);
  });

  test('se ficha mirando el récord', () {
    expect(recordParaFichar(_f(w: 10, l: 5), _liga('UFA')), isTrue, reason: 'el doble de victorias');
    expect(recordParaFichar(_f(w: 15, l: 11), _liga('UFA')), isFalse);
    expect(recordParaFichar(_f(w: 12, l: 8), _liga('PFC')), isTrue);
    expect(recordParaFichar(_f(w: 9, l: 8), _liga('PFC')), isFalse);
    expect(recordParaFichar(_f(w: 5, l: 5), _liga('WOW')), isTrue);
  });

  test('en ocho años la UFA sigue con récords de élite y abajo hay invictos', () {
    final mundo = generateDatabase();
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(11);
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    final int ufaAntes = mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'UFA').length;
    for (int a = 1; a <= 8; a++) {
      simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base, ano: 2026 + a);
    }
    List<Fighter> de(String acr) => mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == acr).toList();
    double parte(List<Fighter> g, bool Function(Fighter) p) => g.where(p).length / g.length;

    final ufa = de('UFA');
    expect(ufa.length, greaterThan(ufaAntes * 0.8), reason: 'la UFA no se vacía');
    expect(parte(ufa, (f) => f.losses > f.wins), 0, reason: 'nadie con récord negativo en la UFA');
    expect(parte(ufa, (f) => porcentajeDeVictorias(f) >= 0.65), greaterThan(0.85),
        reason: 'en la UFA casi todos ganan dos de cada tres o más');
    expect(parte(ufa, (f) => porcentajeDeVictorias(f) >= 0.8), greaterThan(0.2), reason: 'y muchos, cuatro de cada cinco');
    expect(ufa.where((f) => f.losses == 0 && f.wins >= 5), isNotEmpty, reason: 'hay invictos en la UFA');

    for (final acr in ['PFC', 'ONI', 'ACL', 'KSV']) {
      // Por debajo de la UFA se corta con dos derrotas más que victorias y nunca
      // por debajo de la plantilla: algún 5-6 se queda, como en la PFL o la ONE.
      expect(parte(de(acr), (f) => f.losses > f.wins), lessThan(0.12), reason: '$acr: pocos récords negativos');
    }
    // Abajo hay de todo: prospectos invictos y gente que se busca la vida.
    final abajo = [...de('SHO'), ...de('CFF'), ...de('AFL')];
    expect(parte(abajo, (f) => f.losses == 0 && f.wins >= 3), greaterThan(0.015),
        reason: 'prospectos invictos (medido: unos cincuenta entre las tres ligas)');
    expect(parte(abajo, (f) => f.losses > f.wins), greaterThan(0.05), reason: 'y récords negativos, que abajo los hay');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
