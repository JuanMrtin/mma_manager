// El techo de los demás se estima (lib/techo.dart): un rango que siempre
// contiene el de verdad, que no lo delata por el punto medio y que se
// estrecha a medida que conoces al peleador.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/techo.dart';

Fighter _f(String n, {int techo = 85, int nivel = 65}) => Fighter(
      name: n, nickname: '', age: 21, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    )..potentialCap = techo;

void main() {
  test('el rango contiene siempre el techo y se estrecha al conocerle', () {
    for (int i = 0; i < 300; i++) {
      final f = _f('Promesa $i', techo: 70 + i % 28);
      int ancho = 99;
      for (final k in [0, 25, 50, 75, 100]) {
        final t = estimarTecho(f, k);
        expect(t.min, lessThanOrEqualTo(f.potentialCap));
        expect(t.max, greaterThanOrEqualTo(f.potentialCap));
        expect(t.min, greaterThanOrEqualTo(f.mediaGeneral), reason: 'nadie tiene el techo por debajo de lo que es');
        expect(t.max, lessThanOrEqualTo(99));
        expect(t.max - t.min, lessThanOrEqualTo(ancho));
        ancho = t.max - t.min;
      }
      expect(estimarTecho(f, 100).exacto, isTrue);
      expect(estimarTecho(f, 100).texto, '${f.potentialCap}');
    }
  });

  test('el punto medio no delata el techo', () {
    int centrados = 0;
    for (int i = 0; i < 400; i++) {
      final f = _f('Chaval número $i', techo: 80);
      final t = estimarTecho(f, 0);
      if (((t.min + t.max) / 2 - 80).abs() < 2) centrados++;
    }
    expect(centrados, lessThan(120), reason: 'si casi siempre cae en el medio, el rango no esconde nada');
  });

  test('el buen ojo: visión de pelea y método de ojeador', () {
    expect(conocimientoDeBase(vista: 90), greaterThan(conocimientoDeBase(vista: 60)));
    expect(conocimientoDeBase(vista: 70, ojeador: true), conocimientoDeBase(vista: 70) + 20);
  });

  test('en la partida: ojear, tener en el establo y entrenar enseñan el techo', () {
    final m = Manager(name: 'P', currentFighter: _f('Yo', nivel: 60))
      ..initGlobalFighters(generateDatabase());
    final e = entrenadorLibre(
        nombre: 'Yo', edad: 45, pasado: PasadoDeEntrenador.regional, especialidad: 'golpeo', ano: m.year);
    m.empezarComoEntrenadorLibre(e, pais: 'España');
    final Fighter p = m.candidatosAPupiloAhora(rng: Random(3)).first;
    final int antes = m.techoDe(p).max - m.techoDe(p).min;
    expect(m.techoDe(p).exacto, isFalse, reason: 'de entrada no se sabe');
    m.empezarComoEntrenador(p);
    m
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..fightsLeftOnContract = 3
      ..money = 50000;
    final int mes = m.month;
    for (int i = 0; i < 300 && (m.month - mes + 12) % 12 < 6; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.scheduledFight = null;
      m.injuredWeeks = 0;
      m.advanceWeek();
    }
    expect(m.techoDe(m.currentFighter).max - m.techoDe(m.currentFighter).min, lessThan(antes),
        reason: 'seis meses entrenándole: se le conoce mejor');

    m.viajeDeOjeo();
    for (final o in m.promesasOjeadas) {
      expect(m.conocimientoDe(o), greaterThanOrEqualTo(m.buenOjo + kConocerPorOjeo));
    }
  });
}
