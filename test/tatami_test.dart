// El tapiz: cada deporte con sus reglas (lib/disciplinas.dart y lib/tatami.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/tatami.dart';

void main() {
  final tapices = [for (final d in Deporte.values) if (disciplina(d).tapiz != null) disciplina(d)];
  CombateDeTapiz uno(Disciplina d, double a, double b, Random r) => CombateDeTapiz(d, EnElTapiz(1, 'A', a), EnElTapiz(2, 'B', b), rng: r)..resolver();

  test('veintiún deportes, y cada uno con su formato, su dinero y su gente', () {
    expect(Deporte.values, hasLength(22));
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

  test('la pelea se sigue entera: muchas líneas y casi ninguna repetida', () {
    for (final d in Deporte.values) {
      final x = disciplina(d);
      // Los de golpeo se pelean en la jaula: aquí solo se resuelven.
      if (x.formato != Formato.torneo || kRingDeTorneo.containsKey(d)) continue;
      int lineas = 0, iguales = 0, enteros = 0;
      for (int i = 0; i < 40; i++) {
        final c = CombateDeTapiz(x, EnElTapiz(1, 'Uno', 72), EnElTapiz(2, 'Dos', 72), rng: Random(i))..resolver();
        if (c.forma == FormaDeGanar.final_ || c.forma == FormaDeGanar.faltas) continue;
        enteros++;
        lineas += c.lineas.length;
        iguales += c.lineas.length - c.lineas.toSet().length;
      }
      expect(lineas / enteros, greaterThanOrEqualTo(10), reason: '${d.name} se cuenta en poco');
      expect(iguales / lineas, lessThan(0.15), reason: '${d.name} se repite');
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
