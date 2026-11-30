// El libro de récords de cada promotora: quién tiene más victorias, más
// finalizaciones, más KO y más sumisiones entre los que pelean en ella. Batir
// uno es noticia y da reputación; si entrenas, también al entrenador.
//
// Se mide sobre la carrera entera de cada uno (el récord que enseña su ficha),
// entre los que están en activo en la promotora: los retirados del mundo no
// guardan su desglose.
//
// Sin interfaz (test/tanda5_test.dart).
import 'fighter.dart';

enum TipoRecord { victorias, finalizaciones, kos, sumisiones }

String nombreDelRecord(TipoRecord t) => switch (t) {
      TipoRecord.victorias => 'Más victorias',
      TipoRecord.finalizaciones => 'Más finalizaciones',
      TipoRecord.kos => 'Más KO',
      TipoRecord.sumisiones => 'Más sumisiones',
    };

int valorDelRecord(Fighter f, TipoRecord t) => switch (t) {
      TipoRecord.victorias => f.wins,
      TipoRecord.finalizaciones => f.kos + f.subs,
      TipoRecord.kos => f.kos,
      TipoRecord.sumisiones => f.subs,
    };

/// Mínimo para que cuente como récord: con menos no es noticia.
const Map<TipoRecord, int> kMinimoDelRecord = {
  TipoRecord.victorias: 8,
  TipoRecord.finalizaciones: 5,
  TipoRecord.kos: 4,
  TipoRecord.sumisiones: 3,
};

class RecordDeLiga {
  final TipoRecord tipo;
  final Fighter? quien;
  final int valor;

  const RecordDeLiga(this.tipo, this.quien, this.valor);
}

/// Los récords de un plantel. A igualdad, el que lo tiene ya ([actual]) lo
/// conserva: un récord se bate, no se iguala.
List<RecordDeLiga> recordsDe(Iterable<Fighter> plantel, {Map<TipoRecord, String>? actual}) {
  final List<Fighter> todos = plantel.toList();
  return [
    for (final t in TipoRecord.values) _mejor(todos, t, actual?[t]),
  ];
}

RecordDeLiga _mejor(List<Fighter> todos, TipoRecord t, String? tenia) {
  Fighter? mejor;
  int valor = 0;
  for (final f in todos) {
    final int v = valorDelRecord(f, t);
    if (v > valor || (v == valor && v > 0 && f.name == tenia)) {
      mejor = f;
      valor = v;
    }
  }
  if (valor < (kMinimoDelRecord[t] ?? 1)) return RecordDeLiga(t, null, 0);
  return RecordDeLiga(t, mejor, valor);
}
