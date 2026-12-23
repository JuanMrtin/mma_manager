// Tus oficios después de pelear, en pantalla (lib/oficios_screen.dart), a
// 360 x 640 y en los tres idiomas.
// Con CAPTURAS=1 deja PNG en build/capturas/oficios.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mi_vida_screen.dart';
import 'package:mma_manager/oficios.dart';
import 'package:mma_manager/oficios_de_la_partida.dart';
import 'package:mma_manager/oficios_screen.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/representantes_de_la_partida.dart';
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
  final bytes = File('test/partidas/v8/retirado.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..segundaVida = null
    ..pendingEvent = null
    ..money = 300000;
  m.asegurarLosTuyos();
  m.representantesDelMundo;
  m.loTuyoCon('CBC').saldo = 50;
  for (final l in availableLeagues.where((l) => l.prestige > 20 && l.prestige < 31 && m.ligaActiva(l)).take(3).toList()) {
    m.quebrarLiga(l);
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
    File('build/capturas/oficios/$nombre.png')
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
      for (final p in PaginaDeOficios.values) {
        await _pon(tester, OficiosScreen(key: ValueKey('$lang $p'), manager: m, pagina: p), alto: lang == 'es' ? 1250 : 640);
        expect(tester.takeException(), isNull, reason: '$lang ${p.name}');
        if (lang == 'es') await _foto(tester, p.name);
      }
    }
  });

  testWidgets('te sientas en la agencia de otro y te vas por tu cuenta', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    int empezado = 0;
    await _pon(tester, OficiosScreen(manager: m, pagina: PaginaDeOficios.agencias, alEmpezar: () async => empezado++), alto: 1250);
    final o = m.agenciasQueTeCogen.first;
    await tester.tap(find.byKey(Key('entrar-${o.clave}')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const Key('siAlOficio')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(m.tuCasaDeAgentes, o);
    expect(empezado, 1);
    await tester.pump(const Duration(seconds: 8));
    // En la página del oficio, los cuatro caminos.
    m
      ..empezarComoComentarista()
      ..rescatarPromotora(m.promotorasQueSeRescatan.first);
    m.segundaVida!.mesa!.aciertos = 30;
    m.revisarLasMetas();
    m.oficios.meses.addAll({Camino.mesa: 31, Camino.agencia: 7, Camino.promotora: 1});
    m.segundaVida!.agencia!.representados[m.mundo.first.name] = Representado(desde: m.mesDeHoy, satisfaccion: 95);
    String dijo = '';
    for (final lang in ['en', 'pt', 'es']) {
      setLang(lang);
      await _pon(
          tester,
          Scaffold(
            key: ValueKey(lang),
            backgroundColor: AppColors.bg,
            body: ListView(padding: const EdgeInsets.all(14), children: [
              for (final c in Camino.values) TarjetaDelOficio(m, c, alCambiar: (t) => dijo = t),
            ]),
          ),
          alto: 1150);
      expect(tester.takeException(), isNull, reason: lang);
    }
    await _foto(tester, 'escalones');
    await tester.tap(find.byKey(const Key('irtePorTuCuenta')));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const Key('siMeVoy')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(dijo, isNotEmpty);
    expect(m.tuCasaDeAgentes, isNull);
  });

  testWidgets('una decisión de oficio, como se ve', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    m.empezarComoComentarista();
    final claro = m.segundaVida!.mesa!.proxima!;
    m.segundaVida!.mesa!.proxima = PeleaComentada(claro.a, claro.b, claro.peso, claro.liga, pA: 0.75);
    await _pon(tester, Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => ensenarDecision(c, m), child: const Text('ver'))))), alto: 640);
    for (final x in [CasoDeOficio.pinganillo, CasoDeOficio.queLoParen]) {
      m.pendingEvent = m.casoDeOficio(x, Random(1));
      expect(m.pendingEvent, isNotNull);
      await tester.tap(find.text('ver'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
      await _foto(tester, 'caso_${x.name}');
      await tester.tap(find.text(m.pendingEvent!.opcion(0).toUpperCase()).evaluate().isNotEmpty
          ? find.text(m.pendingEvent!.opcion(0).toUpperCase())
          : find.text(m.pendingEvent!.opcion(0)));
      await tester.pump(const Duration(milliseconds: 700));
      await _foto(tester, 'caso_${x.name}_despues');
      await tester.tap(find.text('ENTENDIDO'));
      await tester.pump(const Duration(milliseconds: 700));
    }
  });
}
