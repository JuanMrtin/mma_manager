// El tapiz: cada deporte con sus reglas (lib/disciplinas.dart y lib/tatami.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/tatami.dart';

void main() {
  final tapices = [for (final d in Deporte.values) if (disciplina(d).tapiz != null) disciplina(d)];
  CombateDeTapiz uno(Disciplina d, double a, double b, Random r) => CombateDeTapiz(d, EnElTapiz(1, 'A', a), EnElTapiz(2, 'B', b), rng: r)..resolver();

  test('veintiún deportes, y cada uno con su formato, su dinero y su gente', () {
    expect(Deporte.values, hasLength(21));
    for (final d in Deporte.values) {
      final x = disciplina(d);
      expect(x.formato == Formato.torneo ? x.tapiz : x.ring, isNotNull, reason: x.nombre);
      expect(x.cuenta.values.fold(0.0, (a, b) => a + b), closeTo(1, 0.001), reason: x.nombre);
      final o = orgsDe(d);
      expect(o.length, greaterThanOrEqualTo(3), reason: x.nombre);
      expect(o.map((o) => o.nivel), contains(NivelDeOrg.mundial), reason: x.nombre);
      // Siempre hay por dónde empezar.
      expect(o.any((o) => o.criterio == Acceso.abierta), isTrue, reason: x.nombre);
      for (final y in o) {
        if (y.criterio == Acceso.seleccion) expect(escalonDeAbajo(y), isNotNull, reason: y.nombre);
        // Las veladas sueltas (con un solo combate) no tienen mes fijo.
        if (y.meses.isEmpty) {
          expect(y.porVeladas, isTrue, reason: y.nombre);
        } else {
          expect(x.formato == Formato.velada, isFalse, reason: y.nombre);
        }
      }
    }
    expect({for (final o in kOrgsDeDeporte) o.clave}, hasLength(kOrgsDeDeporte.length));
  });

  test('siempre acaba, con ganador y con las reglas de su deporte', () {
    final r = Random(4);
    for (final d in tapices) {
      for (int i = 0; i < 250; i++) {
        final c = uno(d, 80, 76, r);
        expect(c.acabado, isTrue);
        expect(c.ganador, isNotNull);
        expect(c.resumen, isNotEmpty);
        expect(c.lineas, isNotEmpty);
        if (c.forma == FormaDeGanar.puntos && !c.r.porPeriodos) expect(c.ganador!.puntos, greaterThanOrEqualTo(min(c.a.puntos, c.b.puntos)));
        if (c.forma == FormaDeGanar.faltas) expect(c.r.faltas, greaterThan(0));
        if (c.forma == FormaDeGanar.superioridad) expect(c.r.superioridad, greaterThan(0), reason: d.nombre);
      }
    }
  });

  test('gana más el mejor, pero no siempre', () {
    final r = Random(9);
    for (final d in tapices) {
      int g = 0, igual = 0;
      for (int i = 0; i < 600; i++) {
        final c = uno(d, 88, 78, r), e = uno(d, 80, 80, r);
        if (identical(c.ganador, c.a)) g++;
        if (identical(e.ganador, e.a)) igual++;
      }
      expect(g / 600, inInclusiveRange(0.62, 0.97), reason: d.nombre);
      expect(igual / 600, inInclusiveRange(0.42, 0.58), reason: d.nombre);
    }
  });

  test('el plan tiene su precio: atacar cansa y esperar trae amonestaciones', () {
    final r = Random(2);
    final d = disciplina(Deporte.judo);
    double gas(PlanDeTapiz p) {
      double t = 0;
      for (int i = 0; i < 200; i++) {
        final c = CombateDeTapiz(d, EnElTapiz(1, 'A', 80), EnElTapiz(2, 'B', 80), rng: r);
        c.tramo(p, PlanDeTapiz.esperar);
        t += c.a.gas;
      }
      return t / 200;
    }

    int faltas(PlanDeTapiz p) {
      int t = 0;
      for (int i = 0; i < 400; i++) {
        final c = CombateDeTapiz(d, EnElTapiz(1, 'A', 80), EnElTapiz(2, 'B', 80), rng: r);
        c.tramo(p, PlanDeTapiz.atacar);
        t += c.a.faltas;
      }
      return t;
    }

    expect(gas(PlanDeTapiz.atacar), lessThan(gas(PlanDeTapiz.esperar)));
    expect(faltas(PlanDeTapiz.esperar), greaterThan(faltas(PlanDeTapiz.atacar)));
  });

  test('en el grappling, la primera mitad no puntúa', () {
    final r = Random(5);
    for (int i = 0; i < 200; i++) {
      final c = CombateDeTapiz(disciplina(Deporte.sinGi), EnElTapiz(1, 'A', 85), EnElTapiz(2, 'B', 80), rng: r);
      while (!c.acabado && c.aunNoPuntua) {
        expect(c.a.puntos + c.b.puntos, 0);
        c.tramo(PlanDeTapiz.atacar, PlanDeTapiz.atacar);
        if (!c.aunNoPuntua) break;
      }
    }
  });
}
