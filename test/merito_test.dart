// Aviso del jugador: "si llego siendo campeón de otra compañía muy fuerte,
// tengo mucha media o lo merezco, al llegar a la UFA puedo pelear directamente
// con un top 15; he llegado con 21-0 y campeón de WOW y Cage Warlords, ahí
// merezco más". Y: "cuando entre en una liga como WOW que no me ponga con dos
// unrankeds; depende, incluso con un 10 o un 7 del ranking; en la UFC es más
// difícil, pero si vengo de campeón de la PFL tengo que entrar bien".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/merito.dart';

League liga(String a) => availableLeagues.firstWhere((l) => l.acronym == a);

Fighter peleador({int nivel = 60, int edad = 28, int techo = 84}) => Fighter(
      name: 'Yo', nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel, power: nivel,
      cardio: nivel, chin: nivel, discipline: 70, injuryProneness: 80, fightIq: nivel, charisma: 60,
    )..potentialCap = techo;

/// [victorias] ganadas (las últimas, por el título en [cinturones]) y [derrotas].
void recordDe(Fighter f, int victorias, int derrotas, {List<String> cinturones = const []}) {
  for (int i = 0; i < derrotas; i++) {
    f.history.add(FightRecord(opponentName: 'D$i', result: 'L', method: 'DEC', round: 3, leagueName: liga('AFL').name));
  }
  for (int i = 0; i < victorias; i++) {
    final int c = i - (victorias - cinturones.length);
    f.history.insert(0, FightRecord(
      opponentName: 'V$i', result: 'W', method: 'KO', round: 1,
      leagueName: c >= 0 ? liga(cinturones[c]).name : liga('AFL').name,
      porTitulo: c >= 0,
    ));
  }
  f.wins = victorias;
  f.losses = derrotas;
}

Manager firmaCon(Fighter f, String acronimo) {
  final m = Manager(name: 'P', currentFighter: f)..initGlobalFighters(generateDatabase());
  m.isProfessional = true;
  m.currentLeagueOffer = LeagueOffer(liga(acronimo), 3, liga(acronimo).basePurse);
  m.acceptLeagueOffer();
  return m;
}

void main() {
  group('la cuenta', () {
    MeritoDeLlegada cuenta({
      Map<String, int> cinturones = const {},
      int v = 10, int d = 3, double nivel = 60, int edad = 28, int techo = 80,
      int destino = 100, bool ufa = true,
    }) =>
        meritoDeLlegada(
          prestigioDestino: destino, esLaUfa: ufa, cinturones: cinturones, victorias: v, derrotas: d,
          nivel: nivel, nivelTop5: 80, nivelTop15: 74, edad: edad, techo: techo,
        );

    test('el del aviso, 21-0 con dos cinturones, debuta en la UFA contra un top 15', () {
      final m = cuenta(cinturones: {'Cage Warlords': 62, 'Way of Warlords FC': 12}, v: 21, d: 0, nivel: 75);
      expect(m.credito, greaterThanOrEqualTo(4), reason: '${m.motivos}');
    });

    test('el campeón de la PFC entra en la UFA mejor que nadie', () {
      final pfc = cuenta(cinturones: {'Pro Fighters Championship': 88}, v: 16, d: 2, nivel: 76);
      final cwl = cuenta(cinturones: {'Cage Warlords': 62}, v: 16, d: 2, nivel: 76);
      expect(pfc.credito, 6);
      expect(pfc.credito, greaterThan(cwl.credito));
    });

    test('quien no trae nada empieza desde abajo', () {
      expect(cuenta().credito, 0);
      expect(cuenta(destino: 12, ufa: false).credito, 0);
    });

    test('en la WOW, el talento solo te salta a los flojos: rivales del 7 al 12', () {
      final m = cuenta(destino: 12, ufa: false, v: 3, d: 0, nivel: 82);
      expect(m.credito, 2);
      // El mismo talento no basta en la UFA.
      expect(cuenta(v: 3, d: 0, nivel: 82).credito, 0);
    });

    test('el techo pesa en los jóvenes, no en los veteranos', () {
      expect(cuenta(destino: 12, ufa: false, v: 3, d: 0, nivel: 70, edad: 21, techo: 90).credito, 1);
      expect(cuenta(destino: 12, ufa: false, v: 3, d: 0, nivel: 70, edad: 31, techo: 90).credito, 0);
    });
  });

  group('en el juego', () {
    test('21-0 y campeón de WOW y Cage Warlords: en la UFA, primer rival clasificado', () {
      final yo = peleador(nivel: 78);
      recordDe(yo, 21, 0, cinturones: ['WOW', 'CWL']);
      final m = firmaCon(yo, 'UFA');
      expect(m.currentFighter.rank, 99, reason: 'a la UFC se entra sin ranking');
      expect(m.creditoDeLlegada, greaterThanOrEqualTo(4));
      final rng = Random(1);
      for (int i = 0; i < 20; i++) {
        final r = m.rivalComoEnUnaOferta(rng);
        expect(r.rank, inInclusiveRange(1, 15), reason: '${r.name} #${r.rank}');
        expect(r.rank, greaterThanOrEqualTo(7), reason: 'nunca un aspirante al título de entrada');
      }
    });

    test('un novato del montón en la UFA sigue empezando contra gente sin ranking', () {
      final yo = peleador(nivel: 62);
      recordDe(yo, 8, 2);
      final m = firmaCon(yo, 'UFA');
      expect(m.creditoDeLlegada, 0);
      final rng = Random(2);
      for (int i = 0; i < 10; i++) {
        expect(m.rivalComoEnUnaOferta(rng).rank, 99);
      }
    });

    test('quien llega con cartel y pierde vuelve a la cola', () {
      final yo = peleador(nivel: 78);
      recordDe(yo, 21, 0, cinturones: ['WOW', 'CWL']);
      final m = firmaCon(yo, 'UFA');
      final int antes = m.creditoDeLlegada;
      yo.history.insert(0, FightRecord(opponentName: 'Z', result: 'L', method: 'KO', round: 1, leagueName: liga('UFA').name));
      yo.history.insert(0, FightRecord(opponentName: 'Z2', result: 'L', method: 'KO', round: 1, leagueName: liga('UFA').name));
      expect(antes, greaterThan(0));
      final rng = Random(3);
      for (int i = 0; i < 10; i++) {
        expect(m.rivalComoEnUnaOferta(rng).rank, 99, reason: 'dos derrotas se comen el cartel');
      }
    });

    test('la WOW pone a un gran talento contra alguien del ranking desde el principio', () {
      final yo = peleador(nivel: 80);
      recordDe(yo, 4, 0);
      final m = firmaCon(yo, 'WOW');
      expect(m.creditoDeLlegada, greaterThanOrEqualTo(1));
      final rng = Random(4);
      for (int i = 0; i < 10; i++) {
        expect(m.rivalComoEnUnaOferta(rng).rank, inInclusiveRange(1, 15));
      }
    });
  });
}
