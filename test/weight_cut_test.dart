// El corte de peso estuvo roto de las dos maneras posibles A LA VEZ:
//
//  · El PREMIO no existía. `fightStatMultiplier` se escribía en cuatro sitios
//    y no lo leía nadie.
//  · El CASTIGO era permanente. Restaba 30 de cardio y 20 de barbilla al stat
//    BASE y no los devolvía nunca. Dos cortes extremos dejaban a un peleador
//    de 70 de cardio en 10 para el resto de su carrera.
//
// Ahora el corte de agua cuesta lo que no se recupera hasta la pelea, y el
// tamaño en la jaula frente al rival da o quita potencia (ver peso_test.dart).
// Estos tests fijan que todo eso solo afecta al combate que viene.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/peso.dart';

const _lw = 'Lightweight (155 lbs)';

Fighter _f() => Fighter(
      name: 'Yo', nickname: '', age: 27,
      weightClass: _lw,
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 80,
      injuryProneness: 75, fightIq: 70, charisma: 65,
    );

Manager _m() {
  final m = Manager(name: 'P', currentFighter: _f())
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..fightsLeftOnContract = 3
    ..currentContractPurse = 1400;
  m.currentLeagueOffer = null;
  return m;
}

Fighter _rival() => Fighter(
      name: 'Rival', nickname: '', age: 27,
      weightClass: _lw,
      striking: 68, grappling: 68, submissions: 66, takedownDefense: 68,
      power: 67, cardio: 69, chin: 68, discipline: 68,
      injuryProneness: 75, fightIq: 68, charisma: 60,
    )..rank = 20;

/// Semana de pelea con [peso] kilos y la pelea hoy.
void _semanaDePelea(Manager m, double peso, Fighter rival) {
  m.currentFighter
    ..currentWeightKg = peso
    ..masaMagraKg = 67
    ..techoMagraKg = 75;
  m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 1400);
}

void _pelear(Manager m, Fighter rival) => m.resolveProfessionalFight(
      opponent: rival, playerWon: true, isDraw: false,
      winMethod: 'DEC', round: 3, finalPurse: 1400,
      originalContractSize: 3,
    );

void main() {
  group('corte de peso', () {
    test('el corte de agua cuesta cardio y barbilla para este combate', () {
      final m = _m();
      final rival = _rival();
      final cardioAntes = m.currentFighter.cardio;
      _semanaDePelea(m, 77.5, rival); // un 8,8% de agua
      final plan = m.planDeCorte(0);
      expect(plan.cardio, greaterThan(0));
      expect(plan.barbilla, greaterThan(0));

      final String r = m.attemptWeightCut(0);
      if (r.startsWith('AL HOSPITAL')) return; // un 1%: sin pelea no hay desgaste
      // Si no das el peso, tu rival puede negarse: tampoco hay pelea.
      if (m.pesaje == null) return;
      final tam = efectoDeTamano(m.pesaje!.jaula - m.pesaje!.rivalJaula, _lw);
      expect(m.currentFighter.cardio, cardioAntes - plan.cardio + tam.cardio);
    });

    test('el desgaste del corte se deshace al terminar el combate', () {
      final m = _m();
      final f = m.currentFighter;
      final rival = _rival();
      final antes = [f.cardio, f.chin, f.power, f.striking];
      _semanaDePelea(m, 76.5, rival);

      m.attemptWeightCut(1);
      expect(m.hasActiveWeightCut, isTrue);
      expect(f.cardio, lessThan(antes[0]), reason: 'durante el combate sí pesa');

      _pelear(m, rival);

      expect(m.hasActiveWeightCut, isFalse);
      expect(m.pesaje, isNull);
      // No se exige igualdad exacta: ganar la pelea reparte experiencia y
      // sube stats por su cuenta. Lo que no puede pasar es acabar POR DEBAJO
      // de como estabas, que es lo que hacía el bug.
      expect(f.cardio, greaterThanOrEqualTo(antes[0]),
          reason: 'el corte era SOLO para ese combate; dejarlo pegado al '
              'stat base terminaba carreras enteras');
      expect(f.chin, greaterThanOrEqualTo(antes[1]));
      expect(f.power, greaterThanOrEqualTo(antes[2]));
      expect(f.striking, greaterThanOrEqualTo(antes[3]));
    });

    test('diez cortes duros no destrozan al peleador', () {
      // Con el bug viejo esto dejaba el cardio en 1.
      final m = _m();
      final f = m.currentFighter;
      final rival = _rival();
      final cardioInicial = f.cardio;

      for (int i = 0; i < 10; i++) {
        _semanaDePelea(m, 77.5, rival);
        m.attemptWeightCut(0);
        _pelear(m, rival);
        m.fightsLeftOnContract = 3; // que no se acabe el contrato
        m.fallosDePeso = 0; // que no lo suban de categoría
        m.injuredWeeks = 0;
      }

      expect(f.cardio, greaterThanOrEqualTo(cardioInicial - 5),
          reason: 'diez cortes seguidos no pueden dejar el cardio por los '
              'suelos para siempre: quedó en ${f.cardio} desde $cardioInicial');
    });

    test('no cortar cuesta bolsa pero da tamaño', () {
      final m = _m();
      final rival = _rival();
      _semanaDePelea(m, 80, rival);
      expect(m.planDeCorte(2).tam.potencia, greaterThan(0),
          reason: 'subes a la jaula siendo el más grande');
      for (int i = 0; i < 40; i++) {
        _semanaDePelea(m, 80, rival);
        m.fallosDePeso = 0;
        m.fallosConLaPromotora.clear(); // sin la memoria de la promotora, que sube la multa
        final int potenciaAntes = m.currentFighter.power;
        m.attemptWeightCut(2);
        if (m.scheduledFight == null) continue; // el rival no quiso pelear
        expect(m.activePursePenalty, 30, reason: 'la liga te multa');
        expect(m.currentFighter.power, greaterThan(potenciaAntes));
        return;
      }
      fail('en cuarenta pesajes ningún rival aceptó');
    });

    test('encadenar dos pesajes no acumula el desgaste', () {
      final m = _m();
      final f = m.currentFighter;
      final rival = _rival();
      final cardioInicial = f.cardio;
      _semanaDePelea(m, 76.5, rival);
      final int coste = m.planDeCorte(0).cardio;

      for (int i = 0; i < 2; i++) {
        m.attemptWeightCut(0);
        final p = m.pesaje;
        if (p == null) continue;
        final tam = efectoDeTamano(p.jaula - p.rivalJaula, _lw);
        expect(f.cardio, cardioInicial - coste + tam.cardio,
            reason: 'repetir el pesaje sin pelear no puede apilar penalizaciones');
      }
      expect(f.cardio, lessThan(cardioInicial + 4));
    });
  });
}
