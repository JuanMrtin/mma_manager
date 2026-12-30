// Tu gimnasio propio: la obra, la mejora, los técnicos y las instalaciones,
// y la app Cuentas.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/phone/apps_de_oficio.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/widgets/kit.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

Future<void> _esperar(WidgetTester t, [int n = 8]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

void _movil(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2340);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

Future<void> _fin(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 6));
}

void main() {
  setUpAll(fuentesDeVerdad);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.setTutorialVisto(true);
    Tutorial.instancia.saltar();
  });

  testWidgets('tu personal: varios a la vez', (t) async {
    _movil(t);
    final m = carreraConDinero(dinero: 640000);
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, builder: enmarcada, home: HomeScreen(manager: m)));
    await _esperar(t);
    await t.tap(find.text('GIMNASIO'));
    await _esperar(t);
    final Finder panel = find.byKey(const Key('selectorStaff'));
    await t.scrollUntilVisible(panel, 300,
        scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first);
    await _esperar(t);
    await t.tap(panel);
    await _esperar(t, 14);
    final Finder primero = find.byKey(const Key('contratar-Coach Mendoza'));
    await t.ensureVisible(primero);
    await _esperar(t);
    await t.tap(primero);
    await _esperar(t, 14);
    await foto(t, 'gimnasio', '9_personal');
    expect(m.personal, hasLength(1));
    await _fin(t);
  });

  testWidgets('tu gimnasio: se ahorra, se construye y se llena', (t) async {
    _movil(t);
    final m = carreraConDinero(dinero: 640000);
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, builder: enmarcada, home: HomeScreen(manager: m)));
    await _esperar(t);
    await t.tap(find.text('GIMNASIO'));
    await _esperar(t);
    final Finder entrada = find.byKey(const Key('tuAcademia'));
    await t.scrollUntilVisible(entrada, 300,
        scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first);
    await _esperar(t);
    await t.tap(entrada);
    await _esperar(t, 14);
    expect(find.byKey(const Key('construirTuGimnasio')), findsOneWidget);
    await foto(t, 'gimnasio', '1_ahorrando');
    await t.tap(find.byKey(const Key('cerrarTuGimnasio')));
    await _esperar(t, 14);

    m.money = 3000000;
    await t.tap(entrada);
    await _esperar(t, 14);
    final Finder construir =
        find.descendant(of: find.byKey(const Key('construirTuGimnasio')), matching: find.byType(CtaButton));
    await t.ensureVisible(construir);
    await _esperar(t);
    await foto(t, 'gimnasio', '2_ya_puedes');
    await t.tap(construir);
    await _esperar(t, 12);
    await foto(t, 'gimnasio', '3_obra');
    final Finder si =
        find.descendant(of: find.byKey(const Key('dialogoDeConstruir')), matching: find.text('CONSTRUIR'));
    await t.ensureVisible(si);
    await _esperar(t);
    await t.tap(si);
    await _esperar(t, 14);
    expect(m.playerGym, isNotNull);

    await t.tap(find.byKey(const Key('tuGimnasio_local')));
    await _esperar(t, 12);
    expect(find.byKey(const Key('mejoraDeTuGimnasio')), findsOneWidget);
    await foto(t, 'gimnasio', '4_local');

    await t.tap(find.byKey(const Key('tuGimnasio_tecnicos')));
    await _esperar(t, 12);
    await t.tap(find.byKey(const Key('academia-Entrenadores')));
    await _esperar(t, 14);
    await foto(t, 'gimnasio', '5_contratar');
    // El botón de la cabecera de detrás dice lo mismo: el del diálogo.
    await t.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('CONTRATAR')).first);
    await _esperar(t, 14);
    expect(m.playerGym!.coaches, hasLength(1));
    if (find.byType(AlertDialog).evaluate().isNotEmpty) {
      Navigator.of(t.element(find.byType(AlertDialog))).pop();
      await _esperar(t, 12);
    }
    await foto(t, 'gimnasio', '6_tecnicos');

    await t.tap(find.byKey(const Key('tuGimnasio_local')));
    await _esperar(t, 12);
    final Finder instalar = find.byKey(const Key('academia-Instalaciones'));
    await t.scrollUntilVisible(instalar, 300,
        scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last);
    await _esperar(t);
    await t.tap(instalar);
    await _esperar(t, 14);
    await foto(t, 'gimnasio', '7_instalar');
    expect(t.takeException(), isNull);
    await _fin(t);
  });

  testWidgets('las cuentas del año, con lo que entra y lo que sale', (t) async {
    _movil(t);
    final m = carreraConDinero()
      ..cuentasDelAno = {
        'Bolsas': 120000,
        'Patrocinios': 30000,
        'Gimnasio': -24000,
        'Coste de vida': -18000,
        'Impuestos': -36000,
      };
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, builder: enmarcada, home: Scaffold(body: AppCuentas(manager: m))));
    await _esperar(t, 14);
    await foto(t, 'gimnasio', '8_cuentas');
    expect(t.takeException(), isNull);
    await _fin(t);
  });
}
