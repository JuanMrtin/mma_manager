// El móvil de cada oficio en un móvil pequeño de verdad, 360 x 640 dp: el del
// peleador trae Imagen; el del entrenador, Vídeo y Tu negocio (y no Esquina);
// el de los negocios, Diario, Cuentas, Despacho, Contactos y el acceso a tus
// otros oficios. Y las secciones plegables. Con CAPTURAS=1 deja PNG con las
// fuentes de verdad en build/capturas/ (regla de trabajo 9 de CLAUDE.md).
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agencia_pro.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/establo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/imagen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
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

Fighter _f(String n) => Fighter(
      name: n, nickname: 'El Test', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 65,
      injuryProneness: 70, fightIq: 72, charisma: 60,
    )
      ..rank = 6
      ..wins = 12
      ..losses = 2;

Manager _mgr() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
  final m = Manager(name: 'P', currentFighter: _f('Maximiliano Fernández de la Vega'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 250000
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse
    ..mercadoVivo = false;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  return m;
}

final GlobalKey _marco = GlobalKey();

Future<void> _montar(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    home: home,
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _foto(WidgetTester t, String nombre) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$nombre: $e');
  if (!_capturas) return;
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas').createSync(recursive: true);
    File('build/capturas/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Atrás en el móvil, sin avisos delante.
Future<void> _atras(WidgetTester t) async {
  final atras = find.byKey(const Key('phoneBack'));
  ScaffoldMessenger.of(t.element(atras)).clearSnackBars();
  await t.pump(const Duration(milliseconds: 600));
  await t.tap(atras);
}

/// Abre una app del móvil ya abierto y deja la foto; luego vuelve al inicio.
Future<void> _app(WidgetTester t, String id, String foto, {String? baja}) async {
  final icono = find.byKey(Key('app-$id'));
  // Van por grupos: se pasa de página hasta dar con ella.
  for (int i = 0; i < 2 && icono.evaluate().isEmpty; i++) {
    await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
    await _esperar(t);
  }
  expect(icono, findsOneWidget, reason: 'falta la app $id');
  await t.tap(icono);
  await _esperar(t);
  await _foto(t, foto);
  if (baja != null) {
    final f = find.byKey(Key(baja));
    await t.scrollUntilVisible(f, 250, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, '${foto}_abajo');
  }
  await _atras(t);
  await _esperar(t);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });

  testWidgets('peleador: el móvil trae Imagen', (t) async {
    final m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('botonMovil')));
    await _esperar(t, 12);
    await _foto(t, 'oficio_1_movil_peleador');
    expect(find.byKey(const Key('app-video')), findsNothing);
    // La imagen va dentro de Marcas, en su pestaña.
    expect(find.byKey(const Key('app-imagen')), findsNothing);
    await _esperar(t);
    expect(find.byKey(const Key('app-esquina')), findsOneWidget);
    await t.tap(find.byKey(const Key('app-marcas')));
    await _esperar(t);
    await t.tap(find.byKey(const Key('marcas_estilo')));
    await _esperar(t);
    await _foto(t, 'oficio_2_imagen');
    await t.scrollUntilVisible(find.byKey(const Key('cancion-flamenco')), 250, scrollable: find.byType(Scrollable).last);
    await _esperar(t);
    await t.tap(find.byKey(const Key('cancion-flamenco')));
    await t.pump(const Duration(milliseconds: 300));
    expect(m.cancionDeEntrada, CancionDeEntrada.flamenco);
    await t.tap(find.byKey(const Key('marcas_imagen')));
    await _esperar(t);
    final encuentro = find.byKey(const Key('encuentro'));
    await t.scrollUntilVisible(encuentro, 250, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    final int seguidores = m.currentFighter.socialMediaFollowers;
    await t.tap(encuentro);
    await t.pump(const Duration(milliseconds: 300));
    expect(m.currentFighter.socialMediaFollowers, greaterThan(seguidores));
    await t.scrollUntilVisible(find.byKey(const Key('desconexion')), 250, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'oficio_2b_imagen_abajo');
  });

  testWidgets('entrenador: Vídeo y Tu negocio, sin Esquina; y el establo por secciones', (t) async {
    final m = _mgr();
    m.currentFighter.age = 36;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(1)).first);
    m.guiaEntrenadorVista = true;
    m.entrenador!.victorias = 30;
    m.companeros
      ..clear()
      ..addAll([
        for (final f in m.mundo)
          if (f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) == 'WOW' && f.age <= 30) f.name,
      ].take(3));
    final List<Fighter> suyos = m.equipo;
    m.agendaDelEstablo = [
      PeleaDelEstablo(
          peleador: suyos[0].name,
          rival: m.mundo.firstWhere((f) => ligaDeEtiqueta(f.leagueTag) == 'WOW' && !m.esCompanero(f.name)).name,
          liga: 'WOW', ano: m.year, mes: m.month, semana: m.week + 3, bolsa: 2400),
    ];
    m.hacerPruebasDeAcceso(rng: Random(3));
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('botonMovil')));
    await _esperar(t, 12);
    await _foto(t, 'oficio_3_movil_entrenador');
    // Entrenando no hay Esquina ni Personal: solo tu representante.
    expect(find.byKey(const Key('equipo_esquina')), findsNothing);
    expect(find.byKey(const Key('app-imagen')), findsNothing);
    for (int i = 0; i < 3 && find.byKey(const Key('app-video')).evaluate().isEmpty; i++) {
      await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
      await _esperar(t);
    }
    await t.tap(find.byKey(const Key('app-video')));
    await _esperar(t);
    await _foto(t, 'oficio_4_video');
    final int antes = m.money;
    await t.tap(find.byKey(Key('estudiar-${suyos[0].name}')));
    await t.pump(const Duration(milliseconds: 300));
    expect(m.rivalesEstudiados, contains(suyos[0].name));
    expect(m.money, lessThan(antes));
    await _atras(t);
    await _esperar(t);
    await _app(t, 'tuGimnasio', 'oficio_5_tu_negocio', baja: 'curso-cutman');

    // El establo, por capítulos plegables.
    await _atras(t);
    await _esperar(t, 10);
    await t.tap(find.text('ESTABLO').last);
    await _esperar(t, 4);
    final lista = find.descendant(of: find.byKey(const Key('listaEstablo')), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.byKey(const Key('seccion-establo-carrera')), 250, scrollable: lista);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'oficio_6_establo_secciones');
    // El vestuario, el cuerpo técnico y las normas, en la pestaña Gimnasio.
    expect(find.byKey(const Key('panelVestuario')), findsNothing);
    await t.tap(find.text('GIMNASIO').last);
    await _esperar(t, 4);
    expect(find.byKey(const Key('gimnasioDelEntrenador')), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const Key('panelVestuario')), 250,
        scrollable: find.descendant(of: find.byKey(const Key('gimnasioDelEntrenador')), matching: find.byType(Scrollable)).first);
    expect(find.byKey(const Key('panelVestuario')), findsOneWidget);
    await _foto(t, 'oficio_6b_gimnasio_del_entrenador');
  });

  testWidgets('negocios: el móvil de la promotora y la agencia', (t) async {
    final m = _mgr()..isRetired = true;
    m.empezarComoPromotor();
    m.empezarComoManager();
    final v = m.segundaVida!;
    v.promotora!.prestigio = 60;
    m.rivalDelMes = 'XYZ';
    m.paisDelRival = v.promotora!.paisDeCasa;
    final Fighter cliente = m.mundo.firstWhere((f) => f.rank >= 1 && f.rank <= 5 && ligaDeEtiqueta(f.leagueTag) == 'WOW');
    v.agencia!.representados[cliente.name] = Representado(desde: mesAbsoluto(m.year, m.month));
    m.pujas[cliente.name] = [const PujaPorCliente('UFA', 12000), const PujaPorCliente('PFC', 9000)];
    m.exhibiciones.add(Exhibicion(cliente.name, 18000, mesAbsoluto(m.year, m.month)));
    await _montar(t, DespuesScreen(manager: m));
    await _foto(t, 'oficio_7_negocios_resumen');
    await t.tap(find.byKey(const Key('movilDeNegocios')));
    await _esperar(t, 12);
    await _foto(t, 'oficio_8_movil_negocios');
    for (final id in ['diario', 'cuentas', 'despacho', 'contactos', 'rol-promotora', 'rol-agencia']) {
      expect(find.byKey(Key('app-$id')), findsOneWidget, reason: id);
    }
    expect(find.byKey(const Key('app-ajustes')), findsNothing, reason: 'los ajustes, en la barra de arriba');
    await _app(t, 'despacho', 'oficio_9_despacho', baja: 'gala');
    await _app(t, 'contactos', 'oficio_10_contactos', baja: 'asesorFiscal');
    await _app(t, 'cuentas', 'oficio_11_cuentas');
    await _app(t, 'diario', 'oficio_12_diario');
    // Del móvil a otro oficio.
    await t.tap(find.byKey(const Key('app-rol-agencia')));
    await _esperar(t);
    await t.tap(find.byKey(const Key('ir-agencia')));
    await _esperar(t, 10);
    expect(find.byKey(const Key('listaAgencia')), findsOneWidget);
    await _foto(t, 'oficio_13_agencia_desde_el_movil');
    // La Oficina, por capítulos.
    await t.tap(find.byKey(const Key('pagina-Oficina')));
    await _esperar(t, 4);
    await _foto(t, 'oficio_14_oficina_secciones');
  });
}
