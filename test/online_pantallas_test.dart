// Las pantallas del online de punta a punta contra la práctica, a 360 dp y con
// las fuentes de verdad. Cualquier desborde falla. Con CAPTURAS=1 guarda PNG
// en test/online_capturas/ para verlas.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/online/dibujo/escena.dart' show AsaltoEnJaula;
import 'package:mma_manager/online/main_online.dart';
import 'package:mma_manager/online/pantallas/juego.dart';
import 'package:mma_manager/online/pantallas/piezas.dart';
import 'package:mma_manager/online/red.dart';
import 'package:mma_manager/online/reglas_online.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final String ruta =
      '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync()))))
        .load();
  }
}

Future<void> _foto(WidgetTester tester, String nombre) async {
  if (Platform.environment['CAPTURAS'] != '1') return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 2);
    final ByteData? png = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('test/online_capturas').createSync();
    File('test/online_capturas/$nombre.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Deja correr lo pendiente (imágenes, otro hilo) y avanza el reloj.
Future<void> _corre(WidgetTester tester, [int veces = 6]) async {
  for (int i = 0; i < veces; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  testWidgets('de crear el peleador al resultado y el gimnasio', (tester) async {
    await tester.runAsync(_fuentes);
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(7);
    tester.view
      ..physicalSize = const Size(720, 1480)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    DateTime ahora = DateTime(2026, 3, 1);
    // Cada consulta avanza el reloj de la práctica: así llega el rival.
    final ServicioPractica servicio =
        ServicioPractica(reloj: () => ahora = ahora.add(const Duration(seconds: 1)));

    await tester.pumpWidget(RepaintBoundary(key: _marco, child: AppOnline(servicio: servicio)));
    await _corre(tester, 2);
    await _foto(tester, '1_crear');
    await tester.enterText(find.byType(TextField), 'Ana Ruiz');
    await tester.pump();
    await tester.tap(find.text('Crear peleador'.toUpperCase()).evaluate().isEmpty
        ? find.text('Crear peleador')
        : find.text('Crear peleador'.toUpperCase()));
    await _corre(tester, 2);
    await _foto(tester, '2_inicio');

    for (final (i, nombre) in const [(1, 'peleador'), (3, 'divisiones'), (0, 'vuelta')]) {
      await tester.tap(find.byKey(Key('pestana_$i')));
      await _corre(tester, 3);
      await _foto(tester, '2_$nombre');
    }
    await tester.tap(find.byKey(const Key('buscarPelea')));
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    await _foto(tester, '3_buscando');
    await _corre(tester, 8);
    expect(find.byKey(const Key('listoParaElAsalto')), findsOneWidget);
    await _foto(tester, '4_rincon');
    await tester.tap(find.byKey(const Key('listoParaElAsalto')));
    await _corre(tester, 6);
    expect(find.byType(AsaltoEnJaula), findsOneWidget);
    final Stopwatch carga = Stopwatch()..start();
    while (find.byType(CircularProgressIndicator).evaluate().isNotEmpty && carga.elapsed.inSeconds < 30) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // ignore: avoid_print
    print('PREPARAR EL ASALTO: ${carga.elapsedMilliseconds} ms');
    // El asalto dura un minuto: se miran varios momentos.
    for (int i = 0; i < 80 && find.byType(AsaltoEnJaula).evaluate().isNotEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 900));
      if (i % 3 == 1) await _foto(tester, '5_jaula_${i.toString().padLeft(2, '0')}');
    }
    expect(find.byType(AsaltoEnJaula), findsNothing);
    // El resto de la pelea, sin mirar.
    bool fotoDelRincon = false;
    for (int i = 0; i < 400; i++) {
      if (find.text('Continuar').evaluate().isNotEmpty || find.text('CONTINUAR').evaluate().isNotEmpty) break;
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(seconds: 1));
      final Finder listo = find.byKey(const Key('listoParaElAsalto'));
      if (listo.evaluate().isNotEmpty) {
        if (!fotoDelRincon) await _foto(tester, '4_rincon_2');
        fotoDelRincon = true;
        await tester.tap(listo);
        await tester.pump();
      }
    }
    await _foto(tester, '6_resultado');
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pump(const Duration(seconds: 1));
    await _foto(tester, '6_resultado_abajo');
    final Finder sigue = find.text('CONTINUAR').evaluate().isNotEmpty ? find.text('CONTINUAR') : find.text('Continuar');
    await tester.tap(sigue);
    await _corre(tester, 3);
    await tester.pump(const Duration(seconds: 1));
    await _foto(tester, '6_vuelta_con_historial');
    await tester.tap(find.byKey(const Key('pestana_2')));
    await _corre(tester, 3);
    await _foto(tester, '7_gimnasio');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }, timeout: const Timeout(Duration(minutes: 6)));

  testWidgets('el combate de ascenso y la cima', (tester) async {
    await tester.runAsync(_fuentes);
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..physicalSize = const Size(720, 1480)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final ServicioPractica antes = ServicioPractica();
    await antes.crear('Ana Ruiz', EstiloOnline.striker, List.filled(8, 60));
    final SharedPreferences p = await SharedPreferences.getInstance();

    for (final (division, puntos, nombre) in const [(3, 1600, '8_ascenso'), (7, 930, '9_leyenda')]) {
      final Map<String, dynamic> j = jsonDecode(p.getString('mma_online_practica')!) as Map<String, dynamic>;
      (j['yo'] as Map<String, dynamic>)
        ..['division'] = division
        ..['puntos'] = puntos
        ..['marca'] = 3;
      await p.setString('mma_online_practica', jsonEncode(j));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
          RepaintBoundary(key: _marco, child: AppOnline(key: Key(nombre), servicio: ServicioPractica())));
      await _corre(tester, 4);
      await _foto(tester, nombre);
    }
    await tester.tap(find.byKey(const Key('pestana_3')));
    await _corre(tester, 3);
    await _foto(tester, '9_leyenda_divisiones');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('las insignias y el ascenso', (tester) async {
    await tester.runAsync(_fuentes);
    tester.view
      ..physicalSize = const Size(720, 1480)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(
      key: _marco,
      child: MaterialApp(
        theme: AppTheme.theme,
        home: Scaffold(
          backgroundColor: AppColors.bg,
          body: ListView(padding: const EdgeInsets.all(12), children: [
            Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              for (int d = 1; d <= 7; d++) EscudoDivision(d, lado: 106),
            ]),
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, spacing: 4, children: [
              for (int d = 1; d <= 7; d++) EscudoDivision(d, lado: 46, apagado: true),
            ]),
            const SizedBox(height: 12),
            const Ascenso(antes: 4, ahora: 5),
          ]),
        ),
      ),
    ));
    await _corre(tester, 3);
    await _foto(tester, '0_insignias');
  });
}
