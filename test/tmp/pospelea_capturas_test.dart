// Las pantallas de lo nuevo (comisión, sede y viaje, cabeza, poco aviso y
// equipo) en un móvil pequeño de verdad, 360 x 640 dp: sin desbordes.
// Con CAPTURAS=1 además deja PNG con las fuentes de verdad en build/capturas/
// para mirarlos a ojo (regla de trabajo 9 de CLAUDE.md).
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/sede.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/grand_prix.dart';
import 'package:mma_manager/boxeo.dart';
import 'package:mma_manager/retirement_screen.dart';
import 'package:mma_manager/elegir_pupilo_screen.dart';
import 'package:mma_manager/nacional.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/main.dart' show FightScreen, CharacterCreationScreen;
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/vida.dart';
import 'package:mma_manager/campamento.dart';
import 'package:mma_manager/objetivos.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/widgets/informe_rival.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/world_sim.dart' show LeyendaRetirada;
import 'package:mma_manager/shop.dart';
import 'package:mma_manager/establo.dart';
import 'package:mma_manager/entrenador_pro.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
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

Fighter _f(String n, {int rank = 6}) => Fighter(
      name: n, nickname: 'El Test', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 65,
      injuryProneness: 70, fightIq: 72, charisma: 60,
    )..rank = rank;

Manager _mgr({String liga = 'UFA'}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _f('Maximiliano Fernández de la Vega'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 250000
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  m.advanceWeek(); // forma el equipo del gimnasio
  m.pendingEvent = null;
  return m;
}

final GlobalKey _marco = GlobalKey();

/// Lleva [f] al centro de su lista antes de tocarlo: arriba lo puede tapar
/// el aviso fijo del móvil.
Future<void> _alCentro(WidgetTester t, Finder f) async {
  await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
  await t.pump();
}

/// Los detalles de la pelea en el campamento van plegados: se despliegan.
Future<void> _desplegarCamp(WidgetTester t) async {
  final f = find.byKey(const Key('detallesDelCamp'));
  await _alCentro(t, f);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(f);
  await t.pump(const Duration(milliseconds: 400));
}

/// La lista de la pestaña del establo, para desplazarse por ella.
final Finder _listaEstablo =
    find.descendant(of: find.byKey(const Key('listaEstablo')), matching: find.byType(Scrollable)).first;

/// El establo va por secciones plegables: abre la que toca si está cerrada.
Future<void> _abrirSeccion(WidgetTester t, String id) async {
  final f = find.byKey(Key('seccion-$id'));
  await t.scrollUntilVisible(f, 250, scrollable: _listaEstablo);
  await t.pump(const Duration(milliseconds: 300));
  if (!(SeccionPlegable.abiertas[id] ?? false)) {
    await t.tap(f);
    for (int i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  }
}

Future<void> _montar(WidgetTester t, Manager m, {bool guiaVista = true}) async {
  // Entrenando, la guía se abre sola la primera vez: aquí se da por vista
  // para ver la pantalla de debajo (su propio test lo comprueba).
  if (guiaVista) m.guiaEntrenadorVista = true;
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    // El marco envuelve al navegador: así salen también el móvil y los diálogos.
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    home: HomeScreen(manager: m),
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _foto(WidgetTester t, String nombre) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$nombre: $e');
  if (!_capturas) return;
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/pospelea').createSync(recursive: true);
    File('build/capturas/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _pestana(WidgetTester t, String nombre) async {
  await t.tap(find.text(nombre).last);
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });

  for (final (etiqueta, nivel) in [('paliza', 50), ('igualada', 86), ('derrota', 99)]) {
  testWidgets('pospelea $etiqueta', (t) async {
    sembrarAzar(7);
    addTearDown(() => sembrarAzar(null));
    const String peso = 'Lightweight (155 lbs)';
    final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
    final yo = _f('Juan Prueba', rank: 3)
      ..striking = 92
      ..power = 92
      ..grappling = 90
      ..takedownDefense = 90
      ..chin = 92
      ..cardio = 92
      ..fightIq = 90
      ..wins = 14
      ..masaMagraKg = limiteKg(peso) * 0.93
      ..techoMagraKg = limiteKg(peso)
      ..currentWeightKg = limiteKg(peso) * 1.02;
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..money = 100000
      ..currentLeague = l
      ..fightsLeftOnContract = 3
      ..contractSize = 4
      ..currentContractPurse = l.basePurse
      ..tiron = 72;
    m.currentLeagueOffer = null;
    final rival = _f('Rival Tester', rank: 9)
      ..striking = nivel
      ..power = nivel
      ..chin = nivel
      ..cardio = nivel
      ..grappling = nivel
      ..takedownDefense = nivel;
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 90000);
    PromoSkin.setLeague('UFA');
    addTearDown(() => PromoSkin.setLeague(null));
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (ctx, hijo) => RepaintBoundary(
        key: _marco,
        child: MediaQuery(data: MediaQuery.of(ctx).copyWith(disableAnimations: true), child: hijo!),
      ),
      home: HomeScreen(manager: m),
    ));
    Future<void> espera() async {
      for (int i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> toca(String texto) async {
      final f = find.textContaining(texto);
      expect(f, findsWidgets, reason: 'no encuentro "$texto"');
      await _alCentro(t, f.last);
      await t.tap(f.last, warnIfMissed: false);
      await espera();
    }

    await espera();
    await toca('IR AL PESAJE');
    await toca('CARGA DE AGUA');
    await _foto(t, 'pesaje_360');
    await toca('SUBIR A LA BÁSCULA');
    await _foto(t, 'pesaje_360_hecho');
    if (find.text('PELEAR IGUALMENTE').evaluate().isNotEmpty) await toca('PELEAR IGUALMENTE');
    await toca('ENTENDIDO');
    await toca('A PELEAR!');
    await t.pump(const Duration(seconds: 1));
    await toca('CAMPANA');
    for (int i = 0; i < 40 && find.text('SIGUIENTE MINUTO').evaluate().isNotEmpty; i++) {
      await t.tap(find.text('SIGUIENTE MINUTO'), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 250));
      await t.pump(const Duration(seconds: 2));
    }
    await toca('VER EL RESULTADO');
    await t.pump(const Duration(seconds: 1));
    if (find.text('VER LA TARJETA OFICIAL').evaluate().isNotEmpty) await toca('VER LA TARJETA OFICIAL');
    await t.pump(const Duration(seconds: 4));
    await _foto(t, 'pospelea/${etiqueta}_1_resumen');
    await t.scrollUntilVisible(find.byKey(const Key('positivosNegativos')), 300, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'pospelea/${etiqueta}_2_puntos');
    await t.tap(find.byKey(const Key('pospelea_estadisticas')));
    await t.pump(const Duration(milliseconds: 400));
    await _foto(t, 'pospelea/${etiqueta}_3_datos');
    await t.scrollUntilVisible(find.byKey(const Key('siluetasDeGolpes')), 300, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'pospelea/${etiqueta}_4_siluetas');
    await t.tap(find.byKey(const Key('pospelea_asaltos')));
    await t.pump(const Duration(milliseconds: 400));
    await _foto(t, 'pospelea/${etiqueta}_5_asaltos');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -420));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'pospelea/${etiqueta}_6_asaltos_abajo');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
