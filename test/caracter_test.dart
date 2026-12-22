// Cómo es cada uno, qué quiere y qué siente por los demás (lib/caracter.dart,
// lib/relaciones.dart, lib/memoria.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/equipo_tecnico.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/relaciones.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show ponerPaqueteDeNombresReales;

Future<Manager> _abrir(String nombre) async {
  final bytes = File('test/partidas/v8/$nombre.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  return (await SaveGame.load())!;
}

Hecho _h(int id, TipoDeHecho t, List<int> quien, {int cuando = 24312, Map<String, Object> datos = const {}}) =>
    Hecho(id: id, cuando: cuando, tipo: t, quien: quien, datos: datos);

double _media(Iterable<num> l) => l.fold<double>(0, (a, b) => a + b) / l.length;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    NameOverrides.ponerCapa(const CapaDeNombres());
    sembrarAzar(1);
  });
  tearDown(() => sembrarAzar(null));
  tearDownAll(ponerPaqueteDeNombresReales);

  group('rasgos', () {
    test('cada uno es como es, siempre igual, y la mayoría no es extrema', () {
      expect(personalidadBase(77)[Rasgo.ego], personalidadBase(77)[Rasgo.ego]);
      for (final r in Rasgo.values) {
        final v = [for (int id = 1; id <= 2000; id++) personalidadBase(id)[r]];
        expect(_media(v), inInclusiveRange(44, 56), reason: r.name);
        expect(v.where((x) => x < 20 || x > 80).length / v.length, lessThan(0.15), reason: r.name);
        expect(v.toSet().length, greaterThan(40), reason: '${r.name} es gradual');
      }
    });

    test('el disciplinado es disciplinado, y el leal de tu equipo, leal', () {
      double de(Rasgo r, {int? disc, CaracterDelMiembro? c}) =>
          _media([for (int id = 1; id <= 400; id++) personalidadBase(id, disciplina: disc, caracter: c)[r]]);
      expect(de(Rasgo.disciplina, disc: 90), greaterThan(de(Rasgo.disciplina, disc: 20) + 40));
      expect(de(Rasgo.lealtad, c: CaracterDelMiembro.leal), greaterThan(de(Rasgo.lealtad, c: CaracterDelMiembro.ambicioso) + 25));
      expect(de(Rasgo.ego, c: CaracterDelMiembro.conflictivo), greaterThan(de(Rasgo.ego, c: CaracterDelMiembro.tranquilo) + 15));
    });

    test('la misma derrota no le hace lo mismo a todos', () {
      final h = _h(3, TipoDeHecho.pelea, const [999999, 0]);
      final distintas = <String>{};
      for (int id = 1; id <= 200; id++) {
        final x = Hecho(id: h.id, cuando: h.cuando, tipo: h.tipo, quien: [999999, id]);
        distintas.add(loQueDejaUnHecho(x, id, personalidadBase(id)).keys.map((r) => r.name).join(','));
      }
      expect(distintas.length, greaterThanOrEqualTo(3));
    });

    test('por mucho que viva, sigue siendo quien era', () {
      final base = personalidadBase(12);
      final p = personalidadDe(base, id: 12, edad: 40, vivido: [
        for (int i = 1; i <= 300; i++) _h(i, TipoDeHecho.titulo, const [12]),
      ]);
      for (final r in Rasgo.values) {
        expect((p[r] - base[r]).abs(), lessThanOrEqualTo(kCambioMaximo));
        expect(p[r], inInclusiveRange(1, 99));
      }
    });
  });

  group('metas', () {
    test('dependen de la situación', () {
      final campeon = <Meta>{}, hundido = <Meta>{}, veterano = <Meta>{};
      for (int id = 1; id <= 300; id++) {
        final p = personalidadBase(id);
        campeon.add(elegirMeta(const Situacion(puesto: 0, edad: 30, prestigio: 90), p, id: id));
        hundido.add(elegirMeta(const Situacion(derrotasSeguidas: 4), p, id: id));
        veterano.add(elegirMeta(const Situacion(edad: 37, puesto: 8, victorias: 20, derrotas: 8), p, id: id));
      }
      expect(campeon, isNot(contains(Meta.serCampeon)));
      expect(hundido, contains(Meta.recuperarLaConfianza));
      expect(hundido, isNot(contains(Meta.serCampeon)));
      expect(veterano, contains(Meta.ultimaOportunidad));
      for (final x in [campeon, hundido, veterano]) {
        expect(x.length, greaterThan(4), reason: 'no todos quieren lo mismo');
      }
    });

    test('no se cambia de meta cada mes, pero sí cuando deja de tener sentido', () {
      final p = personalidadBase(5);
      final m = MetaDePersona(Meta.serCampeon, 100);
      const s = Situacion(puesto: 4);
      expect(tocaOtraMeta(m, s, p, 105), isFalse);
      expect(tocaOtraMeta(m, const Situacion(puesto: 0), p, 105), isTrue, reason: 'ya lo es');
    });

    test('dos que van por el mismo cinturón chocan; los de otro peso, no', () {
      final c = choquesDeMetas({1: Meta.serCampeon, 2: Meta.serCampeon, 3: Meta.serCampeon, 4: Meta.legado},
          donde: (id) => id == 3 ? 'UFA|B' : 'UFA|A');
      expect(c, hasLength(1));
      expect((c.single.a, c.single.b), (1, 2));
    });
  });

  group('relaciones', () {
    test('van en una dirección: quien pierde lo lleva peor', () {
      final juntos = [_h(1, TipoDeHecho.pelea, const [1, 2])];
      final gana = relacionPor(juntos, de: 1, a: 2, ahora: 24312), pierde = relacionPor(juntos, de: 2, a: 1, ahora: 24312);
      expect(pierde.rivalidad, greaterThan(gana.rivalidad));
      expect(pierde.afecto, lessThan(gana.afecto));
      expect(gana.respeto, greaterThan(50));
    });

    test('sin nada en común no hay relación', () {
      expect(relacionPor(const [], de: 1, a: 2, ahora: 24312).seConocen, isFalse);
      expect(tiposDe(Relacion.ninguna, de: 1, a: 2), isEmpty);
    });

    test('el tiempo enfría, pero lo gordo deja huella', () {
      final juntos = [for (int i = 1; i <= 3; i++) _h(i, TipoDeHecho.pelea, const [1, 2], datos: const {'t': 1})];
      final hoy = relacionPor(juntos, de: 2, a: 1, ahora: 24312);
      final en15 = relacionPor(juntos, de: 2, a: 1, ahora: 24312 + 180);
      expect(en15.rivalidad, lessThan(hoy.rivalidad));
      expect(en15.rivalidad, greaterThan(hoy.rivalidad * 0.3));
      expect(tiposDe(hoy, de: 2, a: 1), contains(TipoDeRelacion.rivalidad));
    });

    test('años juntos y una ruptura: se deteriora, y el respeto aguanta', () {
      final juntos = [
        _h(1, TipoDeHecho.juntos, const [1, 2], cuando: 24000),
        _h(2, TipoDeHecho.ayuda, const [2, 1], cuando: 24010),
      ];
      final bien = relacionPor(juntos, de: 1, a: 2, ahora: 24011);
      expect(tiposDe(bien, de: 1, a: 2), contains(TipoDeRelacion.amistad));
      final mal = relacionPor([
        ...juntos,
        _h(3, TipoDeHecho.separados, const [1, 2], cuando: 24012),
        _h(4, TipoDeHecho.desplante, const [2, 1], cuando: 24012),
        _h(5, TipoDeHecho.desplante, const [2, 1], cuando: 24013),
      ], de: 1, a: 2, ahora: 24013);
      expect(mal.confianza, lessThan(bien.confianza - 25));
      expect(mal.respeto, greaterThan(50));
      expect(tiposDe(mal, de: 1, a: 2), contains(TipoDeRelacion.deteriorada));
    });
  });

  group('en la partida', () {
    test('tu círculo tiene metas, que se guardan, y solo se sigue a los tuyos', () async {
      for (final nombre in ['peleador', 'entrenador', 'promotor', 'agente']) {
        final m = await _abrir(nombre);
        m.mesDeLaGente();
        expect(m.metas.keys.toSet(), m.tuCirculo, reason: nombre);
        expect(m.metas.length, lessThan(300), reason: nombre);
        expect(m.metas.containsKey(m.tuId), isFalse);
        await SaveGame.save(m);
        final b = (await SaveGame.load())!;
        expect({for (final e in b.metas.entries) e.key: jsonEncode(e.value.toRow())},
            {for (final e in m.metas.entries) e.key: jsonEncode(e.value.toRow())});
      }
    });

    test('la lealtad de tu técnico y el calor de una rivalidad mandan', () async {
      final m = await _abrir('peleador');
      final Fighter rival = m.currentFighter.history.map((h) => m.delMundo(h.opponentName)).whereType<Fighter>().first;
      m.calorDeRivalidad[rival.name] = 88;
      expect(m.relacion(m.tuId, rival.id).rivalidad, greaterThanOrEqualTo(88));
      expect(m.relacion(rival.id, m.tuId).respeto, greaterThan(50));
    });

    test('con las relaciones apagadas nadie cambia de meta ni de carácter', () async {
      final m = await _abrir('peleador');
      final r = m.opciones.realismo;
      r.cambiar(Sistema.relaciones, r.ajuste(Sistema.relaciones).copia(activo: false), ano: m.year, mes: m.month);
      m.metas.clear();
      m.mesDeLaGente();
      expect(m.metas, isEmpty);
      final Fighter rival = m.currentFighter.history.map((h) => m.delMundo(h.opponentName)).whereType<Fighter>().first;
      expect(m.relacion(rival.id, m.tuId).seConocen, isFalse);
    });

    test('el mes de la gente no cuesta nada', () async {
      final m = await _abrir('entrenador');
      m.mesDeLaGente();
      final sw = Stopwatch()..start();
      for (int i = 0; i < 20; i++) {
        m.mesDeLaGente();
      }
      expect(sw.elapsedMilliseconds / 20, lessThan(30));
    });
  });
}
