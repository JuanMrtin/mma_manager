// Lo que puedes hacer por tu pareja y dejarlo tú.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';

Manager _mgr() {
  final m = Manager(
    name: 'P',
    currentFighter: Fighter(
      name: 'Yo', nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
      striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
      power: 75, cardio: 75, chin: 75, discipline: 70,
      injuryProneness: 75, fightIq: 75, charisma: 70,
    ),
  )..money = 5000;
  m.vida = Vida(estado: EstadoSentimental.pareja, pareja: 'Laura', tension: 60, confianza: 50);
  m.asegurarLosTuyos();
  return m;
}

void main() {
  test('cada gesto hace lo que dice y no se repite antes de tiempo', () {
    final m = _mgr();
    m.gestoConTuPareja(GestoDePareja.cena);
    expect(m.vida.tension, 53);
    expect(m.vida.confianza, 51);
    expect(m.money, 5000 - GestoDePareja.cena.precio);
    expect(m.porQueNoElGesto(GestoDePareja.cena), isNotNull);
    m.gestoConTuPareja(GestoDePareja.cena);
    expect(m.vida.tension, 53, reason: 'este mes ya fue');
    m.gestoConTuPareja(GestoDePareja.verte);
    expect(m.vida.confianza, 54);
  });

  test('los gestos se guardan', () {
    final m = _mgr()..gestoConTuPareja(GestoDePareja.detalle);
    final otra = Vida.fromJson(m.vida.toJson());
    expect(otra.gestos, m.vida.gestos);
    expect(otra.gestos, contains(GestoDePareja.detalle.name));
  });

  test('puedes dejarlo tú', () {
    final m = _mgr();
    final String dicho = m.dejarATuPareja();
    expect(dicho, contains('Laura'));
    expect(m.vida.conPareja, isFalse);
    expect(m.vida.ex, 'Laura');
    expect(m.dejarATuPareja(), '');
  });
}
