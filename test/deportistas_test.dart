// La gente de los otros deportes: cuántos, cómo compiten entre ellos y qué pasa
// con los años (lib/deportistas.dart).
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/deportistas.dart';
import 'package:mma_manager/disciplinas.dart';

void main() {
  late int id;
  late Set<String> usados;
  (MundoDeDeportes, Random) nuevo([int s = 5]) {
    id = 0;
    usados = {};
    final r = Random(s);
    return (MundoDeDeportes()..sembrar(rng: r, ano: 2026, mes: 1, nuevoId: () => ++id, usados: usados), r);
  }

  test('cada deporte está bien cubierto, y cada persona es una', () {
    final (m, _) = nuevo();
    for (final d in Deporte.values) {
      expect(m.gente[d]!.length, greaterThan(45), reason: d.name);
      for (final o in orgsDe(d)) {
        for (int c = 0; c < disciplina(d).kilos.length; c++) {
          expect(m.ranking(o.clave, c), isNotEmpty, reason: '${o.clave} $c');
        }
      }
    }
    expect({for (final a in m.todos) a.id}, hasLength(m.todos.length));
    expect({for (final a in m.todos) a.nombre}, hasLength(m.todos.length));
    double media(String org) {
      final l = m.todos.where((a) => a.org == org);
      return l.fold(0.0, (s, a) => s + a.nivel) / l.length;
    }

    expect(media('bx.consejo'), greaterThan(media('bx.plata') + 10));
    expect(media('jd.mundial'), greaterThan(media('jd.nacional') + 10));
  });

  test('en treinta años hay relevo, campeones de verdad y no crece sin fin', () {
    final (m, r) = nuevo();
    final int antes = m.todos.length, peso = jsonEncode(m.toJson()).length;
    final primeros = {for (final a in m.todos) a.id};
    for (int a = 2026; a < 2056; a++) {
      for (int k = 1; k <= 12; k++) {
        m.pasarMes(ano: a, mes: k, rng: r);
      }
      m.pasarAno(ano: a + 1, rng: r, nuevoId: () => ++id, usados: usados);
    }
    expect(m.todos.length, inInclusiveRange((antes * 0.85).round(), (antes * 1.15).round()));
    expect(jsonEncode(m.toJson()).length, lessThan(peso * 2.5));
    expect(m.todos.where((a) => primeros.contains(a.id)).length, lessThan(antes ~/ 5));
    expect(m.todos.every((a) => a.edad(2056) < 48), isTrue);
    for (final o in kOrgsDeDeporte.where((o) => o.nivel == NivelDeOrg.mundial)) {
      final t = m.trono(o.clave, 2);
      if (t != null) expect(m.porId(t.id), isNotNull, reason: 'el campeón de ${o.nombre} compite');
      expect(m.linaje[MundoDeDeportes.clave(o.clave, 2)], isNotEmpty, reason: o.nombre);
    }
  });

  test('se guarda y vuelve igual', () {
    final (m, r) = nuevo();
    for (int k = 1; k <= 12; k++) {
      m.pasarMes(ano: 2026, mes: k, rng: r);
    }
    final json = jsonEncode(m.toJson());
    final otro = MundoDeDeportes.fromJson(jsonDecode(json));
    expect(jsonEncode(otro.toJson()), json);
    expect(MundoDeDeportes.fromJson(null).vacio, isTrue);
  });
}
