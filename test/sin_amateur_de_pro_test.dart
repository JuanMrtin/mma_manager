// Aviso del jugador: "cuando voy 2-0 o así me llegan ofertas del IMMAF; eso no
// puede ser porque ya soy profesional".
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/manager.dart';

void main() {
  test('un profesional sin contrato nunca recibe la oferta del mundial amateur', () {
    final yo = Fighter(
      name: 'Yo', nickname: '', age: 23, weightClass: 'Lightweight (155 lbs)',
      striking: 58, grappling: 58, submissions: 55, takedownDefense: 58, power: 58, cardio: 60, chin: 60,
      discipline: 70, injuryProneness: 80, fightIq: 58, charisma: 50,
    )
      ..wins = 2
      ..losses = 0;
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..firstLeagueOfferSent = true
      ..money = 5000;
    m.currentLeague = null;
    m.currentLeagueOffer = null;
    int ofertas = 0;
    for (int i = 0; i < 400; i++) {
      m.pendingEvent = null;
      m.pendingSponsorOffer = null;
      m.advanceWeek();
      final o = m.currentLeagueOffer;
      if (o == null) continue;
      ofertas++;
      for (final x in [o, ...o.otras]) {
        expect(x.league.acronym, isNot('IMAF'), reason: 'oferta $ofertas: ${x.league.name}');
      }
      m.currentLeagueOffer = null;
    }
    expect(ofertas, greaterThan(0), reason: 'alguna promotora llama a un 2-0');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
