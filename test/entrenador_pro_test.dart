// El oficio de entrenador a fondo (lib/entrenador_pro.dart). Aviso del
// jugador: "el agente y el entrenador tienen que ser diferentes porque hacen
// cosas diferentes; investiga las competencias de cada rol".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/campamento.dart';
import 'package:mma_manager/entrenador_pro.dart';
import 'package:mma_manager/establo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 70,
    )
      ..wins = 18
      ..losses = 4;

Manager _conEstablo() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'AFL')
    ..fightsLeftOnContract = 3
    ..money = 200000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  m.retire('Se retira', voluntaria: true);
  m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
  m.entrenador!.victorias = 30;
  m.companeros
    ..clear()
    ..addAll([
      for (final f in m.mundo)
        if (f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) == 'WOW' && f.age <= 30) f.name,
    ].take(3));
  return m;
}

void main() {
  test('los especialistas, las normas y la química mueven el entreno', () {
    expect(factorDeEspecialistas({Especialista.golpeo}, 'striking'), 1.25);
    expect(factorDeEspecialistas({Especialista.golpeo}, 'grappling'), 1.0);
    expect(factorDeFatiga({Especialista.preparadorFisico}), lessThan(1));
    expect(factorDeLesion({Especialista.fisio}), 0.5);
    expect(bajaConFisio(10, {Especialista.fisio}), lessThan(10));
    expect(factorDeLasNormas(NormasDelGimnasio.estricto), greaterThan(factorDeLasNormas(NormasDelGimnasio.familiar)));
    expect(animoPorNormas(NormasDelGimnasio.estricto, 'Rebelde'), lessThan(0));
    expect(animoPorNormas(NormasDelGimnasio.familiar, 'Rebelde'), greaterThan(0));
    expect(factorDeQuimica(90), greaterThan(factorDeQuimica(20)));
    expect(probDeNoDarElPeso(fatiga: 80, nutricionista: true),
        lessThan(probDeNoDarElPeso(fatiga: 80, nutricionista: false)));
    expect(probDeNoDarElPeso(fatiga: 80, nutricionista: false),
        greaterThan(probDeNoDarElPeso(fatiga: 10, nutricionista: false)));
    expect(cinturonDeBjj(60), isNull);
    expect(cinturonDeBjj(88), 'negro');
    expect(cinturonDeBjj(69, profesor: true), 'morado');
  });

  test('el plan de pelea: el bueno suma y el malo resta', () {
    final grappler = _f('Luchador')
      ..grappling = 90
      ..striking = 60;
    final rival = _f('Pegador')
      ..takedownDefense = 55
      ..striking = 85
      ..power = 85;
    expect(encajeDelPlan(PlanDeEstablo.derribos, grappler, rival), greaterThan(0));
    expect(encajeDelPlan(PlanDeEstablo.contragolpe, grappler, rival), lessThan(0));
    expect(mejorPlan(grappler, rival), PlanDeEstablo.derribos);
  });

  test('cuerpo técnico, sparring de equipo, campamento, sparring invitado, cancelar y retirada', () {
    final m = _conEstablo();
    final Fighter f = m.equipo.first;
    final int dinero = m.money;
    expect(m.cambiarEspecialista(Especialista.fisio, true), contains('contratado'));
    expect(m.sueldosDelCuerpoTecnico, sueldoDelEspecialista(Especialista.fisio));
    expect(m.empezarSparringDeEquipo(), contains('Dos semanas'));
    expect(m.haySparringDeEquipo, isTrue);
    expect(m.quimica, greaterThan(kQuimicaInicial));

    // Sin pelea con fecha no hay campamento ni sparring.
    expect(m.mandarDeCampamentoFuera(f.name, DestinoDeCampamento.tailandia), contains('Sin pelea'));
    m.agendaDelEstablo.add(PeleaDelEstablo(
        peleador: f.name,
        rival: m.mundo.firstWhere((x) => !m.esCompanero(x.name) && x.weightClass == f.weightClass).name,
        liga: 'WOW',
        ano: m.year + 1,
        mes: 3,
        semana: 3,
        bolsa: 2000));
    expect(m.mandarDeCampamentoFuera(f.name, DestinoDeCampamento.tailandia), contains('Tailandia'));
    expect(m.traerSparringInvitado(f.name), contains('sparring'));
    expect(m.money, lessThan(dinero));
    m.ponerPlanDelEstablo(f.name, PlanDeEstablo.presion);
    expect(m.pedirQueCancelen(f.name), contains('Se cae'));
    expect(m.peleaDelEstabloDe(f.name), isNull);
    expect(m.planesDelEstablo.containsKey(f.name), isFalse);

    // La retirada: solo a partir de los 33.
    f.age = 25;
    expect(m.aconsejarRetirada(f.name), contains('carrera'));
    f.age = 36;
    m.estadoEnElGimnasio(f.name).animo = 40;
    expect(m.aconsejarRetirada(f.name), contains('cuelga'));
    expect(m.esCompanero(f.name), isFalse);
    expect(m.delMundo(f.name), isNull);
  });

  test('el cuerpo técnico se paga cada mes y todo se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _conEstablo();
    m
      ..cambiarEspecialista(Especialista.golpeo, true)
      ..cambiarEspecialista(Especialista.nutricionista, true)
      ..ponerNormas(NormasDelGimnasio.estricto);
    m.empezarSparringDeEquipo();
    m.planesDelEstablo[m.equipo.first.name] = PlanDeEstablo.derribos;
    m.cinturonesDeBjj[m.equipo.first.name] = 'azul';
    for (int i = 0; i < 16; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    expect(m.cuentasDelAno['Cuerpo técnico'] ?? 0, lessThan(0));
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.especialistas, {Especialista.golpeo, Especialista.nutricionista});
    expect(c.normasDelGimnasio, NormasDelGimnasio.estricto);
    expect(c.quimica, m.quimica);
    expect(c.cinturonesDeBjj, m.cinturonesDeBjj);
  });
}
