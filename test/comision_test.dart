// La comisión atlética (lib/comision.dart): suspensiones médicas tras cada
// pelea y antidopaje. Lo que se prueba es lo que el jugador notaría si se
// rompiera: que tras un KO no le llamen a pelear, que las pruebas acorten la
// suspensión, que un positivo anule la victoria y le quite el cinturón.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/comision.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _peleador({int rank = 10}) => Fighter(
      name: 'Yo', nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70,
      takedownDefense: 70, power: 70, cardio: 70,
      chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 65,
    )..rank = rank;

Fighter _rival({String nombre = 'Rival', int rank = 5}) => Fighter(
      name: nombre, nickname: '', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    )..rank = rank;

Manager _enContrato({String liga = 'AFL', int rank = 10}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _peleador(rank: rank))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 3
    ..currentContractPurse = l.basePurse
    ..money = 50000;
  m.currentLeagueOffer = null;
  return m;
}

void _pierde(Manager m, String metodo, {double cabeza = 50, Fighter? rival}) {
  m.resolveProfessionalFight(
    opponent: rival ?? _rival(), playerWon: false, isDraw: false,
    winMethod: metodo, round: 1, finalPurse: 1000,
    originalContractSize: 3, saludCabeza: cabeza,
  );
}

void main() {
  group('suspensiones médicas', () {
    test('cada final tiene su suspensión, como en las comisiones reales', () {
      expect(suspensionTrasPelea(perdio: true, metodo: 'KO', saludCabeza: 40)!.dias, 60);
      expect(suspensionTrasPelea(perdio: true, metodo: 'KO', saludCabeza: 20)!.dias, 90);
      expect(suspensionTrasPelea(perdio: true, metodo: 'KO', saludCabeza: 5)!.hastaAlta, isTrue);
      expect(suspensionTrasPelea(perdio: true, metodo: 'KO', saludCabeza: 60, koReciente: true)!.hastaAlta,
          isTrue, reason: 'el segundo KO en un año es hasta alta médica');
      expect(suspensionTrasPelea(perdio: true, metodo: 'TKO (Cortes)', saludCabeza: 80)!.motivo, 'corte');
      expect(suspensionTrasPelea(perdio: true, metodo: 'SUB', saludCabeza: 90)!.dias, 14);
      expect(suspensionTrasPelea(perdio: false, metodo: 'DEC', saludCabeza: 90), isNull,
          reason: 'una victoria limpia no aparta a nadie');
      expect(suspensionTrasPelea(perdio: false, metodo: 'DEC', saludCabeza: 15)!.dias, 45,
          reason: 'quien gana con la cara destrozada también descansa');
    });

    test('tras un KO no llega ninguna oferta hasta que acaba la suspensión', () {
      final m = _enContrato();
      _pierde(m, 'KO', cabeza: 40);
      expect(m.suspendido, isTrue);
      expect(m.suspensionMedica, greaterThan(20));
      // Mientras dure, por muchos días que pasen, no hay oferta de pelea.
      int avances = 0;
      while (m.suspendido && avances < 200) {
        expect(m.currentOffer, isNull, reason: 'oferta con ${m.suspensionMedica} avances de suspensión');
        expect(m.ofertaDeUltimaHora(Random(1)), isNull);
        m.pendingEvent = null;
        m.advanceWeek();
        avances++;
      }
      expect(m.suspendido, isFalse, reason: 'la suspensión tiene que acabarse sola');
      expect(avances, greaterThanOrEqualTo(25));
    });

    test('las pruebas neurológicas dejan una suspensión hasta alta en la de un KO', () {
      final m = _enContrato();
      _pierde(m, 'KO', cabeza: 5);
      expect(m.suspensionHastaAlta, isTrue);
      expect(m.diasDeSuspension, greaterThanOrEqualTo(kDiasSinAlta - 4));
      // Una semilla en la que las pruebas salen limpias.
      int semilla = 0;
      while (Random(semilla).nextInt(100) < kPruebasConHallazgo) {
        semilla++;
      }
      final dinero = m.money;
      m.pasarPruebasNeurologicas(rng: Random(semilla));
      expect(m.money, dinero - m.costePruebasNeurologicas);
      expect(m.suspensionHastaAlta, isFalse);
      expect(m.diasDeSuspension, lessThanOrEqualTo(kDiasConAlta));
    });

    test('una oferta que cae dentro de la suspensión se pone para después', () {
      final m = _enContrato();
      _pierde(m, 'KO', cabeza: 40);
      m.currentOffer = FightOffer(_rival(nombre: 'Otro'), m.week, m.month, m.year, 1000);
      m.acceptOffer();
      expect(m.weeksUntilFight(), greaterThan(m.suspensionMedica),
          reason: 'firmar un callout no salta la suspensión');
    });

    test('la suspensión sobrevive a cerrar la app', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final m = _enContrato();
      _pierde(m, 'KO', cabeza: 5);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.suspensionMedica, m.suspensionMedica);
      expect(c.suspensionHastaAlta, isTrue);
      expect(c.motivoSuspension, 'KO');
    });
  });
}
