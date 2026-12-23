// Aviso del jugador: "los patrocinios, si soy una estrella, no pueden ser de
// 200 euros al mes; que dependan de mi status."
//
// Dos fallos: las ofertas se ordenaban de MENOR a MAYOR y se elegía entre las
// tres primeras, y con los tres huecos ocupados no llegaba ninguna oferta
// nueva. Una estrella recibía la panadería del barrio o nada.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/shop.dart';

import 'apoyo/mundo.dart';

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
    ..initGlobalFighters(mundoDe())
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
    // Una historia a la que no se contesta vuelve a preguntar en cada avance, y
    // aquí se tira todo lo que no sea un patrocinio.
    m.historias.abiertas.clear();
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
    // Con la escala realista (noviembre de 2026) la mejor marca le paga a un
    // campeón famoso unos 20.000-40.000 al mes.
    expect(ofertas.reduce((a, b) => a > b ? a : b), greaterThan(18000),
        reason: 'y las mejores tienen que ser de estrella: $ofertas');
  });

  test('el mismo contrato paga mucho más a una estrella que a un novato', () {
    final s = Sponsor('Marca', '', 1000, 0);
    final novato = _m(_f(), 'AFL');
    final estrella = _m(_f(rank: 0, wins: 30, seguidores: 6000000), 'UFA');

    // En una regional te conoce el barrio: una parte de la tarifa. El jugador
    // vio 5.000 al mes en la AFL y era demasiado, y luego 2.000 con un 5-1.
    expect(novato.valorDeMarca(s), 80, reason: 'el novato de la AFL cobra un 8%');
    expect(estrella.valorDeMarca(s), 2000,
        reason: 'campeón de la UFA con millones de seguidores, con el techo de 2');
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
      // Una historia sin contestar vuelve a preguntar en cada avance.
      m.historias.abiertas.clear();
      m.currentOffer = null;
      m.scheduledFight = null;
      // Con alguien de tu equipo esperando respuesta no pasan los días.
      m.tecnicos
        ..oferta = null
        ..acabo = null;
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
    final catalogo = Sponsor('Eterna Combat', '', 3400, 53);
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

  test('un 5-1 de una liga de primera fila cobra unos cientos al mes, no miles', () {
    // Aviso del jugador: "con un 5-1, 2.000 es demasiado". En la vida real un
    // acuerdo modesto ronda las 300 libras por campamento.
    for (final liga in ['WOW', 'LGA', 'OKT']) {
      final m = _m(_f(wins: 5)..losses = 1, liga);
      final ofertas = _ofertas(m, 4);
      expect(ofertas, isNotEmpty, reason: liga);
      expect(ofertas.every((o) => o <= 600), isTrue, reason: '$liga: $ofertas');
    }
  });
  // Aviso del jugador: "nada de patrocinios de 20.000 siendo NR en la UFC".
  test('un sin ranking de la UFA cobra unos pocos miles al mes, ni con fama ni con agente', () {
    final m = _m(_f(wins: 12, seguidores: 1500000), 'UFA')..bonusReputation = 80;
    final ofertas = _ofertas(m, 8);
    expect(ofertas, isNotEmpty);
    expect(ofertas.every((o) => o <= 1500), isTrue, reason: 'cada marca: $ofertas');
    // Con los tres huecos, como mucho unos 4.000 al mes.
    final mejores = (List.of(ofertas)..sort()).reversed.take(3).fold(0, (a, b) => a + b);
    expect(mejores, lessThan(4500), reason: '$ofertas');
  });

  test('las marcas de élite solo llaman al top 5 y al campeón', () {
    final rolex = Sponsor('Chronos Prestige Athletes', '', 20000, 118);
    for (final (rank, llama) in [(99, false), (10, false), (4, true), (0, true)]) {
      final m = _m(_f(rank: rank, wins: 20, seguidores: 2000000), 'UFA')..bonusReputation = 120;
      expect(m.techoDeMarcas >= rolex.minReputation, llama, reason: 'puesto $rank');
    }
  });
}
