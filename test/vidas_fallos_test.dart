// Lo que salió al jugar miles de carreras seguidas (tool/sim/vidas_test.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/vivir_del_deporte.dart';

const _peso = 'Lightweight (155 lbs)';

League _liga(String a) => availableLeagues.firstWhere((l) => l.acronym == a);

Manager _con({required int wins, int losses = 0, int rank = 99}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 26, weightClass: _peso,
    striking: 86, grappling: 86, submissions: 86, takedownDefense: 86,
    power: 86, cardio: 86, chin: 86, discipline: 80,
    injuryProneness: 1, fightIq: 86, charisma: 70,
  )
    ..rank = rank
    ..wins = wins
    ..losses = losses
    ..winStreak = wins;
  return Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));

  test('al juntar trozos no quedan dos puntos, «de el» ni «1 meses»', () {
    expect(pulir('Ficha Héctor Ruiz Jr..', 'es'), 'Ficha Héctor Ruiz Jr.');
    expect(pulir('Y entonces...', 'es'), 'Y entonces...');
    expect(pulir('Cae en cuartos de el Grand Prix de Rizen.', 'es'), 'Cae en cuartos del Grand Prix de Rizen.');
    expect(pulir('Durante 1 meses y 21 meses.', 'es'), 'Durante 1 mes y 21 meses.');
    expect(pulir('Han pasado 1 años.', 'es'), 'Ha pasado 1 año.');
    expect(pulir('For 1 months.', 'en'), 'For 1 month.');
    expect(pulir('de el Rey', 'pt'), 'de el Rey');
  });

  test('«Jr.» no es el apellido de nadie', () {
    expect(apellidoDe('Juan Pérez Jr.'), 'Pérez');
    expect(apellidoDe('Juan Pérez III'), 'Pérez');
    expect(apellidoDe('Pérez'), 'Pérez');
  });

  test('una agencia o un puesto de esquina no son una persona', () {
    Hecho de(String que) => Hecho(id: 1, cuando: 0, tipo: TipoDeHecho.juntos, quien: const [1, 2], org: '', peso: '', causa: 0, importancia: 2, datos: {'que': que});
    expect(esDePersonas(de('agente')), isFalse);
    expect(esDePersonas(de('esquina')), isFalse);
    expect(esDePersonas(de('compañero')), isTrue);
  });

  test('un profesional no se queda en el torneo amateur', () {
    final m = _con(wins: 0)
      ..currentLeague = _liga('IMAF')
      ..fightsLeftOnContract = 2
      ..currentLeagueOffer = null
      ..scheduledFight = null;
    m.soltarElAmateur();
    expect(m.currentLeague, isNull);
    expect(m.fightsLeftOnContract, 0);
  });

  test('a un 14-0 sin contrato no le llama la liga de entrada', () {
    for (int s = 0; s < 6; s++) {
      sembrarAzar(s);
      final m = _con(wins: 14);
      final League cbc = _liga('CBC');
      for (int i = 0; i < 14; i++) {
        m.currentFighter.history.add(FightRecord(opponentName: 'R$i', result: 'W', method: 'KO', round: 1, leagueName: cbc.name));
      }
      m
        ..currentLeague = null
        ..currentLeagueOffer = null;
      for (int i = 0; i < 60; i++) {
        m.advanceWeek();
        final o = m.currentLeagueOffer;
        if (o == null) continue;
        for (final x in [o, ...o.otras]) {
          expect(x.league.acronym, isNot('AFL'), reason: 'semilla $s');
        }
        m.currentLeagueOffer = null;
      }
    }
  });

  test('en la AFL, sin puesto no toca el campeón', () {
    for (int s = 0; s < 20; s++) {
      sembrarAzar(s);
      final League afl = _liga('AFL');
      final m = _con(wins: 3)
        ..currentLeague = afl
        ..fightsLeftOnContract = 4
        ..contractSize = 4
        ..currentContractPurse = afl.basePurse
        ..currentLeagueOffer = null;
      for (int i = 0; i < 3; i++) {
        m.currentFighter.history.add(FightRecord(opponentName: 'R$i', result: 'W', method: 'KO', round: 1, leagueName: afl.name));
      }
      for (int i = 0; i < 40 && m.currentOffer == null; i++) {
        m.advanceWeek();
        if (m.currentFighter.rank <= 3) break;
      }
      final o = m.currentOffer;
      if (o != null && !o.superpelea && m.currentFighter.rank > 3) expect(o.opponent.rank, isNot(0), reason: 'semilla $s');
    }
  });
}
