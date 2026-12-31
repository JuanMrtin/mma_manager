// El peso por etapas: cortar mal deja desgaste, cada vez cuesta más, el médico
// recomienda subir y arriba se empieza de cero.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/mundo.dart';

Manager _en() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: kLigero,
    striking: 80, grappling: 80, submissions: 80, takedownDefense: 80, power: 80, cardio: 80, chin: 80,
    discipline: 80, injuryProneness: 100, fightIq: 80, charisma: 70,
  )..wins = 10;
  return Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..money = 100000;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(5);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('las etapas: cada vez que se cruza un escalón', () {
    final m = _en();
    expect(m.etapaDelPeso, 0);
    m.cargaDePeso = 3;
    expect(m.etapaDelPeso, 1);
    m.cargaDePeso = 6;
    expect(m.etapaDelPeso, 2);
    m.cargaDePeso = 9;
    expect(m.etapaDelPeso, 3);
  });

  test('con desgaste, el mismo corte es más difícil y se recupera peor', () {
    final m = _en();
    m.currentFighter.currentWeightKg = 76.5;
    final antes = m.planDeCorte(1);
    m.cargaDePeso = 9;
    final despues = m.planDeCorte(1);
    expect(despues.prob, lessThan(antes.prob));
    expect(despues.jaula, lessThan(antes.jaula));
    expect(despues.cardio, greaterThan(antes.cardio));
  });

  test('en la tercera etapa el médico recomienda subir, una vez, y subir lo borra', () {
    final m = _en()..cargaDePeso = 9;
    m.pendingEvent = null;
    for (int i = 0; i < 40 && m.pendingEvent?.title != 'EL MÉDICO TE RECOMIENDA SUBIR'; i++) {
      m.pendingEvent = null;
      m.historias.abiertas.clear();
      m.currentOffer = null;
      m.scheduledFight = null;
      m.cargaDePeso = 9;
      m.advanceWeek();
    }
    expect(m.pendingEvent?.title, 'EL MÉDICO TE RECOMIENDA SUBIR');
    expect(m.medicoRecomendoSubir, isTrue);
    m.pendingEvent!.onOptionA(m);
    expect(m.currentFighter.weightClass, isNot(kLigero));
    expect(m.cargaDePeso, 0);
    expect(m.medicoRecomendoSubir, isFalse);
  });

  test('se guarda con la partida', () async {
    final m = _en()
      ..cargaDePeso = 7
      ..medicoRecomendoSubir = true;
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.cargaDePeso, 7);
    expect(otra.medicoRecomendoSubir, isTrue);
  });
}
