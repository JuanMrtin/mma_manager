// Entrenando, la promotora, la agencia y la mesa se abren también desde la app
// Negocios del móvil (antes solo había una fila al final del Inicio y no se
// encontraba).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _libre() {
  final m = Manager(
    name: 'P',
    currentFighter: Fighter(
      name: 'Entrenador Libre', nickname: '', age: 44, weightClass: 'Lightweight (155 lbs)',
      striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
      power: 60, cardio: 60, chin: 60, discipline: 70,
      injuryProneness: 60, fightIq: 60, charisma: 60,
    ),
  );
  final e = entrenadorLibre(nombre: 'Entrenador Libre', edad: 44, pasado: PasadoDeEntrenador.veterano, especialidad: 'lucha', ano: m.year);
  m
    ..initGlobalFighters(generateDatabase())
    ..rellenarPlantillas()
    ..ponerMundoAlDia()
    ..empezarComoEntrenadorLibre(e, pais: 'España');
  return m;
}

void main() {
  testWidgets('entrenando, la app Negocios lleva a montar una promotora', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(360 * 3, 740 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final Manager m = _libre()..money = 500000;
    expect(m.entrenador, isNotNull);
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: HomeScreen(manager: m)));
    for (int i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final Finder icono = find.byKey(const Key('app-dinero'));
    for (int i = 0; i < 3 && icono.evaluate().isEmpty; i++) {
      await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
      await t.pumpAndSettle();
    }
    await t.tap(icono, warnIfMissed: false);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.tap(find.byKey(const Key('dinero_invertir')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.ensureVisible(find.byKey(const Key('inversiones_academia')));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.byKey(const Key('inversiones_academia')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final Finder boton = find.byKey(const Key('negociosFueraDelGimnasio'));
    expect(boton, findsOneWidget);
    await t.tap(boton);
    for (int i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(DespuesScreen), findsOneWidget);
    expect(find.byKey(const Key('montarPromotora')), findsWidgets);
  });
}
