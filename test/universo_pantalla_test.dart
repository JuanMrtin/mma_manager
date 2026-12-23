// Vivir de otro deporte, en pantalla: de qué vives, la mesa del cambio, los seis
// porqués del permiso, la selección y los honores, a 360 y en tres idiomas. Con
// CAPTURAS=1 deja PNG en build/capturas/universo.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/deportes_screen.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/honores.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mi_vida_screen.dart' show ensenarDecision;
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/universo.dart';
import 'package:mma_manager/vitrina_screen.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/widgets/tu_deporte_ui.dart';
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

void _gana(Manager m, String org, int puesto, int hace, {bool juegos = false}) {
  final o = orgDeDeporte(org)!;
  final f = m.fichaDe(o.deporte), cat = disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass);
  final gente = m.mundoDeDeportes.gente[o.deporte]!;
  for (int i = 0; i < 4; i++) {
    f.combates.add(CombateDeporte(cuando: m.mesDeHoy - hace, org: org, cat: cat, rivalId: gente[i].id, rival: gente[i].nombre, salio: i == 3 && puesto > 1 ? Salio.pierde : Salio.gana, como: 'ippon'));
  }
  f.combates.sort((a, b) => a.cuando.compareTo(b.cuando));
  f.titulos.add(TituloDeporte(org, cat, m.mesDeHoy - hace, hasta: m.mesDeHoy - hace, torneo: true, puesto: puesto, juegos: juegos));
}

/// Una judoka con diez años de medallas.
Manager _figura() {
  sembrarAzar(4);
  SharedPreferences.setMockInitialValues({});
  final m = vidaEn(Deporte.judo, edad: 28, base: 84)
    ..money = 42000
    ..currentFighter.socialMediaFollowers = 380000;
  m.fichaDe(Deporte.judo)
    ..hecho = 100
    ..cima = 100;
  for (final h in [8, 20, 44, 68, 96]) {
    _gana(m, 'jd.mundial', h == 20 ? 2 : 1, h);
    _gana(m, 'jd.nacional', 1, h + 3);
  }
  _gana(m, 'jd.mundial', 3, 30, juegos: true);
  m.universo.honores.addAll([
    Honor('pais.mencion', TipoDeHonor.pais, m.tituloDelEscalon(Escalon.mencion), quien: 'q', motivo: 'Por representar a su país', cuando: m.mesDeHoy - 60),
    Honor('pais.bronce', TipoDeHonor.pais, m.tituloDelEscalon(Escalon.bronce), quien: 'q', motivo: 'Por lo que ha ganado por el mundo', cuando: m.mesDeHoy - 36),
    Honor('prensa.deportista', TipoDeHonor.prensa, 'Deportista del año para la prensa', quien: 'q', motivo: '18-2 este año', cuando: m.mesDeHoy - 24),
    Honor('prensa.portada', TipoDeHonor.prensa, 'Portada del año', quien: 'q', motivo: 'Entre los finalistas', cuando: m.mesDeHoy - 12, finalista: true),
    Honor('homenaje.polideportivo', TipoDeHonor.homenaje, 'Un polideportivo con tu nombre', quien: 'q', motivo: 'En el barrio donde empezaste', cuando: m.mesDeHoy - 6),
  ]);
  return m;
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
    File('build/capturas/universo/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

/// Baja la página entera por si algo se sale más abajo.
Future<void> _bajar(WidgetTester tester, String donde) async {
  for (int i = 0; i < 5; i++) {
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.takeException(), isNull, reason: donde);
  }
}

void main() {
  setUpAll(_fuentes);
  tearDown(() {
    setLang('es');
    sembrarAzar(null);
  });

  testWidgets('lo tuyo, la selección y los honores', (tester) async {
    final m = _figura();
    for (final lang in ['es', 'en', 'pt']) {
      setLang(lang);
      final bool es = lang == 'es';
      await _pon(tester, DeportesScreen(key: ValueKey('d$lang'), manager: m, pagina: PaginaDeDeportes.tuya), alto: es ? 1700 : 640);
      expect(tester.takeException(), isNull, reason: lang);
      if (es) {
        expect(find.byKey(const Key('seleccion')), findsOneWidget);
        await _foto(tester, 'tuyo');
      } else {
        await _bajar(tester, '$lang deportes');
      }
      await _pon(tester, VitrinaScreen(key: ValueKey('v$lang'), manager: m), alto: es ? 1700 : 640);
      await tester.tap(find.byKey(const Key('vitrina_honores')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: lang);
      if (es) {
        expect(find.byKey(const Key('losHonores')), findsOneWidget);
        await _foto(tester, 'honores');
      } else {
        await _bajar(tester, '$lang honores');
      }
    }
  });

  testWidgets('la mesa del cambio', (tester) async {
    final m = _figura();
    m.laJaulaTeLlama(availableLeagues.firstWhere((l) => l.acronym == 'PFC'), Random(2));
    m.pendingEvent = null;
    for (final lang in ['es', 'en', 'pt']) {
      setLang(lang);
      await _pon(tester, Scaffold(backgroundColor: AppColors.bg, body: ListView(padding: const EdgeInsets.all(14), children: [MesaDelCambio(m: m, alHacer: (f, i) => f(), alPreguntar: (a, b, c, d, {bool peligro = false}) async {})])), alto: lang == 'es' ? 900 : 640);
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'mesa');
    }
  });

  testWidgets('los seis porqués, con un campeón de la jaula', (tester) async {
    final m = _figura();
    m.pasarAVivirDe(null);
    m
      ..universo.jaula = 100
      ..firmarCon(availableLeagues.firstWhere((l) => l.acronym == 'UFA'), peleas: 3, bolsa: 250000)
      ..scheduledFight = null
      ..currentOffer = null
      ..currentFighter.rank = 0;
    for (final (lang, org) in [('es', 'sg'), ('en', 'sg'), ('pt', 'sg'), ('es', 'gi')]) {
      setLang(lang);
      final o = orgsDe(org == 'sg' ? Deporte.sinGuantes : Deporte.sinGi).firstWhere((o) => o.nivel == NivelDeOrg.mundial);
      await _pon(tester, Builder(builder: (c) => Scaffold(backgroundColor: AppColors.bg, body: Center(child: TextButton(onPressed: () => hablarDelPermiso(c, m, o), child: const Text('x'))))), alto: 860);
      await tester.tap(find.text('x'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull, reason: lang);
      expect(find.byKey(const Key('pedirElPermiso')), findsOneWidget);
      if (lang == 'es') await _foto(tester, 'permiso_$org');
      Navigator.of(tester.element(find.byKey(const Key('pedirElPermiso')))).pop();
      await tester.pump(const Duration(milliseconds: 600));
    }
  });

  testWidgets('la carta con escudo', (tester) async {
    final m = _figura();
    m.month = 12;
    for (int i = 0; i < 60 && m.pendingEvent == null; i++) {
      m.mesDeLosHonores(Random(i));
    }
    expect(m.pendingEvent, isNotNull);
    await _pon(tester, Builder(builder: (c) => Scaffold(backgroundColor: AppColors.bg, body: Center(child: TextButton(onPressed: () => ensenarDecision(c, m), child: const Text('x'))))), alto: 760);
    await tester.tap(find.text('x'));
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
    await _foto(tester, 'carta');
  });
}
