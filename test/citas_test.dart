// Lo que quedas por el móvil pasa de verdad.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/citas.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/mundo.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo', nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
        striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
        power: 70, cardio: 70, chin: 70, discipline: 70,
        injuryProneness: 75, fightIq: 70, charisma: 60,
      )..socialMediaFollowers = 10000,
    );

void main() {
  test('la entrevista quedada llega y sale en la prensa', () {
    final m = _mgr()..quedar('entrevista', 'Gonzalo Campos');
    m.citasDeHoy();
    expect(m.pendingEvent, isNull);
    m
      ..week += 2
      ..citasDeHoy();
    expect(m.pendingEvent, isNotNull);
    final int antes = m.noticias.length;
    final int gente = m.currentFighter.socialMediaFollowers;
    m.resolveEvent(optionA: false);
    expect(m.noticias.length, antes + 1);
    expect(m.noticias.first.antetitulo, 'ENTREVISTA');
    expect(m.currentFighter.socialMediaFollowers, greaterThan(gente));
    expect(m.citas, isEmpty);
  });

  test('el sparring quedado es un día que no entrenas lo tuyo', () {
    final m = _mgr()..initGlobalFighters(mundoDe());
    final String suyo = m.mundo.first.name;
    m.companeros
      ..clear()
      ..add(suyo);
    m.quedar('sparring', suyo);
    m
      ..week += 2
      ..citasDeHoy();
    expect(m.deSparring, isNotNull);
  });

  test('el viaje con un compañero te deja sin entrenar y acaba con su pelea', () {
    final m = _mgr()..quedar('viaje', 'Kike');
    m
      ..week += 2
      ..citasDeHoy();
    expect(m.parado, isNotNull);
    expect(m.citas.single.que, 'vuelta');
    m
      ..week += 3
      ..citasDeHoy();
    expect(m.citas, isEmpty);
  });

  test('las citas se guardan', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr()..quedar('colegio', '+34 600 000 000');
    await SaveGame.save(m);
    expect((await SaveGame.load())?.citas.single.que, 'colegio');
  });
}
