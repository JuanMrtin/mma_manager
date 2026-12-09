// Las recompensas de diciembre de 2026 a cambio de un anuncio (lib/manager.dart,
// "Más recompensas a cambio de un anuncio"): la bolsa de la oferta un 20% más,
// un acto con tus marcas y la sesión con el psicólogo gratis. Cada una, una vez
// al mes y solo cuando tiene sentido.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/shop.dart';

Fighter _f(String nombre) => Fighter(
      name: nombre, nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70,
      power: 69, cardio: 71, chin: 70, discipline: 70,
      injuryProneness: 60, fightIq: 70, charisma: 65,
    );

Manager _pro() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 4
    ..currentContractPurse = l.basePurse
    ..money = 1000;
  m.currentGym = starterGym;
  return m;
}

/// Pasa al mes siguiente sin tocar nada más.
void _otroMes(Manager m) {
  if (m.month == 12) {
    m.month = 1;
    m.year++;
  } else {
    m.month++;
  }
}

void main() {
  test('la bolsa de la oferta sube un 20%, una vez al mes', () {
    final m = _pro();
    expect(m.puedesSubirLaBolsa, isFalse, reason: 'sin oferta no hay bolsa que subir');
    m.currentOffer = FightOffer(_f('Rival'), 2, 3, 2028, 2000);
    expect(m.puedesSubirLaBolsa, isTrue);
    expect(m.subirLaBolsa(), 400);
    expect(m.currentOffer!.purse, 2400);
    expect(m.puedesSubirLaBolsa, isFalse, reason: 'una vez al mes');
    expect(m.subirLaBolsa(), 0);
    _otroMes(m);
    expect(m.puedesSubirLaBolsa, isTrue, reason: 'el mes siguiente, otra vez');
    m.isProfessional = false;
    expect(m.puedesSubirLaBolsa, isFalse, reason: 'de amateur no hay bolsa que negociar');
  });

  test('el acto con tus marcas paga una mensualidad, una vez al mes', () {
    final m = _pro();
    expect(m.puedesHacerActoDeMarca, isFalse, reason: 'sin marcas no hay acto');
    m.activeSponsors.add(ActiveSponsorContract(Sponsor('A', '', 300, 0), 6, 6, 1, 2028));
    m.activeSponsors.add(ActiveSponsorContract(Sponsor('B', '', 450, 0), 6, 6, 1, 2028));
    expect(m.mensualidadDeMarcas, 750);
    final int antes = m.money;
    expect(m.hacerActoDeMarca(), 750);
    expect(m.money, antes + 750);
    expect(m.puedesHacerActoDeMarca, isFalse);
    expect(m.hacerActoDeMarca(), 0);
  });

  test('la sesión gratis con el psicólogo: solo con dudas, y no cobra', () {
    final m = _pro();
    expect(m.puedesPsicologoGratis, isFalse, reason: 'sin dudas no hace falta');
    m.currentFighter.dudas = 30;
    expect(m.puedesPsicologoGratis, isTrue);
    final int antes = m.money;
    expect(m.sesionConPsicologoGratis(), isNotEmpty);
    expect(m.money, antes, reason: 'la paga el anuncio');
    expect(m.currentFighter.dudas, lessThan(30));
    expect(m.puedesPsicologoGratis, isFalse, reason: 'ya ha habido sesión');
  });
}
