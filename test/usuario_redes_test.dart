// Tu @ en las redes: se elige al crear el peleador, se guarda y es con el que
// publicas. Sin elegir, sale de tu nombre.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Maximiliano Fernández', nickname: '', age: 22, weightClass: 'Lightweight (155 lbs)',
        striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
        power: 60, cardio: 60, chin: 60, discipline: 70,
        injuryProneness: 60, fightIq: 60, charisma: 60,
      ),
    );

void main() {
  test('el usuario se limpia: sin @, sin tildes ni espacios, como mucho 20', () {
    expect(Manager.normalizarUsuario('@Maxi_Fdez'), 'maxi_fdez');
    expect(Manager.normalizarUsuario('José Núñez'), 'josenunez');
    expect(Manager.normalizarUsuario('el.toro 99!'), 'el.toro99');
    expect(Manager.normalizarUsuario('a' * 30).length, 20);
  });

  test('sin elegir, tu @ sale de tu nombre; elegido, es el tuyo y se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final Manager m = _mgr();
    expect(m.tuArroba, '@maximilianofernandez');
    m.usuarioDeRedes = 'maxi.ko';
    expect(m.tuArroba, '@maxi.ko');
    m.playerPost('Listo para el sábado');
    expect(m.socialFeed.first.handle, '@maxi.ko');
    await SaveGame.save(m);
    expect((await SaveGame.load())!.tuArroba, '@maxi.ko');
  });
}
