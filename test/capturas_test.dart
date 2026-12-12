// Capturas para mirar a ojo, con las fuentes de verdad: la prensa y el móvil.
// No corre en la batería normal; solo con CAPTURAS=1:
//   CAPTURAS=1 flutter test test/capturas_test.dart
// y deja los PNG en build/capturas/. Regla de trabajo 9 de CLAUDE.md: ver lo
// que se pinta detecta más que el analizador.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/paquetes.dart';
import 'package:mma_manager/paquetes_screen.dart';
import 'package:mma_manager/prensa.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/prensa_ui.dart';

final bool _activo = Platform.environment['CAPTURAS'] != null;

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
  final iconos = FontLoader('MaterialIcons');
  final ruta = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    iconos.addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())));
    await iconos.load();
  }
}

Future<void> _captura(WidgetTester t, Widget w, String nombre, {Size tam = const Size(390, 844)}) async {
  await t.binding.setSurfaceSize(tam);
  final key = GlobalKey();
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    home: RepaintBoundary(key: key, child: w),
  ));
  await t.pump(const Duration(milliseconds: 300));
  await t.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas').createSync(recursive: true);
    File('build/capturas/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    if (_activo) await _fuentes();
  });

  final r = Random(4);
  final cronica = cronicaDePelea(
    const DatosPelea(
      yo: 'Juan Prueba', rival: 'Carlos Vega', gana: true, empate: false, metodo: 'KO', asalto: 2, segundo: 154,
      liga: 'Ultimate Fighting Association', prestigio: 100, porTitulo: false, puestoAntes: 9, puestoDespues: 6,
      recordYo: '14-2', recordRival: '18-5', racha: 4, seguidoresGanados: 23400, bono: 'Actuación',
    ),
    r, numero: 3, dia: 14, mes: 6, ano: 2027,
  );
  final previa = previaDePelea(
    yo: 'Juan Prueba', rival: 'Carlos Vega', liga: 'Ultimate Fighting Association', prestigio: 100, porTitulo: false,
    recordYo: '13-2', recordRival: '18-4', puestoYo: 9, puestoRival: 7, edadYo: 26, edadRival: 31,
    fechaPelea: '14 de junio', r: r, numero: 2, dia: 2, mes: 5, ano: 2027,
  );
  final breveN = breve('🔥 ¡Racha de 3! Los fans empiezan a hablar de Juan Prueba.', r, numero: 1, dia: 1, mes: 5, ano: 2027);

  testWidgets('la noticia entera', (t) async {
    await _captura(t, PaginaNoticia(n: cronica), 'prensa_noticia');
  }, skip: !_activo);

  testWidgets('la portada y la lista', (t) async {
    await _captura(
      t,
      Scaffold(
        backgroundColor: AppColors.bg,
        body: ListView(padding: const EdgeInsets.all(12), children: [
          PortadaNoticia(n: cronica, onTap: () {}),
          FilaNoticia(n: previa, nueva: true, onTap: () {}),
          FilaNoticia(n: breveN, nueva: false),
        ]),
      ),
      'prensa_portada',
    );
  }, skip: !_activo);

  testWidgets('paquetes de la comunidad', (t) async {
    SharedPreferences.setMockInitialValues({});
    final p = Paquete.leer(File('paquetes/nombres_reales.json').readAsStringSync()).paquete!;
    await t.runAsync(() => ServicioPaquetes.instancia.instalar(p));
    await _captura(t, const PaquetesScreen(), 'paquetes');
    ServicioPaquetes.instancia.reiniciarParaTest();
    NameOverrides.aplicarALigas();
  }, skip: !_activo);
}
