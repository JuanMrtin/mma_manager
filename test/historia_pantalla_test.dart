// La vitrina, la ficha de cada pieza y la historia del MMA, en pantalla
// (lib/vitrina_screen.dart y lib/historia_del_mma_screen.dart), a 360 y en los
// tres idiomas. Con CAPTURAS=1 deja PNG en build/capturas/historia.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/eternos.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/historia_del_mma_screen.dart';
import 'package:mma_manager/historia_escenas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/mi_vida_screen.dart';
import 'package:mma_manager/phone/app_prensa.dart';
import 'package:mma_manager/phone/reportaje_ui.dart';
import 'package:mma_manager/premios.dart';
import 'package:mma_manager/reportajes.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vitrina.dart';
import 'package:mma_manager/vitrina_screen.dart';
import 'package:mma_manager/widgets/cinturon_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'reportajes_test.dart' show conHistoria, loDejanCinco;

final bool _capturas = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();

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
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())))).load();
  }
}

/// Una carrera con de todo: dos cinturones, un torneo, medallas y noches.
Future<Manager> _abrir() async {
  sembrarAzar(3);
  final bytes = File('test/partidas/v8/campeon.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!..pendingEvent = null;
  m.asegurarLosTuyos();
  final f = m.currentFighter;
  final gente = [for (final x in m.mundo) if (x.weightClass == f.weightClass && x.name != f.name && x.rank < 20) x];
  void reina(String org, List<(Fighter, int, int, int)> l, {String? peso}) {
    final String w = peso ?? f.weightClass, k = '${org}_$w';
    m.historiaTitulos[k] = [];
    Fighter? antes;
    for (final (quien, hace, dura, df) in l) {
      final int d = m.mesDeHoy - hace, h = dura == 0 ? 0 : d + dura;
      m.historiaTitulos[k]!.add(Reinado(nombre: quien.name, desdeAno: d ~/ 12, desdeMes: d % 12 + 1, hastaAno: h ~/ 12, hastaMes: h == 0 ? 0 : h % 12 + 1, defensas: df));
      m.recordar(TipoDeHecho.titulo, quien: [quien, ?antes], org: org, peso: w, ano: d ~/ 12, mes: d % 12 + 1, importancia: 4, datos: {'df': df, 'm': 'KO'});
      if (dura == 0) m.leagueChampions[k] = LeagueChampion(org, w, quien.name, defenses: df, monthWon: d % 12 + 1, yearWon: d ~/ 12);
      antes = quien;
    }
  }

  FightRecord noche(Fighter r, int hace, {String org = 'UFA', bool t = true, String met = 'KO', String bono = '', double nota = 8, String res = 'W'}) {
    final int c = m.mesDeHoy - hace;
    final l = availableLeagues.firstWhere((l) => l.acronym == org);
    return FightRecord(opponentName: r.name, result: res, method: met, round: 2, leagueName: l.name, ano: c ~/ 12, mes: c % 12 + 1, porTitulo: t, bono: bono, nota: nota, evento: '${l.siglas} ${300 - hace}', lugar: 'Madrid, España');
  }

  f.history
    ..clear()
    ..addAll([
      noche(gente[4], 3, met: 'DEC'),
      noche(gente[3], 9, bono: 'Actuación de la noche', nota: 9.8),
      noche(gente[2], 14, bono: 'Pelea de la noche', met: 'SUB'),
      noche(gente[1], 26, res: 'L'),
      noche(gente[5], 34, met: 'SUB'),
      noche(gente[1], 40),
      noche(gente[6], 60, org: 'PFC', met: 'SUB'),
      noche(gente[7], 70, org: 'PFC'),
      noche(gente[8], 90, org: 'CBC', t: false),
      noche(gente[9], 100, org: 'CBC', t: false, met: 'DEC'),
    ]);
  f
    ..wins = 24
    ..titleWins = 3
    ..socialMediaFollowers = 900000;
  reina('UFA', [(gente[0], 100, 40, 5), (gente[1], 60, 20, 1), (f, 40, 14, 1), (gente[1], 26, 12, 0), (f, 14, 0, 2)]);
  reina('PFC', [(gente[7], 90, 20, 1), (f, 70, 22, 1), (gente[6], 48, 0, 4)]);
  m.palmares.addAll([
    PremioGanado(m.year - 2, 'Peleador del año'), PremioGanado(m.year - 1, 'KO del año'), PremioGanado(m.year - 6, 'Campeón de la temporada de la PFC'),
    PremioGanado(m.year - 1, 'Número 1 libra por libra'), PremioGanado(m.year - 9, 'Campeón de España'),
  ]);
  m.medallasDeGrappling.addAll(['oro|Open de Madrid|${m.year - 8}', 'plata|Europeo de grappling|${m.year - 7}']);
  // El muro, con nombres.
  m.losEternos;
  final x = [for (final g in gente.skip(10).take(5)) m.idDe(g)];
  m.eternos.dentro.addAll([
    Eterno(x[0], kMuroDelMma, m.year - 2, porcentaje: 88, razones: const [Criterio.titulos, Criterio.rivales, Criterio.defensas], presenta: gente[2].name),
    Eterno(x[1], kMuroDelMma, m.year - 1, porcentaje: 68, intentos: 5, razones: const [Criterio.ensenar, Criterio.longevidad]),
  ]);
  m.eternos
    ..proponer(Candidato(x[2], kMuroDelMma, fin: m.year - 5, meritos: const Meritos({Criterio.titulos: 50}), votos: [(m.year - 1, 58)]))
    ..proponer(Candidato(x[3], kMuroDelMma, fin: m.year - 2, meritos: const Meritos({Criterio.titulos: 40})));
  m.linajes
    ..unir(x[0], m.tuId, m.mesDeHoy - 120, donde: 'La Nave', titulo: 'UFA|${f.weightClass}|${m.year - 3}')
    ..unir(x[1], x[0], m.mesDeHoy - 300, donde: 'La Nave', titulo: 'UFA|${f.weightClass}|${m.year - 14}')
    ..unir(x[0], m.idDe(gente[1]), m.mesDeHoy - 90, donde: 'La Nave', titulo: 'UFA|${f.weightClass}|${m.year - 5}');
  m.laHistoria.hallazgos.add(Hallazgo(TipoDeHallazgo.seLoDevolvio, m.tuId, b: m.idDe(gente[1]), org: 'UFA', cuando: m.mesDeHoy - 2));
  m.ponerAlDiaLaVitrina();
  return m;
}

Future<void> _pon(WidgetTester tester, Widget w, {double alto = 640}) async {
  tester.view
    ..physicalSize = Size(360 * 2, alto * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.theme,
    debugShowCheckedModeBanner: false,
    builder: (_, child) => RepaintBoundary(key: _marco, child: child),
    home: w,
  ));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _foto(WidgetTester tester, String nombre) async {
  if (!_capturas) return;
  for (int i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 150));
  }
  await tester.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('build/capturas/historia/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(d!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_fuentes);
  tearDown(() {
    setLang('es');
    sembrarAzar(null);
  });

  testWidgets('la vitrina y lo que eres, en tres idiomas y a 360', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    for (final lang in ['es', 'en', 'pt']) {
      setLang(lang);
      await _pon(tester, VitrinaScreen(key: ValueKey(lang), manager: m), alto: lang == 'es' ? 1500 : 640);
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'pared');
      await tester.tap(find.byKey(const Key('vitrina_eres')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'eres');
      await tester.tap(find.byKey(const Key('vitrina_pelicula')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'pelicula');
    }
  });

  testWidgets('la vitrina con filtros', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    for (final lang in ['en', 'pt', 'es']) {
      setLang(lang);
      await _pon(tester, VitrinaScreen(key: ValueKey('f$lang'), manager: m), alto: lang == 'es' ? 1150 : 640);
      await tester.ensureVisible(find.byKey(const Key('vitrina_filtrar')));
      await tester.tap(find.byKey(const Key('vitrina_filtrar')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('filtro_ano')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: lang);
    }
    final int antes = find.byType(PiezaPintada).evaluate().length;
    await tester.ensureVisible(find.text('Lo grande').first);
    await tester.tap(find.text('Lo grande').first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PiezaPintada).evaluate().length, lessThanOrEqualTo(antes));
    expect(tester.takeException(), isNull);
    await _foto(tester, 'filtros');
  });

  testWidgets('los reportajes: la sección de Prensa y cada uno por dentro', (tester) async {
    final m = (await tester.runAsync(conHistoria))!;
    loDejanCinco(m);
    final uno = {for (final (r, _) in m.temas) r.tipo: r};
    expect(uno.keys.toSet(), TipoDeReportaje.values.toSet());
    final Reportaje e = uno[TipoDeReportaje.entrevista]!;
    uno[TipoDeReportaje.entrevista] = Reportaje(e.tipo, a: e.a, b: e.b, org: e.org, peso: e.peso, donde: e.donde, desde: e.desde, hasta: e.hasta, cuando: m.mesDeHoy, voz: TuVoz.verdad);
    uno.values.forEach(m.publicarReportaje);
    for (final lang in ['en', 'pt', 'es']) {
      setLang(lang);
      await _pon(tester, Scaffold(body: AppPrensa(key: ValueKey(lang), manager: m)), alto: lang == 'es' ? 1000 : 640);
      await tester.ensureVisible(find.byKey(const Key('seccionPrensa-aFondo')));
      await tester.tap(find.byKey(const Key('seccionPrensa-aFondo')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FilaReportaje), findsWidgets);
      expect(tester.takeException(), isNull, reason: lang);
      if (lang == 'es') await _foto(tester, 'a_fondo');
      for (final r in uno.values) {
        await _pon(tester, PaginaReportaje(m, r, key: ValueKey('$lang${r.huella}')), alto: lang == 'es' ? 1100 : 640);
        expect(tester.takeException(), isNull, reason: '$lang ${r.tipo}');
        if (lang == 'es') await _foto(tester, 'reportaje_${r.tipo.name}');
      }
    }
  });

  testWidgets('la ficha de cada pieza', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    final l = m.vitrina.enOrden(m.mesDeHoy, de: m.tuId);
    expect({for (final p in l) p.tipo}, TipoDePieza.values.toSet());
    for (final p in l) {
      for (final lang in ['es', 'en', 'pt']) {
        setLang(lang);
        await _pon(tester, FichaDePieza(m, p, key: ValueKey('$lang${p.id}')), alto: lang == 'es' ? 1150 : 640);
        expect(tester.takeException(), isNull, reason: p.id);
        if (lang == 'es' && p == l.first) await _foto(tester, 'ficha');
      }
    }
  });

  testWidgets('la historia: el muro, las épocas, las escuelas, la crónica y el cara a cara', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    for (final p in PaginaDeHistoria.values) {
      for (final lang in ['en', 'pt', 'es']) {
        setLang(lang);
        await _pon(tester, HistoriaDelMmaScreen(key: ValueKey('$lang$p'), manager: m, pagina: p), alto: lang == 'es' ? 1150 : 640);
        expect(tester.takeException(), isNull, reason: '$lang $p');
      }
      await _foto(tester, p.name);
    }
  });

  testWidgets('un cinturón por promotora: ninguno igual y ninguno se sale', (tester) async {
    final ligas = availableLeagues.where((l) => l.prestige >= 25).take(12).toList();
    await _pon(
        tester,
        Scaffold(
          backgroundColor: AppColors.bg,
          body: Wrap(spacing: 10, runSpacing: 14, children: [
            for (final (i, l) in ligas.indexed)
              PiezaPintada(
                  Pieza(id: 'c$i', tipo: TipoDePieza.cinturon, nombre: l.name, de: 1, cuando: 0, org: l.acronym, peso: 'Lightweight (155 lbs)', ambito: ambitoDeLaLiga(l.prestige),
                      reinados: [ReinadoTuyo(desde: 1, hasta: 2, cuantas: i)]),
                  ancho: 170),
          ]),
        ),
        alto: 620);
    expect(tester.takeException(), isNull);
    await _foto(tester, 'cinturones');
  });

  testWidgets('las decisiones de la historia, como se ven', (tester) async {
    final m = (await tester.runAsync(_abrir))!;
    m.eternos.elegidos.add(Eterno(m.tuId, 'UFA', m.year, porcentaje: 82));
    await _pon(tester, Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => ensenarDecision(c, m), child: const Text('ver'))))), alto: 640);
    for (final (n, e) in [('presenta', m.escenaDeHoy(Random(1))), ('museo', m.escenaDeLaHistoria(EscenaDeLaHistoria.elMuseo, Random(1)))]) {
      if (n == 'museo') m.pendingEvent = null;
      m.pendingEvent = e ?? (throw n);
      await tester.tap(find.text('ver'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
      await _foto(tester, 'caso_$n');
      final String op = traducir(m.pendingEvent!.opcion(0));
      await tester.tap(find.text(op.toUpperCase()).evaluate().isNotEmpty ? find.text(op.toUpperCase()) : find.text(op));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.text('ENTENDIDO'));
      await tester.pump(const Duration(milliseconds: 700));
    }
  });
}
