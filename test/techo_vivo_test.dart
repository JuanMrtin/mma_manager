// El techo tarda en verse y se mueve con las primeras peleas, las grandes
// noches y cómo se trabaja cada año.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/techo_vivo.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo', nickname: '', age: 23, weightClass: 'Lightweight (155 lbs)',
        striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
        power: 60, cardio: 60, chin: 60, discipline: 60,
        injuryProneness: 75, fightIq: 60, charisma: 60,
      )..potentialCap = 85,
    );

FightRecord _r(String result, [String method = 'Decision']) =>
    FightRecord(opponentName: 'X', result: result, method: method, round: 1, leagueName: '', ano: 1, mes: 1, media: 60);

void main() {
  test('no se sabe hasta juntar peleas y trabajo, y ganar lo sube', () {
    final m = _mgr()..trainingSessions = 100;
    m.formarElTecho();
    expect(m.techoConocido, isFalse);
    expect(m.techoEnRango, isNotNull);
    final (int a, int b) = m.techoEnRango!;
    expect(85, inInclusiveRange(a, b));
    m.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r('W', 'KO')]);
    m.formarElTecho();
    expect(m.techoConocido, isTrue);
    expect(m.currentFighter.potentialCap, 85 + kTopeDeLaFormacion);
    expect(m.techoEnRango, isNull);
  });

  test('estrenarse perdiendo lo baja', () {
    final m = _mgr()..trainingSessions = 100;
    m.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r('L', 'KO')]);
    m.formarElTecho();
    expect(m.currentFighter.potentialCap, 85 - kTopeDeLaFormacion);
  });

  test('las grandes noches suben con tope al año', () {
    final m = _mgr();
    for (int i = 0; i < 6; i++) {
      m.granNoche(gano: true, titulo: true, rivalMedia: 80, tuMedia: 60, metodo: 'KO', asalto: 1, tresSeguidas: false);
    }
    expect(m.currentFighter.potentialCap, 85 + kTechoSubeAlAno);
  });

  test('un año de trabajo serio sube y uno sin entrenar baja', () {
    final m = _mgr()..trainingSessions = 10;
    m.mesDelTecho();
    m
      ..trainingSessions = 100
      ..year += 1
      ..mesDelTecho();
    expect(m.currentFighter.potentialCap, 86);
    m
      ..year += 1
      ..mesDelTecho();
    expect(m.currentFighter.potentialCap, 85);
  });

  test('se guarda, y una partida de antes que ya lo sabía lo sigue sabiendo', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr();
    m.consecuencias.formacion = 2;
    await SaveGame.save(m);
    expect((await SaveGame.load())?.consecuencias.formacion, 2);
  });
}
