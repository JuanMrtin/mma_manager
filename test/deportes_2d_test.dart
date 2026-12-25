// El combate en 2D de cada deporte que no es MMA: todas las técnicas de su
// reglamento tienen su dibujo y se animan sin romper. Con CAPTURAS=1, guarda una
// imagen de varios momentos de cada uno.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart' hide Accion;
import 'package:mma_manager/tatami.dart';

final GlobalKey _marco = GlobalKey();

/// Las de velada no tienen lista de técnicas: estas.
const List<String> _deVelada = ['un jab', 'un directo', 'un gancho', 'una patada baja', 'una rodilla', 'un codo'];

List<String> _tecnicas(Deporte d) => disciplina(d).tapiz?.acciones.map((a) => a.que).toList() ?? _deVelada;

void main() {
  test('ninguna técnica se queda sin su movimiento', () {
    for (final d in Deporte.values) {
      for (final t in _tecnicas(d)) {
        expect(dibujoDe(t).accion, isNot(Accion.derriboParado), reason: '$d: $t');
      }
    }
  });

  testWidgets('cada deporte se ve de principio a fin', (tester) async {
    final bool capturas = Platform.environment['CAPTURAS'] == '1';
    tester.view
      ..physicalSize = const Size(780, 520)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    if (capturas) {
      await tester.runAsync(() async {
        Directory('test/capturas_2d').createSync(recursive: true);
      });
    }

    for (final d in Deporte.values) {
      final List<String> t = _tecnicas(d);
      final List<Lance> lances = [
        const Lance('Saludo', TipoDeLance.ambiente, 0, 1, 0, ''),
        const Lance('Se buscan', TipoDeLance.tanteo, 0, 1, 5, ''),
        for (final (i, x) in t.indexed) Lance(x, TipoDeLance.marca, i.isEven ? 1 : -1, 1, 10 + i, '', tecnica: x),
        const Lance('Falta', TipoDeLance.falta, -1, 1, 60, ''),
        const Lance('Fin', TipoDeLance.final_, 1, 1, 90, ''),
      ];
      int vistas = 0;
      await tester.pumpWidget(MaterialApp(
        home: RepaintBoundary(
          key: _marco,
          child: Combate2D(key: ValueKey(d), deporte: d, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', alVer: (n) => vistas = n),
        ),
      ));
      for (int i = 0; i < 300 && vistas < lances.length; i++) {
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull, reason: '$d, $i');
        if (capturas && i % 4 == 2 && i < 42) {
          await tester.runAsync(() async {
            final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final ui.Image im = await ro.toImage(pixelRatio: 1);
            final data = await im.toByteData(format: ui.ImageByteFormat.png);
            File('test/capturas_2d/${d.name}_${(i ~/ 4).toString().padLeft(2, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
            im.dispose();
          });
        }
      }
      expect(vistas, lances.length, reason: '$d no llegó al final');
    }
  });
}
