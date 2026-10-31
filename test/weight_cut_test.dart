// El corte de peso estaba roto de las dos maneras posibles A LA VEZ:
//
//  · El PREMIO no existía. `fightStatMultiplier` se escribía en cuatro sitios
//    y no lo leía nadie. El +15% del corte extremo ("eres un monstruo gigante
//    para esta división") no hacía absolutamente nada.
//  · El CASTIGO era permanente. Restaba 30 de cardio y 20 de barbilla al stat
//    BASE y no los devolvía nunca. Dos cortes extremos dejaban a un peleador
//    de 70 de cardio en 10 para el resto de su carrera.
//
// Era un menú donde las tres opciones eran castigo puro y una podía terminar
// la carrera sin avisar. Estos tests fijan que el corte solo afecta al
// combate que viene.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Fighter _f() => Fighter(
      name: 'Yo', nickname: '', age: 27,
      weightClass: 'Lightweight (155 lbs)',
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
      weightClass: 'Lightweight (155 lbs)',
      striking: 68, grappling: 68, submissions: 66, takedownDefense: 68,
      power: 67, cardio: 69, chin: 68, discipline: 68,
      injuryProneness: 75, fightIq: 68, charisma: 60,
    )..rank = 20;

void main() {
  group('corte de peso', () {
    test('el corte extremo da ventaja de verdad, no solo texto', () {
      final m = _m();
      final potenciaAntes = m.currentFighter.power;
      final golpeoAntes = m.currentFighter.striking;

      m.attemptWeightCut(1);

      expect(m.currentFighter.power, greaterThan(potenciaAntes),
          reason: 'el corte extremo prometía "eres un monstruo para esta '
              'división" y no daba nada: ahora tiene que pegar más');
      expect(m.currentFighter.striking, greaterThan(golpeoAntes));
    });

    test('el corte extremo cuesta cardio y barbilla', () {
      final m = _m();
      final cardioAntes = m.currentFighter.cardio;
      final barbillaAntes = m.currentFighter.chin;

      m.attemptWeightCut(1);

      expect(m.currentFighter.cardio, lessThan(cardioAntes));
      expect(m.currentFighter.chin, lessThan(barbillaAntes));
    });

    test('el desgaste del corte se deshace al terminar el combate', () {
      final m = _m();
      final f = m.currentFighter;
      final antes = [f.cardio, f.chin, f.power, f.striking];

      m.attemptWeightCut(1);
      expect(m.hasActiveWeightCut, isTrue);
      expect(f.cardio, lessThan(antes[0]), reason: 'durante el combate sí pesa');

      m.resolveProfessionalFight(
        opponent: _rival(), playerWon: true, isDraw: false,
        winMethod: 'KO', round: 2, finalPurse: 1400,
        originalContractSize: 3,
      );

      expect(m.hasActiveWeightCut, isFalse);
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

    test('diez cortes extremos no destrozan al peleador', () {
      // Con el bug viejo esto dejaba el cardio en 1.
      final m = _m();
      final f = m.currentFighter;
      final cardioInicial = f.cardio;

      for (int i = 0; i < 10; i++) {
        m.attemptWeightCut(1);
        m.resolveProfessionalFight(
          opponent: _rival(), playerWon: true, isDraw: false,
          winMethod: 'DEC', round: 3, finalPurse: 1400,
          originalContractSize: 3,
        );
        m.fightsLeftOnContract = 3; // que no se acabe el contrato
      }

      expect(f.cardio, greaterThanOrEqualTo(cardioInicial - 5),
          reason: 'diez cortes seguidos no pueden dejar el cardio por los '
              'suelos para siempre: quedó en ${f.cardio} desde $cardioInicial');
    });

    test('no cortar peso cuesta bolsa pero da ventaja física', () {
      final m = _m();
      final potenciaAntes = m.currentFighter.power;

      m.attemptWeightCut(2);

      expect(m.activePursePenalty, 30, reason: 'la liga te multa');
      expect(m.currentFighter.power, greaterThan(potenciaAntes),
          reason: 'subes siendo el más grande de la jaula');
    });

    test('encadenar dos pesajes no acumula el desgaste', () {
      final m = _m();
      final f = m.currentFighter;
      final cardioInicial = f.cardio;

      m.attemptWeightCut(1);
      final trasUno = f.cardio;
      m.attemptWeightCut(1);

      expect(f.cardio, trasUno,
          reason: 'repetir el pesaje sin pelear no puede apilar penalizaciones');
      expect(f.cardio, lessThan(cardioInicial));
    });
  });
}
