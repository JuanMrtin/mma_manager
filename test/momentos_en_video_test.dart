// Los momentos clave de la pelea se ven antes de contarse (diciembre de 2026).
// El jugador: "que en los momentos clave salte el vídeo, y mientras lo estés
// viendo no sabes qué va a pasar; y ya después que ponga ese diálogo".
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/lesion_pelea.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/theme/app_theme.dart';

Fighter _f(String n, int nivel) => Fighter(
  name: n,
  nickname: '',
  age: 27,
  weightClass: 'Lightweight (155 lbs)',
  striking: nivel,
  grappling: nivel,
  submissions: nivel,
  takedownDefense: nivel,
  power: nivel,
  cardio: nivel,
  chin: nivel,
  discipline: 65,
  injuryProneness: 70,
  fightIq: nivel,
  charisma: 60,
);

final bool _capturas = Platform.environment['CAPTURAS'] != null;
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
  final iconos = FontLoader('MaterialIcons');
  final ruta =
      '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    iconos.addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())));
    await iconos.load();
  }
}

/// Con CAPTURAS=1, un PNG en build/capturas/idiomas.
Future<void> _captura(WidgetTester t, String nombre) async {
  if (!_capturas) return;
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/idiomas').createSync(recursive: true);
    File('build/capturas/idiomas/es_$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  // Con semilla, cada pelea es siempre la misma. Unas acaban por KO o por una
  // llave que se ve, otras sin vídeo del final: ninguna puede destriparse.
  for (final semilla in [1, 2, 3, 4, 13]) {
    testWidgets('el final se ve en vídeo sin destripar y luego se cuenta (semilla $semilla)', (t) async {
      FightScreen.videosDeMomentos = true;
      addTearDown(() => FightScreen.videosDeMomentos = false);
      if (_capturas) await _fuentes();
      t.view.physicalSize = const Size(360 * 3, 720 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      sembrarAzar(semilla);
      addTearDown(() => sembrarAzar(null));
      FightEngine? motor;
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
          home: Builder(
            builder: (ctx) => TextButton(
              onPressed: () async {
                final r = await Navigator.push(
                  ctx,
                  MaterialPageRoute(
                    builder: (_) => FightScreen(
                      playerFighter: _f('Juan Tester', 95),
                      opponentFighter: _f('Rival Tester', 35),
                      momentosEnVideo: true,
                    ),
                  ),
                );
                motor = r is FightEngine ? r : null;
              },
              child: const Text('ir'),
            ),
          ),
        ),
      );
      await t.tap(find.text('ir'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('QUE SUENE LA CAMPANA'));
      await t.pump(const Duration(milliseconds: 200));

      int videos = 0;
      for (int i = 0; i < 40; i++) {
        final video = find.byKey(const Key('momentoEnVideo'));
        if (video.evaluate().isNotEmpty) {
          videos++;
          // Mientras se ve, la frase solo avisa: ni KO ni sumisión ni caída.
          final String avance = (t.widget(find.byKey(const Key('momentoEnVideo'))) as dynamic).avance as String;
          expect(avance, isNot(contains('KO')));
          expect(find.textContaining(RegExp('seguir la pelea', caseSensitive: false)), findsOneWidget);
          await t.pump(const Duration(milliseconds: 1500));
          await _captura(t, 'momento_en_video_$videos');
          await t.pump(const Duration(seconds: 3));
          await t.tap(find.byKey(const Key('resumenSiguiente')));
          await t.pump();
          await t.pump(const Duration(milliseconds: 600));
          await _captura(t, 'momento_contado_$videos');
          continue;
        }
        if (find.byKey(const Key('medicoVeoBien')).evaluate().isNotEmpty) {
          await t.tap(find.byKey(const Key('medicoVeoBien')));
          await t.pump(const Duration(milliseconds: 400));
          continue;
        }
        final boton = find.text('AVANZAR');
        if (boton.evaluate().isEmpty) break;
        await t.tap(boton, warnIfMissed: false);
        await t.pump();
        // El movimiento del vídeo se calcula en otro hilo antes de abrirlo: se
        // le deja tiempo de verdad, y el reloj pasa de su tope de 600 ms.
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await t.pump(const Duration(milliseconds: 700));
        await t.pump();
      }
      // Ya contado: el telón está y la pelea entrega el resultado al salir.
      await t.pump(const Duration(seconds: 3));
      await t.binding.handlePopRoute();
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(motor?.isFinished, isTrue);
      // Se ha visto algo, salvo que acabe de una forma que no tiene vídeo.
      final bool sinVideo = motor!.winMethod == 'NC' || motor!.winMethod == 'DQ' || motor!.winMethod == 'DEC';
      if (!sinVideo) expect(videos, greaterThan(0), reason: '${motor!.winMethod} ${motor!.armaDelFinal}');
    });
  }

  // En la 41 el rival se lesiona y el juego pregunta (1 de cada 40 peleas).
  for (final int? semilla in [null, 41]) {
  testWidgets('en automático los vídeos se cierran solos y la pelea llega al final (${semilla ?? 'al azar'})', (t) async {
    FightScreen.videosDeMomentos = true;
    addTearDown(() => FightScreen.videosDeMomentos = false);
    FightScreen.correSola = true;
    addTearDown(() => FightScreen.correSola = false);
    t.view.physicalSize = const Size(360 * 3, 720 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    sembrarAzar(semilla);
    addTearDown(() => sembrarAzar(null));
    bool preguntado = false;
    FightEngine? acabada;
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (_) => FightScreen(
                  playerFighter: _f('Juan Tester', 72),
                  opponentFighter: _f('Rival Tester', 68),
                  momentosEnVideo: true,
                  alTerminar: (e) => acabada = e,
                ),
              ),
            ),
            child: const Text('ir'),
          ),
        ),
      ),
    );
    await t.tap(find.text('ir'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('QUE SUENE LA CAMPANA'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.text('AVANZAR'));
    await t.pump();

    // Solo se vuelve a tocar en cada descanso: ni vídeos ni minutos.
    for (int i = 0; i < 600 && acabada == null; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 250));
      // Lo único que para al automático: el rival se rompe y decides tú.
      if (find.byKey(const Key('irAPorLaLesion')).evaluate().isNotEmpty) {
        preguntado = true;
        await t.tap(find.byKey(const Key('irAPorLaLesion')));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      }
      // O un corte feo para el combate.
      if (find.byKey(const Key('medicoVeoBien')).evaluate().isNotEmpty) {
        await t.tap(find.byKey(const Key('medicoVeoBien')));
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
      }
      // En el descanso la pelea espera: se sale al siguiente asalto.
      final sigue = find.text('AVANZAR');
      if (acabada == null && sigue.evaluate().isNotEmpty && find.byKey(const Key('momentoEnVideo')).evaluate().isEmpty) {
        await t.tap(sigue, warnIfMissed: false);
        await t.pump();
      }
    }
    if (semilla != null) expect(preguntado, isTrue, reason: 'en esta pelea el rival se lesiona');
    expect(acabada?.isFinished, isTrue, reason: 'el automático no se queda parado en un vídeo');
    // El vídeo del final (un KO dura unos seis segundos) también se cierra solo.
    for (int k = 0; k < 40 && find.byKey(const Key('momentoEnVideo')).evaluate().isEmpty; k++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    for (int k = 0; k < 40 && find.byKey(const Key('momentoEnVideo')).evaluate().isNotEmpty; k++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('momentoEnVideo')), findsNothing);
  });
  }

  // El rival se rompe algo y solo lo has visto tú: en el descanso decides.
  for (final avisar in [true, false]) {
    testWidgets('con el rival roto decides tú (${avisar ? 'pedir el médico' : 'ir a por ello'})', (t) async {
      FightScreen.videosDeMomentos = true;
      addTearDown(() => FightScreen.videosDeMomentos = false);
      if (_capturas) await _fuentes();
      t.view.physicalSize = const Size(360 * 3, 720 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      sembrarAzar(4);
      addTearDown(() => sembrarAzar(null));
      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
        home: FightScreen(playerFighter: _f('Juan Tester', 70), opponentFighter: _f('Rival Tester', 72), momentosEnVideo: true),
      ));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('QUE SUENE LA CAMPANA'));
      await t.pump(const Duration(milliseconds: 200));
      final FightEngine motor = (t.state(find.byType(FightScreen)) as dynamic).engine as FightEngine;
      final Finder clave = find.byKey(Key(avisar ? 'pedirQueLoParen' : 'irAPorLaLesion'));
      for (int i = 0; i < 80 && clave.evaluate().isEmpty && !motor.isFinished; i++) {
        motor.lesionB ??= LesionDePelea(ZonaLesionPelea.rodilla, 1);
        if (find.byKey(const Key('medicoVeoBien')).evaluate().isNotEmpty) {
          await t.tap(find.byKey(const Key('medicoVeoBien')));
          await t.pump(const Duration(milliseconds: 400));
        }
        final sigue = find.byKey(const Key('resumenSiguiente'));
        if (sigue.evaluate().isNotEmpty) {
          await t.pump(const Duration(seconds: 5));
          await t.tap(sigue);
        } else if (find.text('AVANZAR').evaluate().isNotEmpty) {
          await t.tap(find.text('AVANZAR'), warnIfMissed: false);
        }
        await t.pump();
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump(const Duration(milliseconds: 700));
      }
      expect(clave, findsOneWidget);
      expect(t.takeException(), isNull);
      await _captura(t, 'rival_roto');
      await t.tap(clave);
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(motor.anteLaLesion, avisar ? 2 : 1);
      expect(clave, findsNothing);
      await _captura(t, 'rival_roto_${avisar ? 'medico' : 'a_por_ello'}');
      // No vuelve a preguntar.
      if (!motor.isFinished && find.text('AVANZAR').evaluate().isNotEmpty) {
        await t.tap(find.text('AVANZAR'), warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 700));
        expect(clave, findsNothing);
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
}
