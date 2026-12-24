// El tutorial guiado (lib/tutorial.dart), por la pantalla de verdad en un móvil
// de 360 x 640 dp: el recorrido principal entero, omitirlo, que no vuelva a
// salir, repetirlo desde Ajustes, los pases en vivo (el suceso, el campamento,
// y el pesaje con la pelea) y el del entrenador. Con CAPTURAS=1 deja PNG en
// build/capturas/ (regla de trabajo 9 de CLAUDE.md).
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/widgets/tutorial_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;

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

Fighter _f(String n) => Fighter(
      name: n, nickname: 'El Test', age: 22, weightClass: 'Lightweight (155 lbs)',
      striking: 62, grappling: 60, submissions: 58, takedownDefense: 60,
      power: 60, cardio: 62, chin: 62, discipline: 70,
      injuryProneness: 70, fightIq: 60, charisma: 60,
    );

/// Una carrera recién creada: la oferta del Mundial Amateur sobre la mesa.
Manager _nueva() => Manager(name: 'P', currentFighter: _f('Maximiliano Fernández'))
  ..mercadoVivo = false
  ..carreraNueva = true;

/// Una carrera en marcha, con pelea dentro de [avances] (0: hoy).
Manager _enMarcha({int? avances}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'WOW');
  final yo = _f('Juan Prueba')
    ..rank = 9
    ..wins = 5;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 100000
    ..mercadoVivo = false
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  m.currentOffer = null;
  m.pendingEvent = null;
  if (avances != null) {
    final rival = m.getLeagueRanking(l).firstWhere((f) => f.rank >= 6);
    m.scheduledFight = ScheduledFight(rival, m.week + avances, m.month, m.year, 8000);
    // Un corte pequeño: el pesaje se da siempre, sin hospital.
    yo
      ..masaMagraKg = limiteKg(yo.weightClass) * 0.93
      ..techoMagraKg = limiteKg(yo.weightClass)
      ..currentWeightKg = limiteKg(yo.weightClass) * 1.0;
  }
  return m;
}

final GlobalKey _marco = GlobalKey();

/// El mismo montaje que main.dart: el tutorial por encima del navegador.
Future<void> _montar(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: TutorialHost(child: hijo!)),
    home: home,
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

int _n = 0;

Future<void> _foto(WidgetTester t, String nombre) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$nombre: $e');
  if (!_capturas) return;
  final String numero = '${++_n}'.padLeft(2, '0');
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/tutorial').createSync(recursive: true);
    File('build/capturas/tutorial/$numero-$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Tutorial get _tu => Tutorial.instancia;
Finder get _tarjeta => find.byKey(const Key('tarjetaTutorial'));

/// Comprueba en qué paso está, que la tarjeta cabe y que no tapa lo enfocado.
Future<void> _paso(WidgetTester t, String id, {bool foco = true}) async {
  await _esperar(t);
  expect(_tu.paso?.id, id);
  expect(_tarjeta, findsOneWidget, reason: id);
  final Rect carta = t.getRect(_tarjeta);
  expect(carta.top, greaterThanOrEqualTo(0), reason: id);
  expect(carta.bottom, lessThanOrEqualTo(640), reason: id);
  final String? ancla = _tu.paso!.ancla;
  if (foco && ancla != null) {
    final Rect? r = TutorialAncla.rectDe(ancla);
    expect(r, isNotNull, reason: '$id: lo enfocado está en pantalla');
    final Rect visto = r!.intersect(const Rect.fromLTWH(0, 0, 360, 640));
    expect(visto.width > 2 && visto.height > 2, isTrue, reason: '$id: lo enfocado se ve ($r)');
  }
  await _foto(t, id);
}

Future<void> _siguiente(WidgetTester t) async {
  await t.tap(find.byKey(const Key('tutorialSiguiente')));
  await _esperar(t);
}

Future<void> _tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(f);
  await _esperar(t);
}

Finder _boton(String texto) => find.byWidgetPredicate((w) => w is CtaButton && w.label == texto);

/// Cierra la pantalla para no dejar relojes en marcha.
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
    await AppPrefs.olvidarTutorial();
  });

  test('cada paso tiene su texto en los tres idiomas', () {
    for (final p in kGuionDelTutorial) {
      for (final texto in [p.titulo, p.cuerpo, ?p.cuerpoEntrenador, ?p.indicacion]) {
        for (final idioma in ['en', 'pt']) {
          expect(traducirA(idioma, texto), isNot(texto), reason: '${p.id} en $idioma: $texto');
        }
      }
      if (p.avance == AvanceTutorial.accion) {
        expect(p.avanzaSi, isNotNull, reason: p.id);
        expect(p.indicacion, isNotNull, reason: p.id);
      }
    }
    expect({for (final p in kGuionDelTutorial) p.id}.length, kGuionDelTutorial.length);
  });

  testWidgets('sale en la primera carrera y se recorre entero', (t) async {
    final m = _nueva();
    await _montar(t, HomeScreen(manager: m));
    await _paso(t, 'bienvenida');
    expect(AppPrefs.tutorialVisto, isTrue, reason: 'se guarda al salir, no al acabar');
    expect((await SharedPreferences.getInstance()).getBool('mma_tutorial_visto'), isTrue);

    // Un paso explicativo no deja tocar lo de debajo.
    await t.tap(find.text('RANKING'), warnIfMissed: false);
    await _esperar(t, 2);
    expect(_tu.pestanaActual.value, 0);

    final (_, int totalAlEmpezar) = _tu.progreso;
    await _siguiente(t);
    await _paso(t, 'oferta');
    expect(_tu.progreso, (2, totalAlEmpezar));
    await _tocar(t, _boton('Firmar'));
    expect(m.currentLeagueOffer, isNull);
    await _paso(t, 'tuEstado');
    // La oferta ya no está, pero se enseñó: el contador sigue, no se repite
    // el 2 ni cambia el total (antes, "2 / 16" y luego "2 / 15").
    expect(_tu.progreso, (3, totalAlEmpezar));
    await _siguiente(t);
    await _paso(t, 'elegir');
    expect(_tu.pestanaActual.value, 2, reason: 'lleva solo a la pestaña');
    await _tocar(t, find.text('Jab'));
    expect(m.selectedTrainSkills, isNotEmpty);
    await _paso(t, 'avanzar');
    expect(_tu.pestanaActual.value, 0);
    final int hoy = m.currentAbsWeek;
    await _tocar(t, _boton('Avanzar 2 días'));
    expect(m.currentAbsWeek, hoy + 1);

    // Y ya está: a jugar. Al avanzar ha podido saltar un suceso: no lo corta.
    await _paso(t, 'inicioFin');
    final (int actual, int total) = _tu.progreso;
    expect(actual, total, reason: 'el último es el último');
    m
      ..pendingEvent = null
      ..currentOffer = null;
    await _siguiente(t);
    expect(_tu.activo, isFalse);
    expect(_tarjeta, findsNothing);

    // Cada pestaña se explica al abrirla, y solo la primera vez.
    for (final (pestana, pasos) in [
      ('PELEADOR', ['ficha', 'atributos']),
      ('GIMNASIO', ['gimnasio', 'peso']),
      ('RANKING', ['ligas', 'ranking']),
    ]) {
      await t.tap(find.text(pestana).last);
      await _esperar(t, 2);
      for (final id in pasos) {
        // El IMAF no tiene campeón: la tarjeta va sin foco.
        await _paso(t, id, foco: id != 'ranking');
        await _siguiente(t);
      }
      expect(_tu.activo, isFalse, reason: pestana);
    }
    await t.tap(find.text('GIMNASIO').last);
    await _esperar(t, 4);
    expect(_tu.activo, isFalse, reason: 'la segunda vez, no');

    // Y el móvil, al cogerlo.
    await t.tap(find.byKey(const Key('botonMovil')));
    await _paso(t, 'movilApps');
    await _siguiente(t);
    await _paso(t, 'movilGuardar');
    await t.tap(find.byKey(const Key('phoneExit')));
    await _paso(t, 'movilAjustes');
    m
      ..pendingEvent = null
      ..currentOffer = null;
    await _siguiente(t);
    expect(_tu.activo, isFalse);
    expect(_tarjeta, findsNothing);
    await _fin(t);
  });

  testWidgets('se omite, con confirmación, y no vuelve a salir', (t) async {
    await _montar(t, HomeScreen(manager: _nueva()));
    await _paso(t, 'bienvenida');
    // El primer toque solo pregunta.
    await t.tap(find.byKey(const Key('saltarTutorial')));
    await _esperar(t, 2);
    expect(_tu.activo, isTrue);
    await _foto(t, 'omitir');
    await t.tap(find.byKey(const Key('tutorialSeguir')));
    await _esperar(t, 2);
    expect(find.byKey(const Key('tutorialSaltar')), findsNothing);
    await t.tap(find.byKey(const Key('saltarTutorial')));
    await _esperar(t, 2);
    await t.tap(find.byKey(const Key('tutorialSaltar')));
    await _esperar(t, 2);
    expect(_tu.activo, isFalse);
    expect(_tarjeta, findsNothing);
    await _fin(t);

    // Al volver a abrir el juego, tampoco: se lee de las preferencias.
    AppPrefs.tutorialVisto = false;
    await AppPrefs.cargar();
    expect(AppPrefs.tutorialVisto, isTrue);
    final otra = _nueva();
    await _montar(t, HomeScreen(manager: otra));
    await _esperar(t);
    expect(_tarjeta, findsNothing, reason: 'otra carrera nueva no lo vuelve a sacar');
    expect(otra.carreraNueva, isFalse);
    await _fin(t);

    // Ni lo que se explicaba en vivo.
    await _montar(t, HomeScreen(manager: _enMarcha(avances: 6)));
    await _esperar(t);
    expect(_tarjeta, findsNothing);
    await _fin(t);
  });

  testWidgets('una partida que ya estaba empezada no lo saca', (t) async {
    await _montar(t, HomeScreen(manager: _enMarcha(avances: 6)));
    await _esperar(t);
    expect(_tu.activo, isFalse);
    expect(_tarjeta, findsNothing);
    await _fin(t);
  });

  testWidgets('se repite desde Ajustes, el engranaje de arriba', (t) async {
    await AppPrefs.setTutorialVisto(true);
    for (final f in Tutorial.kPases) {
      await AppPrefs.setPaseVisto(f.name, true);
    }
    final m = _enMarcha()..trainingSessions = 12;
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('ajustesArriba')));
    await _esperar(t);
    final boton = find.byKey(const Key('repetirTutorial'));
    await t.scrollUntilVisible(boton, 200, scrollable: find.byType(Scrollable).last);
    await _esperar(t, 2);
    await _foto(t, 'ajustes');
    await t.tap(boton);
    await _esperar(t, 12);
    expect(find.byKey(const Key('phoneExit')), findsNothing, reason: 'se guarda el móvil');
    // La carrera ya está en marcha: directo a los menús.
    expect(kRecorrido, contains(_tu.fase));
    expect(_tarjeta, findsOneWidget);
    for (final f in Tutorial.kPases) {
      expect(AppPrefs.paseVisto(f.name), kRecorrido.contains(f), reason: 'lo que se explica en vivo vuelve a salir');
    }
    // Las pestañas y el móvil van seguidos, hasta el final.
    m
      ..pendingEvent = null
      ..currentOffer = null;
    if (_tu.paso?.id == 'objetivos') await _siguiente(t);
    for (final id in ['ficha', 'atributos', 'gimnasio', 'peso', 'ligas']) {
      await _paso(t, id);
      await _siguiente(t);
    }
    expect(_tu.paso?.id, 'ranking');
    await _siguiente(t);
    await _paso(t, 'movil');
    await t.tap(find.byKey(const Key('botonMovil')));
    await _paso(t, 'movilApps');
    await _siguiente(t);
    await _paso(t, 'movilGuardar');
    await t.tap(find.byKey(const Key('phoneExit')));
    await _paso(t, 'movilAjustes');
    await _siguiente(t);
    await _paso(t, 'menusFin');
    await _fin(t);
    expect(_tu.activo, isFalse, reason: 'al irse la partida, se cierra');
  });

  test('quien vio el tutorial de antes no vuelve a ver las pestañas', () async {
    SharedPreferences.setMockInitialValues({'mma_tutorial_visto': true});
    await AppPrefs.cargar();
    for (final f in kRecorrido) {
      if (f != FaseTutorial.menus) expect(AppPrefs.paseVisto(f.name), isTrue, reason: f.name);
    }
    expect(AppPrefs.paseVisto(kPaseDelEstablo), isTrue);
    // Lo que no había visto, sigue saliendo.
    expect(AppPrefs.paseVisto('titulo'), isFalse);
  });

  testWidgets('la primera oferta de pelea, la suspensión y quedarse sin contrato se explican', (t) async {
    await AppPrefs.setTutorialVisto(true);
    final m = _enMarcha(avances: 8);
    m
      ..currentOffer = FightOffer(m.scheduledFight!.opponent, 7, 11, m.year, 12000)
      ..scheduledFight = null;
    await _montar(t, HomeScreen(manager: m));
    await _paso(t, 'ofertaPelea');
    await _siguiente(t);
    await _paso(t, 'ofertaDatos');
    await _siguiente(t);
    m
      ..currentOffer = null
      ..suspensionMedica = 8;
    await t.tap(find.text('INICIO').last);
    await _paso(t, 'suspendido', foco: false);
    await _siguiente(t);
    m
      ..suspensionMedica = 0
      ..currentLeagueOffer = null
      ..fightsLeftOnContract = 0;
    m.currentFighter.history.add(FightRecord(opponentName: 'X', result: 'W', method: 'DEC', round: 3, leagueName: ''));
    await t.tap(find.text('INICIO').last);
    await _paso(t, 'sinContrato', foco: false);
    await _siguiente(t);
    expect(_tu.activo, isFalse);
    await _fin(t);
  });

  testWidgets('Ajustes fuera de una carrera no ofrece el tutorial', (t) async {
    await _montar(t, const SettingsScreen());
    expect(find.byKey(const Key('repetirTutorial')), findsNothing);
    await _fin(t);
  });

  test('borrar la partida lo vuelve a ofrecer', () async {
    await AppPrefs.setTutorialVisto(true);
    await AppPrefs.setPaseVisto('evento', true);
    await AppPrefs.olvidarTutorial();
    await AppPrefs.cargar();
    expect(AppPrefs.tutorialVisto, isFalse);
    expect(AppPrefs.paseVisto('evento'), isFalse);
  });

  testWidgets('el suceso y el campamento se explican la primera vez que pasan', (t) async {
    await AppPrefs.setTutorialVisto(true);
    final m = _enMarcha(avances: 8);
    m.pendingEvent = m.galaBenefica();
    await _montar(t, HomeScreen(manager: m));
    await _paso(t, 'suceso');
    await _siguiente(t);
    expect(_tu.activo, isFalse);
    // Se resuelve como en la partida: se decide y se lee el resultado. (Quitarlo
    // por detrás ya no vale: cambiar de pestaña no rehace lo que no ha cambiado.)
    await _tocar(t, find.byWidgetPredicate((w) => w is GhostButton && w.label.toLowerCase() == 'esta vez no'));
    await _tocar(t, _boton('ENTENDIDO'));
    expect(m.pendingEvent, isNull);
    // Al repintar el Inicio, el campamento.
    await t.tap(find.text('RANKING'));
    await _esperar(t, 2);
    await t.tap(find.text('INICIO'));
    await _paso(t, 'campCartel');
    await _siguiente(t);
    await _paso(t, 'campDetalles');
    await _siguiente(t);
    await _paso(t, 'campAvanzar');
    final int hoy = m.currentAbsWeek;
    await _tocar(t, _boton('Avanzar 2 días'));
    expect(m.currentAbsWeek, hoy + 1);
    expect(_tu.paso?.id, isNot('campAvanzar'));
    expect(AppPrefs.paseVisto('campamento'), isTrue);
    await _fin(t);
  });

  testWidgets('el pesaje y la pelea, paso a paso', (t) async {
    await AppPrefs.setTutorialVisto(true);
    final m = _enMarcha(avances: 0);
    await _montar(t, HomeScreen(manager: m));
    await _paso(t, 'irAlPesaje');
    await _tocar(t, _boton('Ir al pesaje oficial'));
    await _paso(t, 'metodoDePeso');
    await _tocar(t, find.byKey(const Key('subirALaBascula')));
    await t.pump(const Duration(seconds: 3));
    await _esperar(t);
    expect(m.pesaje, isNotNull);
    // Con el resultado del pesaje delante, la tarjeta espera.
    expect(_tu.paso?.id, 'aPelear');
    expect(_tarjeta, findsNothing);
    for (int i = 0; i < 4 && find.byKey(const Key('resultadoDelPesaje')).evaluate().isNotEmpty; i++) {
      await t.tap(find.byType(CtaButton).hitTestable().last);
      await _esperar(t);
    }
    await _paso(t, 'aPelear');
    await _tocar(t, _boton('¡A pelear!'));
    await _paso(t, 'comparativa');

    // Volver del cartel sin pelear: queda para cuando se pelee.
    await t.binding.handlePopRoute();
    await _esperar(t);
    expect(_tu.paso?.id, 'aPelear', reason: 'vuelve a salir en el mismo Inicio');
    await _tocar(t, _boton('¡A pelear!'));
    await _paso(t, 'comparativa');
    await _siguiente(t);
    await _paso(t, 'campana');
    await _tocar(t, _boton('Que suene la campana'));
    await _paso(t, 'vestuario');
    await t.tap(find.byIcon(Icons.air));
    await _esperar(t);
    for (final id in ['marcador', 'relato', 'tacticas']) {
      await _paso(t, id);
      await _siguiente(t);
    }
    await _paso(t, 'minuto');
    await _tocar(t, _boton('Siguiente minuto'));
    // Se juega hasta el final, por donde vaya.
    bool fotoDescanso = false;
    for (int i = 0; i < 40 && !_tu.peleaAcabada; i++) {
      if (_tu.paso?.id == 'descanso' && !fotoDescanso) {
        fotoDescanso = true;
        await _foto(t, 'descanso');
      }
      await t.tap(_boton('Siguiente minuto'));
      await _esperar(t, 14);
    }
    expect(_tu.peleaAcabada, isTrue);
    await _paso(t, 'resultado');
    await t.tap(_boton('Ver el resultado').last);
    await _esperar(t, 6);
    // El resultado manda: la tarjeta final espera a que se lea.
    expect(_tu.paso?.id, 'peleaFin');
    expect(_tarjeta, findsNothing);
    // Leído todo (el resultado y, si la hay, la rueda de prensa), sale.
    final nav = Navigator.of(t.element(find.byType(HomeScreen, skipOffstage: false)));
    for (int i = 0; i < 12 && _tarjeta.evaluate().isEmpty; i++) {
      if (nav.canPop()) nav.pop();
      await _esperar(t, 12);
    }
    await _paso(t, 'peleaFin');
    // Los médicos pueden haberte parado, o salir lesionado: eso tiene su propia explicación.
    m
      ..pendingEvent = null
      ..injuredWeeks = 0
      ..suspensionMedica = 0;
    await _siguiente(t);
    expect(_tu.activo, isFalse);
    expect(_tarjeta, findsNothing);
    await _fin(t);
    expect(_tu.activo, isFalse);
  });

  testWidgets('entrenando: con lo del entrenador, y la guía no se abre encima', (t) async {
    final m = _enMarcha();
    m.currentFighter.age = 36;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(4)).first);
    m.pendingEvent = null;
    m.currentOffer = null;
    m.currentLeagueOffer = null;
    m.scheduledFight = null;
    m.carreraNueva = true;
    await _montar(t, HomeScreen(manager: m));
    await _paso(t, 'bienvenida');
    expect(find.text('ERES EL ENTRENADOR'), findsNothing);
    expect(m.guiaEntrenadorVista, isTrue);
    await _siguiente(t);
    await _paso(t, 'tuEstado');
    expect(find.textContaining('Este eres tú'), findsOneWidget);
    await _siguiente(t);
    await _paso(t, 'semana');
    await _siguiente(t);
    await _paso(t, 'avanzar');
    await _tocar(t, find.byKey(const Key('avanzarGimnasio')));
    await _paso(t, 'inicioFin');
    m
      ..pendingEvent = null
      ..currentOffer = null;
    await _siguiente(t);
    // Sin el paso del peso: entrenando, el corte es cosa de cada peleador.
    for (final (pestana, pasos) in [
      ('ESTABLO', ['establo', 'peleadores', 'capitulos']),
      ('GIMNASIO', ['gimnasio']),
      ('RANKING', ['ligas']),
    ]) {
      await t.tap(find.text(pestana).last);
      await _esperar(t, 2);
      for (final id in pasos) {
        await _paso(t, id);
        await _siguiente(t);
      }
    }
    await _fin(t);
  });

  testWidgets('con las animaciones apagadas también se ve', (t) async {
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.theme,
      builder: (c, hijo) => MediaQuery(
        data: MediaQuery.of(c).copyWith(disableAnimations: true),
        child: TutorialHost(child: hijo!),
      ),
      home: HomeScreen(manager: _nueva()),
    ));
    await _esperar(t);
    expect(_tarjeta, findsOneWidget);
    expect(t.takeException(), isNull);
    await _fin(t);
  });
}
