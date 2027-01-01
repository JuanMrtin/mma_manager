// Graba peleas enteras en 2D, fotograma a fotograma, para verlas en vídeo. Solo
// con GRABAR=1 (.github/workflows/grabar.yml); sin él no hace nada. Se graba
// al cambiar este archivo (cada grabación, desde cero; la última, con los derribos
// y el suelo nuevos, los escenarios por promotora -la de MMA, en la UFA- y las
// manos que ya no se quedan en el aire). Después: golpes limpios que se ven
// entrar, derribo con forcejeo, defensa del derribo y clinch con agarres. Luego:
// la cámara más cerca, la luz detrás y el rótulo de lo que se ve, sin adelantarse
// ni quedarse atrás. Ahora, con las marcas del castigo,
// el cansancio, las estelas y los flashes. Y con la pausa tras cada punto.
// Y con la reja, las cuerdas y la valla, los rótulos y la cámara lenta. Con el
// árbitro de pie, la parada por lesión paso a paso y los derribos sin vuelos.
// Y andando paso a paso hasta la reja, que entra en plano según se acercan,
// sin que el árbitro cruce la pantalla de un salto ni floten al acabar. La de
// MMA, a treinta por segundo, y la parada paso a paso. Los dos a treinta, con
// el ritmo que se adapta al móvil y el árbitro dentro toda la pelea.
// Y los finales claros: la llave llena el círculo y se rinde, y la parada
// es con el otro en la lona sin defenderse.
// El que gana sigue pegando hasta que el árbitro le separa, y los movimientos
// ya no dan saltos.
// El que cae, cae en el mismo golpe (sin conteo en la MMA) y todo golpe que
// suma llega a tocar.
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

/// Pelea hasta el resultado. Antes del fotograma [desde] solo pasa, sin
/// grabar. Devuelve en qué fotograma se supo el resultado.
Future<int> _hastaElResultado(WidgetTester tester, _Camara camara, {required int desde}) async {
  int i = 0, parada = 0;
  Future<void> corre([int n = 1]) async {
    for (int k = 0; k < n; k++, i++) {
      if (i >= desde) {
        await camara.rueda();
      } else {
        await tester.pump(Duration(microseconds: 1000000 ~/ _fps));
      }
    }
  }

  await tester.tap(find.text('QUE SUENE LA CAMPANA'));
  await corre(_fps);
  await tester.tap(find.byKey(const Key('avanzar')));
  while (find.text('VER EL RESULTADO').evaluate().isEmpty && i < 14000) {
    await corre();
    expect(tester.takeException(), isNull);
    for (final String clave in ['medicoVeoBien', 'irAPorLaLesion']) {
      if (find.byKey(Key(clave)).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(Key(clave)));
        await corre(_fps);
      }
    }
    parada = find.text('AVANZAR').evaluate().isNotEmpty ? parada + 1 : 0;
    if (parada > _fps * 2 && find.text('VER EL RESULTADO').evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('avanzar')), warnIfMissed: false);
      parada = 0;
    }
  }
  return i;
}

Fighter _f(String n, int nivel, {required int poder, int? sumision, int? derribo, int? golpeo, int chin = 92}) => Fighter(
    name: n,
    nickname: '',
    age: 27,
    weightClass: 'Lightweight (155 lbs)',
    striking: golpeo ?? nivel,
    grappling: derribo ?? nivel,
    submissions: sumision ?? nivel - 8,
    takedownDefense: derribo ?? nivel,
    power: poder,
    cardio: 82,
    chin: chin,
    discipline: 70,
    injuryProneness: 80,
    fightIq: nivel,
    charisma: 60);

// Grabada de nuevo con los movimientos al levantarse y en los finales.
// Y otra vez con el noqueado cayendo tendido.
// Y con el derribo de un golpe en el acto antes del remate.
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

  testWidgets('graba una pelea de MMA entera', (tester) async {
    late _Camara camara;
    // Se busca una que dure: si acaba antes del segundo asalto, otra.
    for (int semilla = 1; semilla <= 6; semilla++) {
      sembrarAzar(semilla);
      camara = _Camara(tester, 'build/grabacion/mma');
      final Fighter tu = _f('Juan Martín', 74, poder: 62), rival = _f('Rubén Ortega', 73, poder: 62);
      await tester.pumpWidget(const SizedBox());
      await _pon(tester, FightScreen(key: ValueKey(semilla), playerFighter: tu, opponentFighter: rival,
          momentosEnVideo: true, recinto: Recinto.de('UFA', 100, 'UFA')));
      await camara.asentar();
      await camara.rueda(_fps * 2);
      await tester.tap(find.text('QUE SUENE LA CAMPANA'));
      await camara.rueda(_fps);
      // A x1: en cada descanso se para y se vuelve a tocar.
      await tester.tap(find.byKey(const Key('avanzar')));
      int i = 0, parada = 0;
      while (find.text('VER EL RESULTADO').evaluate().isEmpty && i < 14000) {
        await camara.rueda();
        expect(tester.takeException(), isNull);
        i++;
        // Un corte feo para el combate.
        if (find.byKey(const Key('medicoVeoBien')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('medicoVeoBien')));
          await camara.rueda(_fps);
        }
        // Si el rival se rompe algo, hay que decidir qué hacer.
        if (find.byKey(const Key('irAPorLaLesion')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('irAPorLaLesion')));
          await camara.rueda(_fps);
        }
        // Parada (el descanso): se deja ver un momento y sigue.
        parada = find.text('AVANZAR').evaluate().isNotEmpty ? parada + 1 : 0;
        if (parada > _fps * 2 && find.text('VER EL RESULTADO').evaluate().isEmpty) {
          await tester.tap(find.byKey(const Key('avanzar')), warnIfMissed: false);
          parada = 0;
        }
      }
      expect(find.text('VER EL RESULTADO'), findsWidgets);
      if (camara.n > _fps * 60) break;
    }
    await camara.rueda(_fps * 4);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }, skip: !_grabar, timeout: const Timeout(Duration(minutes: 40)));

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
      while (find.byKey(const Key('seguirElTorneo')).evaluate().isEmpty && i < 14000) {
        await camara.rueda();
        expect(tester.takeException(), isNull);
        i++;
        parada = find.text('AVANZAR').evaluate().isNotEmpty ? parada + 1 : 0;
        if (parada > _fps * 2 && find.byKey(const Key('siguienteTramo')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('siguienteTramo')), warnIfMissed: false);
          parada = 0;
        }
      }
      expect(find.byKey(const Key('seguirElTorneo')), findsOneWidget);
      await camara.rueda(_fps * 4);
      if (camara.n > largo) {
        largo = camara.n;
        mejor = camara.carpeta;
      }
      if (camara.n > _fps * 75) break;
    }
    Directory(mejor).renameSync('build/grabacion/bjj');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }, skip: !_grabar, timeout: const Timeout(Duration(minutes: 40)));

  // Un KO con su pelea entera, y solo el final de una sumisión y de un TKO.
  testWidgets('graba los finales: KO, sumisión y TKO', (tester) async {
    final Map<String, (Fighter Function(), Fighter Function())> casos = {
      'sumision': (
        () => _f('Juan Martín', 76, poder: 45, sumision: 95, derribo: 92, golpeo: 55),
        () => _f('Rubén Ortega', 72, poder: 45, sumision: 40, derribo: 45),
      ),
      'tko': (
        () => _f('Juan Martín', 80, poder: 60, golpeo: 92, derribo: 84),
        () => _f('Rubén Ortega', 62, poder: 45, chin: 78, derribo: 55),
      ),
      'ko': (
        () => _f('Juan Martín', 76, poder: 86, golpeo: 82),
        () => _f('Rubén Ortega', 75, poder: 64, chin: 66),
      ),
    };
    for (final MapEntry(key: que, value: (tu, rival)) in casos.entries) {
      Future<(_Camara, int, String)> pelea(int semilla, String carpeta, int desde) async {
        sembrarAzar(semilla);
        final _Camara camara = _Camara(tester, carpeta);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        await _pon(tester, FightScreen(key: ValueKey('$que$semilla$desde'), playerFighter: tu(), opponentFighter: rival(),
            momentosEnVideo: true, recinto: Recinto.de('UFA', 100, 'UFA')));
        await camara.asentar();
        final int fin = await _hastaElResultado(tester, camara, desde: desde);
        final dynamic e = (tester.state(find.byType(FightScreen)) as dynamic).engine;
        final String como = switch (e.winMethod as String) {
          'SUB' => 'sumision',
          'KO' => e.detalleFinal == 'TKO' ? 'tko' : 'ko',
          final String otro => otro,
        };
        return (camara, fin, e.fightWinner?.name == 'Juan Martín' ? como : 'otro');
      }

      final bool entera = que == 'ko';
      int elegida = 0, dura = 0;
      for (int semilla = 1; semilla <= 120; semilla++) {
        final (_, int fin, String como) = await pelea(semilla, 'build/grabacion/busca', 1 << 30);
        debugPrint('$que? semilla $semilla: $como en el fotograma $fin');
        if (como != que) continue;
        // El KO se ve entero: el primero que dure algo; si no lo hay, el más largo.
        if (fin > dura) (elegida, dura) = (semilla, fin);
        if (!entera || fin >= _fps * 60) break;
      }
      if (elegida > 0) {
        // La misma, ahora grabando: entera o solo el final.
        final (_Camara camara, _, String otraVez) =
            await pelea(elegida, 'build/grabacion/$que', entera ? 0 : dura - _fps * 18);
        await camara.rueda(_fps * 3);
        debugPrint('$que: semilla $elegida, fotograma $dura, al repetirla $otraVez');
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  }, skip: !_grabar, timeout: const Timeout(Duration(minutes: 100)));

}
