// Pantallas para la imagen del hilo: nombres publicados, luchador inventado.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/deportes_screen.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../apoyo/vida_de_deporte.dart';

final _k = GlobalKey();

Future<void> _foto(WidgetTester t, String n) async {
  for (int i = 0; i < 10; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 150));
  }
  await t.runAsync(() async {
    final im = await (_k.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
    final d = await im.toByteData(format: ui.ImageByteFormat.png);
    File('build/capturas/hilo/$n.png')..createSync(recursive: true)..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    NameOverrides.ponerCapa(const CapaDeNombres());
    AppPrefs.tutorialVisto = true;
    for (final (f, a) in [
      ('Oswald', ['Oswald-Regular', 'Oswald-Medium', 'Oswald-SemiBold', 'Oswald-Bold']),
      ('Roboto', ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold', 'Roboto-Black']),
      ('GameIcons', ['GameIcons']),
    ]) {
      final l = FontLoader(f);
      for (final x in a) {
        final r = File('assets/fonts/$x.ttf').existsSync() ? 'assets/fonts/$x.ttf' : 'assets/fonts/$x.otf';
        l.addFont(Future.value(ByteData.sublistView(File(r).readAsBytesSync())));
      }
      await l.load();
    }
    final r = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(r).readAsBytesSync())))).load();
  });

  for (final (d, org) in const [(Deporte.boxeo, 'bx.plata'), (Deporte.judo, 'jd.nacional')]) {
    testWidgets(d.name, (t) async {
      sembrarAzar(7);
      SharedPreferences.setMockInitialValues({});
      final m = vidaEn(d, edad: 21, base: 76, talento: 95);
      m.currentFighter
        ..name = 'Leo Navarro'
        ..nickname = 'Relámpago';
      JuegaSolo(m, 3).anos(5);
      m
        ..scheduledFight = null
        ..pendingEvent = null
        ..galaPendiente = null
        ..injuredWeeks = 0
        ..suspensionMedica = 0
        ..carreraNueva = false
        ..currentLeagueOffer = null;
      m.losDeportes.solicitudes.clear();
      m.queTeLlamen(orgDeDeporte(org)!);
      m.pendingEvent = null;
      t.view
        ..physicalSize = const Size(1080, 2280)
        ..devicePixelRatio = 3;
      addTearDown(t.view.reset);
      Widget app(Widget w) => MaterialApp(theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: (_, c) => RepaintBoundary(key: _k, child: c), home: w);
      await t.pumpWidget(app(HomeScreen(manager: m)));
      await t.pump(const Duration(milliseconds: 400));
      for (int i = 0; i < 4; i++) {
        Tutorial.instancia.pestanaPedida.value = i;
        await _foto(t, '${d.name}_$i');
      }
      for (final p in PaginaDeDeportes.values) {
        await t.pumpWidget(app(DeportesScreen(key: ValueKey(p), manager: m, pagina: p, deporte: d)));
        await _foto(t, '${d.name}_${p.name}');
      }
    });
  }
}
