// La pelea entera en 2D (Ajustes): lo que se dibuja de cada minuto en MMA y en
// los deportes de ring, y las pantallas a 360. Con CAPTURAS=1 deja PNG.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart' hide Accion;
import 'package:mma_manager/fight_engine.dart' show FightState;
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/main.dart' show FightScreen, SettingsScreen;
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tatami_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/widgets/tx.dart';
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

/// Una carrera con [d] ya sabido y un combate firmado para hoy.
Future<Manager> _carreraDe(Deporte d) async {
  final bytes = File('test/partidas/v8/campeon.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final Manager m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..injuredWeeks = 0
    ..money = 400000
    ..fatigue = 10;
  m.asegurarLosTuyos();
  m.abrirLosDeportes();
  m.fichaDe(d)
    ..hecho = 55
    ..cima = 55
    ..desde = m.mesDeHoy - 30
    ..dedicas = 1
    ..maestro = 1;
  for (final o in orgsDe(d)) {
    m.losDeportes.sinPermiso = o.clave;
    m.firmarPropuesta(m.queTeLlamen(o), aunqueSea: true);
    if (m.scheduledFight != null) break;
  }
  expect(m.scheduledFight, isNotNull, reason: 'nadie firma en ${d.name}');
  expect(m.esNocheDeTapiz, isTrue, reason: d.name);
  m.scheduledFight!
    ..targetWeek = m.week
    ..targetMonth = m.month
    ..targetYear = m.year;
  return m;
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

    test('lo que sube en el marcador es exactamente lo que se ve', () {
      CuentasDePelea minuto(FightState estado, {List<int> caidas = const [0, 0]}) => CuentasDePelea(
          golpes: const [14, 4],
          conectados: const [27, 8],
          lanzados: const [40, 16],
          zonas: const [
            [8, 4, 2],
            [3, 1, 0]
          ],
          intentos: const [1, 2],
          derribos: const [0, 1],
          caidas: caidas,
          estado: estado,
          mandaA: false,
          minuto: 2);
      for (int semilla = 0; semilla < 60; semilla++) {
        for (final (estado, caidas, fin) in [
          (FightState.standing, const [1, 0], null),
          (FightState.groundGuard, const [0, 0], null),
          (FightState.standing, const [1, 0], FinDeLaPelea2D.del('KO', true, null)),
          (FightState.groundMount, const [0, 0], FinDeLaPelea2D.del('TKO', false, null)),
        ]) {
          final t = guionDelMinuto(
              n: 1, antes: CuentasDePelea(), despues: minuto(estado, caidas: caidas), fin: fin, semilla: semilla);
          final List<Suma> s = [const Suma(), const Suma()];
          for (final x in t.sucesos) {
            if (x.suma case final v?) {
              final int q = v.delOtro ? 1 - x.quien : x.quien;
              s[q] = s[q] + v;
            }
          }
          final r = 'semilla $semilla ${estado.name} ${fin?.porGolpe}';
          expect([s[0].golpes, s[1].golpes], [27, 8], reason: r);
          expect([s[0].limpios, s[1].limpios], [14, 4], reason: r);
          expect([s[0].derribos, s[1].derribos], [0, 1], reason: r);
          expect([s[0].caidas, s[1].caidas], caidas, reason: r);
          for (int i = 1; i < t.sucesos.length; i++) {
            expect(t.sucesos[i].ms, greaterThanOrEqualTo(t.sucesos[i - 1].fin), reason: r);
          }
        }
      }
    });

    test('en la MMA no se cuenta: el caído se levanta o se le echan encima', () {
      List<Suceso> tras(FightState acaba, {Deporte? deporte}) => guionDelMinuto(
          n: 1,
          antes: CuentasDePelea(minuto: 2),
          despues: CuentasDePelea(golpes: const [1, 0], lanzados: const [1, 0], caidas: const [1, 0], estado: acaba, minuto: 3),
          deporte: deporte,
          semilla: 1).sucesos;
      final abajo = tras(FightState.groundMount);
      expect(abajo.where((s) => s.accion == Accion.caida).single.variante, 8);
      expect(abajo.any((s) => s.accion == Accion.levantarse), isFalse);
      final enPie = tras(FightState.standing);
      expect(enPie.where((s) => s.accion == Accion.caida).single.variante, isNull);
      expect(tras(FightState.standing, deporte: Deporte.boxeo).where((s) => s.accion == Accion.caida).single.variante, isNull);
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
      // Una parada sin golpes (lesión, corte, toalla) se ve con su calma.
      for (final String m in ['TKO (Lesión)', 'TKO (Cortes)', 'TKO (Toalla)', 'DQ']) {
        final Suceso fin = con(FinDeLaPelea2D.del(m, true, null)).last;
        expect(fin.accion, Accion.celebracion, reason: m);
        expect(fin.variante, greaterThan(1), reason: m);
        expect(fin.dura, greaterThan(Accion.celebracion.ms * 1.8), reason: m);
      }
      // En la jaula una parada es con el otro en la lona: si le pillan de pie,
      // cae, el que gana se le echa encima y remata.
      final parada = con(FinDeLaPelea2D.del('TKO', true, null));
      expect(parada.where((s) => s.accion == Accion.caida && s.variante == 8), hasLength(1));
      // El golpe que le tumba va dentro de la caída, no antes: si no, se ve
      // encajarlo, recomponerse y caerse al rato.
      final int cae = parada.indexWhere((s) => s.accion == Accion.caida);
      expect(parada.sublist(0, cae).where((s) => s.quien == 0 && s.zona == Zona.cabeza && s.posicion == FightState.standing),
          isEmpty);
      expect(parada.sublist(parada.length - 5, parada.length - 1).map((s) => s.accion), everyElement(Accion.golpeEnElSuelo));
      // La llave que acaba se ve entera: con su tiempo.
      final llave = con(FinDeLaPelea2D.del('SUB', true, null), estado: FightState.groundBack);
      expect(llave[llave.length - 2].accion, Accion.intentoDeSumision);
      expect(llave[llave.length - 2].dura, greaterThan(Accion.intentoDeSumision.ms * 2));
      // Antes de parar, una ráfaga, no un golpe suelto.
      final ko = con(FinDeLaPelea2D.del('TKO', true, null));
      expect(ko.sublist(ko.length - 4, ko.length - 1).map((s) => (s.quien, s.acierta)), everyElement((0, true)));
      expect(con(FinDeLaPelea2D.del('KO', false, null), estado: FightState.groundMount).last.accion, Accion.celebracion);
      expect(con(FinDeLaPelea2D.del('SUB', false, null), estado: FightState.groundBack).last.accion, Accion.finDeLaPelea);
      expect(con(FinDeLaPelea2D.del('SUB', false, null), estado: FightState.groundBack).last.quien, 1);
      for (final m in ['DEC', 'DRAW', 'NC']) {
        final l = con(FinDeLaPelea2D.del(m, true, null));
        expect(l.map((s) => s.accion), isNot(anyOf(contains(Accion.celebracion), contains(Accion.finDeLaPelea))), reason: m);
      }
      // Sin golpe final (cortes, lesión, toalla) no se tira ningún golpe de más:
      // se ve la parada entera, con el que gana de actor.
      for (final m in ['TKO (Cortes)', 'TKO (Lesión)', 'TKO (Toalla)']) {
        final l = con(FinDeLaPelea2D.del(m, true, null));
        expect(l.last.quien, 0, reason: m);
        expect(l.where((s) => s.accion == Accion.amonestacion), isEmpty, reason: m);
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
      // Lo que ha ido diciendo el rótulo de debajo mientras se dibujaba.
      final Set<String> rotulos = {};
      for (int i = 0; i < 200 && find.text('VER EL RESULTADO').evaluate().isEmpty; i++) {
        // Un corte feo para el combate: se sigue.
        if (find.byKey(const Key('medicoVeoBien')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('medicoVeoBien')));
          await tester.pump(const Duration(milliseconds: 500));
          continue;
        }
        // Si el rival se rompe algo, se decide antes de seguir.
        if (find.byKey(const Key('irAPorLaLesion')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('irAPorLaLesion')));
          await tester.pump(const Duration(milliseconds: 500));
          continue;
        }
        await tester.tap(find.text('AVANZAR'));
        // Un rato de dibujo, y el resto se salta.
        for (int k = 0; k < 8; k++) {
          await tester.pump(const Duration(milliseconds: 250));
          expect(tester.takeException(), isNull, reason: '$nombre, minuto $minutos');
          for (final e in find.byKey(const Key('pieDel2D')).evaluate()) {
            rotulos.add((e.widget as Tx).data ?? '');
          }
          if (minutos < 4 && (k == 2 || k == 6)) await _foto(tester, '${nombre}_${minutos}_$k');
        }
        if (find.text('AVANZAR').evaluate().isNotEmpty) await tester.tap(find.text('AVANZAR'));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        minutos++;
        expect(tester.takeException(), isNull, reason: '$nombre, minuto $minutos');
      }
      expect(find.text('VER EL RESULTADO'), findsWidgets);
      expect(
          rotulos.any((r) => r.endsWith(' suelta las manos.') || r.endsWith(' lanza una patada.')), isTrue,
          reason: 'el rótulo no cuenta lo que se ve: $rotulos');
      await tester.pump(const Duration(seconds: 3));
      await _foto(tester, '${nombre}_final');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('con «Solo texto» no hay dibujo y las líneas salen solas', (tester) async {
    AppPrefs.peleaEn2D = false;
    AppPrefs.soloTexto = true;
    addTearDown(() => AppPrefs.soloTexto = false);
    sembrarAzar(4);
    final Manager m = (await tester.runAsync(() => _carreraDe(Deporte.judo)))!;
    await _pon(tester, TatamiScreen(manager: m, momentosEnVideo: true, alCerrar: (_) async {}));
    await tester.tap(find.byKey(const Key('salirAlTapiz')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(Combate2D), findsNothing);
    await tester.tap(find.byKey(const Key('siguienteTramo')));
    final int antes = tester.widgetList<Text>(find.byType(Text)).length;
    for (int k = 0; k < 8; k++) {
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    }
    expect(tester.widgetList<Text>(find.byType(Text)).length, greaterThan(antes), reason: 'el relato avanza sin dibujo');
    expect(find.byType(Combate2D), findsNothing);
    await _foto(tester, 'solo_texto_judo');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  });

  // Los veintidós, dentro del juego: cada uno en su pantalla de verdad, con la
  // pelea dibujada y de la primera acción al resultado.
  for (final Deporte d in Deporte.values) {
    testWidgets('dentro del juego, ${d.name} se ve en 2D', (tester) async {
      sembrarAzar(4);
      if (disciplina(d).formato == Formato.velada) {
        final ReglasDeRing r = disciplina(d).ring!;
        await _pon(
            tester,
            FightScreen(
              playerFighter: _f('Juan Tester', 72),
              opponentFighter: _f('Rival Tester', 72),
              boxeo: true,
              kick: d == Deporte.kickboxing,
              deporte: d,
              asaltos: r.asaltos,
              minutosPorAsalto: r.minutos,
              guantes: r.guantes,
              momentosEnVideo: true,
            ),
            alto: 800);
        await tester.tap(find.text('QUE SUENE LA CAMPANA'));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(Combate2D), findsOneWidget);
        await tester.tap(find.text('AVANZAR'));
        for (int k = 0; k < 16; k++) {
          await tester.pump(const Duration(milliseconds: 250));
          expect(tester.takeException(), isNull, reason: d.name);
          if (k == 6) await _foto(tester, 'juego_${d.name}_a');
          if (k == 14) await _foto(tester, 'juego_${d.name}_b');
        }
      } else {
        final Manager m = (await tester.runAsync(() => _carreraDe(d)))!;
        await _pon(tester, TatamiScreen(manager: m, momentosEnVideo: true, alCerrar: (_) async {}), alto: 800);
        await tester.tap(find.byKey(const Key('salirAlTapiz')));
        await tester.pump(const Duration(milliseconds: 600));
        // Los torneos de golpeo se pelean en la pantalla de la jaula.
        final bool enLaJaula = kRingDeTorneo.containsKey(d);
        if (enLaJaula) {
          await tester.pump(const Duration(seconds: 1));
          await tester.tap(find.text('QUE SUENE LA CAMPANA'));
          await tester.pump(const Duration(milliseconds: 600));
        }
        expect(find.byType(Combate2D), findsOneWidget);
        // Con la pelea corriendo sola, como en el juego.
        FightScreen.correSola = true;
        addTearDown(() => FightScreen.correSola = false);
        await tester.tap(enLaJaula ? find.text('AVANZAR') : find.byKey(const Key('siguienteTramo')));
        for (int k = 0; k < 40; k++) {
          await tester.pump(const Duration(milliseconds: 250));
          expect(tester.takeException(), isNull, reason: d.name);
          if (k == 16) await _foto(tester, 'juego_${d.name}_a');
          if (k == 38) await _foto(tester, 'juego_${d.name}_b');
        }
      }
      expect(find.byType(Combate2D), findsOneWidget);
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
    expect(AppPrefs.soloTexto, isFalse);
    await tester.tap(find.byKey(const Key('peleasSoloTexto')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(AppPrefs.peleaEn2D, isFalse);
    expect(AppPrefs.soloTexto, isTrue);
    AppPrefs.soloTexto = false;
  });

  test('de salida, la pelea entera; lo elegido se respeta', () async {
    AppPrefs.enteraDeSalida = true;
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    expect(AppPrefs.peleaEn2D, isTrue);
    SharedPreferences.setMockInitialValues({'mma_pref_pelea_2d': false, 'mma_pref_solo_texto': true});
    await AppPrefs.cargar();
    expect(AppPrefs.peleaEn2D, isFalse);
    expect(AppPrefs.soloTexto, isTrue);
    AppPrefs.enteraDeSalida = false;
    AppPrefs.soloTexto = false;
  });
}
