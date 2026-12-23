// Undécima tanda: los entrenadores rivales y los duelos
// (lib/entrenadores_rivales.dart), la noche después de la pelea y la pared
// del gimnasio.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/entrenadores_rivales.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    );

Manager _pro() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..fightsLeftOnContract = 5
    ..money = 50000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  return m;
}

void main() {
  test('cada peleador tiene su entrenador: de élite en las grandes, siempre el mismo', () {
    final a = entrenadorDe('Alguien', prestigio: 99);
    expect(a.elite, isTrue);
    expect(entrenadorDe('Alguien', prestigio: 99).nombre, a.nombre);
    final b = entrenadorDe('Otro Cualquiera', prestigio: 30);
    expect(b.elite, isFalse);
    expect(b.nombre.split(' '), hasLength(2));
    expect(b.gimnasio, isNotEmpty);
    final m = _pro();
    final Fighter deLaUfa = m.mundo.firstWhere((f) => ligaDeEtiqueta(f.leagueTag) == 'UFA');
    expect(m.entrenadorDelRival(deLaUfa).elite, isTrue);
  });

  test('entrenando, cada pelea es un duelo contra el entrenador de enfrente', () {
    final m = _pro();
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(3)).first);
    m
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final Fighter rival = m.mundo.firstWhere((f) => ligaDeEtiqueta(f.leagueTag) == 'UFA');
    final EntrenadorRival c = m.entrenadorDelRival(rival);
    m.calificarPelea(resultado: 'W', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: rival.name);
    expect(m.duelosDeEntrenador[c.nombre], [1, 0]);
    expect(m.socialNewsFeed.any((n) => n.contains('Duelo de entrenadores')), isTrue);
    expect(m.hitos.any((h) => h.tipo == TipoHito.entrenador && h.titulo.contains('élite')), isTrue);
    m.pendingEvent = null;
    m.calificarPelea(resultado: 'L', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: rival.name);
    expect(m.duelosDeEntrenador[c.nombre], [1, 1]);
  });

  test('la noche después: celebrar o descansar; tras perder, el vídeo o desconectar', () {
    final m = _pro();
    m.calificarPelea(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: 'X');
    expect(m.pendingEvent?.title, 'La noche después');
    final int moral = (m.currentFighter..morale = 50).morale;
    m.fatigue = 30;
    m.pendingEvent!.onOptionB(m);
    expect(m.fatigue, 15);
    expect(m.currentFighter.morale, moral + 2);

    m.pendingEvent = null;
    m.calificarPelea(resultado: 'L', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: 'Y');
    final ev = m.pendingEvent!;
    expect(ev.optionA, contains('vídeo'));
    final int disciplina = m.currentFighter.discipline;
    ev.onOptionA(m);
    expect(m.currentFighter.discipline, disciplina + 1);
  });

  test('la pared del gimnasio: tus cinturones y los de tu gente', () {
    final m = _pro();
    m.companeros.clear(); // a veces ya entrena un campeón contigo
    expect(m.paredDelGimnasio, isEmpty);
    m.currentFighter.history.insert(
        0, FightRecord(opponentName: 'X', result: 'W', method: 'DEC', round: 5, leagueName: 'AFL', porTitulo: true));
    expect(m.paredDelGimnasio.single.$1, contains('campeón de AFL'));
    final Fighter campeon = m.mundo.firstWhere((f) => f.rank == 0);
    m.companeros.add(campeon.name);
    expect(m.paredDelGimnasio.map((p) => p.$1), contains(campeon.name));
  });

  test('los duelos se guardan', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _pro();
    m.duelosDeEntrenador = {'Víctor Salas': [2, 1]};
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.duelosDeEntrenador['Víctor Salas'], [2, 1]);
  });
}
