// Los oficios de fuera de la jaula, más guiados (lib/despues_screen.dart): el
// tutorial de cada uno la primera vez que se abre, las subpáginas y el botón
// de abajo que lleva al siguiente paso. En un móvil de 360 x 640 dp; con
// CAPTURAS=1 deja PNG en build/capturas/modos/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/promotora_pro.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/widgets/tutorial_ui.dart';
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
      name: n, nickname: 'El Test', age: 36, weightClass: 'Lightweight (155 lbs)',
      striking: 62, grappling: 60, submissions: 58, takedownDefense: 60,
      power: 60, cardio: 62, chin: 62, discipline: 70,
      injuryProneness: 70, fightIq: 60, charisma: 60,
    );

final GlobalKey _marco = GlobalKey();

/// El mismo montaje que main.dart: el tutorial por encima del navegador.
Future<void> _montar(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: TutorialHost(child: hijo!)),
    home: home,
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

int _n = 0;

Future<void> _foto(WidgetTester t, String nombre) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$nombre: $e');
  if (!_capturas) return;
  final String numero = '${++_n}'.padLeft(2, '0');
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/modos').createSync(recursive: true);
    File('build/capturas/modos/$numero-$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}


Tutorial get _tu => Tutorial.instancia;

Manager _retirado() => Manager(name: 'P', currentFighter: _f('Maximiliano Fernández'))
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..isRetired = true
  ..money = 2500000
  ..mercadoVivo = false
  ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');

/// Recorre el pase entero con "Siguiente", comprobando que cada paso enfoca
/// lo suyo (en la página que toca) y saca la foto.
Future<List<String>> _recorrer(WidgetTester t, String oficio) async {
  final List<String> vistos = [];
  for (int i = 0; i < 12 && _tu.activo; i++) {
    await _esperar(t);
    final PasoTutorial p = _tu.paso!;
    vistos.add(p.id);
    expect(find.byKey(const Key('tarjetaTutorial')), findsOneWidget, reason: '${p.id}: sin tarjeta');
    if (p.ancla != null) {
      expect(TutorialAncla.rectDe(p.ancla!), isNotNull, reason: '${p.id}: no se ve ${p.ancla}');
    }
    if (p.pagina != null) expect(_tu.paginaDelOficio, (p.pagina, p.subpagina), reason: p.id);
    await _foto(t, '$oficio-${p.id}');
    await t.tap(find.byKey(const Key('tutorialSiguiente')));
  }
  await _esperar(t);
  expect(_tu.activo, isFalse);
  return vistos;
}

/// El principio de lo que tiene [clave] se ve: dentro de la pantalla, entre
/// la barra de arriba y la de abajo.
void _seVe(WidgetTester t, String clave) {
  final Finder f = find.byKey(Key(clave));
  expect(f, findsOneWidget, reason: clave);
  final double y = t.getTopLeft(f).dy;
  expect(y, inInclusiveRange(90, 470), reason: '$clave empieza en $y');
}

void main() {
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.olvidarTutorial();
  });

  test('cada paso de los oficios tiene su texto en los tres idiomas', () {
    for (final p in kGuionDelTutorial.where((p) => kPasesDeOficio.contains(p.fase))) {
      for (final texto in [p.titulo, p.cuerpo]) {
        for (final idioma in ['en', 'pt']) {
          expect(traducirA(idioma, texto), isNot(texto), reason: '${p.id} en $idioma: $texto');
        }
      }
    }
  });

  testWidgets('la promotora: el tutorial la primera vez, y no la segunda', (t) async {
    final m = _retirado()..empezarComoPromotor();
    await _montar(t, DespuesScreen(manager: m));
    await _esperar(t);
    expect(_tu.activo, isTrue);
    expect(_tu.fase, FaseTutorial.promotora);
    final vistos = await _recorrer(t, 'promotora');
    expect(vistos, containsAll(['promoAvisos', 'promoCategorias', 'promoCartel', 'promoDinero', 'promoSiguiente']));
    // Una carrera de peleador después aún tiene que enseñar el suyo.
    expect(AppPrefs.tutorialVisto, isFalse);

    // Otra vez: ya no sale.
    await t.pumpWidget(const SizedBox());
    await _montar(t, DespuesScreen(manager: m));
    await _esperar(t);
    expect(_tu.activo, isFalse);

    // Desde "Cómo funciona", cuando se quiera.
    await t.tap(find.byKey(const Key('ayudaDespues')));
    await _esperar(t);
    await t.tap(find.byKey(const Key('repetirTutorialOficio')));
    await _esperar(t);
    expect(_tu.fase, FaseTutorial.promotora);
    await t.tap(find.byKey(const Key('tutorialSaltar')).hitTestable().evaluate().isEmpty
        ? find.byKey(const Key('saltarTutorial'))
        : find.byKey(const Key('tutorialSaltar')));
    await _esperar(t);
  });

  testWidgets('la agencia y la mesa: su tutorial', (t) async {
    final m = _retirado()..empezarComoManager();
    await _montar(t, DespuesScreen(manager: m));
    await _esperar(t);
    expect(_tu.fase, FaseTutorial.agencia);
    expect(await _recorrer(t, 'agencia'), containsAll(['agAvisos', 'agFichar', 'agClientes', 'agComision']));

    final m2 = _retirado()..empezarComoComentarista();
    await t.pumpWidget(const SizedBox());
    await _montar(t, DespuesScreen(manager: m2));
    await _esperar(t);
    expect(_tu.fase, FaseTutorial.mesa);
    expect(await _recorrer(t, 'mesa'), containsAll(['mesaEstelar', 'mesaCredibilidad', 'mesaSiguiente']));
  });

  testWidgets('el botón de abajo lleva al siguiente paso', (t) async {
    for (final f in kPasesDeOficio) {
      await AppPrefs.setPaseVisto(f.name, true);
    }
    final m = _retirado()..empezarComoPromotor();
    final pr = m.segundaVida!.promotora!;
    await _montar(t, DespuesScreen(manager: m));
    await _esperar(t);
    expect(_tu.activo, isFalse);
    // Sin categorías: abrir la primera, en Plantilla.
    final Finder boton = find.byKey(const Key('loSiguiente'));
    String rotulo() => (t.widget(boton) as dynamic).label as String;
    expect(rotulo(), 'Abrir una categoría');
    await t.tap(boton);
    await _esperar(t);
    expect(find.byKey(const Key('abrirCategoria')).hitTestable(), findsOneWidget);
    // Abierta, sin dos peleadores: fichar, en Plantilla > Fichar.
    m.abrirCategoria(m.currentFighter.weightClass);
    await t.tap(find.byKey(const Key('pagina-Hoy')));
    await _esperar(t);
    expect(rotulo(), startsWith('Fichar en'));
    await t.tap(boton);
    await _esperar(t);
    _seVe(t, 'fichajes');
    await _foto(t, 'siguiente-fichar');

    // Con la tele llamando: a Hoy, a decidir.
    for (final w in m.pesosDeLaPromotora) {
      for (final x in m.fichables(cuantos: 60).where((x) => x.weightClass == w && m.porQueNoFirma(x) == null).take(2)) {
        m.fichar(x);
      }
    }
    pr.ofertaDeTele = ContratoDeTele('Canal deportivo nacional', 15000, 8, 99999);
    await t.tap(find.byKey(const Key('pagina-Empresa')));
    await _esperar(t);
    await t.tap(boton);
    await _esperar(t);
    expect(find.byKey(const Key('pagina-Hoy')), findsOneWidget);
    _seVe(t, 'ofertaTele');
    await _foto(t, 'siguiente-pendiente');

    // Firmada la tele y con plantilla: montar el cartel, en Eventos.
    m.firmarTele();
    await t.tap(find.byKey(const Key('pagina-Empresa')));
    await _esperar(t);
    final String texto = (t.widget(boton) as dynamic).label as String;
    await t.tap(boton);
    await _esperar(t);
    if (texto.contains('cartel') || texto.contains('evento')) {
      expect(find.byKey(const Key('sub-Cartel')), findsOneWidget);
      await _foto(t, 'siguiente-cartel');
    }
    expect(find.byKey(const Key('pasarMes')), findsOneWidget);
  });
}
