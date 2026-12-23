// Aviso del jugador: "hay demasiadas lesiones, y descansando te puedes
// lesionar". Tenía razón en las dos cosas. Medido antes de tocar nada, con una
// rutina sensata (entrenar y descansar al llegar al 45% de fatiga):
//
//   9-12 lesiones al año · 32-43 días de baja · 1,7 crónicas nuevas al año
//
// La cifra razonable en un deporte de contacto es una o dos al año, casi todas
// molestias de un par de días.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/random_events.dart';

Fighter _f(int resistencia) => Fighter(
      name: 'Yo', nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70,
      power: 69, cardio: 71, chin: 70, discipline: 70,
      injuryProneness: resistencia, fightIq: 70, charisma: 65,
    );

Manager _pro(int resistencia, List<Fighter> db) {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: _f(resistencia))
    ..initGlobalFighters(db)
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 99
    ..currentContractPurse = l.basePurse
    ..money = 900000;
  m.currentLeagueOffer = null;
  m.currentGym = starterGym;
  m.currentFighter.initSubSkills();
  return m;
}

/// Lesiones por año entrenando hasta [umbral] de fatiga y descansando después.
double _lesionesPorAno(int resistencia, double umbral, List<Fighter> db,
    {int anos = 30}) {
  int lesiones = 0;
  for (int c = 0; c < anos; c++) {
    final m = _pro(resistencia, db);
    for (int i = 0; i < 180; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      final antes = m.injuredWeeks;
      if (m.injuredWeeks > 0 || m.fatigue >= umbral) {
        m.restFighter();
      } else {
        m.trainSubSkills(['jab']);
      }
      if (m.injuredWeeks > antes) lesiones++;
    }
  }
  return lesiones / anos;
}

void main() {
  // Sin mundo: lo que te lesionas entrenando no depende de los demás, y moverlo
  // 700 años era casi media batería (16 minutos).
  final db = <Fighter>[];

  test('una rutina sensata son 1-2 lesiones al año, no una al mes', () {
    final tasa = _lesionesPorAno(65, 45, db);
    expect(tasa, lessThan(3.5),
        reason: 'eran 9,5 al año: tasa medida $tasa');
    expect(tasa, greaterThan(0.2),
        reason: 'sin lesiones no hay riesgo que gestionar: tasa $tasa');
  });

  test('apretar reventado se paga muy por encima de entrenar fresco', () {
    // Medido: 1,5 frente a 2,8 al año. Con 30 años de muestra el ruido se
    // comía el margen y el test salía intermitente.
    final prudente = _lesionesPorAno(65, 30, db, anos: 120);
    final temerario = _lesionesPorAno(65, 90, db, anos: 120);
    expect(temerario, greaterThan(prudente * 1.4),
        reason: 'la fatiga tiene que ser LA causa: prudente $prudente, '
            'temerario $temerario');
  });

  test('la resistencia del cuerpo se nota', () {
    // Con 30 años de muestra el ruido salía por encima de la diferencia.
    final fragil = _lesionesPorAno(45, 45, db, anos: 120);
    final hierro = _lesionesPorAno(85, 45, db, anos: 120);
    expect(hierro, lessThan(fragil),
        reason: 'frágil $fragil vs hierro $hierro');
  });

  test('ningún evento de un avance de descanso puede lesionar', () {
    // Se recorre el catálogo entero por las dos opciones, con varias semillas:
    // si alguien añade un evento físico y olvida marcarlo, esto cae.
    final m = _pro(65, generateDatabase())..descansando = true;
    m.scheduledFight = ScheduledFight(_f(70), 4, 6, 2030, 1000);

    for (int s = 0; s < 400; s++) {
      final ev = buildRandomEvent(m, Random(s));
      for (final opcion in [ev.onOptionA, ev.onOptionB]) {
        m.injuredWeeks = 0;
        m.descansando = false;
        opcion(m);
        m.descansando = true;
        expect(m.injuredWeeks, 0,
            reason: '"${ev.title}" puede lesionar y ha salido descansando');
      }
    }
  });

  test('la mayoría de bajas son molestias de días, no semanas', () {
    // Se lee la baja del mensaje y no de `injuredWeeks`: el avance de la propia
    // sesión ya descuenta uno, y las molestias de un día quedarían sin contar.
    final dias = RegExp(r'(\d+) días');
    int cortas = 0, total = 0;
    for (int c = 0; c < 60; c++) {
      final m = _pro(50, db);
      for (int i = 0; i < 180; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        if (m.injuredWeeks > 0) {
          m.descansarLesionado();
          continue;
        }
        m.fatigue = 40;
        final texto = m.trainSubSkills(['jab']);
        if (texto.startsWith('LESIÓN')) {
          total++;
          if (int.parse(dias.firstMatch(texto)!.group(1)!) <= 4) cortas++;
        }
      }
    }
    expect(total, greaterThan(20), reason: 'muestra insuficiente: $total');
    expect(cortas / total, greaterThan(0.5),
        reason: '$cortas molestias cortas de $total lesiones');
  });
}
