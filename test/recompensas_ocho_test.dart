// Ocho recompensas más a cambio de un anuncio (diciembre de 2026; lib/manager.dart,
// "Ocho más"). Cada una hace lo que dice, solo donde tiene sentido y una sola
// vez: por pesaje, por pelea, por contrato, por gala o al mes.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/anuncios.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/negociacion.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/premios.dart';

Fighter _f(String nombre, {int chin = 70, int lucha = 70}) => Fighter(
      name: nombre, nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: lucha, submissions: 68, takedownDefense: 70,
      power: 80, cardio: 71, chin: chin, discipline: 70,
      injuryProneness: 60, fightIq: 70, charisma: 65,
    );

Manager _pro({Fighter? rival}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 4
    ..currentContractPurse = l.basePurse
    ..money = 1000
    ..week = 1;
  m.currentGym = starterGym;
  if (rival != null) m.scheduledFight = ScheduledFight(rival, 3, m.month, m.year, 2000);
  return m;
}

void main() {
  test('la rehidratación devuelve la mitad de lo que quita el corte, una vez, y solo esta noche', () {
    final m = _pro(rival: _f('Él'));
    final Fighter f = m.currentFighter
      ..maxCardio = 90
      ..maxChin = 90
      ..maxPower = 90;
    final int cardio = f.cardio, chin = f.chin, power = f.power;
    m.pesaje = Pesaje(
      antes: 72, bascula: 70.2, limite: 70.3, tolerancia: 0.5, pct: 6, jaula: 73, rivalJaula: 73,
      quitaCardio: 5, quitaBarbilla: 3, quitaPotencia: 1,
    );
    expect(m.puedesRehidratarte, isTrue);
    expect(m.rehidratarte(), contains('+3 cardio, +2 barbilla y +1 potencia'));
    expect([f.cardio - cardio, f.chin - chin, f.power - power], [3, 2, 1]);
    expect(m.puedesRehidratarte, isFalse, reason: 'una vez por pesaje');
    expect(m.rehidratarte(), isEmpty);
    expect(m.pesaje!.texto, contains('nutricionista'));
    // Sobrevive al guardado y se deshace al acabar la pelea, como todo el pesaje.
    expect(Pesaje.fromJson(m.pesaje!.toJson()).rehidratado, isTrue);
    m.clearWeightCutEffects();
    expect([f.cardio, f.chin, f.power], [cardio, chin, power]);
  });

  test('sin corte que pague no hay rehidratación', () {
    final m = _pro(rival: _f('Él'));
    m.pesaje = Pesaje(antes: 70, bascula: 69.8, limite: 70.3, tolerancia: 0.5, pct: 0, jaula: 70.5, rivalJaula: 72);
    expect(m.puedesRehidratarte, isFalse);
  });

  test('una ronda más: la mesa cerrada se reabre una vez, también si se habían levantado', () {
    final yo = _f('Yo')
      ..wins = 8
      ..losses = 2;
    final l = availableLeagues.firstWhere((x) => x.acronym == 'PFC');
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true;
    m.currentLeagueOffer = LeagueOffer(l, 4, l.basePurse);
    final Mesa mesa = m.mesaDe(m.currentLeagueOffer!);
    expect(m.puedesOtraRondaEnLaMesa, isFalse, reason: 'con la mesa abierta no hace falta');
    final Contrato abuso = mesa.oferta.copia()
      ..bolsa = mesa.oferta.bolsa * 20
      ..bonus = mesa.oferta.bonus * 20;
    while (!mesa.cerrada) {
      m.proponerEnLaMesa(abuso);
    }
    expect(mesa.acuerdo, isFalse);
    final int rondas = mesa.ronda;
    expect(m.puedesOtraRondaEnLaMesa, isTrue);
    m.otraRondaEnLaMesa();
    expect(mesa.cerrada, isFalse);
    expect(mesa.seLevantan, isFalse);
    expect(mesa.rondasMax, mesa.maxRondas + 1);
    expect(Mesa.fromJson(mesa.toJson()).rondaExtra, isTrue, reason: 'se guarda con la partida');
    // Pedir lo razonable cierra el trato en esa ronda.
    m.proponerEnLaMesa(mesa.oferta.copia());
    expect(mesa.acuerdo, isTrue);
    expect(mesa.ronda, rondas + 1);
    expect(m.puedesOtraRondaEnLaMesa, isFalse);
  });

  test('la ronda extra se gasta: tras ella, la mesa vuelve a cerrarse y no se reabre', () {
    final yo = _f('Yo')
      ..wins = 8
      ..losses = 2;
    final l = availableLeagues.firstWhere((x) => x.acronym == 'PFC');
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true;
    m.currentLeagueOffer = LeagueOffer(l, 4, l.basePurse, isFirstPro: true);
    final Mesa mesa = m.mesaDe(m.currentLeagueOffer!);
    final Contrato mucho = mesa.oferta.copia()..bolsa = mesa.oferta.bolsa * 3;
    while (!mesa.cerrada) {
      m.proponerEnLaMesa(mucho);
    }
    expect(mesa.ultimaOferta, isTrue, reason: 'en el primer contrato no se levantan');
    m.otraRondaEnLaMesa();
    m.proponerEnLaMesa(mucho);
    expect(mesa.cerrada, isTrue);
    expect(mesa.ultimaOferta, isTrue);
    expect(m.puedesOtraRondaEnLaMesa, isFalse, reason: 'una vez por contrato');
  });

  test('el vídeo del rival: el plan cuenta entero y rinde más; el que falla deja de castigar', () {
    // Su punto débil es la barbilla; el fuerte, la lucha.
    final m = _pro(rival: _f('Él', chin: 50, lucha: 90));
    expect(m.puedesVerElVideo, isFalse, reason: 'sin plan no hay qué estudiar');
    m.elegirPlan(PlanDePelea.barbilla);
    final double antes = m.efectoDelPlanActual!;
    expect(m.puedesVerElVideo, isTrue);
    m.verElVideoDelRival();
    expect(m.efectoDelPlanActual!, closeTo(kPremioDelPlan * kPlanConVideo, 1e-9));
    expect(m.efectoDelPlanActual!, greaterThan(antes * 3));
    expect(m.puedesVerElVideo, isFalse, reason: 'una vez por pelea');

    final m2 = _pro(rival: _f('Él', chin: 50, lucha: 90))..elegirPlan(PlanDePelea.sumision);
    expect(m2.efectoDelPlanActual, lessThan(0), reason: 'atacar su lucha castiga');
    m2.verElVideoDelRival();
    expect(m2.efectoDelPlanActual, 0);
  });

  test('la rueda de prensa caliente: bolsa +5% y seguidores, en la semana de pelea y una vez', () {
    final m = _pro(rival: _f('Él'));
    final int seguidores = m.currentFighter.socialMediaFollowers;
    expect(m.puedesHacerRuedaCaliente, isTrue);
    final r = m.hacerRuedaCaliente();
    expect(r.bolsa, 2100);
    expect(m.scheduledFight!.basePurse, 2100);
    expect(m.currentFighter.socialMediaFollowers, seguidores + r.seguidores);
    expect(r.seguidores, greaterThan(0));
    expect(m.puedesHacerRuedaCaliente, isFalse);
    expect(m.hacerRuedaCaliente().bolsa, 0);

    final lejos = _pro()..scheduledFight = ScheduledFight(_f('Él'), 1, 2, 2099, 2000);
    expect(lejos.puedesHacerRuedaCaliente, isFalse, reason: 'aún no es la semana de pelea');
  });

  test('el final viral: otra vez los seguidores de la pelea, con suelo y techo', () {
    expect(seguidoresDelViral(10), 300);
    expect(seguidoresDelViral(5000), 5000);
    expect(seguidoresDelViral(900000), 120000);
    final m = _pro();
    final int antes = m.currentFighter.socialMediaFollowers;
    expect(m.hacerViralElFinal(5000), 5000);
    expect(m.currentFighter.socialMediaFollowers, antes + 5000);
  });

  test('el campeón de visita: +1 en lo que entrenas, una vez al mes, solo para el peleador', () {
    final m = _pro();
    m.currentFighter.initSubSkills();
    expect(m.puedesEntrenarConCampeon, isTrue);
    final Map<String, int> antes = Map.of(m.currentFighter.subSkills);
    final String? k = m.entrenarConCampeon(rng: Random(3));
    expect(k, isNotNull);
    expect(m.currentFighter.subSkills[k], antes[k]! + 1);
    expect(m.puedesEntrenarConCampeon, isFalse);
    expect(m.entrenarConCampeon(), isNull);
  });

  test('la gala doble paga otra vez los premios ganados', () {
    final m = _pro();
    final g = GalaAnual(ano: 2030, dineroPorPremio: 5000, premios: const [
      PremioGala(titulo: 'KO del año', lema: '', nominados: [
        NominadoPremio(nombre: 'Yo', detalle: '', nota: 90, eresTu: true),
        NominadoPremio(nombre: 'Otro', detalle: '', nota: 60),
      ]),
      PremioGala(titulo: 'Peleador del año', lema: '', nominados: [
        NominadoPremio(nombre: 'Otro', detalle: '', nota: 90),
        NominadoPremio(nombre: 'Yo', detalle: '', nota: 60, eresTu: true),
      ]),
    ]);
    final int antes = m.money;
    expect(m.cobrarLaGalaDoble(g), 5000);
    expect(m.money, antes + 5000);
  });

  test('el cutman de élite cierra el corte y da aire, solo en tu esquina', () {
    final e = FightEngine(rng: Random(1));
    final yo = _f('Yo')
      ..currentStamina = 40
      ..currentHeadHealth = 60;
    final el = _f('Él');
    e
      ..isBleedingA = true
      ..visionImpairedA = true
      ..isBleedingB = true;
    e.cutsA.addAll(['ceja izquierda', 'nariz']);
    expect(e.cutmanTieneTrabajo(yo), isTrue);
    e.cutmanDeElite(yo);
    expect(e.isBleedingA, isFalse);
    expect(e.visionImpairedA, isFalse);
    expect(e.cutsA, isEmpty);
    expect(e.isBleedingB, isTrue, reason: 'al rival no le toca');
    expect(yo.currentStamina, 40 + FightEngine.kAireDelCutman);
    expect(yo.currentHeadHealth, 60 + FightEngine.kCuraDelCutman);
    expect(e.cutmanTieneTrabajo(el), isFalse, reason: 'sin sangre y con aire no hay nada que hacer');
  });
}
