// La letra pequeña de los patrocinios (lib/clausulas.dart): primas, rebajas,
// exclusividad, obligaciones, cláusula moral y de rendimiento, y que se
// guardan.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/clausulas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
      striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
      power: 75, cardio: 75, chin: 75, discipline: 70,
      injuryProneness: 75, fightIq: 75, charisma: 70,
    );

Manager _mgr() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  return m;
}

ActiveSponsorContract _contrato(String nombre, int fijo, List<Clausula> c) =>
    ActiveSponsorContract(Sponsor(nombre, 'Bebida isotónica local.', fijo, 0), 12, 12, 1, 2026, clausulas: c);

void main() {
  test('la categoría sale de la marca', () {
    expect(categoriaDe(Sponsor('X', 'Bebida energética regional.', 1, 0)), CategoriaDeMarca.bebida);
    expect(categoriaDe(Sponsor('X', 'Plataforma de apuestas deportivas.', 1, 0)), CategoriaDeMarca.apuestas);
    expect(categoriaDe(Sponsor('X', 'Proteínas baratas pero funcionales.', 1, 0)), CategoriaDeMarca.suplementos);
    expect(categoriaDe(Sponsor('X', 'Kimonos y equipamiento de grappling.', 1, 0)), CategoriaDeMarca.ropa);
  });

  test('más letra pequeña cuanto más paga, y menos fijo si paga por resultados', () {
    int cuenta(int fijo) {
      int n = 0;
      for (int s = 0; s < 200; s++) {
        n += clausulasPara(Sponsor('X', 'y', fijo, 0), Random(s)).$1.length;
      }
      return n;
    }

    expect(cuenta(20000), greaterThan(cuenta(500)));
    for (int s = 0; s < 100; s++) {
      final (c, fijo) = clausulasPara(Sponsor('X', 'y', 10000, 0), Random(s));
      if (c.any((x) => tonoDeClausula(x.tipo) > 0)) {
        expect(fijo, lessThan(10000));
      } else {
        expect(fijo, 10000);
      }
    }
    // El establo solo paga primas a un entrenador.
    final bool alguna = [
      for (int s = 0; s < 200; s++)
        ...clausulasPara(Sponsor('X', 'y', 5000, 0), Random(s), entrenando: false).$1,
    ].any((c) => c.tipo == TipoDeClausula.primaDelEstablo);
    expect(alguna, isFalse);
  });

  test('primas al ganar, rebaja al perder', () {
    final m = _mgr();
    m.activeSponsors.add(_contrato('A', 2000, const [
      Clausula(TipoDeClausula.primaPorVictoria, 1000),
      Clausula(TipoDeClausula.primaPorFinal, 1500),
      Clausula(TipoDeClausula.rebajaPorDerrota, 600),
    ]));
    final int antes = m.money;
    expect(m.primasDeMarcas(gano: true, finalizo: true, empate: false), contains('2500'));
    expect(m.money, antes + 2500);
    expect(m.primasDeMarcas(gano: true, finalizo: false, empate: false), contains('1000'));
    expect(m.money, antes + 3500);
    expect(m.primasDeMarcas(gano: false, finalizo: false, empate: false), contains('600'));
    expect(m.money, antes + 2900);
    expect(m.primasDeMarcas(gano: false, finalizo: false, empate: true), isNull);
  });

  test('tras una mala racha, la de rendimiento puede irse', () {
    int seVan = 0;
    for (int s = 0; s < 30; s++) {
      final m = _mgr();
      m.currentFighter.history.addAll([
        for (int i = 0; i < 3; i++)
          FightRecord(opponentName: 'X', result: 'L', method: 'KO', round: 1, leagueName: 'UFA'),
      ]);
      m.activeSponsors.add(_contrato('R$s', 3000, const [Clausula(TipoDeClausula.rendimiento, 2)]));
      m.primasDeMarcas(gano: false, finalizo: false, empate: false);
      if (m.activeSponsors.isEmpty) seVan++;
    }
    expect(seVan, inInclusiveRange(10, 29));
  });

  test('la cláusula moral rescinde y reclama tras un escándalo', () {
    final m = _mgr();
    m.activeSponsors.add(_contrato('Moral', 9000, const [Clausula(TipoDeClausula.moral, 18000)]));
    m.activeSponsors.add(_contrato('Libre', 2000, const []));
    final int antes = m.money;
    // Un escándalo con probabilidad cero de que se vaya otra: solo la moral.
    final String texto = m.debugQuizaSeVaUnaMarca(0);
    expect(texto, contains('cláusula moral'));
    expect(m.activeSponsors.map((c) => c.sponsor.name), ['Libre']);
    expect(m.money, antes - 18000);
  });

  test('las obligaciones cansan y dan seguidores cada mes', () {
    final m = _mgr()..fatigue = 10;
    m.activeSponsors.add(_contrato('E', 3000, const [
      Clausula(TipoDeClausula.eventos, 2),
      Clausula(TipoDeClausula.publicaciones, 3),
    ]));
    final int seguidores = m.currentFighter.socialMediaFollowers;
    m.debugObligacionesDeMarcas();
    expect(m.fatigue, 16);
    expect(m.currentFighter.socialMediaFollowers, greaterThan(seguidores));
  });

  test('no te ofrecen una marca de lo que ya llevas', () {
    final m = _mgr();
    m.activeSponsors.add(_contrato('Mi Bebida', 3000, const [Clausula(TipoDeClausula.exclusividad)]));
    for (int i = 0; i < 60; i++) {
      m.pendingEvent = null;
      m.debugGenerarOfertaDeMarca();
      final ev = m.pendingEvent;
      if (ev == null) continue;
      final String nombre = ev.description.split('\n').first;
      final cat = categoriaDe(Sponsor(nombre, ev.description, 1, 0));
      expect(cat == CategoriaDeMarca.bebida && !nombre.contains('Mi Bebida'), isFalse, reason: nombre);
    }
  });

  test('se guardan', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr();
    m.activeSponsors.add(_contrato('G', 3000, const [
      Clausula(TipoDeClausula.primaPorFinal, 1200),
      Clausula(TipoDeClausula.exclusividad),
    ]));
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final cl = c.activeSponsors.single.clausulas;
    expect(cl.map((x) => x.tipo), [TipoDeClausula.primaPorFinal, TipoDeClausula.exclusividad]);
    expect(cl.first.valor, 1200);
  });
}
