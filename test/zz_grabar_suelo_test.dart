// Graba el suelo: una pelea de MMA entre dos luchadores de suelo y un combate
// de jiu-jitsu. Solo en la rama diag, con GRABAR=1.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/main.dart' show FightScreen;
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/recintos.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tatami_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _grabar = Platform.environment['GRABAR'] == '1';
final GlobalKey _marco = GlobalKey();

/// Fotogramas por segundo del vídeo: treinta, como los momentos.
int _fps = 30;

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

/// La cámara: cada vez que se avanza, un fotograma más.
class _Camara {
  _Camara(this.tester, this.carpeta) {
    final d = Directory(carpeta);
    if (d.existsSync()) d.deleteSync(recursive: true);
    d.createSync(recursive: true);
  }
  final WidgetTester tester;
  final String carpeta;
  int n = 0;

  Future<void> rueda([int fotogramas = 1]) async {
    for (int i = 0; i < fotogramas; i++) {
      await tester.pump(Duration(microseconds: 1000000 ~/ _fps));
      await tester.runAsync(() async {
        final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1.5);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$carpeta/${(n++).toString().padLeft(5, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
        img.dispose();
      });
    }
  }

  /// Deja que lleguen las imágenes y texturas.
  Future<void> asentar() async {
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

Future<void> _pon(WidgetTester tester, Widget w) async {
  tester.view
    ..physicalSize = const Size(720, 1600)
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

Fighter _l(String n) => Fighter(
    name: n,
    nickname: '',
    age: 27,
    weightClass: 'Lightweight (155 lbs)',
    striking: 52,
    grappling: 88,
    submissions: 66,
    takedownDefense: 52,
    power: 35,
    cardio: 90,
    chin: 95,
    discipline: 70,
    injuryProneness: 90,
    fightIq: 78,
    charisma: 60);

void main() {
  setUpAll(_fuentes);
  setUp(() {
    AppPrefs.peleaEn2D = true;
    FightScreen.correSola = true;
  });
  tearDown(() {
    AppPrefs.peleaEn2D = false;
    FightScreen.correSola = false;
    sembrarAzar(null);
  });

  testWidgets('graba mucho suelo en MMA', (tester) async {
    sembrarAzar(3);
    final _Camara camara = _Camara(tester, 'build/grabacion/mma');
    await _pon(tester, FightScreen(playerFighter: _l('Juan Martín'), opponentFighter: _l('Rubén Ortega'),
        momentosEnVideo: true, recinto: Recinto.de('UFA', 100, 'UFA')));
    await camara.asentar();
    await tester.tap(find.text('QUE SUENE LA CAMPANA'));
    await camara.rueda(_fps);
    await tester.tap(find.byKey(const Key('avanzar')));
    int i = 0, parada = 0;
    while (find.text('VER EL RESULTADO').evaluate().isEmpty && i < _fps * 180) {
      await camara.rueda();
      expect(tester.takeException(), isNull);
      i++;
      for (final String clave in ['medicoVeoBien', 'irAPorLaLesion']) {
        if (find.byKey(Key(clave)).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(Key(clave)));
          await camara.rueda(_fps);
        }
      }
      parada = find.text('AVANZAR').evaluate().isNotEmpty ? parada + 1 : 0;
      if (parada > _fps * 2 && find.text('VER EL RESULTADO').evaluate().isEmpty) {
        await tester.tap(find.byKey(const Key('avanzar')), warnIfMissed: false);
        parada = 0;
      }
    }
    await camara.rueda(_fps * 2);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }, skip: !_grabar, timeout: const Timeout(Duration(minutes: 60)));

  testWidgets('graba una superpelea de jiu-jitsu entera', (tester) async {
    late _Camara camara;
    // Con un rival a su altura. Una sumisión puede acabar en un minuto: se
    // graban varios y se queda el más largo.
    String mejor = '';
    int largo = 0;
    for (int semilla = 5; semilla <= 24; semilla++) {
      sembrarAzar(semilla);
      final bytes = File('test/partidas/v8/campeon.json.gz').readAsBytesSync();
      SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
      final Manager m = (await tester.runAsync(() async => (await SaveGame.load())!))!
        ..pendingEvent = null
        ..currentOffer = null
        ..scheduledFight = null
        ..injuredWeeks = 0
        ..fatigue = 10;
      // La partida de prueba guarda otro nombre: aquí, un peleador.
      m.currentFighter.name = 'Diego Prueba';
      m.asegurarLosTuyos();
      m.abrirLosDeportes();
      m.fichaDe(Deporte.jiujitsu)
        ..hecho = 28
        ..cima = 28
        ..desde = m.mesDeHoy - 30
        ..dedicas = 1
        ..maestro = 1;
      // Contra el mejor de su peso: un combate disputado.
      final int cat = disciplina(Deporte.jiujitsu).categoriaPara(m.currentFighter.weightClass);
      final gente = [for (final a in m.mundoDeDeportes.gente[Deporte.jiujitsu]!) if (a.cat == cat) a]
        ..sort((a, b) => (a.nivel - 76).abs().compareTo((b.nivel - 76).abs()));
      m.firmarPropuesta(m.queTeLlamen(orgDeDeporte('bj.velada')!, contra: gente[semilla % 3].id));
      m.scheduledFight!
        ..targetWeek = m.week
        ..targetMonth = m.month
        ..targetYear = m.year;
      camara = _Camara(tester, 'build/grabacion/bjj_$semilla');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      await _pon(tester, TatamiScreen(key: ValueKey(semilla), manager: m, momentosEnVideo: true, alCerrar: (_) async {}));
      await camara.asentar();
      await camara.rueda(_fps * 2);
      await tester.tap(find.byKey(const Key('salirAlTapiz')));
      await camara.rueda(_fps);
      await tester.tap(find.byKey(const Key('siguienteTramo')));
      int i = 0, parada = 0;
      while (find.byKey(const Key('seguirElTorneo')).evaluate().isEmpty && i < _fps * 150) {
        await camara.rueda();
        expect(tester.takeException(), isNull);
        i++;
        parada = find.text('AVANZAR').evaluate().isNotEmpty ? parada + 1 : 0;
        if (parada > _fps * 2 && find.byKey(const Key('siguienteTramo')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('siguienteTramo')), warnIfMissed: false);
          parada = 0;
        }
      }
      await camara.rueda(_fps * 2);
      if (camara.n > largo) {
        largo = camara.n;
        mejor = camara.carpeta;
      }
      if (camara.n > _fps * 70) break;
    }
    Directory(mejor).renameSync('build/grabacion/bjj');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }, skip: !_grabar, timeout: const Timeout(Duration(minutes: 40)));

}
