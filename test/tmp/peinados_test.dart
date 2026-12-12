// TEMPORAL: los ocho peinados de cerca, en build/capturas/peinados.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/aspecto.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

void main() {
  testWidgets('peinados', (t) async {
    final GlobalKey marco = GlobalKey();
    t.view.physicalSize = const Size(1600, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget cabeza(int p, int piel, int pelo, int barba) => ClipRect(
          child: SizedBox(
            width: 400,
            height: 400,
            child: OverflowBox(
              maxWidth: 3200,
              maxHeight: 3200,
              alignment: const Alignment(0.2, -0.84),
              child: FiguraDeLuchador(
                  aspecto: AspectoElegido(piel: piel, pelo: pelo, peinado: p, barba: barba),
                  esquina: const Color(0xFFC0303A),
                  alto: 3200),
            ),
          ),
        );
    await t.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: marco,
          child: Container(
            color: const Color(0xFF2A2530),
            child: Column(children: [
              Row(children: [cabeza(1, 0, 4, 0), cabeza(0, 2, 1, 3), cabeza(5, 5, 0, 3), cabeza(7, 1, 5, 2)]),
            ]),
          ),
        ),
      ),
    ));
    for (int i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.runAsync(() async {
      final b = marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 1);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/capturas').createSync(recursive: true);
      File('build/capturas/peinados.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });
}
