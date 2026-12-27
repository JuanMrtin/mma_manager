// El Cinturón del Pueblo: fuera del ranking, entre los golpeadores que más
// tiran, a cinco asaltos y por una bolsa grande.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/titulos.dart';

import 'apoyo/estrella.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(9);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('en abril la UFA lo monta; se acepta, son cinco asaltos y no mueve el ranking', () {
    final m = estrellaDeLaUfa();
    expect(avanzarHasta(m, () => m.pendingEvent?.title == 'CINTURÓN DEL PUEBLO'), isTrue);
    m.resolveEvent(optionA: true);
    final ScheduledFight sf = m.scheduledFight!;
    expect(sf.pueblo, isTrue);
    expect(sf.opponent.rank, isNot(0));
    expect(m.asaltosDe(sf.opponent), 5);
    expect(m.pesajeDeTitulo, isTrue);
    expect(m.esPeleaPorTitulo(sf.opponent), isFalse);
    expect(sf.basePurse, greaterThan(300000));

    final int puesto = m.currentFighter.rank;
    m.resolveProfessionalFight(
        opponent: sf.opponent, playerWon: true, isDraw: false, winMethod: 'KO', round: 2,
        finalPurse: sf.basePurse, originalContractSize: 10);
    expect(m.tienesElCinturonDelPueblo, isTrue);
    expect(m.currentFighter.rank, puesto, reason: 'no es el cinturón de la división');
    expect(m.palmares.map((p) => p.titulo), contains(kCinturonDelPueblo));

    // Perderlo se lo lleva el otro.
    final rival = sf.opponent;
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 100000)..pueblo = true;
    m.resolveProfessionalFight(
        opponent: rival, playerWon: false, isDraw: false, winMethod: 'DEC', round: 5,
        finalPurse: 100000, originalContractSize: 10);
    expect(m.duenoDelPueblo, rival.name);
    expect(m.currentFighter.rank, puesto);
  });

  test('al dejar la UFA se queda libre, y se guarda', () async {
    final m = estrellaDeLaUfa();
    m.duenoDelPueblo = 'Yo';
    m.defensasDelPueblo = 2;
    await SaveGame.save(m);
    final Manager c = (await SaveGame.load())!;
    expect(c.duenoDelPueblo, 'Yo');
    expect(c.defensasDelPueblo, 2);
    m.retire('Lo dejo.', voluntaria: true);
    expect(m.isRetired, isTrue);
  });
}
