// La afición en pantalla (lib/aficion_screen.dart), a 360 x 640 y en los
// tres idiomas.
// Con CAPTURAS=1 deja PNG en build/capturas/aficion.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/aficion.dart';
import 'package:mma_manager/aficion_de_la_partida.dart';
import 'package:mma_manager/aficion_screen.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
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
  m.currentFighter.socialMediaFollowers = 84000;
  m.tuAficion.fidelidad = 66;
  for (int i = 0; i < 40; i++) {
    if (i == 8) {
      final arriba = m.mundo.where((f) => f.leagueTag == 'UFA' && f.rank <= 1).toList();
      for (int j = 0; j + 1 < arriba.length; j += 2) {
        m.recordar(TipoDeHecho.titulo, quien: [arriba[j], arriba[j + 1]], org: 'UFA', peso: arriba[j].weightClass, importancia: 5, datos: {'m': 'KO'});
      }
    }
    m.mesDeLaAficion();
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
    File('build/capturas/aficion/$nombre.png')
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

  testWidgets('la tuya, las peñas y lo que se dice, en tres idiomas', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    expect(m.penaDe(m.currentFighter), isNotNull);
    for (final String idioma in kIdiomas) {
      await setLang(idioma);
      for (final p in PaginaDeAficion.values) {
        await _pon(tester, AficionScreen(key: ValueKey('$idioma$p'), manager: m, pagina: p), alto: p == PaginaDeAficion.tuya ? 1250 : 800);
        expect(tester.takeException(), isNull, reason: '$idioma $p');
        await _foto(tester, '${p.name}_$idioma');
      }
      final todas = m.aficion.penas.values.toList()..sort((a, b) => b.cuentan.length.compareTo(a.cuentan.length));
      for (final p in todas) {
        await _pon(tester, FichaDePena(key: ValueKey('$idioma${p.id}'), manager: m, pena: p), alto: 900);
        expect(tester.takeException(), isNull, reason: '$idioma ${m.nombreDeLaPena(p)}');
      }
      await _pon(tester, FichaDePena(key: ValueKey('${idioma}f'), manager: m, pena: todas.first), alto: 900);
      await _foto(tester, 'ficha_$idioma');
    }
  });

  testWidgets('se ven todos los públicos y se filtran las peñas', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    await _pon(tester, AficionScreen(manager: m), alto: 1800);
    await tester.tap(find.byKey(const Key('verTodaLaGrada')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.smartphone), findsOneWidget);
    await tester.tap(find.byKey(const Key('aficion_penas')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('penas_pais')));
    await tester.pump(const Duration(milliseconds: 300));
    final Pena pais = m.aficion.penas.values.where((p) => p.tipo == TipoDePena.pais).reduce((a, b) => a.gente > b.gente ? a : b);
    expect(find.byKey(Key('pena_${pais.id}')), findsOneWidget);
    expect(find.byKey(Key('pena_${m.penaDe(m.currentFighter)!.id}')), findsNothing);
    await tester.tap(find.byKey(Key('pena_${pais.id}')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(FichaDePena), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
