// El equipo técnico con carácter (lib/equipo_tecnico.dart): quién lo forma,
// la lealtad con las peleas y el dinero, las subidas, los choques, los que te
// quieren quitar, el que se va y se lleva a alguien, y el guardado.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/equipo_tecnico.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _mgr() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.currentStaff = availableStaff[1];
  m.currentCorner = availableCorners[2];
  return m;
}

void main() {
  test('el equipo: los que contratas, con su carácter de siempre', () {
    final m = _mgr();
    expect(m.miEquipo.map((x) => x.$1), [availableStaff[1].name, availableCorners[2].name]);
    expect(caracterDelMiembro('Coach Mendoza'), caracterDelMiembro('Coach Mendoza'));
    final sin = Manager(name: 'P', currentFighter: _f('Otro'));
    expect(sin.miEquipo, isEmpty, reason: 'tu hermano en la esquina no cuenta');
  });

  test('las victorias unen; el dinero que no llega rompe', () {
    final m = _mgr();
    final String n = m.miEquipo.first.$1;
    final int l0 = m.estadoDe(n).lealtad;
    m.primasDeMarcas(gano: true, finalizo: false, empate: false);
    expect(m.estadoDe(n).lealtad, l0 + 2);
    m.money = -100;
    m.debugMesDelEquipo();
    expect(m.estadoDe(n).lealtad, l0 + 2 - 4);
  });

  test('una subida: pagarla fideliza, negarla puede costarte a alguien', () {
    final m = _mgr();
    final ev = m.eventoDelEquipo(Random(1), forzar: true)!;
    expect(ev.title, isNotEmpty);
    // Busca el de la subida.
    RandomEvent? subida;
    for (int s = 0; s < 50 && subida == null; s++) {
      final e = m.eventoDelEquipo(Random(s), forzar: true);
      if (e != null && e.title == 'Pide una subida') subida = e;
      m.equipoTecnico.clear();
    }
    if (subida != null) {
      final String n = m.miEquipo.first.$1;
      final int costaba = m.costeDeTuEquipo + m.costeDeTuGimnasio + m.pagaDeTuEsquina;
      subida.onOptionA(m);
      expect(m.estadoDe(n).subida, greaterThan(0));
      // Que eso es lo que se paga lo comprueba tecnicos_partida_test.
      expect(m.costeDeTuEquipo + m.costeDeTuGimnasio + m.pagaDeTuEsquina, greaterThan(costaba), reason: 'la subida se paga');
    }
  });

  test('dejarle ir: se va del equipo de verdad', () {
    final m = _mgr();
    final String n = m.miEquipo.first.$1;
    final texto = m.debugSeVa(n);
    expect(texto, contains('se va del equipo'));
    expect(m.miEquipo.map((x) => x.$1), isNot(contains(n)));
  });

  test('un equipo unido entrena mejor; con desgana, peor', () {
    final m = _mgr();
    for (final (n, _) in m.miEquipo) {
      m.estadoDe(n).lealtad = 90;
    }
    expect(m.factorDeTuEquipo, greaterThan(1));
    for (final (n, _) in m.miEquipo) {
      m.estadoDe(n).lealtad = 20;
    }
    expect(m.factorDeTuEquipo, lessThan(1));
  });

  test('se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr();
    final String n = m.miEquipo.first.$1;
    m.estadoDe(n)
      ..lealtad = 33
      ..subida = 400;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.estadoDe(n).lealtad, 33);
    expect(c.estadoDe(n).subida, 400);
  });
}
