// Entrenar un equipo en el reality y pelear al acabar contra el otro entrenador.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/reality.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/estrella.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(2);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('un equipo con ventaja gana más combates', () {
    expect(probDeTuEquipo(0), 0.5);
    expect(probDeTuEquipo(3), greaterThan(probDeTuEquipo(0)));
    expect(probDeTuEquipo(-3), lessThan(probDeTuEquipo(0)));
    expect(probDeTuEquipo(50), 0.8);
    expect(probDeTuEquipo(-50), 0.2);
  });

  test('en julio te lo proponen, pasan cosas en la casa y al final os peleáis', () async {
    final m = estrellaDeLaUfa(rank: 3);
    expect(avanzarHasta(m, () => m.pendingEvent?.title.startsWith('ENTRENADOR EN') ?? false, tope: 2400, rank: 3), isTrue);
    m.resolveEvent(optionA: true);
    final ScheduledFight sf = m.scheduledFight!;
    expect(sf.entrenadores, isTrue);
    expect(sf.opponent.rank, inInclusiveRange(1, 5));
    expect(m.asaltosDe(sf.opponent), 5);
    final TemporadaDeEntrenador t = m.temporadaEnLaCasa!;
    expect(t.rival, sf.opponent.name);

    await SaveGame.save(m);
    expect((await SaveGame.load())!.temporadaEnLaCasa!.toJson(), t.toJson());

    final List<String> vistos = [];
    for (int g = 0; g < 200 && m.temporadaEnLaCasa != null; g++) {
      final suceso = m.pendingEvent;
      if (suceso != null && const ['ELIGE TU EQUIPO', 'CÓMO ENTRENAS A TUS CHICOS', 'UNO QUIERE IRSE'].contains(suceso.title)) {
        vistos.add(suceso.title);
        m.resolveEvent(optionA: true);
      } else {
        m.pendingEvent = null;
      }
      m.historias.abiertas.clear();
      m.currentOffer = null;
      m.advanceWeek();
    }
    expect(m.temporadaEnLaCasa, isNull, reason: 'la temporada acaba');
    expect(vistos, ['ELIGE TU EQUIPO', 'CÓMO ENTRENAS A TUS CHICOS', 'UNO QUIERE IRSE']);
    expect((m.cuentasDelAno['Televisión'] ?? 0) + (m.cuentasAnoPasado['Televisión'] ?? 0), greaterThan(0));
    expect(m.anoDeEntrenadorEnLaCasa, greaterThan(0));
  });
}
