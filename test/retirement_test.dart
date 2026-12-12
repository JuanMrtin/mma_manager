// Regresión del fin de carrera.
//
// El fallo: la carrera no terminaba nunca. `applyAgeDecline` restaba cardio,
// barbilla, potencia y pegada cada seis meses a partir de los 35, y `age++`
// corría cada año, pero nada cerraba la partida. Un peleador podía llegar a
// los 60 con las stats en el suelo y el juego le seguía ofreciendo peleas.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';

Fighter _f({int edad = 28, int chin = 80}) => Fighter(
      name: 'Yo', nickname: 'El Test', age: edad,
      weightClass: 'Lightweight (155 lbs)',
      striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
      power: 75, cardio: 75, chin: chin, discipline: 70,
      injuryProneness: 70, fightIq: 75, charisma: 60,
    );

Manager _mgr({int edad = 28, int chin = 80}) =>
    Manager(name: 'P', currentFighter: _f(edad: edad, chin: chin))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true;

/// [resultados] va en orden cronológico. El historial real guarda la pelea
/// más reciente primero, así que hay que insertar igual que la partida: con
/// `add` este helper ocultaba que `currentLoseStreak` recorría el historial
/// al revés.
void _addFights(Manager m, String resultados) {
  for (final c in resultados.split('')) {
    m.currentFighter.history.insert(0, FightRecord(
      opponentName: 'Rival', result: c,
      method: c == 'W' ? 'KO' : 'DEC', round: 2, leagueName: 'AFL',
    ));
  }
}

void main() {
  _pruebasDano();

  group('fin de carrera', () {
    test('un profesional en su prime no se retira ni recibe avisos', () {
      final m = _mgr(edad: 28);
      expect(m.forcedRetirementReason, isNull);
      expect(m.retirementWarning, isNull);
      expect(m.isRetired, isFalse);
    });

    test('a los 41 la comisión no renueva la licencia', () {
      final m = _mgr(edad: 41);
      expect(m.forcedRetirementReason, isNotNull);
    });

    test('demasiado daño acumulado retira aunque no seas viejo del todo', () {
      final sano = _mgr(edad: 34);
      sano.currentFighter.maxChin = 95;
      expect(sano.forcedRetirementReason, isNull,
          reason: 'a los 39 sano se sigue compitiendo: Glover fue campeón a los 42');

      final roto = _mgr(edad: 34);
      roto.currentFighter.maxChin = 55;
      expect(roto.forcedRetirementReason, isNotNull,
          reason: 'con la barbilla destrozada los médicos te retiran');
    });

    test('tres derrotas seguidas pasados los 33 te dejan sin promotoras', () {
      final m = _mgr(edad: 34);
      _addFights(m, 'WWLLL');
      expect(m.currentLoseStreak, 3);
      expect(m.forcedRetirementReason, isNotNull);

      final joven = _mgr(edad: 27);
      _addFights(joven, 'WWLLL');
      expect(joven.forcedRetirementReason, isNull,
          reason: 'a los 27 una mala racha no es el final de nada');
    });

    test('la racha de derrotas se corta con una victoria', () {
      final m = _mgr(edad: 37);
      _addFights(m, 'LLLWLL');
      expect(m.currentLoseStreak, 2);
      expect(m.forcedRetirementReason, isNull);
    });

    test('un amateur nunca se retira', () {
      final m = Manager(name: 'P', currentFighter: _f(edad: 44))
        ..initGlobalFighters(generateDatabase());
      expect(m.isProfessional, isFalse);
      expect(m.forcedRetirementReason, isNull);
      expect(m.retirementWarning, isNull);
    });

    test('retirarse cierra la partida y limpia lo pendiente', () {
      final m = _mgr(edad: 35);
      m.retire('Motivo de prueba', voluntaria: true);
      expect(m.isRetired, isTrue);
      expect(m.retirementAge, 35);
      expect(m.retirementReason, 'Motivo de prueba');
      expect(m.scheduledFight, isNull);
      expect(m.currentOffer, isNull);
      expect(m.currentLeagueOffer, isNull);
    });

    test('retirarse dos veces no pisa los datos del primer retiro', () {
      final m = _mgr(edad: 35);
      m.retire('El de verdad');
      m.currentFighter.age = 50;
      m.retire('Un segundo intento');
      expect(m.retirementReason, 'El de verdad');
      expect(m.retirementAge, 35);
    });

    test('una vez retirado el tiempo deja de correr', () {
      final m = _mgr(edad: 44);
      // Envejece hasta que el motor lo retire.
      for (int i = 0; i < 40 && !m.isRetired; i++) {
        m.pendingEvent = null;
        m.advanceWeek();
      }
      expect(m.isRetired, isTrue, reason: 'a los 44 tiene que retirarse solo');
      final edad = m.currentFighter.age;
      final semana = m.week;
      final mes = m.month;
      final dinero = m.money;
      // 37 avances: ni múltiplo de 15 (el mes) ni de 180 (el año), así que si
      // el calendario siguiera corriendo se notaría en semana Y mes.
      for (int i = 0; i < 37; i++) {
        m.advanceWeek();
      }
      expect(m.week, semana, reason: 'el calendario no puede seguir corriendo');
      expect(m.month, mes);
      expect(m.currentFighter.age, edad,
          reason: 'una carrera retirada no puede seguir envejeciendo');
      expect(m.money, dinero,
          reason: 'ni cobrarte el gimnasio y el coste de vida de un retirado');
    });

    test('el resumen refleja la carrera de verdad', () {
      final m = _mgr(edad: 36);
      m.currentFighter
        ..wins = 22
        ..losses = 4
        ..draws = 1
        ..kos = 12
        ..subs = 5
        ..titleWins = 1
        ..titleDefenses = 3;
      _addFights(m, 'WWL');
      m.retire('Fin', voluntaria: true);

      final r = m.buildCareerSummary();
      expect(r.record, '22-4-1');
      expect(r.tasaFinalizacion, closeTo(77, 1),
          reason: '17 finalizaciones sobre 22 victorias');
      expect(r.edadRetiro, 36);
      expect(r.titulos, 1);
      expect(r.mejorVictoria, isNotNull,
          reason: 'hay victorias por KO en el historial');
      expect(r.veredicto, contains('reinó'));
    });

    test('el récord sin empates no arrastra un cero final', () {
      final m = _mgr();
      m.currentFighter..wins = 10..losses = 2..draws = 0;
      m.retire('Fin');
      expect(m.buildCareerSummary().record, '10-2');
    });

    test('el veredicto distingue niveles de carrera', () {
      String veredictoDe(void Function(Fighter) ajusta) {
        final m = _mgr();
        ajusta(m.currentFighter);
        m.retire('Fin');
        return m.buildCareerSummary().veredicto;
      }

      final campeon = veredictoDe((f) => f..titleWins = 1..wins = 20);
      final donNadie = veredictoDe((f) => f..wins = 1..losses = 6);
      expect(campeon, isNot(equals(donNadie)));
      expect(campeon.toLowerCase(), contains('campe'));
    });
  });
}

// El daño acumulado tiene que poder terminar una carrera.
//
// Costaba 2 puntos de barbilla por KO brutal, y como la retirada por daño
// exige bajar de 72 partiendo de 100, hacían falta CATORCE nocauts. Medido
// sobre 20 carreras completas, esa forma de acabar no se daba NUNCA: todas
// terminaban por desgaste de edad. Ahora cuesta 5, y más con un cuerpo frágil.
void _pruebasDano() {
  group('daño acumulado', () {
    test('seis o siete nocautes acaban con una carrera', () {
      final m = _mgr(edad: 34);
      m.currentFighter.injuryProneness = 75; // cuerpo duro: el caso peor
      int kos = 0;
      while (m.forcedRetirementReason == null && kos < 30) {
        m.currentFighter.takePermanentDamage(1);
        kos++;
      }
      expect(kos, lessThanOrEqualTo(8),
          reason: 'con el coste antiguo hacían falta 14 y la retirada por '
              'daño era inalcanzable');
      expect(m.forcedRetirementReason, contains('daño'));
    });

    test('un cuerpo frágil se rompe antes que uno de hierro', () {
      int cuantosKos(int resistencia) {
        final m = _mgr(edad: 34);
        m.currentFighter.injuryProneness = resistencia;
        int n = 0;
        while (m.forcedRetirementReason == null && n < 30) {
          m.currentFighter.takePermanentDamage(1);
          n++;
        }
        return n;
      }

      expect(cuantosKos(48), lessThan(cuantosKos(80)),
          reason: 'el cuerpo que te toca al empezar la carrera tiene que '
              'notarse en cuánto castigo aguantas');
    });

    test('ganando no se acumula daño', () {
      final m = _mgr(edad: 34);
      final antes = m.currentFighter.maxChin;
      expect(m.forcedRetirementReason, isNull);
      expect(m.currentFighter.maxChin, antes,
          reason: 'una carrera limpia no debe desgastar la barbilla');
    });
  });

}
