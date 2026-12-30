// Las compras: la tienda (con una pasarela de mentira), lo que hace cada cosa,
// las ranuras de guardado, la segunda oportunidad y sus pantallas a 360 dp.
// Con CAPTURAS=1 deja PNG en build/capturas/compras/.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/compras.dart';
import 'package:mma_manager/editor_peleador_screen.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/partidas_screen.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tienda_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Map<String, double> _valores = {
  'vip_sin_anuncios': 2.99, 'editor_peleador': 1.99, 'tres_partidas': 1.99, 'rejuvenecer': 0.99,
  'segunda_oportunidad': 0.49, 'segunda_oportunidad_3': 0.99, 'puesta_a_punto': 0.49, 'bolsa_campeon': 0.99,
  'pack_leyenda': 6.99, 'pack_combate': 2.99,
};

class _Pasarela implements PasarelaDeCompras {
  final _c = StreamController<List<CompraDeTienda>>.broadcast();
  final List<String> completadas = [];
  int restauradas = 0;
  bool hay = true, abre = true, falla = false;
  List<CompraDeTienda> alRestaurar = const [];

  void manda(CompraDeTienda c) => _c.add([c]);

  @override
  Stream<List<CompraDeTienda>> get compras => _c.stream;
  @override
  Future<bool> disponible() async => hay;
  @override
  Future<List<ProductoDeTienda>> productos(Set<String> ids) async => [for (final i in ids) ProductoDeTienda(i, '${_valores[i]} €', valor: _valores[i]!)];
  @override
  Future<bool> comprar(ProductoDeTienda p, {required bool consumible}) async => abre;
  @override
  Future<void> completar(CompraDeTienda c, {required bool consumible}) async {
    if (falla) throw StateError('consumir');
    completadas.add(c.producto);
  }

  @override
  Future<void> restaurar() async {
    restauradas++;
    if (alRestaurar.isNotEmpty) _c.add(alRestaurar);
  }
}

CompraDeTienda _hecha(Articulo a, [String? pedido]) => CompraDeTienda(a.id, EstadoDeCompra.hecha, pedido: pedido);
Future<void> _espera() => Future<void>.delayed(const Duration(milliseconds: 20));

Manager _mgr() {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'WOW');
  final m = Manager(
    name: 'P',
    currentFighter: Fighter(
      name: 'Maximiliano Fernández', nickname: 'El Test', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 62, grappling: 60, submissions: 58, takedownDefense: 60,
      power: 60, cardio: 62, chin: 62, discipline: 70,
      injuryProneness: 70, fightIq: 60, charisma: 60,
    )
      ..rank = 9
      ..wins = 5,
  )
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 100000
    ..mercadoVivo = false
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 4
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  m.currentOffer = null;
  m.pendingEvent = null;
  return m;
}

void _firmar(Manager m) {
  final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank >= 6);
  m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 8000);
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
  final iconos = FontLoader('MaterialIcons');
  final ruta = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    iconos.addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())));
    await iconos.load();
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
  await t.runAsync(_espera);
  await t.pump(const Duration(milliseconds: 500));
  await _captura(t, nombre);
}

Future<void> _captura(WidgetTester t, String nombre) async {
  expect(t.takeException(), isNull, reason: nombre);
  if (Platform.environment['CAPTURAS'] == null) return;
  await t.runAsync(() async {
    final b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await b.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/compras').createSync(recursive: true);
    File('build/capturas/compras/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  late _Pasarela tienda;
  final Compras c = Compras.instancia;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _fuentes();
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await c.reiniciar();
    await SaveGame.cargarRanura();
    tienda = _Pasarela();
  });
  tearDown(() async {
    await c.reiniciar();
    setLang('es');
  });

  group('la tienda', () {
    test('una permanente se queda, y sobrevive a cerrar la app', () async {
      await c.conectar(tienda);
      expect(c.precioDe(Articulo.vip), '2.99 €');
      await c.comprar(Articulo.vip);
      expect(c.comprando, Articulo.vip);
      tienda.manda(_hecha(Articulo.vip, 'p1'));
      await _espera();
      expect(Compras.vip, isTrue);
      expect(c.comprando, isNull);
      expect(tienda.completadas, ['vip_sin_anuncios']);
      await c.reiniciar();
      expect(Compras.vip, isFalse);
      await c.cargar();
      expect(Compras.vip, isTrue);
    });

    test('las de usar van al saldo, el pack da tres y se gastan de una en una', () async {
      await c.conectar(tienda);
      tienda
        ..manda(_hecha(Articulo.segunda3, 'p1'))
        ..manda(_hecha(Articulo.segunda, 'p2'));
      await _espera();
      expect(c.cuantos(Articulo.segunda), 4);
      expect(await c.gastar(Articulo.segunda), isTrue);
      await c.reiniciar();
      await c.cargar();
      expect(c.cuantos(Articulo.segunda), 3);
      expect(await c.gastar(Articulo.puesta), isFalse);
    });

    test('la misma compra no se entrega dos veces', () async {
      await c.conectar(tienda);
      tienda
        ..manda(_hecha(Articulo.bolsa, 'p1'))
        ..manda(_hecha(Articulo.bolsa, 'p1'));
      await _espera();
      expect(c.cuantos(Articulo.bolsa), 1);
      expect(tienda.completadas.length, 2);
    });

    test('pendiente no da nada hasta que se confirma', () async {
      await c.conectar(tienda);
      await c.comprar(Articulo.bolsa);
      tienda.manda(const CompraDeTienda('bolsa_campeon', EstadoDeCompra.pendiente));
      await _espera();
      expect(c.cuantos(Articulo.bolsa), 0);
      expect(tienda.completadas, isEmpty);
      expect(c.aviso, isNotEmpty);
      tienda.manda(_hecha(Articulo.bolsa, 'p9'));
      await _espera();
      expect(c.cuantos(Articulo.bolsa), 1);
    });

    test('cancelar (sin decir de qué), fallar o no abrir no bloquean', () async {
      await c.conectar(tienda);
      await c.comprar(Articulo.editor);
      tienda.manda(const CompraDeTienda('', EstadoDeCompra.cancelada));
      await _espera();
      expect(c.comprando, isNull);
      await c.comprar(Articulo.editor);
      tienda.manda(const CompraDeTienda('editor_peleador', EstadoDeCompra.fallida));
      await _espera();
      expect(c.comprando, isNull);
      expect(c.tiene(Articulo.editor), isFalse);
      tienda.abre = false;
      await c.comprar(Articulo.editor);
      expect(c.comprando, isNull);
      expect(tienda.restauradas, 2);
    });

    test('restaurar devuelve las permanentes', () async {
      await c.conectar(tienda);
      await c.restaurar();
      expect(tienda.restauradas, 1);
      tienda.manda(_hecha(Articulo.partidas, 'viejo'));
      await _espera();
      expect(c.tiene(Articulo.partidas), isTrue);
    });

    test('tres compras seguidas de lo mismo se guardan, y se gastan cuando se quiera', () async {
      await c.conectar(tienda);
      for (int i = 0; i < 3; i++) {
        await c.comprar(Articulo.rejuvenecer);
        expect(c.comprando, Articulo.rejuvenecer);
        tienda.manda(_hecha(Articulo.rejuvenecer, 'p$i'));
        await _espera();
        expect(c.comprando, isNull);
      }
      expect(c.cuantos(Articulo.rejuvenecer), 3);
      await c.gastar(Articulo.rejuvenecer);
      await c.reiniciar();
      await c.cargar();
      expect(c.cuantos(Articulo.rejuvenecer), 2);
    });

    test('varias de una vez en la misma compra', () async {
      await c.conectar(tienda);
      tienda.manda(const CompraDeTienda('puesta_a_punto', EstadoDeCompra.hecha, pedido: 'p1', cantidad: 3));
      await _espera();
      expect(c.cuantos(Articulo.puesta), 3);
    });

    test('si no se puede consumir, se entrega una vez y se reintenta al volver a comprar', () async {
      await c.conectar(tienda);
      tienda.falla = true;
      tienda.manda(_hecha(Articulo.bolsa, 'p1'));
      await _espera();
      expect(c.cuantos(Articulo.bolsa), 1);
      expect(tienda.completadas, isEmpty);
      // La tienda no deja comprarla otra vez: se mira lo que hay y se consume.
      tienda
        ..falla = false
        ..abre = false
        ..alRestaurar = [const CompraDeTienda('bolsa_campeon', EstadoDeCompra.hecha, pedido: 'p1', restaurada: true)];
      await c.comprar(Articulo.bolsa);
      await _espera();
      expect(tienda.completadas, ['bolsa_campeon']);
      expect(c.cuantos(Articulo.bolsa), 1, reason: 'no se regala otra');
      expect(c.comprando, isNull);
    });

    test('"ya lo tienes" llega como fallo: se recupera', () async {
      await c.conectar(tienda);
      tienda.alRestaurar = [const CompraDeTienda('vip_sin_anuncios', EstadoDeCompra.hecha, pedido: 'p1', restaurada: true)];
      tienda.manda(const CompraDeTienda('', EstadoDeCompra.fallida));
      await _espera();
      expect(Compras.vip, isTrue);
    });

    test('lo que se paga con la app cerrada llega al abrir la tienda', () async {
      await c.conectar(tienda);
      tienda.alRestaurar = [const CompraDeTienda('segunda_oportunidad_3', EstadoDeCompra.hecha, pedido: 'p1', restaurada: true)];
      await c.refrescar();
      await _espera();
      expect(c.cuantos(Articulo.segunda), 3);
      await c.refrescar();
      await _espera();
      expect(c.cuantos(Articulo.segunda), 3);
    });

    test('sin conexión al arrancar, se conecta al abrir la tienda', () async {
      tienda.hay = false;
      await c.conectar(tienda);
      expect(c.disponible, isFalse);
      tienda.hay = true;
      await c.refrescar();
      expect(c.disponible, isTrue);
      expect(c.precioDe(Articulo.packLeyenda), isNotNull);
    });

    test('el Pack Leyenda da lo permanente y lo de usar', () async {
      await c.conectar(tienda);
      tienda.manda(_hecha(Articulo.packLeyenda, 'p1'));
      await _espera();
      expect(Compras.vip, isTrue);
      expect(c.tiene(Articulo.editor) && c.tiene(Articulo.partidas) && c.tiene(Articulo.packLeyenda), isTrue);
      expect([for (final a in [Articulo.rejuvenecer, Articulo.segunda, Articulo.puesta, Articulo.bolsa]) c.cuantos(a)],
          [2, 3, 3, 2]);
      // La tienda lo vuelve a mandar: nada se repite.
      tienda.manda(_hecha(Articulo.packLeyenda, 'p1'));
      await _espera();
      expect(c.cuantos(Articulo.rejuvenecer), 2);
      await c.comprar(Articulo.packLeyenda);
      expect(c.comprando, isNull, reason: 'se compra una vez');
    });

    test('restaurar el Pack Leyenda en otro móvil devuelve solo lo permanente', () async {
      await c.conectar(tienda);
      tienda.manda(const CompraDeTienda('pack_leyenda', EstadoDeCompra.hecha, pedido: 'p1', restaurada: true));
      await _espera();
      expect(Compras.vip && c.tiene(Articulo.editor) && c.tiene(Articulo.partidas), isTrue);
      expect(c.cuantos(Articulo.rejuvenecer), 0);
    });

    test('el Pack de combate se puede repetir, y se entrega aunque llegue al restaurar', () async {
      await c.conectar(tienda);
      tienda
        ..manda(_hecha(Articulo.packCombate, 'p1'))
        ..manda(const CompraDeTienda('pack_combate', EstadoDeCompra.hecha, pedido: 'p2', restaurada: true));
      await _espera();
      expect([for (final a in [Articulo.rejuvenecer, Articulo.segunda, Articulo.puesta, Articulo.bolsa]) c.cuantos(a)],
          [2, 6, 6, 2]);
      expect(Compras.vip, isFalse);
    });

    test('el ahorro de un pack es el de verdad, y no cuenta lo que ya tienes', () async {
      await c.conectar(tienda);
      // 2,99 + 1,99 + 1,99 + 2 x 0,99 + 0,99 + 3 x 0,49 + 2 x 0,99 = 13,39.
      expect(c.ahorroDe(Articulo.packLeyenda), 47);
      expect(c.ahorroDe(Articulo.packCombate), 32); // 4,44
      tienda
        ..manda(_hecha(Articulo.vip, 'a'))
        ..manda(_hecha(Articulo.editor, 'b'))
        ..manda(_hecha(Articulo.partidas, 'c'));
      await _espera();
      expect(c.ahorroDe(Articulo.packLeyenda), 0, reason: 'ya no compensa: 6,42 suelto');
      expect(c.ahorroDe(Articulo.bolsa), 0);
    });

    test('lo que manda Google: sin pagar, sin entregar, ya entregado y varias de una vez', () {
      CompraDeTienda de(PurchaseStateWrapper estado, {bool confirmada = false, int? cantidad, String pedido = 'GPA.1'}) {
        final d = GooglePlayPurchaseDetails.fromPurchase(PurchaseWrapper(
          orderId: pedido,
          packageName: 'com.bestar.mma',
          purchaseTime: 0,
          purchaseToken: 'recibo',
          signature: '',
          products: const ['puesta_a_punto'],
          isAutoRenewing: false,
          originalJson: cantidad == null ? '{}' : '{"quantity":$cantidad}',
          developerPayload: '',
          isAcknowledged: confirmada,
          purchaseState: estado,
        )).single;
        return PasarelaReal.aCompra(d..status = PurchaseStatus.restored);
      }

      expect(de(PurchaseStateWrapper.pending).estado, EstadoDeCompra.pendiente, reason: 'sin pagar no se da nada');
      final faltaba = de(PurchaseStateWrapper.purchased);
      expect((faltaba.estado, faltaba.restaurada), (EstadoDeCompra.hecha, false));
      expect(de(PurchaseStateWrapper.purchased, confirmada: true).restaurada, isTrue);
      expect(de(PurchaseStateWrapper.purchased, cantidad: 3).cantidad, 3);
      expect(de(PurchaseStateWrapper.purchased, pedido: '').pedido, 'recibo');
    });

    test('sin tienda no se compra, pero lo que hay sigue ahí', () async {
      tienda.hay = false;
      await c.conectar(tienda);
      expect(c.disponible, isFalse);
      await c.comprar(Articulo.vip);
      expect(c.comprando, isNull);
    });

    testWidgets('con VIP la recompensa llega al momento', (t) async {
      await t.runAsync(() async {
        await c.conectar(tienda);
        tienda.manda(_hecha(Articulo.vip, 'p1'));
        await _espera();
      });
      bool dada = false;
      await t.pumpWidget(MaterialApp(
        home: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => AdService.showRewarded(ctx,
                title: 'a', description: 'b', rewardLabel: 'c', preguntar: true, onRewarded: () => dada = true),
            child: const Text('x'),
          ),
        ),
      ));
      await t.tap(find.text('x'));
      await t.pump();
      expect(dada, isTrue);
      expect(find.byType(Dialog), findsNothing);
      expect(AdService.etiqueta('algo'), 'algo');
    });
  });

  group('lo que hace cada cosa', () {
    test('rejuvenecer: 18 años y cuerpo nuevo, con lo suyo', () {
      final m = _mgr();
      final f = m.currentFighter
        ..maxChin = 60
        ..maxCardio = 70
        ..cortesExtremos = 4;
      final int golpeo = f.striking;
      expect(m.porQueNoRejuvenecer, isNull);
      m.rejuvenecer();
      expect(f.age, 18);
      expect(f.maxChin, 100);
      expect(f.cortesExtremos, 0);
      expect(f.striking, golpeo);
      expect(f.wins, 5);
      expect(m.rejuvenecimientos, 1);
      expect(m.hitos.any((h) => h.titulo == 'Rejuvenece'), isTrue);
      expect(m.porQueNoRejuvenecer, isNotNull);
      expect(m.forcedRetirementReason, isNull);
      f.age = 40;
      expect(m.porQueNoRejuvenecer, isNull, reason: 'sin límite de veces');
    });

    test('puesta a punto: solo si hace falta, y lo quita todo', () {
      final m = _mgr()
        ..fatigue = 0
        ..injuredWeeks = 0;
      expect(m.porQueNoPuestaAPunto, isNotNull);
      m
        ..fatigue = 80
        ..injuredWeeks = 6
        ..suspensionMedica = 4
        ..suspensionHastaAlta = true;
      expect(m.porQueNoPuestaAPunto, isNull);
      m.puestaAPunto();
      expect((m.fatigue, m.injuredWeeks, m.suspendido), (0, 0, false));
    });

    test('la bolsa crece con el nivel', () {
      final m = _mgr();
      final int antes = m.money, bolsa = m.bolsaDelCampeon;
      expect(bolsa, greaterThanOrEqualTo(15000));
      m.cobrarBolsaDelCampeon();
      expect(m.money, antes + bolsa);
      final ufa = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
      final rico = _mgr()
        ..currentLeague = ufa
        ..currentContractPurse = 150000;
      expect(rico.bolsaDelCampeon, greaterThan(bolsa));
    });

    test('VIP: la recompensa del cansancio, cada diez días', () {
      final m = _mgr();
      expect(m.diasParaRecompensa('fatiga'), 0);
      m.apuntarRecompensa('fatiga');
      expect(m.diasParaRecompensa('fatiga'), 10);
      expect(m.diasParaRecompensa('lesion'), 0);
    });

    test('el editor: no pasa del techo, no repite nombres y arrastra las habilidades', () {
      final m = _mgr();
      final f = m.currentFighter..potentialCap = 80;
      Map<AtributoEditable, int> v() => {for (final a in AtributoEditable.values) a: m.valorDe(a)};
      String? editar({String? nombre, Map<AtributoEditable, int>? valores}) => m.editarPeleador(
          nombre: nombre ?? f.name, apodo: 'Nuevo', pais: 'Japón', estilo: FightingStyle.wrestler, valores: valores ?? v());
      final String otro = m.getLeagueRanking(m.currentLeague!).firstWhere((x) => x != f).name;
      expect(editar(nombre: otro), isNotNull);
      expect(editar(nombre: ' '), isNotNull);
      final Map<String, int> antes = {...f.subSkills};
      expect(editar(nombre: 'Otro Nombre', valores: v()..[AtributoEditable.golpeo] = 99), isNull);
      expect(f.name, 'Otro Nombre');
      expect(f.nickname, 'Nuevo');
      expect(f.fightingStyle, FightingStyle.wrestler);
      expect(m.paisDelJugador, 'Japón');
      expect(f.striking, 80);
      for (final k in kSubSkillsByCategory['striking']!) {
        if (antes.containsKey(k)) expect(f.subSkills[k]!, greaterThan(antes[k]!));
      }
    });

    test('renombrarse no pierde el cinturón ni el sitio en el ranking', () {
      final m = _mgr();
      final f = m.currentFighter;
      final String clave = '${m.currentLeague!.acronym}_${f.weightClass}';
      m.leagueChampions[clave] = LeagueChampion(m.currentLeague!.acronym, f.weightClass, f.name, monthWon: 1, yearWon: m.year);
      m.editarPeleador(nombre: 'Otro Nombre', apodo: '', pais: 'España', estilo: f.fightingStyle, valores: const {});
      expect(m.leagueChampions[clave]!.fighterName, 'Otro Nombre');
      final r = m.getLeagueRanking(m.currentLeague!);
      expect(r.where((x) => x.name == 'Maximiliano Fernández'), isEmpty);
    });
  });

  group('tres partidas', () {
    test('cada ranura es suya y la primera es la de siempre', () async {
      final m = _mgr();
      await SaveGame.save(m);
      final p = await SharedPreferences.getInstance();
      expect(p.containsKey('mma_manager_save_v1'), isTrue);
      await SaveGame.ponerRanura(1);
      expect(await SaveGame.exists(), isFalse);
      final otro = _mgr()..currentFighter.name = 'Otra Carrera';
      await SaveGame.save(otro);
      await SaveGame.ponerRanura(0);
      expect((await SaveGame.load())!.currentFighter.name, 'Maximiliano Fernández');
      expect((await SaveGame.resumenDe(1))!.fighterName, 'Otra Carrera');
      expect(await SaveGame.resumenDe(2), isNull);
      await SaveGame.delete();
      expect((await SaveGame.resumenDe(1))!.fighterName, 'Otra Carrera');
      // Y se recuerda cuál era.
      await SaveGame.ponerRanura(1);
      await SaveGame.cargarRanura();
      expect(SaveGame.ranura, 1);
    });
  });

  group('segunda oportunidad', () {
    test('perder la deja lista; vuelve a esa noche, una sola vez', () async {
      final m = _mgr();
      _firmar(m);
      final String rival = m.scheduledFight!.opponent.name;
      SaveGame.recordarAntesDeLaPelea(m);
      m.currentFighter.losses++;
      m.money -= 5000;
      m.scheduledFight = null;
      await SaveGame.cerrarLaPelea(perdida: true);
      await SaveGame.save(m);
      expect(await SaveGame.haySegundaOportunidad(), isTrue);
      final v = (await SaveGame.usarSegundaOportunidad())!;
      expect(v.currentFighter.losses, 0);
      expect(v.money, 100000);
      expect(v.scheduledFight!.opponent.name, rival);
      expect(v.tieneMundo, isTrue);
      expect(await SaveGame.haySegundaOportunidad(), isFalse);
      // Lo guardado es ya lo de antes.
      final g = (await SaveGame.load())!;
      expect(g.currentFighter.losses, 0);
      expect(g.peleaRepetida, isNotEmpty);
      // Si se vuelve a perder la misma, no hay otra.
      SaveGame.recordarAntesDeLaPelea(g);
      await SaveGame.cerrarLaPelea(perdida: true);
      expect(await SaveGame.haySegundaOportunidad(), isFalse);
    });

    test('solo se ofrece las tres semanas siguientes a la pelea', () async {
      final m = _mgr();
      _firmar(m);
      SaveGame.recordarAntesDeLaPelea(m);
      await SaveGame.cerrarLaPelea(perdida: true);
      expect(SaveGame.aTiempoDeRepetir(m), isTrue);
      for (int i = 0; i < 10; i++) {
        m.advanceWeek();
      }
      expect(SaveGame.aTiempoDeRepetir(m), isTrue);
      m.month += 1;
      expect(SaveGame.aTiempoDeRepetir(m), isFalse);
    });

    test('si la app se cierra a mitad de la pelea, la derrota también se puede repetir', () async {
      final m = _mgr();
      _firmar(m);
      await SaveGame.save(m);
      SaveGame.recordarAntesDeLaPelea(m);
      await SaveGame.marcarPelea(true); // la campana
      await _espera();
      expect(await SaveGame.haySegundaOportunidad(), isFalse, reason: 'con la pelea en marcha, todavía no');
      await SaveGame.ponerRanura(SaveGame.ranura); // la app se cierra: nada queda en memoria
      final g = (await SaveGame.load())!;
      expect(await SaveGame.hayPeleaInterrumpida(), isTrue);
      expect(await SaveGame.cerrarLaPelea(perdida: true), isTrue);
      g.currentFighter.losses++;
      g.scheduledFight = null;
      await SaveGame.save(g);
      await SaveGame.marcarPelea(false);
      expect(await SaveGame.haySegundaOportunidad(), isTrue);
      final v = (await SaveGame.usarSegundaOportunidad())!;
      expect(v.currentFighter.losses, 0);
      expect(v.scheduledFight, isNotNull);
      expect(v.tieneMundo, isTrue);
    });

    test('la partida de antes ya no se guarda encima de la noche a la que vuelves', () async {
      final m = _mgr();
      _firmar(m);
      SaveGame.recordarAntesDeLaPelea(m);
      m.currentFighter.losses++;
      m.scheduledFight = null;
      await SaveGame.cerrarLaPelea(perdida: true);
      await SaveGame.save(m);
      final v = (await SaveGame.usarSegundaOportunidad())!;
      await SaveGame.save(m); // el Inicio de antes, al cerrarse
      expect((await SaveGame.load())!.currentFighter.losses, 0);
      v.money = 777;
      await SaveGame.save(v);
      expect((await SaveGame.load())!.money, 777);
    });

    test('también en boxeo', () async {
      final m = _mgr();
      _firmar(m);
      m.scheduledFight!.boxeo = true;
      SaveGame.recordarAntesDeLaPelea(m);
      await SaveGame.marcarPelea(true);
      expect(await SaveGame.cerrarLaPelea(perdida: true), isTrue);
      await SaveGame.marcarPelea(false);
      final v = (await SaveGame.usarSegundaOportunidad())!;
      expect(v.scheduledFight!.boxeo, isTrue);
      // Repetida: si se vuelve a perder, no hay otra.
      SaveGame.recordarAntesDeLaPelea(v);
      await SaveGame.marcarPelea(true);
      expect(await SaveGame.cerrarLaPelea(perdida: true), isFalse);
      await SaveGame.marcarPelea(false);
    });

    test('ganar no la deja, y la siguiente pelea borra la anterior', () async {
      final m = _mgr();
      _firmar(m);
      SaveGame.recordarAntesDeLaPelea(m);
      await SaveGame.cerrarLaPelea(perdida: false);
      expect(await SaveGame.haySegundaOportunidad(), isFalse);
      SaveGame.recordarAntesDeLaPelea(m);
      await SaveGame.cerrarLaPelea(perdida: true);
      expect(await SaveGame.haySegundaOportunidad(), isTrue);
      await SaveGame.marcarPelea(true); // la campana de la siguiente
      expect(await SaveGame.haySegundaOportunidad(), isFalse);
      expect(await SaveGame.usarSegundaOportunidad(), isNull);
    });
  });

  group('pantallas', () {
    for (final idioma in ['es', 'en', 'pt']) {
      testWidgets('tienda, partidas y editor a 360 dp ($idioma)', (t) async {
        setLang(idioma);
        late Manager m;
        await t.runAsync(() async {
          m = _mgr()..fatigue = 50;
          await SaveGame.save(m);
          await c.conectar(tienda);
        });
        await _montar(t, TiendaScreen(manager: m), '${idioma}_tienda');
        await t.drag(find.byKey(const Key('listaTienda')), const Offset(0, -900));
        await t.pump(const Duration(milliseconds: 300));
        await _captura(t, '${idioma}_tienda_2');
        await t.runAsync(() async {
          for (final a in Articulo.values) {
            tienda.manda(_hecha(a, a.id));
          }
          await _espera();
        });
        await _montar(t, TiendaScreen(manager: m), '${idioma}_tienda_con_todo');
        await t.drag(find.byKey(const Key('listaTienda')), const Offset(0, -900));
        await t.pump(const Duration(milliseconds: 300));
        await _captura(t, '${idioma}_tienda_con_todo_2');
        await _montar(t, const PartidasScreen(), '${idioma}_partidas');
        expect(find.byKey(const Key('ranura-2')), findsOneWidget);
        await _montar(t, EditorPeleadorScreen(manager: m), '${idioma}_editor');
        await t.drag(find.byType(ListView).first, const Offset(0, -700));
        await t.pump(const Duration(milliseconds: 300));
        await _captura(t, '${idioma}_editor_2');
        await _montar(t, SettingsScreen(alSalirAlMenu: () async {}), '${idioma}_ajustes');
      });
    }

    testWidgets('tras perder sale en Inicio, y lleva otra vez a la pelea', (t) async {
      late Manager despues;
      await t.runAsync(() async {
        final m = _mgr();
        _firmar(m);
        SaveGame.recordarAntesDeLaPelea(m);
        await SaveGame.cerrarLaPelea(perdida: true);
        m.currentFighter.losses = 1;
        m.scheduledFight = null;
        await SaveGame.save(m);
        despues = (await SaveGame.load())!;
        await c.conectar(tienda);
        tienda.manda(_hecha(Articulo.segunda, 'p1'));
        await _espera();
      });
      await _montar(t, HomeScreen(manager: despues), 'inicio_segunda');
      await t.pump(const Duration(milliseconds: 500));
      final fila = find.byKey(const Key('filaSegunda'));
      expect(fila, findsOneWidget);
      await t.ensureVisible(fila);
      await t.pump(const Duration(milliseconds: 300));
      await _captura(t, 'inicio_segunda_2');
      await t.tap(fila);
      await t.pump(const Duration(milliseconds: 500));
      await _captura(t, 'segunda_confirmar');
      await t.tap(find.byKey(const Key('usarSegunda')));
      for (int i = 0; i < 20; i++) {
        await t.runAsync(_espera);
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(t.takeException(), isNull);
      final home = t.widget<HomeScreen>(find.byType(HomeScreen));
      expect(home.manager.scheduledFight, isNotNull);
      expect(home.manager.currentFighter.losses, 0);
      expect(c.cuantos(Articulo.segunda), 0);
      expect(find.byKey(const Key('filaSegunda')), findsNothing);
      await _captura(t, 'segunda_vuelta');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('desde Ajustes, guardar y salir al menú', (t) async {
      late Manager m;
      await t.runAsync(() async => m = _mgr()..money = 4321);
      await _montar(t, HomeScreen(manager: m), 'salir_1');
      await t.tap(find.byKey(const Key('ajustesArriba')));
      await t.pumpAndSettle();
      final boton = find.byKey(const Key('salirAlMenu'));
      await t.scrollUntilVisible(boton, 200, scrollable: find.byType(Scrollable).last);
      await t.ensureVisible(boton);
      await t.pump();
      await t.tap(boton);
      for (int i = 0; i < 15; i++) {
        await t.runAsync(_espera);
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(t.takeException(), isNull);
      expect(find.byType(MainMenuScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      await t.runAsync(() async => expect((await SaveGame.load())!.money, 4321));
      await _captura(t, 'menu');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('usar la puesta a punto desde la tienda', (t) async {
      late Manager m;
      await t.runAsync(() async {
        m = _mgr()..fatigue = 50;
        await c.conectar(tienda);
        tienda.manda(_hecha(Articulo.puesta, 'p1'));
        await _espera();
      });
      await _montar(t, TiendaScreen(manager: m), 'usar');
      final boton = find.byKey(const Key('usar-puesta_a_punto'));
      await t.scrollUntilVisible(boton, 200, scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(boton);
      await t.pump();
      await t.tap(boton);
      await t.pumpAndSettle();
      expect(m.fatigue, 50, reason: 'pide confirmar');
      await t.tap(find.byKey(const Key('usarCompra')));
      for (int i = 0; i < 10; i++) {
        await t.runAsync(_espera);
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(m.fatigue, 0);
      expect(c.cuantos(Articulo.puesta), 0);
      expect(t.takeException(), isNull);
    });

    testWidgets('usar rejuvenecer pide confirmar', (t) async {
      late Manager m;
      await t.runAsync(() async {
        m = _mgr();
        await c.conectar(tienda);
        tienda.manda(_hecha(Articulo.rejuvenecer, 'p1'));
        await _espera();
      });
      await _montar(t, TiendaScreen(manager: m), 'usar2');
      final boton = find.byKey(const Key('usar-rejuvenecer'));
      await t.scrollUntilVisible(boton, 200, scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(boton);
      await t.pump();
      await t.tap(boton);
      await t.pumpAndSettle();
      expect(m.currentFighter.age, 34);
      await t.tap(find.byKey(const Key('usarCompra')));
      for (int i = 0; i < 10; i++) {
        await t.runAsync(_espera);
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(m.currentFighter.age, 18);
      expect(c.cuantos(Articulo.rejuvenecer), 0);
    });
  });
}
