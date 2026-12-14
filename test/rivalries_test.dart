// Las rivalidades estaban a medio conectar: se creaban, se contaban y subían
// el rating de prensa, pero `rivalMatchPurseBonus` —el +15% del rematch y el
// +25% de la trilogía— **no lo llamaba nadie**. La promotora prometía pagar
// más por la revancha y pagaba exactamente lo mismo.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Fighter _f(String nombre) => Fighter(
      name: nombre, nickname: '', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70,
      power: 69, cardio: 71, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 65,
    );

Manager _m() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..fightsLeftOnContract = 5
    // Una bolsa de la AFL de verdad: con 10.000 (doce veces su base) la
    // revancha chocaba con el techo de la liga y no podía pagar más.
    ..currentContractPurse = 1000;
  m.currentLeagueOffer = null;
  return m;
}

void main() {
  group('rivalidades', () {
    test('perder contra alguien crea rivalidad', () {
      final m = _m();
      final rival = _f('El Otro');

      m.checkAndAddRival(rival, false);

      expect(m.rivals, contains('El Otro'),
          reason: 'quien te gana se convierte en cuenta pendiente');
    });

    test('ganar limpio a un desconocido no crea rivalidad', () {
      final m = _m();
      m.checkAndAddRival(_f('Un Cualquiera'), true);
      expect(m.rivals, isEmpty);
    });

    test('el rematch y la trilogía pagan más', () {
      final m = _m();
      final rival = _f('El Otro');
      m.checkAndAddRival(rival, false);

      expect(m.rivalMatchPurseBonus(rival), 0,
          reason: 'la primera revancha todavía no lleva bonus');

      m.recordRivalryFight(rival);
      expect(m.rivalMatchPurseBonus(rival), 15,
          reason: 'el rematch se vende solo: +15%');

      m.recordRivalryFight(rival);
      expect(m.rivalMatchPurseBonus(rival), 25,
          reason: 'la trilogía es un evento: +25%');
    });

    test('quien no es rival no cobra bonus', () {
      final m = _m();
      expect(m.rivalMatchPurseBonus(_f('Desconocido')), 0);
    });

    test('el bonus llega de verdad a la bolsa de la oferta', () {
      // Este es el test que faltaba: antes el bonus se calculaba bien y
      // luego no lo aplicaba nadie.
      int conBonus = 0;
      int sinBonus = 0;

      for (int r = 0; r < 40; r++) {
        final limpio = _m();
        final rencoroso = _m();

        // Al rencoroso le hacemos rival a TODA la base, para que le toque
        // quien le toque cuente como revancha.
        for (final f in generateDatabase()) {
          rencoroso.rivals.add(f.name);
          rencoroso.rivalryFights[f.name] = 2; // trilogía: +25%
        }

        for (final m in [limpio, rencoroso]) {
          int g = 0;
          while (m.currentOffer == null && g < 120) {
            m.pendingEvent = null;
            m.advanceWeek();
            g++;
          }
          final purse = m.currentOffer?.purse ?? 0;
          if (identical(m, limpio)) {
            sinBonus += purse;
          } else {
            conBonus += purse;
          }
        }
      }

      expect(conBonus, greaterThan(sinBonus),
          reason: 'una cartelera de revanchas tiene que pagar más que una de '
              'desconocidos: con rivalidad $conBonus vs sin ella $sinBonus');
    });
  });
}
