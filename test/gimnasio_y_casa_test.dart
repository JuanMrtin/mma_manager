// Se vive donde se entrena: cambiar de gimnasio te muda y mudarte cambia de
// gimnasio.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/base.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gimnasios_de_la_partida.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/manager.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
        striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
        power: 70, cardio: 70, chin: 70, discipline: 70,
        injuryProneness: 75, fightIq: 70, charisma: 60,
      ),
    )..money = 100000;

Gym _g(String clave) => availableGyms.firstWhere((g) => g.clave == clave);

void main() {
  test('entrenar en Florida te lleva a vivir a Florida', () {
    final m = _mgr()..currentFighter.gainFollowers(2000000);
    expect(m.teMudasPor(_g('gimnasio.atlantic')), isTrue);
    final int antes = m.money;
    final int coste = m.costeDeIrA(_g('gimnasio.atlantic'));
    m.entrenarEn(_g('gimnasio.atlantic'));
    expect(m.currentGym?.clave, 'gimnasio.atlantic');
    expect(m.base.ciudad, 'Florida');
    expect(m.paisDeBase, 'EE.UU.');
    expect(m.money, antes - coste);
  });

  test('el de tu barrio está donde vivas', () {
    final m = _mgr();
    expect(m.teMudasPor(starterGym), isFalse);
    expect(m.teMudasPor(_g('gimnasio.zen')), isFalse, reason: 'Madrid es tu casa');
  });

  test('sin dinero para la mudanza no cambias', () {
    final m = _mgr()..money = 10;
    final Gym? antes = m.currentGym;
    m.entrenarEn(_g('gimnasio.tiger'));
    expect(m.currentGym?.clave, antes?.clave);
    expect(m.base.pais, 'España');
  });

  test('mudarte te cambia a un gimnasio de allí', () {
    final m = _mgr()..entrenarEn(_g('gimnasio.zen'));
    m.mudarseA(kBases.firstWhere((b) => b.id == 'phuket'));
    final suya = m.currentGym == null ? null : m.baseDelGimnasio(m.currentGym!);
    expect(suya == null || suya.ciudad == 'Phuket', isTrue);
  });
}
