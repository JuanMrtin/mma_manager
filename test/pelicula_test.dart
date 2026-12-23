// Tu carrera por capítulos (lib/pelicula.dart): solo lo que pasó, y distinta en
// cada carrera.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/pelicula.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

FightRecord _r(String n, String res, int ano, int mes, {String m = 'DEC', int a = 3}) =>
    FightRecord(opponentName: n, result: res, method: m, round: a, leagueName: 'Arena Local', ano: ano, mes: mes);

Manager _m(List<FightRecord> h) {
  final m = Manager(name: 'P', currentFighter: _f('Pol Prueba'))
    ..year = 2032
    ..month = 6;
  m.currentFighter.history.addAll(h.reversed);
  return m;
}

void main() {
  test('sin peleas no hay película', () {
    expect(_m([]).tuPelicula, isEmpty);
    expect(_m([_r('A', 'W', 2026, 1), _r('B', 'W', 2026, 5)]).tituloDeTuPelicula, isEmpty);
  });

  test('cada carrera, sus capítulos', () {
    final invicto = _m([for (int i = 0; i < 11; i++) _r('R$i', 'W', 2026 + i ~/ 3, 1 + (i % 3) * 4, m: 'KO', a: 1)]);
    final duro = _m([
      _r('A', 'L', 2026, 1), _r('B', 'W', 2026, 6), _r('C', 'L', 2027, 1, m: 'KO'), _r('C', 'L', 2027, 6), _r('D', 'L', 2028, 1), _r('C', 'W', 2030, 12),
    ]);
    duro.hitos.add(const Hito(ano: 2029, mes: 3, tipo: TipoHito.vida, titulo: 'Acabas los estudios'));
    final a = [for (final c in invicto.tuPelicula) c.titulo], b = [for (final c in duro.tuPelicula) c.titulo];
    expect(a, ['Menos de cinco minutos', 'Nadie sabía cómo', 'Sin terminar']);
    expect(b, ['Empezar perdiendo', 'C', 'El teléfono no suena', 'Lo que no salió por la tele', 'Te daban por retirado', 'Sin terminar']);
    expect(invicto.tituloDeTuPelicula, 'Nadie sabía cómo');
    // El que más pesa: tres peleas con el mismo.
    expect(duro.tituloDeTuPelicula, anyOf('C', 'Te daban por retirado'));
    final nombre = duro.tuPelicula[1].lineas;
    expect(nombre.first, 'Os habéis pegado 3 veces.');
    expect(nombre.last, contains('Tú, 1. C, 2.'));
  });

  test('en orden, y el final es el final', () {
    final m = _m([for (int i = 0; i < 9; i++) _r('R$i', i == 8 ? 'L' : 'W', 2026 + i ~/ 2, 1 + (i % 2) * 6)])..isRetired = true;
    final l = m.tuPelicula;
    for (int i = 1; i < l.length - 1; i++) {
      expect(l[i].desde, greaterThanOrEqualTo(l[i - 1].desde));
    }
    expect(l.last.titulo, 'La última');
    expect(l.map((c) => c.titulo), contains('El cero'), reason: 'ocho sin perder y luego una');
  });
}
