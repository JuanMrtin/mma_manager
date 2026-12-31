// Un móvil pequeño de verdad: 360 x 640 dp. Cada pantalla rediseñada tiene que
// pintarse ahí sin desbordar; un desborde en release se ve como una franja rota.
// Se recorre en los tres idiomas: el inglés y el portugués ocupan más.
// Con CAPTURAS=1 deja además PNG con las fuentes de verdad en
// build/capturas/idiomas/, para mirarlos a ojo.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/amigos_screen.dart';
import 'package:mma_manager/cuenta.dart';
import 'package:mma_manager/mi_perfil_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mesa_negociacion.dart';
import 'package:mma_manager/name_editor_screen.dart';
import 'package:mma_manager/paquetes_screen.dart';
import 'package:mma_manager/patrimonio.dart';
import 'package:mma_manager/pesaje_screen.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/retirement_screen.dart';
import 'package:mma_manager/shop.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/variador.dart';
import 'package:mma_manager/videos.dart';
import 'package:mma_manager/phone/app_tubo.dart';
import 'package:mma_manager/vida.dart';
import 'package:mma_manager/widgets/canal_ui.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ayudas/cuenta_llena.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: 'El Test', age: 27,
      weightClass: 'Light Heavyweight (205 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 65,
      injuryProneness: 70, fightIq: 72, charisma: 60,
    );

Manager _mgr() => Manager(name: 'P', currentFighter: _f('Maximiliano Fernández de la Vega'))
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..money = 2500000
  ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
  ..fightsLeftOnContract = 3
  ..contractSize = 4
  ..currentContractPurse = 150000;

final bool _capturas = Platform.environment['CAPTURAS'] != null;
String _idioma = 'es';
final GlobalKey _marco = GlobalKey();

/// El texto como sale en pantalla en el idioma de la prueba.
String _t(String es) => traducir(es);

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

Future<void> _montar(WidgetTester t, Widget pantalla) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    home: pantalla,
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _sinDesbordes(WidgetTester t, String donde) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$_idioma, $donde: $e');
  if (!_capturas) return;
  // Las fotos se decodifican de verdad, fuera del reloj falso: que salgan.
  for (int i = 0; i < 2; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/idiomas').createSync(recursive: true);
    final String nombre = donde.replaceAll(RegExp(r'[^A-Za-z0-9áéíóúñ]+'), '_');
    File('build/capturas/idiomas/${_idioma}_$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Pasa las páginas del inicio del móvil hasta que se ve el icono de [id].
Future<void> _irAlApp(WidgetTester t, String id) async {
  final icono = find.byKey(Key('app-$id'));
  for (int i = 0; i < 2 && icono.evaluate().isEmpty; i++) {
    await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
    await t.pumpAndSettle();
  }
  for (int i = 0; i < 2 && icono.evaluate().isEmpty; i++) {
    await t.drag(find.byKey(const Key('paginasApps')), const Offset(300, 0));
    await t.pumpAndSettle();
  }
  expect(icono, findsOneWidget, reason: 'la app $id no está en ninguna página');
}

void main() {
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });
  for (final idioma in kIdiomas) {
    group(idioma, () {
      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        // La cuenta de Mi perfil vive en memoria: cada prueba, sin la de la anterior.
        Cuenta.olvidar();
        await setLang(idioma);
        _idioma = idioma;
      });
      _pruebas();
    });
  }
}

void _pruebas() {

  testWidgets('menú', (t) async {
    await _montar(t, const MainMenuScreen());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(seconds: 1));
    await _sinDesbordes(t, 'menú');
  });

  testWidgets('Mi perfil, vacío y lleno', (t) async {
    Cuenta.olvidar();
    await t.runAsync(Cuenta.cargar);
    await _montar(t, const MiPerfilScreen());
    await _sinDesbordes(t, 'mi perfil vacío');
    await cuentaLlena(t);
    await _montar(t, const MainMenuScreen());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(seconds: 1));
    await _sinDesbordes(t, 'menú con Mi perfil');
    await _montar(t, const MiPerfilScreen(key: ValueKey('lleno')));
    // La página se construye por partes: que acabe.
    await t.pumpAndSettle();
    await _sinDesbordes(t, 'mi perfil lleno');
    // Cada grupo de logros abierto, y hasta el final.
    for (final (g, _) in kGruposDeLogros) {
      final f = find.byKey(Key('grupo-$g'));
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tapAt(t.getTopLeft(f) + const Offset(60, 20));
      await t.pump(const Duration(milliseconds: 400));
      await _sinDesbordes(t, 'logros $g');
    }
    for (final k in ['titulosYMarcos', 'tusAmigos']) {
      await t.ensureVisible(find.byKey(Key(k)));
      await t.pump(const Duration(milliseconds: 300));
      await _sinDesbordes(t, 'mi perfil $k');
    }
  });

  testWidgets('invitar, comparar y la comparación', (t) async {
    final e = await cuentaLlena(t);
    await _montar(t, const InvitarScreen());
    await _sinDesbordes(t, 'invitar');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -2500));
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'invitar, abajo');
    await _montar(t, const CompararScreen());
    await _sinDesbordes(t, 'comparar');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -2500));
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'comparar, abajo');
    final amigo = e.amigos.values.firstWhere((a) => a.loInvitaste).perfil;
    await _montar(t, ComparacionScreen(amigo: amigo, guardado: true));
    await _sinDesbordes(t, 'comparación');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'comparación, abajo');
  });

  testWidgets('creación con ventaja de salida', (t) async {
    final e = await cuentaLlena(t);
    expect(e.ventajasDisponibles, greaterThan(0));
    await _montar(t, const CharacterCreationScreen());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.tap(find.text(_t('CREAR MI PELEADOR')));
    await t.pump(const Duration(milliseconds: 500));
    await t.scrollUntilVisible(find.byKey(const Key('ventajaDeSalida')), 200, scrollable: find.byType(Scrollable).first);
    await _sinDesbordes(t, 'dificultad con ventaja');
  });

  testWidgets('creación, paso a paso', (t) async {
    await _montar(t, const CharacterCreationScreen());
    await _sinDesbordes(t, 'cómo empiezas');
    await t.tap(find.text(_t('CREAR MI PELEADOR')));
    await t.pump(const Duration(milliseconds: 500));
    await _sinDesbordes(t, 'dificultad');
    await t.tap(find.text(_t('SIGUIENTE')));
    await t.pump(const Duration(milliseconds: 500));
    await _sinDesbordes(t, 'identidad');
    await t.enterText(find.byType(TextField).first, 'Nombre');
    await t.pump();
    // La estatura: alto para su peso, con el aviso de la báscula.
    await t.scrollUntilVisible(find.byKey(const Key('estatura-mas')), 200,
        scrollable: find.ancestor(of: find.byKey(const Key('usuarioDeRedes')), matching: find.byType(Scrollable)).first);
    for (int i = 0; i < 8; i++) {
      await t.tap(find.byKey(const Key('estatura-mas')));
    }
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    await _sinDesbordes(t, 'estatura alta');
    // Tu @ en las redes: la pista sale de tu nombre.
    await t.scrollUntilVisible(find.byKey(const Key('usuarioDeRedes')), -200,
        scrollable: find.ancestor(of: find.byKey(const Key('estatura-mas')), matching: find.byType(Scrollable)).first);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('nombre'), findsOneWidget, reason: 'la pista del @ sale del nombre');
    await t.enterText(find.descendant(of: find.byKey(const Key('usuarioDeRedes')), matching: find.byType(TextField)), 'el_toro.99');
    await t.pump();
    await _sinDesbordes(t, 'usuario en redes');
    await t.tap(find.text(_t('SIGUIENTE')));
    await t.pump(const Duration(milliseconds: 500));
    await _sinDesbordes(t, 'aspecto');
    await t.tap(find.byKey(const Key('piel-4')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text(_t('SIGUIENTE')));
    await t.pump(const Duration(milliseconds: 500));
    await _sinDesbordes(t, 'estilo');
    await t.tap(find.text(_t('SIGUIENTE')));
    await t.pump(const Duration(milliseconds: 500));
    await _sinDesbordes(t, 'puntos');
  });

  testWidgets('creación, eligiendo uno que ya existe', (t) async {
    await _montar(t, const CharacterCreationScreen());
    await t.scrollUntilVisible(find.text(_t('ELEGIR UNO QUE YA EXISTE')), 150, scrollable: find.byType(Scrollable).first);
    await t.pump();
    await t.tap(find.text(_t('ELEGIR UNO QUE YA EXISTE')));
    await t.pump(const Duration(milliseconds: 500));
    await _sinDesbordes(t, 'buscador vacío');
    await t.enterText(find.byKey(const Key('buscarPeleador')), 'Silva');
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'resultados');
  });

  testWidgets('paquetes de la comunidad', (t) async {
    await _montar(t, const PaquetesScreen());
    await _sinDesbordes(t, 'paquetes');
  });

  testWidgets('el pesaje: elegir, la báscula y lo que queda por decidir', (t) async {
    final m = _mgr();
    Future<void> abrir(String donde, {double? kilos}) async {
      m.clearWeightCutEffects();
      m.injuredWeeks = 0;
      m.fallosDePeso = 0;
      m.currentFighter
        ..weightClass = 'Light Heavyweight (205 lbs)'
        ..currentWeightKg = kilos ?? 101
        ..masaMagraKg = 84;
      m.scheduledFight = ScheduledFight(
          m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == m.currentFighter.weightClass && f.rank > 3),
          m.week, m.month, m.year, 90000);
      await _montar(t, PesajeScreen(key: ValueKey(donde), manager: m, hacer: (f) => f()));
      await _sinDesbordes(t, 'pesaje $donde');
    }

    await abrir('elegir');
    for (final i in [1, 2, 0]) {
      await t.tap(find.byKey(Key('metodo-$i')));
      await t.pump(const Duration(milliseconds: 400));
      await _sinDesbordes(t, 'pesaje metodo $i');
    }
    // La báscula: no se ha decidido nada hasta que se asienta.
    await t.tap(find.byKey(const Key('subirALaBascula')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 900));
    expect(find.byKey(const Key('selloDelPesaje')), findsNothing);
    await _sinDesbordes(t, 'pesaje en la bascula');
    // Tocando se salta.
    await t.tapAt(const Offset(180, 300));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('selloDelPesaje')), findsOneWidget);
    await _sinDesbordes(t, 'pesaje resultado');

    // En el peso no hay método que elegir.
    await abrir('ya en el peso', kilos: 93);
    expect(find.byKey(const Key('metodo-1')), findsNothing);
    await t.tap(find.byKey(const Key('subirALaBascula')));
    await t.pump();
    await t.pump(const Duration(seconds: 3));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(_t('DAS EL PESO')), findsOneWidget);
    await _sinDesbordes(t, 'pesaje en el peso, hecho');

    // Las que dejan algo por decidir, hasta dar con ellas.
    bool reintento = false, rival = false, hospital = false;
    for (int i = 0; i < 400 && !(reintento && rival && hospital); i++) {
      await t.pumpWidget(const SizedBox());
      m.clearWeightCutEffects();
      m.injuredWeeks = 0;
      m.fallosDePeso = 0;
      m.subidaObligada = false;
      m.currentFighter
        ..weightClass = 'Light Heavyweight (205 lbs)'
        ..cortesExtremos = 0
        ..currentWeightKg = i.isEven ? 104 : 93
        ..masaMagraKg = 84;
      m.scheduledFight = ScheduledFight(
          m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == m.currentFighter.weightClass && f.rank > 3),
          m.week, m.month, m.year, 90000);
      final r = m.attemptWeightCut(0);
      final d = m.pesaje?.pendiente;
      if (r.startsWith('AL HOSPITAL')) {
        hospital = true;
        continue;
      }
      if (d == DecisionDePeso.reintentar && !reintento) {
        reintento = true;
        await _montar(t, PesajeScreen(manager: m, hacer: (f) => f(), soloResultado: true));
        await _sinDesbordes(t, 'pesaje reintentar');
        await t.tap(find.byType(CtaButton));
        await t.pump();
        await t.pump(const Duration(seconds: 3));
        await t.pump(const Duration(milliseconds: 400));
        expect(m.pesaje?.pendiente, isNot(DecisionDePeso.reintentar));
        await _sinDesbordes(t, 'pesaje reintentado');
      } else if (d == DecisionDePeso.rivalFuera && !rival) {
        rival = true;
        await _montar(t, PesajeScreen(manager: m, hacer: (f) => f(), soloResultado: true));
        await _sinDesbordes(t, 'pesaje rival fuera');
        await t.tap(find.byType(GhostButton));
        await t.pump(const Duration(milliseconds: 400));
        expect(m.scheduledFight, isNull);
        expect(find.byKey(const Key('pesajeEntendido')), findsOneWidget);
        await _sinDesbordes(t, 'pesaje no pelear');
      }
    }
    expect(reintento && rival, isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('ajustes', (t) async {
    await _montar(t, const SettingsScreen());
    await _sinDesbordes(t, 'ajustes');
  });

  testWidgets('editor de nombres', (t) async {
    await _montar(t, const NameEditorScreen());
    await _sinDesbordes(t, 'editor');
  });

  testWidgets('retirada', (t) async {
    await _montar(t, RetirementScreen(resumen: _mgr().buildCareerSummary()));
    await _sinDesbordes(t, 'retirada');
  });

  // Huevo de Pascua: retirarse campeón pasados los 40.
  testWidgets('retirada con el cinturón puesto', (t) async {
    final m = _mgr();
    m.currentFighter
      ..age = 42
      ..rank = 0;
    m.retire('Cuelga los guantes', voluntaria: true);
    await _montar(t, RetirementScreen(resumen: m.buildCareerSummary()));
    await _sinDesbordes(t, 'retirada campeón');
    expect(find.byKey(const Key('despedidaDeCampeon')), findsOneWidget);
  });

  // Huevo de Pascua: siete toques al octógono de la ficha abren el vestuario.
  testWidgets('el vestuario', (t) async {
    final m = _mgr()
      ..golpesDados = 123456
      ..segundosEnLaJaula = 7384
      ..kmCorridos = 2345.6
      ..kilosCortados = 48.3;
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text(_t('PELEADOR')));
    await t.pump(const Duration(milliseconds: 400));
    for (int i = 0; i < 6; i++) {
      await t.tap(find.byKey(const Key('emblemaPeleador')));
      await t.pump(const Duration(milliseconds: 80));
    }
    expect(m.unlockedAchievements, isNot(contains('vestuario')));
    await t.tap(find.byKey(const Key('emblemaPeleador')));
    for (int i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _sinDesbordes(t, 'vestuario');
    expect(m.unlockedAchievements, contains('vestuario'));
    expect(find.text(_t('VESTUARIO')), findsWidgets);
    // La cifra va grande y la unidad al lado, en el mismo texto.
    expect(find.textContaining('123.456', findRichText: true), findsOneWidget);
    expect(find.textContaining(_t('golpes lanzados'), findRichText: true), findsOneWidget);
  });

  testWidgets('pelea', (t) async {
    await _montar(t, FightScreen(
      playerFighter: _f('Maximiliano Fernández de la Vega'),
      opponentFighter: _f('Constantinopolitano Papadopoulos'),
      cartel: 'Pelea por el título',
    ));
    await _sinDesbordes(t, 'cartel');
    await t.tap(find.text(_t('QUE SUENE LA CAMPANA')));
    await t.pump(const Duration(milliseconds: 300));
    // Atrás nada más sonar la campana (la pelea sigue seguro): el diálogo de
    // tirar la toalla. Más tarde, un KO podría haberla acabado ya.
    await t.binding.handlePopRoute();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await _sinDesbordes(t, 'tirar la toalla');
    await t.tap(find.byKey(const Key('seguirPeleando')));
    await t.pump(const Duration(milliseconds: 400));
    for (int i = 0; i < 5; i++) {
      if (find.text(_t('AVANZAR')).evaluate().isEmpty) break;
      await t.tap(find.text(_t('AVANZAR')), warnIfMissed: false);
      await t.pump(const Duration(seconds: 2));
    }
    await _sinDesbordes(t, 'combate');
  });

  testWidgets('pelea: el cutman en el descanso, en la fila de los consejos', (t) async {
    // Corto de gasolina: en el primer descanso va por debajo de 60 de aire y el
    // cutman tiene trabajo. Con 12 se ahogaba y la pelea se paraba antes del descanso.
    // Y un rival que no puede acabar la pelea en el primer asalto: con el
    // azar del motor, a veces la terminaba y no había descanso que enseñar.
    final Fighter yo = _f('Maximiliano Fernández de la Vega')
      ..cardio = 30
      ..maxCardio = 30
      ..chin = 99
      // Y que tampoco la acabe él: a veces ganaba en el primer asalto.
      ..striking = 20
      ..power = 20
      ..submissions = 20;
    final Fighter rival = _f('Constantinopolitano Papadopoulos')
      ..chin = 99
      ..striking = 20
      ..power = 20
      ..grappling = 20
      ..submissions = 20;
    // Y el azar, fijo: 4 de cada 100 veces ganaba por sumisión antes del descanso.
    sembrarAzar(1);
    addTearDown(() => sembrarAzar(null));
    await _montar(t, FightScreen(
      playerFighter: yo,
      opponentFighter: rival,
      cartel: 'Pelea por el título',
    ));
    await t.tap(find.text(_t('QUE SUENE LA CAMPANA')));
    await t.pump(const Duration(milliseconds: 300));
    // El vestuario: sin cutman (aún no hay nada que curar).
    expect(find.byKey(const Key('cutmanDeElite')), findsNothing);
    // Más toques que minutos: si un toque cae mientras salen las líneas del
    // minuto, solo las cuenta de golpe y no pasa al siguiente.
    for (int i = 0; i < 12; i++) {
      if (find.byKey(const Key('cutmanDeElite')).evaluate().isNotEmpty) break;
      if (find.text(_t('AVANZAR')).evaluate().isEmpty) break;
      await t.tap(find.text(_t('AVANZAR')), warnIfMissed: false);
      await t.pump(const Duration(seconds: 2));
    }
    expect(find.byKey(const Key('cutmanDeElite')), findsOneWidget, reason: '$_idioma: tras el primer asalto, sin aire (aire ${yo.currentStamina.round()}, cabeza ${yo.currentHeadHealth.round()}, '
            'botón ${find.text(_t('AVANZAR')).evaluate().length}, descanso ${find.textContaining('DESCANSO').evaluate().length})');
    await _sinDesbordes(t, 'cutman');
  });

  // Diciembre de 2026: en qué se gasta el dinero (lib/patrimonio.dart), con
  // todo a la vista: casa, familia, fundación, documental y la lista.
  testWidgets('el patrimonio, con todo', (t) async {
    final Manager m = _mgr();
    m.vida
      ..estado = EstadoSentimental.casado
      ..pareja = 'Constantina'
      ..hijos = 2;
    m.patrimonio
      ..casa = 2
      ..extras.add(ExtraDeCasa.sauna)
      ..documental = 1
      ..regaliaMensual = 13750
      ..mesesDeRegalias = 9
      ..donado = 60000;
    m.currentFighter.socialMediaFollowers = 400000;
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _irAlApp(t, 'dinero');
    await t.tap(find.byKey(const Key('app-dinero')), warnIfMissed: false);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('patrimonioNeto')), findsOneWidget);
    await _sinDesbordes(t, 'patrimonio');
    for (int i = 1; i <= 6; i++) {
      await t.drag(find.byType(ListView).last, const Offset(0, -420));
      await t.pump(const Duration(milliseconds: 200));
      await _sinDesbordes(t, 'patrimonio, abajo $i');
    }
  });

  // De sparring con otro (lib/de_sparring.dart): lo del día, el final y que en
  // el gimnasio no se entrene lo tuyo.
  testWidgets('de sparring', (t) async {
    final Manager m = _mgr()..scheduledFight = null;
    m.currentFighter.injuryProneness = 99;
    m.irDeSparring(m.idDe(m.mundo.first), sesiones: 2, pago: 1500);
    await _montar(t, HomeScreen(manager: m));
    expect(find.byKey(const Key('panelDeSparring')), findsOneWidget);
    await _sinDesbordes(t, 'de sparring');
    await t.tap(find.text(_t('GIMNASIO')));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('barraDelGimnasio')), findsNothing);
    await _sinDesbordes(t, 'gimnasio, de sparring');
    await t.tap(find.text(_t('INICIO')));
    await t.pump(const Duration(milliseconds: 400));
    final int antes = m.currentAbsWeek;
    await t.ensureVisible(find.text(_t('Ir con cabeza').toUpperCase()));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text(_t('Ir con cabeza').toUpperCase()));
    await t.pump(const Duration(milliseconds: 600));
    expect(m.currentAbsWeek, antes + 1);
    await _sinDesbordes(t, 'de sparring, tras una sesión');
  });

  // Cada pestaña de arriba abajo: lo que queda por debajo del primer
  // pantallazo también tiene que caber y verse.
  testWidgets('pestañas, de arriba abajo', (t) async {
    final Manager m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    for (final String pestana in ['INICIO', 'PELEADOR', 'GIMNASIO']) {
      await t.tap(find.text(_t(pestana)));
      await t.pump(const Duration(milliseconds: 400));
      for (int i = 1; i <= 4; i++) {
        await t.dragFrom(const Offset(180, 450), const Offset(0, -420));
        await t.pumpAndSettle();
        await _sinDesbordes(t, '$pestana abajo $i');
      }
    }
  });

  // Tu academia: la hoja, antes de montarla y ya con gente y equipo dentro;
  // montada, también lo que se añade (contratar e instalar).
  for (final bool montada in [false, true]) {
    testWidgets('gimnasio: tu academia${montada ? ' montada' : ''}', (t) async {
      final Manager m = _mgr()..money = 5000000;
      if (montada) {
        m.buildPlayerGym('Academia Vega');
        m.hireCoach(availableCoaches.first);
        m.installFacility(availableFacilities.first);
        m.installFacility(availableFacilities[1]);
      }
      await _montar(t, HomeScreen(manager: m));
      await t.tap(find.text(_t('GIMNASIO')));
      await t.pump(const Duration(milliseconds: 400));
      final boton = find.byKey(const Key('tuAcademia'));
      for (int i = 0; i < 25 && boton.evaluate().isEmpty; i++) {
        await t.dragFrom(const Offset(180, 450), const Offset(0, -250));
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.ensureVisible(boton);
      await t.pumpAndSettle();
      await t.tap(boton);
      await t.pumpAndSettle();
      await _sinDesbordes(t, montada ? 'academia montada' : 'academia');
      if (!montada) return;
      for (final (String bloque, String pestana) in [('Entrenadores', 'tecnicos'), ('Instalaciones', 'local')]) {
        await t.tap(find.byKey(Key('tuGimnasio_$pestana')));
        await t.pumpAndSettle();
        await _sinDesbordes(t, 'academia pestaña $pestana');
        final abrir = find.byKey(Key('academia-$bloque'));
        // La lista solo monta lo que se ve: se baja hasta que aparezca.
        for (int i = 0; i < 25 && abrir.evaluate().isEmpty; i++) {
          await t.dragFrom(const Offset(180, 500), const Offset(0, -250));
          await t.pump(const Duration(milliseconds: 100));
        }
        await t.ensureVisible(abrir);
        await t.pumpAndSettle();
        await t.tap(abrir);
        await t.pumpAndSettle();
        await _sinDesbordes(t, 'academia $bloque');
        await t.tap(find.text(_t('CERRAR')).last);
        await t.pumpAndSettle();
      }
    });
  }

  // Cambiar de categoría: el diálogo, con los botones de la casa.
  testWidgets('gimnasio: subir de categoría', (t) async {
    final Manager m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text(_t('GIMNASIO')));
    await t.pump(const Duration(milliseconds: 400));
    final subir = find.byKey(const Key('subirDeCategoria'));
    final entrada = find.byKey(const Key('entradaPeso'));
    for (int i = 0; i < 30 && subir.evaluate().isEmpty && entrada.evaluate().isEmpty; i++) {
      await t.dragFrom(const Offset(180, 450), const Offset(0, -250));
      await t.pump(const Duration(milliseconds: 100));
    }
    // Sin campamento, el peso está en el centro de desarrollo.
    if (entrada.evaluate().isNotEmpty) {
      await t.ensureVisible(entrada);
      await t.pumpAndSettle();
      await t.tap(entrada);
      await t.pumpAndSettle();
      await _sinDesbordes(t, 'centro de desarrollo, cuerpo');
    }
    for (int i = 0; i < 30 && subir.evaluate().isEmpty; i++) {
      await t.dragFrom(const Offset(180, 450), const Offset(0, -250));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.ensureVisible(subir);
    await t.pumpAndSettle();
    await t.tap(subir);
    await t.pumpAndSettle();
    await _sinDesbordes(t, 'subir de categoría');
  });

  // El gimnasio y el staff se eligen en una hoja de la casa, no en el
  // desplegable de Material: se abre, se elige y queda puesto.
  testWidgets('gimnasio: el selector de staff', (t) async {
    final Manager m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text(_t('GIMNASIO')));
    await t.pump(const Duration(milliseconds: 400));
    final selector = find.byKey(const Key('selectorStaff'));
    // La lista se construye al bajar: se arrastra hasta que aparece.
    for (int i = 0; i < 25 && selector.evaluate().isEmpty; i++) {
      await t.dragFrom(const Offset(180, 450), const Offset(0, -250));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.ensureVisible(selector);
    await t.pumpAndSettle();
    await _sinDesbordes(t, 'gimnasio equipo');
    await t.tap(selector);
    await t.pumpAndSettle();
    await _sinDesbordes(t, 'gimnasio staff');
    // Dos a la vez.
    for (final GymStaff otro in availableStaff.skip(1).take(2)) {
      final opcion = find.byKey(Key('contratar-${otro.name}'));
      for (int i = 0; i < 25 && opcion.evaluate().isEmpty; i++) {
        await t.dragFrom(const Offset(180, 450), const Offset(0, -200));
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.ensureVisible(opcion);
      await t.pumpAndSettle();
      await t.tap(opcion);
      await t.pumpAndSettle();
    }
    expect(m.personal, availableStaff.skip(1).take(2).toList());
  });

  // La Contender no tiene plantilla: en el ranking, cómo se entra y quién se la ha ganado.
  testWidgets('ranking: la Contender, sin plantilla', (t) async {
    final Manager m = _mgr();
    m.contenderDelMundo.addAll([
      for (int i = 0; i < 6; i++)
        CombateDeContender(
          ano: 2027 - i ~/ 2,
          peso: m.currentFighter.weightClass,
          ganador: 'Constantinopolitano Papadopoulos $i',
          perdedor: 'Maximiliano Fernández de la Vega $i',
          ligaGanador: 'CWL',
          ligaPerdedor: 'OKT',
          metodo: 'SUB',
          asalto: 3,
          record: '11-2',
          contrato: i.isEven,
        ),
    ]);
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text(_t('RANKING')));
    await t.pump(const Duration(milliseconds: 400));
    final chip = find.byKey(const Key('chipLiga-DWC'));
    await t.ensureVisible(chip);
    await t.pumpAndSettle();
    await t.tap(find.descendant(of: chip, matching: find.byType(Container)).first);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('panelContender')), findsOneWidget);
    await _sinDesbordes(t, 'ranking, Contender');
    await t.drag(find.byType(ListView).last, const Offset(0, -500));
    await t.pump(const Duration(milliseconds: 200));
    await _sinDesbordes(t, 'ranking, Contender abajo');
  });

  testWidgets('las cuatro pestañas', (t) async {
    await _montar(t, HomeScreen(manager: _mgr()));
    await _sinDesbordes(t, 'inicio');
    for (final pestana in ['PELEADOR', 'GIMNASIO', 'RANKING']) {
      await t.tap(find.text(_t(pestana)));
      await t.pump(const Duration(milliseconds: 400));
      await _sinDesbordes(t, pestana);
    }
  });

  // El gimnasio, con campamento y sin él: la misma foto, baja, y lo del día
  // (entrenar, sparring, descansar y el botón de abajo) a la vista sin
  // deslizar (el jugador, diciembre de 2026).
  for (final bool camp in [false, true]) {
    testWidgets('gimnasio${camp ? ' con campamento' : ''}: lo del día, sin deslizar', (t) async {
      final Manager m = _mgr();
      if (camp) {
        m.scheduledFight = ScheduledFight(
            m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == m.currentFighter.weightClass && f.rank > 3),
            m.week, m.month + 1, m.year, 90000);
      }
      await _montar(t, HomeScreen(manager: m));
      await t.tap(find.text(_t('GIMNASIO')));
      await t.pump(const Duration(milliseconds: 400));
      await _sinDesbordes(t, 'gimnasio${camp ? ' con campamento' : ''} arriba');
      final double barra = t.getTopLeft(find.byKey(const Key('barraDelGimnasio'))).dy;
      if (camp) {
        for (final String b in ['Entrenar', 'Sparring', 'Descansar']) {
          expect(t.getBottomLeft(find.text(_t(b)).first).dy, lessThan(barra), reason: '$_idioma: «$b» queda bajo la barra');
        }
      }
      // Y la primera habilidad para elegir, también.
      final Finder cabecera = find.byWidgetPredicate(
          (w) => w is Text && (w.data ?? '').toUpperCase() == _t('Qué entrenar').toUpperCase());
      expect(t.getTopLeft(cabecera.first).dy, lessThan(barra - 60),
          reason: '$_idioma: las habilidades no se ven sin deslizar');
    });

    // Y en el Inicio, la tarjeta del campamento: avanzar y descansar a la
    // vista sin deslizar. (Sin campamento, esta partida enseña la oferta.)
    if (camp) testWidgets('inicio${camp ? ' con campamento' : ''}: los botones del entrenamiento, sin deslizar', (t) async {
      final Manager m = _mgr();
      if (camp) {
        m.scheduledFight = ScheduledFight(
            m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == m.currentFighter.weightClass && f.rank > 3),
            m.week, m.month + 1, m.year, 90000);
      }
      // Con algo elegido, como en la partida del jugador: así salen todos los botones.
      final Set<String> dos = m.currentFighter.subSkills.keys.take(2).toSet();
      m.selectedTrainSkills = {...dos};
      m.campTrainSkills = {...dos};
      await _montar(t, HomeScreen(manager: m));
      await _sinDesbordes(t, 'inicio${camp ? ' con campamento' : ''} arriba');
      // Arriba puede haber otras cosas (aquí, una oferta): lo que se mide es
      // que la tarjeta, con el cartel encima (~130), quepa entre las dos barras.
      final Finder avanzar =
          find.byWidgetPredicate((w) => w is Text && (w.data ?? '').toUpperCase() == _t('Avanzar 2 días').toUpperCase());
      await t.scrollUntilVisible(avanzar, 200, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      final Finder cabeza = find.byWidgetPredicate(
          (w) => w is Text && w.data == _t(camp ? 'Campamento para la pelea' : 'Entrenamiento').toUpperCase());
      Finder ultimo = find.byWidgetPredicate((w) =>
          w is Text && [_t('Descansar'), _t('Descansar 2 días')].any((d) => (w.data ?? '').toUpperCase() == d.toUpperCase()));
      if (ultimo.evaluate().isEmpty) ultimo = avanzar;
      final double alto = t.getBottomLeft(ultimo.first).dy - t.getTopLeft(cabeza.first).dy;
      final double hueco = t.getTopLeft(find.text(_t('PELEADOR'))).dy - 24 - 52;
      await _sinDesbordes(t, 'inicio${camp ? ' con campamento' : ''} la tarjeta');
      expect(alto + 130, lessThan(hueco), reason: '$_idioma: la tarjeta del entrenamiento mide $alto');
    });
  }

  testWidgets('el móvil: las apps que no caben van a otra página, sin scroll', (t) async {
    await _montar(t, HomeScreen(manager: _mgr()));
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    // A 360 x 640, un grupo de apps por página: tres.
    expect(find.byKey(const Key('paginasApps')), findsOneWidget);
    expect(find.byKey(const Key('app-logros')), findsNothing, reason: 'está en la tercera página');
    expect(find.byType(SingleChildScrollView), findsNothing, reason: 'la rejilla no se desliza en vertical');
    for (int i = 2; i <= 3; i++) {
      await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
      await t.pumpAndSettle();
      await _sinDesbordes(t, 'móvil, página $i');
    }
    expect(find.byKey(const Key('app-logros')), findsOneWidget);
    // El botón de inicio vuelve a la primera página.
    await t.tap(find.byKey(const Key('phoneHomeBar')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('app-logros')), findsNothing);
    expect(find.byKey(const Key('app-promotora')), findsOneWidget);
  });

  testWidgets('el móvil y todas sus apps', (t) async {
    final Manager mb = _mgr()
      ..alBuzon('Prensa', 'Maximiliano Fernández de la Vega gana por KO en el primer asalto y pide pelea grande.', tipo: 'prensa')
      ..alBuzon('Récords de UFA', 'Récord de UFA: más KO en el peso (5). Más reputación.', tipo: 'record')
      ..alBuzon('Sherdog', 'Peleador del mes para Sherdog: más tirón y reputación.', tipo: 'medios');
    mb.buzon.last.leido = true;
    await _montar(t, HomeScreen(manager: mb));
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _sinDesbordes(t, 'móvil');
    for (final id in [
      'buscar', 'mensajes', 'buzon', 'prensa', 'redes', 'tubo', 'marcas', 'dinero', 'promotora', 'esquina',
      'clinica', 'agenda', 'logros', 'guia',
    ]) {
      // Las apps que no caben en la primera página están en la siguiente: se
      // pasa de página como haría el jugador.
      await _irAlApp(t, id);
      await t.tap(find.byKey(Key('app-$id')), warnIfMissed: false);
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await _sinDesbordes(t, id);
      t.state<NavigatorState>(find.byType(Navigator).last).pop();
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
  });

  // Tubo, la app de vídeos: el inicio con lo tuyo y la estantería de MMARC,
  // un vídeo con su descripción y sus comentarios, y el canal de MMARC con
  // su foto, su cabecera y sus enlaces.
  testWidgets('Tubo: inicio, vídeo y canal de MMARC', (t) async {
    final Manager m = _mgr();
    m.currentFighter.socialMediaFollowers = 650000;
    m.asegurarVideos();
    final Random r = Random(4);
    final Variador v = Variador({}, r);
    m.tubo.alPasar(
        TemaDeVideo(
            tipo: 'tuPelea', a: m.currentFighter.name, b: 'Iker Ramos Ugarte', liga: 'UFA', metodo: 'KO', gana: true,
            interes: 0.6, dia: m.diaAbsoluto),
        v,
        r);
    await _montar(t, HomeScreen(manager: m));
    // Las imágenes de MMARC se decodifican de verdad, fuera del reloj falso.
    Future<void> fotos() async {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
      await t.pump(const Duration(milliseconds: 100));
    }

    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _irAlApp(t, 'tubo');
    expect(m.tubo.nuevosSobreTi(), greaterThan(0), reason: 'el globo del icono');
    await t.tap(find.byKey(const Key('app-tubo')), warnIfMissed: false);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await fotos();
    expect(find.byKey(const Key('appTubo')), findsOneWidget);
    expect(m.tubo.nuevosSobreTi(), 0, reason: 'al abrir, ya está visto');
    await _sinDesbordes(t, 'tubo');

    // Lo que hablan de ti.
    await t.tap(find.byKey(const Key('filtroTubo-sobreTi')));
    await t.pump(const Duration(milliseconds: 300));
    await fotos();
    await _sinDesbordes(t, 'tubo, sobre ti');
    await t.tap(find.byKey(const Key('filtroTubo-todo')));
    await t.pump(const Duration(milliseconds: 300));

    // La estantería de MMARC.
    await t.scrollUntilVisible(find.byKey(const Key('estanteriaMmarc')), 300,
        scrollable: find.descendant(of: find.byKey(const Key('listaTubo')), matching: find.byType(Scrollable)).first);
    await t.drag(find.byKey(const Key('listaTubo')), const Offset(0, -120));
    await t.pump(const Duration(milliseconds: 300));
    await fotos();
    await _sinDesbordes(t, 'tubo, estantería de MMARC');

    // Un vídeo de MMARC.
    await t.tap(find.descendant(of: find.byKey(const Key('listaTubo')), matching: find.byType(Miniatura)).hitTestable().first);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await fotos();
    expect(find.byKey(const Key('paginaVideo')), findsOneWidget);
    await _sinDesbordes(t, 'tubo, vídeo');
    // Con un título de dos líneas, su centro queda bajo la barra del móvil.
    await Scrollable.ensureVisible(t.element(find.byKey(const Key('descripcionVideo'))), alignment: 0.5);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('descripcionVideo')));
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'tubo, vídeo con la descripción');
    await t.drag(find.byKey(const Key('paginaVideo')), const Offset(0, -500));
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'tubo, vídeo, más abajo');

    // El canal de MMARC.
    t.state<NavigatorState>(find.byType(Navigator).last).pop();
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.ensureVisible(find.byKey(const Key('estanteriaMmarc')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('estanteriaMmarc')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await fotos();
    expect(find.byKey(const Key('paginaCanal')), findsOneWidget);
    expect(find.text('@MARC_MMA'), findsOneWidget);
    await _sinDesbordes(t, 'tubo, canal de MMARC');
    await t.tap(find.byKey(const Key('pestanaCanal-1')));
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'tubo, canal de MMARC, vídeos');
    await t.tap(find.byKey(const Key('masInformacionCanal')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('masInformacion')), findsOneWidget);
    await _sinDesbordes(t, 'tubo, canal de MMARC, más información');
  });

  // Los canales de los creadores reales (su foto y la cabecera de su canal,
  // lib/creadores.dart).
  for (final id in ['sinlimites', 'diegoortiz', 'cesaralonso', 'luisrodriguez', 'doberdan', 'platano', 'spanishmma', 'desdelajaula']) {
    testWidgets('Tubo: el canal $id', (t) async {
      final Manager m = _mgr();
      m.asegurarVideos();
      await _montar(t, PaginaCanal(manager: m, canal: canalDe(id)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('paginaCanal')), findsOneWidget);
      await _sinDesbordes(t, 'tubo, canal $id');
    });
  }

  // MMARC también en las redes (con su foto) y en la prensa (su columna).
  testWidgets('MMARC en las redes y en la prensa', (t) async {
    final Manager m = _mgr();
    m.currentFighter.socialMediaFollowers = 650000;
    for (int i = 0; i < 40 && !(m.socialFeed.any((x) => x.handle == kMmarcX) && m.noticias.any((n) => n.medio == kIdMmarc)); i++) {
      m.advanceWeek();
      m.pendingEvent = null;
    }
    expect(m.socialFeed.any((x) => x.handle == kMmarcX), isTrue);
    // Lo de MMARC, arriba del todo, para verlo en la captura.
    final mmarc = m.socialFeed.firstWhere((x) => x.handle == kMmarcX);
    m.socialFeed
      ..remove(mmarc)
      ..insert(0, mmarc);
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    for (final id in ['redes', 'prensa']) {
      await _irAlApp(t, id);
      await t.tap(find.byKey(Key('app-$id')), warnIfMissed: false);
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
      await t.pump(const Duration(milliseconds: 100));
      if (id == 'redes') {
        for (int i = 0; i < 20 && find.byType(FotoDeMmarc).evaluate().isEmpty; i++) {
          await t.drag(find.byKey(const Key('appRedes')), const Offset(0, -300));
          await t.pump(const Duration(milliseconds: 200));
        }
        await t.ensureVisible(find.byType(FotoDeMmarc).first);
        await t.drag(find.byKey(const Key('appRedes')), const Offset(0, 120));
        await t.pump(const Duration(milliseconds: 300));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byType(FotoDeMmarc), findsWidgets);
      }
      await _sinDesbordes(t, 'MMARC en $id');
      t.state<NavigatorState>(find.byType(Navigator).last).pop();
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
  });

  // Marcas con un patrocinio a punto de acabar: la ficha con su logo y lo
  // que paga, y los huecos que quedan.
  testWidgets('marcas con patrocinio', (t) async {
    final Manager m = _mgr();
    m.activeSponsors.add(
        ActiveSponsorContract(availableSponsors.firstWhere((s) => s.monthlyIncome > 0), 12, 2, m.month, m.year));
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _irAlApp(t, 'marcas');
    await t.tap(find.byKey(const Key('app-marcas')), warnIfMissed: false);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _sinDesbordes(t, 'marcas con patrocinio');
    await t.tap(find.byKey(const Key('marcas_estilo')), warnIfMissed: false);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    for (int k = 0; k < 8; k++) {
      await _sinDesbordes(t, 'marcas, estilo $k');
      await t.drag(find.byType(Scrollable).last, const Offset(0, -420));
      for (int i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
  });

  // El agente con contrato y otro que quiere ficharte a la vez: lo más
  // cargado que se pinta en la app.
  testWidgets('agente con contrato y oferta', (t) async {
    final Manager m = _mgr()
      ..agentContract = AgentContract(agent: availableAgents.last, monthsRemaining: 2, monthsTotal: 12)
      ..pendingAgentOffer = AgentOffer(
          agent: availableAgents[availableAgents.length - 2],
          proposedMonths: 12,
          pitch: '"Los promotores ya hablan de ti. Yo hago que te llamen."');
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.byKey(const Key('botonMovil')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _irAlApp(t, 'esquina');
    await t.tap(find.byKey(const Key('app-esquina')), warnIfMissed: false);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.tap(find.byKey(const Key('equipo_agente')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _sinDesbordes(t, 'agente con contrato');
    await t.dragFrom(const Offset(180, 500), const Offset(0, -400));
    await t.pumpAndSettle();
    await _sinDesbordes(t, 'agente con contrato abajo');
  });

  // Las opciones avanzadas de la partida: el mercado vivo y el resto.
  testWidgets('creación: opciones avanzadas', (t) async {
    await _montar(t, const CharacterCreationScreen());
    await t.tap(find.text(_t('CREAR MI PELEADOR')));
    await t.pump(const Duration(milliseconds: 500));
    await t.scrollUntilVisible(find.byKey(const Key('verAvanzadas')), 200, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.byKey(const Key('verAvanzadas')));
    await t.pump();
    await t.tap(find.byKey(const Key('verAvanzadas')));
    await t.pump(const Duration(milliseconds: 400));
    await _sinDesbordes(t, 'opciones avanzadas');
    await t.ensureVisible(find.byKey(const Key('opcionCarreraLarga')));
    await t.pump();
    await _sinDesbordes(t, 'opciones avanzadas, abajo');
  });

  // La vida después de la jaula: entrenador, comentarista o promotor.
  testWidgets('retirada: los caminos', (t) async {
    final m = _mgr()..isRetired = true;
    await _montar(t, RetirementScreen(resumen: m.buildCareerSummary(), manager: m));
    await t.ensureVisible(find.byKey(const Key('montarPromotora')));
    await t.pump();
    await _sinDesbordes(t, 'retirada, caminos');
  });

  // Fuera de la jaula: los oficios a la vez. Se cambia de uno a otro con el
  // selector de rol de arriba; la promotora y la agencia tienen páginas abajo.
  Future<void> esperar(WidgetTester t) async {
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> irA(WidgetTester t, String rol) async {
    await t.tap(find.byKey(const Key('selectorDeRol')));
    await esperar(t);
    await t.tap(find.byKey(Key('rol-$rol')));
    await esperar(t);
  }

  // "Eventos/Promoción": la página y, arriba, su subpágina.
  Future<void> pagina(WidgetTester t, String nombre) async {
    final List<String> partes = nombre.split('/');
    await t.tap(find.byKey(Key('pagina-${partes.first}')));
    await esperar(t);
    if (partes.length > 1) {
      await t.tap(find.byKey(Key('sub-${partes[1]}')));
      await esperar(t);
    }
  }

  Finder lista(String clave) =>
      find.descendant(of: find.byKey(Key(clave)), matching: find.byType(Scrollable)).first;

  // Las páginas largas van por secciones plegables: se abre la que toca.
  const Map<String, String> secciones = {
    'cuentasPromotora': 'promotora-dinero',
    'equipoPromotora': 'promotora-gente',
    'personalPromotora': 'promotora-gente',
    'negocioPromotora': 'promotora-negocio',
    'rankingPromotoras': 'promotora-sitio',
    'personalAgencia': 'agencia-personal',
    'relacionesPromotoras': 'agencia-promotoras',
    'cuentasAgencia': 'agencia-cuentas',
  };
  Future<void> abrir(WidgetTester t, String clave, String listaDe) async {
    final String? s = secciones[clave];
    if (s == null) return;
    final f = find.byKey(Key('seccion-$s'));
    await t.scrollUntilVisible(f, 300, scrollable: lista(listaDe));
    await t.pump();
    if (!(SeccionPlegable.abiertas[s] ?? false)) {
      await t.tap(f);
      await esperar(t);
    }
  }

  testWidgets('fuera de la jaula: los tres oficios', (t) async {
    final m = _mgr()..isRetired = true;
    m.empezarComoComentarista();
    m.empezarComoPromotor();
    m.empezarComoManager();
    await _montar(t, DespuesScreen(manager: m));
    await _sinDesbordes(t, 'fuera de la jaula');
    await t.scrollUntilVisible(find.byKey(const Key('pasarMes')), 300, scrollable: lista('despuesLista'));
    await t.pump();
    await _sinDesbordes(t, 'fuera de la jaula, pasar el mes');
    await t.tap(find.byKey(const Key('ayudaDespues')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('guiaDespues')), findsOneWidget);
    await _sinDesbordes(t, 'fuera de la jaula, cómo funciona');
    Navigator.of(t.element(find.byKey(const Key('guiaDespues')))).pop();
    await esperar(t);
    // El selector de rol: tus oficios, y de uno a otro con un toque.
    await t.tap(find.byKey(const Key('selectorDeRol')));
    await esperar(t);
    expect(find.byKey(const Key('rol-promotora')), findsOneWidget);
    expect(find.byKey(const Key('rol-agencia')), findsOneWidget);
    await _sinDesbordes(t, 'selector de rol');
    await t.tap(find.byKey(const Key('rol-promotora')));
    await esperar(t);
    expect(find.byKey(const Key('listaPromotora')), findsOneWidget);
    await irA(t, 'agencia');
    expect(find.byKey(const Key('listaAgencia')), findsOneWidget);
    await _sinDesbordes(t, 'agencia desde el selector');
  });

  testWidgets('la mesa de comentaristas', (t) async {
    final m = _mgr()..isRetired = true;
    m.empezarComoComentarista();
    await _montar(t, DespuesScreen(manager: m));
    // Con un solo oficio se abre en él.
    expect(find.byKey(const Key('listaMesa')), findsOneWidget);
    await _sinDesbordes(t, 'comentarista');
    for (final k in ['pronosticoA', 'metodo_decision']) {
      await t.ensureVisible(find.byKey(Key(k)));
      await t.pump();
      await t.tap(find.byKey(Key(k)));
      await t.pump();
    }
    await t.ensureVisible(find.byKey(const Key('narrarPelea')));
    await t.pump();
    await _sinDesbordes(t, 'comentarista, pronóstico');
    await t.tap(find.byKey(const Key('narrarPelea')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _sinDesbordes(t, 'comentarista, la pelea narrada');
    expect(m.segundaVida!.mesa!.aciertos + m.segundaVida!.mesa!.fallos, 1);
  });

  testWidgets('tu promotora', (t) async {
    final m = _mgr()..isRetired = true;
    m.empezarComoPromotor();
    final pr = m.segundaVida!.promotora!;
    pr.prestigio = 45;
    for (final f in m.fichables(cuantos: 30).where((f) => m.porQueNoFirma(f) == null).take(6)) {
      m.fichar(f);
    }
    m.usarLaPropuesta();
    m.contratarEquipo(EquipoDePromotora.matchmaker);
    m.cambiarPersonal(PuestoDePersonal.marketing, true);
    m.pedirPrestamo(20000);
    pr.apuntar(m.year, m.month, 'Bolsas', -3500);
    // Lo que espera una decisión: la tele, una marca y una renovación.
    pr.ofertaDeTele = ContratoDeTele('Canal deportivo nacional', 15000, 8, 99999);
    pr.ofertaDePatrocinio = const PatrocinioDePromotora('Voltio', SectorDeMarca.bebida, 4000, 6, 99999);
    pr.contratos.values.first.peleas = 0;
    await _montar(t, DespuesScreen(manager: m));
    expect(find.byKey(const Key('pagina-Hoy')), findsOneWidget, reason: 'con un solo oficio se abre en él');
    await _sinDesbordes(t, 'promotora');
    for (final (pag, k, nombre) in [
      ('Hoy', 'ofertaTele', 'promotora, la tele'),
      ('Hoy', 'irAEventos', 'promotora, hoy abajo'),
      ('Eventos/Promoción', 'semanaDePelea', 'promotora, semana de pelea'),
      ('Eventos/Cartel', 'celebrarEvento', 'promotora, el cartel'),
      ('Eventos/Cartel', 'celebrarSeries', 'promotora, las series'),
      ('Plantilla/Tu plantilla', 'selectorDePesos', 'promotora, las categorías'),
      ('Plantilla/Tu plantilla', 'plantillaDelPeso', 'promotora, la plantilla del peso'),
      ('Plantilla/Fichar', 'fichajes', 'promotora, fichajes'),
      ('Empresa', 'cuentasPromotora', 'promotora, las cuentas'),
      ('Empresa', 'equipoPromotora', 'promotora, el equipo'),
      ('Empresa', 'personalPromotora', 'promotora, el personal'),
      ('Empresa', 'negocioPromotora', 'promotora, el negocio'),
      ('Empresa', 'rankingPromotoras', 'promotora, el ranking'),
    ]) {
      await pagina(t, pag);
      await abrir(t, k, 'listaPromotora');
      await t.scrollUntilVisible(find.byKey(Key(k)), 300, scrollable: lista('listaPromotora'));
      await t.pump();
      await _sinDesbordes(t, nombre);
    }
    // Montar una pelea: la lista por pesos, con su puesto.
    await pagina(t, 'Eventos/Cartel');
    await t.scrollUntilVisible(find.byKey(const Key('anadirPelea')), 300, scrollable: lista('listaPromotora'));
    await t.pump();
    if (t.widget<GhostButton>(find.byKey(const Key('anadirPelea'))).onPressed != null) {
      await t.tap(find.byKey(const Key('anadirPelea')));
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await _sinDesbordes(t, 'promotora, quién pelea');
      await t.binding.handlePopRoute();
      for (int i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }
    // Negociar un fichaje: la bolsa con el contador de la casa.
    await pagina(t, 'Plantilla/Fichar');
    final Finder negociar = find.byWidgetPredicate((w) => w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('negociar-'));
    // Sin scrollUntilVisible: con `.first` revienta si el botón aún no se ha
    // construido en la lista (depende de cuántos fichables salgan).
    for (int i = 0; i < 40 && negociar.evaluate().isEmpty; i++) {
      await t.drag(lista('listaPromotora'), const Offset(0, -300));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(negociar, findsWidgets);
    await t.ensureVisible(negociar.first);
    await t.pumpAndSettle();
    await t.tap(negociar.first);
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _sinDesbordes(t, 'promotora, negociar un fichaje');
  });

  testWidgets('tu agencia', (t) async {
    final m = _mgr()..isRetired = true;
    m.empezarComoManager();
    m.viajarAOjear(kDestinosDeOjeo.first);
    final a = m.segundaVida!.agencia!;
    final cliente = m.mundo.firstWhere((f) => f.rank >= 1 && f.rank <= 3 && f.weightClass == m.currentFighter.weightClass);
    a.representados[cliente.name] = Representado(desde: mesAbsoluto(m.year, m.month));
    m.buscarPelea(cliente.name);
    m.cambiarPersonalDeAgencia(PuestoDeAgencia.asistente, 1);
    m.cambiarOjeadorFijo(kDestinosDeOjeo[2].nombre, true);
    m.crisisDeClientes.add(CrisisDeCliente(cliente.name, TipoDeCrisis.redes, mesAbsoluto(m.year, m.month)));
    await _montar(t, DespuesScreen(manager: m));
    await _sinDesbordes(t, 'agencia');
    expect(find.byKey(Key('crisis-${cliente.name}')), findsOneWidget);
    // Aceptar es negociar cómo se cobra.
    final aceptar = find.byKey(Key('aceptar-${cliente.name}'));
    await t.scrollUntilVisible(aceptar, 200, scrollable: lista('listaAgencia'));
    await t.pump();
    await t.tap(aceptar);
    await esperar(t);
    expect(find.byKey(const Key('negociarClausula')), findsOneWidget);
    await _sinDesbordes(t, 'agencia, la cláusula');
    await t.scrollUntilVisible(find.byKey(const Key('clausula-fija')), 150,
        scrollable: find.descendant(of: find.byKey(const Key('negociarClausula')), matching: find.byType(Scrollable)).first);
    await t.pump();
    await t.tap(find.byKey(const Key('clausula-fija')));
    await esperar(t);
    expect(m.segundaVida!.agencia!.pactadas.single.clausula, ClausulaDeBolsa.fija);
    for (final (pag, k, nombre) in [
      ('Clientes', 'representados', 'agencia, representados'),
      ('Fichajes/Promesas', 'representables', 'agencia, a quién representar'),
      ('Fichajes/Viajes', 'viajesDeOjeo', 'agencia, viajes'),
      ('Oficina', 'comisionAgencia', 'agencia, comisión'),
      ('Oficina', 'personalAgencia', 'agencia, personal'),
      ('Oficina', 'relacionesPromotoras', 'agencia, relaciones'),
      ('Oficina', 'cuentasAgencia', 'agencia, cuentas'),
    ]) {
      await pagina(t, pag);
      await abrir(t, k, 'listaAgencia');
      await t.scrollUntilVisible(find.byKey(Key(k)), 300, scrollable: lista('listaAgencia'));
      await t.pump();
      await _sinDesbordes(t, nombre);
    }
    await pagina(t, 'Clientes');
    await t.scrollUntilVisible(find.byKey(Key('cliente-${cliente.name}')), 150, scrollable: lista('listaAgencia'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(Key('cliente-${cliente.name}')));
    for (int i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await _sinDesbordes(t, 'agencia, acciones del cliente');
    final hoja = find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable)).first;
    await t.drag(hoja, const Offset(0, -700));
    await t.pump(const Duration(milliseconds: 300));
    await _sinDesbordes(t, 'agencia, plan de carrera e imagen');
  });

  // Los modos de negocio desde la creación de partida.
  for (final (modo, nombre) in [('modoPromotor', 'promotor'), ('modoManager', 'mánager')]) {
    testWidgets('creación: modo $nombre', (t) async {
      await _montar(t, const CharacterCreationScreen());
      await t.scrollUntilVisible(find.byKey(Key(modo)), 200, scrollable: find.byType(Scrollable).first);
      await t.pump();
      await t.tap(find.byKey(Key(modo)));
      for (int i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await _sinDesbordes(t, 'creación $nombre');
      await t.enterText(find.byType(TextField).first, 'Javier Mendoza');
      await t.pump();
      await t.scrollUntilVisible(find.byKey(const Key('origen-expeleador')), 200, scrollable: find.byType(Scrollable).first);
      await t.pump();
      await _sinDesbordes(t, 'creación $nombre, origen');
      await t.tap(find.byKey(const Key('botonNegocio')));
      for (int i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await _sinDesbordes(t, 'creación $nombre, dificultad');
      // Con qué empiezas: las categorías y la plantilla, o los clientes.
      await t.tap(find.byKey(const Key('botonNegocio')));
      for (int i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await _sinDesbordes(t, 'creación $nombre, con qué empiezas');
      if (modo == 'modoPromotor') {
        // Sin categorías no se abre.
        for (final w in ['Featherweight (145 lbs)', 'Lightweight (155 lbs)', 'Welterweight (170 lbs)']) {
          await t.tap(find.byKey(Key('pesoPromotora-$w')));
          await t.pump();
        }
        expect(t.widget<CtaButton>(find.byKey(const Key('botonNegocio'))).onPressed, isNull);
        await t.tap(find.byKey(const Key('pesoPromotora-Lightweight (155 lbs)')));
        await t.pump();
        await t.scrollUntilVisible(find.byKey(const Key('plantilla-4')), 200, scrollable: find.byType(Scrollable).first);
        await t.pump();
        await _sinDesbordes(t, 'creación promotor, la plantilla inicial');
      } else {
        expect(find.byKey(const Key('clientes-2')), findsOneWidget);
      }
      // Arranca de verdad: la partida empieza fuera de la jaula, con lo suyo.
      await t.tap(find.byKey(const Key('botonNegocio')));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      for (int i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(DespuesScreen), findsOneWidget);
      expect(find.byKey(Key(modo == 'modoPromotor' ? 'listaPromotora' : 'listaAgencia')), findsOneWidget);
      expect(find.byKey(const Key('pagina-Hoy')), findsOneWidget);
      await _sinDesbordes(t, 'creación $nombre, empieza');
      if (modo == 'modoPromotor') {
        // Nace con cuatro en su categoría, y se ven en Plantilla.
        await t.tap(find.byKey(const Key('pagina-Plantilla')));
        for (int i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(find.byKey(const Key('plantillaDelPeso')), findsOneWidget);
        expect(find.byKey(const Key('completarPeso')), findsNothing, reason: 'ya tiene cuatro');
        await _sinDesbordes(t, 'creación promotor, la plantilla');
      }
    });
  }

  // La cláusula de campeón: decides tú si sigues o dejas el cinturón.
  testWidgets('la cláusula de campeón', (t) async {
    final m = _mgr()
      ..clausulaPendiente = true
      ..tamanoParaRenovar = 3;
    await _montar(t, HomeScreen(manager: m));
    expect(find.byKey(const Key('tarjetaClausula')), findsOneWidget);
    await _sinDesbordes(t, 'cláusula de campeón');
  });

  // Las tarjetas de la ficha: el golpe de firma, cómo te estudian y las
  // rivalidades.
  testWidgets('las tarjetas nuevas de la ficha', (t) async {
    final m = _mgr();
    m.currentFighter
      ..wins = 14
      ..kos = 9
      ..golpeDeFirma = 'gancho';
    m.calentar('Constantinopolitano Papadopoulos', 85);
    m.calentar('Otro Rival Con Un Nombre Larguísimo', 40);
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text(_t('PELEADOR')));
    await t.pump(const Duration(milliseconds: 400));
    await t.scrollUntilVisible(find.byKey(const Key('tarjetaNemesis')), 300,
        scrollable: find.byType(Scrollable).hitTestable().first);
    await t.pump();
    await _sinDesbordes(t, 'ficha, rivalidades');
  });

  testWidgets('tu carrera: peleas, público e historia', (t) async {
    final m = _mgr();
    m.currentFighter
      ..wins = 14
      ..kos = 9;
    // Carteles con de todo, también un nombre y una velada muy largos.
    for (final (int i, String lugar) in ['Madrid, España', 'Ciudad de México, México', 'Las Vegas, EE.UU.'].indexed) {
      m.currentFighter.history.insert(
          0,
          FightRecord(
              opponentName: 'Maximiliano Alexander Fernández de la Fuente', result: i == 1 ? 'L' : 'W', method: 'SUB', round: 3,
              leagueName: 'AFL', ano: 2026, mes: i + 1, porTitulo: i == 2, lugar: lugar,
              evento: 'AFL Ciudad de México 128: Fernández de la Fuente contra todos')
            ..stats = EstadisticasPelea(
                golpes: 354, golpesLanzados: 612, derribos: 11, derribosIntentados: 24, caidas: 3, sumisiones: 2, controlSeg: 790,
                golpesRival: 344, golpesLanzadosRival: 655, derribosRival: 9, derribosIntentadosRival: 21, caidasRival: 2,
                sumisionesRival: 1, controlSegRival: 610, zonas: const [131, 114, 109], zonasRival: const [128, 112, 104]));
    }
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text(_t('PELEADOR')));
    await t.pump(const Duration(milliseconds: 400));
    final entrada = find.byKey(const Key('entradaCarrera'));
    await t.scrollUntilVisible(entrada, 300, scrollable: find.byType(Scrollable).hitTestable().first);
    await Scrollable.ensureVisible(t.element(entrada), alignment: 0.5);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(entrada);
    await t.pumpAndSettle();
    await _sinDesbordes(t, 'carrera, peleas');
    for (final String pagina in ['carteles', 'mapas', 'publico', 'historia']) {
      final pestana = find.byKey(Key('carrera_$pagina'));
      if (pestana.evaluate().isEmpty) continue;
      await t.tap(pestana);
      await t.pumpAndSettle();
      await _sinDesbordes(t, 'carrera, $pagina');
    }
  });

  // La mesa de negociación, con la oferta de una liga grande (todos los
  // términos) y de la AFL (la taquilla y el primer contrato).
  for (final (liga, primero) in [('ACL', false), ('AFL', true)]) {
    testWidgets('la mesa de negociación: $liga', (t) async {
      final m = _mgr()
        ..currentLeague = null
        ..fightsLeftOnContract = 0;
      final l = availableLeagues.firstWhere((x) => x.acronym == liga);
      m.currentLeagueOffer = LeagueOffer(l, 4, l.basePurse, isFirstPro: primero);
      await _montar(t, MesaNegociacionScreen(manager: m));
      await _sinDesbordes(t, 'mesa $liga');
      await t.tap(find.text(_t('TU PALANCA')));
      await t.pump();
      await _sinDesbordes(t, 'palanca $liga');
      // La lista se construye según se ve: primero se baja hasta los términos.
      await t.scrollUntilVisible(find.text(_t('Bolsa por pelear')), 300, scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(find.byIcon(Icons.add).first);
      await t.pump();
      await t.tap(find.byIcon(Icons.add).first, warnIfMissed: false);
      await t.pump();
      // «Proponer» va fijo abajo, siempre a mano.
      await t.scrollUntilVisible(find.text(_t('FIRMAR SU OFERTA TAL CUAL')), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text(_t('PROPONER')).hitTestable(), findsOneWidget);
      await t.pump();
      await _sinDesbordes(t, 'términos $liga');
      await t.tap(find.text(_t('PROPONER')));
      await t.pump(const Duration(milliseconds: 500));
      // Lo que contestan, arriba: la página sube sola.
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(milliseconds: 600));
      expect(t.state<ScrollableState>(find.byType(Scrollable).first).position.pixels, 0);
      await _sinDesbordes(t, 'ronda $liga');
      expect(m.currentLeagueOffer!.mesa!.ronda, 1);
    });
  }
}
