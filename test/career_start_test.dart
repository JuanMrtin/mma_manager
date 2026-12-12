// Regresión del arranque de carrera: IMMAF, AFL, ofertas y torneo K.O.T.S.
//
// Cuatro fallos que cubren estos tests:
//  1. Al numerar los rankings de AFL para quitar duplicados, sus peleadores
//     dejaron de tener rank=99 y el emparejamiento pasó a la rama de "liga con
//     ranking real": el debutante se cruzaba con el top de la liga.
//  2. Un peleador con más derrotas que victorias y sin liga (agente libre) no
//     recibía NINGUNA oferta jamás, porque se comparaba contra prestigio 0.
//  3. Lesionarse durante el IMMAF te eliminaba del torneo sin remedio.
//  4. Al ganar la semifinal del K.O.T.S. se borraba la final recién programada.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Fighter _novato() => Fighter(
      name: 'Novato', nickname: 'El Test', age: 21,
      weightClass: 'Lightweight (155 lbs)',
      striking: 63, grappling: 63, submissions: 63, takedownDefense: 63,
      power: 63, cardio: 63, chin: 63, discipline: 65,
      injuryProneness: 70, fightIq: 63, charisma: 60,
    );

Manager _mgr() =>
    Manager(name: 'P', currentFighter: _novato())
      ..initGlobalFighters(generateDatabase());

int _media(Fighter f) =>
    ((f.striking + f.grappling + f.cardio + f.power + f.chin) / 5).round();

void main() {
  group('arranque de carrera', () {
    test('el rival de debut en AFL no supera al jugador', () {
      final afl = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
      final niveles = <int>[];
      for (int i = 0; i < 25; i++) {
        final m = _mgr()
          ..isProfessional = true
          ..currentLeague = afl
          ..fightsLeftOnContract = 3
          ..currentContractPurse = 800;
        int guard = 0;
        while (m.currentOffer == null && guard < 200) {
          m.pendingEvent = null;
          m.advanceWeek();
          guard++;
        }
        if (m.currentOffer != null) niveles.add(_media(m.currentOffer!.opponent));
      }
      expect(niveles, isNotEmpty, reason: 'la AFL debe ofrecer peleas');
      final media = niveles.reduce((a, b) => a + b) / niveles.length;
      expect(media, lessThan(64.0),
          reason: 'el debut en la liga de entrada no puede emparejarte con '
              'rivales por encima de tu nivel (jugador = 63)');
    });

    test('con récord negativo y sin liga sigue habiendo ofertas', () {
      final m = _mgr()
        ..isProfessional = true
        ..firstLeagueOfferSent = true
        ..currentLeague = null;
      m.currentFighter
        ..wins = 0
        ..losses = 2;
      int guard = 0;
      while (m.currentLeagueOffer == null && guard < 400) {
        m.pendingEvent = null;
        m.advanceWeek();
        guard++;
      }
      expect(m.currentLeagueOffer, isNotNull,
          reason: 'perder el debut no puede dejar la carrera muerta sin que '
              'ninguna promotora vuelva a llamarte nunca');
    });

    test('no hay lesiones mientras se disputa el IMMAF', () {
      final m = _mgr(); // arranca amateur
      expect(m.isProfessional, isFalse);
      int lesiones = 0;
      for (int i = 0; i < 400; i++) {
        m.fatigue = 90; // fatiga extrema: el peor caso posible
        m.injuredWeeks = 0;
        if (m.trainSubSkills([kJab, kCruzado]).contains('LESION')) lesiones++;
      }
      expect(lesiones, 0,
          reason: 'una lesión en el IMMAF te elimina del torneo sin que puedas '
              'hacer nada; el arranque no puede depender de eso');
    });

    test('ganar la semifinal del KOTS programa la gran final', () {
      final m = _mgr()..isProfessional = true;
      m.kotsRound = 0;
      m.scheduledFight = ScheduledFight(_novato(), 5, 5, 2030, 0, isKotsFight: true);
      m.resolveKotsFight(true, 'KO');
      expect(m.kotsRound, 1, reason: 'tras ganar la semifinal toca la final');
      expect(m.scheduledFight, isNotNull,
          reason: 'la gran final tiene que quedar programada');
      expect(m.scheduledFight!.isKotsFight, isTrue);
    });

    test('perder la semifinal del KOTS cierra el torneo', () {
      final m = _mgr()..isProfessional = true;
      m.kotsRound = 0;
      m.scheduledFight = ScheduledFight(_novato(), 5, 5, 2030, 0, isKotsFight: true);
      m.resolveKotsFight(false, 'DEC');
      expect(m.kotsRound, -1);
      expect(m.scheduledFight, isNull);
    });
  });
}
