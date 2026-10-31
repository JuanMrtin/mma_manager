// La partida guardada tiene que devolverte donde estabas.
//
// BUG REPRODUCIDO EN EMULADOR: firmé una pelea profesional, entrené medio
// camp, cerré la app y al volver el panel decía "Esperando la llamada de los
// promotores". `scheduledFight` no se serializaba, así que se perdían el
// rival, la fecha, la bolsa y todo el camp invertido — sin ningún aviso.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/save_game.dart';

Fighter _f(String nombre) => Fighter(
      name: nombre, nickname: '', age: 25,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70,
      power: 69, cardio: 71, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 65,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la pelea firmada sobrevive a cerrar y abrir la app', () async {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..fightsLeftOnContract = 3;
    m.currentLeagueOffer = null;

    final rival = _f('Iker Otero')..rank = 12;
    m.scheduledFight = ScheduledFight(rival, 4, 11, 2026, 1400);

    await SaveGame.save(m);
    final cargado = await SaveGame.load();

    expect(cargado, isNotNull, reason: 'la partida tiene que cargar');
    final sf = cargado!.scheduledFight;
    expect(sf, isNotNull,
        reason: 'perder la pelea firmada al cerrar la app tira a la basura '
            'el camp entero sin avisar');
    expect(sf!.opponent.name, 'Iker Otero');
    expect(sf.targetWeek, 4);
    expect(sf.targetMonth, 11);
    expect(sf.targetYear, 2026);
    expect(sf.basePurse, 1400);
  });

  test('sin pelea firmada se carga sin pelea, no revienta', () async {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true;
    m.currentLeagueOffer = null;
    m.scheduledFight = null;

    await SaveGame.save(m);
    final cargado = await SaveGame.load();

    expect(cargado, isNotNull);
    expect(cargado!.scheduledFight, isNull);
  });

  test('las ofertas pendientes también sobreviven', () async {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..currentContractPurse = 1400;

    m.currentOffer = FightOffer(_f('Retador')..rank = 8, 3, 5, 2027, 2600);
    m.currentLeagueOffer = LeagueOffer(
        availableLeagues.firstWhere((l) => l.acronym == 'CWL'), 4, 14000);

    await SaveGame.save(m);
    final c = (await SaveGame.load())!;

    expect(c.currentOffer?.opponent.name, 'Retador',
        reason: 'la oferta de pelea que ibas a aceptar no puede evaporarse');
    expect(c.currentOffer?.purse, 2600);
    expect(c.currentLeagueOffer?.league.acronym, 'CWL',
        reason: 'ni el contrato que tenías sobre la mesa');
    expect(c.currentLeagueOffer?.fights, 4);
  });

  test('lo básico de la carrera se conserva', () async {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..money = 24500
      ..fightsLeftOnContract = 2;
    m.currentFighter..wins = 7..losses = 2..kos = 4;
    m.currentLeagueOffer = null;

    await SaveGame.save(m);
    final c = (await SaveGame.load())!;

    expect(c.money, 24500);
    expect(c.fightsLeftOnContract, 2);
    expect(c.currentFighter.wins, 7);
    expect(c.currentFighter.losses, 2);
    expect(c.currentFighter.kos, 4);
    expect(c.isProfessional, isTrue);
  });
}
