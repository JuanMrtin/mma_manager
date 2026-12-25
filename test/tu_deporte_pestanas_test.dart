// Viviendo de otro deporte, las cuatro pestañas funcionan como en la jaula: las
// ofertas llegan solas y se firman en Inicio, la ficha y el historial son los de
// ese deporte, y el ranking también. A 360 y en tres idiomas. Con CAPTURAS=1 deja
// PNG en build/capturas/tu_deporte.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/compras.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/objetivos.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/realismo_de_la_partida.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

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
  await tester.pumpWidget(MaterialApp(theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: (_, child) => RepaintBoundary(key: _marco, child: child), home: w));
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
    File('build/capturas/tu_deporte/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}


/// Alguien con tres años en [d], sin nada firmado y con una oferta en la mesa.
Manager _conOferta(Deporte d, String org) {
  sembrarAzar(7);
  SharedPreferences.setMockInitialValues({});
  final m = vidaEn(d, edad: 21, base: 70);
  JuegaSolo(m, 3).anos(3);
  m
    ..scheduledFight = null
    // Ni la segunda fecha, que tienen las modalidades hermanas.
    ..segundaFecha = null
    ..pendingEvent = null
    ..galaPendiente = null
    ..injuredWeeks = 0
    ..suspensionMedica = 0
    // Ni parado por una decisión de estos tres años.
    ..consecuencias.pausa = null
    ..carreraNueva = false
    ..currentLeagueOffer = null;
  m.losDeportes.solicitudes.clear();
  m.queTeLlamen(orgDeDeporte(org)!);
  m.pendingEvent = null;
  return m;
}

Future<void> _espera(WidgetTester t, [int n = 6]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _pestana(WidgetTester t, int i) async {
  Tutorial.instancia.pestanaPedida.value = i;
  await _espera(t);
  expect(t.takeException(), isNull, reason: 'pestaña $i');
}

Future<void> _ver(WidgetTester t, Key k) async {
  await t.ensureVisible(find.byKey(k, skipOffstage: false));
  await _espera(t, 2);
}

void main() {
  setUpAll(() async {
    await _fuentes();
    AppPrefs.tutorialVisto = true;
  });
  tearDown(() {
    setLang('es');
    sembrarAzar(null);
  });

  test('sin buscar nada, las ofertas llegan y se compite todo el año', () {
    for (final d in const [Deporte.boxeo, Deporte.judo, Deporte.muayThai, Deporte.libre, Deporte.sinGi, Deporte.taekwondo]) {
      sembrarAzar(11);
      final m = vidaEn(d, edad: 19, base: 66);
      JuegaSolo(m, 5, busca: false).anos(2);
      final f = m.fichaDe(d);
      final int noches = {for (final c in f.combates) '${c.cuando}${c.org}'}.length;
      expect(noches, inInclusiveRange(3, 26), reason: d.name);
    }
  });

  test('en un ring también hay plan de pelea y equipo de campamento, y cuentan', () {
    final m = _conOferta(Deporte.boxeo, 'bx.plata');
    final s = m.losDeportes.abiertas.firstWhere((x) => x.org == 'bx.plata');
    m.firmarPropuesta(s, aunqueSea: true);
    final sf = m.scheduledFight!;
    final rival = sf.opponent;
    // Solo planes de pie, y el que ataca lo más flojo es el que mejor va.
    final l = [...kPlanesDePie]..sort((a, b) => suNumero(a, rival).compareTo(suNumero(b, rival)));
    expect(acierto(l.first, rival, dePie: true), 1);
    expect(acierto(l.last, rival, dePie: true), -1);
    expect(kPlanesDePie, contains(m.planDeTuEsquina));
    m.elegirPlan(l.first);
    sf.avancesConPlan = kAvancesParaElPlan;
    expect(m.efectoDelPlanActual, greaterThan(0));
    final double con = m.castigoFormaJugador;
    m.elegirPlan(l.last);
    sf.avancesConPlan = kAvancesParaElPlan;
    expect(m.castigoFormaJugador, greaterThan(con));
    expect(m.puedePrepararElCampamento, isTrue);
  });

  test('los objetivos del año son los de tu deporte', () {
    sembrarAzar(3);
    final m = vidaEn(Deporte.boxeo, edad: 20, base: 72);
    m.revisarObjetivos();
    expect(m.objetivos, hasLength(3));
    for (final o in m.objetivos) {
      expect(textoDelObjetivo(o, deporte: true), isNot(contains('liga')));
    }
    JuegaSolo(m, 9).anos(1);
    expect(m.fichaDe(Deporte.boxeo).total, greaterThan(0));
    // Al cambiar, las metas de antes se van con lo de antes.
    m.scheduledFight = null;
    m.pasarAVivirDe(Deporte.kickboxing);
    expect(m.objetivos, isEmpty);
    m.revisarObjetivos();
    expect(m.marcadorDeTemporada.peleas, 0);
  });

  for (final (d, org) in const [(Deporte.boxeo, 'bx.plata'), (Deporte.judo, 'jd.nacional')]) {
    testWidgets('${d.name}: las cuatro pestañas', (t) async {
      final m = _conOferta(d, org);
      for (final lang in ['en', 'pt', 'es']) {
        setLang(lang);
        final bool es = lang == 'es';
        await _pon(t, HomeScreen(key: ValueKey(lang), manager: m), alto: es ? 1700 : 1500);
        await _espera(t);
        expect(t.takeException(), isNull, reason: lang);
        expect(find.byKey(const Key('tiraDeTuDeporte')), findsOneWidget);
        expect(find.byKey(Key('firmar_$org')), findsOneWidget,
            reason: [for (final s in m.losDeportes.abiertas) '${s.org}: ${s.propuesta == null ? 'sin propuesta' : m.trabaParaFirmar(s)}'].join(' | '));
        if (es) await _foto(t, '${d.name}_1_oferta');
        await _pestana(t, 1);
        expect(find.byKey(const Key('numerosDeTuDeporte')), findsOneWidget);
        if (es) await _foto(t, '${d.name}_2_ficha');
        await _pestana(t, 2);
        expect(find.byKey(const Key('loQueCuentaEnTuDeporte')), findsOneWidget);
        if (es) await _foto(t, '${d.name}_3_gimnasio');
        await _pestana(t, 3);
        expect(find.byKey(const Key('listaDeTuDeporte')), findsOneWidget);
        if (es) await _foto(t, '${d.name}_4_ranking');
        await _pestana(t, 0);
      }
      // El ranking de la jaula sigue ahí, y se vuelve.
      await _pestana(t, 3);
      await _ver(t, const Key('rankingDeLaJaula'));
      await t.tap(find.byKey(const Key('rankingDeLaJaula')));
      await _espera(t);
      expect(find.byKey(const Key('listaDeTuDeporte')), findsNothing);
      await _ver(t, const Key('rankingDeMiDeporte'));
      await t.tap(find.byKey(const Key('rankingDeMiDeporte')));
      await _espera(t);
      expect(find.byKey(const Key('listaDeTuDeporte')), findsOneWidget);
      // Se firma en Inicio y el cartel ocupa su sitio.
      await _pestana(t, 0);
      await _ver(t, Key('firmar_$org'));
      await t.tap(find.byKey(Key('firmar_$org')));
      await _espera(t, 25);
      expect(m.scheduledFight, isNotNull);
      expect(m.deporteDeLaNoche, d);
      expect(find.byKey(Key('firmar_$org')), findsNothing);
      await _foto(t, '${d.name}_5_firmada');
      // Lo de la noche firmada, entero y con lo de este deporte.
      await _ver(t, const Key('detallesDelCamp'));
      await t.tap(find.byKey(const Key('detallesDelCamp')));
      await _espera(t);
      expect(t.takeException(), isNull);
      await _foto(t, '${d.name}_7_prepelea');
      if (d == Deporte.boxeo) {
        // El pase del campamento esconde los anuncios: se salta, y se estudia al rival.
        Tutorial.instancia.saltar();
        SharedPreferences.setMockInitialValues({'mma_compras_permanentes': ['vip_sin_anuncios', 'vip']});
        await Compras.instancia.cargar();
        for (final p in ['noche', 'rival']) {
          await t.tap(find.byKey(Key('prepelea_$p')));
          await _espera(t);
        }
        await t.tap(find.byKey(const Key('estudioDelRival')));
        await _espera(t);
        expect(find.byKey(const Key('estudioDelAtleta')), findsOneWidget);
        await _foto(t, '${d.name}_8_estudio');
        for (final p in ['preparacion', 'noche']) {
          await t.tap(find.byKey(Key('prepelea_$p')));
          await _espera(t);
          expect(t.takeException(), isNull, reason: p);
          await _foto(t, '${d.name}_8_$p');
        }
      }
      m
        ..scheduledFight = null
        ..pendingEvent = null;
      await t.pumpWidget(const SizedBox());
      await _pon(t, HomeScreen(key: const ValueKey('libre'), manager: m), alto: 900);
      await _espera(t);
      expect(find.byKey(const Key('tuDeporte')), findsOneWidget);
      expect(find.byKey(const Key('cambiarDeDeporte')), findsOneWidget);
      await _foto(t, '${d.name}_6_siguiente');
      await _ver(t, const Key('cambiarDeDeporte'));
      await t.tap(find.byKey(const Key('cambiarDeDeporte')));
      await _espera(t);
      expect(find.byKey(const Key('deQueVives')), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }
  for (final d in [Deporte.boxeo, Deporte.judo]) {
    testWidgets('la app Logros en ${d.name} enseña los suyos y no los de MMA', (t) async {
      sembrarAzar(7);
      SharedPreferences.setMockInitialValues({});
      AppPrefs.tutorialVisto = true;
      final m = vidaEn(d, edad: 21, base: 72);
      JuegaSolo(m, 3).anos(3);
      // Sin nada que salte al abrir el juego, como en _conOferta.
      m
        ..scheduledFight = null
        ..segundaFecha = null
        ..pendingEvent = null
        ..galaPendiente = null
        ..injuredWeeks = 0
        ..suspensionMedica = 0
        ..consecuencias.pausa = null
        ..carreraNueva = false
        ..currentLeagueOffer = null;
      m.losDeportes.solicitudes.clear();
      await _pon(t, HomeScreen(manager: m));
      await _espera(t);
      await t.tap(find.byKey(const Key('botonMovil')));
      await _espera(t, 10);
      expect(find.byKey(const Key('paginasApps')), findsOneWidget, reason: 'el móvil está abierto');
      for (int i = 0; i < 4 && find.byKey(const Key('app-logros')).evaluate().isEmpty; i++) {
        await t.drag(find.byKey(const Key('paginasApps')), const Offset(-320, 0), warnIfMissed: false);
        await _espera(t);
      }
      await t.ensureVisible(find.byKey(const Key('app-logros')));
      await _espera(t);
      await t.tap(find.byKey(const Key('app-logros')));
      await _espera(t, 10);
      expect(t.takeException(), isNull);
      expect(find.text('El estreno'), findsOneWidget);
      expect(find.text('Cazador de Sumisiones'), findsNothing);
      expect(find.text('Primer Cinturón'), findsNothing);
      await _foto(t, 'logros_${d.name}');
    });
  }

}
