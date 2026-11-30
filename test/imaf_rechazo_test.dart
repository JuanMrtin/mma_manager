// Quien rechazaba la invitación al torneo amateur se quedaba parado para
// siempre: sin torneo no hay carrera amateur, y la invitación no volvía (se
// vio en el emulador, noviembre de 2026: siete meses de juego sin una oferta).
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/manager.dart';

void main() {
  test('la invitación al IMAF vuelve pasado el castigo de rechazarla', () {
    final yo = Fighter(
      name: 'Yo', nickname: '', age: 20, weightClass: 'Lightweight (155 lbs)',
      striking: 50, grappling: 50, submissions: 50, takedownDefense: 50, power: 50, cardio: 50, chin: 50,
      discipline: 60, injuryProneness: 60, fightIq: 50, charisma: 50,
    );
    final m = Manager(name: 'P', currentFighter: yo)..initGlobalFighters(generateDatabase());
    expect(m.currentLeagueOffer?.league.acronym, 'IMAF');
    m.declineLeagueOffer();
    expect(m.currentLeagueOffer, isNull);
    bool volvio = false;
    for (int i = 0; i < 200 && !volvio; i++) {
      m.pendingEvent = null;
      m.advanceWeek();
      volvio = m.currentLeagueOffer?.league.acronym == 'IMAF';
    }
    expect(volvio, isTrue);
  });
}
