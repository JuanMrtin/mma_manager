// La app de los otros deportes y el torneo de un día, en pantalla
// (lib/deportes_screen.dart y lib/tatami_screen.dart), a 360 y en los tres
// idiomas. Con CAPTURAS=1 deja PNG en build/capturas/deportes.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/deportes_screen.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/historias_de_deportes.dart';
import 'package:mma_manager/main.dart' show FightScreen;
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mi_vida_screen.dart' show ensenarDecision;
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tatami_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/voz_de_deporte.dart';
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

/// Una carrera con judo y boxeo por el camino.
Future<Manager> _abrir() async {
  sembrarAzar(3);
  final bytes = File('test/partidas/v8/campeon.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..injuredWeeks = 0
    ..fatigue = 10
    ..money = 400000;
  m.asegurarLosTuyos();
  m.abrirLosDeportes();
  for (final (d, org, puesto, h) in [(Deporte.judo, 'jd.nacional', 1, 62.0), (Deporte.boxeo, '', 0, 24.0)]) {
    final f = m.fichaDe(d)
      ..hecho = h
      ..cima = h
      ..desde = m.mesDeHoy - 26
      ..dedicas = 1
      ..maestro = 1;
    final int cat = disciplina(d).categoriaPara(m.currentFighter.weightClass);
    final gente = m.mundoDeDeportes.gente[d]!;
    for (int i = 0; i < 6; i++) {
      f.combates.add(CombateDeporte(cuando: m.mesDeHoy - 18 + i * 3, org: orgsDe(d)[i % 2].clave, cat: cat, rivalId: gente[i].id, rival: gente[i].nombre,
          salio: i == 2 ? Salio.pierde : Salio.gana, como: d == Deporte.judo ? 'un uchi-mata' : 'Decisión unánime', asalto: 1, antes: i.isEven, cobro: 100, donde: '', ronda: d == Deporte.judo ? 'Semifinal' : ''));
    }
    if (org.isNotEmpty) f.titulos.add(TituloDeporte(org, cat, m.mesDeHoy - 6, hasta: m.mesDeHoy - 6, torneo: true, puesto: puesto));
  }
  return m;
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
  for (int i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 150));
  }
  await tester.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('build/capturas/deportes/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

/// Elige el plan si aún se puede: con el final dibujándose, los mandos se van.
Future<void> _elPlan(WidgetTester tester, String clave) async {
  await tester.pump(const Duration(milliseconds: 300));
  final Finder plan = find.byKey(Key(clave));
  if (plan.evaluate().isEmpty) return;
  await tester.tap(plan);
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _ir(WidgetTester tester, String clave) async {
  // Lo de más abajo no está hecho hasta que se llega.
  for (int i = 0; i < 25 && find.byKey(Key(clave)).evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).last, const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 60));
  }
  await tester.ensureVisible(find.byKey(Key(clave)));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(Key(clave)));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(_fuentes);
  tearDown(() {
    setLang('es');
    sembrarAzar(null);
  });

  testWidgets('las cinco páginas, en tres idiomas y a 360', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    m
      ..queTeLlamen(orgDeDeporte('bx.plata')!)
      ..queTeLlamen(orgDeDeporte('jd.circuito')!);
    m.losDeportes.solicitudes.add(Solicitud(900, 'kb.kaminari', Via.tu, 1, responde: 1)
      ..estado = EstadoDeSolicitud.rechazada
      ..dicen = 'No venden entradas con tu nombre. Todavía.');
    for (final lang in ['es', 'en', 'pt']) {
      setLang(lang);
      for (final p in PaginaDeDeportes.values) {
        await _pon(tester, DeportesScreen(key: ValueKey('$lang$p'), manager: m, pagina: p, deporte: Deporte.judo), alto: lang == 'es' ? 1500 : 640);
        expect(tester.takeException(), isNull, reason: '$lang $p');
        if (lang == 'es') {
          await _foto(tester, p.name);
        } else {
          await tester.drag(find.byType(ListView).last, const Offset(0, -900));
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull, reason: '$lang $p');
        }
      }
    }
  });

  testWidgets('de elegir deporte a firmar, tocando', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    await _pon(tester, DeportesScreen(manager: m, pagina: PaginaDeDeportes.tuya), alto: 900);
    await _ir(tester, 'empezar_karate');
    await _ir(tester, 'siDelDeporte');
    expect(m.fichaDe(Deporte.karate).dedicas, 1);
    await _ir(tester, 'donde_karate');
    await _ir(tester, 'hablar_kr.ciudad');
    final s = m.losDeportes.solicitudes.first;
    expect(s.org, 'kr.ciudad');
    while (s.propuesta == null && s.estado.abierta) {
      m.week++;
      m.avanceDeLosDeportes();
    }
    await _pon(tester, DeportesScreen(key: const Key('otra'), manager: m, pagina: PaginaDeDeportes.hablando), alto: 900);
    await _ir(tester, 'firmar_kr.ciudad');
    await _ir(tester, 'siDelDeporte');
    expect(m.esDiaDeTorneo, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('el torneo entero, eligiendo plan, y a 360 en tres idiomas', (tester) async {
    for (final lang in ['es', 'en', 'pt']) {
      final m = (await tester.runAsync(_abrir))!;
      setLang(lang);
      m.firmarPropuesta(m.queTeLlamen(orgDeDeporte('jd.nacional')!));
      m.scheduledFight!
        ..targetWeek = m.week
        ..targetMonth = m.month
        ..targetYear = m.year;
      int empezado = 0, cerrado = 0;
      await _pon(tester, TatamiScreen(key: ValueKey(lang), manager: m, alEmpezar: () => empezado++, alCerrar: (_) async => cerrado++), alto: 740);
      if (lang == 'es') await _foto(tester, 'cuadro');
      for (int ronda = 0; ronda < 4; ronda++) {
        if (find.byKey(const Key('salirAlTapiz')).evaluate().isEmpty) break;
        await _ir(tester, 'salirAlTapiz');
        for (int i = 0; i < 3; i++) {
          // Con el final dibujándose, los mandos se van al acabar de verse.
          await tester.pump(const Duration(milliseconds: 300));
          final Finder plan = find.byKey(Key(i.isEven ? 'plan_atacar' : 'plan_esperar'));
          if (plan.evaluate().isEmpty) break;
          await tester.tap(plan);
          await tester.pump(const Duration(milliseconds: 100));
          if (find.byKey(const Key('seguirElTorneo')).evaluate().isNotEmpty) break;
          await _ir(tester, 'siguienteTramo');
          expect(tester.takeException(), isNull, reason: lang);
        }
        if (lang == 'es') await _foto(tester, 'combate$ronda');
        // «Siguiente» hasta el telón: un toque salta lo que se ve y otro juega.
        for (int i = 0; i < 200 && find.byKey(const Key('seguirElTorneo')).evaluate().isEmpty; i++) {
          await _ir(tester, 'siguienteTramo');
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.byKey(const Key('seguirElTorneo')), findsOneWidget, reason: lang);
        if (lang == 'es') await _foto(tester, 'telon$ronda');
        await _ir(tester, 'seguirElTorneo');
        expect(tester.takeException(), isNull, reason: lang);
      }
      expect(find.byKey(const Key('comoQueda')), findsOneWidget);
      if (lang == 'es') await _foto(tester, 'final');
      // Las otras dos pestañas del centro de pospelea.
      for (final p in ['pospelea_1', 'pospelea_2']) {
        await _ir(tester, p);
        if (lang == 'es') await _foto(tester, p);
        expect(tester.takeException(), isNull, reason: '$lang $p');
      }
      await _ir(tester, 'pospelea_0');
      expect((empezado, cerrado), (1, 1));
      expect(m.scheduledFight, isNull);
    }
  });

  testWidgets('las jugadas grandes se ven en vídeo antes de contarse, y se pueden repetir', (tester) async {
    FightScreen.videosDeMomentos = true;
    addTearDown(() => FightScreen.videosDeMomentos = false);
    final m = (await tester.runAsync(_abrir))!;
    setLang('es');
    m.firmarPropuesta(m.queTeLlamen(orgDeDeporte('jd.nacional')!));
    m.scheduledFight!
      ..targetWeek = m.week
      ..targetMonth = m.month
      ..targetYear = m.year;
    await _pon(tester, TatamiScreen(manager: m, momentosEnVideo: true, alCerrar: (_) async {}), alto: 740);
    int vistos = 0;
    Future<void> cerrar() async {
      if (find.byKey(const Key('cerrarElMomento')).evaluate().isEmpty) return;
      vistos++;
      // Un toque salta la jugada y otro vuelve al combate.
      await _ir(tester, 'cerrarElMomento');
      await tester.pump(const Duration(milliseconds: 200));
      if (vistos == 1) await _foto(tester, 'momento');
      await _ir(tester, 'cerrarElMomento');
      await tester.pump(const Duration(milliseconds: 500));
    }

    for (int ronda = 0; ronda < 4; ronda++) {
      if (find.byKey(const Key('salirAlTapiz')).evaluate().isEmpty) break;
      await _ir(tester, 'salirAlTapiz');
      for (int i = 0; i < 200 && find.byKey(const Key('seguirElTorneo')).evaluate().isEmpty; i++) {
        await cerrar();
        if (find.byKey(const Key('seguirElTorneo')).evaluate().isNotEmpty) break;
        // El plan solo se elige; el que juega es «Siguiente».
        if (i < 3) await _elPlan(tester, 'plan_atacar');
        if (find.byKey(const Key('seguirElTorneo')).evaluate().isNotEmpty) break;
        await _ir(tester, 'siguienteTramo');
        await tester.pump(const Duration(milliseconds: 50));
      }
      await cerrar();
      await _ir(tester, 'seguirElTorneo');
      expect(tester.takeException(), isNull);
    }
    expect(vistos, greaterThan(0));
    expect(find.byKey(const Key('comoQueda')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('los dieciséis de tapiz, por texto y con sus palabras, a 360', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    setLang('es');
    for (final d in Deporte.values) {
      // Los de golpeo se pelean en la jaula: van en su prueba.
      if (disciplina(d).formato != Formato.torneo || kRingDeTorneo.containsKey(d)) continue;
      m
        ..scheduledFight = null
        ..injuredWeeks = 0;
      m.firmarPropuesta(m.queTeLlamen(orgsDe(d).firstWhere((o) => o.nivel == NivelDeOrg.nacional, orElse: () => orgsDe(d).first)));
      m.scheduledFight!
        ..targetWeek = m.week
        ..targetMonth = m.month
        ..targetYear = m.year;
      await _pon(tester, TatamiScreen(key: ValueKey(d), manager: m, alCerrar: (_) async {}), alto: 740);
      await _ir(tester, 'salirAlTapiz');
      if (find.byKey(const Key('plan_atacar')).evaluate().isNotEmpty) {
        await _elPlan(tester, 'plan_atacar');
        if (find.byKey(const Key('seguirElTorneo')).evaluate().isEmpty) await _ir(tester, 'siguienteTramo');
      }
      await _foto(tester, 'texto_${d.name}');
      expect(tester.takeException(), isNull, reason: d.name);
      for (final e in tester.widgetList<Text>(find.byType(Text))) {
        final String s = e.data ?? '';
        expect(ajenaA(d, s), isNull, reason: '${d.name}: «$s»');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }
  });

  testWidgets('los torneos de golpeo se pelean en la pantalla de la jaula, y vuelven al cuadro', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    setLang('es');
    for (final d in kRingDeTorneo.keys) {
      m
        ..scheduledFight = null
        ..injuredWeeks = 0;
      m.firmarPropuesta(m.queTeLlamen(orgsDe(d).firstWhere((o) => o.nivel == NivelDeOrg.nacional, orElse: () => orgsDe(d).first)));
      m.scheduledFight!
        ..targetWeek = m.week
        ..targetMonth = m.month
        ..targetYear = m.year;
      int empezado = 0, cerrado = 0;
      await _pon(tester, TatamiScreen(key: ValueKey(d), manager: m, alEmpezar: () => empezado++, alCerrar: (_) async => cerrado++), alto: 800);
      for (int ronda = 0; ronda < 4; ronda++) {
        if (find.byKey(const Key('salirAlTapiz')).evaluate().isEmpty) break;
        await _ir(tester, 'salirAlTapiz');
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(FightScreen), findsOneWidget, reason: d.name);
        await tester.tap(find.text('QUE SUENE LA CAMPANA'));
        await tester.pump(const Duration(milliseconds: 600));
        for (int i = 0; i < 80 && find.text('VER EL RESULTADO').evaluate().isEmpty; i++) {
          if (find.byKey(const Key('medicoVeoBien')).evaluate().isNotEmpty) {
            await tester.tap(find.byKey(const Key('medicoVeoBien')));
            await tester.pump(const Duration(milliseconds: 500));
          }
          if (find.text('AVANZAR').evaluate().isNotEmpty) await tester.tap(find.text('AVANZAR').first);
          for (int k = 0; k < 4; k++) {
            await tester.pump(const Duration(milliseconds: 500));
          }
          expect(tester.takeException(), isNull, reason: d.name);
          if (i == 1 && ronda == 0) await _foto(tester, 'ring_${d.name}');
          for (final e in tester.widgetList<Text>(find.byType(Text))) {
            final String s = e.data ?? '';
            expect(ajenaA(d, s), isNull, reason: '${d.name}: «$s»');
          }
        }
        expect(find.text('VER EL RESULTADO'), findsWidgets, reason: d.name);
        await tester.tap(find.text('VER EL RESULTADO').last);
        for (int k = 0; k < 4; k++) {
          await tester.pump(const Duration(milliseconds: 600));
        }
        expect(tester.takeException(), isNull, reason: d.name);
      }
      expect(find.byKey(const Key('comoQueda')), findsOneWidget, reason: d.name);
      await _foto(tester, 'ring_${d.name}_final');
      for (final p in ['pospelea_1', 'pospelea_2']) {
        await _ir(tester, p);
        if (d == Deporte.boxeoAmateur) await _foto(tester, 'ring_$p');
        expect(tester.takeException(), isNull, reason: '${d.name} $p');
      }
      expect((empezado, cerrado), (1, 1), reason: d.name);
      expect(m.scheduledFight, isNull, reason: d.name);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    }
  });

  testWidgets('la app se cerró a medias: el torneo se cuenta y no se repite', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    m.firmarPropuesta(m.queTeLlamen(orgDeDeporte('jd.nacional')!));
    m.scheduledFight!
      ..targetWeek = m.week
      ..targetMonth = m.month
      ..targetYear = m.year;
    await _pon(tester, TatamiScreen(manager: m, jugado: m.jugarElTorneoSolo(rng: Random(3))));
    expect(find.byKey(const Key('comoQueda')), findsOneWidget);
    expect(m.scheduledFight, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una decisión, con sus tres salidas', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    m.pendingEvent = m.escenaDeDeporte(EscenaDeDeporte.elClubDeSiempre, Random(1));
    await _pon(tester, Builder(builder: (c) => Scaffold(backgroundColor: AppColors.bg, body: TextButton(key: const Key('ver'), onPressed: () => ensenarDecision(c, m), child: const Text('ver')))), alto: 700);
    await _ir(tester, 'ver');
    expect(find.text('Gotea en mitad de la sala'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _foto(tester, 'decision');
    expect(m.idDe(m.currentFighter), isPositive);
  });
}
