// Tu bolsillo en pantalla (lib/bolsillo_screen.dart), a 360 x 640 y en los
// tres idiomas.
// Con CAPTURAS=1 deja PNG en build/capturas/bolsillo.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/bolsillo_screen.dart';
import 'package:mma_manager/economia.dart';
import 'package:mma_manager/economia_de_la_partida.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_gente.dart';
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
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..money = 940000;
  m.cuentasAnoPasado = {'Bolsas': 410000, 'Patrocinios': 64000, 'A medias': 9000};
  m.asegurarLosTuyos();
  m.mesDelBolsillo();
  m.pendingEvent = null;
  m.bolsillo
    ..tren = 5
    ..coche = Vehiculo.furgoneta
    ..cocheDesde = m.mesDeHoy - 9
    ..papeles = LosPapeles.gestoria
    ..aval = 30000
    ..avalHasta = m.mesDeHoy + 5
    ..aMedias.addAll([
      AMedias(NegocioAMedias.bar, m.casa.estan.first.clave, 30000, desde: m.mesDeHoy - 20, salud: 81, porque: PorQueVa.buenSocio, cobrado: 7400, mano: 80),
      AMedias(NegocioAMedias.marca, '', 90000, desde: m.mesDeHoy - 14, salud: 24, porque: PorQueVa.sinTi, cobrado: -3100),
    ])
    ..deudas.addAll([
      Deuda(Acreedor.banco, 84000, 2150, desde: m.mesDeHoy - 6),
      Deuda(Acreedor.hacienda, 21400, 1310, desde: m.mesDeHoy - 3, impagos: 2),
    ]);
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
    File('build/capturas/bolsillo/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_fuentes);
  tearDown(() {
    setLang('es');
    sembrarAzar(null);
  });

  testWidgets('las tres páginas, en tres idiomas y a 360', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    for (final lang in ['es', 'en', 'pt']) {
      setLang(lang);
      for (final p in PaginaDelBolsillo.values) {
        await _pon(tester, BolsilloScreen(key: ValueKey('$lang $p'), manager: m, pagina: p), alto: lang == 'es' ? 1500 : 640);
        expect(tester.takeException(), isNull, reason: '$lang ${p.name}');
        if (lang == 'es') await _foto(tester, p.name);
      }
    }
  });

  testWidgets('se paga, se recorta y se vende desde aquí', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    await _pon(tester, BolsilloScreen(manager: m, pagina: PaginaDelBolsillo.debes), alto: 1500);
    final int antes = m.money;
    await tester.tap(find.byKey(const Key('pagar_hacienda')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(m.money, antes - 21400);
    expect(m.bolsillo.deudas.length, 1);
    await tester.pump(const Duration(seconds: 8));
    await tester.tap(find.byKey(const Key('bolsillo_vives')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('apretarse')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const Key('siDelBolsillo')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(m.trenDeHoy, 4);
    await tester.pump(const Duration(seconds: 8));
    await tester.tap(find.byKey(const Key('coche_berlina')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const Key('pagarCoche')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(m.bolsillo.coche, Vehiculo.berlina);
    await tester.pump(const Duration(seconds: 8));
  });
}
