// El aspecto: que lo que se lee tenga contraste de sobra, con cualquier
// promotora, y el inicio en móviles pequeños y en los tres idiomas. Con
// CAPTURAS=1 deja PNG en build/capturas/aspecto/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/compras.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/marca.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/tienda_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contraste(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

final GlobalKey _marco = GlobalKey();

Future<void> _fuentes() async {
  Future<void> cargar(String familia, List<String> rutas) async {
    final loader = FontLoader(familia);
    for (final r in rutas) {
      if (File(r).existsSync()) loader.addFont(Future.value(ByteData.sublistView(File(r).readAsBytesSync())));
    }
    await loader.load();
  }

  await cargar('Oswald', [for (final a in ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Oswald-$a.ttf']);
  await cargar('Roboto', [for (final a in ['Regular', 'Medium', 'Bold', 'Black']) 'assets/fonts/Roboto-$a.ttf']);
  await cargar('MaterialIcons',
      ['${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

Future<void> _montar(WidgetTester t, Widget pantalla, String nombre, {Size tam = const Size(360, 640)}) async {
  t.view.physicalSize = tam * 3;
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    home: pantalla,
  ));
  for (int i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    await t.pump(const Duration(milliseconds: 300));
  }
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await t.pump(const Duration(milliseconds: 700));
  expect(t.takeException(), isNull, reason: nombre);
  await _foto(t, nombre);
}

Future<void> _foto(WidgetTester t, String nombre) async {
  if (Platform.environment['CAPTURAS'] == null) return;
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/aspecto').createSync(recursive: true);
    File('build/capturas/aspecto/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Leo Navarro', nickname: 'Relámpago', age: 26, weightClass: 'Lightweight (155 lbs)',
        striking: 72, grappling: 70, submissions: 68, takedownDefense: 70,
        power: 70, cardio: 72, chin: 72, discipline: 70,
        injuryProneness: 70, fightIq: 70, charisma: 60,
      )
        ..rank = 3
        ..wins = 16
        ..losses = 2,
    )
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..money = 186000
      ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'WOW')
      ..fightsLeftOnContract = 3;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _fuentes();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Compras.instancia.reiniciar();
    await SaveGame.cargarRanura();
    PromoSkin.setLeague(null);
  });
  tearDown(() => setLang('es'));

  group('contraste', () {
    test('el texto, sobre todas las superficies', () {
      for (final f in [AppColors.bg, AppColors.surface, AppColors.card, AppColors.cardHigh]) {
        expect(_contraste(AppColors.text, f), greaterThan(12));
        expect(_contraste(AppColors.silver, f), greaterThan(7));
        expect(_contraste(AppColors.muted, f), greaterThan(4.5));
        for (final c in [AppColors.gold, AppColors.success, AppColors.danger, AppColors.warning, AppColors.cornerBlue]) {
          expect(_contraste(c, f), greaterThan(4.5), reason: '$c sobre $f');
        }
      }
      expect(_contraste(Marca.tinta, AppColors.gold), greaterThan(7));
    });
    test('cada promotora: su botón y su tinta', () {
      for (final s in [PromoSkin.brand, for (final l in availableLeagues) PromoSkin.of(l.acronym)]) {
        expect(_contraste(s.ink, AppColors.card), greaterThan(4.5), reason: '${s.ink}');
        // Titular grande y grueso sobre el botón.
        expect(_contraste(s.onPrimary, s.primary), greaterThan(3), reason: '${s.primary}');
      }
    });
  });

  for (final idioma in ['es', 'en', 'pt']) {
    testWidgets('el inicio a 360 dp ($idioma)', (t) async {
      setLang(idioma);
      await _montar(t, const MainMenuScreen(), '${idioma}_1_inicio_vacio');
      expect(find.byType(Emblema), findsOneWidget);
      await t.runAsync(() => SaveGame.save(_mgr()));
      await _montar(t, const MainMenuScreen(), '${idioma}_2_inicio');
      if (idioma == 'es') await _montar(t, const MainMenuScreen(), 'es_3_inicio_largo', tam: const Size(412, 915));
      if (idioma == 'es') await _montar(t, const MainMenuScreen(), 'es_4_inicio_tableta', tam: const Size(800, 1280));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }

  testWidgets('pantallas sueltas, para verlas', (t) async {
    await _montar(t, const CharacterCreationScreen(), 'p_creacion', tam: const Size(390, 844));
    PromoSkin.setLeague('WOW');
    await _montar(t, TiendaScreen(manager: _mgr()), 'p_tienda', tam: const Size(390, 844));
    await _montar(t, const SettingsScreen(), 'p_ajustes', tam: const Size(390, 844));
    await _montar(
        t,
        FightScreen(
          playerFighter: _mgr().currentFighter,
          opponentFighter: _mgr().currentFighter..name = 'Marko Vidak',
          cartel: 'WOW 23  ·  Estelar',
        ),
        'p_cara',
        tam: const Size(390, 844));
    final m = _mgr();
    await _montar(t, HomeScreen(manager: m), 'p_inicio', tam: const Size(390, 844));
    await t.tap(find.byIcon(Icons.leaderboard).last);
    await t.pump(const Duration(milliseconds: 700));
    await _foto(t, 'p_ranking');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('el arranque: del icono al inicio, se salta y respeta reducir movimiento', (t) async {
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(precargarMarca);
    await t.runAsync(() => SaveGame.save(_mgr()));
    Future<void> abrir({bool reducir = false}) async {
      await t.pumpWidget(MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        builder: (ctx, hijo) => MediaQuery(
          data: MediaQuery.of(ctx).copyWith(disableAnimations: reducir),
          child: RepaintBoundary(key: _marco, child: hijo),
        ),
        home: const MainMenuScreen(arranque: true),
      ));
      for (int i = 0; i < 3; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump();
      }
    }

    await abrir();
    expect(find.byKey(const Key('saltarArranque')), findsOneWidget);
    for (int i = 0; i < 9; i++) {
      await _foto(t, 'arranque_$i');
      for (int k = 0; k < 10; k++) {
        await t.pump(const Duration(milliseconds: 22));
      }
    }
    await t.pump(const Duration(milliseconds: 50));
    expect(t.takeException(), isNull);
    expect(find.byKey(const Key('saltarArranque')), findsNothing);
    expect(find.text('CONTINUAR PARTIDA'), findsOneWidget);
    // Se salta tocando.
    await abrir();
    for (int k = 0; k < 12; k++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    await t.tap(find.byKey(const Key('saltarArranque')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 250));
    await t.pump();
    expect(find.byKey(const Key('saltarArranque')), findsNothing);
    // Sin animaciones, aparece ya colocado.
    await abrir(reducir: true);
    await t.pump();
    expect(find.byKey(const Key('saltarArranque')), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('la transición: el corte, entrando y volviendo', (t) async {
    await _montar(t, const MainMenuScreen(), 'corte_0');
    await t.tap(find.byKey(const Key('tiendaDelMenu')));
    await t.pump();
    for (int i = 1; i <= 4; i++) {
      await t.pump(const Duration(milliseconds: 70));
      await _foto(t, 'corte_$i');
    }
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(TiendaScreen), findsOneWidget);
    await _foto(t, 'corte_5');
    await t.pageBack();
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    await _foto(t, 'corte_6');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(TiendaScreen), findsNothing);
    expect(t.takeException(), isNull);
  });
}
