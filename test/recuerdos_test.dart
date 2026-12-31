// Los carteles y los mapas de «Tu carrera». Con CAPTURAS=1 deja las fotos en
// build/capturas/recuerdos/.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/recuerdos_de_carrera.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/widgets/recuerdos_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

Future<void> _esperar(WidgetTester t, [int n = 10]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

FightRecord _pelea(String rival, String resultado, String como, int asalto, String lugar, {int ano = 2026, int mes = 1, bool titulo = false, String evento = ''}) =>
    FightRecord(
        opponentName: rival, result: resultado, method: como, round: asalto, leagueName: 'AFL',
        ano: ano, mes: mes, porTitulo: titulo, lugar: lugar, evento: evento);

EstadisticasPelea _stats(List<int> dados, List<int> recibidos) => EstadisticasPelea(
    golpes: 40, golpesLanzados: 80, derribos: 1, derribosIntentados: 2, caidas: 0, sumisiones: 0, controlSeg: 60,
    golpesRival: 30, golpesLanzadosRival: 70, derribosRival: 0, derribosIntentadosRival: 1, caidasRival: 0, sumisionesRival: 0,
    controlSegRival: 20, zonas: dados, zonasRival: recibidos);

void main() {
  setUpAll(fuentesDeVerdad);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.setTutorialVisto(true);
    Tutorial.instancia.saltar();
  });

  test('las ciudades se cuentan y los golpes se suman', () {
    final ciudades = ciudadesPeleadas([
      _pelea('A', 'W', 'KO', 1, 'Madrid, España'),
      _pelea('B', 'L', 'DEC', 3, 'Madrid, España'),
      _pelea('C', 'W', 'SUB', 2, 'Londres, Reino Unido'),
      _pelea('D', 'W', 'DEC', 3, ''),
    ]);
    expect(ciudades.map((c) => c.ciudad), ['Madrid', 'Londres']);
    expect(ciudades.first.ganadas, 1);
    expect(ciudades.first.perdidas, 1);

    final st = _stats([5, 3, 2], [1, 1, 1]);
    final g = golpesPorZona([
      _pelea('A', 'W', 'KO', 1, '')..stats = st,
      _pelea('B', 'W', 'KO', 1, '')..stats = st,
      _pelea('C', 'W', 'KO', 1, ''),
    ]);
    expect(g.peleas, 2);
    expect(g.dados, [10, 6, 4]);
    expect(g.recibidos, [2, 2, 2]);

    // Se guardan y vuelven; las de antes, sin zonas, no se cuentan.
    final vuelta = EstadisticasPelea.fromJson(st.toJson())!;
    expect(vuelta.zonas, [5, 3, 2]);
    expect(vuelta.zonasRival, [1, 1, 1]);
    expect(st.delRival.zonas, [1, 1, 1]);
  });

  test('cada ciudad donde se puede pelear tiene su sitio en el mapa', () {
    final Set<String> ciudades = {
      for (final f in ['lib/sede.dart', 'lib/sedes_de_deportes.dart', 'lib/disciplinas.dart'])
        for (final x in RegExp(r"Sede\('([^']+)'|ciudad: '([^']+)'").allMatches(File(f).readAsStringSync())) x.group(1) ?? x.group(2)!,
    };
    expect(ciudades.length, greaterThan(80));
    expect(ciudades.where((c) => !kCoordenadas.containsKey(c)), isEmpty);
  });

  testWidgets('la pared de carteles y los mapas', (t) async {
    t.view.physicalSize = const Size(1080, 1920);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final m = carreraConDinero();
    m.currentFighter.history
      ..clear()
      ..addAll([
        _pelea('Alexander Volkov Fernández', 'W', 'KO', 1, 'Madrid, España', mes: 11, titulo: true, evento: 'AFL Madrid 12: Fernández vs. Prueba'),
        _pelea('Joe Smith', 'L', 'DEC', 3, 'Las Vegas, Estados Unidos', mes: 8),
        _pelea('Kenji Sato', 'D', 'DEC', 3, 'Tokio, Japón', mes: 5),
        _pelea('Paulo Lima', 'W', 'SUB', 2, 'Río de Janeiro, Brasil', mes: 2),
        _pelea('Viejo Rival', 'W', 'TKO', 2, '', ano: 0, mes: 0),
      ]);
    m.currentFighter.history[0].stats = _stats([31, 14, 9], [8, 12, 4]);
    m.currentFighter.history[1].stats = _stats([12, 5, 6], [22, 7, 15]);

    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: enmarcada, home: HomeScreen(manager: m)));
    await _esperar(t);

    Future<void> toca(Finder f) async {
      await t.ensureVisible(f);
      await _esperar(t, 2);
      await t.tap(f);
      await _esperar(t);
    }

    await toca(find.text('PELEADOR').last);
    await t.scrollUntilVisible(find.byKey(const Key('entradaCarrera')), 300, scrollable: find.byType(Scrollable).first);
    await toca(find.byKey(const Key('entradaCarrera')));
    await toca(find.byKey(const Key('carrera_carteles')));
    expect(find.byType(CartelDeRecuerdo), findsWidgets);
    await foto(t, 'recuerdos', '01_carteles');
    expect(t.takeException(), isNull);

    await toca(find.byKey(const Key('carrera_mapas')));
    expect(find.byType(MapaDelMundo), findsOneWidget);
    await foto(t, 'recuerdos', '02_mapas');
    expect(t.takeException(), isNull);
    await t.scrollUntilVisible(find.text('DÓNDE PEGAS Y TE PEGAN'), 300, scrollable: find.byType(Scrollable).last);
    await t.drag(find.byType(Scrollable).last, const Offset(0, -260));
    await _esperar(t);
    await foto(t, 'recuerdos', '03_golpes');
    expect(t.takeException(), isNull);
  });
}
