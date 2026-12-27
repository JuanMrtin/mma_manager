// Los anuncios: el ritmo (lib/anuncios.dart), lo que da cada recompensa y sus
// límites, y sus botones a 360 dp. Con CAPTURAS=1 deja PNG en build/capturas/anuncios/.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/anuncios.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/compras.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/noche.dart';
import 'package:mma_manager/promotora_pro.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/selector_de_rol.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _mgr() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'WOW');
  final m = Manager(
    name: 'P',
    currentFighter: Fighter(
      name: 'Maximiliano Fernández', nickname: 'El Test', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 62, grappling: 60, submissions: 58, takedownDefense: 60,
      power: 60, cardio: 62, chin: 62, discipline: 70,
      injuryProneness: 70, fightIq: 60, charisma: 60,
    )
      ..rank = 9
      ..wins = 5
      ..socialMediaFollowers = 100000,
  )
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 100000
    ..mercadoVivo = false
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse
    ..weeksSinceLastFight = 40;
  m.currentLeagueOffer = null;
  m.currentOffer = null;
  m.pendingEvent = null;
  return m;
}

Manager _entrenador() {
  final m = _mgr();
  m.advanceWeek();
  m.pendingEvent = null;
  m.retire('Se retira', voluntaria: true);
  m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
  m
    ..injuredWeeks = 0
    ..guiaEntrenadorVista = true
    ..pendingEvent = null
    ..currentOffer = null;
  m.currentFighter.potentialCap = 99;
  return m;
}

Manager _promotor() {
  final m = _mgr()..isRetired = true;
  m.money = 600000;
  m.empezarComoPromotor();
  m.segundaVida!.promotora!.prestigio = 50;
  m.meterEnLaCaja(300000);
  for (final f in m.mundo
      .where((f) => f.weightClass == 'Lightweight (155 lbs)' && f.age <= 32 && f.wins > 0 && m.porQueNoFirma(f) == null)
      .take(8)
      .toList()) {
    m.fichar(f);
  }
  m.usarLaPropuesta();
  return m;
}

/// Mete en el establo a alguien del mundo, para la clase magistral.
Fighter _otroEnElEstablo(Manager m) {
  final Fighter f = m.mundo.firstWhere((x) => x.name != m.currentFighter.name && x.wins > 0);
  f.initSubSkills();
  f.potentialCap = 99;
  m.companeros.add(f.name);
  return f;
}

Manager _agente() {
  final m = _mgr()..isRetired = true;
  m.empezarComoManager();
  final Fighter f = m.mundo.firstWhere((x) => x.wins > 0 && ligaDeEtiqueta(x.leagueTag) != null);
  m.segundaVida!.agencia!.representados[f.name] = Representado(desde: mesAbsoluto(m.year, m.month))..satisfaccion = 50;
  return m;
}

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
}

Future<void> _montar(WidgetTester t, Widget pantalla, String nombre) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    home: pantalla,
  ));
  for (int i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
  await _captura(t, nombre);
}

/// Trae a la vista el botón de [clave] y espera a que la lista se pare.
Future<void> _aLaVista(WidgetTester t, String clave) async {
  final boton = find.byKey(Key(clave));
  await t.scrollUntilVisible(boton, 200, scrollable: find.byType(Scrollable).first);
  await t.pump(const Duration(milliseconds: 400));
  expect(boton, findsOneWidget, reason: clave);
  // El botón se pinta (en el tutorial guiado se queda vacío).
  expect(find.descendant(of: boton, matching: find.byType(FilaLinea)), findsOneWidget, reason: clave);
}

Future<void> _captura(WidgetTester t, String nombre) async {
  expect(t.takeException(), isNull, reason: nombre);
  if (Platform.environment['CAPTURAS'] == null) return;
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/anuncios').createSync(recursive: true);
    File('build/capturas/anuncios/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  test('tras pelear: solo al ganar y nunca en las primeras pausas', () {
    expect(pideAnuncioTrasPelear(gano: true, pausas: kPausasSinAnuncios), isFalse);
    expect(pideAnuncioTrasPelear(gano: true, pausas: kPausasSinAnuncios + 1), isTrue);
    expect(pideAnuncioTrasPelear(gano: false, pausas: 50), isFalse);
  });

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _fuentes();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Compras.instancia.reiniciar();
    await SaveGame.cargarRanura();
  });
  tearDown(() => setLang('es'));

  group('el ritmo', () {
    final t0 = DateTime(2026, 12, 1, 12);
    test('descansa entre dos y respeta la probabilidad', () {
      bool toca({DateTime? ultimo, int tirada = 0, int p = 45}) =>
          tocaIntersticial(ahora: t0, ultimo: ultimo, tirada: tirada, probabilidad: p);
      expect(toca(), isTrue);
      expect(toca(tirada: 44), isTrue);
      expect(toca(tirada: 45), isFalse);
      expect(toca(ultimo: t0.subtract(const Duration(minutes: 3, seconds: 59))), isFalse);
      expect(toca(ultimo: t0.subtract(const Duration(minutes: 4))), isTrue);
    });
    test('caducan antes de la hora y los reintentos se espacian', () {
      expect(anuncioCaducado(null, t0), isFalse);
      expect(anuncioCaducado(t0.subtract(const Duration(minutes: 54)), t0), isFalse);
      expect(anuncioCaducado(t0.subtract(const Duration(minutes: 56)), t0), isTrue);
      expect([for (int i = 1; i <= 8; i++) esperaParaReintentar(i).inSeconds], [15, 30, 60, 120, 240, 300, 300, 300]);
    });
    test('las cantidades', () {
      expect(bonusDeLaNoche(0), 0);
      expect(bonusDeLaNoche(-500), 0);
      expect(bonusDeLaNoche(10000), 2500);
      expect(seguidoresDeCampana(0), 150);
      expect(seguidoresDeCampana(100000), 3000);
      expect(seguidoresDeCampana(90000000), 40000);
    });
  });

  group('lo que da cada una', () {
    test('llamar al agente: una oferta, una vez al mes y solo si toca', () {
      final m = _mgr();
      expect(m.puedesLlamarAlAgente, isTrue);
      expect(m.llamarAlAgente(), isTrue);
      expect(m.currentOffer, isNotNull);
      m.currentOffer = null;
      expect(m.puedesLlamarAlAgente, isFalse, reason: 'este mes ya');
      m.month++;
      expect(m.puedesLlamarAlAgente, isTrue);
      m.injuredWeeks = 3;
      expect(m.puedesLlamarAlAgente, isFalse);
      m
        ..injuredWeeks = 0
        ..weeksSinceLastFight = 2;
      expect(m.puedesLlamarAlAgente, isFalse, reason: 'recién peleado');
      m
        ..weeksSinceLastFight = 40
        ..fightsLeftOnContract = 0;
      expect(m.puedesLlamarAlAgente, isFalse, reason: 'sin contrato');
    });

    test('la campaña en redes', () {
      final m = _mgr();
      expect(m.hacerCampana(), 3000);
      expect(m.currentFighter.socialMediaFollowers, 103000);
      expect(m.hacerCampana(), 0);
    });

    test('la sesión extra: un punto, sin pasar del techo, y solo entrenando', () {
      expect(_mgr().puedesDarSesionExtra, isFalse);
      final m = _entrenador();
      final f = m.currentFighter..initSubSkills();
      final int antes = f.subSkills.values.fold(0, (a, b) => a + b);
      expect(m.puedesDarSesionExtra, isTrue);
      expect(m.darSesionExtra(rng: Random(1)), isNotNull);
      expect(f.subSkills.values.fold<int>(0, (a, b) => a + b), antes + 1);
      expect(m.darSesionExtra(), isNull);
      m.month++;
      f.potentialCap = 10;
      expect(m.puedesDarSesionExtra, isFalse, reason: 'en su techo');
    });

    test('la campaña del evento vende un 10% más y se guarda', () {
      final e = EventoProgramado(
          ano: 2026, mes: 4, dia: 10, recinto: 0, ciudad: 'Madrid', promocion: 0, ppv: false, nombre: 'X')
        ..campana = true;
      expect(EventoProgramado.fromJson(e.toJson())!.campana, isTrue);
      int publico(bool campana) {
        int total = 0;
        for (int i = 0; i < 12; i++) {
          final m = _promotor();
          expect(m.programarEvento(kTiposDeRecinto[2], kCiudades.firstWhere((c) => c.ciudad == 'Madrid'), 0, dias: 0), isNull);
          if (campana) {
            expect(m.puedesAnunciarElEvento, isFalse, reason: 'esa noche ya no');
            m.eventoProgramado!.campana = true;
          }
          total += m.prepararLaNoche(rng: Random(i))!.publico;
        }
        return total;
      }

      expect(publico(true), greaterThan(publico(false)));
    });

    test('con el pabellón lleno, la campaña sube lo que se paga', () {
      int entradas(bool campana) {
        int total = 0;
        for (int i = 0; i < 8; i++) {
          final m = _promotor();
          m.segundaVida!.promotora!.prestigio = 95; // se llena seguro
          expect(m.programarEvento(kTiposDeRecinto[0], kCiudades.firstWhere((c) => c.ciudad == 'Madrid'), 0, dias: 0), isNull);
          m.eventoProgramado!.campana = campana;
          final n = m.prepararLaNoche(rng: Random(i))!;
          expect(n.publico, n.aforo);
          total += n.entradas;
        }
        return total;
      }

      expect(entradas(true) / entradas(false), closeTo(1.10, 0.03));
    });

    test('la llamada trae siempre una oferta, seas quien seas', () {
      final m = _mgr();
      for (final l in availableLeagues.where((x) => !{'IMAF', 'DWC', 'KOTS'}.contains(x.acronym))) {
        for (final int puesto in [0, 1, 8, 15, 99]) {
          m
            ..currentLeague = l
            ..currentOffer = null
            ..recompensasDelMes.clear()
            ..pendingEvent = null;
          m.currentFighter.rank = puesto;
          if (!m.puedesLlamarAlAgente) continue;
          expect(m.llamarAlAgente(), isTrue, reason: '${l.acronym} #$puesto');
        }
      }
    });

    test('las peleas vividas se guardan', () async {
      final m = _mgr()..pausasVividas = 7;
      await SaveGame.save(m);
      expect((await SaveGame.load())!.pausasVividas, 7);
    });

    test('el ojeo exprés quita la espera, una vez al mes', () {
      final m = _mgr()..isRetired = true;
      m.empezarComoManager();
      m.viajarAOjear(kDestinosDeOjeo.first);
      expect(m.mesesParaViajar, greaterThan(0));
      expect(m.puedesViajarYa, isTrue);
      m.viajarYa();
      expect(m.mesesParaViajar, 0);
      m.viajarAOjear(kDestinosDeOjeo.first);
      expect(m.puedesViajarYa, isFalse);
    });

    test('los límites se guardan con la partida', () async {
      final m = _mgr()..hacerCampana();
      await SaveGame.save(m);
      final g = (await SaveGame.load())!;
      expect(g.puedesHacerCampana, isFalse);
    });
  });

  group('pantallas', () {
    for (final idioma in ['es', 'en', 'pt']) {
      testWidgets('los botones a 360 dp ($idioma)', (t) async {
        setLang(idioma);
        await _montar(t, HomeScreen(manager: _mgr()), '${idioma}_1_inicio');
        expect(find.byKey(const Key('llamarAlAgente')), findsOneWidget);
        await t.tap(find.byKey(const Key('botonMovil')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('app-marcas')));
        await t.pumpAndSettle();
        expect(find.byKey(const Key('campanaEnRedes')), findsOneWidget);
        await _captura(t, '${idioma}_2_marcas');

        final e = _entrenador()..currentFighter.initSubSkills();
        _otroEnElEstablo(e);
        await _montar(t, HomeScreen(manager: e), '${idioma}_3_entrenador');
        await t.tap(find.byIcon(Icons.fitness_center).last);
        await t.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const Key('sesionExtra')), findsOneWidget);
        await _captura(t, '${idioma}_4_gimnasio');
        await _aLaVista(t, 'marcaDelGimnasio');
        await _aLaVista(t, 'comidaDeEquipo');
        await _aLaVista(t, 'claseMagistral');
        await _captura(t, '${idioma}_4b_gimnasio_marca_comida_y_clase');

        final m = _promotor();
        m.programarEvento(kTiposDeRecinto[0], kCiudades.firstWhere((c) => c.ciudad == 'Madrid'), 0, dias: 14);
        await _montar(t, DespuesScreen(manager: m, rolInicial: Rol.promotora), '${idioma}_5_promotor');
        await t.tap(find.byKey(const Key('pagina-Eventos')));
        await t.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const Key('campanaDelEvento')), findsOneWidget);
        await _captura(t, '${idioma}_6_evento');
        // El pase de la promotora esconde los anuncios: se salta.
        Tutorial.instancia.saltar();
        await t.tap(find.byKey(const Key('pagina-Hoy')));
        for (int i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 250));
        }
        await _aLaVista(t, 'patrocinioDeLaNoche');
        await _aLaVista(t, 'giraDePromocion');
        await _aLaVista(t, 'galaBenefica');
        await _captura(t, '${idioma}_6b_promotora_patrocinio_y_gira');

        final a = _mgr()..isRetired = true;
        a.empezarComoManager();
        a.viajarAOjear(kDestinosDeOjeo.first);
        final Fighter cliente = a.mundo.firstWhere((x) => x.wins > 0 && ligaDeEtiqueta(x.leagueTag) != null);
        a.segundaVida!.agencia!.representados[cliente.name] = Representado(desde: mesAbsoluto(a.year, a.month))
          ..satisfaccion = 50;
        await _montar(t, DespuesScreen(manager: a, rolInicial: Rol.agencia), '${idioma}_7_agencia');
        Tutorial.instancia.saltar();
        await t.pump(const Duration(milliseconds: 400));
        await _aLaVista(t, 'cenaConClientes');
        await _aLaVista(t, 'podcastDeAgencia');
        await _aLaVista(t, 'rondaDeLlamadas');
        await _captura(t, '${idioma}_7b_agencia_cena_y_podcast');

        final c = _mgr()..isRetired = true;
        c.empezarComoComentarista();
        await _montar(t, DespuesScreen(manager: c, rolInicial: Rol.mesa), '${idioma}_8_mesa');
        // Se construyó con el pase abierto: al acabar, el botón tiene que salir.
        Tutorial.instancia.saltar();
        await t.pump(const Duration(milliseconds: 400));
        await _aLaVista(t, 'clipDeLaMesa');
        await _aLaVista(t, 'invitadoEnOtroPrograma');
        await _aLaVista(t, 'comidaConLaPromotora');
        await _captura(t, '${idioma}_8b_mesa_clip');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
      });
    }

    testWidgets('los meses del negocio cuentan como pausas: en las dos primeras, ninguno', (t) async {
      final a = _mgr()..isRetired = true;
      a.empezarComoManager();
      await _montar(t, DespuesScreen(manager: a), 'meses');
      for (int i = 1; i <= 3; i++) {
        final boton = find.byKey(const Key('pasarMes'));
        await t.ensureVisible(boton);
        await t.pump();
        await t.tap(boton);
        for (int k = 0; k < 6; k++) {
          await t.pump(const Duration(milliseconds: 150));
        }
        // Al pasar el mes puede salir una decisión: se contesta y se sigue.
        for (int k = 0; k < 12 && find.byType(Dialog).evaluate().isNotEmpty; k++) {
          final boton = find.descendant(of: find.byType(Dialog), matching: find.byWidgetPredicate((w) => w is CtaButton || w is GhostButton || w is BotonDeOpcion));
          if (boton.evaluate().isNotEmpty) await t.tap(boton.first, warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 400));
        }
        expect(a.pausasVividas, i);
      }
      expect(kPausasSinAnuncios, 2);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 3));
    });

    testWidgets('con VIP se cobra al momento y no pide anuncio', (t) async {
      SharedPreferences.setMockInitialValues({'mma_compras_permanentes': <String>['vip_sin_anuncios']});
      await Compras.instancia.cargar();
      int cobrado = 0;
      await _montar(
          t,
          Scaffold(
            body: BotonDeAnuncio(titulo: 'Bonus de la noche', descripcion: 'x', premio: '+\$500', alCobrar: () => cobrado++),
          ),
          'vip');
      expect(find.textContaining('Ver anuncio'), findsNothing);
      await t.tap(find.byType(BotonDeAnuncio));
      await t.pump();
      expect(cobrado, 1);
    });
  });

  group('anuncios de los otros oficios: uno al mes cada uno', () {
    test('entrenador: una marca en el gimnasio y la comida de equipo', () {
      final m = _entrenador();
      expect(m.puedesConseguirMarcaDelGimnasio, isTrue);
      final int antes = m.money;
      final int n = m.conseguirMarcaDelGimnasio();
      expect(n, m.premioAnuncio);
      expect(m.money, antes + n);
      expect(m.puedesConseguirMarcaDelGimnasio, isFalse);
      expect(m.conseguirMarcaDelGimnasio(), 0);

      m.quimica = 50;
      expect(m.hacerComidaDeEquipo(), kQuimicaPorComida);
      expect(m.quimica, 50 + kQuimicaPorComida);
      expect(m.puedesHacerComidaDeEquipo, isFalse);
      m.pasarElMes();
      expect(m.puedesHacerComidaDeEquipo, isTrue, reason: 'otro mes, otra comida');
    });

    test('promotora: patrocinador de la noche y gira de promoción', () {
      final m = _promotor();
      final p = m.segundaVida!.promotora!;
      final int caja = p.caja;
      expect(m.buscarPatrocinioDeLaNoche(), patrocinioPorAnuncio(50));
      expect(p.caja, caja + patrocinioPorAnuncio(50));
      expect(m.puedesBuscarPatrocinioDeLaNoche, isFalse);

      final int fans = p.fans;
      final int n = m.hacerGiraDePromocion();
      expect(n, greaterThanOrEqualTo(300));
      expect(p.fans, fans + n);
      expect(m.puedesHacerGiraDePromocion, isFalse);
    });

    test('agencia: cena con los clientes y podcast', () {
      final m = _agente();
      final a = m.segundaVida!.agencia!;
      expect(m.hacerCenaConClientes(), 1);
      expect(a.representados.values.single.satisfaccion, 50 + kSatisfaccionPorCena);
      expect(m.puedesHacerCenaConClientes, isFalse);

      a.fama = 40;
      expect(m.irAlPodcast(), kFamaPorPodcast);
      expect(a.fama, 40 + kFamaPorPodcast);
      expect(m.puedesIrAlPodcast, isFalse);
    });

    test('mesa: la narración viral sube la credibilidad', () {
      final m = _mgr()..isRetired = true;
      m.empezarComoComentarista();
      final mesa = m.segundaVida!.mesa!..credibilidad = 50;
      expect(m.hacerViralTuNarracion(), kCredibilidadPorClip);
      expect(mesa.credibilidad, 50 + kCredibilidadPorClip);
      expect(m.puedesHacerViralTuNarracion, isFalse);
    });

    test('entrenador: la clase magistral sube a uno del establo, no al principal', () {
      final m = _entrenador();
      // Los que ya estaban, sin nada que subir: así solo puede tocarle al nuevo.
      for (final f in m.equipo) {
        f.potentialCap = 1;
      }
      expect(m.puedesDarClaseMagistral, isFalse, reason: 'nadie del establo puede subir');
      final Fighter otro = _otroEnElEstablo(m);
      final int antes = otro.subSkills.values.fold(0, (a, b) => a + b);
      final r = m.darClaseMagistral(rng: Random(1))!;
      expect(r.quien, otro.name);
      expect(otro.subSkills.values.fold(0, (a, b) => a + b), antes + 1);
      expect(m.puedesDarClaseMagistral, isFalse);
    });

    test('promotora: la gala benéfica da prestigio', () {
      final m = _promotor();
      expect(m.hacerGalaBenefica(), kPrestigioPorGala);
      expect(m.segundaVida!.promotora!.prestigio, 50 + kPrestigioPorGala);
      expect(m.puedesHacerGalaBenefica, isFalse);
    });

    test('agencia: la ronda de llamadas mejora la relación con las promotoras de tus clientes', () {
      final m = _agente();
      final String acr = ligaDeEtiqueta(m.delMundo(m.segundaVida!.agencia!.representados.keys.single)!.leagueTag)!;
      final int antes = m.relacionCon(acr);
      expect(m.hacerRondaDeLlamadas(), 1);
      expect(m.relacionCon(acr), (antes + kRelacionPorLlamadas).clamp(0, 100));
      expect(m.puedesHacerRondaDeLlamadas, isFalse);
    });

    test('mesa: invitado en otro programa y comida con la promotora', () {
      final m = _mgr()..isRetired = true;
      m.empezarComoComentarista();
      final mesa = m.segundaVida!.mesa!..relacion = 50;
      final int dinero = m.money;
      expect(m.irDeInvitado(), mesa.sueldo);
      expect(m.money, dinero + mesa.sueldo);
      expect(m.puedesIrDeInvitado, isFalse);
      expect(m.comerConLaPromotora(), kRelacionPorComidaDeMesa);
      expect(mesa.relacion, 50 + kRelacionPorComidaDeMesa);
      expect(m.puedesComerConLaPromotora, isFalse);
    });

    test('sin el oficio no sale ninguno', () {
      final m = _mgr();
      expect(m.puedesConseguirMarcaDelGimnasio, isFalse);
      expect(m.puedesHacerComidaDeEquipo, isFalse);
      expect(m.puedesBuscarPatrocinioDeLaNoche, isFalse);
      expect(m.puedesHacerGiraDePromocion, isFalse);
      expect(m.puedesHacerCenaConClientes, isFalse);
      expect(m.puedesIrAlPodcast, isFalse);
      expect(m.puedesHacerViralTuNarracion, isFalse);
      expect(m.puedesDarClaseMagistral, isFalse);
      expect(m.puedesHacerGalaBenefica, isFalse);
      expect(m.puedesHacerRondaDeLlamadas, isFalse);
      expect(m.puedesIrDeInvitado, isFalse);
      expect(m.puedesComerConLaPromotora, isFalse);
    });
  });
}
