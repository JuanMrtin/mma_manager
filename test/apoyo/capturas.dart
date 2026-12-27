// Capturas de las pruebas de pantalla: con CAPTURAS=1, PNG en
// build/capturas/<carpeta>/ con las fuentes y las fotos de verdad.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final bool hayCapturas = Platform.environment['CAPTURAS'] != null;

/// La llave del marco que envuelve la app en las pruebas que sacan fotos.
final GlobalKey marcoDeFotos = GlobalKey();

Widget enmarcada(BuildContext context, Widget? hijo) => RepaintBoundary(key: marcoDeFotos, child: hijo);

Future<void> fuentesDeVerdad() async {
  if (!hayCapturas) return;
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

Future<void> foto(WidgetTester t, String carpeta, String nombre) async {
  if (!hayCapturas) return;
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await t.pump(const Duration(milliseconds: 100));
  await t.runAsync(() async {
    final b = marcoDeFotos.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/$carpeta').createSync(recursive: true);
    File('build/capturas/$carpeta/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
