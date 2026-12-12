// Las lesiones crónicas eran DECORATIVAS: se creaban, se guardaban y se
// pintaban en el perfil ("Grave: rodilla"), y no afectaban absolutamente a
// nada. `flaredWeeks` estaba en el modelo desde el principio sin que lo
// leyera nadie.
//
// Ahora un cuerpo roto se nota donde se tiene que notar: entrenas peor, te
// lesionas más y recaes. Estos tests fijan las tres cosas.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';

Fighter _f() => Fighter(
      name: 'Yo', nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: 65, grappling: 65, submissions: 63, takedownDefense: 65,
      power: 64, cardio: 66, chin: 65, discipline: 70,
      injuryProneness: 75, fightIq: 68, charisma: 60,
    );

Manager _m({List<ChronicInjury> cronicas = const []}) {
  final m = Manager(name: 'P', currentFighter: _f())
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true;
  m.currentLeagueOffer = null;
  m.currentFighter.initSubSkills();
  for (final c in cronicas) {
    m.currentFighter.chronicInjuries.add(c);
  }
  return m;
}

void main() {
  group('lesiones crónicas', () {
    test('la carga suma según la gravedad', () {
      final f = _f();
      expect(f.chronicBurden, 0, reason: 'un cuerpo sano no arrastra nada');

      f.chronicInjuries.add(
          ChronicInjury(InjuryLocation.rodilla, InjurySeverity.leve));
      expect(f.chronicBurden, 1);

      f.chronicInjuries.add(
          ChronicInjury(InjuryLocation.mano, InjurySeverity.grave));
      expect(f.chronicBurden, 4, reason: 'leve 1 + grave 3');
    });

    test('un cuerpo roto entrena peor que uno sano', () {
      // Mismo peleador, mismas habilidades, misma cantidad de sesiones.
      // Lo único que cambia son las crónicas.
      int subidasSano = 0;
      int subidasRoto = 0;

      for (int r = 0; r < 60; r++) {
        final sano = _m();
        final roto = _m(cronicas: [
          ChronicInjury(InjuryLocation.rodilla, InjurySeverity.grave),
          ChronicInjury(InjuryLocation.hombro, InjurySeverity.grave),
          ChronicInjury(InjuryLocation.espalda, InjurySeverity.grave),
        ]);
        expect(roto.currentFighter.chronicBurden, 9);

        for (final m in [sano, roto]) {
          final antes = m.currentFighter.subSkills['jab'] ?? 0;
          for (int i = 0; i < 12; i++) {
            m.pendingEvent = null;
            if (m.injuredWeeks == 0) m.trainSubSkills(['jab']);
            m.advanceWeek();
          }
          final delta = (m.currentFighter.subSkills['jab'] ?? 0) - antes;
          if (identical(m, sano)) {
            subidasSano += delta;
          } else {
            subidasRoto += delta;
          }
        }
      }

      expect(subidasRoto, lessThan(subidasSano),
          reason: 'arrastrar tres lesiones graves tiene que costar '
              'rendimiento: sano $subidasSano vs roto $subidasRoto');
    });

    test('las crónicas recaen al entrenar y cuestan días de parón', () {
      int carrerasConRecaida = 0;

      for (int r = 0; r < 60; r++) {
        final m = _m(cronicas: [
          ChronicInjury(InjuryLocation.rodilla, InjurySeverity.grave),
        ]);
        m.currentGym = starterGym;
        bool recayo = false;
        for (int i = 0; i < 300; i++) {
          m.pendingEvent = null;
          m.fatigue = 30;
          if (m.injuredWeeks > 0) {
            m.descansarLesionado();
            continue;
          }
          final texto = m.trainSubSkills(['jab']);
          if (texto.startsWith('RECAÍDA')) recayo = true;
        }
        if (recayo) carrerasConRecaida++;
      }

      expect(carrerasConRecaida, greaterThan(10),
          reason: 'una rodilla grave tiene que volver a dar la lata alguna '
              'vez en año y medio; si no, `flaredWeeks` sigue muerto');
      expect(carrerasConRecaida, lessThan(60),
          reason: 'pero no puede ser una baja permanente disfrazada');
    });

    test('descansando no se recae nunca, por muy roto que estés', () {
      for (int r = 0; r < 30; r++) {
        final m = _m(cronicas: [
          ChronicInjury(InjuryLocation.rodilla, InjurySeverity.grave),
          ChronicInjury(InjuryLocation.hombro, InjurySeverity.grave),
          ChronicInjury(InjuryLocation.espalda, InjurySeverity.grave),
        ]);
        m.fatigue = 95;
        for (int i = 0; i < 40; i++) {
          m.pendingEvent = null;
          final antes = m.injuredWeeks;
          m.restFighter();
          expect(m.injuredWeeks, lessThanOrEqualTo(antes),
              reason: 'quien descansa no se lesiona: eso es lo que reportó '
                  'el jugador, y salía de tirar el dado en cada avance');
        }
      }
    });

    test('sin crónicas no hay recaídas', () {
      for (int r = 0; r < 20; r++) {
        final m = _m();
        for (int i = 0; i < 40; i++) {
          m.pendingEvent = null;
          final antes = m.injuredWeeks;
          m.advanceWeek();
          expect(m.injuredWeeks, lessThanOrEqualTo(antes),
              reason: 'avanzar el calendario no puede lesionar solo');
        }
      }
    });
  });
}
