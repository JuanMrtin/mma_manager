// TEMPORAL: la página "Tu aspecto" de la creación en build/capturas/aspecto_*.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/theme/app_theme.dart';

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
}

Future<void> _foto(WidgetTester t, String n) async {
  for (int i = 0; i < 3; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas').createSync(recursive: true);
    File('build/capturas/aspecto_$n.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_fuentes);
  testWidgets('aspecto', (t) async {
    t.view.physicalSize = const Size(380 * 2, 1080 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (_, h) => RepaintBoundary(key: _marco, child: h),
      home: const CharacterCreationScreen(),
    ));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('CREAR MI PELEADOR'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('SIGUIENTE'));
    await t.pump(const Duration(milliseconds: 500));
    await t.enterText(find.byType(TextField).first, 'Pedro Salinas');
    await t.tap(find.text('SIGUIENTE'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.byKey(const Key('piel-2')));
    await t.pump();
    await t.tap(find.byKey(const Key('pelo-1')));
    await t.pump();
    await t.tap(find.text('Cresta'));
    await t.pump();
    await t.tap(find.text('Perilla'));
    await t.pump();
    await t.tap(find.text('Hombro y antebrazo'));
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
    await _foto(t, '1');
    await t.tap(find.byKey(const Key('piel-5')));
    await t.pump();
    await t.tap(find.byKey(const Key('pelo-0')));
    await t.pump();
    await t.tap(find.text('Rizado'));
    await t.pump();
    await t.tap(find.text('Barba completa'));
    await t.pump();
    await t.tap(find.text('Sin tatuajes'));
    await t.pump(const Duration(milliseconds: 400));
    await _foto(t, '2');
    await t.tap(find.byKey(const Key('piel-0')));
    await t.pump();
    await t.tap(find.byKey(const Key('pelo-5')));
    await t.pump();
    await t.tap(find.text('Coleta'));
    await t.pump();
    await t.tap(find.text('Sin barba'));
    await t.pump(const Duration(milliseconds: 400));
    await _foto(t, '3');
  });
}
