// El móvil, avisos del dueño (24-12-2026): las apps, a la misma altura en todas
// las páginas; y los tres cromos del sobre, dentro de su panel también con el
// marco del móvil puesto. Con CAPTURAS=1 deja PNG en build/capturas/movil.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cartas.dart';
import 'package:mma_manager/cartas_screen.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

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

Future<void> _foto(WidgetTester t, String nombre) async {
  if (!_capturas) return;
  for (int i = 0; i < 12; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final d = await (await b.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png);
    File('build/capturas/movil/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<Manager> _abrirElMovil(WidgetTester t, Size s, {bool conTorneo = false}) async {
  t.view
    ..physicalSize = s * 2
    ..devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final m = vidaEn(Deporte.judo);
  // Con algo firmado y prensa, el resumen de arriba ocupa el doble.
  if (conTorneo) {
    sembrarAzar(3);
    final j = JuegaSolo(m, 3);
    for (int i = 0; i < 300 && (m.scheduledFight == null || m.noticias.isEmpty || m.pendingEvent != null); i++) {
      j.paso();
    }
    expect(m.scheduledFight, isNotNull);
  }
  await t.pumpWidget(MaterialApp(
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      builder: (_, child) => RepaintBoundary(key: _marco, child: child),
      home: HomeScreen(manager: m)));
  await _esperar(t);
  await t.tap(find.byKey(const Key('botonMovil')));
  await _esperar(t);
  return m;
}

/// Las filas de apps que se ven en la página de hoy: a qué altura va cada una.
List<double> _alturas(WidgetTester t) {
  final Rect hueco = t.getRect(find.byKey(const Key('paginasApps')));
  final Set<double> ys = {};
  for (final e in find.descendant(of: find.byKey(const Key('paginasApps')), matching: find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('app-'))).evaluate()) {
    final Rect r = t.getRect(find.byWidget(e.widget));
    if (r.center.dx < hueco.left || r.center.dx > hueco.right) continue;
    ys.add((r.center.dy * 2).roundToDouble() / 2);
  }
  return ys.toList()..sort();
}

void main() {
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppPrefs.tutorialVisto = true;
  });
  tearDown(() async {
    sembrarAzar(null);
    await setLang('es');
  });

  // El iPhone del dueño (la web, dentro del navegador), uno pequeño y uno grande.
  for (final (String nombre, Size s) in const [('iphone', Size(393, 694)), ('iphone_con_torneo', Size(393, 694)), ('pequeno', Size(360, 640)), ('grande', Size(412, 915))]) {
    testWidgets('las apps, a la misma altura en todas las páginas: $nombre', (t) async {
      await _abrirElMovil(t, s, conTorneo: nombre == 'iphone_con_torneo');
      final paginas = t.widget<PageView>(find.byKey(const Key('paginasApps')));
      final int n = paginas.childrenDelegate.estimatedChildCount!;
      final List<List<double>> todas = [];
      for (int i = 0; i < n; i++) {
        if (i > 0) {
          await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
          await _esperar(t);
        }
        expect(t.takeException(), isNull);
        todas.add(_alturas(t));
        await _foto(t, '${nombre}_${i + 1}');
      }
      expect(n, greaterThanOrEqualTo(1));
      final List<double> larga = todas.reduce((a, b) => b.length > a.length ? b : a);
      for (final p in todas) {
        expect(p, isNotEmpty, reason: '$todas');
        expect(p, larga.take(p.length).toList(), reason: 'cada fila, donde la misma fila de las demás: $todas');
      }
      if (nombre.startsWith('iphone')) expect(n, lessThanOrEqualTo(4), reason: 'caben dos filas por página');
    });
  }

  for (final String idioma in const ['es', 'en', 'pt']) {
    testWidgets('los cromos del sobre caben en el móvil ($idioma)', (t) async {
      await setLang(idioma);
      sembrarAzar(4);
      final m = await _abrirElMovil(t, const Size(360, 640));
      for (int i = 0; i < 4 && find.byKey(const Key('app-logros')).evaluate().isEmpty; i++) {
        await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
        await _esperar(t);
      }
      await t.tap(find.byKey(const Key('app-logros')));
      await _esperar(t);
      await t.tap(find.byKey(const Key('trofeos_cartas')));
      await _esperar(t);
      await t.tap(find.byKey(const Key('paginaCartas_directo')));
      await _esperar(t);
      await t.ensureVisible(find.byKey(const Key('abrirSobre')));
      await t.tap(find.byKey(const Key('abrirSobre')));
      await _esperar(t);
      expect(t.takeException(), isNull);
      final cartas = find.descendant(of: find.byType(CartasEnFila), matching: find.byType(CartaWidget));
      expect(cartas, findsNWidgets(3));
      final Rect panel = t.getRect(find.ancestor(of: find.byType(CartasEnFila), matching: find.byType(PanelCard)).first);
      for (int i = 0; i < 3; i++) {
        final Rect c = t.getRect(cartas.at(i));
        expect(c.left >= panel.left + 4 && c.right <= panel.right - 4, isTrue, reason: 'carta $i: $c en $panel');
        expect(c.width, greaterThan(60));
      }
      expect(m.cartas.todas, isNotEmpty);
      if (idioma == 'es') await _foto(t, 'sobre');
    });
  }

  test('en un sobre no sale dos veces la misma', () {
    final m = vidaEn(Deporte.judo);
    for (int s = 0; s < 200; s++) {
      sembrarAzar(s);
      m.cartas.ultimoSobre = 0;
      final l = m.abrirElSobre();
      expect(l, hasLength(kCartasPorSobre));
      for (int i = 0; i < l.length; i++) {
        final iguales = m.cartas.serie.where((c) => c.rareza == l[i].rareza).length;
        final veces = l.where((c) => c.esIgual(l[i])).length;
        expect(veces, lessThanOrEqualTo(iguales >= kCartasPorSobre ? 1 : kCartasPorSobre));
      }
    }
  });
}
