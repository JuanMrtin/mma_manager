// Medida, no test: lee todo lo que ponen las pestañas y las apps del móvil
// viviendo de otro deporte. DEPORTE (con comas), MESES jugados antes y SALIDA
// por variables de entorno.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/retirement_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/voz_de_deporte.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/apoyo/vida_de_deporte.dart';

void main() {
  final e = Platform.environment;
  final List<String> solo = (e['DEPORTE'] ?? 'judo,boxeo,jiujitsu').split(',');
  final Map<String, String> vistas = {};
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppPrefs.tutorialVisto = true;
  });
  tearDownAll(() => File(e['SALIDA'] ?? 'build/lector_pantallas.txt')
    ..createSync(recursive: true)
    ..writeAsStringSync([for (final x in vistas.entries) '${x.value} ${x.key}'].join('\n')));
  for (final d in Deporte.values.where((d) => solo.contains(d.name))) {
    testWidgets('leer ${d.name}', (t) async {
      t.view
        ..physicalSize = const Size(400, 9000)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      sembrarAzar(11);
      final m = vidaEn(d, edad: 21);
      JuegaSolo(m, 5).anos(1);
      m.pendingEvent = null;
      Future<void> espera([int n = 25]) async {
        for (int i = 0; i < n; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        t.takeException();
      }

      void lee(String donde) {
        for (final r in t.widgetList<RichText>(find.byType(RichText))) {
          final String s = r.text.toPlainText().replaceAll('\n', ' / ').trim();
          if (s.length < 3 || r.text.style?.fontFamily == 'MaterialIcons') continue;
          final String k = s.replaceAll(RegExp(r'\d+'), '#');
          vistas.putIfAbsent(k, () => '${ajenaA(d, s) == null ? '' : '¡${ajenaA(d, s)}! '}[${d.name}/$donde]');
        }
      }

      await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: HomeScreen(manager: m)));
      await espera();
      final int n = find.byType(CeldaNav).evaluate().length;
      for (int i = 0; i < n; i++) {
        await t.tap(find.byType(CeldaNav).at(i), warnIfMissed: false);
        await espera();
        for (int v = 0; v < 6; v++) {
          final cerradas = find.byType(SeccionPlegable).evaluate().length;
          if (v >= cerradas) break;
          await t.tap(find.byType(SeccionPlegable).at(v), warnIfMissed: false);
          await espera(6);
          lee('pestaña $i');
        }
        lee('pestaña $i');
      }
      await t.tap(find.byKey(const Key('botonMovil')));
      await espera(10);
      lee('móvil');
      final Set<String> hechas = {};
      for (int p = 0; p < 4; p++) {
        for (int v = 0; v < 12; v++) {
          final apps = find
              .byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('app-') && !hechas.contains((w.key! as ValueKey<String>).value))
              .evaluate()
              .map((x) => (x.widget.key! as ValueKey<String>).value)
              .toList();
          if (apps.isEmpty) break;
          final String app = apps.first;
          hechas.add(app);
          await t.tap(find.byKey(Key(app)).first, warnIfMissed: false);
          await espera();
          lee(app);
          final tabs = find.byType(Tab).evaluate().length;
          for (int k = 1; k < tabs; k++) {
            await t.tap(find.byType(Tab).at(k), warnIfMissed: false);
            await espera(8);
            lee(app);
          }
          t.state<NavigatorState>(find.byType(Navigator).last).popUntil((r) => r.isFirst);
          await espera(8);
        }
        if (find.byKey(const Key('paginasApps')).evaluate().isEmpty) break;
        await t.drag(find.byKey(const Key('paginasApps')), const Offset(-320, 0), warnIfMissed: false);
        await espera(8);
      }
      vistas['APPS ${d.name}: $hechas'] = '';
      // Y la despedida.
      m.retire('Se acabó.', voluntaria: true);
      await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: RetirementScreen(resumen: m.buildCareerSummary(), manager: m)));
      await espera(10);
      for (int v = 0; v < 8; v++) {
        if (v >= find.byType(SeccionPlegable).evaluate().length) break;
        await t.tap(find.byType(SeccionPlegable).at(v), warnIfMissed: false);
        await espera(6);
      }
      lee('retirada');
    });
  }
}
