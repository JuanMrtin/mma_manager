// Temporal: capturas del resumen para comparar el aspecto. No se sube.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

final GlobalKey _marco = GlobalKey();
final String _etiqueta = Platform.environment['ETIQUETA'] ?? 'x';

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
  setUpAll(_fuentes);
  for (final TipoDeMomento tipo in [TipoDeMomento.ko, TipoDeMomento.intercambio, TipoDeMomento.sumisionFinal]) {
    testWidgets('aspecto ${tipo.name}', (t) async {
      t.view.physicalSize = const Size(360 * 3, 640 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        builder: (c, hijo) => RepaintBoundary(key: _marco, child: hijo!),
        home: ResumenAnimado(
            momentos: [MomentoClave(2, 'x', 1, tipo: tipo)], yo: 'Maximiliano Fernández', rival: 'Alex Pereira'),
      ));
      for (int i = 0; i < 3; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        await t.pump();
      }
      final int ms = ResumenAnimado.duracionDe(tipo).inMilliseconds;
      await t.pump(Duration(milliseconds: (ms * ResumenAnimado.instanteFuerte(tipo)).round()));
      await t.runAsync(() async {
        final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final ui.Image img = await boundary.toImage(pixelRatio: 3);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/capturas/aspecto').createSync(recursive: true);
        File('build/capturas/aspecto/${_etiqueta}_${tipo.name}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
      await t.pump(Duration(milliseconds: ms));
    });
  }
}
