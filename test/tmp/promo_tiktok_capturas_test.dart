// Temporal: las pantallas del vídeo promocional de TikTok (campana_bestar_mma/04_tiktok).
// Con los nombres que se publican (sin el paquete de los reales) y peleadores
// inventados: Leo Navarro «Relámpago» contra Marko Vidak, en la WOW. No se sube.
//   CAPTURAS=1 FLUTTER_ROOT=C:/dev/flutter flutter test --no-pub test/tmp/promo_tiktok_capturas_test.dart
// Deja los PNG en build/capturas/promo_tiktok/ (360 x 640 dp a 4,5: 1620 x 2880).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/desarrollo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/firma.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/paquetes.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';
import 'package:mma_manager/widgets/tx.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _activo = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();
const String _dir = 'build/capturas/promo_tiktok';
const double _res = 4.5;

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
      name: n, nickname: apodo, age: 24, weightClass: 'Lightweight (155 lbs)',
      striking: base + 6, grappling: base - 3, submissions: base - 1, takedownDefense: base + 2,
      power: base + 5, cardio: base + 1, chin: base + 3, discipline: 82,
      injuryProneness: 80, fightIq: base + 4, charisma: 76,
    );

Fighter _rival({int base = 79}) => _f('Marko Vidak', 'El Martillo', base: base)
  ..rank = 4
  ..wins = 21
  ..losses = 4
  ..pais = 'Croacia'
  ..age = 29;

Manager _mgr({int avances = 7, int base = 80, int rivalBase = 79}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'WOW');
  final yo = _f('Leo Navarro', 'Relámpago', base: base)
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
  m.fatigue = 12;
  m.tiron = 64;
  m.scheduledFight = ScheduledFight(_rival(base: rivalBase), m.week + avances, m.month, m.year, 24000);
  m.campTrainSkills
    ..clear()
    ..addAll([kJab, kMovimiento]);
  yo
    ..masaMagraKg = limiteKg(yo.weightClass) * 0.93
    ..techoMagraKg = limiteKg(yo.weightClass)
    ..currentWeightKg = limiteKg(yo.weightClass) * 1.03;
  return m;
}

Future<void> _montar(WidgetTester t, Widget home, {bool sinAnimaciones = false}) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (ctx, hijo) => RepaintBoundary(
      key: _marco,
      child: MediaQuery(
        data: MediaQuery.of(ctx).copyWith(disableAnimations: sinAnimaciones),
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontFamily: 'Roboto', fontFamilyFallback: kEmojiIconFallback),
          child: IdiomaScope(idioma: appLang, child: hijo!),
        ),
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

Future<void> _foto(WidgetTester t, String nombre, {double res = _res}) async {
  // Las fotos de las apps (assets en WebP) se descodifican aparte: que estén.
  for (int i = 0; i < 2; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      try {
        await precacheImage((e.widget as Image).image, e);
      } catch (_) {}
    }
  });
  await t.pump(const Duration(milliseconds: 300));
  final dynamic e = t.takeException();
  if (e != null) {
    // ignore: avoid_print
    print('AVISO en $nombre: $e');
  }
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: res);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    final File f = File('$_dir/$nombre.png');
    f.parent.createSync(recursive: true);
    f.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _alCentro(WidgetTester t, Finder f) async {
  await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
  await t.pump();
}

Future<void> _bajar(WidgetTester t, double dy) async {
  await t.drag(find.byType(Scrollable).last, Offset(0, -dy));
  await _esperar(t, 4);
}

Future<void> _pestana(WidgetTester t, String nombre) async {
  await t.tap(find.text(nombre).last);
  await _esperar(t);
}

Future<void> _app(WidgetTester t, String id) async {
  await t.tap(find.byKey(const Key('botonMovil')));
  await _esperar(t, 8);
  final f = find.byKey(Key('app-$id'));
  if (f.evaluate().isEmpty) {
    // ignore: avoid_print
    print('no está la app $id');
    return;
  }
  await t.tap(f.first);
  await _esperar(t, 8);
}

Future<void> _salirDelMovil(WidgetTester t) async {
  final f = find.byKey(const Key('phoneExit'));
  if (f.evaluate().isNotEmpty) {
    await t.tap(f.first);
    await _esperar(t, 6);
  }
}

void main() {
  setUpAll(() async {
    if (_activo) await _fuentes();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await setLang('es');
    ServicioPaquetes.instancia.reiniciarParaTest();
    NameOverrides.ponerCapa(CapaDeNombres.vacia);
    NameOverrides.aplicarALigas();
  });

  testWidgets('la carrera: inicio, prepelea, ficha, desarrollo, gimnasio, ranking y móvil', (t) async {
    PromoSkin.setLeague('WOW');
    addTearDown(() => PromoSkin.setLeague(null));
    final m = _mgr(avances: 7);
    final yo = m.currentFighter;
    yo.initSubSkills();
    m.trainingSessions = 70;
    yo.perkPoints = 2;
    // Un año de fotos del mes: la media sube.
    for (int i = 14; i >= 1; i--) {
      int ano = m.year, mes = m.month - i;
      while (mes < 1) {
        mes += 12;
        ano--;
      }
      final Map<String, int> v = valoresDe(yo);
      m.fotosDelMes.add(FotoDelMes(quien: yo.name, ano: ano, mes: mes, edad: yo.age, valores: {
        for (final e in v.entries) e.key: e.key == 'media' ? e.value - (i * 2) ~/ 3 : e.value - (i * (e.key.length % 4)) ~/ 3,
      }));
    }
    m.money = 2500000;
    m.buildPlayerGym('Forja Norte');
    for (int i = 0; i < 3 && !m.playerGym!.isMaxLevel; i++) {
      m.upgradePlayerGym();
    }
    m.money = 186000;
    m.asegurarVideos();
    await _montar(t, HomeScreen(manager: m));
    await _foto(t, 'a_inicio');

    // El centro de prepelea, desde el cartel.
    await t.tap(find.byType(FightPoster).first);
    await _esperar(t);
    await _foto(t, 'b_prepelea_rival');
    await _bajar(t, 300);
    await _foto(t, 'b_prepelea_rival_abajo');
    await t.tap(find.byKey(const Key('prepelea_preparacion')));
    await _esperar(t, 3);
    await _foto(t, 'b_prepelea_plan');
    await t.tap(find.byKey(const Key('prepelea_noche')));
    await _esperar(t, 3);
    await _foto(t, 'b_prepelea_noche');
    await _bajar(t, 430);
    await _foto(t, 'b_prepelea_noche_2');
    await t.tap(find.byKey(const Key('cerrarPrepelea')));
    await _esperar(t);

    await _pestana(t, 'PELEADOR');
    await _foto(t, 'c_ficha');
    final e = find.byKey(const Key('entradaDesarrollo'));
    await t.scrollUntilVisible(e, 300, scrollable: find.byType(Scrollable).last);
    await _alCentro(t, e);
    await t.tap(e);
    await _esperar(t);
    await _foto(t, 'd_desarrollo_atributos');
    await t.tap(find.byKey(const Key('desarrollo_evolucion')));
    await _esperar(t, 3);
    await _foto(t, 'd_desarrollo_evolucion');
    await t.tap(find.byKey(const Key('desarrollo_potencial')));
    await _esperar(t, 3);
    await _foto(t, 'd_desarrollo_potencial');
    await t.tap(find.byKey(const Key('cerrarDesarrollo')));
    await _esperar(t);

    await _pestana(t, 'GIMNASIO');
    await _foto(t, 'e_gimnasio');
    final g = find.byKey(const Key('tuAcademia'));
    {
      await t.scrollUntilVisible(g, 300, scrollable: find.byType(Scrollable).last);
      await _alCentro(t, g);
      await t.tap(g);
      await _esperar(t);
      await _foto(t, 'e_tu_gimnasio');
      await t.binding.handlePopRoute();
      await _esperar(t);
    }

    await _pestana(t, 'RANKING');
    await _foto(t, 'f_ranking');

    await t.tap(find.byKey(const Key('botonMovil')));
    await _esperar(t, 8);
    await _foto(t, 'g_movil');
    final tubo = find.byKey(const Key('app-tubo'));
    if (tubo.evaluate().isNotEmpty) {
      await t.tap(tubo.first);
      await _esperar(t, 8);
      await _foto(t, 'g_tubo');
    }
    await _salirDelMovil(t);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  }, skip: !_activo, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('la noche: pesaje, combate, victoria y lo que se dice', (t) async {
    PromoSkin.setLeague('WOW');
    addTearDown(() => PromoSkin.setLeague(null));
    Manager? hecho;
    for (int intento = 0; intento < 6 && hecho == null; intento++) {
      final m = _mgr(avances: 0, base: 90, rivalBase: 62);
      await _montar(t, HomeScreen(key: UniqueKey(), manager: m), sinAnimaciones: true);
      Future<void> toca(String texto) async {
        final f = find.textContaining(texto);
        if (f.evaluate().isEmpty) {
          // ignore: avoid_print
          print('no encuentro "$texto"');
          return;
        }
        await _alCentro(t, f.last);
        await t.tap(f.last, warnIfMissed: false);
        await _esperar(t, 5);
      }

      await toca('IR AL PESAJE');
      await toca('CARGA DE AGUA');
      await _foto(t, 'h_pesaje');
      await toca('SUBIR A LA BÁSCULA');
      await _foto(t, 'h_pesaje_hecho');
      if (find.text('PELEAR IGUALMENTE').evaluate().isNotEmpty) await toca('PELEAR IGUALMENTE');
      await toca('ENTENDIDO');
      await toca('A PELEAR!');
      await t.pump(const Duration(seconds: 1));
      await _foto(t, 'i_cartel_pelea');
      await toca('CAMPANA');
      for (int i = 0; i < 40 && find.text('SIGUIENTE MINUTO').evaluate().isNotEmpty; i++) {
        await t.tap(find.text('SIGUIENTE MINUTO'), warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 250));
        await t.pump(const Duration(seconds: 2));
        if (i == 2 || i == 5) await _foto(t, 'i_combate_$i');
      }
      await _foto(t, 'i_combate_final');
      await toca('VER EL RESULTADO');
      await t.pump(const Duration(seconds: 1));
      if (find.text('VER LA TARJETA OFICIAL').evaluate().isNotEmpty) await toca('VER LA TARJETA OFICIAL');
      await t.pump(const Duration(seconds: 4));
      final bool gana = find.textContaining('VICTORIA').evaluate().isNotEmpty &&
          find.textContaining(RegExp('KO|TKO|Sumisi')).evaluate().isNotEmpty;
      // ignore: avoid_print
      print('intento $intento: ${gana ? 'victoria antes del límite' : 'otra cosa'}');
      if (!gana && intento < 5) {
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 6));
        continue;
      }
      await _foto(t, 'j_victoria');
      await t.scrollUntilVisible(find.byKey(const Key('positivosNegativos')), 300, scrollable: find.byType(Scrollable).last);
      await t.pump(const Duration(milliseconds: 300));
      await _foto(t, 'j_victoria_puntos');
      await t.tap(find.byKey(const Key('pospelea_estadisticas')));
      await t.pump(const Duration(milliseconds: 400));
      await _foto(t, 'j_datos');
      await t.scrollUntilVisible(find.byKey(const Key('siluetasDeGolpes')), 300, scrollable: find.byType(Scrollable).last);
      await t.pump(const Duration(milliseconds: 300));
      await _foto(t, 'j_siluetas');
      await t.tap(find.byKey(const Key('pospelea_asaltos')));
      await t.pump(const Duration(milliseconds: 400));
      await _foto(t, 'j_asaltos');
      hecho = m;
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    }
    // Lo que se dice de ti al día siguiente.
    final m = hecho!;
    m.asegurarVideos();
    await _montar(t, HomeScreen(key: UniqueKey(), manager: m));
    await _foto(t, 'k_inicio_tras');
    for (final app in ['prensa', 'redes', 'tubo']) {
      await _app(t, app);
      await _foto(t, 'k_$app');
      await _salirDelMovil(t);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }, skip: !_activo, timeout: const Timeout(Duration(minutes: 8)));

  testWidgets('la creación', (t) async {
    PromoSkin.setLeague(null);
    await _montar(t, const CharacterCreationScreen());
    await _foto(t, 'l_modos');
    final f = find.textContaining('CREAR MI PELEADOR');
    if (f.evaluate().isNotEmpty) {
      await t.tap(f.first);
      await _esperar(t, 8);
      await _foto(t, 'l_crear');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  }, skip: !_activo);

  // El final de la pelea en el resumen animado, fotograma a fotograma (60 por segundo).
  for (final (etiqueta, arma, tipo) in [
    ('ko', ArmaDeFinal.patadaAlta, TipoDeMomento.ko),
    ('sumision', ArmaDeFinal.mataleon, TipoDeMomento.sumisionFinal),
  ]) {
    testWidgets('resumen $etiqueta', (t) async {
      t.view.physicalSize = const Size(360 * 3, 640 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        builder: (c, hijo) => RepaintBoundary(key: _marco, child: hijo!),
        home: ResumenAnimado(
          yo: 'Leo Navarro',
          rival: 'Marko Vidak',
          arma: arma,
          momentos: [MomentoClave(3, '${tipo == TipoDeMomento.ko ? 'KO' : 'Sumisión'} en el asalto 3.', 1, tipo: tipo)],
        ),
      ));
      for (int i = 0; i < 3; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
        await t.pump();
      }
      final Directory dir = Directory('$_dir/resumen_${etiqueta}_x${Platform.environment['RES'] ?? '3'}');
      if (dir.existsSync()) dir.deleteSync(recursive: true);
      dir.createSync(recursive: true);
      final int total = (ResumenAnimado.duracionDe(tipo, arma: arma).inMilliseconds / 1000 * 60).round() + 30;
      final double res = double.parse(Platform.environment['RES'] ?? '3');
      final int desde = int.parse(Platform.environment['DESDE'] ?? '0');
      for (int n = 0; n < total; n++) {
        await t.pump(const Duration(microseconds: 16667));
        if (n < desde) continue;
        await t.runAsync(() async {
          final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final ui.Image img = await boundary.toImage(pixelRatio: res);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          File('${dir.path}/${n.toString().padLeft(5, '0')}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      // ignore: avoid_print
      print('$etiqueta: $total fotogramas');
      await t.pumpWidget(const SizedBox());
    }, skip: !_activo, timeout: const Timeout(Duration(minutes: 20)));
  }
}
