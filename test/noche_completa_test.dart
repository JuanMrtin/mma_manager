// Una noche entera por la pantalla real: pesaje, campana, pelea, resultado y rueda
// de prensa, ganando el cinturón. Cada pieza tiene su test; este comprueba que se
// encadenan y que lo que se anota al final es lo que se vio.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/compras.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/promo_skin.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _noche() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: 28, weightClass: _peso,
    striking: 90, grappling: 90, submissions: 90, takedownDefense: 90,
    power: 90, cardio: 90, chin: 90, discipline: 80,
    injuryProneness: 90, fightIq: 90, charisma: 70,
  )
    ..rank = 1
    ..wins = 12
    ..losses = 1;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 100000
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  final campeon = m.getLeagueRanking(l).firstWhere((f) => f.rank == 0);
  campeon
    ..striking = 30
    ..power = 30
    ..chin = 30
    ..cardio = 30
    ..grappling = 30
    ..takedownDefense = 30
    ..fightIq = 30;
  m.scheduledFight = ScheduledFight(campeon, m.week, m.month, m.year, 180000);
  // Un corte pequeño: el pesaje se da siempre, sin hospital.
  yo
    ..masaMagraKg = limiteKg(_peso) * 0.93
    ..techoMagraKg = limiteKg(_peso)
    ..currentWeightKg = limiteKg(_peso) * 1.02;
  return m;
}

final GlobalKey _marco = GlobalKey();

/// Con CAPTURAS=1, cómo se ve (build/capturas/noche/).
Future<void> _foto(WidgetTester t, String nombre) async {
  if (Platform.environment['CAPTURAS'] == null) return;
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 1.2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/noche').createSync(recursive: true);
    File('build/capturas/noche/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _fuentes() async {
  if (Platform.environment['CAPTURAS'] == null) return;
  for (final (familia, rutas) in [
    ('Oswald', [for (final a in ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Oswald-$a.ttf']),
    ('Roboto', [for (final a in ['Regular', 'Medium', 'Bold']) 'assets/fonts/Roboto-$a.ttf']),
    ('MaterialIcons', ['${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']),
  ]) {
    final loader = FontLoader(familia);
    for (final r in rutas) {
      loader.addFont(Future.value(ByteData.sublistView(File(r).readAsBytesSync())));
    }
    await loader.load();
  }
}

Future<void> _espera(WidgetTester t) async {
  for (int i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
}

Future<void> _toca(WidgetTester t, String texto) async {
  final f = find.textContaining(texto);
  expect(f, findsWidgets, reason: 'no encuentro "$texto"');
  await t.tap(f.last, warnIfMissed: false);
  await _espera(t);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fuentes);
  setUp(() async {
    SharedPreferences.setMockInitialValues({'mma_compras_permanentes': <String>['vip_sin_anuncios']});
    await Compras.instancia.cargar();
  });
  tearDown(() => Compras.instancia.reiniciar());

  testWidgets('ganar el cinturón, del pesaje a la rueda de prensa', (t) async {
    t.view.physicalSize = const Size(1200, 2400);
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    PromoSkin.setLeague('UFA');

    final m = _noche();
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.theme,
      builder: (ctx, c) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(disableAnimations: true),
        child: RepaintBoundary(key: _marco, child: c!),
      ),
      home: HomeScreen(manager: m),
    ));
    await _espera(t);

    await _toca(t, 'IR AL PESAJE');
    await _toca(t, 'CARGA DE AGUA');
    await _foto(t, '0_pesaje');
    await _toca(t, 'SUBIR A LA BÁSCULA');
    await _foto(t, '0_pesaje_hecho');
    // El resultado del pesaje se enseña: antes no se veía si habías dado el peso.
    expect(find.textContaining('Pesas'), findsNothing);
    expect(find.text('PESAJE OFICIAL'), findsOneWidget);
    expect(find.textContaining('Das el peso'), findsOneWidget);
    // A veces es el rival quien no da el peso: se pelea igualmente.
    if (find.text('PELEAR IGUALMENTE').evaluate().isNotEmpty) await _toca(t, 'PELEAR IGUALMENTE');
    await _toca(t, 'ENTENDIDO');
    await _toca(t, 'A PELEAR!');
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining(RegExp('a 5 asaltos', caseSensitive: false)), findsWidgets,
        reason: 'un título se anuncia a cinco asaltos');
    await _foto(t, '1_cara');
    await _toca(t, 'CAMPANA');

    // Si el rival se lesiona, la pelea se para a preguntar qué haces.
    final medico = find.text('PEDIR QUE LO MIRE EL MÉDICO');
    bool sigue() => find.text('SIGUIENTE MINUTO').evaluate().isNotEmpty || medico.evaluate().isNotEmpty;
    for (int i = 0; i < 44 && sigue(); i++) {
      await t.tap(medico.evaluate().isNotEmpty ? medico : find.text('SIGUIENTE MINUTO'), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 250));
      await t.pump(const Duration(seconds: 2));
    }
    await _foto(t, '2_telon');
    await _toca(t, 'VER EL RESULTADO');
    await t.pump(const Duration(seconds: 1));

    if (find.text('VER LA TARJETA OFICIAL').evaluate().isNotEmpty) {
      await _toca(t, 'VER LA TARJETA OFICIAL');
    }
    await t.pump(const Duration(seconds: 4));

    await _foto(t, '3_resultado');
    expect(find.text('VICTORIA'), findsOneWidget);
    // El bonus de la noche (aquí, con VIP: sin anuncio), y solo una vez.
    final int dinero = m.money;
    await t.ensureVisible(find.byKey(const Key('bonusDeLaNoche')));
    await t.pump();
    await t.tap(find.byKey(const Key('bonusDeLaNoche')));
    await _espera(t);
    expect(m.money, greaterThan(dinero));
    expect(find.byKey(const Key('bonusDeLaNoche')), findsNothing);
    expect(m.pausasVividas, 1);
    await _toca(t, 'CONTINUAR');

    expect(find.text('RUEDA DE PRENSA'), findsOneWidget, reason: 'ganar un cinturón es noticia');
    await t.tap(find.textContaining('Esto no ha hecho más que empezar'));
    await _espera(t);
    expect(find.textContaining('quiere ser un campeón activo'), findsOneWidget);
    await _toca(t, 'CONTINUAR');

    expect(find.text('RUEDA DE PRENSA'), findsNothing);
    final yo = m.currentFighter;
    expect(yo.rank, 0);
    expect(yo.history.first.porTitulo, isTrue);
    expect(m.historiaDelCinturon('UFA', _peso).first.nombre, yo.name);
    expect(m.socialNewsFeed.first, contains('campeón activo'));

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
