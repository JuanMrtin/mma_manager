// Aviso del jugador: "he creado una academia y le he puesto todo; me cuesta
// 69.000 al mes, pero no me deja avanzar días entrenando fuera del campamento.
// Descansando sí, y dinero tengo".
//
// Construir la academia deja `currentGym` en null a propósito, para no cobrar
// dos cuotas, y entrenar exigía tener ese gimnasio de alquiler. Fallaba en
// silencio.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/manager.dart';

Manager _conAcademia() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
    striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
    power: 70, cardio: 70, chin: 70, discipline: 80,
    injuryProneness: 90, fightIq: 70, charisma: 70,
  );
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 3000000;
  m.currentGym = starterGym;
  m.currentFighter.initSubSkills();
  expect(m.buildPlayerGym('Academia Propia'), contains('abierto'));
  return m;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('con academia propia se entrena fuera del campamento', () {
    final m = _conAcademia();
    expect(m.currentGym, isNull, reason: 'el de alquiler se deja: no se pagan dos cuotas');
    expect(m.motivoParaNoEntrenar([kJab]), isNull);

    final int antes = m.currentAbsWeek;
    final String r = m.trainSubSkills([kJab]);
    expect(r, isNot(contains('gimnasio')));
    // La sesión se hace (con o sin mejora, o con una lesión de entreno) y pasan
    // los dos días. La fatiga no sirve de prueba: la recuperación del mismo
    // avance puede dejarla en 0.
    expect(r, anyOf(contains('Buena sesion'), contains('Sesión de 2 días'), contains('LESIÓN')));
    if (!r.contains('LESIÓN')) {
      expect(m.currentAbsWeek, greaterThan(antes), reason: 'entrenar avanza dos días');
    }
  });

  test('sin ningún gimnasio se dice por qué no se puede', () {
    final m = _conAcademia()..playerGym = null;
    expect(m.motivoParaNoEntrenar([kJab]), 'Únete a un gimnasio primero.');
  });
}
