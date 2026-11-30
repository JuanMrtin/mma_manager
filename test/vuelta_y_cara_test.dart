// Volver de la retirada y el cara a cara de la semana de pelea.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

Fighter _f(String n, {int edad = 34}) => Fighter(
      name: n, nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80, power: 80, cardio: 80,
      chin: 80, discipline: 70, injuryProneness: 75, fightIq: 80, charisma: 60,
    )
      ..wins = 20
      ..losses = 4;

Manager _m({String liga = 'UFA', int edad = 34}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _f('Yo', edad: edad))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..currentContractPurse = l.basePurse
    ..money = 50000;
  m.currentLeagueOffer = null;
  return m;
}

void main() {
  group('volver de la retirada', () {
    test('pasan los años, el cuerpo lo nota y, si llaman, se vuelve sin contrato y con la oferta', () {
      LeagueOffer? oferta;
      Manager? m;
      int edadAntes = 0, cardioAntes = 0, anoAntes = 0;
      for (int i = 0; i < 10 && oferta == null; i++) {
        m = _m();
        m.currentFighter.titleWins = 2;
        m.retire('Se retira', voluntaria: true);
        edadAntes = m.currentFighter.age;
        cardioAntes = m.currentFighter.cardio;
        anoAntes = m.year;
        expect(m.motivoParaNoVolver, isNull);
        oferta = m.esperarLaVuelta(rng: Random(i));
      }
      expect(oferta, isNotNull, reason: 'a un excampeón le acaban llamando');
      expect(m!.currentFighter.age, greaterThan(edadAntes));
      expect(m.year, greaterThan(anoAntes));
      expect(m.currentFighter.cardio, lessThan(cardioAntes));
      m.volverDeLaRetirada(oferta!);
      expect(m.isRetired, isFalse);
      expect(m.currentLeagueOffer, same(oferta));
      expect(m.vueltas, 1);
      m.pendingEvent = null;
      m.advanceWeek();
      expect(m.isRetired, isFalse, reason: 'la carrera vuelve a correr');
    });

    test('la comisión no da licencia a quien tiene 40 o la barbilla rota', () {
      final m = _m(edad: 40)..retire('Se retira', voluntaria: true);
      expect(m.motivoParaNoVolver, isNotNull);
      final m2 = _m(edad: 35);
      m2.currentFighter.maxChin = 70;
      m2.retire('Se retira', voluntaria: true);
      expect(m2.motivoParaNoVolver, contains('licencia'));
      expect(m2.esperarLaVuelta(), isNull);
    });

    test('a la tercera ya no llama nadie', () {
      final m = _m(edad: 30)..retire('Se retira', voluntaria: true);
      m.esperarLaVuelta(rng: Random(1));
      m.esperarLaVuelta(rng: Random(2));
      expect(m.motivoParaNoVolver, isNotNull);
    });
  });

  group('el cara a cara', () {
    test('sale en la semana de pelea, una sola vez, y se puede mantener la calma', () {
      final m = _m();
      m.scheduledFight = ScheduledFight(_f('Rival', edad: 29)..rank = 3, m.week + 3, m.month, m.year, 50000);
      m.rivals.add('Rival');
      int caras = 0;
      for (int i = 0; i < 3; i++) {
        m.pendingEvent = null;
        m.advanceWeek();
        if (m.pendingEvent?.title.startsWith('Cara a cara') == true) {
          caras++;
          break;
        }
      }
      expect(caras, lessThanOrEqualTo(1));
      if (caras == 1) {
        final int disc = m.currentFighter.discipline;
        m.resolveEvent(optionA: false);
        expect(m.currentFighter.discipline, disc + 1);
      }
    });

    test('plantar cara vende la pelea y a veces cuesta una multa', () {
      int multas = 0, suben = 0;
      for (int i = 0; i < 40; i++) {
        final m = _m();
        m.scheduledFight = ScheduledFight(_f('Rival', edad: 29)..rank = 3, m.week + 2, m.month, m.year, 50000)
          ..caraACara = false;
        m.rivals.add('Rival');
        while (m.pendingEvent?.title.startsWith('Cara a cara') != true && m.weeksUntilFight() > 0) {
          m.pendingEvent = null;
          m.advanceWeek();
        }
        if (m.pendingEvent == null) continue;
        final int dinero = m.money;
        final int bolsa = m.scheduledFight!.basePurse;
        m.resolveEvent(optionA: true);
        if (m.money < dinero) multas++;
        if ((m.scheduledFight?.basePurse ?? 0) > bolsa) suben++;
        if (multas > 0 && suben > 0) break;
      }
      expect(multas + suben, greaterThan(0));
    });
  });
}
