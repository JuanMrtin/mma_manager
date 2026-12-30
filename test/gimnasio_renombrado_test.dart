// Si tu gimnasio cambia de nombre, cambia en todas partes y se guarda.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
        striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
        power: 70, cardio: 70, chin: 70, discipline: 70,
        injuryProneness: 75, fightIq: 70, charisma: 60,
      ),
    );

void main() {
  test('el nombre nuevo se ve donde se mire y se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr()..renombrarGimnasio('gimnasio.barrio', 'Yo Gym');
    expect(starterGym.name, 'Yo Gym');
    expect(m.currentGym?.name, 'Yo Gym');
    await SaveGame.save(m);
    _mgr(); // otra partida no hereda el nombre
    expect(starterGym.name, 'Gimnasio Local (Tu Barrio)');
    final otra = await SaveGame.load();
    expect(otra?.currentGym?.name, 'Yo Gym');
  });
}
