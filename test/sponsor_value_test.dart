// Aviso del jugador: "los patrocinios, si soy una estrella, no pueden ser de
// 200 euros al mes; que dependan de mi status."
//
// Dos fallos: las ofertas se ordenaban de MENOR a MAYOR y se elegía entre las
// tres primeras, y con los tres huecos ocupados no llegaba ninguna oferta
// nueva. Una estrella recibía la panadería del barrio o nada.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/shop.dart';

Fighter _f({int rank = 99, int wins = 0, int seguidores = 1000}) => Fighter(
      name: 'Yo', nickname: '', age: 29, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 78, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 80,
      injuryProneness: 80, fightIq: 80, charisma: 80,
    )
      ..rank = rank
      ..wins = wins
      ..kos = wins ~/ 2
      ..socialMediaFollowers = seguidores;

Manager _m(Fighter f, String liga) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: f)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 99
    ..currentContractPurse = l.basePurse
    ..money = 500000;
  m.currentLeagueOffer = null;
  return m;
}

/// Saca la cuantía de las próximas [n] ofertas que aparezcan.
List<int> _ofertas(Manager m, int n) {
  final out = <int>[];
  final re = RegExp(r'\+\$(\d+)/mes');
  int g = 0;
  while (out.length < n && g++ < 6000) {
    m.pendingEvent = null;
    m.currentOffer = null;
    m.scheduledFight = null;
    m.injuredWeeks = 0;
    m.advanceWeek();
    final ev = m.pendingEvent;
    if (ev != null && ev.title == 'OFERTA DE PATROCINIO') {
      out.add(int.parse(re.firstMatch(ev.optionA)!.group(1)!));
    }
  }
  return out;
}

void main() {
  test('a un campeón de la UFA no le llaman marcas de barrio', () {
    final m = _m(_f(rank: 0, wins: 30, seguidores: 3000000), 'UFA');
    final ofertas = _ofertas(m, 12);

    expect(ofertas, isNotEmpty);
    final minimo = ofertas.reduce((a, b) => a < b ? a : b);
    expect(minimo, greaterThan(5000),
        reason: 'la peor oferta de un campeón: $minimo. Ofertas: $ofertas');
    expect(ofertas.reduce((a, b) => a > b ? a : b), greaterThan(25000),
        reason: 'y las mejores tienen que ser de estrella: $ofertas');
  });

  test('el mismo contrato paga mucho más a una estrella que a un novato', () {
    final s = Sponsor('Marca', '', 1000, 0);
    final novato = _m(_f(), 'AFL');
    final estrella = _m(_f(rank: 0, wins: 30, seguidores: 6000000), 'UFA');

    // En una regional te conoce el barrio: una parte de la tarifa. El jugador
    // vio 5.000 al mes en la AFL y era demasiado.
    expect(novato.valorDeMarca(s), 200, reason: 'el novato de la AFL cobra un 20%');
    expect(estrella.valorDeMarca(s), 2500,
        reason: 'campeón de la UFA con millones de seguidores, con el techo de 2,5');
  });

  test('el estatus sube el precio escalón a escalón', () {
    final s = Sponsor('Marca', '', 1000, 0);
    final regional = _m(_f(rank: 8), 'OKT').valorDeMarca(s);
    final ufaSinRanking = _m(_f(), 'UFA').valorDeMarca(s);
    final ufaTop5 = _m(_f(rank: 3), 'UFA').valorDeMarca(s);
    final campeon = _m(_f(rank: 0), 'UFA').valorDeMarca(s);

    expect(regional, lessThan(ufaSinRanking));
    expect(ufaSinRanking, lessThan(ufaTop5));
    expect(ufaTop5, lessThan(campeon));
  });

  test('con los huecos llenos de calderilla llega una oferta que los sustituye', () {
    final m = _m(_f(rank: 0, wins: 30, seguidores: 3000000), 'UFA');
    for (final n in ['A', 'B', 'C']) {
      m.activeSponsors.add(
          ActiveSponsorContract(Sponsor(n, '', 200, 0), 36, 36, 1, 2030));
    }

    int g = 0;
    while (m.pendingEvent?.title != 'OFERTA DE PATROCINIO' && g++ < 3000) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.scheduledFight = null;
      m.advanceWeek();
    }
    final ev = m.pendingEvent;
    expect(ev?.title, 'OFERTA DE PATROCINIO',
        reason: 'una estrella no puede quedarse atada a contratos de 200');

    final ingresosAntes = m.totalSponsorIncome;
    m.resolveEvent(optionA: true);

    expect(m.activeSponsors, hasLength(3), reason: 'sustituye, no añade');
    expect(m.totalSponsorIncome, greaterThan(ingresosAntes + 5000));
  });

  test('renovar actualiza al valor de hoy y nunca baja', () {
    final f = _f(rank: 99);
    final m = _m(f, 'AFL');
    final catalogo = Sponsor('Everlast Combat', '', 3400, 53);
    m.activeSponsors.add(ActiveSponsorContract(catalogo, 12, 1, 1, 2030));

    f.rank = 0;
    m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    m.renewSponsorContractAt(0);

    expect(m.activeSponsors.first.sponsor.monthlyIncome, greaterThan(3400));
  });

  test('un debutante sigue cobrando lo de un debutante', () {
    final m = _m(_f(), 'AFL')..bonusReputation = 0;
    final ofertas = _ofertas(m, 3);
    // No es un tope exacto: en esos meses puede firmar agente y subir algo la
    // reputación. Lo que no puede ver un debutante es dinero de estrella.
    expect(ofertas.every((o) => o <= 3000), isTrue, reason: '$ofertas');
  });
}
