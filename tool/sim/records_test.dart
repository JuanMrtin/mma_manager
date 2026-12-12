// Medida, no test (no está en test/): cómo son los récords de cada liga al
// empezar y tras años de mundo. Aviso del jugador (8-12-2026): "la mayoría
// tienen récord regular incluso en la UFC; que haya invictos, prospectos y de
// todo, no solo 15-11". Uso: flutter test tool/sim/records_test.dart.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/world_sim.dart';

String _pct(int n, int de) => de == 0 ? '-' : '${(100 * n / de).round()}%'.padLeft(4);

void _informe(List<Fighter> mundo, String titulo) {
  // ignore: avoid_print
  print('\n== $titulo ==');
  // ignore: avoid_print
  print('liga   n    invict  <=1der  >=80%   65-80%  50-65%  <50%   medianaV-D  peleas');
  final ligas = ['UFA', 'PFC', 'ONI', 'RIZ', 'ACL', 'KSV', 'CWL', 'OKT', 'LGA', 'CFF', 'SHO', 'WOW', 'AFL'];
  for (final acr in ligas) {
    final g = mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == acr).toList();
    if (g.isEmpty) continue;
    int inv = 0, una = 0, a80 = 0, a65 = 0, a50 = 0, bajo = 0;
    final ws = <int>[], ls = <int>[], tot = <int>[];
    for (final f in g) {
      final t = f.wins + f.losses;
      final p = t == 0 ? 1.0 : f.wins / t;
      if (f.losses == 0 && f.wins > 0) inv++;
      if (f.losses <= 1) una++;
      if (p >= .8) {
        a80++;
      } else if (p >= .65) {
        a65++;
      } else if (p >= .5) {
        a50++;
      } else {
        bajo++;
      }
      ws.add(f.wins);
      ls.add(f.losses);
      tot.add(t);
    }
    ws.sort();
    ls.sort();
    tot.sort();
    final n = g.length;
    // ignore: avoid_print
    print('${acr.padRight(5)} ${n.toString().padLeft(4)}  ${_pct(inv, n)}    ${_pct(una, n)}    ${_pct(a80, n)}    '
        '${_pct(a65, n)}    ${_pct(a50, n)}    ${_pct(bajo, n)}   ${ws[n ~/ 2]}-${ls[n ~/ 2]}'.padRight(10) +
        '      ${tot[n ~/ 2]}');
  }
  final ufa = mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == 'UFA' && f.weightClass.startsWith('Light')).toList()
    ..sort((a, b) => a.rank.compareTo(b.rank));
  // ignore: avoid_print
  print('UFA ligero, top 15 y algunos más: ${ufa.take(20).map((f) => '${f.rank}:${f.wins}-${f.losses}').join(' ')}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('récords por liga', () {
    final mundo = generateDatabase();
    final objetivos = objetivosDeDivision(mundo);
    final base = nivelesDeDivision(mundo);
    final rng = Random(7);
    rellenarPlantillasDelMundo(mundo, objetivos, rng, nivelesBase: base);
    _informe(mundo, 'al empezar');
    for (int a = 1; a <= 20; a++) {
      simularAno(mundo: mundo, objetivos: objetivos, intocables: {}, yaRegistradosFuera: {},
          rng: rng, nivelesBase: base, ano: 2026 + a);
      if (a == 5 || a == 10 || a == 20) _informe(mundo, 'tras $a años');
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
