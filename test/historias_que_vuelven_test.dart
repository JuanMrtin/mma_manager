// Lo que hiciste hace años y vuelve (lib/historias_que_vuelven.dart), y las
// peleas que la promotora te promete: que lleguen siempre.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';

import 'apoyo/decisiones.dart';

final List<TipoDeHistoria> _vuelven = [for (final t in TipoDeHistoria.values) if (t.vuelve) t];

bool _sale(Manager m, TipoDeHistoria t) {
  for (int i = 0; i < 12; i++) {
    if (m.empezarHistoria(t)) return true;
  }
  return false;
}

/// Empieza [t] en su situación.
Historia _empieza(Manager m, TipoDeHistoria t) {
  for (int n = 1; n < 12; n += 2) {
    situar(m, t, n);
    if (_sale(m, t)) return m.historias.abiertas.single;
  }
  fail('${t.name} no sale');
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('solo sale si hiciste aquello, y años después', () async {
    sembrarAzar(5);
    final m = await abrir();
    expect(_vuelven, hasLength(10));
    for (final t in _vuelven) {
      situar(m, t, 1);
      final Map<String, (int, int)> hiciste = {...m.consecuencias.huellas};
      expect(hiciste, hasLength(1), reason: t.name);
      m.consecuencias.huellas.clear();
      expect(_sale(m, t), isFalse, reason: '${t.name} sale sin haberlo hecho');
      // Recién hecho, tampoco.
      m.consecuencias.huellas.addAll({for (final e in hiciste.entries) e.key: (m.mesDeHoy - 6, e.value.$2)});
      expect(_sale(m, t), isFalse, reason: '${t.name} sale a los seis meses');
      m.consecuencias.huellas.addAll(hiciste);
      expect(_sale(m, t), isTrue, reason: '${t.name} no sale');
    }
  });

  test('cada decisión abre la suya, y no la de quien decidió lo contrario', () async {
    sembrarAzar(5);
    final m = await abrir();
    Set<String> tras(TipoDeHistoria t, List<int> elige) {
      final Historia h = _empieza(m, t);
      for (final op in elige) {
        if (!m.historias.abiertas.contains(h)) break;
        if (m.pendingEvent == null) {
          h.toca = 0;
          m.contarHistoria(h);
        }
        if (m.pendingEvent != null) m.decidir(op);
      }
      return {...m.consecuencias.huellas.keys};
    }

    expect(tras(TipoDeHistoria.noGanes, [2]), {'denuncia'});
    expect(tras(TipoDeHistoria.noGanes, [1]), isEmpty);
    expect(tras(TipoDeHistoria.teSupera, [2]), {'echado'});
    expect(tras(TipoDeHistoria.teSupera, [0]), isEmpty);
    expect(tras(TipoDeHistoria.luchaFloja, [0, 0]), {'lucha'});
    expect(tras(TipoDeHistoria.luchaFloja, [1, 1]), {'soloManos'});
    expect(tras(TipoDeHistoria.luchaFloja, [1, 0]), isEmpty);
    expect(tras(TipoDeHistoria.unAnoFuera, [0]), {'fuera'});
    expect(tras(TipoDeHistoria.unAnoFuera, [1]), isEmpty);
    expect(tras(TipoDeHistoria.otraBandera, [0, 1]), {'bandera'});
    expect(tras(TipoDeHistoria.otraBandera, [0, 0]), isEmpty);
    expect(tras(TipoDeHistoria.otraBandera, [1]), isEmpty);
    expect(tras(TipoDeHistoria.demasiadosGolpes, [1, 1]), {'golpes'});
    expect(tras(TipoDeHistoria.demasiadosGolpes, [0, 0]), isEmpty);
  });

  test('el primer botón no es siempre el mismo tipo de respuesta', () async {
    sembrarAzar(5);
    final m = await abrir();
    final Map<int, int> primero = {};
    for (final t in TipoDeHistoria.values.where((t) => t.deLaCarrera)) {
      _empieza(m, t);
      final ev = m.pendingEvent!;
      expect({...ev.orden}, hasLength(ev.opciones.length), reason: ev.title);
      expect(ev.orden, ev.orden);
      primero[ev.orden.first] = (primero[ev.orden.first] ?? 0) + 1;
    }
    expect(primero[0]!, lessThan(33), reason: '$primero');
    expect(primero[1]!, greaterThan(8), reason: '$primero');
  });

  test('las huellas y la palabra dada se guardan', () async {
    sembrarAzar(5);
    final m = await abrir();
    situar(m, TipoDeHistoria.elQueEchaste, 1);
    m.prometerPelea(rivalDe(m, 3).name);
    await SaveGame.save(m);
    final Manager o = (await SaveGame.load())!;
    expect(o.consecuencias.huellas, m.consecuencias.huellas);
    expect(o.consecuencias.prometida, m.consecuencias.prometida);
    expect(o.peleaHablada(rivalDe(m, 3).name), isTrue);
  });

  test('si la promotora te promete la pelea, la próxima oferta es esa', () async {
    sembrarAzar(5);
    final m = await abrir();
    for (int i = 0; i < 25; i++) {
      situar(m, TipoDeHistoria.elInvicto, 1);
      final Fighter el = rivalDe(m, 3 + i % 4)..rank = 5;
      // También una revancha: contra quien acaba de ganarte.
      if (i.isOdd) m.currentFighter.history.insert(0, FightRecord(opponentName: el.name, leagueName: m.currentLeague!.name, result: 'L', method: 'KO', round: 2, ano: m.year, mes: m.month));
      m.prometerPelea(el.name);
      m
        ..vaPorElDobleCinturon = false
        ..revanchaPorElTitulo = null;
      expect(m.ofrecerPelea(), isTrue, reason: 'vez $i');
      expect(m.currentOffer!.opponent.name, el.name, reason: 'vez $i');
      expect(m.consecuencias.prometida, isNull);
      m.currentOffer = null;
    }
  });

  test('si esperas a la revancha, él te adelanta', () async {
    sembrarAzar(5);
    final m = await abrir();
    situar(m, TipoDeHistoria.elInvicto, 1);
    final Fighter yo = m.currentFighter, el = rivalDe(m, 9);
    expect(el.rank, greaterThan(yo.rank));
    final int antes = yo.rank;
    expect(m.teAdelanta(el), isTrue);
    expect(el.rank, antes);
    expect(yo.rank, antes + 1);
    // Dos no comparten puesto.
    final puestos = [
      for (final x in m.mundo)
        if (x.weightClass == yo.weightClass && x.leagueTag == el.leagueTag && x.rank >= antes && x.rank <= 15 && x.name != yo.name) x.rank,
      yo.rank,
    ];
    expect(puestos.toSet().length, puestos.length, reason: '$puestos');
  });
}
