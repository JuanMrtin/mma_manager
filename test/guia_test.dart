// La guía (lib/guia.dart y lib/guia_screen.dart): que no falte ningún sistema ni
// ningún deporte, que lo que dice de cada reglamento sea lo que hace el juego, que
// se abra según la partida y que se lea entera a 360 y en los tres idiomas. Con
// CAPTURAS=1 deja PNG en build/capturas/guia/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/guia.dart';
import 'package:mma_manager/guia_screen.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/widgets/tutorial_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;
final GlobalKey _raiz = GlobalKey();

Future<void> _monta(WidgetTester t, Widget w, {double alto = 760}) async {
  t.view
    ..physicalSize = Size(360, alto)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(RepaintBoundary(key: _raiz, child: MaterialApp(debugShowCheckedModeBanner: false, theme: AppTheme.theme, builder: (_, c) => TutorialHost(child: c!), home: w)));
  for (int i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _foto(WidgetTester t, String nombre) async {
  if (!_capturas) return;
  await t.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  });
  await t.pump();
  await t.runAsync(() async {
    final img = await (_raiz.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
    final b = await img.toByteData(format: ui.ImageByteFormat.png);
    File('build/capturas/guia/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(b!.buffer.asUint8List());
  });
}

/// Los treinta y siete sistemas que se pidieron.
const _pedidos = [
  'creacion', 'atributos', 'potencial', 'entrenamiento', 'fatiga', 'lesiones', 'gimnasios', 'entrenadores', 'companeros', 'sparring', 'amateur', 'debut', 'contratos', 'negociar', 'organizaciones', 'ranking', 'campeonatos',
  'pesos', 'preparacion', 'estrategia', 'estilos', 'peso', 'salud', 'relaciones', 'rivalidades', 'prensa', 'patrocinios', 'economia', 'transiciones', 'seleccion', 'juegos', 'premios', 'retirada', 'legado', 'salon',
  'especiales', 'gestion',
];

void main() {
  setUpAll(() async {
    if (!_capturas) return;
    final raiz = Platform.environment['FLUTTER_ROOT'];
    for (final (familia, archivos) in [
      ('Oswald', ['assets/fonts/Oswald-Regular.ttf', 'assets/fonts/Oswald-Medium.ttf', 'assets/fonts/Oswald-SemiBold.ttf', 'assets/fonts/Oswald-Bold.ttf']),
      ('Roboto', ['$raiz/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf', '$raiz/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf']),
      ('MaterialIcons', ['$raiz/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']),
    ]) {
      final l = FontLoader(familia);
      for (final a in archivos) {
        if (File(a).existsSync()) l.addFont(Future.value(ByteData.sublistView(File(a).readAsBytesSync())));
      }
      await l.load();
    }
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.olvidarTutorial();
  });
  tearDown(() => setLang('es'));

  test('están los treinta y siete sistemas, y cada uno dice lo que tiene que decir', () {
    expect(_pedidos, hasLength(37));
    for (final id in _pedidos) {
      expect(capituloDe(id), isNotNull, reason: id);
    }
    expect({for (final c in kCapitulos) c.id}, hasLength(kCapitulos.length));
    for (final c in kCapitulos) {
      expect(c.que, isNotEmpty);
      expect(c.como.length, greaterThanOrEqualTo(3), reason: c.id);
      expect(c.decides, isNotEmpty, reason: c.id);
      expect(c.trae, isNotEmpty, reason: c.id);
      expect(c.donde, isNotEmpty, reason: c.id);
      expect(c.toca, isNotEmpty, reason: '${c.id}: no se relaciona con nada');
      for (final id in c.toca) {
        expect(capituloDe(id), isNotNull, reason: '${c.id} lleva a $id');
        expect(id, isNot(c.id));
      }
      if (c.pregunta case final Pregunta p) expect(p.buena, inInclusiveRange(0, p.opciones.length - 1));
    }
  });

  test('cada deporte tiene lo suyo, y lo que dice es lo que hace el juego', () {
    for (final d in Deporte.values) {
      expect(kDeCadaDeporte[d]!.length, greaterThanOrEqualTo(3), reason: d.name);
      if (disciplina(d).formato == Formato.torneo && disciplina(d).tapiz!.desempate != Desempate.arbitro) expect(comoSePuntuaEn(d), isNotEmpty, reason: d.name);
    }
    String todo(Deporte d) => kDeCadaDeporte[d]!.join(' ');
    // El jiu-jitsu.
    int vale(Deporte d, String que) => disciplina(d).tapiz!.acciones.firstWhere((a) => a.que.contains(que)).puntos;
    expect(todo(Deporte.jiujitsu), contains('dos puntos'));
    expect(vale(Deporte.jiujitsu, 'derribo'), 2);
    expect(vale(Deporte.jiujitsu, 'pase'), 3);
    // La lucha, el judo y el karate.
    expect(disciplina(Deporte.libre).tapiz!.superioridad, 10);
    expect(disciplina(Deporte.judo).tapiz!.dosDe, greaterThan(0));
    expect(disciplina(Deporte.judo).tapiz!.desempate, Desempate.oro);
    expect(disciplina(Deporte.judo).tapiz!.faltas, 3);
    expect(disciplina(Deporte.karate).tapiz!.desempate, Desempate.primeroEnMarcar);
    expect(disciplina(Deporte.taekwondo).tapiz!.periodos, 3);
    expect(disciplina(Deporte.boxeoAmateur).tapiz!.periodos, 3);
    expect(comoSePuntuaEn(Deporte.boxeoAmateur), isEmpty, reason: 'deciden los jueces');
    expect(comoSePuntuaEn(Deporte.judo).map((x) => x.$2).toSet(), {'Ippon', 'Waza-ari', 'Yuko'});
    expect(disciplina(Deporte.boxeo).ring!.asaltos, 12);
    // Los Juegos.
    expect({for (final d in Deporte.values) if (disciplina(d).olimpico) d}, {Deporte.libre, Deporte.greco, Deporte.judo, Deporte.taekwondo, Deporte.boxeoAmateur});
    // Los cuatro organismos del boxeo.
    expect(kOrgsDeDeporte.where((o) => o.deporte == Deporte.boxeo && !o.comparte && o.tipo == TipoDeOrg.organismo && o.nivel == NivelDeOrg.mundial), hasLength(4));
  });

  test('se abre según la partida, y avisa', () {
    final j = vidaEn(Deporte.judo);
    expect(j.abrirTuGuia(), isEmpty, reason: 'el primer día no avisa');
    expect(j.universo.abiertos, containsAll(['d.judo', 'juegos', 'seleccion', 'transiciones', 'creacion']));
    expect(j.universo.abiertos, isNot(contains('retirada')));
    expect(j.universo.abiertos, isNot(contains('permisos')));
    final b = vidaEn(Deporte.boxeo)..abrirTuGuia();
    expect(b.universo.abiertos, contains('d.boxeo'));
    expect(b.universo.abiertos, isNot(contains('juegos')));
    // Se pasa a la jaula con quien no le deja competir fuera.
    j
      ..pasarAVivirDe(null)
      ..firmarCon(availableLeagues.firstWhere((l) => l.acronym == 'UFA'), peleas: 4, bolsa: 20000);
    final int cartas = j.buzon.length;
    j.mesDeLaGuia();
    expect(j.universo.abiertos, containsAll(['permisos', 'contratos', 'negociar']));
    expect(j.buzon.length, greaterThan(cartas));
    expect(j.guiaPorLeer, contains('permisos'));
    j.universo.leidos.add('permisos');
    expect(j.guiaPorLeer, isNot(contains('permisos')));
    // Y no vuelve a avisar.
    final int n = j.buzon.length;
    j.mesDeLaGuia();
    expect(j.buzon.length, n);
  });

  for (final idioma in ['es', 'en', 'pt']) {
    testWidgets('se lee entera a 360 ($idioma)', (t) async {
      setLang(idioma);
      final m = vidaEn(Deporte.judo);
      for (final c in kCapitulos) {
        await _monta(t, GuiaDeCapitulo(c, key: ValueKey(c.id), manager: m), alto: 2600);
        expect(t.takeException(), isNull, reason: c.id);
      }
      for (final d in Deporte.values) {
        await _monta(t, GuiaDeDeporte(d, key: ValueKey(d), manager: m), alto: 3000);
        expect(t.takeException(), isNull, reason: d.name);
      }
      await _monta(t, GuiaScreen(manager: m), alto: 4200);
      for (final h in ['deportes', 'manual', 'glosario']) {
        await t.scrollUntilVisible(find.byKey(Key('hoja_$h')), 60, scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.right).last);
        await t.ensureVisible(find.byKey(Key('hoja_$h')));
        await t.pump();
        await t.tap(find.byKey(Key('hoja_$h')));
        await t.pump(const Duration(milliseconds: 300));
        expect(t.takeException(), isNull, reason: h);
      }
    });
  }

  testWidgets('se busca, se contesta y se salta de un capítulo a otro', (t) async {
    final m = vidaEn(Deporte.judo);
    await _monta(t, GuiaScreen(manager: m));
    await _foto(t, 'indice');
    await t.enterText(find.byKey(const Key('buscarEnLaGuia')), 'ippon');
    await t.pump();
    expect(find.text('Waza-ari'), findsOneWidget);
    await _foto(t, 'buscar');
    await t.enterText(find.byKey(const Key('buscarEnLaGuia')), '');
    await t.pump();
    final indice = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last;
    await t.scrollUntilVisible(find.byKey(const Key('guia_atributos')), 150, scrollable: indice);
    await t.ensureVisible(find.byKey(const Key('guia_atributos')));
    await t.pump();
    await t.tap(find.byKey(const Key('guia_atributos')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 120));
    }
    expect(find.byKey(const Key('capitulo_atributos')), findsOneWidget);
    expect(m.universo.leidos, contains('atributos'));
    await _foto(t, 'capitulo');
    await t.scrollUntilVisible(find.byKey(const Key('respuesta_2')), 200, scrollable: find.descendant(of: find.byKey(const Key('capitulo_atributos')), matching: find.byType(Scrollable)).first);
    await t.pump();
    await t.ensureVisible(find.byKey(const Key('respuesta_2')));
    await t.pump();
    await t.tap(find.byKey(const Key('respuesta_2')));
    await t.pump();
    expect(find.text('Entrenas el jab o la patada, y el golpeo sube con ellas.'), findsOneWidget);
    await _foto(t, 'pregunta');
  });

  testWidgets('un deporte, entero', (t) async {
    await _monta(t, const GuiaDeDeporte(Deporte.judo), alto: 1500);
    await _foto(t, 'judo');
    expect(find.byKey(const Key('puntosDelDeporte')), findsOneWidget);
  });

  testWidgets('empezar en otro deporte: el recorrido te enseña el tuyo', (t) async {
    final m = vidaEn(Deporte.judo)
      ..carreraNueva = true
      ..pendingEvent = null;
    await _monta(t, HomeScreen(manager: m), alto: 700);
    for (int i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    final tu = Tutorial.instancia;
    expect(tu.activo, isTrue);
    final vistos = <String>[];
    for (int k = 0; k < 12 && tu.activo && tu.paso?.id != 'elegir'; k++) {
      vistos.add(tu.paso!.id);
      expect(tu.cuerpoDe(tu.paso!), isNotEmpty);
      if (tu.paso!.id == 'inicioVives') await _foto(t, 'tutorial');
      if (tu.paso!.id == 'inicioDonde') tu.informarMovil(true);
      if (tu.paso!.id == 'inicioGuarda') tu.informarMovil(false);
      if (tu.paso!.avance == AvanceTutorial.siguiente) tu.siguiente();
      await t.pump(const Duration(milliseconds: 200));
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(vistos, containsAllInOrder(['bienvenida', 'inicioVives', 'inicioDistinto', 'inicioDonde', 'inicioApp']));
    expect(AppPrefs.paseVisto('deporte.judo'), isTrue);
    expect(AppPrefs.paseVisto('deporte.boxeo'), isFalse);
    tu.saltar();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });
}
