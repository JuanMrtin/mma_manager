// Los mandos de la pelea: un solo botón para que corra y, al lado, x1 o x2.
// Corre sola hasta el descanso (ahí se elige qué hacer) y se puede parar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/main.dart' show FightScreen;
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/retransmision.dart' show BotonDeVelocidad;

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 40, takedownDefense: 85,
      power: 40, cardio: 85, chin: 95, discipline: 65,
      injuryProneness: 90, fightIq: 70, charisma: 60,
    );

void main() {
  setUp(() {
    FightScreen.correSola = true;
    FightScreen.velocidadElegida = 1;
  });
  tearDown(() {
    FightScreen.correSola = false;
    FightScreen.velocidadElegida = 1;
    sembrarAzar(null);
  });

  testWidgets('avanzar corre hasta el descanso, se para y va a x1 o x2', (t) async {
    sembrarAzar(3);
    t.view.physicalSize = const Size(360 * 3, 720 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.theme,
      home: FightScreen(playerFighter: _f('Juan Tester'), opponentFighter: _f('Rival Tester')),
    ));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('QUE SUENE LA CAMPANA'));
    await t.pump(const Duration(milliseconds: 300));

    // Un solo botón para avanzar, y la velocidad al lado.
    expect(find.byKey(const Key('avanzar')), findsOneWidget);
    expect(find.text('SIGUIENTE MINUTO'), findsNothing);
    expect(find.text('AVANZAR'), findsOneWidget);
    expect(find.text('x1'), findsOneWidget);
    await t.tap(find.byType(BotonDeVelocidad));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('x2'), findsOneWidget);
    expect(FightScreen.velocidadElegida, 2);

    // Corriendo se puede parar.
    await t.tap(find.byKey(const Key('avanzar')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('PAUSA'), findsOneWidget);
    await t.tap(find.byKey(const Key('avanzar')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('AVANZAR'), findsOneWidget);

    // Y sola llega al descanso, donde espera a que se elija.
    await t.tap(find.byKey(const Key('avanzar')));
    for (int i = 0; i < 80 && find.textContaining('DESCANSO').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 250));
      expect(t.takeException(), isNull);
    }
    await t.pump(const Duration(seconds: 2));
    expect(find.textContaining('DESCANSO'), findsOneWidget);
    expect(find.text('AVANZAR'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('AVANZAR'), findsOneWidget, reason: 'en el descanso no sigue sola');

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });
}
