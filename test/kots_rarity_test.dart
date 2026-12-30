// Aviso del jugador: "el evento de KOTS aparece demasiado; que sea algo muy muy
// poco casual". La probabilidad iba por AVANCE (15 al mes): sin contrato era un
// 20%, que en la práctica era seguro, y en una liga más de cuatro veces al año.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

Fighter _f() => Fighter(
      name: 'Yo', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
      power: 75, cardio: 75, chin: 75, discipline: 75,
      injuryProneness: 80, fightIq: 75, charisma: 65,
    );

/// Ofertas de K.O.T.S. en [anos] años con la situación que indica [liga].
int _ofertas(String? liga, int anos, List<Fighter> db) {
  final m = Manager(name: 'P', currentFighter: _f())
    ..initGlobalFighters(db)
    ..isProfessional = true
    ..firstLeagueOfferSent = true
    ..fightsLeftOnContract = 9999;
  m.currentLeagueOffer = null;
  if (liga != null) {
    m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == liga);
  }

  int n = 0;
  for (int i = 0; i < anos * 180; i++) {
    m.pendingEvent = null;
    m.tryGenerateKotsOffer();
    if (m.pendingEvent != null) n++;
    m.pendingEvent = null;
    m.currentOffer = null;
    m.currentLeagueOffer = null;
    m.scheduledFight = null;
    m.week++;
    if (m.week > 15) {
      m.week = 1;
      m.month++;
      if (m.month > 12) {
        m.month = 1;
        m.year++;
      }
    }
  }
  return n;
}

void main() {
  final db = generateDatabase();

  test('con contrato en una liga sale muy de vez en cuando', () {
    int total = 0;
    const carreras = 40, anos = 15;
    for (int i = 0; i < carreras; i++) {
      total += _ofertas('KSV', anos, db);
    }
    final porCarrera = total / carreras;
    expect(porCarrera, lessThan(5),
        reason: 'antes: unas 60 en 15 años. Ahora $porCarrera por carrera');
    expect(porCarrera, greaterThan(0.5),
        reason: 'pero tiene que seguir existiendo: $porCarrera por carrera');
  });

  test('en la UFA es casi un mito', () {
    int total = 0;
    const carreras = 40;
    for (int i = 0; i < carreras; i++) {
      total += _ofertas('UFA', 15, db);
    }
    // Algo más que antes (salía poco), y sigue siendo raro: unas dos en 15 años.
    expect(total / carreras, lessThan(2.2), reason: '${total / carreras}');
  });

  test('quedarse sin contrato ya no lo garantiza', () {
    // Era un 20% por avance: en dos semanas libre, te caía seguro.
    int total = 0;
    const carreras = 80;
    for (int i = 0; i < carreras; i++) {
      total += _ofertas(null, 2, db);
    }
    // Lo normal es 0,39 (un año esperando y otro con el 0,27% por avance), y con
    // 80 carreras baila: con el listón en 0,5 fallaba alguna vez sin motivo.
    expect(total / carreras, lessThan(0.6), reason: '${total / carreras}');
  });

  test('nunca salen dos ofertas con menos de año y medio de diferencia', () {
    final m = Manager(name: 'P', currentFighter: _f())
      ..initGlobalFighters(db)
      ..isProfessional = true;
    m.currentLeagueOffer = null;
    m.kotsNextOffer = 1; // ya disponible

    m.pendingEvent = null;
    int intentos = 0;
    while (m.pendingEvent == null && intentos++ < 100000) {
      m.tryGenerateKotsOffer();
    }
    expect(m.pendingEvent, isNotNull);

    final ahora = m.kotsNextOffer;
    expect(ahora, greaterThanOrEqualTo(Manager.kKotsCooldown));
    m.pendingEvent = null;
    for (int i = 0; i < 20000; i++) {
      m.tryGenerateKotsOffer();
    }
    expect(m.pendingEvent, isNull, reason: 'sigue en enfriamiento');
  });
}
