// El ranking libra por libra: los diez mejores del mundo, pese lo que pese
// cada uno. Lo que cuenta es el nivel, el cinturón (más en una grande), el
// puesto, la racha y el récord. Entrar es parte del legado; ser el número uno,
// lo más alto que se puede ser.
//
// Sin interfaz (test/libra_por_libra_test.dart).
import 'fighter.dart';
import 'world_sim.dart' show nivelDe;

/// Prestigio mínimo de la liga para entrar en la conversación.
const int kPrestigioParaP4P = 48;

/// Lo que vale [f], que tiene el puesto [rank] en una liga de [prestigio].
double notaLibraPorLibra(Fighter f, {required int prestigio}) {
  double n = nivelDe(f);
  if (f.rank == 0) n += prestigio >= 80 ? 6 : 3;
  if (f.rank >= 1 && f.rank <= 5) n += prestigio >= 80 ? 2 : 1;
  n += (f.winStreak.clamp(0, 8)) * 0.5;
  n += ((f.wins - f.losses).clamp(-5, 20)) * 0.1;
  n += (prestigio - 80) * 0.05;
  return n;
}

/// Los diez primeros de [candidatos] (peleador y prestigio de su liga), de
/// mejor a peor.
List<(Fighter, double)> top10LibraPorLibra(List<(Fighter, int)> candidatos) {
  final lista = [for (final (f, p) in candidatos) (f, notaLibraPorLibra(f, prestigio: p))]
    ..sort((a, b) => b.$2.compareTo(a.$2));
  return lista.take(10).toList();
}
