// Un móvil pequeño de verdad: 360 x 640 dp. Cada pantalla rediseñada tiene que
// pintarse ahí sin desbordar; un desborde en release se ve como una franja rota.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_editor_screen.dart';
import 'package:mma_manager/retirement_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: 'El Test', age: 27,
      weightClass: 'Light Heavyweight (205 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 65,
      injuryProneness: 70, fightIq: 72, charisma: 60,
    );

Manager _mgr() => Manager(name: 'P', currentFighter: _f('Maximiliano Fernández de la Vega'))
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..money = 2500000
  ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
  ..fightsLeftOnContract = 3
  ..contractSize = 4
  ..currentContractPurse = 150000;

Future<void> _montar(WidgetTester t, Widget pantalla) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: pantalla));
  await t.pump(const Duration(milliseconds: 500));
}

void _sinDesbordes(WidgetTester t, String donde) {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$donde: $e');
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('menú', (t) async {
    await _montar(t, const MainMenuScreen());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(seconds: 1));
    _sinDesbordes(t, 'menú');
  });

  testWidgets('creación, paso a paso', (t) async {
    await _montar(t, const CharacterCreationScreen());
    _sinDesbordes(t, 'dificultad');
    await t.tap(find.text('SIGUIENTE'));
    await t.pump(const Duration(milliseconds: 500));
    _sinDesbordes(t, 'identidad');
    await t.enterText(find.byType(TextField).first, 'Nombre');
    await t.pump();
    await t.tap(find.text('SIGUIENTE'));
    await t.pump(const Duration(milliseconds: 500));
    _sinDesbordes(t, 'estilo');
    await t.tap(find.text('SIGUIENTE'));
    await t.pump(const Duration(milliseconds: 500));
    _sinDesbordes(t, 'puntos');
  });

  testWidgets('ajustes', (t) async {
    await _montar(t, const SettingsScreen());
    _sinDesbordes(t, 'ajustes');
  });

  testWidgets('editor de nombres', (t) async {
    await _montar(t, const NameEditorScreen());
    _sinDesbordes(t, 'editor');
  });

  testWidgets('retirada', (t) async {
    await _montar(t, RetirementScreen(resumen: _mgr().buildCareerSummary()));
    _sinDesbordes(t, 'retirada');
  });

  testWidgets('pelea', (t) async {
    await _montar(t, FightScreen(
      playerFighter: _f('Maximiliano Fernández de la Vega'),
      opponentFighter: _f('Constantinopolitano Papadopoulos'),
      cartel: 'Pelea por el título',
    ));
    _sinDesbordes(t, 'cartel');
    await t.tap(find.text('QUE SUENE LA CAMPANA'));
    await t.pump(const Duration(milliseconds: 300));
    for (int i = 0; i < 5; i++) {
      if (find.text('SIGUIENTE MINUTO').evaluate().isEmpty) break;
      await t.tap(find.text('SIGUIENTE MINUTO'), warnIfMissed: false);
      await t.pump(const Duration(seconds: 2));
    }
    _sinDesbordes(t, 'combate');
  });

  testWidgets('las cuatro pestañas', (t) async {
    await _montar(t, HomeScreen(manager: _mgr()));
    _sinDesbordes(t, 'inicio');
    for (final pestana in ['PELEADOR', 'GIMNASIO', 'RANKING']) {
      await t.tap(find.text(pestana));
      await t.pump(const Duration(milliseconds: 400));
      _sinDesbordes(t, pestana);
    }
  });

  testWidgets('el móvil y todas sus apps', (t) async {
    await _montar(t, HomeScreen(manager: _mgr()));
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    _sinDesbordes(t, 'móvil');
    for (final id in [
      'prensa', 'redes', 'marcas', 'banco', 'promotora', 'agente', 'esquina',
      'negocios', 'clinica', 'agenda', 'logros', 'archivo', 'guia', 'ajustes',
    ]) {
      await t.tap(find.byKey(Key('app-$id')), warnIfMissed: false);
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      _sinDesbordes(t, id);
      t.state<NavigatorState>(find.byType(Navigator).last).pop();
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
  });
}
