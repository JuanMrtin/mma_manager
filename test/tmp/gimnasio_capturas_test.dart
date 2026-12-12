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
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/world_sim.dart' show nivelDe;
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
    Directory('build/capturas/gimnasio').createSync(recursive: true);
    File('build/capturas/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _pasos(WidgetTester t, [int n = 6]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

/// Recorre la página entera de una pestaña y hace una foto por pantalla.
Future<void> _recorrer(WidgetTester t, String nombre) async {
  await _foto(t, 'gimnasio/${nombre}_1');
  final lista = find.byType(Scrollable).last;
  for (int i = 2; i <= 4; i++) {
    final pos = t.state<ScrollableState>(lista).position;
    if (pos.pixels >= pos.maxScrollExtent - 1) break;
    await t.drag(lista, const Offset(0, -430));
    await _pasos(t, 4);
    await _foto(t, 'gimnasio/${nombre}_$i');
  }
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

  for (final (etiqueta, top) in [('nuevo', false), ('top', true)]) {
    testWidgets('gimnasio $etiqueta', (t) async {
      final m = _mgr(liga: top ? 'UFA' : 'AFL');
      m.money = 9000000;
      if (top) {
        m.currentFighter
          ..striking = 86
          ..grappling = 84
          ..submissions = 82
          ..takedownDefense = 85
          ..power = 86
          ..cardio = 85
          ..chin = 84
          ..fightIq = 86
          ..rank = 3
          ..wins = 18
          ..losses = 2;
      }
      m.buildPlayerGym('Forja Norte');
      if (top) {
        while (!m.playerGym!.isMaxLevel) {
          m.upgradePlayerGym();
        }
        for (final f in availableFacilities.take(12)) {
          m.installFacility(f);
        }
        for (final c in availableCoaches.where((c) => c.minReputation == 0)) {
          m.hireCoach(c);
        }
      }
      // ignore: avoid_print
      print('$etiqueta: atractivo ${m.atractivoDeTuGimnasio}, plazas ${m.tironDeTuGimnasio.plazas}, '
          'equipo ${m.equipo.length}, nivel medio ${m.equipo.isEmpty ? 0 : (m.equipo.map(nivelDe).reduce((a, b) => a + b) / m.equipo.length).toStringAsFixed(1)}, '
          'estrellas ${m.sparringsDelEquipo.map((p) => p.qualityLevel).toList()}');
      PromoSkin.setLeague(top ? 'UFA' : 'AFL');
      addTearDown(() => PromoSkin.setLeague(null));
      await _montar(t, m);
      await _pestana(t, 'GIMNASIO');
      final e = find.byKey(const Key('tuAcademia'));
      await t.scrollUntilVisible(e, 300, scrollable: find.byType(Scrollable).last);
      await _alCentro(t, e);
      await _foto(t, 'gimnasio/${etiqueta}_0_tab');
      await t.tap(e);
      await _pasos(t);
      await _foto(t, 'gimnasio/${etiqueta}_1_gente');
      await t.drag(find.byType(Scrollable).last, const Offset(0, -500));
      await _pasos(t, 3);
      await _foto(t, 'gimnasio/${etiqueta}_2_gente');
      await t.drag(find.byType(Scrollable).last, const Offset(0, -600));
      await _pasos(t, 3);
      await _foto(t, 'gimnasio/${etiqueta}_3_gente');
      for (final p in ['local', 'tecnicos']) {
        await t.tap(find.byKey(Key('tuGimnasio_$p')));
        await _pasos(t);
        await _foto(t, 'gimnasio/${etiqueta}_4_$p');
      }
    });
  }
}
