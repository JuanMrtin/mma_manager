// Las pantallas para la ficha de Google Play, en los tres idiomas y en móvil,
// tableta de 7 y de 10 pulgadas: las de verdad del juego, con los nombres que se
// publican (sin el paquete de los reales) y peleadores inventados. No corre en la
// batería:
//   CAPTURAS=1 FLUTTER_ROOT=C:/dev/flutter flutter test test/capturas_tienda_test.dart
// Deja los PNG en build/capturas/crudas/<aparato>/<idioma>/, con los trozos que se
// destacan; las compone `python -X utf8 tool/tienda/build_capturas.py`.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mesa_negociacion.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/paquetes.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/widgets/mma_fighter_card.dart';
import 'package:mma_manager/widgets/selector_de_rol.dart';
import 'package:mma_manager/widgets/tx.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _activo = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();
String _idioma = 'es';

/// Los aparatos: píxeles y densidad.
const Map<String, (Size, double)> _aparatos = {
  'movil': (Size(1080, 2280), 2.7),
  'tableta7': (Size(1200, 1920), 2.0),
  'tableta10': (Size(1600, 2560), 2.4),
};
String _aparato = 'movil';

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
    ..kos = 9
    ..subs = 4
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
  m.tiron = 64;
  m.socialNewsFeed.clear();
  m.socialFeed.clear();
  m.noticias.clear();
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
  t.view.physicalSize = _aparatos[_aparato]!.$1;
  t.view.devicePixelRatio = _aparatos[_aparato]!.$2;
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

/// La pantalla, y el trozo [destaca] en píxeles de la foto.
Future<void> _foto(WidgetTester t, String nombre, {Finder? destaca}) async {
  expect(t.takeException(), isNull, reason: nombre);
  final double d = _aparatos[_aparato]!.$2;
  Rect? r;
  if (destaca != null) {
    for (final e in destaca.evaluate()) {
      final caja = e.renderObject! as RenderBox;
      final Rect suyo = caja.localToGlobal(Offset.zero) & caja.size;
      r = r == null ? suyo : r.expandToInclude(suyo);
    }
  }
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: d);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    final String carpeta = 'build/capturas/crudas/$_aparato/$_idioma';
    Directory(carpeta).createSync(recursive: true);
    File('$carpeta/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    File('$carpeta/$nombre.json').writeAsStringSync(
        jsonEncode(r == null ? null : [for (final v in [r.left, r.top, r.width, r.height]) (v * d).round()]));
  });
}

bool _hayTexto(WidgetTester t, RegExp que) =>
    find.byWidgetPredicate((w) => w is RichText && que.hasMatch(w.text.toPlainText())).evaluate().isNotEmpty;

Finder _cta(String texto) => find.byWidgetPredicate((w) => w is CtaButton && w.label == texto);

void main() {
  setUpAll(() async {
    if (_activo) await _fuentes();
  });

  for (final aparato in _aparatos.keys) {
  for (final idioma in kIdiomas) {
    group('$aparato $idioma', () {
      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        await setLang(idioma);
        _idioma = idioma;
        _aparato = aparato;
        ServicioPaquetes.instancia.reiniciarParaTest();
        NameOverrides.ponerCapa(CapaDeNombres.vacia);
        NameOverrides.aplicarALigas();
      });

      testWidgets('inicio, ficha, gimnasio y móvil', (t) async {
        await _montar(t, HomeScreen(manager: _mgr()));
        await _foto(t, 'cartel', destaca: find.byType(FightPoster));
        Future<void> pestana(IconData icono) async {
          await t.tap(find.byIcon(icono).last);
          await _esperar(t);
        }

        await pestana(Icons.person);
        await _foto(t, 'ficha', destaca: find.byType(MmaRadarChartWidget));
        await pestana(Icons.fitness_center);
        await _foto(t, 'gimnasio');
        await t.tap(find.byKey(const Key('botonMovil')));
        await _esperar(t, 8);
        await _foto(t, 'movil');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);

      testWidgets('la pelea', (t) async {
        PromoSkin.setLeague('WOW');
        // Una que vas ganando y llega al descanso.
        for (int intento = 0; intento < 25; intento++) {
          final yo = _mgr().currentFighter
            ..striking = 95
            ..takedownDefense = 95;
          await _montar(t, FightScreen(
            key: UniqueKey(),
            playerFighter: yo,
            opponentFighter: _rival()..chin = 99,
            cartel: 'WOW 23  ·  Estelar',
          ));
          await t.tap(_cta('Que suene la campana'));
          await _esperar(t);
          for (int i = 0; i < 6; i++) {
            if (_cta('Siguiente minuto').evaluate().isEmpty) break;
            if (i > 0 && find.byIcon(Icons.air).evaluate().isNotEmpty) break;
            await t.tap(_cta('Siguiente minuto'), warnIfMissed: false);
            await _esperar(t, 14);
          }
          final bool bien = find.byIcon(Icons.air).evaluate().isNotEmpty && find.text('10 - 9').evaluate().isNotEmpty &&
              !_hayTexto(t, RegExp('sangr|blood|sangue| corte | cut ', caseSensitive: false));
          if (bien || intento == 24) {
            await _foto(t, 'combate', destaca: find.byWidgetPredicate((w) => w is SizedBox && w.height == 72));
            break;
          }
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 3));
        }
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);

      testWidgets('la mesa de negociación', (t) async {
        final m = _mgr()
          ..scheduledFight = null
          ..currentLeague = null
          ..fightsLeftOnContract = 0;
        final l = availableLeagues.firstWhere((x) => x.acronym == 'GWR');
        m.currentLeagueOffer = LeagueOffer(l, 4, l.basePurse);
        await _montar(t, MesaNegociacionScreen(manager: m));
        await _foto(t, 'negocia',
            destaca: find.ancestor(of: find.textContaining('%'), matching: find.byType(IntrinsicHeight)).first);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);

      testWidgets('tu velada', (t) async {
        final m = Manager(name: 'P', currentFighter: _f('Leo Navarro', 'Relámpago')..age = 34)
          ..initGlobalFighters(generateDatabase())
          ..isProfessional = true
          ..isRetired = true
          ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
          ..money = 600000
          ..mercadoVivo = false;
        m.empezarComoPromotor();
        m.segundaVida!.promotora!.prestigio = 50;
        m.meterEnLaCaja(300000);
        // Los fichados, con nombres inventados para la foto.
        const nombres = ['Dario Fontaine', 'Luka Petrek', 'Tomás Ibarra', 'Andrei Volkan', 'Cesar Brando', 'Iker Salas',
            'Marko Vidak', 'Bruno Teles'];
        final fichados = [
          for (final f in m.mundo)
            if (f.weightClass == 'Lightweight (155 lbs)' && f.age <= 32 && f.wins + f.losses > 0 && m.porQueNoFirma(f) == null)
              f,
        ].take(8).toList();
        for (final (i, f) in fichados.indexed) {
          f.name = nombres[i];
          m.fichar(f);
        }
        m.usarLaPropuesta();
        await _montar(t, DespuesScreen(manager: m, rolInicial: Rol.promotora));
        await t.tap(find.byKey(const Key('pagina-Eventos')));
        await _esperar(t, 4);
        final lista =
            find.descendant(of: find.byKey(const Key('listaPromotora')), matching: find.byType(Scrollable)).first;
        await t.scrollUntilVisible(find.byKey(const Key('fecha-14')), 300, scrollable: lista);
        await t.pump(const Duration(milliseconds: 300));
        await t.tap(find.byKey(const Key('fecha-14')));
        await t.pump(const Duration(milliseconds: 300));
        await t.ensureVisible(find.byKey(const Key('celebrarEvento')));
        await t.pump(const Duration(milliseconds: 300));
        await t.tap(find.byKey(const Key('celebrarEvento')));
        await _esperar(t, 6);
        await t.drag(lista, const Offset(0, 3000));
        await _esperar(t, 3);
        await _foto(t, 'promotora');
        await t.tap(find.byKey(const Key('irAlEvento')));
        await _esperar(t, 12);
        await _foto(t, 'noche',
            destaca: find.ancestor(of: find.text('VS').last, matching: find.byType(AnimatedContainer)).first);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);

      testWidgets('cuatro maneras de jugar', (t) async {
        PromoSkin.setLeague(null);
        await _montar(t, const CharacterCreationScreen());
        await _foto(t, 'modos');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      }, skip: !_activo);
    });
  }
  }
}
