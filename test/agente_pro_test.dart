// El oficio de agente a fondo (lib/agencia_pro.dart). Aviso del jugador: "el
// agente y el entrenador tienen que ser diferentes porque hacen cosas
// diferentes; investiga las competencias de cada rol".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _agente() {
  final m = Manager(name: 'P', currentFighter: _f('Yo Retirado'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = 300000
    ..mercadoVivo = false;
  m.empezarComoManager();
  return m;
}

Fighter _representar(Manager m, bool Function(Fighter) donde) {
  final f = m.mundo.firstWhere(donde);
  m.segundaVida!.agencia!.representados[f.name] = Representado(desde: mesAbsoluto(m.year, m.month));
  return f;
}

void main() {
  test('la cláusula de la bolsa: segura, normal o a por el KO', () {
    expect(bolsaSegunClausula(10000, ClausulaDeBolsa.porVictoria, gano: true, finalizo: false), 20000);
    expect(bolsaSegunClausula(10000, ClausulaDeBolsa.porVictoria, gano: false, finalizo: false), 10000);
    expect(bolsaSegunClausula(10000, ClausulaDeBolsa.fija, gano: false, finalizo: false), 14500);
    expect(bolsaSegunClausula(10000, ClausulaDeBolsa.porFinalizacion, gano: true, finalizo: true),
        greaterThan(bolsaSegunClausula(10000, ClausulaDeBolsa.porVictoria, gano: true, finalizo: true)));
    expect(bolsaSegunClausula(10000, ClausulaDeBolsa.porFinalizacion, gano: false, finalizo: false), lessThan(10000));
    expect(bolsaPorRelacion(90), greaterThan(bolsaPorRelacion(20)));
    final o = OfertaDePelea('A', 'B', 'UFA', 5000, 30, clausula: ClausulaDeBolsa.fija, conflicto: true);
    final c = OfertaDePelea.fromJson(o.toJson());
    expect(c.clausula, ClausulaDeBolsa.fija);
    expect(c.conflicto, isTrue);
  });

  test('aceptar y rechazar mueven la relación con la promotora', () {
    final m = _agente();
    final f = _representar(m, (x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 3 && x.rank <= 10);
    expect(m.buscarPelea(f.name, rng: Random(1)), contains('Oferta'));
    final o = m.segundaVida!.agencia!.ofertas.single;
    m.aceptarOferta(o, clausula: ClausulaDeBolsa.porFinalizacion);
    expect(m.relacionCon('WOW'), greaterThan(kRelacionInicial));
    expect(m.segundaVida!.agencia!.pactadas.single.clausula, ClausulaDeBolsa.porFinalizacion);
  });

  test('el plan de carrera elige al rival: título, más arriba; rodaje, más abajo', () {
    final m = _agente();
    final f = _representar(m, (x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank == 8);
    final a = m.segundaVida!.agencia!;
    int puestoMedio(PlanDeCarrera p) {
      m.ponerPlanDeCarrera(f.name, p);
      int suma = 0;
      for (int i = 0; i < 12; i++) {
        a.representados[f.name]!.ultimaBusqueda = -99;
        a.ofertas.clear();
        m.buscarPelea(f.name, rng: Random(i));
        final r = m.delMundo(a.ofertas.single.rival)!;
        suma += r.rank > 15 ? 20 : r.rank;
      }
      return suma;
    }
    expect(puestoMedio(PlanDeCarrera.titulo), lessThan(puestoMedio(PlanDeCarrera.rodaje)));
  });

  test('cambio de categoría, provocación, línea de ropa y adelanto', () {
    final m = _agente();
    final f = _representar(m, (x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 3 && x.rank <= 8 &&
        x.weightClass == 'Lightweight (155 lbs)');
    final String peso = f.weightClass;
    final int cardio = f.cardio;
    expect(m.cambiarDeCategoriaAlCliente(f.name, subir: false), contains('sin ranking'));
    expect(f.weightClass, isNot(peso));
    expect(f.rank, 99);
    expect(f.cardio, lessThan(cardio), reason: 'bajar de peso cuesta aire');
    expect(m.cambiarDeCategoriaAlCliente(f.name, subir: true), contains('hace poco'));

    final g = _representar(m, (x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 4 && x.rank <= 9 && x.name != f.name);
    final String t = m.provocarEnRedes(g.name, rng: Random(3));
    expect(t, anyOf(contains('Cuela'), contains('ni contesta')));
    expect(m.provocarEnRedes(g.name), contains('hace poco'));

    g.socialMediaFollowers = 50000;
    expect(m.lanzarLineaDeRopa(g.name), contains('seguidores'));
    g.socialMediaFollowers = 400000;
    final int dinero = m.money;
    expect(m.lanzarLineaDeRopa(g.name), contains('Sale la línea'));
    expect(m.money, lessThan(dinero));

    expect(m.adelantarBolsa(g.name), contains('adelantas'));
    expect(m.adelantos[g.name], kAdelantoDeBolsa);
    expect(m.adelantarBolsa(g.name), contains('debe'));
  });

  test('las crisis: el abogado lo arregla', () {
    final m = _agente();
    final f = _representar(m, (x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 1);
    final c = CrisisDeCliente(f.name, TipoDeCrisis.redes, mesAbsoluto(m.year, m.month));
    m.crisisDeClientes.add(c);
    final int antes = m.segundaVida!.agencia!.representados[f.name]!.satisfaccion;
    expect(m.resolverCrisis(c, RespuestaACrisis.abogado), contains('abogado'));
    expect(m.segundaVida!.agencia!.representados[f.name]!.satisfaccion, greaterThan(antes));
    expect(m.crisisDeClientes, isEmpty);
  });

  test('un mes entero: la ropa paga, el adelanto se devuelve y todo se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    // Con la semilla puesta, la pelea pactada se disputa igual siempre: sin
    // ella, una lesión al azar la suspendía y el adelanto no se descontaba.
    sembrarAzar(2);
    final m = _agente();
    final f = _representar(m, (x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 3 && x.rank <= 10)
      ..socialMediaFollowers = 500000;
    m.lanzarLineaDeRopa(f.name);
    m.adelantarBolsa(f.name);
    m.buscarPelea(f.name, rng: Random(2));
    final a = m.segundaVida!.agencia!;
    final o = a.ofertas.single;
    m.aceptarOferta(o, clausula: ClausulaDeBolsa.fija);
    for (int i = 0; i < 3; i++) {
      m.pasarElMes();
    }
    expect(a.resumenDelAno(m.year)['Línea de ropa'] ?? 0, greaterThan(-kCosteDeLaLineaDeRopa),
        reason: 'las ventas van devolviendo lo que costó');
    expect(m.adelantos[f.name] ?? 0, lessThan(kAdelantoDeBolsa), reason: 'el adelanto se descuenta de la bolsa');
    m.ponerPlanDeCarrera(f.name, PlanDeCarrera.titulo);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.planesDeCarrera[f.name], PlanDeCarrera.titulo);
    expect(c.lineasDeRopa.containsKey(f.name), isTrue);
    expect(c.relacionConPromotoras, m.relacionConPromotoras);
  });
}
