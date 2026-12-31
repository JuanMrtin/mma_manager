// El perro de casa y las vacaciones.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/en_casa.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mi_vida_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('el perro entra en casa, se pasea una vez al mes y envejece', () async {
    final Manager m = carreraConDinero(dinero: 100000);
    expect(m.adoptarPerro(1), contains('Luna'));
    expect(m.money, 100000 - kCosteDelPerro);
    expect(m.pasearPerro(), isNotEmpty);
    expect(m.puedesPasearlo, isFalse);
    m.year += 30;
    m.mesDelPerro();
    expect(m.perro, isNull, reason: 'los perros no viven tanto');
    final p = Perro(nombre: 'Max', color: 2, llegada: 100);
    expect(Perro.fromJson(p.toJson())!.nombre, 'Max');
  });

  test('las vacaciones descansan, cuestan y no se repiten enseguida', () async {
    final Manager m = carreraConDinero(dinero: 100000);
    m.fatigue = 70;
    final int antes = m.currentAbsWeek;
    expect(m.porQueNoHayVacaciones, isNull);
    final String dice = m.irseDeVacaciones(Vacaciones.playa);
    expect(dice, isNotEmpty);
    expect(m.fatigue, 0);
    expect(m.currentAbsWeek, greaterThan(antes));
    expect(m.money, lessThan(100000));
    expect(m.porQueNoHayVacaciones, isNotNull);
  });

  testWidgets('Mi vida: el perro y las vacaciones, a 360', (t) async {
    await t.runAsync(fuentesDeVerdad);
    final Manager m = carreraConDinero(dinero: 100000);
    t.view.physicalSize = const Size(720, 1500);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.theme,
      builder: enmarcada,
      home: Scaffold(body: MiVida(manager: m, alCambiar: () {})),
    ));
    await t.pump(const Duration(seconds: 1));
    await t.scrollUntilVisible(find.byKey(const Key('perro_0')), 200, scrollable: find.byType(Scrollable).first);
    // Con la fuente ancha de las pruebas puede quedar construido pero fuera de la vista.
    await t.ensureVisible(find.byKey(const Key('perro_0')));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byKey(const Key('perro_0')));
    await t.pump(const Duration(seconds: 1));
    expect(m.perro, isNotNull);
    await t.scrollUntilVisible(find.byKey(const Key('vacaciones_viaje')), 200, scrollable: find.byType(Scrollable).first);
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
    await foto(t, 'casa', 'mi_vida');
  });
}
