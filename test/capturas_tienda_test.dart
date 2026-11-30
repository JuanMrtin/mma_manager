// Las capturas de la ficha de Google Play, en los tres idiomas y a 1080 x 1920:
// las pantallas de verdad del juego, con los nombres que se publican (sin el
// paquete de los reales) y peleadores inventados. No corre en la batería:
//   CAPTURAS=1 FLUTTER_ROOT=C:/dev/flutter flutter test test/capturas_tienda_test.dart
// y deja los PNG en docs/store/capturas/<idioma>/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/paquetes.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/widgets/tx.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _activo = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();
String _idioma = 'es';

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
  await cargar('GameIcons', ['assets/fonts/GameIcons.otf']);
  await cargar('MaterialIcons',
      ['${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

Fighter _f(String n, String apodo, {int base = 80}) => Fighter(
      name: n, nickname: apodo, age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: base + 6, grappling: base - 3, submissions: base - 1, takedownDefense: base + 2,
      power: base + 5, cardio: base + 1, chin: base + 3, discipline: 82,
      injuryProneness: 80, fightIq: base + 4, charisma: 76,
    );

Fighter _rival() => _f('Marko Vidak', 'El Martillo', base: 79)
  ..rank = 4
  ..wins = 21
  ..losses = 4
  ..pais = 'Croacia';

Manager _mgr({int avances = 7}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'WOW');
  final yo = _f('Leo Navarro', 'Relámpago')
    ..rank = 3
    ..wins = 16
    ..losses = 2
    ..winStreak = 5
    ..pais = 'España';
  const rivales = ['Dario Fontaine', 'Luka Petrek', 'Tomás Ibarra', 'Andrei Volkan', 'Cesar Brando'];
  yo.history.addAll([
    for (final (i, r) in rivales.indexed)
      FightRecord(
          opponentName: r, result: 'W', method: ['KO', 'SUB', 'DEC', 'TKO', 'KO'][i], round: i % 3 + 1, leagueName: l.name),
  ]);
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 186000
    ..mercadoVivo = false
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse;
  yo.socialMediaFollowers = 412000;
  m.currentLeagueOffer = null;
  m.currentOffer = null;
  m.pendingEvent = null;
  m.fatigue = 18;
  m.scheduledFight = ScheduledFight(_rival(), m.week + avances, m.month, m.year, 24000);
  m.campTrainSkills
    ..clear()
    ..addAll([kJab, kMovimiento]);
  yo
    ..masaMagraKg = limiteKg(yo.weightClass) * 0.93
    ..techoMagraKg = limiteKg(yo.weightClass)
    ..currentWeightKg = limiteKg(yo.weightClass) * 1.03;
  return m;
}

Future<void> _montar(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(1080, 1920);
  t.view.devicePixelRatio = 2.7;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(
      key: _marco,
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontFamily: 'Roboto', fontFamilyFallback: kEmojiIconFallback),
        child: IdiomaScope(idioma: appLang, child: hijo!),
      ),
    ),
    home: home,
  ));
  await _esperar(t);
}

Future<void> _esperar(WidgetTester t, [int n = 6]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _foto(WidgetTester t, String nombre) async {
  expect(t.takeException(), isNull, reason: nombre);
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2.7);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('docs/store/capturas/$_idioma').createSync(recursive: true);
    File('docs/store/capturas/$_idioma/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Finder _cta(String texto) => find.byWidgetPredicate((w) => w is CtaButton && w.label == texto);

void main() {
  setUpAll(() async {
    if (_activo) await _fuentes();
  });

  for (final idioma in kIdiomas) {
    group(idioma, () {
      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        await setLang(idioma);
        _idioma = idioma;
        ServicioPaquetes.instancia.reiniciarParaTest();
        NameOverrides.ponerCapa(CapaDeNombres.vacia);
        NameOverrides.aplicarALigas();
      });

      testWidgets('inicio, ficha, gimnasio y móvil', (t) async {
        await _montar(t, HomeScreen(manager: _mgr()));
        await _foto(t, '1-cartel');
        Future<void> pestana(IconData icono) async {
          await t.tap(find.byIcon(icono).last);
          await _esperar(t);
        }

        await pestana(Icons.person);
        await _foto(t, '4-ficha');
        await pestana(Icons.fitness_center);
        await _foto(t, '5-gimnasio');
        await t.tap(find.byKey(const Key('botonMovil')));
        await _esperar(t, 8);
        await _foto(t, '6-movil');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);

      testWidgets('la pelea', (t) async {
        PromoSkin.setLeague('WOW');
        await _montar(t, FightScreen(
          playerFighter: _mgr().currentFighter,
          opponentFighter: _rival(),
          cartel: 'WOW 23  ·  Estelar',
        ));
        await _foto(t, '2-cara-a-cara');
        await t.tap(_cta('Que suene la campana'));
        await _esperar(t);
        // Hasta el primer descanso, que enseña la esquina; si acaba antes, se queda el final.
        for (int i = 0; i < 6; i++) {
          if (_cta('Siguiente minuto').evaluate().isEmpty) break;
          if (i > 0 && find.byIcon(Icons.air).evaluate().isNotEmpty) break;
          await t.tap(_cta('Siguiente minuto'), warnIfMissed: false);
          await _esperar(t, 14);
        }
        await _foto(t, '3-combate');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);

      testWidgets('cuatro maneras de jugar', (t) async {
        PromoSkin.setLeague(null);
        await _montar(t, const CharacterCreationScreen());
        await _foto(t, '7-cuatro-modos');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);
    });
  }
}
