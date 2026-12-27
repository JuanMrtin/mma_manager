// Los botones de las decisiones: la frase entera, sin encoger, en un móvil
// pequeño y con la letra grande. Con CAPTURAS=1 deja PNG en
// build/capturas/decisiones/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mi_vida_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/vestuario_screen.dart';
import 'package:mma_manager/widgets/kit.dart';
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

Manager _mgr() {
  final m = Manager(
      name: 'P',
      currentFighter: Fighter(
          name: 'Juan Molina', nickname: 'El Test', age: 27, weightClass: 'Lightweight (155 lbs)',
          striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
          power: 72, cardio: 72, chin: 72, discipline: 65, injuryProneness: 70, fightIq: 72, charisma: 60))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 250000
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 3;
  m.currentLeagueOffer = null;
  m.currentOffer = null;
  return m;
}

RandomEvent _suceso() => RandomEvent(
      'Tu entrenador te pide que elijas',
      'Te han ofrecido dos cosas a la vez y no puedes con las dos. Lo que hagas ahora se notará durante '
          'meses, en el gimnasio y fuera de él.',
      'Quedarte en tu gimnasio de siempre y decirle a la otra gente que no, aunque pagaban bastante más',
      'Irte tres semanas fuera a entrenar con ellos y volver justo para el campamento de la próxima pelea',
      (m) => 'Te quedas.',
      (m) => 'Te vas.',
      optionC: 'Pedirles un par de días para pensarlo',
      onOptionC: (m) => 'Lo piensas.',
    );

Future<void> _montar(WidgetTester t, Widget pantalla, {double alto = 780, double letra = 1}) async {
  t.view.physicalSize = Size(360 * 3, alto * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (c, hijo) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(letra)),
        child: RepaintBoundary(key: _marco, child: hijo)),
    home: pantalla,
  ));
  await t.pump(const Duration(milliseconds: 600));
}

Future<void> _foto(WidgetTester t, String nombre) async {
  if (!_capturas) return;
  // Las fotos de la cabecera, cargadas antes de sacar la captura.
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await t.pump(const Duration(milliseconds: 100));
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/decisiones').createSync(recursive: true);
    File('build/capturas/decisiones/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(5);
    await setLang('es');
  });

  testWidgets('el suceso en el Inicio: las tres opciones enteras', (t) async {
    for (final (nombre, letra) in [('inicio', 1.0), ('inicio_letra_grande', 1.3)]) {
      final m = _mgr()..pendingEvent = _suceso();
      // Si algo desborda, que la salida diga qué fila es.
      final FlutterExceptionHandler? antes = FlutterError.onError;
      FlutterError.onError = (d) {
        debugPrint(d.toString());
        antes?.call(d);
      };
      await _montar(t, HomeScreen(key: ValueKey(nombre), manager: m), letra: letra, alto: 900);
      FlutterError.onError = antes;
      expect(t.takeException(), isNull, reason: nombre);
      expect(find.byType(BotonDeOpcion), findsNWidgets(3), reason: nombre);
      // Ninguna se corta: cada texto ocupa las líneas que necesita.
      for (final String s in _suceso().opciones) {
        expect(find.text(s), findsOneWidget, reason: nombre);
      }
      await _foto(t, nombre);
    }
  });

  testWidgets('la hoja de Mi vida', (t) async {
    final m = _mgr()..pendingEvent = _suceso();
    await _montar(
        t,
        Builder(
            builder: (c) =>
                Scaffold(body: Center(child: TextButton(onPressed: () => ensenarDecision(c, m), child: const Text('ver'))))));
    await t.tap(find.text('ver'));
    await t.pump(const Duration(milliseconds: 700));
    await t.pump(const Duration(milliseconds: 700));
    expect(t.takeException(), isNull);
    expect(find.byType(BotonDeOpcion), findsNWidgets(3));
    await _foto(t, 'mi_vida');
    await t.tap(find.byType(BotonDeOpcion).first);
    await t.pump(const Duration(milliseconds: 700));
    expect(t.takeException(), isNull);
  });

  testWidgets('el vestuario', (t) async {
    final m = _mgr();
    m.scheduledFight = ScheduledFight(
        m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == m.currentFighter.weightClass && f.rank > 3),
        m.week, m.month, m.year, 90000);
    await _montar(t, VestuarioScreen(manager: m, alSalir: (_) {}), alto: 1100);
    expect(t.takeException(), isNull);
    await _foto(t, 'vestuario');
  });
}
