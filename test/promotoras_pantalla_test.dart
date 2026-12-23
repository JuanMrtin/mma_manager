// Las promotoras en pantalla (lib/promotoras_screen.dart), a 360 x 640 y en los
// tres idiomas.
// Con CAPTURAS=1 deja PNG en build/capturas/promotoras.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/promotoras_del_mundo.dart';
import 'package:mma_manager/promotoras_screen.dart';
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
  for (int i = 0; i < 110; i++) {
    m.mesDeLasPromotoras();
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
    File('build/capturas/promotoras/$nombre.png')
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

  testWidgets('la lista, los filtros y la ficha de cada una, en tres idiomas', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    final League okt = availableLeagues.firstWhere((l) => l.acronym == 'OKT');
    m.loTuyoCon('OKT')
      ..saldo = 32
      ..salida = Salida.porContrato
      ..ultimoMes = m.year * 12;
    m.promotoras.pendientes.add((org: 'OKT', cuanto: 14000, mes: (m.year + 1) * 12, parte: false));
    for (final String idioma in kIdiomas) {
      await setLang(idioma);
      await _pon(tester, PromotorasScreen(key: ValueKey(idioma), manager: m));
      expect(tester.takeException(), isNull);
      await _foto(tester, 'lista_$idioma');
      await tester.scrollUntilVisible(find.byKey(const Key('zona_Rusia')), 90, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.byKey(const Key('zona_Rusia')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('zona_Rusia')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('promo_UFA')), findsNothing);
      for (final l in m.todasLasPromotoras) {
        await _pon(tester, FichaDePromotora(key: ValueKey('$idioma${l.acronym}'), manager: m, liga: l), alto: 1700);
        expect(tester.takeException(), isNull, reason: '$idioma ${l.name}');
      }
      await _pon(tester, FichaDePromotora(key: ValueKey('${idioma}m'), manager: m, liga: okt), alto: 1500);
      expect(find.byKey(const Key('loVuestro')), findsOneWidget);
      await _foto(tester, 'ficha_$idioma');
    }
    final otra = m.todasLasPromotoras.firstWhere((l) => m.promotoraDe(l)!.aliadas.isNotEmpty || m.promotoraDe(l)!.roces.isNotEmpty, orElse: () => okt);
    await setLang('es');
    await _pon(tester, FichaDePromotora(manager: m, liga: otra), alto: 1500);
    await _foto(tester, 'otra');
  });
}
