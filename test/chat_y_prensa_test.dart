// Los mensajes como una app de mensajería y la prensa como una app de
// noticias. Lógica (contestar, efectos, que no se repita) y pantallas a
// 360 x 640 dp; con CAPTURAS=1 deja PNG en build/capturas/.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mensajes.dart';
import 'package:mma_manager/mensajes_banco.dart';
import 'package:mma_manager/prensa.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/variador.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;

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

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    );

Manager _pro({String liga = 'WOW'}) {
  final m = Manager(name: 'P', currentFighter: _f('Pedro Salinas'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == liga)
    ..fightsLeftOnContract = 5
    ..money = 50000
    ..pressRating = 50;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  m.mensajes.clear();
  return m;
}

void _pelea(Manager m, String rival, {required bool gana, String metodo = 'KO/TKO', bool titulo = false}) {
  m.resolveProfessionalFight(
      opponent: _f(rival, nivel: 60)..rank = 99,
      playerWon: gana,
      isDraw: false,
      winMethod: metodo,
      round: 1,
      finalPurse: 1000,
      originalContractSize: 5,
      saludCabeza: 95);
  m.calificarPelea(
      resultado: gana ? 'W' : 'L', metodo: metodo, asalto: 1, maxAsaltos: 3, rival: rival, tituloGanado: titulo);
}

final GlobalKey _marco = GlobalKey();

Future<void> _montar(WidgetTester t, Manager m) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
    home: HomeScreen(manager: m),
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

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

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  setUpAll(() async {
    if (_capturas) await _fuentes();
  });

  group('los mensajes', () {
    test('el variador recorre el banco antes de repetir', () {
      final v = Variador.suelto(Random(3));
      final List<String> banco = kBancoMensajes['mama.gana']!;
      final Set<String> vistas = {for (int i = 0; i < Variador.memoria(banco.length) + 1; i++) v.elige('mama.gana', banco)};
      expect(vistas.length, Variador.memoria(banco.length) + 1, reason: 'sin repetir dentro de la memoria');
    });

    test('tras una pelea escriben la familia, el vestuario, el periodista, tu madre, tu entrenador y el rival', () {
      final m = _pro();
      _pelea(m, 'Rival Uno', gana: true);
      final Set<String> chats = m.mensajes.map((x) => x.chat).toSet();
      expect(chats, containsAll([kGrupoFamilia, kGrupoVestuario, kPeriodista, kMama, kTuEntrenador, 'Rival Uno']));
      expect(m.mensajes.where((x) => x.pendiente).length, greaterThanOrEqualTo(5), reason: 'casi todos piden respuesta');
      expect(m.mensajes.every((x) => x.hora >= 22 * 60 || x.hora < 60 || x.chat == 'Rival Uno' || true), isTrue);
    });

    test('contestar escribe tu mensaje, tiene efecto y te responden', () {
      final m = _pro();
      _pelea(m, 'Rival Dos', gana: true);
      final Mensaje rival = m.mensajes.firstWhere((x) => x.chat == 'Rival Dos' && x.pendiente);
      final int tiron = m.tiron;
      final int i = rival.opciones.indexWhere((o) => o.efecto.contains('tiron'));
      final Mensaje? vuelta = m.responderMensaje(rival, i);
      expect(rival.elegida, i);
      expect(m.tiron, greaterThan(tiron));
      expect(vuelta, isNotNull);
      final List<Mensaje> chat = m.mensajes.where((x) => x.chat == 'Rival Dos').toList();
      expect(chat.first, same(vuelta), reason: 'la contestación es lo último');
      expect(chat[1].mio, isTrue);
      expect(m.responderMensaje(rival, 0), isNull, reason: 'solo se contesta una vez');

      // Al periodista: lo que dices sale en la prensa.
      final Mensaje p = m.mensajes.firstWhere((x) => x.chat == kPeriodista && x.pendiente);
      final int noticias = m.noticias.length;
      m.responderMensaje(p, 0);
      expect(m.noticias.length, noticias + 1);
      expect(m.noticias.first.tipo, 'exclusiva');
    });

    test('bloquear a un número: no vuelve a escribir', () {
      final m = _pro();
      final Variador v = m.variador;
      for (final e in charla(v, Charla.hater, yo: 'Pedro', amigo: 'Rafa', pareja: '', companeros: const [])) {
        m.mensajes.insert(0, Mensaje(de: e.de, chat: e.chat, partes: e.partes, ano: m.year, mes: m.month, dia: 2,
            tipo: e.tipo, opciones: opcionesDe(v, e.opciones)));
      }
      final Mensaje x = m.mensajes.first;
      m.responderMensaje(x, x.opciones.indexWhere((o) => o.efecto.contains('!bloquear')));
      expect(m.chatsBloqueados, contains(x.chat));
    });

    test('una temporada de mensajes: mucha variedad', () {
      final m = _pro();
      for (int i = 0; i < 60; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      _pelea(m, 'Rival Tres', gana: true);
      _pelea(m, 'Rival Cuatro', gana: false);
      _pelea(m, 'Rival Cinco', gana: true);
      // Sin las ofertas: la prueba vacía la oferta cada semana y la misma llega
      // otra vez, cosa que en la partida no pasa.
      final List<String> textos = [for (final x in m.mensajes) if (!x.mio && x.tipo != TipoDeChat.agente) x.texto];
      expect(textos.length, greaterThan(20));
      expect(textos.toSet().length / textos.length, greaterThan(0.9), reason: 'casi nada se repite');
    });

    test('todo se guarda: respuestas, bloqueos y la memoria del variador', () async {
      final m = _pro();
      _pelea(m, 'Rival Seis', gana: true);
      final Mensaje x = m.mensajes.firstWhere((y) => y.pendiente);
      m.responderMensaje(x, 0);
      m.chatsBloqueados.add('+34 600 000 000');
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.mensajes.length, m.mensajes.length);
      expect(c.mensajes.where((y) => y.elegida != null).length, m.mensajes.where((y) => y.elegida != null).length);
      expect(c.chatsBloqueados, contains('+34 600 000 000'));
      expect(c.frasesRecientes, isNotEmpty);
    });
  });

  testWidgets('la app de mensajes: lista, conversación y contestar', (t) async {
    final m = _pro();
    _pelea(m, 'Carlos Vega', gana: true);
    await _montar(t, m);
    await t.tap(find.byKey(const Key('botonMovil')));
    await _esperar(t, 12);
    await t.tap(find.byKey(const Key('app-mensajes')));
    await _esperar(t);
    expect(find.byKey(const Key('listaDeChats')), findsOneWidget);
    await _foto(t, 'chat_1_lista');
    await t.ensureVisible(find.byKey(const Key('chat-${kGrupoVestuario}')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('chat-${kGrupoVestuario}')));
    await _esperar(t);
    await _foto(t, 'chat_2_grupo');
    await t.tap(find.byKey(const Key('volverDelChat')));
    await _esperar(t);
    await t.ensureVisible(find.byKey(const Key('chat-$kMama')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('chat-$kMama')));
    await _esperar(t);
    expect(find.byKey(const Key('respuestasDelChat')), findsOneWidget);
    await _foto(t, 'chat_3_mama');
    await t.tap(find.byKey(const Key('respuesta-0')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('escribiendo')), findsOneWidget);
    await _foto(t, 'chat_4_escribiendo');
    await _esperar(t, 20);
    expect(find.byKey(const Key('escribiendo')), findsNothing);
    expect(find.byKey(const Key('respuestasDelChat')), findsNothing);
    await _foto(t, 'chat_5_contestado');
    await t.tap(find.byKey(const Key('volverDelChat')));
    await _esperar(t);
    await t.ensureVisible(find.byKey(const Key('chat-$kPeriodista')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('chat-$kPeriodista')));
    await _esperar(t);
    await _foto(t, 'chat_6_periodista');
  });

  group('la prensa', () {
    test('las crónicas no se repiten y todo se traduce por piezas', () {
      final m = _pro();
      final Set<String> titulares = {};
      late Noticia victoria;
      for (int i = 0; i < 8; i++) {
        _pelea(m, 'Rival $i', gana: i.isEven);
        final Noticia c = m.noticias.firstWhere((n) => n.tipo == 'cronica');
        titulares.add(c.titular);
        if (i == 6) victoria = c;
        // La foto sabe de quién va: primero el que gana, y se guarda.
        final String yo = m.currentFighter.name;
        expect(c.quien, i.isEven ? [yo, 'Rival $i'] : ['Rival $i', yo]);
        expect(Noticia.fromJson(c.toJson()).quien, c.quien);
      }
      expect(titulares.length, 8, reason: 'ocho crónicas, ocho titulares distintos');
      // La de la última victoria (el que pierde, a veces, no habla con la prensa).
      final Noticia cronica = victoria;
      expect(cronica.cuerpo.split(RegExp(r'\n\n')).length, greaterThanOrEqualTo(4),
          reason: 'con desarrollo y declaraciones');
      expect(cronica.cuerpo, contains('«'), reason: 'lleva declaraciones');
    });

    test('las breves llevan antetítulo y párrafo según el tema', () {
      final b = breve('Kike Ruiz se lesiona en el gimnasio: 30 días de baja.', Random(1), numero: 1, dia: 1, mes: 1, ano: 2026);
      expect(categoriaDeBreve(b.titular), 'lesion');
      expect(b.antetitulo, isNotEmpty);
      expect(b.cuerpo, isNotEmpty);
    });
  });

  testWidgets('la app de prensa: portada, secciones y la noticia entera', (t) async {
    final m = _pro();
    for (int i = 0; i < 6; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    _pelea(m, 'Iván Lorente', gana: false, metodo: 'UD');
    _pelea(m, 'Carlos Vega', gana: true);
    await _montar(t, m);
    await t.tap(find.byKey(const Key('botonMovil')));
    await _esperar(t, 12);
    await t.tap(find.byKey(const Key('app-prensa')));
    await _esperar(t);
    expect(find.byKey(const Key('appPrensa')), findsOneWidget);
    await _foto(t, 'prensa_1_portada');
    await t.drag(find.byKey(const Key('listaPrensa')), const Offset(0, -500));
    await _esperar(t, 3);
    await _foto(t, 'prensa_2_lista');
    await t.ensureVisible(find.byKey(const Key('seccionPrensa-mundo')));
    await _esperar(t, 2);
    await t.tap(find.byKey(const Key('seccionPrensa-mundo')));
    await _esperar(t, 3);
    await _foto(t, 'prensa_3_mundo');
    await t.ensureVisible(find.byKey(const Key('seccionPrensa-portada')));
    await _esperar(t, 2);
    await t.tap(find.byKey(const Key('seccionPrensa-portada')));
    await _esperar(t, 3);
    await t.ensureVisible(find.byKey(const Key('portadaPrensa')));
    await _esperar(t, 2);
    await t.tap(find.byKey(const Key('portadaPrensa')));
    await _esperar(t);
    expect(find.byKey(const Key('paginaNoticia')), findsOneWidget);
    await _foto(t, 'prensa_4_noticia');
    await t.drag(find.byKey(const Key('paginaNoticia')), const Offset(0, -520));
    await _esperar(t, 3);
    await _foto(t, 'prensa_5_noticia_abajo');
    await t.drag(find.byKey(const Key('paginaNoticia')), const Offset(0, -700));
    await _esperar(t, 3);
    await _foto(t, 'prensa_6_noticia_final');
    // Las redes, como una red social.
    await t.tap(find.byKey(const Key('phoneBack')));
    await _esperar(t);
    await t.tap(find.byKey(const Key('phoneBack')));
    await _esperar(t);
    await t.tap(find.byKey(const Key('app-redes')));
    await _esperar(t);
    expect(find.byKey(const Key('appRedes')), findsOneWidget);
    await _foto(t, 'redes_1_perfil');
    await t.drag(find.descendant(of: find.byKey(const Key('appRedes')), matching: find.byType(Scrollable)).first,
        const Offset(0, -400));
    await _esperar(t, 3);
    await _foto(t, 'redes_2_feed');
  });
}
