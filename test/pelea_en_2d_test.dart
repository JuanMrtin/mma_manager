// La pelea entera en 2D (Ajustes): lo que se dibuja de cada minuto en MMA y en
// los deportes de ring, y las pantallas a 360. Con CAPTURAS=1 deja PNG.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart' show Deporte;
import 'package:mma_manager/fight_engine.dart' show FightState;
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/main.dart' show FightScreen, SettingsScreen;
import 'package:mma_manager/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final String ruta = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())))).load();
  }
}

Future<void> _pon(WidgetTester tester, Widget w, {double alto = 640}) async {
  tester.view
    ..physicalSize = Size(360 * 2, alto * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.theme,
    debugShowCheckedModeBanner: false,
    builder: (_, child) => RepaintBoundary(key: _marco, child: child),
    home: w,
  ));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _foto(WidgetTester tester, String nombre) async {
  if (!_capturas) return;
  for (int i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('test/capturas_2d/pelea2d_$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
    img.dispose();
  });
}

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
    charisma: 60);

/// Un minuto movido: de todo.
CuentasDePelea _despues() => CuentasDePelea(
    golpes: const [9, 6],
    lanzados: const [20, 15],
    zonas: const [
      [5, 2, 2],
      [3, 2, 1]
    ],
    intentos: const [2, 1],
    derribos: const [1, 0],
    llaves: const [1, 0],
    caidas: const [1, 0],
    estado: FightState.groundGuard,
    minuto: 2);

const Set<Accion> _patadas = {Accion.patadaBaja, Accion.patadaCuerpo, Accion.patadaAlta};
const Set<Accion> _delSuelo = {
  Accion.derribo,
  Accion.derriboParado,
  Accion.intentoDeSumision,
  Accion.golpeEnElSuelo,
  Accion.alSuelo,
  Accion.levantarse,
  Accion.pase,
  Accion.raspado,
};

void main() {
  setUpAll(_fuentes);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppPrefs.peleaEn2D = true;
  });
  tearDown(() {
    AppPrefs.peleaEn2D = false;
    sembrarAzar(null);
  });

  group('lo que se dibuja de un minuto', () {
    test('cada deporte, solo con lo suyo', () {
      for (int semilla = 0; semilla < 40; semilla++) {
        final Set<Accion> box = {
          for (final s in guionDelMinuto(n: 1, antes: CuentasDePelea(), despues: _despues(), deporte: Deporte.boxeo, semilla: semilla).sucesos) s.accion
        };
        expect(box.intersection({..._patadas, ..._delSuelo, Accion.rodilla, Accion.codo}), isEmpty, reason: 'boxeo $semilla: $box');
        final Set<Accion> kick = {
          for (final s in guionDelMinuto(n: 1, antes: CuentasDePelea(), despues: _despues(), deporte: Deporte.kickboxing, semilla: semilla).sucesos) s.accion
        };
        expect(kick.intersection({..._delSuelo, Accion.codo}), isEmpty, reason: 'kick $semilla: $kick');
        final full = guionDelMinuto(n: 1, antes: CuentasDePelea(), despues: _despues(), deporte: Deporte.fullContact, semilla: semilla).sucesos;
        expect(full.where((s) => s.accion == Accion.patadaBaja || s.accion == Accion.rodilla || s.accion == Accion.clinch), isEmpty);
      }
    });

    test('en MMA salen el derribo, la llave y la caída, en orden y sin pisarse', () {
      final t = guionDelMinuto(n: 7, antes: CuentasDePelea(), despues: _despues(), semilla: 3);
      expect(t.n, 7);
      expect(t.sucesos.first.accion, Accion.saludo);
      final acciones = [for (final s in t.sucesos) s.accion];
      expect(acciones, containsAll([Accion.derribo, Accion.intentoDeSumision, Accion.caida]));
      for (int i = 1; i < t.sucesos.length; i++) {
        expect(t.sucesos[i].ms, greaterThanOrEqualTo(t.sucesos[i - 1].fin));
      }
      expect(acciones, isNot(contains(Accion.finDeLaPelea)));
    });

    test('cómo acaba: el KO tira, el TKO y el suelo se celebran, las tarjetas no', () {
      List<Suceso> con(FinDeLaPelea2D fin, {FightState estado = FightState.standing}) => guionDelMinuto(
          n: 1,
          antes: CuentasDePelea(minuto: 2, estado: estado),
          despues: CuentasDePelea(golpes: const [3, 0], lanzados: const [5, 0], estado: estado, minuto: 3),
          fin: fin,
          semilla: 1).sucesos;
      expect(con(FinDeLaPelea2D.del('KO', true, null)).last.accion, Accion.finDeLaPelea);
      expect(con(FinDeLaPelea2D.del('TKO', true, null)).last.accion, Accion.celebracion);
      expect(con(FinDeLaPelea2D.del('KO', false, null), estado: FightState.groundMount).last.accion, Accion.celebracion);
      expect(con(FinDeLaPelea2D.del('SUB', false, null), estado: FightState.groundBack).last.accion, Accion.finDeLaPelea);
      expect(con(FinDeLaPelea2D.del('SUB', false, null), estado: FightState.groundBack).last.quien, 1);
      for (final m in ['DEC', 'DRAW', 'NC']) {
        final l = con(FinDeLaPelea2D.del(m, true, null));
        expect(l.map((s) => s.accion), isNot(anyOf(contains(Accion.celebracion), contains(Accion.finDeLaPelea))), reason: m);
      }
    });
  });

  for (final (nombre, pantalla) in [
    ('mma', () => FightScreen(playerFighter: _f('Juan Tester', 72), opponentFighter: _f('Rival Tester', 72), momentosEnVideo: true)),
    ('boxeo', () => FightScreen(playerFighter: _f('Juan Tester', 72), opponentFighter: _f('Rival Tester', 72), boxeo: true, momentosEnVideo: true)),
    (
      'muay_thai',
      () => FightScreen(
          playerFighter: _f('Juan Tester', 72),
          opponentFighter: _f('Rival Tester', 72),
          boxeo: true,
          kick: true,
          deporte: Deporte.muayThai,
          momentosEnVideo: true)
    ),
  ]) {
    testWidgets('$nombre se ve entera en 2D, de la campana al resultado', (tester) async {
      sembrarAzar(4);
      await _pon(tester, pantalla());
      await tester.tap(find.text('QUE SUENE LA CAMPANA'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(Combate2D), findsOneWidget);
      int minutos = 0;
      for (int i = 0; i < 200 && find.text('VER EL RESULTADO').evaluate().isEmpty; i++) {
        // Si el rival se rompe algo, se decide antes de seguir.
        if (find.byKey(const Key('irAPorLaLesion')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('irAPorLaLesion')));
          await tester.pump(const Duration(milliseconds: 500));
          continue;
        }
        await tester.tap(find.text('SIGUIENTE MINUTO'));
        // Un rato de dibujo, y el resto se salta.
        for (int k = 0; k < 8; k++) {
          await tester.pump(const Duration(milliseconds: 250));
          expect(tester.takeException(), isNull, reason: '$nombre, minuto $minutos');
          if (minutos < 4 && (k == 2 || k == 6)) await _foto(tester, '${nombre}_${minutos}_$k');
        }
        if (find.text('SIGUIENTE MINUTO').evaluate().isNotEmpty) await tester.tap(find.text('SIGUIENTE MINUTO'));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        minutos++;
        expect(tester.takeException(), isNull, reason: '$nombre, minuto $minutos');
      }
      expect(find.text('VER EL RESULTADO'), findsWidgets);
      await tester.pump(const Duration(seconds: 3));
      await _foto(tester, '${nombre}_final');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('se elige en Ajustes y se guarda', (tester) async {
    AppPrefs.peleaEn2D = false;
    await _pon(tester, const SettingsScreen());
    await tester.ensureVisible(find.byKey(const Key('peleasEn2D')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('peleasEn2D')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(AppPrefs.peleaEn2D, isTrue);
    expect((await SharedPreferences.getInstance()).getBool('mma_pref_pelea_2d'), isTrue);
    await _foto(tester, 'ajustes');
    await tester.tap(find.byKey(const Key('peleasEnTexto')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(AppPrefs.peleaEn2D, isFalse);
  });
}
