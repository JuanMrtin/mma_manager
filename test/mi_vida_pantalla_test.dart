// La app Mi vida (lib/mi_vida_screen.dart) a 360 x 640, en los tres idiomas y
// con los botones de verdad, y la decisión que llega con solo los negocios.
// Con CAPTURAS=1 deja PNG en build/capturas/mi_vida.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/archivo.dart' show TipoDeHecho;
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/metas_de_la_gente.dart';
import 'package:mma_manager/mi_vida_screen.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/reputaciones.dart';
import 'package:mma_manager/retirement_screen.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/tu_tiempo.dart';
import 'package:mma_manager/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/decisiones.dart' show rivalDe, situar;

final bool _capturas = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();
final GlobalKey<NavigatorState> _nav = GlobalKey<NavigatorState>();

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
    final iconos = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())));
    await iconos.load();
  }
}

Future<Manager> _abrir() async {
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!;
  m
    ..casa = TuGente()
    ..vida = Vida(estado: EstadoSentimental.casado, pareja: 'Laura', hijos: 1, nacimientos: [m.year - 8], tension: 25)
    ..pendingEvent = null
    ..money = 250000
    ..asegurarLosTuyos();
  return m;
}

Future<void> _montar(WidgetTester t, Widget w) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    navigatorKey: _nav,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    // Debajo hay otra: estas pantallas se cierran.
    home: const Scaffold(backgroundColor: AppColors.bg),
  ));
  _nav.currentState!.popUntil((r) => r.isFirst);
  _nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => w));
  await _pasos(t);
}

Future<void> _pasos(WidgetTester t, [int n = 8]) async {
  for (int i = 0; i < n; i++) {
    if (_capturas) await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _foto(WidgetTester t, String nombre) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$nombre: $e');
  if (!_capturas) return;
  await _pasos(t);
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/mi_vida').createSync(recursive: true);
    File('build/capturas/mi_vida/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Las páginas largas se construyen según se bajan.
Future<void> _bajaHasta(WidgetTester t, String clave) async {
  for (int i = 0; i < 25 && find.byKey(Key(clave)).evaluate().isEmpty; i++) {
    await t.dragFrom(const Offset(180, 480), const Offset(0, -220));
    await _pasos(t, 2);
  }
}

Future<void> _toca(WidgetTester t, String clave) async {
  final f = find.byKey(Key(clave));
  if (f.evaluate().isEmpty) await t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
  await _pasos(t, 2);
  await t.tap(f);
  await _pasos(t);
}

/// De arriba abajo, sin desbordes.
Future<void> _recorre(WidgetTester t, String nombre) async {
  final Finder lista = find.byType(Scrollable).first;
  t.state<ScrollableState>(lista).position.jumpTo(0);
  await _pasos(t, 3);
  for (int i = 1; i <= 7; i++) {
    await _foto(t, '${nombre}_$i');
    final pos = t.state<ScrollableState>(lista).position;
    if (pos.pixels >= pos.maxScrollExtent - 1) return;
    pos.jumpTo(min(pos.maxScrollExtent, pos.pixels + 430));
    await _pasos(t, 3);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));
  setUpAll(() async {
    if (_capturas) {
      await _fuentes();
      NameOverrides.ponerCapa(const CapaDeNombres());
    }
  });

  for (final idioma in const ['es', 'en', 'pt']) {
    testWidgets('los tuyos, tu tiempo y cómo te ven, en $idioma', (t) async {
      sembrarAzar(6);
      await setLang(idioma);
      addTearDown(() => setLang('es'));
      final Manager m = (await t.runAsync(_abrir))!;
      m
        ..asi(Rasgo.lealtad, 9)
        ..asi(Rasgo.ambicion, 8)
        ..gestoAnte(Mirada.gimnasio, 9)
        ..gestoAnte(Mirada.medios, -9)
        ..perseguir(Meta.legado);
      final Cercano c = m.casa.estan.firstWhere((c) => c.papel.padres)..salud = 38;
      m.casa.todos.firstWhere((c) => c.papel == Papel.mentor)
        ..murio = m.mesDeHoy
        ..cerca = 70;
      await _montar(t, Scaffold(backgroundColor: AppColors.bg, body: SafeArea(child: MiVida(manager: m, alCambiar: () {}))));
      final int cerca = c.cerca;
      await _toca(t, 'verA_${c.clave}');
      expect(c.cerca, cerca + 9);
      await _recorre(t, '${idioma}_gente');
      await _toca(t, 'miVida_tiempo');
      final int antes = m.repartoDeHoy[Tarde.familia]!;
      await _toca(t, 'mas_familia');
      expect(m.repartoDeHoy[Tarde.familia], antes + 1);
      await _recorre(t, '${idioma}_tiempo');
      await _toca(t, 'miVida_miradas');
      await _recorre(t, '${idioma}_miradas');
    });
  }

  testWidgets('la decisión en el Inicio', (t) async {
    sembrarAzar(2);
    final Manager m = (await t.runAsync(_abrir))!;
    m
      ..historias = Historias()
      ..currentOffer = null
      ..currentLeagueOffer = null;
    for (final c in m.casa.todos) {
      if (c.papel.padres) c.salud = 20;
    }
    while (m.pendingEvent == null) {
      expect(m.empezarHistoria(TipoDeHistoria.hospital), isTrue);
    }
    await _montar(t, HomeScreen(manager: m));
    await _pasos(t, 12);
    await Scrollable.ensureVisible(t.element(find.text('LLAMAR CADA NOCHE')), alignment: 0.9);
    await _pasos(t);
    await _foto(t, 'inicio_hospital');
  });

  testWidgets('con solo tus negocios, la decisión sale al pasar el mes', (t) async {
    sembrarAzar(2);
    final Manager m = (await t.runAsync(_abrir))!;
    m
      ..isRetired = true
      ..scheduledFight = null
      ..historias = Historias();
    m.empezarComoPromotor();
    final h = m.casa.estan.firstWhere((c) => c.papel == Papel.mentor);
    expect(h.esta, isTrue);
    expect(m.empezarHistoria(TipoDeHistoria.elPrimerGimnasio), isTrue);
    await _montar(t, DespuesScreen(manager: m));
    await _toca(t, 'pasarMes');
    await _foto(t, 'negocios_decision');
    expect(find.text('PAGAR LA DEUDA'), findsWidgets);
    await t.tap(find.text('PAGAR LA DEUDA').last);
    await _pasos(t);
    await _foto(t, 'negocios_resultado');
    expect(m.pendingEvent, isNull);
  });

  testWidgets('irte o quedarte, y lo que deja: gimnasio, techo, ritmo y banco', (t) async {
    sembrarAzar(2);
    final Manager m = (await t.runAsync(_abrir))!;
    void lista(TipoDeHistoria tipo) {
      m
        ..pendingEvent = null
        ..historias = Historias()
        ..currentOffer = null
        ..currentLeagueOffer = null
        ..playerGym = null
        ..scheduledFight = null
        ..injuredWeeks = 0
        ..currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia')
        ..rehacerElEquipo(const [])
        ..mesesEnElGimnasio;
      m.consecuencias
        ..fuera = null
        ..pausa = null
        ..gimnasioDesde = m.mesDeHoy - 30;
      m.equipo.first.age = 20;
      m.money = tipo == TipoDeHistoria.contratoFijo ? 9000 : 300000;
      m.currentFighter.socialMediaFollowers = tipo == TipoDeHistoria.contratoFijo ? 9000 : 90000;
      if (tipo == TipoDeHistoria.seLeOlvida) {
        m.casa.todos
          ..removeWhere((c) => c.papel == Papel.mentor)
          ..add(Cercano(clave: 'cerca.mentor', nombre: 'Ramón', papel: Papel.mentor, nacio: m.year - 70, oficio: Oficio.gimnasio, semilla: 9, salud: 80, cerca: 70));
      }
      m.currentFighter
        ..age = 26
        ..potentialCap = 85;
      m.vida.tension = 80;
      for (int i = 0; i < 40 && m.pendingEvent == null; i++) {
        m.empezarHistoria(tipo);
      }
      expect(m.pendingEvent, isNotNull, reason: tipo.name);
    }

    Future<void> decide(TipoDeHistoria tipo, {required bool a}) async {
      lista(tipo);
      await _montar(t, HomeScreen(manager: m));
      await _pasos(t, 12);
      final String boton = (a ? m.pendingEvent!.optionA : m.pendingEvent!.optionB).toUpperCase();
      final String ultimo = m.pendingEvent!.optionB.toUpperCase();
      await Scrollable.ensureVisible(t.element(find.text(ultimo)), alignment: 0.95);
      await _pasos(t);
      await _foto(t, 'oficio_${tipo.name}');
      await t.tap(find.text(boton));
      await _pasos(t, 10);
      await _foto(t, 'oficio_${tipo.name}_despues');
    }

    await decide(TipoDeHistoria.estancado, a: true);
    await decide(TipoDeHistoria.malasCostumbres, a: false);
    await decide(TipoDeHistoria.deudaDeCasa, a: true);
    await decide(TipoDeHistoria.lejos, a: true);
    await _montar(t, HomeScreen(manager: m));
    await _pasos(t, 8);
    await _foto(t, 'oficio_montanas');
    m.consecuencias.cerrados.clear();
    // Las del camino, y lo que cuestan.
    for (final (tipo, a) in [
      (TipoDeHistoria.elProdigio, true),
      (TipoDeHistoria.enLaCalle, false),
      (TipoDeHistoria.contratoFijo, true),
      (TipoDeHistoria.unPerro, true),
      (TipoDeHistoria.seLeOlvida, true),
      (TipoDeHistoria.laMano, false),
      (TipoDeHistoria.alGramo, true),
    ]) {
      await decide(tipo, a: a);
    }
    // Un rodaje: esos días no entrenas, y el Inicio lo dice.
    m
      ..pendingEvent = null
      ..injuredWeeks = 0
      ..historias = Historias()
      ..parar(45, 'Un rodaje', lejos: true);
    await _montar(t, HomeScreen(manager: m));
    await _pasos(t, 8);
    await Scrollable.ensureVisible(t.element(find.byKey(const Key('panelParado'))), alignment: 0.4);
    await _pasos(t);
    await _foto(t, 'oficio_parado');
    expect(find.textContaining(RegExp('un rodaje', caseSensitive: false)), findsWidgets);
    await decide(TipoDeHistoria.cierraTuGimnasio, a: false);
    m
      ..pendingEvent = null
      ..historias = Historias();
    // El centro de desarrollo, en Potencial.
    await _montar(t, HomeScreen(manager: m));
    await _pasos(t, 8);
    await t.tap(find.text('PELEADOR').last);
    await _pasos(t, 8);
    await _toca(t, 'entradaDesarrollo');
    await _pasos(t, 10);
    await t.tap(find.byKey(const Key('desarrollo_potencial')));
    await _pasos(t, 6);
    await _bajaHasta(t, 'loQueTeCambia');
    await Scrollable.ensureVisible(t.element(find.byKey(const Key('loQueTeCambia'))), alignment: 0.6);
    await _pasos(t);
    await _foto(t, 'oficio_potencial');
    // El gimnasio cerrado, en la pestaña Gimnasio.
    await _montar(t, HomeScreen(manager: m));
    await _pasos(t, 8);
    await t.tap(find.text('GIMNASIO').last);
    await _pasos(t, 8);
    await _bajaHasta(t, 'selectorGimnasio');
    await Scrollable.ensureVisible(t.element(find.byKey(const Key('selectorGimnasio')).first), alignment: 0.4);
    await _pasos(t);
    await _foto(t, 'oficio_gimnasio');
    expect(find.textContaining('cerró para siempre'), findsWidgets);
  });

  // Todas las de carrera, a 360 dp y con sus tres opciones: ni un texto cortado.
  testWidgets('las decisiones de carrera caben en el Inicio', (t) async {
    sembrarAzar(12);
    final Manager m = (await t.runAsync(_abrir))!;
    const fotos = {
      TipoDeHistoria.tituloRoto, TipoDeHistoria.elJovenAspira, TipoDeHistoria.seJubila, TipoDeHistoria.contratoDeTuVida, //
      TipoDeHistoria.primerKo, TipoDeHistoria.conTuFamilia, TipoDeHistoria.soloUnaMarca, TipoDeHistoria.antiguoRival, TipoDeHistoria.unAnoFuera,
      TipoDeHistoria.letraPequena, TipoDeHistoria.elVideoDelPasillo, TipoDeHistoria.elQueEchaste, TipoDeHistoria.hijoDelRival,
      TipoDeHistoria.soloUnHueco, TipoDeHistoria.elCuaderno, TipoDeHistoria.elGuion, TipoDeHistoria.seMarcha,
      TipoDeHistoria.laCarta, TipoDeHistoria.laCartaAbierta, TipoDeHistoria.elMote, TipoDeHistoria.laMania, TipoDeHistoria.hablaDeEl,
      TipoDeHistoria.vuelvePorTi, TipoDeHistoria.subeATuPeso, TipoDeHistoria.loQueLeHiciste,
    };
    for (final tipo in TipoDeHistoria.values.where((x) => x.deLaCarrera)) {
      for (int i = 0; i < 6; i++) {
        situar(m, tipo, 2 + i * 2);
        if (m.empezarHistoria(tipo) && m.pendingEvent != null) break;
      }
      expect(m.pendingEvent, isNotNull, reason: tipo.name);
      final ev = m.pendingEvent!;
      await _montar(t, HomeScreen(manager: m));
      await _pasos(t, 10);
      final String ultimo = ev.opcion(ev.orden.last).toUpperCase();
      expect(find.text(ultimo), findsWidgets, reason: tipo.name);
      await Scrollable.ensureVisible(t.element(find.text(ultimo).last), alignment: 0.95);
      await _pasos(t, 3);
      if (!fotos.contains(tipo)) {
        expect(t.takeException(), isNull, reason: tipo.name);
        continue;
      }
      await _foto(t, 'carrera_${tipo.name}');
      await t.tap(find.text(ev.optionA.toUpperCase()).last);
      await _pasos(t, 10);
      await _foto(t, 'carrera_${tipo.name}_despues');
    }
  });

  testWidgets('en el Gimnasio se ve lo que sabes de cada compañero', (t) async {
    final Manager m = (await t.runAsync(_abrir))!;
    for (final (int i, Fighter f) in m.equipo.indexed) {
      m.metas[m.idDe(f)] = MetaDePersona([Meta.serCampeon, Meta.gimnasioDePrestigio, Meta.ayudarAOtros, Meta.estabilidad][i % 4], m.mesDeHoy);
      for (int k = 0; k < 4; k++) {
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 4 + k);
      }
    }
    await _montar(t, HomeScreen(manager: m));
    await _pasos(t, 8);
    await t.tap(find.text('GIMNASIO').last);
    await _pasos(t, 8);
    final Fighter f = m.equipo.firstWhere((x) => m.sabesLoQueQuiere(m.idDe(x)));
    await _bajaHasta(t, 'sabes_${f.name}');
    await Scrollable.ensureVisible(t.element(find.byKey(Key('sabes_${f.name}'))), alignment: 0.4);
    await _pasos(t);
    expect(find.textContaining(kLoQueQuiere[m.metaDe(m.idDe(f))]!), findsWidgets);
    await _foto(t, 'companeros_metas');
  });

  testWidgets('la despedida dice cómo te recuerdan', (t) async {
    final Manager m = (await t.runAsync(_abrir))!;
    m.currentFighter
      ..wins = 24
      ..losses = 6
      ..titleWins = 0;
    for (int i = 0; i < 14; i++) {
      m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(rivalDe(m, i))], importancia: 4);
    }
    m.retire('Una mañana tardó diez minutos en cerrar las manos y supo que ya estaba.', voluntaria: true);
    final r = m.buildCareerSummary();
    await _montar(t, RetirementScreen(resumen: r, manager: m));
    await _pasos(t, 20);
    await t.scrollUntilVisible(find.textContaining('se para el entrenamiento'), 200, scrollable: find.byType(Scrollable).first);
    await _pasos(t);
    await _foto(t, 'despedida');
  });
}
