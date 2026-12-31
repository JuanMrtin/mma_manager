// Los representantes en pantalla (lib/representantes_screen.dart): la lista, la
// ficha, la mesa y la sección del móvil, a 360 x 640 y en los tres idiomas.
// Con CAPTURAS=1 deja PNG en build/capturas/representantes.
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
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/representantes.dart';
import 'package:mma_manager/representantes_de_la_partida.dart';
import 'package:mma_manager/representantes_screen.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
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

Future<Manager> _abrir() async {
  sembrarAzar(3);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!..pendingEvent = null;
  for (int i = 0; i < 60; i++) {
    m.mesDeLosRepresentantes();
    m.pendingEvent = null;
    m.month++;
    if (m.month > 12) {
      m.month = 1;
      m.year++;
    }
  }
  return m;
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

Future<void> _pasos(WidgetTester t) async {
  for (int i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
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
    File('build/capturas/representantes/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!_capturas) return;
    await _fuentes();
    // En las fotos, los nombres que se publican.
    NameOverrides.ponerCapa(const CapaDeNombres());
  });
  tearDown(() async {
    sembrarAzar(null);
    await setLang('es');
  });

  testWidgets('la lista, cada ficha y la mesa, en tres idiomas', (tester) async {
    final m = (await tester.runAsync(_abrir))!..isProfessional = true;
    for (final String idioma in kIdiomas) {
      await setLang(idioma);
      await _pon(tester, RepresentantesScreen(key: ValueKey(idioma), manager: m));
      expect(tester.takeException(), isNull);
      await _foto(tester, 'lista_$idioma');
      await tester.tap(find.byKey(const Key('ver_escuchan')));
      await tester.pump(const Duration(milliseconds: 300));
      for (final o in m.representantes.oficinas.values) {
        await _pon(tester, FichaDeRepresentante(key: ValueKey('$idioma${o.clave}'), manager: m, clave: o.clave), alto: 1500);
        expect(tester.takeException(), isNull, reason: '$idioma ${o.nombre}');
      }
      final Oficina o = m.representantes.abiertas.firstWhere((x) => m.porQueNoLeLlamas(x) == null && x.clientes.length > 4);
      await _pon(tester, FichaDeRepresentante(key: ValueKey('${idioma}m'), manager: m, clave: o.clave), alto: 1150);
      await _foto(tester, 'ficha_$idioma');
      await _pon(tester, MesaConElAgente(key: ValueKey('${idioma}mesa'), manager: m, mesa: m.sentarteCon(o)!), alto: 900);
      expect(tester.takeException(), isNull);
      await _foto(tester, 'mesa_$idioma');
    }
  });

  testWidgets('se habla, se regatea y se firma', (tester) async {
    final m = (await tester.runAsync(_abrir))!
      ..isProfessional = true
      ..agentContract = null;
    final Oficina o = m.representantes.abiertas.firstWhere((x) => m.porQueNoLeLlamas(x) == null);
    await _pon(tester, FichaDeRepresentante(manager: m, clave: o.clave), alto: 1200);
    await tester.tap(find.byKey(const Key('sentarteCon')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('menosComision')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('proponerAlAgente')));
    await tester.pump(const Duration(milliseconds: 300));
    await _foto(tester, 'mesa_respuesta');
    if (find.byKey(const Key('aceptarLoQuePide')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('aceptarLoQuePide')));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.byKey(const Key('finalDeLaMesa')), findsOneWidget);
    expect(m.currentAgent.clave, o.clave);
    await tester.tap(find.byKey(const Key('levantarte')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('sentarteCon')), findsNothing);
    expect(find.byKey(const Key('loVuestro')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en el móvil: qué caso te hace, en qué trabaja y la puerta a los demás', (tester) async {
    final m = (await tester.runAsync(_abrir))!..isProfessional = true;
    final Oficina o = m.representantes.abiertas.first;
    m.agentContract = null;
    m.firmarRepresentante(o, TratoDeAgente(comision: 9, meses: 24, alcance: Alcance.peleasYMarcas, multa: true, promesa: PromesaDeAgente.masPeleas));
    m.representantes.tuya!
      ..peleas = 5
      ..victorias = 4
      ..traido = 24000;
    for (final String idioma in ['pt', 'en', 'es']) {
      await setLang(idioma);
      await _pon(tester, HomeScreen(key: ValueKey(idioma), manager: m), alto: 1100);
      await _pasos(tester);
      await tester.tap(find.byKey(const Key('botonMovil')));
      await _pasos(tester);
      await tester.tap(find.byKey(const Key('app-esquina')));
      await _pasos(tester);
      await tester.tap(find.byKey(const Key('equipo_agente')));
      await _pasos(tester);
      expect(find.byKey(const Key('verRepresentantes')), findsOneWidget);
      expect(find.byKey(const Key('encargo_marcas')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _foto(tester, 'movil_$idioma');
      if (idioma == 'es') {
        await Scrollable.ensureVisible(tester.element(find.byKey(const Key('encargo_marcas'))), alignment: 0.5);
        await _pasos(tester);
        await tester.tap(find.byKey(const Key('encargo_marcas')));
        await _pasos(tester);
        expect(m.representantes.tuya!.encargo, Encargo.marcas);
        await Scrollable.ensureVisible(tester.element(find.byKey(const Key('verRepresentantes'))), alignment: 0.5);
        await _pasos(tester);
        await tester.tap(find.byKey(const Key('verRepresentantes')));
        await _pasos(tester);
        expect(find.byType(RepresentantesScreen), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
      await _pasos(tester);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
