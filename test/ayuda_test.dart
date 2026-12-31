// Que el juego se entienda solo (lib/ayuda.dart): los primeros pasos, para qué
// sirve cada app, los medidores que se explican y crear la carrera sin rellenar
// nada. Con CAPTURAS=1 deja PNG en build/capturas/ayuda.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/ayuda.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/phone/phone_hub_screen.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/realismo_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/widgets/tutorial_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/mundo.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;
final _marco = GlobalKey();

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
  final ruta = File('${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (ruta.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(ruta.readAsBytesSync())))).load();
  }
}

Manager _nueva() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Juan Prueba', nickname: 'El Test', age: 22, weightClass: 'Lightweight (155 lbs)',
        striking: 62, grappling: 60, submissions: 58, takedownDefense: 60, power: 60, cardio: 62, chin: 62,
        discipline: 70, injuryProneness: 70, fightIq: 60, charisma: 60,
      ),
    )
      ..initGlobalFighters(mundoDe(const {}))
      ..mercadoVivo = false
      ..primerosPasos = {};

Future<void> _montar(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(360 * 3, 720 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: TutorialHost(child: hijo!)),
    home: home,
  ));
  await _esperar(t, 5);
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _foto(WidgetTester t, String nombre) async {
  expect(t.takeException(), isNull, reason: nombre);
  if (!_capturas) return;
  await t.runAsync(() async {
    final ui.Image img = await (_marco.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/ayuda').createSync(recursive: true);
    File('build/capturas/ayuda/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _fin(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 3));
}

void main() {
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.olvidarTutorial();
    // El recorrido principal, visto; lo demás se explica en su sitio.
    await AppPrefs.setTutorialVisto(true);
    for (final f in Tutorial.kPases) {
      await AppPrefs.setPaseVisto(f.name, true);
    }
  });

  test('un paso cada vez, por orden, y se dan por hechos solos', () {
    final m = _nueva();
    expect(m.pasoQueToca!.id, 'contrato');
    expect(m.cuentaDePasos, (0, kPasosDelPeleador.length));
    m.acceptLeagueOffer();
    expect(m.currentLeague, isNotNull);
    expect(m.pasoQueToca!.id, 'entreno');
    m.selectedTrainSkills = {kSubSkillNames.keys.first};
    expect(m.pasoQueToca!.id, 'fecha');
    m.primerosPasos!.add('fecha');
    // Sin pelea firmada no se manda a mirar al rival.
    expect(m.pasoQueToca!.id, 'mejora');
    m.hasEstadoEn('desarrollo');
    expect(m.pasoQueToca!.id, 'ano');
    m.hasEstadoEn('app:agenda');
    expect(m.pasoQueToca!.id, 'gente');
    m.hasEstadoEn('app:mi-vida');
    expect(m.pasoQueToca, isNull);
  });

  test('ir a mirar algo no da por hecho lo que hay que hacer', () {
    final m = _nueva()..hasEstadoEn('app:marcas');
    expect(m.primerosPasos, isNot(contains('marca')));
  });

  test('se guardan, y a una partida de antes no le salen', () async {
    final m = _nueva()..hasEstadoEn('desarrollo');
    await SaveGame.save(m);
    expect((await SaveGame.load())!.primerosPasos, {'mejora'});
    m.primerosPasos = null;
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.primerosPasos, isNull);
    expect(otra.pasoQueToca, isNull);
  });

  testWidgets('la tarjeta del Inicio lleva a donde dice, y se quita', (t) async {
    final m = _nueva()..acceptLeagueOffer();
    m.pendingEvent = null;
    await _montar(t, HomeScreen(manager: m));
    await t.ensureVisible(find.byKey(const Key('primerosPasos')));
    await _esperar(t, 3);
    await _foto(t, 'inicio');
    await t.tap(find.text('Elige qué entrenar'));
    await _esperar(t);
    expect(Tutorial.instancia.pestanaActual.value, 2, reason: 'al gimnasio');
    Tutorial.instancia.pestanaPedida.value = 0;
    await _esperar(t);
    await t.ensureVisible(find.byKey(const Key('quitarPasos')));
    await _esperar(t, 2);
    await t.tap(find.byKey(const Key('quitarPasos')));
    await _esperar(t, 3);
    expect(m.primerosPasos, isNull);
    expect(find.byKey(const Key('primerosPasos')), findsNothing);
    await _fin(t);
  });

  testWidgets('los medidores se explican al tocarlos', (t) async {
    final m = _nueva()..acceptLeagueOffer();
    m.pendingEvent = null;
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text('FATIGA').first);
    await _esperar(t);
    expect(find.byKey(const Key('ayudaEntendido')), findsOneWidget);
    await _foto(t, 'fatiga');
    await t.tap(find.byKey(const Key('ayudaEntendido')));
    await _esperar(t);
    expect(find.byKey(const Key('ayudaEntendido')), findsNothing);
    await _fin(t);
  });

  testWidgets('cada app dice para qué sirve la primera vez, y luego con el «?»', (t) async {
    final m = _nueva()..acceptLeagueOffer();
    m.pendingEvent = null;
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('botonMovil')));
    await _esperar(t);
    // Todas tienen su línea.
    for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('app-')).evaluate()) {
      final id = (e.widget.key! as ValueKey<String>).value.substring(4);
      expect(kParaQueSirve.containsKey(id), isTrue, reason: 'falta para qué sirve $id');
    }
    await t.tap(find.byKey(const Key('app-marcas')).first);
    await _esperar(t);
    expect(find.byKey(const Key('appEntendida')), findsOneWidget);
    await _foto(t, 'app_marcas');
    await t.tap(find.byKey(const Key('appEntendida')));
    await _esperar(t, 3);
    expect(find.byKey(const Key('appEntendida')), findsNothing);
    expect(AppPrefs.paseVisto('app.marcas'), isTrue);
    await t.tap(find.byKey(const Key('ayudaDeLaApp')));
    await _esperar(t);
    expect(find.byKey(const Key('ayudaEntendido')), findsOneWidget);
    await _foto(t, 'app_ayuda');
    await _fin(t);
  });

  test('lo que conviene hoy sale de cómo estás, y solo con consejos', () {
    final m = _nueva()..fatigue = 0;
    expect(queConvieneHoy(m)!.descansar, isFalse);
    m.fatigue = 90;
    expect(queConvieneHoy(m)!.descansar, isTrue);
    m.injuredWeeks = 3;
    expect(queConvieneHoy(m), isNull, reason: 'de baja no hay nada que elegir');
    m
      ..injuredWeeks = 0
      ..primerosPasos = null;
    expect(queConvieneHoy(m), isNull);
  });

  testWidgets('sin saber qué entrenar, elige tu entrenador', (t) async {
    final m = _nueva()..acceptLeagueOffer();
    m.pendingEvent = null;
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text('GIMNASIO').last);
    await _esperar(t);
    final boton = find.byKey(const Key('queElijaElEntrenador'));
    await t.ensureVisible(boton);
    await _esperar(t, 2);
    await _foto(t, 'gimnasio');
    await t.tap(boton);
    await _esperar(t, 3);
    expect(m.selectedTrainSkills, hasLength(2));
    expect(boton, findsNothing);
    await t.tap(find.text('INICIO').last);
    await _esperar(t, 3);
    await t.ensureVisible(find.byKey(const Key('loQueConviene')));
    await _esperar(t, 2);
    await _foto(t, 'conviene');
    await _fin(t);
  });

  test('toda app del móvil está en su grupo, y en uno solo', () {
    final fuente = File('lib/home/movil.dart').readAsStringSync();
    final ids = {for (final x in RegExp(r"\bid: '([\w-]+)', label").allMatches(fuente)) x.group(1)!};
    final puestas = [for (final g in kGruposDeApps) ...g.$2];
    expect(puestas.toSet().length, puestas.length);
    expect(ids.difference({...puestas, 'prensa', 'redes', 'marcas', 'dinero'}), isEmpty);
  });

  test('toda app del móvil tiene su explicación', () {
    final fuente = File('lib/home/movil.dart').readAsStringSync();
    final ids = {for (final x in RegExp(r"\bid: '([\w-]+)', label").allMatches(fuente)) x.group(1)!};
    expect(ids.length, greaterThan(20));
    expect(ids.difference(kParaQueSirve.keys.toSet()), isEmpty);
  });

  testWidgets('con el nombre basta para empezar', (t) async {
    await AppPrefs.setTutorialVisto(false);
    await _montar(t, const CharacterCreationScreen());
    await t.tap(find.text('CREAR MI PELEADOR'));
    await _esperar(t);
    await _foto(t, 'creacion_ayuda');
    expect(find.byKey(const Key('empezarYa')), findsNothing);
    expect(find.byKey(const Key('ayuda_Con ayuda')), findsOneWidget);
    await _esperar(t, 3);
    await t.tap(find.text('SIGUIENTE'));
    await _esperar(t);
    await t.enterText(find.byType(TextField).first, 'Pepe Rápido');
    await _esperar(t, 3);
    await _foto(t, 'creacion_nombre');
    await t.tap(find.byKey(const Key('empezarYa')));
    await _esperar(t, 14);
    final m = t.widget<HomeScreen>(find.byType(HomeScreen)).manager;
    expect(m.currentFighter.name, 'Pepe Rápido');
    expect(m.primerosPasos, isNotNull);
    expect(m.realismo.ajuste(Sistema.preparacion).gestion, Gestion.asistida);
    expect(m.realismo.nombre, 'Con ayuda');
    // Los ocho puntos, repartidos.
    final f = m.currentFighter;
    final int suma = f.striking + f.grappling + f.submissions + f.takedownDefense + f.power + f.cardio + f.chin + f.discipline + f.fightIq;
    expect(suma, greaterThanOrEqualTo(541 + 8));
    await _fin(t);
  });
}
