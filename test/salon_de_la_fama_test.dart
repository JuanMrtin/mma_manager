// El salón de la fama con detalle (lib/salon_de_la_fama.dart y su pantalla):
// la ficha que se guarda al retirarse, que sobreviva al guardado y que la
// lista, la ficha y la retirada se pinten sin desbordar a 360 dp.
//
// Con CAPTURAS=1 deja las pantallas en build/capturas/salon/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/career_legacy.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/premios.dart';
import 'package:mma_manager/retirement_screen.dart';
import 'package:mma_manager/salon_de_la_fama.dart';
import 'package:mma_manager/salon_de_la_fama_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

const EstadisticasPelea _st = EstadisticasPelea(
  golpes: 60, golpesLanzados: 120, derribos: 2, derribosIntentados: 4, caidas: 1, sumisiones: 1, controlSeg: 90,
  golpesRival: 40, golpesLanzadosRival: 110, derribosRival: 1, derribosIntentadosRival: 3, caidasRival: 0,
  sumisionesRival: 0, controlSegRival: 30,
);

/// Una carrera larga: AFL, PFC y la UFA, un cinturón de la UFA con defensas,
/// un rival repetido, premios, dinero e historia.
Manager _carrera() {
  final m = Manager(
    name: 'P',
    currentFighter: Fighter(
      name: 'Bartolomé Etxeberria', nickname: 'El Martillo', age: 36,
      weightClass: 'Lightweight (155 lbs)',
      striking: 84, grappling: 78, submissions: 71, takedownDefense: 80,
      power: 88, cardio: 79, chin: 74, discipline: 70,
      injuryProneness: 60, fightIq: 82, charisma: 70,
    ),
  )
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..year = 2040
    ..month = 6;
  final f = m.currentFighter;
  final List<FightRecord> h = [];
  void pelea(String rival, String res, String metodo, int asalto, String liga, int ano,
      {bool titulo = false, String bono = '', double nota = 7.2, int seg = 600}) {
    h.add(FightRecord(
      opponentName: rival, result: res, method: metodo, round: asalto, leagueName: liga,
      ano: ano, mes: 3, porTitulo: titulo, bono: bono, nota: nota, stats: _st, segundos: seg,
    ));
  }
  // De la primera a la última; el historial va al revés.
  for (int i = 0; i < 6; i++) {
    pelea('Rival AFL $i', i == 2 ? 'L' : 'W', i.isEven ? 'KO' : 'DEC', i.isEven ? 1 : 3, 'Ansgard Fighting League', 2027);
  }
  for (int i = 0; i < 5; i++) {
    pelea('Rival PFC $i', 'W', i == 1 ? 'SUB' : 'TKO', 2, 'Pro Fighters Championship', 2030);
  }
  pelea('Némesis Pérez', 'L', 'DEC', 3, 'Ultimate Fighting Association', 2033);
  pelea('Némesis Pérez', 'W', 'KO', 1, 'Ultimate Fighting Association', 2034, titulo: true, bono: 'Actuación de la noche', nota: 9.4, seg: 75);
  pelea('Aspirante Uno', 'W', 'DEC', 5, 'Ultimate Fighting Association', 2035, titulo: true);
  pelea('Némesis Pérez', 'D', 'DEC', 5, 'Ultimate Fighting Association', 2036, titulo: true);
  f.history = h.reversed.toList();
  f
    ..wins = 14
    ..losses = 2
    ..draws = 1
    ..kos = 8
    ..subs = 1
    ..titleWins = 1
    ..titleDefenses = 2
    ..socialMediaFollowers = 2400000;
  m.historiaTitulos['UFA_Lightweight (155 lbs)'] = [
    Reinado(nombre: 'Otro', desdeMes: 1, desdeAno: 2030, hastaMes: 3, hastaAno: 2034, defensas: 3),
    Reinado(nombre: f.name, desdeMes: 3, desdeAno: 2034, hastaMes: 9, hastaAno: 2037, defensas: 2),
  ];
  m.palmares = [const PremioGanado(2034, 'KO del año'), const PremioGanado(2035, 'Peleador del año')];
  m.hitos = [
    Hito(ano: 2027, mes: 3, tipo: TipoHito.debut, titulo: 'Debut profesional', detalle: 'En la AFL'),
    Hito(ano: 2034, mes: 3, tipo: TipoHito.titulo, titulo: 'Campeón de la UFA'),
  ];
  m.apuntar('Bolsas', 250000);
  m.apuntar('Patrocinios', 90000);
  m.apuntar('Médico', -40000);
  m.mejorPuestoP4P = 4;
  m.retire('Se va por la puerta grande.', voluntaria: true);
  return m;
}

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

final GlobalKey _marco = GlobalKey();

Future<void> _montar(WidgetTester t, Widget pantalla, {double alto = 640}) async {
  t.view.physicalSize = Size(360 * 3, alto * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    home: pantalla,
  ));
  await t.pump(const Duration(milliseconds: 600));
}

Future<void> _foto(WidgetTester t, String nombre) async {
  if (Platform.environment['CAPTURAS'] != '1') return;
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 1.5);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    final File f = File('build/capturas/salon/$nombre.png')..createSync(recursive: true);
    f.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la ficha recoge ligas, cinturones, estadísticas, rivales, premios y dinero', () {
    final d = _carrera().buildCareerSummary().detalle!;
    expect(d.peleas.length, 15);
    final ligas = d.ligas;
    expect(ligas.first.nombre, 'Ultimate Fighting Association', reason: 'la de más prestigio, primero');
    expect(ligas.first.record, '2-1-1');
    expect(ligas.first.peleasDeTitulo, 3);
    expect(ligas.map((l) => l.nombre), containsAll(['Ansgard Fighting League', 'Pro Fighters Championship']));
    expect(d.reinados.single.defensas, 2);
    expect(d.reinados.single.meses, 42);
    expect(d.rachaMasLarga, 8, reason: 'tres de la AFL tras la derrota y cinco de la PFC');
    expect(d.victoriasPorKo + d.victoriasPorSumision + d.victoriasPorDecision, 12);
    expect(d.cruces.single.rival, 'Némesis Pérez');
    expect(d.cruces.single.record, '1-1-1');
    expect(d.premios.length, 2);
    expect(d.dineroGanado, 340000);
    expect(d.dineroGastado, -40000);
    expect(d.precision, 50);
    expect(d.finalMasRapido!.rival, 'Némesis Pérez');
    expect(d.mejorActuacion!.nota, 9.4);
    expect(d.anoDebut, 2027);
    expect(d.mejorP4P, 4);
  });

  test('se guarda y se recupera entera, y la misma carrera no entra dos veces', () async {
    final m = _carrera();
    await CareerLegacy.registrar(m.buildCareerSummary());
    await CareerLegacy.registrar(m.buildCareerSummary());
    final l = await CareerLegacy.cargar();
    expect(l.length, 1, reason: 'volver a la pantalla de retirada no la duplica');
    final c = l.single;
    expect(c.victorias, 14);
    expect(c.peleas, 17);
    expect(c.veredicto, isNotEmpty);
    final d = c.detalle!;
    expect(d.peleas.length, 15);
    expect(d.peleas.first.porTitulo, isTrue);
    expect(d.peleas.first.resultado, 'D');
    expect(d.reinados.single.liga, 'UFA');
    expect(d.historia.length, 3, reason: 'las dos y la de la retirada');
    expect(d.dinero['Bolsas'], 250000);
    expect(d.atributos['Poder de KO'], 88);
    expect(d.golpes, 60 * 15);
  });

  test('las carreras de antes, sin ficha, siguen cargando', () async {
    SharedPreferences.setMockInitialValues({
      'mma_manager_legacy_v1': '[{"n":"Viejo","a":"","r":"10-4","t":0,"d":0,"l":60,"k":"PROMESA","e":33,"g":"AFL"}]',
    });
    final c = (await CareerLegacy.cargar()).single;
    expect(c.detalle, isNull);
    expect(c.peleas, 14);
    expect(c.ganadas, 10);
  });

  testWidgets('el salón, la ficha y la retirada, a 360 dp y sin desbordes', (t) async {
    await t.runAsync(_fuentes);
    final m = _carrera();
    final resumen = m.buildCareerSummary();
    await CareerLegacy.registrar(resumen);
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() => CareerLegacy.registrar(resumen));

    await _montar(t, const SalonDeLaFamaScreen());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('BARTOLOMÉ ETXEBERRIA'), findsOneWidget);
    await t.tap(find.byKey(const Key('seccion-salon-ligas-de-todos')));
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
    await _foto(t, '1_salon');

    // La ficha, con todas las secciones abiertas, en una pantalla muy alta.
    final String id = 'salon-${resumen.nombre}-${resumen.record}';
    for (final s in ['ligas', 'cinturones', 'jaula', 'metodos', 'rivales', 'premios', 'dinero', 'final', 'historia', 'peleas']) {
      SeccionPlegable.abiertas['$id-$s'] = true;
    }
    final c = (await t.runAsync(CareerLegacy.cargar))!.single;
    await _montar(t, CarreraDelSalonScreen(c), alto: 6200);
    expect(t.takeException(), isNull);
    expect(find.text('Cinturones'.toUpperCase()), findsOneWidget);
    expect(find.text('Némesis Pérez'), findsWidgets);
    await t.tap(find.text('Ultimate Fighting Association').first);
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
    await _foto(t, '2_ficha');

    await _montar(t, RetirementScreen(resumen: resumen), alto: 1800);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 300));
    expect(t.takeException(), isNull);
    expect(find.text('POR LIGAS'), findsOneWidget);
    await _foto(t, '3_retirada');
  });
}
