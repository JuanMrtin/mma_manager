// Lo nuevo en pantalla, una captura de cada cosa: las ofertas por el interino y
// la eliminatoria, el ranking con campeón interino, los sucesos (dos
// cinturones, el recurso, La Casa, el Cinturón del Pueblo) y el sparring que
// pelea como tu rival. Con CAPTURAS=1 deja PNG en build/capturas/novedades/.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historicos_screen.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/titulos.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/capturas.dart';
import 'apoyo/estrella.dart';
import 'apoyo/mundo.dart';

const _clave = 'UFA_$kLigero';

Future<void> _esperar(WidgetTester t, [int n = 8]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _montar(WidgetTester t, Manager m, String nombre) async {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: enmarcada,
      home: HomeScreen(key: ValueKey(nombre), manager: m)));
  await _esperar(t);
}

Future<void> _fin(WidgetTester t) async {
  expect(t.takeException(), isNull);
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 5));
}

Future<void> _foto(WidgetTester t, String nombre) => foto(t, 'novedades', nombre);

/// Una estrella sin nada encima de la mesa.
Manager _limpia({int rank = 2}) => estrellaDeLaUfa(rank: rank)
  ..currentOffer = null
  ..pendingEvent = null;

/// El que está en ese puesto de tu división.
Fighter _puesto(Manager m, int rank) => m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.weightClass == kLigero && f.rank == rank);

FightOffer _oferta(Manager m, Fighter rival) => FightOffer(rival, m.week, m.month == 12 ? 2 : m.month + 1, m.month == 12 ? m.year + 1 : m.year, 250000);

void main() {
  setUpAll(fuentesDeVerdad);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(5);
    await setLang('es');
  });
  tearDown(() => sembrarAzar(null));

  testWidgets('la oferta por el cinturón interino', (t) async {
    final m = _limpia(rank: 1);
    m.interinosDeLiga[_clave] = Interino(campeon: m.getChampion('UFA', kLigero)!.fighterName, vuelve: m.mesDeHoy + 10, plazo: m.mesDeHoy + 8);
    m.currentOffer = _oferta(m, _puesto(m, 2))..interino = true;
    await _montar(t, m, 'interino');
    await _foto(t, '1_oferta_interino');
    await t.tap(find.text('RANKING'));
    await _esperar(t);
    await _foto(t, '2_ranking_interino');
    await _fin(t);
  });

  testWidgets('la eliminatoria anunciada', (t) async {
    final m = _limpia(rank: 3);
    m.currentOffer = _oferta(m, _puesto(m, 2))..eliminatoria = true;
    await _montar(t, m, 'eliminatoria');
    await _foto(t, '3_oferta_eliminatoria');
    await _fin(t);
  });

  testWidgets('los sucesos nuevos', (t) async {
    final m = _limpia();
    final String rival = _puesto(m, 4).name;
    for (final (nombre, suceso) in [
      (
        '4_dos_cinturones',
        RandomEvent(
            'DOS CINTURONES',
            'La promotora no quiere un cinturón parado. Llevas meses sin defender el del peso pluma: o bajas a '
                'defenderlo o lo sueltas y te quedas con este.',
            'Bajar a defenderlo',
            'Soltarlo y quedarme en este peso',
            (m) => '',
            (m) => '')
      ),
      (
        '5_recurso',
        RandomEvent(
            'ROBO EN LAS TARJETAS',
            'Casi todo el mundo vio que ganaste a $rival. Se puede recurrir a la comisión: cuesta un abogado y '
                'casi nunca prospera.',
            'Recurrir a la comisión',
            'Dejarlo estar',
            (m) => '',
            (m) => '')
      ),
    ]) {
      // Con uno sin contestar, el nuevo esperaría su turno.
      m.pendingEvent = null;
      m.pendingEvent = suceso;
      await _montar(t, m, nombre);
      await _foto(t, nombre);
    }
    await _fin(t);
  });

  testWidgets('el Cinturón del Pueblo, tal como llega', (t) async {
    final m = estrellaDeLaUfa();
    expect(avanzarHasta(m, () => m.pendingEvent?.title == 'CINTURÓN DEL PUEBLO'), isTrue);
    await _montar(t, m, 'pueblo');
    await _foto(t, '6_cinturon_del_pueblo');
    m.resolveEvent(optionA: true);
    await _montar(t, m, 'pueblo_firmado');
    await _foto(t, '7_pueblo_cartel');
    await _fin(t);
  });

  testWidgets('entrenador en La Casa, tal como llega', (t) async {
    // La Casa llama un julio sí y otros no: con una sola semilla, cualquier
    // cambio en el azar de la partida la dejaba sin salir en toda la carrera.
    late Manager m;
    bool llama = false;
    for (int semilla = 5; semilla < 15 && !llama; semilla++) {
      sembrarAzar(semilla);
      m = estrellaDeLaUfa(rank: 3);
      llama = avanzarHasta(m, () => m.pendingEvent?.title.startsWith('ENTRENADOR EN') ?? false, tope: 2400, rank: 3);
    }
    expect(llama, isTrue);
    await _montar(t, m, 'casa');
    await _foto(t, '8_entrenador_en_la_casa');
    await _fin(t);
  });

  testWidgets('los más grandes, con tu puesto', (t) async {
    final m = _limpia();
    m.abrirLosDeportes();
    final f = m.fichaDe(Deporte.boxeo);
    for (final org in ['bx.consejo', 'bx.asociacion']) {
      f.titulos.add(TituloDeporte(org, 0, m.mesDeHoy - 30, defensas: 4));
    }
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    for (final (d, nombre) in [(Deporte.boxeo, '7_grandes_boxeo'), (null, '8_grandes_mma')]) {
      await t.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false, theme: AppTheme.theme, builder: enmarcada, home: HistoricosScreen(key: ValueKey(nombre), manager: m, deporte: d)));
      await _esperar(t);
      await _foto(t, nombre);
      await t.drag(find.byType(Scrollable).last, const Offset(0, -900));
      await _esperar(t);
      await _foto(t, '${nombre}_salon');
    }
    await _fin(t);
  });

  testWidgets('el sparring que pelea como tu rival', (t) async {
    final m = _limpia(rank: 3);
    final Fighter rival = _puesto(m, 2);
    final o = _oferta(m, rival);
    m.scheduledFight = ScheduledFight(rival, o.targetWeek, o.targetMonth, o.targetYear, 120000);
    await _montar(t, m, 'doble');
    final detalles = find.byKey(const Key('detallesDelCamp'));
    await t.scrollUntilVisible(detalles, 250, scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(t.element(detalles), alignment: 0.5);
    await _esperar(t, 3);
    await t.tap(detalles);
    await _esperar(t, 12);
    await t.tap(find.byWidgetPredicate((w) => w is Text && (w.data ?? '').toLowerCase() == 'tu plan').first);
    await _esperar(t, 12);
    final doble = find.byKey(const Key('tarjetaDoble'));
    await t.ensureVisible(doble);
    await _esperar(t, 3);
    await _foto(t, '9_sparring_como_el');
    await t.tap(doble);
    await _esperar(t, 12);
    expect(m.entrenasContraSuDoble, isTrue);
    await _foto(t, '10_sparring_traido');
    await _fin(t);
  });
}
