// Partidas de verdad guardadas con versiones anteriores del juego: tienen que
// abrirse sin perder nada, guardarse y seguir jugándose.
//
// `test/partidas/v8/` se generó el 22-12-2026, antes de la ampliación de
// realismo (PLAN_REALISMO.md, Fase 1). No se regeneran nunca: si cambia el
// formato, se añade una carpeta nueva y estas se quedan.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show ponerPaqueteDeNombresReales;

const _partidas = ['peleador', 'campeon', 'entrenador', 'promotor', 'agente', 'retirado'];

Map<String, Object> _crudo(String nombre) {
  final bytes = File('test/partidas/v8/$nombre.json.gz').readAsBytesSync();
  return (jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>();
}

Future<Manager> _abrir(String nombre) async {
  SharedPreferences.setMockInitialValues(_crudo(nombre));
  final m = await SaveGame.load();
  expect(m, isNotNull, reason: nombre);
  return m!;
}

/// Lo que no puede cambiar al abrir una partida, leído del archivo a pelo.
void _loSuyo(String nombre, Manager m) {
  final d = jsonDecode(_crudo(nombre)['mma_manager_save_v1']! as String) as Map<String, dynamic>;
  final f = d['fighter'] as Map<String, dynamic>;
  expect(d['v'], 8);
  expect(m.currentFighter.name, f['name'], reason: nombre);
  expect(m.currentFighter.wins, f['wins'], reason: nombre);
  expect(m.currentFighter.losses, f['losses'], reason: nombre);
  expect(m.money, d['money'], reason: nombre);
  expect((m.year, m.month, m.week), (d['year'], d['month'], d['week']), reason: nombre);
  expect(m.hitos, hasLength((d['hitos'] as List?)?.length ?? 0), reason: nombre);
  expect(m.leagueChampions, hasLength((d['champions'] as List).length), reason: nombre);
  final reinados = (d['reinados'] as Map?) ?? {};
  expect({for (final e in m.historiaTitulos.entries) e.key: e.value.length},
      {for (final e in reinados.entries) e.key: (e.value as List).length},
      reason: nombre);
  expect(m.mundo.length, greaterThan(1000), reason: nombre);
}

/// Un mes de juego, por la vía de cada modo.
void _unMes(Manager m) {
  if (m.isRetired) {
    m.pasarElMes();
    return;
  }
  for (int i = 0; i < 15; i++) {
    m.pendingEvent = null;
    m.advanceWeek();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Se guardaron con los nombres del juego, sin paquete de la comunidad.
  setUp(() => NameOverrides.ponerCapa(const CapaDeNombres()));
  tearDownAll(ponerPaqueteDeNombresReales);

  for (final nombre in _partidas) {
    test('$nombre: se abre sin perder nada, y guardarla y abrirla no la cambia', () async {
      final m = await _abrir(nombre);
      _loSuyo(nombre, m);
      final Set<String> gente = {for (final f in m.mundo) f.name};
      m.pedirGuardadoDelMundo();
      await SaveGame.save(m);
      final p = await SharedPreferences.getInstance();
      final String uno = p.getString('mma_manager_save_v1')!;
      final m2 = (await SaveGame.load())!;
      _loSuyo(nombre, m2);
      expect({for (final f in m2.mundo) f.name}, gente, reason: nombre);
      await SaveGame.save(m2);
      expect(jsonDecode(p.getString('mma_manager_save_v1')!), jsonDecode(uno), reason: nombre);
    });

    test('$nombre: sigue jugándose', () async {
      final m = await _abrir(nombre);
      final int antes = m.year * 12 + m.month;
      for (int i = 0; i < 14; i++) {
        _unMes(m);
      }
      if (!m.isRetired) expect(m.year * 12 + m.month, greaterThanOrEqualTo(antes + 13), reason: nombre);
      await SaveGame.save(m);
      expect(await SaveGame.load(), isNotNull, reason: nombre);
    });
  }

  test('abrir la partida una y otra vez no te baja del puesto', () async {
    for (final nombre in ['peleador', 'entrenador']) {
      var m = await _abrir(nombre);
      if (m.currentLeague == null) continue;
      final int puesto = m.currentFighter.rank;
      for (int i = 0; i < 4; i++) {
        final lista = m.getLeagueRanking(m.currentLeague!);
        expect(m.currentFighter.rank, puesto, reason: '$nombre, vez $i');
        expect(lista.where((f) => f.rank == puesto), hasLength(1));
        await SaveGame.save(m);
        m = (await SaveGame.load())!;
      }
    }
  });

  test('ni una noticia ni un movimiento del mercado con un mes 13', () async {
    for (final nombre in _partidas) {
      final m = await _abrir(nombre);
      expect(m.movimientosDelMercado.every((x) => x.mes <= 12), isTrue, reason: nombre);
      expect(m.noticias.every((x) => x.mes <= 12), isTrue, reason: nombre);
    }
  });

  test('una partida de antes entra con el realismo de siempre', () async {
    final m = await _abrir('peleador');
    expect(m.opciones.porDefecto, isTrue);
    expect(m.opciones.realismo.cambios, isEmpty);
    expect(m.opciones.realismo.creada, isEmpty, reason: 'no se inventa una fecha');
  });
}
