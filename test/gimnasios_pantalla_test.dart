// Los gimnasios en pantalla (lib/gimnasios_screen.dart), lo que dicen de ti y
// el gimnasio del rival, a 360 x 640 y en los tres idiomas.
// Con CAPTURAS=1 deja PNG en build/capturas/gimnasios.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/gimnasios_de_la_partida.dart';
import 'package:mma_manager/gimnasios_del_mundo.dart';
import 'package:mma_manager/gimnasios_screen.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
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
    m.mesDeLosGimnasios();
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
    File('build/capturas/gimnasios/$nombre.png')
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

  testWidgets('la lista, los filtros y la ficha de cada uno, en tres idiomas', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    for (final String idioma in kIdiomas) {
      await setLang(idioma);
      await _pon(tester, GimnasiosScreen(key: ValueKey(idioma), manager: m));
      expect(tester.takeException(), isNull);
      await _foto(tester, 'lista_$idioma');
      // Con la fuente ancha de las pruebas, el filtro queda fuera de la vista.
      await tester.scrollUntilVisible(find.byKey(const Key('zona_España')), 120, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const Key('zona_España')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(find.byKey(const Key('gim_gimnasio.barrio')), 200, scrollable: find.byType(Scrollable).last);
      expect(find.byKey(const Key('gim_gimnasio.barrio')), findsOneWidget);
      for (final g in m.gimnasios.casas.values) {
        await _pon(tester, FichaDeGimnasio(key: ValueKey('$idioma${g.clave}'), manager: m, clave: g.clave), alto: 1500);
        expect(tester.takeException(), isNull, reason: '$idioma ${g.nombre}');
      }
      await _pon(tester, FichaDeGimnasio(key: ValueKey('${idioma}m'), manager: m, clave: 'gimnasio.masters'), alto: 1350);
      await _foto(tester, 'ficha_$idioma');
    }
  });

  testWidgets('se entra desde la pestaña del gimnasio y se entrena allí', (tester) async {
    // Con una pelea firmada no se muda nadie a otra ciudad.
    final m = (await tester.runAsync(_abrir))!
      ..money = 500000
      ..scheduledFight = null;
    await _pon(tester, GimnasiosScreen(manager: m));
    final g = m.gimnasios.abiertos.where((g) => g.clave != m.currentGym?.clave && g.nivel == 1 && availableGyms.any((x) => x.clave == g.clave)).first;
    await tester.scrollUntilVisible(find.byKey(Key('gim_${g.clave}')), 300, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.byKey(Key('gim_${g.clave}')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    if (m.playerGym == null) {
      await tester.tap(find.byKey(const Key('entrenarAqui')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(m.currentGym!.clave, g.clave);
      expect(find.byKey(const Key('entrenarAqui')), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('lo que dicen de ti está en Potencial, y el cerrado se ve sin colores', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    await _pon(tester, HomeScreen(manager: m), alto: 900);
    Future<void> pasos(int n) async {
      for (int i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    Future<void> toca(Finder f) async {
      for (int i = 0; i < 25 && f.evaluate().isEmpty; i++) {
        await tester.dragFrom(const Offset(180, 600), const Offset(0, -220));
        await pasos(2);
      }
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await pasos(3);
      await tester.tap(f, warnIfMissed: false);
      await pasos(10);
    }

    await pasos(8);
    await tester.tap(find.text('PELEADOR').last);
    await pasos(8);
    await toca(find.byKey(const Key('entradaDesarrollo')));
    await tester.tap(find.byKey(const Key('desarrollo_potencial')));
    await pasos(8);
    await toca(find.byKey(const Key('loQueDicenDeTi')));
    await _foto(tester, 'opiniones');
    final g = m.gimnasios.casas['casa.arata']!..cerrado = m.year * 12;
    await _pon(tester, FichaDeGimnasio(manager: m, clave: g.clave), alto: 900);
    expect(estadoDelGimnasio(g).$1, 'Cerrado');
    expect(comoVaDeDinero(g), 'Cerrado');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
