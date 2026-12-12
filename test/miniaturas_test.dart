// Las miniaturas de Tubo, una de cada molde y canal: que se pinten sin errores.
// Con CAPTURAS=1 guarda la galería en build/capturas/miniaturas.png, para
// mirarlas todas de un vistazo.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/videos.dart';
import 'package:mma_manager/widgets/miniatura_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;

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
}

void main() {
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });

  testWidgets('las miniaturas de todos los moldes', (t) async {
    SharedPreferences.setMockInitialValues({});
    final Fighter f = Fighter(
      name: 'Pedro Salinas', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 70, injuryProneness: 75, fightIq: 80, charisma: 60,
    )..socialMediaFollowers = 900000;
    final Manager m = Manager(name: 'P', currentFighter: f)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    m.asegurarVideos();
    for (int i = 0; i < 30; i++) {
      m.advanceWeek();
      m.pendingEvent = null;
    }
    // Tres de cada tipo, de canales distintos si puede ser.
    final Map<String, List<Video>> porTipo = {};
    for (final Video v in m.tubo.videos) {
      final l = porTipo.putIfAbsent(v.tipo, () => []);
      if (l.length < 3 && !l.any((x) => x.canal == v.canal)) l.add(v);
    }
    final List<Video> lista = [for (final l in porTipo.values) ...l];
    expect(lista.length, greaterThan(10));
    final GlobalKey marco = GlobalKey();
    const double ancho = 340;
    final int filas = (lista.length / 3).ceil();
    t.view.physicalSize = Size(3 * (ancho + 8) * 2, filas * (ancho * 9 / 16 + 30) * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: RepaintBoundary(
        key: marco,
        child: Material(
          color: const Color(0xFF0F0F0F),
          child: Wrap(spacing: 8, runSpacing: 4, children: [
            for (final v in lista)
              SizedBox(
                width: ancho,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Miniatura(v, radio: 10),
                  Text('${v.tipo} · ${v.canal} · ${v.semilla % 12}',
                      style: const TextStyle(color: Colors.white70, fontSize: 11, height: 2)),
                ]),
              ),
          ]),
        ),
      ),
    ));
    for (int i = 0; i < 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(t.takeException(), isNull);
    // Para que Tubo vaya fluido: nada de capas caras dentro de una miniatura
    // (filtros, desenfoques, opacidades). El color y el brillo vienen hechos.
    for (final Type caro in [ImageFiltered, ColorFiltered, BackdropFilter, ShaderMask, Opacity]) {
      expect(find.descendant(of: find.byType(Miniatura), matching: find.byType(caro)), findsNothing, reason: '$caro en una miniatura');
    }
    for (final w in t.widgetList<Container>(find.descendant(of: find.byType(Miniatura), matching: find.byType(Container)))) {
      final d = w.decoration;
      if (d is BoxDecoration) {
        expect(d.boxShadow?.every((s) => s.blurRadius == 0) ?? true, isTrue, reason: 'sombra difuminada en una miniatura');
      }
    }
    if (!_capturas) return;
    await t.runAsync(() async {
      final boundary = marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image img = await boundary.toImage(pixelRatio: 2);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/capturas').createSync(recursive: true);
      File('build/capturas/miniaturas.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });
}
