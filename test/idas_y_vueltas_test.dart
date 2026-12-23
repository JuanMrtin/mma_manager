// La gente del mundo que cambia de peso o vuelve de la retirada
// (lib/idas_y_vueltas.dart): por qué, qué deja y qué queda escrito.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/idas_y_vueltas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';

import 'apoyo/decisiones.dart';

List<Fighter> _de(Manager m, String org, String peso) =>
    [for (final f in m.mundo) if (f.weightClass == peso && ligaDeEtiqueta(f.leagueTag) == org) f];

/// Los puestos del 0 al 15, sin nadie repetido.
void _puestosBien(Manager m, String org, String peso) {
  final l = [for (final f in _de(m, org, peso)) if (f.rank <= 15) f.rank];
  expect(l.toSet().length, l.length, reason: '$org $peso ${l..sort()}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('El campeón que se va a otro peso deja el cinturón y llega con puesto', () async {
    final m = await abrir();
    const String de = 'Lightweight (155 lbs)';
    final String a = categoriaVecina(de, 1)!;
    final League ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    for (final p in [de, a]) {
      m.getLeagueRanking(ufa);
      expect(_de(m, 'UFA', p), isNotEmpty);
    }
    final c = m.leagueChampions['UFA_$de']!;
    final Fighter f = m.delMundo(c.fighterName)!;
    c.defenses = 4;
    f
      ..rank = 0
      ..age = 29;
    m.cambiaDePesoSolo(f, ufa, PorQueCambia.otroCinturon, a);
    expect(f.weightClass, a);
    expect(f.rank, 3);
    expect(m.leagueChampions['UFA_$de']?.fighterName, isNot(f.name));
    _puestosBien(m, 'UFA', de);
    _puestosBien(m, 'UFA', a);
    final h = m.archivo.de(f.id).last;
    expect((h.tipo, h.datos['que'], h.datos['de'], h.peso), (TipoDeHecho.cambio, 'peso', de, a));
  });

  test('El que está bien no se mueve, y quien tiene algo contigo tampoco', () async {
    final m = await abrir();
    final l = m.currentLeague!;
    final Fighter f = [for (int i = 0; i < 14; i++) rivalDe(m, i)].firstWhere(m.vaPorSuCuenta);
    f
      ..rank = 4
      ..age = 33
      ..history.clear();
    expect(m.motivoParaMoverse(f, l), isNull);
    for (int i = 0; i < 9; i++) {
      f.history.add(FightRecord(opponentName: 'Uno $i', result: i < 2 ? 'L' : 'W', method: 'KO', round: 1, leagueName: l.name, ano: 2030, mes: 1));
    }
    expect(m.motivoParaMoverse(f, l)?.$1, PorQueCambia.elPesoCuesta);
    m.companeros.add(f.name);
    expect(m.vaPorSuCuenta(f), isFalse);
  });

  test('Quien vuelve es él: su número, su récord, sus años, y sale de donde estaba', () async {
    final m = await abrir();
    final Fighter f = rivalDe(m, 2);
    final int id = m.idDe(f), edad = f.age = 33;
    final String record = '${f.wins}-${f.losses}';
    f.wins = max(f.wins, 9);
    m.recordarRetirada(f);
    m.mundo.remove(f);
    m.leyendasRetiradas.insert(0, LeyendaRetirada(f.name, record, f.age, m.year, '', false));
    m.aLaReserva([f]);
    expect(m.reserva.map((e) => e.f.id), contains(id));
    expect(m.nombresOcupados, contains(f.name));

    // Se guarda y se carga con él esperando.
    m.pedirGuardadoDelMundo();
    await SaveGame.save(m);
    final n = (await SaveGame.load())!;
    final e = n.reserva.firstWhere((e) => e.f.id == id);
    expect((e.f.name, e.f.history.length, e.desde), (f.name, f.history.length, m.year * 12 + m.month - 1));

    n.year += 2;
    expect(n.vuelveALaJaula(e, PorQueVuelve.noSabeParar, Random(1)), isTrue);
    final Fighter g = n.persona(id)!;
    expect((g.age, g.wins, g.rank), (edad + 2, f.wins, 99));
    expect(n.reserva.any((e) => e.f.id == id), isFalse);
    expect(n.leyendasRetiradas.any((l) => l.nombre == g.name), isFalse);
    expect(n.archivo.fichas[id]?.fin ?? 0, 0);
    final h = n.archivo.de(id).last;
    expect((h.tipo, h.datos['que']), (TipoDeHecho.fichaje, 'vuelve'));
    expect(n.archivo.hecho(h.causa)?.tipo, TipoDeHecho.retirada);
    // Y no puede volver dos veces a la vez.
    expect(n.vuelveALaJaula(e, PorQueVuelve.noSabeParar, Random(1)), isFalse);
  });

  test('En diez años se mueven algunos, no todos, y nadie sale repetido', () async {
    final m = await abrir();
    int cambios = 0;
    for (int i = 0; i < 120; i++) {
      if (++m.month > 12) {
        m
          ..month = 1
          ..year += 1;
      }
      final int antes = m.archivo.siguiente;
      m.mesDeIdasYVueltas();
      cambios += m.archivo.hechos.where((h) => h.id >= antes && h.datos['que'] == 'peso').length;
    }
    expect(cambios, inInclusiveRange(15, 90));
    expect({for (final f in m.mundo) f.id}.length, m.mundo.length);
  });
}
