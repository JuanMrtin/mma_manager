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
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/economia.dart';
import 'package:mma_manager/tu_gente.dart';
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

/// Lo de la pelea firmada vive en el centro de prepelea: se abre desde el
/// campamento y, si se pide, se va a una de sus pestañas.
Future<void> _desplegarCamp(WidgetTester t, {String? pestana}) async {
  final f = find.byKey(const Key('detallesDelCamp'));
  await _alCentro(t, f);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(f);
  for (int i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
  if (pestana != null) {
    await t.tap(find.byKey(Key('prepelea_$pestana')));
    await t.pump(const Duration(milliseconds: 300));
  }
}

/// Cierra el centro de prepelea.
Future<void> _cerrarPrepelea(WidgetTester t) async {
  await t.tap(find.byKey(const Key('cerrarPrepelea')));
  for (int i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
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
    Directory('build/capturas').createSync(recursive: true);
    File('build/capturas/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// «Tu carrera», desde la ficha, en la página que se pida.
Future<void> _carrera(WidgetTester t, [String? pagina]) async {
  await _pestana(t, 'PELEADOR');
  final entrada = find.byKey(const Key('entradaCarrera'));
  await t.scrollUntilVisible(entrada, 300, scrollable: find.byType(Scrollable).last);
  await Scrollable.ensureVisible(t.element(entrada), alignment: 0.5);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(entrada);
  for (int i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  if (pagina != null) {
    await t.tap(find.byKey(Key('carrera_$pagina')));
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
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

  testWidgets('suspensión hasta alta, con las pruebas neurológicas', (t) async {
    final m = _mgr();
    m.suspensionMedica = 88;
    m.suspensionHastaAlta = true;
    m.motivoSuspension = 'KO';
    await _montar(t, m);
    expect(find.textContaining('PRUEBAS NEUROLÓGICAS'), findsWidgets);
    await _foto(t, 'realismo_1_suspension');
  });

  testWidgets('oferta en altura, con días de aviso y contra un compañero', (t) async {
    final m = _mgr();
    final Fighter companero = m.equipo.first;
    m.currentOffer = FightOffer(companero, m.week + 6, m.month, m.year, 60000,
        sede: const Sede('Ciudad de México', 'México', -6, 2240), pocoAviso: true);
    await _montar(t, m);
    expect(find.textContaining('Ciudad de México'), findsWidgets);
    expect(find.textContaining('entrena contigo'), findsOneWidget);
    await _foto(t, 'realismo_2_oferta');
  });

  testWidgets('campamento con el viaje por decidir', (t) async {
    final m = _mgr();
    m.scheduledFight = ScheduledFight(_f('Rival Lejano', rank: 4), m.week + 5, m.month, m.year, 60000,
        sede: const Sede('Las Vegas', 'EE.UU.', -8));
    await _montar(t, m);
    expect(find.textContaining('El viaje a Las Vegas'), findsOneWidget);
    await _foto(t, 'realismo_3_viaje');
    await _alCentro(t, find.text('LLEGAR JUSTO'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('LLEGAR JUSTO'));
    await t.pump(const Duration(milliseconds: 300));
    expect(m.scheduledFight!.llegadaPronto, isFalse);
  });

  testWidgets('la ficha con dudas', (t) async {
    final m = _mgr();
    m.currentFighter.dudas = 42;
    await _montar(t, m);
    await _pestana(t, 'PELEADOR');
    // La cabeza está en el centro de desarrollo, en Cuerpo.
    await t.tap(find.byKey(const Key('entradaDesarrollo')));
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    await t.tap(find.byKey(const Key('desarrollo_cuerpo')));
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.textContaining('Con dudas'), findsOneWidget);
    await _foto(t, 'realismo_4_ficha');
  });

  testWidgets('el gimnasio con tus compañeros', (t) async {
    final m = _mgr(liga: 'AFL');
    m.scheduledFight = ScheduledFight(_f('Rival', rank: 4), m.week + 12, m.month, m.year, 900);
    await _montar(t, m);
    await _pestana(t, 'GIMNASIO');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -900));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'realismo_5_gimnasio');
    expect(m.equipo, isNotEmpty);
  });

  testWidgets('elegir rival entre tres', (t) async {
    final m = _mgr();
    final List<Fighter> r = m.getLeagueRanking(m.currentLeague!).where((x) => x.weightClass == m.currentFighter.weightClass && x.rank >= 2).take(3).toList();
    m.currentOffer = FightOffer(r[0], m.week + 6, m.month, m.year, 60000, etiqueta: 'Su propuesta', otras: [
      FightOffer(r[1], m.week + 6, m.month, m.year, 60000, etiqueta: 'El salto'),
      FightOffer(r[2], m.week + 6, m.month, m.year, 78000, etiqueta: 'La bolsa'),
    ]);
    await _montar(t, m);
    expect(find.text('EL SALTO'), findsOneWidget);
    await _foto(t, 'realismo_6_elegir');
    await t.tap(find.text('LA BOLSA'));
    await t.pump(const Duration(milliseconds: 300));
    expect(m.currentOffer!.etiqueta, 'La bolsa');
  });

  testWidgets('superpelea y torneo en Inicio', (t) async {
    final m = _mgr();
    final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((x) => x.rank == 1);
    m.currentOffer = FightOffer(rival, m.week + 6, m.month, m.year, 400000)
      ..superpelea = true
      ..rivalLiga = 'PFC';
    final ocho = ['Maximiliano Fernández de la Vega', ...m.getLeagueRanking(m.currentLeague!).where((x) => x.weightClass == m.currentFighter.weightClass && x.rank >= 1).take(7).map((x) => x.name)];
    m.granPrix = GrandPrix(liga: 'PFC', peso: m.currentFighter.weightClass, ano: m.year, cuadro: sembrar(ocho));
    await _montar(t, m);
    expect(find.textContaining('SUPERPELEA'), findsWidgets);
    await _foto(t, 'realismo_7_superpelea');
  });

  testWidgets('estadísticas de una pelea y de la carrera', (t) async {
    final m = _mgr();
    const s = EstadisticasPelea(
      golpes: 48, golpesLanzados: 101, derribos: 2, derribosIntentados: 5, caidas: 1, sumisiones: 1,
      controlSeg: 180, golpesRival: 31, golpesLanzadosRival: 88, derribosRival: 0,
      derribosIntentadosRival: 3, caidasRival: 0, sumisionesRival: 0, controlSegRival: 0,
    );
    m.currentFighter.history.insert(0, FightRecord(opponentName: 'Rival Fuerte', result: 'W', method: 'DEC', round: 3, leagueName: 'UFA', ano: 2026, mes: 3, stats: s, segundos: 900));
    await _montar(t, m);
    await _carrera(t);
    await t.scrollUntilVisible(find.textContaining('con estadísticas oficiales'), 300,
        scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('con estadísticas oficiales'), findsOneWidget);
    await _foto(t, 'realismo_8_carrera');
    await t.scrollUntilVisible(find.text('Rival Fuerte'), -300, scrollable: find.byType(Scrollable).last);
    await Scrollable.ensureVisible(t.element(find.text('Rival Fuerte')), alignment: 0.5);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('Rival Fuerte'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('GOLPES SIGNIFICATIVOS'), findsOneWidget);
    await _foto(t, 'realismo_9_pelea');
  });

  testWidgets('la retirada, con la llamada', (t) async {
    final m = _mgr();
    m.currentFighter.age = 34;
    m.retire('Se retira', voluntaria: true);
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: RepaintBoundary(key: _marco, child: RetirementScreen(resumen: m.buildCareerSummary(), manager: m)),
    ));
    await t.pump(const Duration(milliseconds: 800));
    await t.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('ESPERAR UNA LLAMADA'), findsOneWidget);
    await _foto(t, 'realismo_10_retirada');
  });

  testWidgets('la noche de boxeo', (t) async {
    final m = _mgr();
    final r = simularBoxeo(m.currentFighter, kBoxeadores[0], Random(3));
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: RepaintBoundary(
          key: _marco,
          child: PantallaBoxeo(
              resultado: r,
              rival: Fighter(name: 'Royce Abernathy', nickname: 'Silk', age: 30, weightClass: m.currentFighter.weightClass,
                  striking: 92, grappling: 20, submissions: 10, takedownDefense: 30, power: 78, cardio: 90, chin: 84,
                  discipline: 85, injuryProneness: 75, fightIq: 92, charisma: 70)
                ..wins = 41,
              yo: m.currentFighter,
              aviso: 'Royce Abernathy gana por decisión unánime. Cobras \$4.1M.')),
    ));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('NOCHE DE BOXEO'), findsOneWidget);
    await _foto(t, 'realismo_11_boxeo');
  });

  testWidgets('la puja entre promotoras', (t) async {
    final m = _mgr(liga: 'AFL');
    m.currentLeague = null;
    m.fightsLeftOnContract = 0;
    final pfc = availableLeagues.firstWhere((l) => l.acronym == 'PFC');
    final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final oni = availableLeagues.firstWhere((l) => l.acronym == 'ONI');
    m.currentLeagueOffer = LeagueOffer(pfc, 3, 40000, otras: [LeagueOffer(ufa, 2, 52000), LeagueOffer(oni, 3, 38000)]);
    await _montar(t, m);
    expect(find.textContaining('También pujan'), findsOneWidget);
    await _foto(t, 'tanda3_1_puja');
  });

  testWidgets('el plan de pelea en el campamento', (t) async {
    final m = _mgr(liga: 'ONI');
    m.scheduledFight = ScheduledFight(_f('Rival Plan', rank: 4), m.week + 10, m.month, m.year, 60000);
    await _montar(t, m);
    await _desplegarCamp(t, pestana: 'preparacion');
    expect(find.textContaining('Sin plan de pelea'), findsOneWidget);
    await _foto(t, 'tanda3_2_campamento');
    await _alCentro(t, find.textContaining('Sin plan de pelea'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.textContaining('Sin plan de pelea'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Llevarle al suelo'), findsOneWidget);
  });

  testWidgets('entrenando, la guía se abre sola la primera vez', (t) async {
    final m = _mgr();
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(1)).first);
    expect(m.guiaEntrenadorVista, isFalse);
    await _montar(t, m, guiaVista: false);
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('ERES EL ENTRENADOR'), findsWidgets);
    expect(m.guiaEntrenadorVista, isTrue, reason: 'solo la primera vez');
    await _foto(t, 'guia_entrenador');
  });

  testWidgets('elegir pupilo y la ficha de entrenador', (t) async {
    final m = _mgr(liga: 'AFL');
    m.currentFighter.age = 36;
    m.retire('Se retira', voluntaria: true);
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: RepaintBoundary(key: _marco, child: ElegirPupiloScreen(manager: m)),
    ));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('SER ENTRENADOR'), findsOneWidget);
    await _foto(t, 'tanda3_3_pupilo');
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(1)).first);
    m.nacional = CampeonatoNacional(ano: m.year, pais: 'España', peso: m.currentFighter.weightClass,
        rivalSemifinal: 'X', otroA: 'Y', otroB: 'Z');
    await _montar(t, m);
    await _foto(t, 'tanda3_4_inicio_entrenador');
    // Entrenando, la segunda pestaña es el establo: tú arriba y tus peleadores.
    m.entrenador!.victorias = 12;
    await _pestana(t, 'ESTABLO');
    expect(find.byKey(const Key('tarjetaDelEntrenador')), findsOneWidget);
    expect(find.text('PUPILO PRINCIPAL'), findsOneWidget);
    expect(find.textContaining(RegExp('por aprender', caseSensitive: false)), findsWidgets);
    await _foto(t, 'tanda3_6_app_equipo');
    // Su ficha completa, en su página.
    await t.tap(find.byKey(Key('establo-${m.currentFighter.name}')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.textContaining('Le entrenas tú'), findsOneWidget);
    await _foto(t, 'tanda3_5_ficha_entrenador');
  });

  // Aviso del jugador: "en el modo entrenador parece que tú eres el peleador;
  // puedes coger varios peleadores y lo ves desde tu perspectiva".
  testWidgets('el establo: el día de pelea, la agenda, la pestaña y el selector de rol', (t) async {
    final m = _mgr(liga: 'AFL');
    m.currentFighter.age = 36;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(1)).first);
    m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    m.entrenador!.victorias = 30;
    m.companeros
      ..clear()
      ..addAll([
        for (final f in m.mundo)
          if (f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) == 'WOW' && f.age <= 30) f.name,
      ].take(3));
    final List<Fighter> suyos = m.equipo;
    final Fighter rivalDeHoy = m.mundo.firstWhere((f) =>
        f.weightClass == suyos[0].weightClass && ligaDeEtiqueta(f.leagueTag) == 'WOW' && !m.esCompanero(f.name));
    m.agendaDelEstablo = [
      PeleaDelEstablo(peleador: suyos[0].name, rival: rivalDeHoy.name, liga: 'WOW',
          ano: m.year, mes: m.month, semana: m.week, bolsa: 2400),
      PeleaDelEstablo(
          peleador: suyos[1].name,
          rival: m.mundo
              .firstWhere((f) =>
                  f.weightClass == suyos[1].weightClass &&
                  ligaDeEtiqueta(f.leagueTag) == 'WOW' &&
                  !m.esCompanero(f.name) &&
                  f.name != rivalDeHoy.name)
              .name,
          liga: 'WOW',
          ano: m.year, mes: m.month + 1 > 12 ? 1 : m.month + 1, semana: 5, titulo: true, bolsa: 4800),
    ];
    m.empezarComoPromotor();
    // Un gimnasio con vida: uno cansado, uno lesionado, y el parte.
    m.estadoEnElGimnasio(suyos[1].name).fatiga = 58;
    m.estadoEnElGimnasio(suyos[2].name)
      ..baja = 6
      ..animo = 40;
    m.ponerEnfoque(suyos[0].name, Enfoque.descanso);
    m.parteDelGimnasio = [
      '${suyos[0].name} mejora: +1 de golpeo.',
      '${suyos[2].name} se lesiona entrenando: 12 días de baja. Iba sobrecargado.',
      '${suyos[1].name} mejora: +1 de lucha.',
    ];
    await _montar(t, m);
    expect(find.byKey(Key('hoyEstablo-${suyos[0].name}')), findsOneWidget);
    expect(find.byKey(const Key('cabeceraDelEntrenador')), findsOneWidget);
    await _foto(t, 'establo_1_dia_de_pelea');
    final lista = find.byType(Scrollable).first;
    await t.scrollUntilVisible(find.byKey(const Key('gimnasioDeLaSemana')), 300, scrollable: lista);
    await t.drag(lista, const Offset(0, -120));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'establo_1b_gimnasio');
    // Cambiar lo que entrena alguien es un toque.
    final chip = find.byKey(Key('enfoque-${suyos[1].name}-sumisiones'));
    await _alCentro(t, chip);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(chip);
    await t.pump(const Duration(milliseconds: 300));
    expect(m.estadoEnElGimnasio(suyos[1].name).enfoque, Enfoque.sumisiones);
    await _foto(t, 'establo_1c_gimnasio_abajo');
    // El detalle: dos técnicas a mano.
    final detalle = find.byKey(Key('detalle-${suyos[1].name}'));
    await _alCentro(t, detalle);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(detalle);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('detalleDeEntreno')), findsOneWidget);
    await t.tap(find.byKey(const Key('tecnica-jab')));
    await t.pump(const Duration(milliseconds: 200));
    await _foto(t, 'establo_1e_detalle');
    final listo = find.byKey(const Key('detalleListo'));
    await t.scrollUntilVisible(listo, 200,
        scrollable: find.descendant(of: find.byKey(const Key('detalleDeEntreno')), matching: find.byType(Scrollable)).first);
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(listo);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(m.tieneDetalle(suyos[1].name), isTrue);
    expect(m.objetivosDeEntreno(suyos[1].name), contains('jab'));
    await _foto(t, 'establo_1f_con_detalle');
    await t.scrollUntilVisible(find.byKey(const Key('parteDelGimnasio')), 300, scrollable: lista);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'establo_1d_parte');
    await t.scrollUntilVisible(find.byKey(const Key('agendaDelEstablo')), 300,
        scrollable: find.byType(Scrollable).first);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'establo_2_agenda');

    await _pestana(t, 'ESTABLO');
    await _foto(t, 'establo_3_pestana');
    for (final f in suyos) {
      await t.scrollUntilVisible(find.byKey(Key('establo-${f.name}')), 200, scrollable: _listaEstablo);
    }
    await _foto(t, 'establo_3a_secciones');
    // Tu gimnasio: vestuario, cuerpo técnico y normas, en la pestaña Gimnasio.
    await _pestana(t, 'GIMNASIO');
    final Finder gym =
        find.descendant(of: find.byKey(const Key('gimnasioDelEntrenador')), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.byKey(const Key('especialista-golpeo')), 250, scrollable: gym);
    await _alCentro(t, find.byKey(const Key('especialista-golpeo')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('especialista-golpeo')));
    await t.pump(const Duration(milliseconds: 300));
    expect(m.especialistas, contains(Especialista.golpeo));
    await t.drag(gym, const Offset(0, 3000));
    await t.pump(const Duration(milliseconds: 300));
    for (final (k, foto) in [
      ('panelVestuario', 'establo_3b_vestuario'),
      ('panelCuerpoTecnico', 'establo_3c_cuerpo_tecnico'),
      ('panelNormas', 'establo_3d_normas'),
    ]) {
      await t.scrollUntilVisible(find.byKey(Key(k)), 250, scrollable: gym);
      await t.pump(const Duration(milliseconds: 300));
      await _foto(t, foto);
    }
    await t.tap(find.byKey(const Key('normas-estricto')));
    await t.pump(const Duration(milliseconds: 300));
    // El aviso de arriba se va solo.
    await t.pump(const Duration(seconds: 5));
    expect(m.normasDelGimnasio, NormasDelGimnasio.estricto);
    await t.scrollUntilVisible(find.byKey(const Key('sparringDeEquipo')), -250, scrollable: gym);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('sparringDeEquipo')));
    await t.pump(const Duration(milliseconds: 300));
    expect(m.haySparringDeEquipo, isTrue);
    await _pestana(t, 'ESTABLO');
    await t.drag(_listaEstablo, const Offset(0, 3000));
    await t.pump(const Duration(milliseconds: 300));
    ScaffoldMessenger.of(t.element(find.byKey(const Key('listaEstablo')))).clearSnackBars();
    await t.scrollUntilVisible(find.byKey(Key('establo-${suyos[1].name}')), -250, scrollable: _listaEstablo);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(Key('establo-${suyos[1].name}')));
    for (int i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('fichaDelEstablo')), findsOneWidget);
    await _foto(t, 'establo_4_ficha');
    // Su preparación: el plan contra el rival.
    final ficha = find.descendant(of: find.byKey(const Key('fichaDelEstablo')), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.byKey(const Key('pedirQueCancelen')), 150, scrollable: ficha);
    await t.pump(const Duration(milliseconds: 200));
    await _foto(t, 'establo_4b_preparacion');
    Navigator.of(t.element(find.byKey(const Key('fichaDelEstablo')))).pop();
    await t.pump(const Duration(milliseconds: 400));

    // El selector de rol: del gimnasio a la promotora, y vuelta.
    await t.pump(const Duration(seconds: 5)); // que se vaya el aviso de arriba
    await t.tap(find.byKey(const Key('selectorDeRol')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('rol-gimnasio')), findsOneWidget);
    expect(find.byKey(const Key('rol-promotora')), findsOneWidget);
    await _foto(t, 'establo_5_selector');
    await t.tap(find.byKey(const Key('rol-promotora')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byType(DespuesScreen), findsOneWidget);
    expect(find.byKey(const Key('listaPromotora')), findsOneWidget);
    await _foto(t, 'establo_6_promotora_desde_el_gimnasio');
    await t.tap(find.byKey(const Key('selectorDeRol')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    await t.tap(find.byKey(const Key('rol-gimnasio')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byType(DespuesScreen), findsNothing);

    // Vas a su esquina: la pelea se juega en la pantalla de combate.
    await _pestana(t, 'INICIO');
    final boton = find.byKey(Key('irALaEsquina-${suyos[0].name}'));
    await _alCentro(t, boton);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(boton);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byType(FightScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('la Agenda enseña lo que tiene fecha, en tres idiomas', (t) async {
    final m = _mgr();
    addTearDown(() => setLang('es'));
    m.objetivos = [Objetivo(TipoObjetivo.victorias, 2)];
    m.bolsillo.deudas.add(Deuda(Acreedor.banco, 5000, 1000, desde: m.mesDeHoy - 2));
    m.consecuencias
      ..pagos.add(PagoAlMes('Pensión', -800, 3))
      ..pausa = Pausa('Un rodaje', m.currentAbsWeek + 4);
    for (final lang in ['en', 'pt', 'es']) {
      setLang(lang);
      await t.pumpWidget(const SizedBox());
      await _montar(t, m);
      await _alCentro(t, find.byKey(const Key('objetivosDelAno')));
      await t.tap(find.byKey(const Key('objetivosDelAno')));
      for (int i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      final Finder panel = find.byIcon(Icons.event_note);
      await t.scrollUntilVisible(panel, 200, scrollable: find.byType(Scrollable).last);
      await t.pump(const Duration(milliseconds: 300));
      expect(panel, findsOneWidget);
      expect(t.takeException(), isNull, reason: lang);
      if (lang == 'es') {
        expect(find.textContaining('Última cuota'), findsWidgets);
        await _foto(t, 'agenda_con_fecha');
      }
    }
  });

  testWidgets('objetivos del año y deberes en Inicio y en la Agenda', (t) async {
    final m = _mgr();
    m.objetivos = [
      Objetivo(TipoObjetivo.top, 5)..cumplido = true,
      Objetivo(TipoObjetivo.victorias, 2),
      Objetivo(TipoObjetivo.seguidores, 125000),
    ];
    m.ponerDeberes(resultado: 'L', metodo: 'DEC',
        stats: const EstadisticasPelea(golpes: 30, golpesLanzados: 70, derribos: 0, derribosIntentados: 0,
            caidas: 0, sumisiones: 0, controlSeg: 0, golpesRival: 30, golpesLanzadosRival: 70, derribosRival: 4,
            derribosIntentadosRival: 6, caidasRival: 0, sumisionesRival: 0, controlSegRival: 200));
    m.deberes!.sesiones = 1;
    await _montar(t, m);
    expect(find.textContaining('Objetivos de ${m.year}'), findsOneWidget);
    expect(find.textContaining('Deberes:'), findsOneWidget);
    await _alCentro(t, find.textContaining('Objetivos de ${m.year}'));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda4_1_inicio_objetivos');
    await t.tap(find.textContaining('Objetivos de ${m.year}'));
    for (int i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    final dynamic err = t.takeException();
    expect(err, isNull, reason: 'Agenda: $err');
    // La Agenda abre con el calendario: los objetivos y los deberes, debajo.
    await t.scrollUntilVisible(find.textContaining('Entra en el top 5'), 250, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Entra en el top 5'), findsOneWidget);
    await t.scrollUntilVisible(find.textContaining('Sprawl'), 250, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Sprawl'), findsWidgets);
    await _foto(t, 'tanda4_2_agenda');
    // Y en el gimnasio, marcadas las habilidades de los deberes.
    await t.pumpWidget(const SizedBox());
    await _montar(t, m);
    await _pestana(t, 'GIMNASIO');
    expect(find.byIcon(Icons.menu_book), findsNWidgets(2));
    await _alCentro(t, find.byIcon(Icons.menu_book).first);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda4_5_gimnasio_deberes');
  });

  // Aviso del jugador: "sale que la pelea es en un evento de la UFA; que sea
  // de su marca de boxeo. Y que se simule igual que la de MMA, con reglas de
  // boxeo".
  testWidgets('la noche de boxeo: en el inicio, UFA Boxing; en la pelea, sin derribos', (t) async {
    final m = _mgr();
    m.scheduledFight = ScheduledFight(_f('Royce Abernathy', rank: 99), m.week + 10, m.month, m.year, 5000000)
      ..boxeo = true;
    await _montar(t, m);
    expect(find.textContaining(RegExp('UFA Boxing', caseSensitive: false)), findsWidgets);
    expect(find.textContaining(RegExp('Preliminares', caseSensitive: false)), findsNothing);
    await _foto(t, 'realismo_11b_boxeo_inicio');

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: RepaintBoundary(
        key: _marco,
        child: FightScreen(
          playerFighter: _f('Maximiliano Fernández de la Vega'),
          opponentFighter: _f('Royce Abernathy'),
          cartel: 'UFA Boxing 6  ·  Boxeo, a 12 asaltos',
          asaltos: 12,
          boxeo: true,
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('QUE SUENE LA CAMPANA'));
    await t.pump(const Duration(milliseconds: 300));
    // Se mira antes de jugar el minuto: a veces la pelea acaba en el primero y
    // ya no hay mandos que mirar.
    expect(find.text('DERRIBO'), findsNothing);
    expect(find.text('PRESIÓN'), findsOneWidget);
    expect(find.text('de 12'), findsOneWidget);
    final boton = find.text('AVANZAR');
    if (boton.evaluate().isNotEmpty) {
      await t.tap(boton, warnIfMissed: false);
      await t.pump(const Duration(seconds: 2));
    }
    expect(find.text('DERRIBO'), findsNothing);
    await _foto(t, 'realismo_11c_boxeo_pelea');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('el descanso entre asaltos, entrenando', (t) async {
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    // Una de cada nueve acaba antes del primer descanso (un nocaut es un
    // nocaut): se prueba las veces que haga falta, con el azar sembrado.
    sembrarAzar(11);
    addTearDown(() => sembrarAzar(null));
    bool visto = false;
    final List<String> queHubo = [];
    for (int intento = 0; intento < 12 && !visto; intento++) {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: RepaintBoundary(
          key: _marco,
          child: FightScreen(
            playerFighter: _f('Maximiliano Fernández de la Vega'),
            opponentFighter: _f('Rival Tester'),
            cornerman: availableCorners[2],
            obediencia: 0.8,
            entrenador: 'Paco Entrenador',
          ),
        ),
      ));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('QUE SUENE LA CAMPANA'));
      await t.pump(const Duration(milliseconds: 300));
      for (int i = 0; i < 5; i++) {
        final boton = find.text('AVANZAR');
        if (boton.evaluate().isEmpty) break;
        await t.tap(boton, warnIfMissed: false);
        await t.pump(const Duration(seconds: 2));
      }
      visto = find.textContaining('¿QUÉ LE DICES?').evaluate().isNotEmpty;
      if (!visto) {
        queHubo.add(find.textContaining('COMBATE TERMINADO').evaluate().isNotEmpty ? 'terminada' : 'sin botón ni descanso');
      }
    }
    expect(visto, isTrue, reason: 'tras el primer asalto llega el descanso: $queHubo');
    await _foto(t, 'tanda4_3_descanso');
    await t.tap(find.text('AJUSTE'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('¿QUÉ LE DICES?'), findsNothing);
    expect(find.textContaining('Paco Entrenador: «'), findsWidgets);
    await _foto(t, 'tanda4_4_tras_el_consejo');
  });

  testWidgets('tanda 5: llegada, apadrinar, récords, leyenda y ahijado', (t) async {
    final m = _mgr(liga: 'AFL');
    m.currentFighter.age = 31;
    final Fighter chaval = m.mundo.firstWhere((f) => f.age <= 22);
    m.companeros.add(chaval.name);
    m.fatigue = 44;
    m.scheduledFight = ScheduledFight(_f('Rival', rank: 4), m.week + 4, m.month, m.year, 900);
    await _montar(t, m);
    expect(find.textContaining('llegarías cargado'), findsOneWidget);
    await _desplegarCamp(t, pestana: 'preparacion');
    // El titular del medidor y su franja encendida.
    expect(find.text('CARGADO'), findsNWidgets(2));
    await _foto(t, 'tanda5_1_llegada');
    await _cerrarPrepelea(t);

    expect(m.candidatosAAhijadoAhora, isNotEmpty);
    await _pestana(t, 'GIMNASIO');
    // Puede haber más de una promesa a la vista.
    for (int i = 0; i < 25 && find.text('APADRINAR').evaluate().isEmpty; i++) {
      await t.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await t.pump(const Duration(milliseconds: 100));
    }
    await _alCentro(t, find.text('APADRINAR').first);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda5_2_apadrinar');
    await t.tap(find.text('APADRINAR').first);
    await t.pump(const Duration(milliseconds: 400));
    expect(m.ahijado, isNotNull);
    expect(find.text('TU AHIJADO'), findsOneWidget);

    await _pestana(t, 'RANKING');
    await t.tap(find.textContaining(RegExp('Récords de', caseSensitive: false)));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('MÁS VICTORIAS'), findsOneWidget);
    await _foto(t, 'tanda5_3_records');

    // La leyenda que pasa por el gimnasio.
    await t.pumpWidget(const SizedBox());
    m.leyendaDeVisita(LeyendaRetirada('Leyenda Inventada', '30-4-0', 39, m.year - 1, 'AFL', true));
    await _montar(t, m);
    expect(find.textContaining(RegExp('pasa por el gimnasio', caseSensitive: false)), findsWidgets);
    await _foto(t, 'tanda5_4_leyenda');

    // Al retirarse, el ahijado es el primero que quiere que le entrenes.
    m.pendingEvent = null;
    m.retire('Se retira', voluntaria: true);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
      home: ElegirPupiloScreen(manager: m),
    ));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('TU AHIJADO'), findsOneWidget);
    await _foto(t, 'tanda5_5_ahijado_pupilo');
  });

  testWidgets('tanda 6: el informe del rival', (t) async {
    final m = _mgr();
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    // Un rival del mundo con historial de verdad.
    final Fighter rival = m.mundo.where((f) => f.wins >= 10 && f.kos >= 5).first;
    rival.history = [
      for (final (res, met, asl) in [
        ('W', 'KO/TKO', 1), ('W', 'KO/TKO', 2), ('W', 'DEC', 3), ('L', 'SUB', 2), ('W', 'KO/TKO', 1),
        ('L', 'KO/TKO', 3), ('W', 'DEC', 3),
      ])
        FightRecord(opponentName: 'X', result: res, method: met, round: asl, leagueName: 'UFA'),
    ];
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
      home: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(rival.name.toUpperCase(), style: AppTheme.display(size: 20)),
              const SizedBox(height: 14),
              TaleOfTheTape(tu: m.currentFighter, rival: rival),
              const SizedBox(height: 18),
              InformeRival(
                rival: rival,
                yo: m.currentFighter,
                esquina: '${m.entrenadorDelRival(rival).nombre}, ${m.entrenadorDelRival(rival).gimnasio}',
              ),
            ]),
          ),
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('INFORME DEL RIVAL'), findsOneWidget);
    await _alCentro(t, find.text('INFORME DEL RIVAL'));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda6_1_informe');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda6_2_informe_abajo');
  });

  testWidgets('tanda 6: el tirón en la ficha', (t) async {
    final m = _mgr();
    m.tiron = 64;
    m.currentFighter.history.insertAll(0, [
      FightRecord(opponentName: 'Uno', result: 'W', method: 'KO/TKO', round: 1, leagueName: 'UFA', ano: m.year, mes: 2)
        ..nota = 9.1,
      FightRecord(opponentName: 'Dos', result: 'W', method: 'DEC', round: 3, leagueName: 'UFA', ano: m.year - 1, mes: 9)
        ..nota = 6.7,
    ]);
    await _montar(t, m);
    await _carrera(t, 'publico');
    await t.scrollUntilVisible(find.text('TIENE PÚBLICO'), 300, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda6_3_tiron');
  });

  testWidgets('tanda 6: la nota tras una noche entera', (t) async {
    // Sembrado: la pelea sale siempre igual y llega hasta el resultado.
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
      ..striking = 50
      ..power = 50
      ..chin = 50
      ..cardio = 50
      ..grappling = 50
      ..takedownDefense = 50;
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
    for (int i = 0; i < 40 && find.text('AVANZAR').evaluate().isNotEmpty; i++) {
      await t.tap(find.text('AVANZAR'), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 250));
      await t.pump(const Duration(seconds: 2));
    }
    await toca('VER EL RESULTADO');
    await t.pump(const Duration(seconds: 1));
    if (find.text('VER LA TARJETA OFICIAL').evaluate().isNotEmpty) await toca('VER LA TARJETA OFICIAL');
    await t.pump(const Duration(seconds: 4));
    // El centro de pospelea: el resultado arriba y la nota más abajo, en el resumen.
    await t.scrollUntilVisible(find.text('NOTA DE LA ACTUACIÓN'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('NOTA DE LA ACTUACIÓN'), findsOneWidget);
    expect(m.currentFighter.history.first.nota, greaterThan(0));
    await _alCentro(t, find.text('NOTA DE LA ACTUACIÓN'));
    await t.drag(find.byType(Scrollable).last, const Offset(0, 260));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda6_4_nota');
    // La entrevista en la jaula, debajo de la nota.
    await t.scrollUntilVisible(find.byKey(const Key('entrevistaJaula')), 300, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda9_1_entrevista');
    await t.tap(find.textContaining(RegExp('Calentar al público', caseSensitive: false)));
    await t.pump(const Duration(milliseconds: 400));
    expect(m.rivalMotivado, isTrue);
    await _foto(t, 'tanda9_2_entrevista_dicha');
    // Los momentos clave, debajo.
    await t.scrollUntilVisible(find.text('MOMENTOS CLAVE'), 300, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda10_4_momentos');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }, timeout: const Timeout(Duration(minutes: 2)));

  Future<void> montarPantalla(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
      home: w,
    ));
    await t.pump(const Duration(milliseconds: 500));
  }

  Future<void> espera(WidgetTester t) async {
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
  }

  // Aviso del jugador: "mejor que no haya que desbloquearlos". Los cuatro modos
  // (peleador, entrenador, promotor, mánager) están desde el principio.
  testWidgets('tanda 7: el modo entrenador, sin candado, y los cuatro modos', (t) async {
    AppPrefs.modoEntrenador = false;
    await montarPantalla(t, const CharacterCreationScreen());
    expect(find.byKey(const Key('entrenadorBloqueado')), findsNothing);
    await t.scrollUntilVisible(find.byKey(const Key('modoManager')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('modoPromotor')), findsOneWidget);
    expect(find.byKey(const Key('modoManager')), findsOneWidget);
    await t.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda7_2_desbloqueado');
    await t.scrollUntilVisible(find.text('CARRERA DE ENTRENADOR'), 120, scrollable: find.byType(Scrollable).first);
    await _alCentro(t, find.text('CARRERA DE ENTRENADOR'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.text('CARRERA DE ENTRENADOR'));
    await espera(t);
    await t.enterText(find.byType(TextField).first, 'Javier Mendoza');
    await espera(t);
    await _foto(t, 'tanda7_3_quien_eres');
    await t.tap(find.byKey(const Key('botonEntrenador')));
    await espera(t);
    await _alCentro(t, find.text('EX CAMPEÓN'));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.text('EX CAMPEÓN'));
    await espera(t);
    await _foto(t, 'tanda7_4_pasado');
    await t.scrollUntilVisible(find.text('PREPARACIÓN FÍSICA'), 300, scrollable: find.byType(Scrollable).last);
    await t.tap(find.text('PREPARACIÓN FÍSICA'));
    await espera(t);
    await _foto(t, 'tanda7_5_especialidad');
    await t.tap(find.byKey(const Key('botonEntrenador')));
    await espera(t);
    await _foto(t, 'tanda7_6_dificultad');
    await t.tap(find.byKey(const Key('botonEntrenador')));
    await espera(t);
    expect(find.text('TU PRIMER PUPILO'), findsOneWidget);
    await _foto(t, 'tanda7_7_primer_pupilo');
    await t.scrollUntilVisible(find.text('VOLVER AL MENÚ'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('VOLVER AL MENÚ'), findsOneWidget);
  });

  testWidgets('tanda 7: el logro al hacerte entrenador por primera vez', (t) async {
    AppPrefs.modoEntrenador = false;
    addTearDown(() => AppPrefs.modoEntrenador = false);
    final m = _mgr(liga: 'AFL');
    m.currentFighter.age = 36;
    m.retire('Se retira', voluntaria: true);
    await montarPantalla(t, ElegirPupiloScreen(manager: m));
    await t.tap(find.byType(OctaCard).at(1));
    await espera(t);
    await t.tap(find.text('ENTRENARLE'));
    for (int i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.byKey(const Key('logroModoEntrenador')), findsOneWidget);
    expect(AppPrefs.modoEntrenador, isTrue);
    await _foto(t, 'tanda7_8_logro');
    await t.tap(find.text('ENTENDIDO'));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('tanda 7: el ojeo en la app Equipo', (t) async {
    final m = _mgr(liga: 'AFL');
    m.currentFighter.age = 36;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(1)).first);
    m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    m.money = 50000;
    m.viajeDeOjeo();
    await _montar(t, m);
    // Entrenando, lo del entrenador está en la pestaña del establo.
    await _pestana(t, 'ESTABLO');
    await _abrirSeccion(t, 'establo-fichar');
    await t.scrollUntilVisible(find.textContaining(RegExp('Próximo viaje', caseSensitive: false)), 300,
        scrollable: _listaEstablo);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda7_9_ojeo');
  });

  testWidgets('tanda 7: el vestuario antes de la campana', (t) async {
    await montarPantalla(
        t,
        FightScreen(
          playerFighter: _f('Maximiliano Fernández de la Vega'),
          opponentFighter: _f('Rival Tester'),
          cornerman: availableCorners[2],
          obediencia: 0.8,
          entrenador: 'Paco Entrenador',
        ));
    await t.tap(find.text('QUE SUENE LA CAMPANA'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('VESTUARIO'), findsOneWidget);
    await _foto(t, 'tanda7_10_vestuario');
    await t.tap(find.text('A POR ÉL'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('VESTUARIO'), findsNothing);
  });

  testWidgets('tanda 8: mensajes, tu historia y la cartelera', (t) async {
    final m = _mgr();
    m.tiron = 58;
    // Unas cuantas peleas para que haya de qué hablar.
    for (final (rival, gana, metodo) in [
      ('Primer Rival', true, 'KO/TKO'),
      ('Segundo Rival Con Nombre Largo', false, 'DEC'),
      ('Tercer Rival', true, 'SUB'),
    ]) {
      m.resolveProfessionalFight(
          opponent: _f(rival, rank: 99),
          playerWon: gana,
          isDraw: false,
          winMethod: metodo,
          round: 2,
          finalPurse: 1000,
          originalContractSize: 4,
          saludCabeza: 95);
      m.calificarPelea(resultado: gana ? 'W' : 'L', metodo: metodo, asalto: 2, maxAsaltos: 3, rival: rival);
    }
    m.scheduledFight = ScheduledFight(_f('Rival Del Cartel', rank: 8), m.week + 6, m.month, m.year, 60000,
        sede: const Sede('Las Vegas', 'EE.UU.', -8));
    m
      ..pendingEvent = null
      ..pendingSponsorOffer = null
      ..currentLeagueOffer = null
      ..fightsLeftOnContract = 3
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    m.pendingRenewalOffers.clear();
    await _montar(t, m);
    await _alCentro(t, find.byType(FightPoster).first);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda8_1_cartel');
    expect(find.textContaining(RegExp('UFA [0-9]+', caseSensitive: false)), findsWidgets);

    // Mensajes.
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    await t.tap(find.text('Mensajes').first);
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Mamá'), findsOneWidget);
    await _foto(t, 'tanda8_2_mensajes');
    await t.tap(find.text('Mamá'));
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    await _foto(t, 'tanda8_3_conversacion');

    // Tu historia.
    await t.pumpWidget(const SizedBox());
    await _montar(t, m);
    await _carrera(t, 'historia');
    expect(find.text('TU CARRERA'), findsOneWidget);
    await _foto(t, 'tanda8_4_historia');
  });

  testWidgets('tanda 9: la vida fuera de la jaula', (t) async {
    final m = _mgr();
    m.vida
      ..estado = EstadoSentimental.casado
      ..pareja = 'Laura'
      ..hijos = 1
      ..tension = 52
      ..confianza = 28
      ..bebeEnCamino = 3;
    await _montar(t, m);
    await _pestana(t, 'PELEADOR');
    await t.scrollUntilVisible(find.text('FUERA DE LA JAULA'), 300, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await Scrollable.ensureVisible(t.element(find.byKey(const Key('confianzaEnCasa'))), alignment: 0.5);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('No se fía de ti'), findsOneWidget);
    await _foto(t, 'tanda9_3_vida');

    // Un evento de la vida en Inicio: la boda.
    final m2 = _mgr();
    m2.vida
      ..estado = EstadoSentimental.pareja
      ..pareja = 'Laura'
      ..meses = 20;
    m2.pendingEvent = m2.siguienteEtapaDeLaVida();
    await t.pumpWidget(const SizedBox());
    await _montar(t, m2);
    expect(find.textContaining(RegExp('La boda', caseSensitive: false)), findsWidgets);
    await _foto(t, 'tanda9_4_boda');
  });

  testWidgets('tanda 10: campamento fuera y los expertos', (t) async {
    final m = _mgr();
    m.scheduledFight = ScheduledFight(_f('Rival Del Campamento', rank: 4), m.week + 12, m.month, m.year, 60000);
    await _montar(t, m);
    await _desplegarCamp(t, pestana: 'preparacion');
    await _foto(t, 'tanda10_1_inicio');
    await _alCentro(t, find.textContaining('Irse fuera'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.textContaining('Irse fuera'));
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('CAMPAMENTO FUERA'), findsOneWidget);
    await _foto(t, 'tanda10_2_destinos');
    await t.tap(find.text('TAILANDIA'));
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(m.campamentoFuera, DestinoDeCampamento.tailandia);
    expect(find.text('Tailandia'), findsWidgets);
    // El aviso de arriba tapa las pestañas hasta que se va.
    for (int i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 250));
    }
    await t.tap(find.byKey(const Key('prepelea_noche')));
    await t.pump(const Duration(milliseconds: 300));
    await t.scrollUntilVisible(find.byKey(const Key('expertosPrepelea')), 300,
        scrollable: find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda10_3_expertos');
  });

  testWidgets('tanda 11: la noche después, la pared y los duelos', (t) async {
    final m = _mgr();
    m.calificarPelea(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: 'Rival Tester');
    await _montar(t, m);
    expect(find.textContaining(RegExp('La noche después', caseSensitive: false)), findsWidgets);
    await _foto(t, 'tanda11_1_noche_despues');

    // La pared del gimnasio.
    m.pendingEvent = null;
    m.currentFighter.history.insert(
        0, FightRecord(opponentName: 'X', result: 'W', method: 'DEC', round: 5, leagueName: 'Ultimate Fighting Association', porTitulo: true));
    m.companeros.add(m.mundo.firstWhere((f) => f.rank == 0).name);
    await t.pumpWidget(const SizedBox());
    await _montar(t, m);
    await _pestana(t, 'GIMNASIO');
    await t.scrollUntilVisible(find.text('LA PARED DEL GIMNASIO'), 300, scrollable: find.byType(Scrollable).last);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda11_2_pared');

    // Los duelos, en modo entrenador.
    final m2 = _mgr(liga: 'AFL');
    m2.currentFighter.age = 36;
    m2.retire('Se retira', voluntaria: true);
    m2.empezarComoEntrenador(m2.candidatosAPupiloAhora(rng: Random(1)).first);
    m2.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    m2.duelosDeEntrenador = {
      'Víctor Salas': [2, 1],
      'Raúl Robles': [1, 0],
      'Kenji Arata': [0, 1],
    };
    await t.pumpWidget(const SizedBox());
    await _montar(t, m2);
    // Entrenando, lo del entrenador está en la pestaña del establo.
    await _pestana(t, 'ESTABLO');
    await _abrirSeccion(t, 'establo-carrera');
    await t.scrollUntilVisible(find.text('Víctor Salas'), 300, scrollable: _listaEstablo);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda11_3_duelos');
  });

  testWidgets('tanda 12: la gala benéfica y los seminarios', (t) async {
    final m = _mgr();
    m.pendingEvent = m.galaBenefica();
    await _montar(t, m);
    expect(find.textContaining(RegExp('gala benéfica', caseSensitive: false)), findsWidgets);
    await _foto(t, 'tanda12_1_gala');

    final m2 = _mgr(liga: 'AFL');
    m2.currentFighter.age = 36;
    m2.retire('Se retira', voluntaria: true);
    m2.empezarComoEntrenador(m2.candidatosAPupiloAhora(rng: Random(1)).first);
    m2.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    await t.pumpWidget(const SizedBox());
    await _montar(t, m2);
    // Entrenando, lo del entrenador está en la pestaña del establo.
    await _pestana(t, 'ESTABLO');
    await _abrirSeccion(t, 'establo-carrera');
    final seminario = find.textContaining(RegExp('Dar un seminario', caseSensitive: false));
    await t.scrollUntilVisible(seminario, 300, scrollable: _listaEstablo);
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'tanda12_2_seminario');
    await t.tap(seminario);
    await t.pump(const Duration(milliseconds: 400));
    expect(m2.puedeDarSeminario, isFalse);
  });
}
