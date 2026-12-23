// La pantalla de realismo (lib/realismo_screen.dart): perfiles, pieza a pieza,
// lo que arrastra un cambio y las configuraciones guardadas, a 360 y en los
// tres idiomas. Con CAPTURAS=1 deja PNG en build/capturas/realismo.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/main.dart' show SettingsScreen;
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/realismo_de_la_partida.dart';
import 'package:mma_manager/realismo_guardado.dart';
import 'package:mma_manager/realismo_screen.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();

Future<void> _fuentes() async {
  for (final (familia, archivos) in [
    ('Oswald', ['Oswald-Regular', 'Oswald-Medium', 'Oswald-SemiBold', 'Oswald-Bold']),
    ('Roboto', ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold', 'Roboto-Black']),
  ]) {
    final loader = FontLoader(familia);
    for (final a in archivos) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$a.ttf').readAsBytesSync())));
    }
    await loader.load();
  }
  final String ruta = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())))).load();
  }
}

Future<void> _pon(WidgetTester tester, Widget w, {double alto = 640}) async {
  tester.view
    ..physicalSize = Size(360 * 2, alto * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.theme,
    debugShowCheckedModeBanner: false,
    builder: (_, child) => RepaintBoundary(key: _marco, child: child),
    home: w,
  ));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _foto(WidgetTester tester, String nombre) async {
  if (!_capturas) return;
  for (int i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 150));
  }
  await tester.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('build/capturas/realismo/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

Future<void> _ir(WidgetTester tester, String clave) async {
  // Lo de más abajo no está hecho hasta que se llega.
  for (int i = 0; i < 25 && find.byKey(Key(clave)).evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).last, const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 60));
  }
  await tester.ensureVisible(find.byKey(Key(clave)));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(Key(clave)));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<Manager> _abrir() async {
  sembrarAzar(3);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  await AppPrefs.cargar();
  await AppPrefs.setTutorialVisto(true);
  return (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..currentLeagueOffer = null
    ..scheduledFight = null
    ..injuredWeeks = 0;
}

void main() {
  setUpAll(_fuentes);
  setUp(SeccionPlegable.abiertas.clear);
  tearDown(() async {
    sembrarAzar(null);
    await setLang('es');
  });

  testWidgets('entera, con todo abierto y en los tres idiomas', (tester) async {
    SharedPreferences.setMockInitialValues({});
    for (final idioma in ['es', 'en', 'pt']) {
      await setLang(idioma);
      for (final p in [Perfil.rapida, Perfil.hiperrealista]) {
        SeccionPlegable.abiertas
          ..clear()
          ..addAll({for (final a in Apartado.values) 'realismo_${a.name}': true});
        await _pon(tester, RealismoScreen(key: UniqueKey(), config: ConfiguracionDeRealismo(origen: p)), alto: 9000);
        expect(tester.takeException(), isNull, reason: '$idioma ${p.name}');
        for (final s in kOpciones.keys) {
          expect(find.byKey(Key('realismo_${s.name}')), findsOneWidget, reason: s.name);
        }
      }
    }
  });

  testWidgets('elegir un perfil, tocar una pieza y ver lo que arrastra', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = ConfiguracionDeRealismo();
    await _pon(tester, RealismoScreen(config: c));
    await _foto(tester, 'perfiles');
    await _ir(tester, 'perfil_hiperrealista');
    expect(c.perfil, Perfil.hiperrealista);
    await _ir(tester, 'apartado_vida');
    await _foto(tester, 'vida');
    await _ir(tester, 'realismo_vida_activo');
    expect(find.text('ESO ARRASTRA MÁS COSAS'), findsOneWidget);
    await _foto(tester, 'arrastra');
    await tester.tap(find.text('Dejarlo como está'.toUpperCase()).evaluate().isEmpty ? find.text('Dejarlo como está') : find.text('DEJARLO COMO ESTÁ'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(c.activo(Sistema.vida), isTrue);
    await _ir(tester, 'realismo_vida_activo');
    await tester.tap(find.text('Hacerlo'.toUpperCase()).evaluate().isEmpty ? find.text('Hacerlo') : find.text('HACERLO'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(c.activo(Sistema.vida), isFalse);
    expect(c.activo(Sistema.familia), isFalse);
    expect(c.perfil, Perfil.personalizada);
    // Creando la partida no hay nada que recordar.
    expect(c.cambios, isEmpty);
  });

  testWidgets('guardarla con nombre y cogerla otra vez', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = ConfiguracionDeRealismo(origen: Perfil.avanzada)..poner(Sistema.rumores, const Ajuste(activo: false));
    await _pon(tester, RealismoScreen(config: c));
    await tester.tap(find.byKey(const Key('guardarRealismo')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byKey(const Key('nombreDelRealismo')), 'La de siempre');
    await tester.tap(find.text('GUARDAR').evaluate().isEmpty ? find.text('Guardar') : find.text('GUARDAR'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect((await RealismoGuardado.leer()).single.nombre, 'La de siempre');
    final d = ConfiguracionDeRealismo();
    await _pon(tester, RealismoScreen(key: UniqueKey(), config: d));
    for (int i = 0; i < 25 && find.text('La de siempre').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -260));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.ensureVisible(find.text('La de siempre'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('La de siempre'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(d.nombre, 'La de siempre');
    expect(d.activo(Sistema.rumores), isFalse);
    expect(d.origen, Perfil.avanzada);
  });

  testWidgets('con la partida en marcha: desde Ajustes, avisa antes y lo apunta', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    await _pon(tester, SettingsScreen(partida: m));
    await tester.tap(find.byKey(const Key('abrirRealismo')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await _ir(tester, 'perfil_rapida');
    expect(m.realismo.origen, Perfil.equilibrada, reason: 'antes pregunta');
    await _foto(tester, 'cambiar_perfil');
    await tester.tap(find.text('CAMBIARLO').evaluate().isEmpty ? find.text('Cambiarlo') : find.text('CAMBIARLO'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(m.realismo.perfil, Perfil.rapida);
    expect(m.realismo.cambios, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en la partida: el consejo y lo que toca entrenar', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    m.realismo
      ..poner(Sistema.acontecimientos, const Ajuste(gestion: Gestion.asistida))
      ..poner(Sistema.entrenamiento, const Ajuste(gestion: Gestion.automatica));
    m.pendingEvent = RandomEvent('Te llaman de la tele', 'Quieren que vayas mañana a grabar. Pagan bien, y es el día de sparring.',
        'Ir a grabar y cobrar', 'Quedarte a entrenar', (_) => 'Vas.', (_) => 'Te quedas.');
    await _pon(tester, HomeScreen(manager: m), alto: 760);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('consejo')), findsWidgets);
    await _foto(tester, 'consejo');
    m.pendingEvent = null;
    await _pon(tester, HomeScreen(key: UniqueKey(), manager: m), alto: 760);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('GIMNASIO').first);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const Key('entrenaTuEntrenador')), findsOneWidget);
    await _foto(tester, 'entrena');
    expect(tester.takeException(), isNull);
  });
}
