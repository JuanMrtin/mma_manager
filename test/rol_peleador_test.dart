// Peleador y promotor a la vez (vuelves de la retirada con la promotora
// abierta). Aviso del jugador: "una vez entro en la pantalla de promotor
// intento meterme en la de peleador y no me sale". La partida se abría en los
// negocios y elegir "Peleador" intentaba volver atrás sin nada detrás.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart' show pantallaDeLaPartida;
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/selector_de_rol.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _peleadorConPromotora() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(
      name: 'P',
      currentFighter: Fighter(
          name: 'Rolando Prueba', nickname: '', age: 30, weightClass: 'Lightweight (155 lbs)',
          striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70,
          discipline: 65, injuryProneness: 70, fightIq: 70, charisma: 60))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 250000
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  m.segundaVida = SegundaVida(desde: m.year, fama: 60);
  m.empezarComoPromotor();
  m.pendingEvent = null;
  return m;
}

Future<void> _montar(WidgetTester t, Widget pantalla) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: pantalla));
  for (int i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

/// La hoja de los oficios sube animada: se deja llegar arriba.
Future<void> _hoja(WidgetTester t) async {
  for (int i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({'tutorialVisto': true}));

  test('peleando con una promotora, la partida se abre en tu carrera', () {
    final m = _peleadorConPromotora();
    expect(m.isRetired, isFalse);
    expect(m.segundaVida?.promotora?.activa, isTrue);
    expect(rolesDe(m), containsAll([Rol.peleador, Rol.promotora]));
    expect(pantallaDeLaPartida(m), isA<HomeScreen>());
  });

  // Aviso del jugador en la web (1.0.0+7): 0-0, recarga y se abre "Fuera de la
  // jaula" sin ningún negocio. La segunda vida se crea sola en cuanto algo la
  // toca, así que tenerla no quiere decir haber dejado de pelear.
  test('con la segunda vida creada y sin negocios, un peleador en activo vuelve a su carrera', () {
    final m = Manager(
        name: 'P',
        currentFighter: Fighter(
            name: 'Rolando Prueba', nickname: '', age: 22, weightClass: 'Lightweight (155 lbs)',
            striking: 50, grappling: 50, submissions: 50, takedownDefense: 50, power: 50, cardio: 50, chin: 50,
            discipline: 65, injuryProneness: 70, fightIq: 50, charisma: 50))
      ..initGlobalFighters(generateDatabase());
    m.segundaVida = SegundaVida(desde: m.year, fama: 17);
    expect(m.currentFighter.wins + m.currentFighter.losses, 0);
    expect(pantallaDeLaPartida(m), isA<HomeScreen>());
  });

  testWidgets('del gimnasio a la promotora y de vuelta, con el selector de rol', (t) async {
    final m = _peleadorConPromotora();
    await _montar(t, HomeScreen(manager: m));
    expect(find.byKey(const Key('selectorDeRol')), findsOneWidget);

    await t.tap(find.byKey(const Key('selectorDeRol')));
    await _hoja(t);
    await t.tap(find.byKey(Key('rol-${Rol.promotora.name}')).last);
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byType(DespuesScreen), findsOneWidget);
    expect(t.takeException(), isNull);

    await t.tap(find.byKey(const Key('selectorDeRol')).last);
    await _hoja(t);
    await t.tap(find.byKey(Key('rol-${Rol.peleador.name}')).last);
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byType(DespuesScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('una partida de antes abierta en los negocios también vuelve al peleador', (t) async {
    final m = _peleadorConPromotora();
    await _montar(t, DespuesScreen(manager: m));
    await t.tap(find.byKey(const Key('selectorDeRol')));
    await _hoja(t);
    await t.tap(find.byKey(Key('rol-${Rol.peleador.name}')).last);
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byType(DespuesScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
