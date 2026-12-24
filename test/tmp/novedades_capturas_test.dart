// Capturas de lo último (diciembre de 2026): CAPTURAS=1.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cartas.dart';
import 'package:mma_manager/cartas_screen.dart';
import 'package:mma_manager/cicatrices.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/ultima_pelea.dart';
import 'package:mma_manager/ultima_pelea_screen.dart';
import 'package:mma_manager/vestuario_screen.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

import '../apoyo/decisiones.dart';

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
  final ruta = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())))).load();
  }
}

Future<void> _foto(WidgetTester t, Widget w, String nombre, {double alto = 740, Future<void> Function()? antes}) async {
  t.view
    ..physicalSize = Size(360, alto) * 2.5
    ..devicePixelRatio = 2.5;
  await t.pumpWidget(RepaintBoundary(key: _marco, child: MaterialApp(debugShowCheckedModeBanner: false, theme: AppTheme.theme, home: w)));
  if (antes != null) await antes();
  for (int i = 0; i < 24; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await t.pump(const Duration(milliseconds: 120));
  }
  expect(t.takeException(), isNull);
  if (Platform.environment['CAPTURAS'] == null) return;
  await t.runAsync(() async {
    final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image im = await ro.toImage(pixelRatio: 2.5);
    final b = await im.toByteData(format: ui.ImageByteFormat.png);
    File('build/capturas/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(b!.buffer.asUint8List());
  });
}

Future<Manager> _m() async {
  final m = await abrir();
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..currentLeagueOffer = null
    ..pendingEvent = null
    ..injuredWeeks = 0
    ..suspensionMedica = 0
    ..isProfessional = true;
  m.asegurarLosTuyos();
  return m;
}

void main() {
  tearDown(() => sembrarAzar(null));

  testWidgets('la cara', (t) async {
    await t.runAsync(_fuentes);
    await _foto(
        t,
        Scaffold(
          body: Center(
            child: Wrap(spacing: 10, runSpacing: 10, children: const [
              CaraDeLuchador(nombre: 'Javier Mora', senales: Senales(), esquina: AppColors.gold, lado: 160),
              CaraDeLuchador(nombre: 'Javier Mora ', senales: Senales(cejaIzquierda: 3, cejaDerecha: 1, nariz: 3, oreja: 3, pomulo: 2, canas: 2), esquina: AppColors.gold, lado: 160),
              CaraDeLuchador(nombre: 'Luis Peña', senales: Senales(), esquina: AppColors.gold, lado: 160),
              CaraDeLuchador(nombre: 'Luis Peña ', senales: Senales(cejaIzquierda: 2, nariz: 2, oreja: 3, canas: 3), esquina: AppColors.gold, lado: 160),
            ]),
          ),
        ),
        'nov_cara');
  });

  testWidgets('la última pelea', (t) async {
    await t.runAsync(_fuentes);
    late Manager m;
    await t.runAsync(() async => m = await _m());
    await _foto(t, AnunciarLaUltimaScreen(manager: m), 'nov_ultima', alto: 1250);
    m.anunciarLaUltima(m.rivalesDeLaUltima.first.el, m.ciudadesDeLaUltima.first, m.quienTeAcompana.first);
    await _foto(t, VestuarioScreen(manager: m, alSalir: (_) {}), 'nov_vestuario_ultima', alto: 1300);
    final sf = m.scheduledFight!;
    m.scheduledFight = null;
    m.trasLaUltimaPelea(sf, gano: true, metodo: 'KO');
    m.ultimaPelea!.prometido = m.casa.estan.first.clave;
    await _foto(t, DespuesDeLaUltimaScreen(manager: m), 'nov_despues');
  });

  testWidgets('el vestuario', (t) async {
    await t.runAsync(_fuentes);
    late Manager m;
    await t.runAsync(() async => m = await _m());
    m.firmarPelea(rivalDe(m, 2), avances: 10);
    m.scheduledFight!
      ..campamento = 3
      ..avancesConPlan = 8
      ..videoDelRival = true
      ..vestuario = 'camilla||0';
    await _foto(t, VestuarioScreen(manager: m, alSalir: (_) {}), 'nov_vestuario', alto: 1150);
  });

  testWidgets('las cartas', (t) async {
    await t.runAsync(_fuentes);
    late Manager m;
    await t.runAsync(() async => m = await _m());
    sembrarAzar(5);
    final e = FightEngine()..winMethod = 'KO';
    for (int i = 0; i < 4; i++) {
      final r = rivalDe(m, i);
      m.cartasDeLaPelea(e, r, gano: true, rangoRival: i, titulo: i == 0, ganoElCinturon: i == 0, defendio: i == 1);
    }
    for (int i = 0; i < 5; i++) {
      m.cartas.ultimoSobre = 0;
      m.abrirElSobre();
    }
    m.cartas.todas.skip(3).forEach((c) => c.nueva = false);
    m.cartas.ultimoSobre = 0;
    Widget app() => Scaffold(body: CartasScreen(manager: m, alCambiar: () {}));
    await _foto(t, app(), 'nov_cartas');
    await _foto(t, app(), 'nov_directo', alto: 1200, antes: () async {
      await t.tap(find.byKey(const Key('paginaCartas_directo')));
      await t.pump();
      await t.tap(find.byKey(const Key('abrirSobre')));
      await t.pump();
    });
    await _foto(t, app(), 'nov_completar', antes: () async {
      await t.tap(find.byKey(const Key('paginaCartas_completar')));
      await t.pump();
    });
  });
}
