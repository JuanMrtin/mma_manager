// El calendario del establo (lib/establo.dart). Aviso del jugador: "en el modo
// entrenador parece que tú eres el peleador; puedes coger varios peleadores,
// aunque muchos no, y lo ves desde tu perspectiva".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/establo.dart';
import 'package:mma_manager/fight_engine.dart';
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

/// Un entrenador con su pupilo principal y tres más en el establo, de ligas
/// con ranking.
Manager _conEstablo() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  m.retire('Se retira', voluntaria: true);
  m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
  m.entrenador!.victorias = 30; // nivel alto: cabe gente en el establo
  m.companeros.clear();
  final List<Fighter> suyos = [
    for (final f in m.mundo)
      if (f.age <= 30 && f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) == 'WOW' && f.history.isEmpty) f,
  ].take(3).toList();
  for (final f in suyos) {
    m.companeros.add(f.name);
  }
  return m;
}

void main() {
  test('la parte del entrenador y la bolsa según el puesto', () {
    const p = PeleaDelEstablo(peleador: 'A', rival: 'B', liga: 'WOW', ano: 2026, mes: 5, semana: 3, bolsa: 2000);
    expect(p.parteTuya(gana: true), 400);
    expect(p.parteTuya(gana: false), 200);
    expect(bolsaDelEstablo(1200, 0), greaterThan(bolsaDelEstablo(1200, 4)));
    expect(bolsaDelEstablo(1200, 4), greaterThan(bolsaDelEstablo(1200, 99)));
    expect(PeleaDelEstablo.fromJson(p.toJson())!.avance, p.avance);
    expect(puestoEnTexto(0), 'campeón');
    expect(puestoEnTexto(99), 'sin ranking');
  });

  test('el establo recibe fechas, pelea con tu ayudante y cobras tu parte', () {
    final m = _conEstablo();
    expect(m.equipo, isNotEmpty);
    m.pendingEvent = null;
    int agendadas = 0;
    final Set<String> conFecha = {};
    for (int i = 0; i < 400 && agendadas < 3; i++) {
      m.pendingEvent = null;
      m.pendingSponsorOffer = null;
      m.currentOffer = null;
      m.advanceWeek();
      for (final p in m.agendaDelEstablo) {
        if (conFecha.add('${p.peleador}|${p.avance}')) agendadas++;
        expect(m.esCompanero(p.peleador), isTrue);
        expect(m.esCompanero(p.rival), isFalse, reason: 'no se pelea contra un compañero');
        expect(p.avance, greaterThanOrEqualTo(m.currentAbsWeek), reason: 'la fecha es hoy o en el futuro');
      }
      // Nadie tiene dos peleas a la vez.
      final nombres = [for (final p in m.agendaDelEstablo) p.peleador];
      expect(nombres.toSet().length, nombres.length);
    }
    expect(agendadas, greaterThan(0), reason: 'la promotora busca rival a los del establo');

    // El día de la pelea, si no decides, va tu ayudante.
    final PeleaDelEstablo p = m.agendaDelEstablo.first;
    final Fighter suyo = m.delMundo(p.peleador)!;
    final int peleasAntes = suyo.wins + suyo.losses + suyo.draws;
    final int dineroAntes = m.money;
    for (int i = 0; i < 60 && m.agendaDelEstablo.contains(p); i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      // Sin sobrecarga: si se lesiona entrenando se cae del cartel, y aquí se
      // mira la pelea disputada (la lesión tiene su prueba más abajo).
      m.estadoEnElGimnasio(p.peleador)
        ..fatiga = 0
        ..baja = 0;
      m.advanceWeek();
    }
    expect(m.agendaDelEstablo.contains(p), isFalse);
    expect(suyo.wins + suyo.losses + suyo.draws, peleasAntes + 1, reason: 'la pelea va a su récord, una sola vez');
    expect(suyo.history.first.opponentName, p.rival);
    expect(m.cuentasDelAno['Bolsas del establo'] ?? 0, greaterThan(0), reason: 'cobras tu parte de la bolsa');
    expect(m.money, isNot(dineroAntes));
  });

  test('con el entrenador en la esquina, la pelea jugada cuenta como dirigida', () {
    final m = _conEstablo();
    final Fighter suyo = m.equipo.first;
    final List<Fighter> rivales = [
      for (final f in m.mundo)
        if (f.weightClass == suyo.weightClass && f.leagueTag == suyo.leagueTag && !m.esCompanero(f.name)) f,
    ];
    final Fighter rival = rivales.first;
    final p = PeleaDelEstablo(
        peleador: suyo.name, rival: rival.name, liga: 'WOW', ano: m.year, mes: m.month, semana: m.week, bolsa: 1500);
    m.agendaDelEstablo.add(p);
    expect(m.peleasDelEstabloHoy, contains(p));
    expect(m.puedesIrALaEsquina(p), isTrue);
    suyo.resetFightStatus();
    rival.resetFightStatus();
    final e = FightEngine(rng: Random(2))..maxRounds = 3;
    while (!e.isFinished) {
      e.playNextMinute(suyo, Tactic.balanced, rival, Tactic.balanced);
    }
    final int dirigidas = m.entrenador!.peleasDirigidas;
    final String t = m.resolverPeleaDelEstablo(p, jugada: e);
    expect(t, contains('Contigo en la esquina'));
    expect(m.entrenador!.peleasDirigidas, dirigidas + 1);
    expect(suyo.history.first.opponentName, rival.name);
    expect(m.agendaDelEstablo, isEmpty);
  });

  // Aviso del jugador: "que salgan todos los peleadores por igual aunque tengas
  // un principal, y les pongas fácilmente a cada uno qué entrenar esa semana".
  test('cada uno entrena lo suyo: el enfoque sube lo que toca, sin pasar del techo', () {
    final m = _conEstablo();
    final Fighter f = m.equipo.first..potentialCap = 99;
    m.ponerEnfoque(f.name, Enfoque.sumisiones);
    final int sumisiones = f.submissions, golpeo = f.striking, lucha = f.grappling;
    // Ocho meses, dentro del mismo año: sin el paso del año, que mueve a todos.
    for (int i = 0; i < 120; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.estadoEnElGimnasio(f.name).fatiga = 10; // sin lesiones: aquí se mide la mejora
      m.advanceWeek();
    }
    expect(f.submissions, greaterThan(sumisiones), reason: 'ocho meses trabajando sumisiones');
    expect(f.striking, golpeo, reason: 'lo que no trabaja no se mueve');
    expect(f.grappling, lucha);
    expect(m.parteDelGimnasio, isNotEmpty);

    // Pasado el techo, como al principal: cada punto cuesta cinco veces más.
    final double libre = probDeMejoraDelEstablo(70, multiplicador: 1.2, fatiga: 10, fightIq: 70);
    final double techo = probDeMejoraDelEstablo(70, multiplicador: 1.2, fatiga: 10, fightIq: 70, pasaDelTecho: true);
    expect(techo, closeTo(libre * 0.2, 0.001));
    expect(probDeMejoraDelEstablo(70, multiplicador: 1.2, fatiga: 90, fightIq: 70), lessThan(libre),
        reason: 'cansado se aprovecha menos');
    expect(probDeMejoraDelEstablo(85, multiplicador: 1.2, fatiga: 10, fightIq: 70), lessThan(libre),
        reason: 'cuanto más alto, más cuesta');
  });

  // Aviso del jugador: "la selección detallada, que lo permita en todos; y en
  // general, que se reparta según las stats más bajas".
  test('el detalle, para todos; el modo general va a lo más flojo', () {
    final m = _conEstablo();
    final Fighter f = m.equipo.first..initSubSkills();
    m.ponerEnfoque(f.name, Enfoque.golpeo);
    final List<String> auto = m.objetivosDeEntreno(f.name);
    expect(auto.length, 2);
    final List<int> golpeo = [for (final k in kSubSkillsByCategory['striking']!) f.subSkills[k]!]..sort();
    expect([for (final k in auto) f.subSkills[k]!]..sort(), golpeo.take(2).toList(), reason: 'las dos más flojas');
    expect(m.tieneDetalle(f.name), isFalse);

    m.ponerDetalle(f.name, {kEstrang, kLlaves});
    expect(m.objetivosDeEntreno(f.name).toSet(), {kEstrang, kLlaves});
    expect(m.estadoEnElGimnasio(f.name).enfoque, Enfoque.sumisiones);
    expect(m.tieneDetalle(f.name), isTrue);
    m.ponerDetalle(f.name, {});
    expect(m.tieneDetalle(f.name), isFalse, reason: 'vuelve al reparto automático');

    // El principal, igual: su detalle es lo que entrena en cada sesión.
    m.ponerDetalle(m.currentFighter.name, {kSprawl});
    expect(m.selectedTrainSkills, {kSprawl});
    expect(m.enfoqueDelPrincipal, Enfoque.defensa);
    expect(m.objetivosDeEntreno(m.currentFighter.name), [kSprawl]);
  });

  test('el principal: su enfoque elige las dos sub-habilidades más flojas', () {
    final m = _conEstablo();
    m.ponerEnfoque(m.currentFighter.name, Enfoque.lucha);
    expect(m.enfoqueDelPrincipal, Enfoque.lucha);
    expect(m.selectedTrainSkills.length, 2);
    expect(m.selectedTrainSkills.every(kSubSkillsByCategory['grappling']!.contains), isTrue);
    expect(m.campTrainSkills, m.selectedTrainSkills);
  });

  test('descansar quita fatiga; sobrecargado se lesiona y se cae del cartel', () {
    final m = _conEstablo();
    final Fighter f = m.equipo.first;
    final s = m.estadoEnElGimnasio(f.name)..fatiga = 60;
    m.ponerEnfoque(f.name, Enfoque.descanso);
    m.advanceWeek();
    expect(s.fatiga, lessThan(60));

    m.ponerEnfoque(f.name, Enfoque.golpeo);
    m.agendaDelEstablo.add(PeleaDelEstablo(
        peleador: f.name, rival: 'Alguien', liga: 'WOW', ano: m.year + 1, mes: 1, semana: 1, bolsa: 1000));
    bool lesionado = false;
    for (int i = 0; i < 400 && !lesionado; i++) {
      m.pendingEvent = null;
      s.fatiga = 100;
      m.advanceWeek();
      lesionado = s.lesionado;
    }
    expect(lesionado, isTrue, reason: 'al cien de fatiga, tarde o temprano');
    expect(m.parteDelGimnasio.any((x) => x.contains('lesiona')), isTrue);
  });

  test('quien se hunde se va del establo', () {
    final m = _conEstablo();
    final Fighter f = m.equipo.first;
    m.estadoEnElGimnasio(f.name).animo = 5;
    for (int i = 0; i < 16; i++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(m.esCompanero(f.name), isFalse);
  });

  test('la agenda se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _conEstablo();
    final Fighter suyo = m.equipo.first;
    m.agendaDelEstablo.add(PeleaDelEstablo(
        peleador: suyo.name, rival: 'Alguien', liga: 'WOW', ano: m.year + 1, mes: 2, semana: 4, titulo: true, bolsa: 900));
    await SaveGame.save(m);
    final c = await SaveGame.load();
    expect(c!.agendaDelEstablo.single.titulo, isTrue);
    expect(c.agendaDelEstablo.single.peleador, suyo.name);
  });
}
