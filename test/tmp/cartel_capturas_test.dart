// TEMPORAL: el cartel de la pelea (FightPoster) en build/capturas/cartel.png.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/kit.dart';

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

Fighter _f(String n, String pais, int w, int l) => Fighter(
      name: n, nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 70, injuryProneness: 75, fightIq: 80, charisma: 60,
    )
      ..pais = pais
      ..wins = w
      ..losses = l;

void main() {
  setUpAll(_fuentes);
  testWidgets('cartel', (t) async {
    final GlobalKey marco = GlobalKey();
    t.view.physicalSize = const Size(380 * 2, 760 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: RepaintBoundary(
        key: marco,
        child: Material(
          color: AppColors.bg,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(children: [
              FightPoster(tu: _f('Pedro Salinas', 'España', 12, 2), rival: _f('Nurlan Abdurakhmanovich', 'Rusia', 18, 3),
                  cabecera: 'UFA 312 · Estelar · Las Vegas', pie: 'Faltan 12 días'),
              const SizedBox(height: 14),
              FightPoster(tu: _f('Javi Ruiz', 'España', 3, 0), rival: _f('Tom Kowalski', 'Polonia', 5, 1),
                  cabecera: 'Noche de Combates 14', grande: 29),
              const SizedBox(height: 14),
              SizedBox(width: 300, child: FightPoster(tu: _f('Ana Lopez', 'México', 7, 1), rival: _f('Jo Kim', 'Corea del Sur', 9, 4),
                  cabecera: 'Rizen 88')),
            ]),
          ),
        ),
      ),
    ));
    for (int i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.runAsync(() async {
      final b = marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 2);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/capturas').createSync(recursive: true);
      File('build/capturas/cartel.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  });
}
