// Los secretos nuevos y las fechas señaladas.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/en_casa.dart';
import 'package:mma_manager/huevos.dart';
import 'package:mma_manager/manager.dart';

import 'apoyo/inversiones.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('doce paseos con el perro dan el secreto, y se guarda la cuenta', () {
    final Manager m = carreraConDinero(dinero: 100000);
    m.adoptarPerro(0);
    for (int i = 0; i < kPaseosDeMejorAmigo; i++) {
      expect(m.unlockedAchievements, isNot(contains('mejor_amigo')));
      m.pasearPerro();
      m.year++; // otro mes para volver a sacarle
    }
    expect(m.unlockedAchievements, contains('mejor_amigo'));
    expect(Perro.fromJson(m.perro!.toJson())!.paseos, kPaseosDeMejorAmigo);
  });

  test('las cuentas: golpes, kilómetros y horas de jaula', () {
    final Manager m = carreraConDinero();
    m.checkAchievements();
    expect(m.unlockedAchievements, isNot(contains('martillo')));
    m
      ..golpesDados = kGolpesDeMartillo
      ..kmCorridos = kKmDeMaraton.toDouble()
      ..segundosEnLaJaula = kSegundosDeCasiVivir
      ..checkAchievements();
    expect(m.unlockedAchievements, containsAll(['martillo', 'maratoniano', 'casi_vives']));
  });

  test('todos los de cualquier deporte son secretos de la lista', () {
    final ids = {for (final d in kLogrosSecretos) d['id']};
    expect(ids, containsAll(kSecretosDeCualquierDeporte));
  });
}
