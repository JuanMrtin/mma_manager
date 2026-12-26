// El evento con fecha y la noche pelea a pelea (lib/noche.dart): programar,
// avanzar días (desde los negocios o con el gimnasio, el mismo calendario),
// vivir la noche, la esquina de los tuyos, la noche que se celebra sola si la
// dejas pasar, fichar a los tuyos y que el mundo sea el mismo para todos los
// modos. Y las pantallas, a 360 dp; con CAPTURAS=1 deja PNG.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/noche.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/selector_de_rol.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _promotor({int prestigio = 50}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo Promotor'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = 600000
    ..mercadoVivo = false;
  m.empezarComoPromotor();
  m.segundaVida!.promotora!.prestigio = prestigio;
  m.meterEnLaCaja(300000);
  return m;
}

/// Ficha a [n] del mismo peso y monta el cartel con la propuesta.
void _montar(Manager m, int n) {
  final Map<String, List<Fighter>> porPeso = {};
  for (final f in m.mundo) {
    if (f.age <= 34 && m.porQueNoFirma(f) == null && puedePelear(f, m.year, m.month) && f.wins + f.losses > 0) {
      porPeso.putIfAbsent(f.weightClass, () => []).add(f);
    }
  }
  for (final f in (porPeso.values.toList()..sort((a, b) => b.length.compareTo(a.length))).first.take(n)) {
    m.fichar(f);
  }
  m.usarLaPropuesta();
}

Promotora _p(Manager m) => m.segundaVida!.promotora!;

TipoDeRecinto get _pabellon => kTiposDeRecinto.firstWhere((t) => t.prestigioMinimo <= 10);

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

Future<void> _foto(WidgetTester t, String nombre) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$nombre: $e');
  if (!_capturas) return;
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas').createSync(recursive: true);
    File('build/capturas/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _esperar(WidgetTester t, [int n = 8]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });

  group('la noche del evento', () {
    test('programar, avanzar días y vivir la noche pelea a pelea', () {
      final m = _promotor();
      _montar(m, 8);
      final Ciudad sede = m.sedeDeCasa;
      expect(m.programarEvento(_pabellon, sede, kPromocion[1], dias: 10), isNull);
      expect(m.eventoProgramado, isNotNull);
      expect(m.diasParaElEvento, inInclusiveRange(10, 11));
      expect(m.programarEvento(_pabellon, sede, kPromocion[1], dias: 12), contains('Ya tienes'));
      final List<String> enElCartel = [for (final x in _p(m).cartel) ...[x.a, x.b]];
      final Map<String, int> peleasAntes = {for (final n in enElCartel) n: m.delMundo(n)!.wins + m.delMundo(n)!.losses};
      m.avanzarDosDias();
      expect(m.diasParaElEvento, lessThan(11));
      m.avanzarHastaElEvento();
      expect(m.esNocheDeEvento, isTrue);
      final NocheEnCurso n = m.prepararLaNoche()!;
      expect(n.publico, greaterThan(0));
      expect(n.siguiente, n.peleas.length - 1, reason: 'abre la última del cartel; la estelar, al final');
      final int eventos = _p(m).eventos;
      // Pelea a pelea.
      final PeleaDeLaNoche primera = m.resolverPeleaDeLaNoche(n.siguiente!)!;
      expect(primera.resuelta, isTrue);
      if (!primera.cancelada) {
        expect([primera.a, primera.b], contains(primera.ganador));
        expect(['KO', 'SUB', 'DEC'], contains(primera.metodo));
      }
      final CuentasDelEvento c = m.terminarLaNoche()!;
      expect(m.nocheEnCurso, isNull);
      expect(_p(m).eventos, eventos + 1);
      expect(m.ultimaNoche, isNotNull);
      expect(m.ultimaNoche!.cuentas.resultado, c.resultado);
      expect(m.esNocheDeEvento, isFalse);
      // El mismo mundo: cada pelea queda en el récord de los dos.
      for (final x in m.ultimaNoche!.peleas.where((x) => !x.cancelada)) {
        expect(m.delMundo(x.a)!.wins + m.delMundo(x.a)!.losses, peleasAntes[x.a]! + 1, reason: x.a);
      }
    });

    test('si dejas pasar la fecha, la noche se celebra sola', () {
      final m = _promotor();
      _montar(m, 6);
      m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 6);
      final int eventos = _p(m).eventos;
      for (int i = 0; i < 6; i++) {
        m.avanzarDosDias();
      }
      expect(m.eventoProgramado, isNull);
      expect(m.nocheEnCurso, isNull);
      expect(_p(m).eventos, eventos + 1);
    });

    test('celebrar de golpe sigue igual, y todo se guarda', () async {
      final m = _promotor();
      _montar(m, 6);
      expect(m.celebrarEvento(_pabellon, m.sedeDeCasa, kPromocion[0]), isNotNull);
      _montar(m, 6);
      // El mes que ya tuvo evento no admite otro.
      expect(m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 0), contains('Ese mes'));
      expect(m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 34), isNull);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.eventoProgramado?.nombre, m.eventoProgramado!.nombre);
      expect(c.ultimaNoche?.nombre, m.ultimaNoche!.nombre);
      expect(c.ultimaNoche!.peleas.length, m.ultimaNoche!.peleas.length);
    });
  });

  group('entrenador y promotor a la vez', () {
    Manager doble() {
      final m = Manager(name: 'P', currentFighter: _f('Yo'))
        ..initGlobalFighters(generateDatabase())
        ..isProfessional = true
        ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'WOW')
        ..money = 600000
        ..mercadoVivo = false;
      m.currentLeagueOffer = null;
      m.retire('Se retira', voluntaria: true);
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(4)).first);
      m.entrenador!.victorias = 30;
      m.empezarComoPromotor();
      m.segundaVida!.promotora!.prestigio = 50;
      m.meterEnLaCaja(300000);
      final List<Fighter> dos = [
        for (final f in m.mundo)
          if (f.age <= 30 && f.weightClass == 'Lightweight (155 lbs)' && f.name != m.currentFighter.name &&
              puedePelear(f, m.year, m.month) &&
              (availableLeagues.where((l) => l.acronym == ligaDeEtiqueta(f.leagueTag)).firstOrNull?.prestige ?? 0) < 50)
            f,
      ].take(2).toList();
      m.companeros
        ..clear()
        ..addAll(dos.map((f) => f.name));
      return m;
    }

    test('fichar a los tuyos, ir a su esquina y el mismo calendario que el gimnasio', () {
      final m = doble();
      expect(m.tuyosSinFichar.map((f) => f.name), containsAll(m.companeros));
      expect(m.deDondeEs(m.tuyosSinFichar.first), 'Tu establo');
      expect(m.ficharATodosLosTuyos(), contains('Fichas'));
      expect(m.tuyosSinFichar, isEmpty);
      final List<String> suyos = [...m.companeros];
      expect(m.ponerPelea(suyos[0], suyos[1]), isNull);
      expect(m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 8), isNull);
      expect(m.eventoProgramado!.esquinaPropia, containsAll(suyos), reason: 'por defecto vas tú');
      m.irALaEsquinaEnTuEvento(suyos[1], false);
      expect(m.eventoProgramado!.esquinaPropia, isNot(contains(suyos[1])));
      // El mismo mundo: los del cartel no se cogen para otra pelea.
      for (int i = 0; i < 3; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.agendaDelEstablo.where((p) => suyos.contains(p.peleador) || suyos.contains(p.rival)), isEmpty);
      // El gimnasio lleva el tiempo: con advanceWeek llega la noche.
      for (int i = 0; i < 10 && !m.esNocheDeEvento; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.esNocheDeEvento, isTrue);
      final NocheEnCurso n = m.prepararLaNoche(rng: Random(3))!;
      final int i = n.peleas.indexWhere((x) => x.a == suyos[0] || x.b == suyos[0]);
      expect(n.peleas[i].esquina, isTrue);
      final double antes = m.cuentasDelAno['Bolsas del establo']?.toDouble() ?? 0;
      m.resolverPeleaDeLaNoche(i);
      expect(n.peleas[i].notas.any((t) => t.contains('ayudante') || t.contains('Contigo')), isTrue);
      expect(m.cuentasDelAno['Bolsas del establo'] ?? 0, greaterThan(antes), reason: 'tu 10%');
      m.terminarLaNoche();
      expect(m.estadoEnElGimnasio(suyos[0]).fatiga, 30, reason: 'vuelve cansado de la pelea');
    });
  });

  test('una temporada con todo a la vez: nadie pelea en dos sitios y nada se rompe', () {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'WOW')
      ..money = 900000
      ..mercadoVivo = false;
    m.currentLeagueOffer = null;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(9)).first);
    m.entrenador!.victorias = 40;
    // Dos categorías, como una promotora de verdad: así el cartel casa pesos.
    m.empezarComoPromotor(pesos: const ['Lightweight (155 lbs)', 'Welterweight (170 lbs)']);
    m.empezarComoManager();
    m.segundaVida!.promotora!.prestigio = 45;
    m.meterEnLaCaja(500000);
    int noches = 0;
    for (int semana = 0; semana < 120; semana++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      final p = m.segundaVida!.promotora!;
      if (m.eventoProgramado == null && m.nocheEnCurso == null && p.activa) {
        if (p.contratos.length < 8) {
          for (final w in m.pesosDeLaPromotora) {
            m.completarElPeso(w, hasta: 4, baratos: true);
          }
        }
        if (p.cartel.length < 2) m.usarLaPropuesta();
        m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 12);
      }
      // Nadie a la vez en tu cartel con fecha y en la agenda del establo.
      final Set<String> cartel = m.enTuProximoEvento;
      for (final x in m.agendaDelEstablo) {
        expect(cartel.contains(x.rival), isFalse, reason: '${x.rival}: en tu cartel y contra uno del establo');
      }
      if (m.esNocheDeEvento) {
        // Sin cartel la noche se suspende; si no, se pelea y se cierra.
        if (m.prepararLaNoche() != null) {
          expect(m.terminarLaNoche(), isNotNull);
          noches++;
        }
        expect(m.esNocheDeEvento, isFalse);
      }
      m.advanceWeek();
      expect(m.money.isFinite, isTrue);
    }
    expect(noches, greaterThanOrEqualTo(3), reason: 'una noche al mes, más o menos');
  });

  testWidgets('pantallas: el evento con fecha, la noche y las cuentas', (t) async {
    final m = _promotor();
    _montar(m, 8);
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
      home: DespuesScreen(manager: m, rolInicial: Rol.promotora),
    ));
    await _esperar(t, 4);
    await t.tap(find.byKey(const Key('pagina-Eventos')));
    await _esperar(t, 4);
    final lista = find.descendant(of: find.byKey(const Key('listaPromotora')), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.byKey(const Key('fecha-14')), 300, scrollable: lista);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('fecha-14')));
    await t.pump(const Duration(milliseconds: 300));
    await _foto(t, 'promotor_1_fecha');
    await t.ensureVisible(find.byKey(const Key('celebrarEvento')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('celebrarEvento')));
    await _esperar(t, 6);
    expect(m.eventoProgramado, isNotNull);
    await t.drag(lista, const Offset(0, 3000));
    await _esperar(t, 3);
    await _foto(t, 'promotor_2_programado');
    expect(find.byKey(const Key('barraDelTiempo')), findsOneWidget);
    await t.tap(find.byKey(const Key('irAlEvento')));
    await _esperar(t, 12);
    expect(find.byKey(const Key('nocheDelEvento')), findsOneWidget);
    await _foto(t, 'promotor_3_noche');
    await t.tap(find.byKey(const Key('queEmpiece')));
    await _esperar(t, 14);
    await t.tap(find.byKey(const Key('queEmpiece')));
    await _esperar(t, 14);
    await _foto(t, 'promotor_4_peleando');
    // Con un cartel corto, con esas dos ya está la noche entera.
    if (find.byKey(const Key('simularElResto')).evaluate().isNotEmpty) {
      await t.tap(find.byKey(const Key('simularElResto')));
      await _esperar(t, 4);
    }
    await t.tap(find.byKey(const Key('verLasCuentas')));
    await _esperar(t, 6);
    expect(m.ultimaNoche, isNotNull);
    await t.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await _esperar(t, 3);
    await _foto(t, 'promotor_5_cuentas');
  });
}
