// Tu promotora y sus otras disciplinas, en pantalla (lib/casa_screen.dart), a
// 360 y en los tres idiomas. Con CAPTURAS=1 deja PNG en build/capturas/casas.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/casa_screen.dart';
import 'package:mma_manager/casas.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/promotoras_screen.dart';
import 'package:mma_manager/sede.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_casa.dart';
import 'package:mma_manager/tu_gente.dart';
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

/// En la UFA, con grappling ya probado en la casa y una pelea a dos meses.
Manager _abrir({bool pausa = false}) {
  SharedPreferences.setMockInitialValues({});
  sembrarAzar(7);
  final m = vidaEn(Deporte.sinGi, edad: 27, base: 86);
  m.pasarAVivirDe(null);
  m.universo.jaula = 100;
  m.firmarCon(availableLeagues.firstWhere((l) => l.acronym == 'UFA'), peleas: 4, bolsa: 90000);
  m
    ..asegurarLosTuyos()
    ..currentOffer = null
    ..pendingEvent = null
    ..fatigue = 12
    ..money = 400000
    ..promoterSatisfaction = 72
    ..currentFighter.rank = 9
    ..currentFighter.socialMediaFollowers = 640000
    ..scheduledFight = null;
  final f = m.fichaDe(Deporte.sinGi)
    ..hecho = 70
    ..dedicas = 2;
  final gente = m.mundoDeDeportes.ranking('gr.ufa', disciplina(Deporte.sinGi).categoriaPara(m.currentFighter.weightClass));
  for (int i = 0; i < 4; i++) {
    f.combates.add(CombateDeporte(cuando: m.mesDeHoy - 20 + i * 4, org: 'gr.ufa', cat: 0, rivalId: gente[i].id, rival: gente[i].nombre, salio: i == 1 ? Salio.pierde : Salio.gana, como: ''));
  }
  if (!pausa) {
    final int abs = m.currentAbsWeek + 40;
    final rival = m.mundo.firstWhere((x) => x.name != m.currentFighter.name && x.weightClass == m.currentFighter.weightClass && x.leagueTag == 'UFA');
    m.scheduledFight = ScheduledFight(rival, abs % 15 == 0 ? 15 : abs % 15, (abs ~/ 15 - (abs % 15 == 0 ? 1 : 0) - 1) % 12 + 1, (abs ~/ 15 - 1) ~/ 12, 90000, sede: const Sede('Madrid', 'España', 1, 640));
  }
  return m;
}

Solicitud _pide(Manager m, String org, PideALaCasa q) {
  final s = m.pedirALaCasa(orgDeDeporte(org)!, q);
  while (s.estado == EstadoDeSolicitud.enviada) {
    m.week++;
    m.avanceDeLosDeportes();
  }
  return s;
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
    File('build/capturas/casas/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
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

  testWidgets('la casa, la mesa y la ficha de la promotora, a 360 y en tres idiomas', (tester) async {
    final m = _abrir();
    expect(m.weeksUntilFight(), inInclusiveRange(38, 42));
    _pide(m, 'gr.ufa', PideALaCasa.perfil);
    final s = _pide(m, 'gr.ufa', PideALaCasa.dos);
    expect(s.propuesta, isNotNull, reason: s.dicen);
    for (final lang in ['es', 'en', 'pt']) {
      setLang(lang);
      await _pon(tester, CasaScreen(key: ValueKey(lang), manager: m), alto: lang == 'es' ? 2000 : 640);
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'casa');
      for (int i = 0; i < 5; i++) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull, reason: lang);
      }
      await _pon(tester, CasaScreen(key: ValueKey('mesa$lang'), manager: m), alto: lang == 'es' ? 1100 : 640);
      await _ir(tester, 'hablarCasa_bx.zufa');
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'mesa');
      Navigator.of(tester.element(find.byType(AlertDialog))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await _pon(tester, FichaDePromotora(key: ValueKey('ficha$lang'), manager: m, liga: m.currentLeague!), alto: lang == 'es' ? 1100 : 640);
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'ficha');
    }
  });

  testWidgets('pedir y firmar tocando: dos fechas a la vez', (tester) async {
    final m = _abrir();
    await _pon(tester, CasaScreen(manager: m), alto: 900);
    await _ir(tester, 'hablarCasa_gr.ufa');
    await _ir(tester, 'casa_dos');
    final s = m.losDeportes.solicitudes.first;
    expect(s.pide, PideALaCasa.dos);
    while (s.estado == EstadoDeSolicitud.enviada) {
      m.week++;
      m.avanceDeLosDeportes();
    }
    await tester.pump(const Duration(seconds: 6));
    await _pon(tester, CasaScreen(key: const Key('otra'), manager: m), alto: 900);
    await _ir(tester, 'firmar_gr.ufa');
    await _ir(tester, 'siDelDeporte');
    expect(m.segundaFecha, isNotNull);
    await tester.pump(const Duration(seconds: 6));
    await _pon(tester, CasaScreen(key: const Key('firmada'), manager: m), alto: 900);
    expect(find.byKey(const Key('tusFechas')), findsOneWidget);
    await _foto(tester, 'dos_fechas');
    expect(tester.takeException(), isNull);
    m
      ..carreraNueva = false
      ..pendingEvent = null;
    for (final lang in ['es', 'en', 'pt']) {
      setLang(lang);
      await _pon(tester, HomeScreen(key: ValueKey('inicio$lang'), manager: m), alto: 900);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('segundaFecha')), findsOneWidget);
      if (lang == 'es') await _foto(tester, 'inicio');
      expect(tester.takeException(), isNull, reason: lang);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('cambiarte y volver, desde la misma pantalla', (tester) async {
    final m = _abrir(pausa: true);
    final s = _pide(m, 'gr.ufa', PideALaCasa.cambio);
    m.firmarPropuesta(s);
    expect(m.deportePrincipal, Deporte.sinGi);
    m.scheduledFight = null;
    await _pon(tester, CasaScreen(manager: m), alto: 900);
    await _foto(tester, 'en_pausa');
    await _ir(tester, 'volverALaJaula');
    await _ir(tester, 'siDelDeporte');
    expect(m.currentLeague!.acronym, 'UFA');
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });
}
