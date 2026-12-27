// Un sparring que pelea como tu rival: cuesta dinero y cansancio, y en la jaula
// te pilla menos por sorpresa.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/estrella.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(4);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  Manager conPelea({int semanas = 8}) {
    final m = estrellaDeLaUfa();
    final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 2);
    int s = m.week, mes = m.month, a = m.year;
    for (int i = 0; i < semanas; i++) {
      if (++s > 15) {
        s = 1;
        if (++mes > 12) {
          mes = 1;
          a++;
        }
      }
    }
    m.scheduledFight = ScheduledFight(rival, s, mes, a, 120000);
    return m;
  }

  test('cuesta una parte de la bolsa, cansa y ayuda contra ese rival', () async {
    final m = conPelea();
    expect(m.puedesTraerSuDoble, isTrue);
    expect(m.costeDelSparringImitador, 10000);
    final double antes = m.castigoFormaJugador;
    final int dinero = m.money;
    final double fatiga = m.fatigue;
    m.traerSuDoble();
    expect(m.money, dinero - 10000);
    expect(m.fatigue, fatiga + kFatigaDelDoble);
    expect(m.entrenasContraSuDoble, isTrue);
    expect(m.castigoFormaJugador, closeTo(antes - kVentajaDelDoble, 1e-9));
    expect(m.puedesTraerSuDoble, isFalse, reason: 'una vez por pelea');

    await SaveGame.save(m);
    expect((await SaveGame.load())!.entrenasContraSuDoble, isTrue);

    // Si cambia el rival, ese sparring ya no vale.
    final otro = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 5);
    final sf = m.scheduledFight!;
    m.scheduledFight = ScheduledFight(otro, sf.targetWeek, sf.targetMonth, sf.targetYear, sf.basePurse)..sparringDe = sf.sparringDe;
    expect(m.entrenasContraSuDoble, isFalse);
    expect(m.puedesTraerSuDoble, isTrue);
  });

  test('sin dinero o sin tiempo, no', () {
    final m = conPelea();
    m.money = 100;
    expect(m.traerSuDoble(), startsWith('No te llega'));
    expect(m.money, 100);
    expect(conPelea(semanas: 1).puedesTraerSuDoble, isFalse);
  });
}
