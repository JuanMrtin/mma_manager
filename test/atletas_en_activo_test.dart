// Los que compiten hoy: cada uno en su liga, y en las partidas ya empezadas
// entran una sola vez (tool/deportes/atletas.txt, lib/deportistas.dart).
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/atletas_banco.dart';
import 'package:mma_manager/continentes.dart';
import 'package:mma_manager/deportistas.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/name_overrides.dart';

void main() {
  late int id;
  late Set<String> usados;
  (MundoDeDeportes, Random) nuevo([int s = 5, String casa = 'España']) {
    id = 0;
    usados = {};
    final r = Random(s);
    return (MundoDeDeportes()..paisDeCasa = casa..sembrar(rng: r, ano: 2026, mes: 1, nuevoId: () => ++id, usados: usados, nombreVisible: NameOverrides.de), r);
  }

  test('los 21 deportes tienen gente en activo en todos los pesos', () {
    for (final d in Deporte.values) {
      final l = [for (final x in kAtletasDeSalida[d.name] ?? const <String>[]) x.split('|')];
      for (int c = 0; c < disciplina(d).kilos.length; c++) {
        final int n = l.where((p) => int.parse(p[2]) == c).length;
        expect(n, greaterThanOrEqualTo(switch (d) { Deporte.boxeo => 40, Deporte.kickboxing => 25, Deporte.lethwei || Deporte.combateDeSuelo || Deporte.muayThai || Deporte.callejera => 0, _ => 3 }), reason: '${d.name} $c: $n');
      }
      for (final p in l) {
        expect(int.parse(p[2]), inInclusiveRange(0, disciplina(d).kilos.length - 1), reason: p[0]);
        expect(int.parse(p[3]), inInclusiveRange(65, 97), reason: p[0]);
        expect(int.parse(p[4]), inInclusiveRange(1970, 2008), reason: p[0]);
        for (final o in (p.length > 5 ? p[5] : '').split('+').where((o) => o.isNotEmpty)) {
          expect(orgDeDeporte(o.replaceAll('*', ''))?.deporte, d, reason: '${p[0]} $o');
        }
      }
    }
  });

  test('un cinturón, un campeón', () {
    final Map<String, String> de = {};
    for (final l in kAtletasDeSalida.values) {
      for (final p in [for (final x in l) x.split('|')]) {
        for (final o in (p.length > 5 ? p[5] : '').split('+').where((o) => o.endsWith('*'))) {
          expect(de['$o${p[2]}'], isNull, reason: '$o ${p[2]}: ${p[0]} y ${de['$o${p[2]}']}');
          de['$o${p[2]}'] = p[0];
        }
      }
    }
    expect(de.length, greaterThan(150));
  });

  test('cada uno, en su liga y con su cinturón', () {
    final (m, _) = nuevo();
    String campeon(String org, int cat) => m.porId(m.trono(org, cat)!.id)!.nombre;
    expect(campeon('bx.organizacion', 7), 'Daniel Dubois');
    expect(campeon('bx.lona', 7), 'Oleksandr Usyk');
    expect(campeon('gr.ufa', 1), 'Andrew Tackett');
    expect(campeon('gr.ufa', 3), 'Mason Fowler');
    expect(campeon('kb.vertigo', 7), 'Mory Kromah');
    expect(campeon('mt.loto', 2), 'Yod-IQ Or Pimolsri');
    expect(campeon('jd.mundial', 1), 'Hifumi Abe');
    // Los del ranking son conocidos, no inventados.
    final reales = {for (final x in kAtletasDeSalida['boxeo']!) NameOverrides.de(x.split('|').first)};
    for (int c = 0; c < 8; c++) {
      for (final o in ['bx.consejo', 'bx.asociacion', 'bx.federacion', 'bx.organizacion', 'bx.gigantes', 'bx.cima']) {
        expect(m.ranking(o, c).where((a) => !reales.contains(a.nombre)).length, lessThanOrEqualTo(o == 'bx.gigantes' || o == 'bx.cima' ? 3 : 0), reason: '$o $c');
      }
    }
  });

  test('en una partida ya empezada entran una vez, y sin gente de otro continente en el suyo', () {
    final (m, r) = nuevo(9, 'Japón');
    // Como la dejó la versión de antes: sin los nuevos ni sus ligas.
    final raw = jsonDecode(jsonEncode(m.toJson())) as Map<String, dynamic>..remove('tanda');
    final nuevos = {for (final l in kAtletasDeSalida.values) for (final x in l) if (x.endsWith('|2')) NameOverrides.de(x.split('|').first)};
    final viejo = MundoDeDeportes.fromJson(raw);
    const ligas = {'gr.ufa', 'gr.oni', 'gr.estrellas', 'bx.zufa', 'bx.reyes', 'kb.krash', 'sg.trueno', 'sg.patio'};
    for (final l in viejo.gente.values) {
      l.removeWhere((a) => nuevos.contains(a.nombre) || ligas.contains(a.org));
    }
    viejo.tronos.removeWhere((k, t) => ligas.contains(k.split('|').first) || viejo.porId(t.id) == null);
    usados = {...viejo.nombres};
    expect(viejo.tanda, 1);
    final int antes = viejo.todos.length;
    expect(viejo.completar(rng: r, ano: 2029, mes: 4, nuevoId: () => ++id, usados: usados, nombreVisible: NameOverrides.de), isTrue);
    expect(viejo.todos.length, greaterThan(antes + 1000));
    expect({for (final a in viejo.todos) a.nombre}, hasLength(viejo.todos.length));
    for (final o in ligas) {
      for (int c = 0; c < disciplina(orgDeDeporte(o)!.deporte).kilos.length; c++) {
        expect(viejo.ranking(o, c).length, greaterThanOrEqualTo(orgDeDeporte(o)!.plazas), reason: '$o $c');
        expect(viejo.trono(o, c), isNotNull, reason: '$o $c');
      }
    }
    for (final a in viejo.todos) {
      final o = orgDeDeporte(a.org);
      if (o != null && o.continental && !o.comparte && nuevos.contains(a.nombre)) expect(continenteDe(a.pais), 'Asia', reason: '${a.nombre} ${o.clave}');
    }
    final otra = MundoDeDeportes.fromJson(jsonDecode(jsonEncode(viejo.toJson())));
    expect(otra.completar(rng: r, ano: 2030, mes: 4, nuevoId: () => ++id, usados: usados, nombreVisible: NameOverrides.de), isFalse);
    expect(otra.todos.length, viejo.todos.length);
  });
}
