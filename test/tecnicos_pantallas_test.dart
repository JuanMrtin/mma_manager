// Las pantallas de tu gente a 360 x 640, en los tres idiomas y con los botones
// de verdad: la tarjeta del Inicio, la conversación, cómo acaba, a quién pones
// en su sitio y la ficha. Con CAPTURAS=1 deja PNG en build/capturas/tecnicos.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/oferta_al_tecnico.dart';
import 'package:mma_manager/oferta_frases.dart';
import 'package:mma_manager/tecnico.dart';
import 'package:mma_manager/tecnico_screen.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// El mundo se genera una vez: es lo que más tarda.
late final List<Fighter> _mundo = generateDatabase();

Manager _carrera() {
  final yo = Fighter(
    name: 'Maximiliano Fernández de la Vega', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
    striking: 78, grappling: 78, submissions: 76, takedownDefense: 78, power: 78, cardio: 80, chin: 80, discipline: 80,
    injuryProneness: 75, fightIq: 78, charisma: 75, //
  );
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(_mundo)
    ..isProfessional = true
    ..money = 250000
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentStaff = availableStaff[2]
    ..currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia');
  m
    ..currentLeagueOffer = null
    ..advanceWeek()
    ..currentOffer = null
    ..pendingSponsorOffer = null
    ..pendingAgentOffer = null
    ..pendingEvent = null;
  yo.history.insert(
      0, FightRecord(opponentName: 'Dario Fuentes', result: 'W', method: 'KO/TKO', round: 2, leagueName: 'AFL', ano: m.year, mes: 1, porTitulo: true));
  return m;
}

/// Una oferta encima de la mesa por [motivo].
OfertaAlTecnico _oferta(Manager m, Motivo motivo) {
  final String n = m.entrenadorPrincipal!.nombre;
  m.estadoDe(n)
    ..lealtad = 70
    ..meses = 26;
  OfertaAlTecnico? o;
  for (int i = 1; o == null || o.farol || o.porOtros || o.fachada != null; i++) {
    m.tecnicos
      ..oferta = null
      ..acabo = null;
    o = m.empezarOferta(n, kEntrenadorPrincipal, m.situacionDelTecnico(n), [Causa(motivo, 0.6)], Random(i));
  }
  while (o.fase == Fase.rumor) {
    m
      ..week += 1
      ..pendingEvent = null
      ..avanceDeLosTecnicos();
  }
  return o;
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
    Directory('build/capturas/tecnicos').createSync(recursive: true);
    File('build/capturas/tecnicos/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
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
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(3);
  });
  tearDown(() => sembrarAzar(null));
  setUpAll(() async {
    if (_capturas) {
      await _fuentes();
      // En las fotos, los nombres que se publican.
      NameOverrides.ponerCapa(const CapaDeNombres());
    }
  });

  for (final idioma in const ['es', 'en', 'pt']) {
    testWidgets('la conversación entera, en $idioma', (t) async {
      await setLang(idioma);
      addTearDown(() => setLang('es'));
      final m = _carrera();
      final o = _oferta(m, Motivo.dinero);
      await _montar(t, HomeScreen(manager: m));
      await Scrollable.ensureVisible(t.element(find.byKey(const Key('tecnicoQuiereHablar'))), alignment: 0.5);
      await _pasos(t, 3);
      await _foto(t, '${idioma}_inicio');
      await _toca(t, 'hablarConElTecnico');
      // Primero se escucha: hasta que no acaba no hay nada que ofrecer.
      expect(find.byKey(const Key('masSueldo')), findsNothing);
      await _foto(t, '${idioma}_habla');
      await _toca(t, 'deGolpe');
      expect(o.visto, isTrue);
      await _toca(t, 'igualar');
      expect(find.byKey(const Key('decirselo')), findsOneWidget);
      await _toca(t, 'gesto-mando');
      await _toca(t, 'masSalidas');
      await _recorre(t, '${idioma}_mesa');
      await _toca(t, 'decirselo');
      expect(o.rondas, 1);
      expect(o.trato.plus, greaterThanOrEqualTo(o.ofrecen - o.base));
      expect(o.trato.gestos, contains(Gesto.mando));
      await _toca(t, 'deGolpe');
      await _foto(t, '${idioma}_contesta');
      if (idioma != 'es') {
        // Ni una frase de la conversación se queda en español.
        final Set<String> pintado = {for (final w in t.widgetList<Text>(find.byType(Text))) w.data ?? ''};
        for (final (_, x) in o.dicho) {
          expect(pintado.where((p) => p.contains(x)), isEmpty, reason: x);
          expect(traducir(x), isNot(x), reason: x);
        }
      }
      await _toca(t, 'queLoPiense');
      expect(o.fase, Fase.pensando);
      await _foto(t, '${idioma}_piensa');
    });

    testWidgets('cómo acaba, quién llega y su ficha, en $idioma', (t) async {
      await setLang(idioma);
      addTearDown(() => setLang('es'));
      final m = _carrera();
      final String n = m.entrenadorPrincipal!.nombre;
      // Se queda, con más dinero.
      final o = _oferta(m, Motivo.dinero);
      m.ponerSobreLaMesa(Trato(plus: 900, porcentaje: 5, gestos: {Gesto.mando}));
      m.tecnicos.acabo = ComoAcabo(
          quien: n, papel: kEntrenadorPrincipal, principal: true, fin: Final.seQueda, motivo: Motivo.dinero, cobraba: o.base, cobra: o.base + 900,
          frase: loQueDecide(o, Final.seQueda, FormaDeHablar.calida), voz: 5,
          cambia: ['Desde este mes le pagas \$900 más.', 'Se lleva el 5% de cada bolsa.', 'En el campamento manda $n.']); //
      m.tecnicos.oferta = null;
      await _montar(t, ComoAcaboScreen(manager: m));
      await _recorre(t, '${idioma}_se_queda');
      await _toca(t, 'seguirSinMas');
      expect(m.tecnicos.acabo, isNull);
      // Se va.
      _oferta(m, Motivo.techo);
      m.echarle();
      expect(m.sinEntrenador, isTrue);
      expect(m.tecnicos.aspirantes, hasLength(3));
      await _montar(t, ComoAcaboScreen(key: UniqueKey(), manager: m));
      await _recorre(t, '${idioma}_se_va');
      await _toca(t, 'buscarSustituto');
      await _recorre(t, '${idioma}_elegir');
      await _toca(t, 'elegir-conOficio');
      final String nuevo = m.entrenadorPrincipal!.nombre;
      expect(nuevo, isNot(n));
      // La ficha: subirle se ve y se queda.
      await _montar(t, FichaTecnicoScreen(manager: m, nombre: nuevo));
      final int antes = m.estadoDe(nuevo).subida;
      await _toca(t, 'fichaMasSueldo');
      await _toca(t, 'fichaMasSueldo');
      await _foto(t, '${idioma}_ficha_subida');
      await _toca(t, 'fichaPonerSueldo');
      expect(m.estadoDe(nuevo).subida, greaterThan(antes));
      await _toca(t, 'fichaReconocer');
      await _toca(t, 'fichaPreguntar');
      await _recorre(t, '${idioma}_ficha');
      await t.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('sin animaciones, todo sale de una vez', (t) async {
    final m = _carrera();
    _oferta(m, Motivo.familia);
    await _montar(t, MediaQuery(data: const MediaQueryData(disableAnimations: true, size: Size(360, 640)), child: OfertaTecnicoScreen(manager: m)));
    expect(find.byKey(const Key('queLoPiense')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('en el gimnasio y en la esquina sale tu gente', (t) async {
    final m = _carrera();
    await _montar(t, Scaffold(body: SingleChildScrollView(child: FilasDelEquipo(manager: m, alVolver: () {}))));
    expect(find.byKey(const ValueKey('tecnico-$kEntrenadorPrincipal')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('tecnico-$kEntrenadorPrincipal')));
    await _pasos(t);
    expect(find.byType(FichaTecnicoScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
