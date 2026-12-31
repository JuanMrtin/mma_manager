// La fluidez de cada pantalla, con el juego compilado: se abre sola, pasa por
// las pestañas, todas las apps del móvil y las pantallas de los otros deportes,
// desliza cada una y apunta lo que tarda en construir y en pintar. No abre
// ninguna partida del jugador: carga una de test/partidas en memoria.
//
//   flutter build windows --profile --no-pub -t tool/sim/fluidez.dart --dart-define=SALIDA=<archivo> --dart-define=RAIZ=<carpeta del proyecto>
//   build/windows/x64/runner/Profile/mma_manager.exe
//
// Sin nada más corriendo a la vez. Por paso: el peor fotograma al abrir y, al
// deslizar, el del 95 % y el peor (construir / pintar, en ms).
//
// En el navegador: tool/sim/web/medir.mjs. En Android: --target-platform
// android-x64 y servir las partidas (soporte_io.dart). SOLO=dias,videos,pantallas
// (o solo.txt en lo que se sirve, sin volver a compilar) mide solo eso. Además:
// resto (lo que no está en pestañas ni en el móvil), creacion, centros (prepelea,
// desarrollo y tu gimnasio), enfrio (lo que prepara la primera pelea), noche (una noche de pelea
// entera, del pesaje al resultado), negocios (cada página de los oficios) y
// veterana (las pestañas y el móvil con una partida de décadas: hay que dejarla
// antes con DEJAR=<sitio>/veterana.json.gz en decadas_test.dart, y otra
// entrenando, veterano.json.gz).
import 'dart:async';
import 'dart:convert';
import 'dart:math' show max;
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/deportes_screen.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mi_perfil_screen.dart';
import 'package:mma_manager/phone/phone_hub_screen.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/firma.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';
import 'package:mma_manager/aficion_screen.dart';
import 'package:mma_manager/amigos_screen.dart';
import 'package:mma_manager/bolsillo_screen.dart';
import 'package:mma_manager/casa_screen.dart';
import 'package:mma_manager/editor_peleador_screen.dart';
import 'package:mma_manager/elegir_pupilo_screen.dart';
import 'package:mma_manager/gimnasios_screen.dart';
import 'package:mma_manager/historia_del_mma_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart' hide main;
import 'package:mma_manager/mesa_negociacion.dart';
import 'package:mma_manager/name_editor_screen.dart';
import 'package:mma_manager/oficios_screen.dart';
import 'package:mma_manager/paquetes_screen.dart';
import 'package:mma_manager/partidas_screen.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/phone/app_tubo.dart';
import 'package:mma_manager/promotoras_screen.dart';
import 'package:mma_manager/realismo_screen.dart';
import 'package:mma_manager/representantes_screen.dart';
import 'package:mma_manager/retirement_screen.dart';
import 'package:mma_manager/salon_de_la_fama_screen.dart';
import 'package:mma_manager/tecnico_screen.dart';
import 'package:mma_manager/tienda_screen.dart';
import 'package:mma_manager/ultima_pelea.dart';
import 'package:mma_manager/ultima_pelea_screen.dart';
import 'package:mma_manager/vestuario_screen.dart';
import 'package:mma_manager/cartas.dart';
import 'package:mma_manager/cartas_screen.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/videos.dart';
import 'package:mma_manager/vitrina_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'soporte_io.dart' if (dart.library.js_interop) 'soporte_web.dart';

String _solo = '';
bool _mide(String que) => _solo.isEmpty || _solo.split(',').contains(que);

final StringBuffer _out = StringBuffer();
final List<FrameTiming> _t = [];
final GlobalKey<NavigatorState> _nav = GlobalKey();
final ValueNotifier<Widget> _casa = ValueNotifier(const SizedBox());

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SchedulerBinding.instance.addTimingsCallback(_t.addAll);
  runApp(ValueListenableBuilder(
    valueListenable: _casa,
    builder: (_, w, _) => MaterialApp(
      navigatorKey: _nav,
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      // El ancho de un móvil.
      builder: (c, hijo) => Center(
        child: SizedBox(width: 411, child: LayoutBuilder(builder: (c, caja) => MediaQuery(data: MediaQuery.of(c).copyWith(size: caja.biggest), child: hijo!))),
      ),
      home: w,
    ),
  ));
  await _pausa(1200);
  try {
    AppPrefs.tutorialVisto = true;
    Tutorial.instancia.saltar();
    AppPrefs.peleas3d = false;
    _solo = await queMedir();
    // «dias,en»: lo mismo con el juego en inglés.
    for (final l in _solo.split(',').where(kIdiomas.contains).toList()) {
      await setLang(l);
      await prepararTraduccion();
      _solo = _solo.split(',').where((x) => x != l).join(',');
    }
    if (_solo.contains('enfrio')) {
      _calentando = false;
      await _enFrio();
    } else {
      // `directo`: sin la pasada de calentar (la mitad de tiempo, y como la
      // primera vez que se abre cada cosa).
      if (!_solo.contains('directo')) await _todo();
      _calentando = false;
      await _todo();
    }
  } catch (e, s) {
    _out.writeln('FALLO $e\n$s');
  }
  escribe('$_out');
  cierra();
}

/// La primera vez que sale algo, Windows compila sus sombreadores (200-400 ms
/// que en un móvil no están): se da una vuelta antes, sin apuntar.
bool _calentando = true;

/// Lo que se espera a que algo se mueva: tapado por otra pantalla no se mueve
/// nunca, y la medida se quedaba colgada.
const Duration _tope = Duration(seconds: 2);

Future<void> _pausa(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

Future<Manager> _partida(String cual) async {
  sembrarAzar(1);
  final guardado = jsonDecode(utf8.decode(const GZipDecoder().decodeBytes(await leerPartida(cual)))) as Map;
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(guardado.cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..carreraNueva = false;
  // Lo mismo que hace el juego mientras carga (lib/main.dart).
  if (m.mundo.isNotEmpty && m.modoDeDeportes != Modo.apagado) m.abrirLosDeportes();
  if (!m.isRetired || m.entrenando) {
    ponerAlDiaElMundo(m);
    m.mundoRecienPuestoAlDia = true;
  }
  return m;
}

String _ms(Duration d) => (d.inMicroseconds / 1000).toStringAsFixed(1);

/// Hace [que], espera y apunta lo que ha costado.
Future<void> _paso(String nombre, FutureOr<void> Function() que, {int espera = 700}) async {
  // Para ver dónde se queda, si se queda.
  // ignore: avoid_print
  if (_solo.contains('traza')) print('PASO $nombre');
  if (_calentando) {
    await que();
    await _pausa(espera ~/ 2);
    return;
  }
  await _pausa(180);
  _t.clear();
  // Lo más que la pantalla ha estado sin hacer caso a nadie (guardar, calcular...).
  final reloj = Stopwatch()..start();
  int antes = 0, atasco = 0;
  final pulso = Timer.periodic(const Duration(milliseconds: 4), (_) {
    final int ahora = reloj.elapsedMilliseconds;
    atasco = max(atasco, ahora - antes);
    antes = ahora;
  });
  await que();
  await _pausa(espera);
  pulso.cancel();
  final l = [..._t];
  if (l.isEmpty) {
    _out.writeln('${nombre.padRight(34)} sin fotogramas');
    return;
  }
  Duration peor(Duration Function(FrameTiming) f) => l.map(f).reduce((a, b) => a > b ? a : b);
  Duration p95(Duration Function(FrameTiming) f) => (l.map(f).toList()..sort())[l.length * 95 ~/ 100];
  Duration medio(Duration Function(FrameTiming) f) => (l.map(f).toList()..sort())[l.length ~/ 2];
  // Los que no llegan a su hora: uno suelto cerca de 17 suele ser la espera a la
  // pantalla (sobre todo en el emulador); lo que cuenta es la mediana y cuántos.
  final int largos = l.where((x) => x.buildDuration.inMilliseconds > 14 || x.rasterDuration.inMilliseconds > 14).length;
  _out.writeln('${nombre.padRight(34)} n ${'${l.length}'.padLeft(3)} | construir p95 ${_ms(p95((x) => x.buildDuration)).padLeft(5)} peor ${_ms(peor((x) => x.buildDuration)).padLeft(6)}'
      ' | pintar p95 ${_ms(p95((x) => x.rasterDuration)).padLeft(5)} peor ${_ms(peor((x) => x.rasterDuration)).padLeft(6)} | medio ${_ms(medio((x) => x.buildDuration)).padLeft(4)} / ${_ms(medio((x) => x.rasterDuration)).padLeft(4)}${largos > 0 ? ' | largos $largos' : ''}${atasco > 24 ? ' | atasco $atasco' : ''}');
  // Con «cortas» o «fotogramas», uno a uno: construir/pintar.
  if (_solo.contains('cortas') || _solo.contains('fotogramas')) _out.writeln('    ${[for (final x in l) '${x.buildDuration.inMilliseconds}/${x.rasterDuration.inMilliseconds}'].join(' ')}');
  escribe('$_out');
}

void _busca(Element raiz, bool Function(Element) f) {
  void baja(Element e) {
    // Lo de las pestañas y rutas que no se ven no cuenta.
    if (e.widget case Offstage(offstage: true)) return;
    if (e.widget case TickerMode(enabled: false)) return;
    if (!f(e)) e.visitChildren(baja);
  }

  raiz.visitChildren(baja);
}

Element get _raizDelArbol => WidgetsBinding.instance.rootElement!;

/// Desliza lo más alto que haya en la pantalla: abajo y arriba.
Future<void> _desliza(String nombre) async {
  ScrollableState? s;
  _busca(_raizDelArbol, (e) {
    if (e is StatefulElement && e.state is ScrollableState) {
      final x = e.state as ScrollableState;
      final p = x.position;
      if (p.axis == Axis.vertical && p.hasContentDimensions && p.maxScrollExtent > 30) s = x;
    }
    return false;
  });
  if (s == null) return;
  await _paso('$nombre · desliza', () async {
    final p = s!.position;
    final double hasta = p.maxScrollExtent.clamp(0, 5000).toDouble();
    await p.animateTo(hasta, duration: Duration(milliseconds: _calentando ? 300 : 900), curve: Curves.easeInOut).timeout(_tope, onTimeout: () {});
    if (s!.mounted) await s!.position.animateTo(0, duration: Duration(milliseconds: _calentando ? 100 : 500), curve: Curves.easeInOut).timeout(_tope, onTimeout: () {});
  }, espera: 200);
}

void _toca(Key k) {
  _busca(_raizDelArbol, (e) {
    if (e.widget.key != k) return false;
    final b = e.findRenderObject()! as RenderBox;
    final c = b.localToGlobal(b.size.center(Offset.zero));
    GestureBinding.instance
      ..handlePointerEvent(PointerDownEvent(pointer: 1, position: c))
      ..handlePointerEvent(PointerUpEvent(pointer: 1, position: c));
    return true;
  });
}

Future<void> _pestanas(String de) async {
  for (final int i in const [0, 1, 2, 3, 0]) {
    await _paso('$de pestaña $i', () => Tutorial.instancia.pestanaPedida.value = i);
    await _desliza('$de pestaña $i');
  }
}

Future<void> _movil(String de, {Set<String>? solo}) async {
  await _paso('$de móvil', () => _toca(const Key('botonMovil')));
  PhoneHubScreen? hub;
  Element? dentro;
  _busca(_raizDelArbol, (e) {
    if (e.widget case final PhoneHubScreen h) hub = h;
    if (hub != null) dentro = e;
    return false;
  });
  if (hub == null) {
    _out.writeln('$de: no se abrió el móvil');
    return;
  }
  NavigatorState? nav;
  _busca(_raizDelArbol, (e) {
    if (e is StatefulElement && e.state is NavigatorState && !identical(e.state, _nav.currentState)) nav ??= e.state as NavigatorState;
    return false;
  });
  Element ahi() {
    Element? x;
    _busca(nav!.context as Element, (e) {
      x ??= e;
      return x != null;
    });
    return x ?? dentro!;
  }

  for (final a in hub!.apps) {
    if (solo != null && !solo.contains(a.id)) continue;
    await _paso('$de app ${a.id}', () => PhoneHubScreen.abrirApp(ahi(), a.id));
    await _desliza('$de app ${a.id}');
    await _paso('$de app ${a.id} · volver', () => nav!.popUntil((r) => r.isFirst), espera: 450);
  }
  await _paso('$de móvil · cerrar', () => _nav.currentState!.popUntil((r) => r.isFirst));
}

Future<void> _suelta(String nombre, Widget w) async {
  await _paso(nombre, () {
    _nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => w));
  });
  await _desliza(nombre);
  await _paso('$nombre · volver', () => _nav.currentState!.popUntil((r) => r.isFirst));
}

/// Los días: tocar «Avanzar 2 días» y lo que tarda en verse la respuesta y en
/// quedar todo guardado, peleando y entrenando.
Future<void> _dias() async {
  for (final cual in const ['campeon', 'entrenador']) {
    final m = await _partida(cual);
    _casa.value = HomeScreen(key: ValueKey('d$cual$_calentando'), manager: m);
    await _pausa(1500);
    _nav.currentState!.popUntil((r) => r.isFirst);
    for (int i = 0; i < (_calentando ? 3 : 32); i++) {
      m
        ..pendingEvent = null
        ..currentOffer = null
        ..currentLeagueOffer = null
        ..injuredWeeks = 0
        ..scheduledFight = null
        ..money = m.money < 0 ? 50000 : m.money;
      m.historias.abiertas.clear();
      if (m.selectedTrainSkills.isEmpty) m.selectedTrainSkills.add('boxing');
      _nav.currentState!.popUntil((r) => r.isFirst);
      Tutorial.instancia.pestanaPedida.value = 0;
      // Lo que se acaba de quitar (una oferta, un suceso), también de la pantalla.
      _repinta();
      await _pausa(_calentando ? 250 : 400);
      final String antes = '${m.year}-${m.month}-${m.week}';
      if (!_hayBoton('Avanzar 2 días')) {
        _out.writeln('  sin botón ($antes)');
        m.advanceWeek();
        continue;
      }
      await _paso('$cual día $antes', () => _tocaBoton('Avanzar 2 días'), espera: 600);
      if ('${m.year}-${m.month}-${m.week}' == antes && !_calentando) _out.writeln('  no avanzó');
    }
  }
}

void _repinta() => _busca(_raizDelArbol, (e) {
      if (e.widget is! HomeScreen) return false;
      e.markNeedsBuild();
      return true;
    });

VoidCallback? _boton(String label) {
  VoidCallback? r;
  _busca(_raizDelArbol, (e) {
    if (e.widget case CtaButton(label: final l, onPressed: final f?) when l == label) r ??= f;
    return r != null;
  });
  return r;
}

bool _hayBoton(String label) => _boton(label) != null;

/// Sin pasar por el dedo: el botón puede estar más abajo de lo que se ve.
void _tocaBoton(String label) => _boton(label)!();

/// Lo que prepara la primera pelea de la sesión, sin haber abierto nada antes.
Future<void> _enFrio() async {
  _casa.value = const Scaffold(backgroundColor: Colors.black);
  await _pausa(1500);
  await _paso('en frío: el fondo', () => ResumenAnimado.prepararElFondo(const Size(411, 800)), espera: 2500);
  await ResumenAnimado.tenerListo(ResumenAnimado.momentosDeCalor);
  for (int i = 0; i < 2; i++) {
    await _paso('en frío: calentar ${i + 1}', () => _casa.value = const Scaffold(backgroundColor: Colors.black, body: ResumenAnimado.paraCalentar()), espera: 2500);
    await _paso('en frío: quitarlo', () => _casa.value = const Scaffold(backgroundColor: Colors.black));
  }
}

/// Los vídeos de los momentos: cada tipo, a ritmo normal.
Future<void> _videos() async {
  _casa.value = const Scaffold(backgroundColor: Colors.black);
  await _pausa(300);
  for (final (tipo, arma) in const [
    (TipoDeMomento.intercambio, null),
    (TipoDeMomento.derribos, null),
    (TipoDeMomento.ko, ArmaDeFinal.gancho),
    (TipoDeMomento.sumisionFinal, ArmaDeFinal.mataleon),
  ]) {
    final ms = [MomentoClave(1, 'Un momento de la pelea.', 1, tipo: tipo)];
    ResumenAnimado.prepararElFondo(const Size(411, 800));
    await _pausa(1200);
    await _paso('vídeo ${tipo.name} · preparar', () => ResumenAnimado.tenerListo(ms, arma: arma));
    await _paso('vídeo ${tipo.name}', () {
      _nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => ResumenAnimado(momentos: ms, yo: 'Pedro Salinas', rival: 'Juan Ruiz', arma: arma)));
    }, espera: ResumenAnimado.duracionDe(tipo, arma: arma).inMilliseconds + 900);
    await _paso('vídeo ${tipo.name} · cerrar', () => _nav.currentState!.popUntil((r) => r.isFirst));
  }
}

Future<void> _todo() async {
  if (_mide('dias')) await _dias();
  if (_mide('videos')) await _videos();
  if (_mide('pantallas')) await _pantallas();
  if (_mide('resto')) await _resto();
  if (_mide('creacion')) await _creacion();
  if (_mide('centros')) await _centros();
  if (_mide('negocios')) await _negocios();
  if (_mide('noche')) await _noche();
  if (_mide('nuevas')) await _nuevas();
  if (_solo.contains('veteran')) await _veterana();
  if (_solo.contains('cortas')) await _cortas();
}

/// Las cartas (con muchas), el vestuario, la última pelea, la clínica y los logros.
Future<void> _nuevas() async {
  final m = await _partida('campeon');
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..injuredWeeks = 0
    ..suspensionMedica = 0;
  for (int i = 0; i < 40; i++) {
    m.cartas.ultimoSobre = 0;
    m.abrirElSobre();
  }
  int k = 0;
  for (final f in m.mundo.take(120)) {
    m.guardarCarta(Carta(m.idDe(f), f.name, MotivoDeCarta.rival, Rareza.values[k++ % 4], m.mesDeHoy, 80, '9-1-0', 'x'));
  }
  m.cartas.ultimoSobre = 0;
  _casa.value = HomeScreen(key: ValueKey('n$_calentando'), manager: m);
  await _pausa(3000);
  await _movil('nuevas', solo: const {'cartas', 'clinica', 'logros'});
  await _paso('cartas: abrir', () {
    _nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: SafeArea(child: CartasScreen(manager: m, alCambiar: () {})))));
  });
  await _desliza('cartas');
  await _paso('cartas: rivales', () => _toca(const Key('cartas_rivales')));
  await _paso('cartas: directo', () => _toca(const Key('paginaCartas_directo')));
  await _paso('cartas: sobre', () => _toca(const Key('abrirSobre')), espera: 900);
  await _paso('cartas: completar', () => _toca(const Key('paginaCartas_completar')));
  await _paso('cartas · volver', () => _nav.currentState!.popUntil((r) => r.isFirst));
  final p = await _partida('peleador');
  p
    ..scheduledFight = null
    ..currentOffer = null
    ..currentLeagueOffer = null
    ..pendingEvent = null
    ..injuredWeeks = 0
    ..suspensionMedica = 0
    ..isProfessional = true;
  p.asegurarLosTuyos();
  if (p.porQueNoHayUltimaPelea == null) {
    await _suelta('la última', AnunciarLaUltimaScreen(manager: p));
    p.anunciarLaUltima(p.rivalesDeLaUltima.first.el, p.ciudadesDeLaUltima.first, p.quienTeAcompana.first);
    await _suelta('vestuario', VestuarioScreen(manager: p, alSalir: (_) {}));
  } else {
    _out.writeln('  sin última: ${p.porQueNoHayUltimaPelea}');
  }
}

/// Unas pocas, para probar un cambio en un minuto.
Future<void> _cortas() async {
  final m = await _partida('campeon');
  _casa.value = HomeScreen(key: ValueKey('c$_calentando'), manager: m);
  await _pausa(3500);
  for (final int i in const [1, 2, 0]) {
    await _paso('pestaña $i', () => Tutorial.instancia.pestanaPedida.value = i);
  }
  await _movil('campeón', solo: const {'prensa', 'dinero', 'tubo', 'vitrina'});
  await _suelta('mi perfil', const MiPerfilScreen());
  await _suelta('deportes', DeportesScreen(manager: m, pagina: PaginaDeDeportes.donde, deporte: Deporte.judo));
}

Future<void> _pantallas() async {
  final m = await _partida('campeon');
  await _paso('campeón: abrir', () => _casa.value = HomeScreen(key: ValueKey('a$_calentando'), manager: m), espera: 1500);
  await _pestanas('campeón');
  await _movil('campeón');
  await _suelta('mi perfil', const MiPerfilScreen());
  for (final d in const [Deporte.judo, Deporte.boxeo]) {
    final x = await _partida('campeon');
    x
      ..scheduledFight = null
      ..vivirDe(d);
    x.queTeLlamen(orgsDe(d).last);
    x.pendingEvent = null;
    await _paso('${d.name}: abrir', () => _casa.value = HomeScreen(key: ValueKey('${d.name}$_calentando'), manager: x), espera: 1500);
    await _pestanas(d.name);
    for (final p in PaginaDeDeportes.values) {
      await _suelta('${d.name} deportes ${p.name}', DeportesScreen(manager: x, pagina: p, deporte: d));
    }
  }
  final e = await _partida('entrenador');
  await _paso('entrenador: abrir', () => _casa.value = HomeScreen(key: ValueKey('e$_calentando'), manager: e), espera: 1500);
  _nav.currentState!.popUntil((r) => r.isFirst);
  await _pausa(400);
  await _pestanas('entrenador');
  await _movil('entrenador');
  final p = await _partida('promotor');
  await _paso('promotor: abrir', () => _casa.value = DespuesScreen(key: ValueKey('p$_calentando'), manager: p), espera: 1500);
  await _desliza('promotor');
}

Element? _porClave(Key k) {
  Element? r;
  _busca(_raizDelArbol, (e) {
    if (e.widget.key == k) r ??= e;
    return r != null;
  });
  return r;
}

Element? _porTexto(String t) {
  Element? r;
  _busca(_raizDelArbol, (e) {
    final w = e.widget;
    // El último: lo de encima.
    if (w is RichText && w.text.toPlainText().contains(t)) r = e;
    return false;
  });
  return r;
}

/// Lo trae a la vista y lo toca con el dedo.
Future<bool> _pulsa(Element? e) async {
  if (e == null) return false;
  if (Scrollable.maybeOf(e) != null) await Scrollable.ensureVisible(e, alignment: 0.5).timeout(_tope, onTimeout: () {});
  await _pausa(60);
  if (!e.mounted) return false;
  final b = e.findRenderObject()! as RenderBox;
  final c = b.localToGlobal(b.size.center(Offset.zero));
  GestureBinding.instance.handlePointerEvent(PointerDownEvent(pointer: 1, position: c));
  await _pausa(40);
  GestureBinding.instance.handlePointerEvent(PointerUpEvent(pointer: 1, position: c));
  return true;
}

Future<void> _alInicio() async {
  _nav.currentState!.popUntil((r) => r.isFirst);
  await _pausa(500);
}

/// Con contrato en la UFA, que la partida puede haberse quedado sin él.
Manager _conContrato(Manager m) => m
  ..isProfessional = true
  ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
  ..currentLeagueOffer = null
  ..currentOffer = null
  ..injuredWeeks = 0
  ..fightsLeftOnContract = 3
  ..contractSize = 4
  ..currentContractPurse = 90000;

/// Lo que se abre desde otro sitio y no es una app del móvil.
Future<void> _resto() async {
  final m = await _partida('campeon');
  _casa.value = const Scaffold(backgroundColor: Colors.black);
  await _pausa(300);
  await _suelta('menú', const MainMenuScreen());
  await _suelta('ajustes', const SettingsScreen());
  await _suelta('tienda', TiendaScreen(manager: m));
  await _suelta('partidas', const PartidasScreen());
  await _suelta('salón de la fama', const SalonDeLaFamaScreen());
  await _suelta('editor de nombres', const NameEditorScreen());
  await _suelta('paquetes', const PaquetesScreen());
  await _suelta('invitar', const InvitarScreen());
  await _suelta('realismo', RealismoScreen(config: m.opciones.realismo));
  await _suelta('vitrina', VitrinaScreen(manager: m));
  await _suelta('historia del MMA', HistoriaDelMmaScreen(manager: m));
  await _suelta('gimnasios', GimnasiosScreen(manager: m));
  await _suelta('promotoras', PromotorasScreen(manager: m));
  await _suelta('ficha de promotora', FichaDePromotora(manager: m, liga: m.currentLeague ?? availableLeagues.first));
  await _suelta('representantes', RepresentantesScreen(manager: m));
  await _suelta('afición', AficionScreen(manager: m));
  await _suelta('bolsillo', BolsilloScreen(manager: m));
  await _suelta('oficios', OficiosScreen(manager: m));
  await _suelta('casa', CasaScreen(manager: m));
  await _suelta('editor de peleador', EditorPeleadorScreen(manager: m));
  await _suelta('elegir entrenador', ElegirEntrenadorScreen(manager: m));
  await _suelta('elegir pupilo', ElegirPupiloScreen(manager: m));
  await _suelta('retirada', RetirementScreen(resumen: m.buildCareerSummary(), manager: m));
  if (m.tubo.videos.isNotEmpty) await _suelta('página de vídeo', PaginaVideo(manager: m, video: m.tubo.videos.first));
  await _suelta('canal', PaginaCanal(manager: m, canal: kCanales.first));
  for (final p in PaginaDeHistoria.values.skip(1)) {
    await _suelta('historia ${p.name}', HistoriaDelMmaScreen(manager: m, pagina: p));
  }
  for (final p in PaginaDeAficion.values.skip(1)) {
    await _suelta('afición ${p.name}', AficionScreen(manager: m, pagina: p));
  }
  final x = await _partida('campeon');
  final l = availableLeagues.firstWhere((l) => l.acronym == 'PFC');
  x
    ..currentLeague = null
    ..fightsLeftOnContract = 0
    ..currentLeagueOffer = LeagueOffer(l, 4, l.basePurse);
  await _suelta('mesa de negociación', MesaNegociacionScreen(manager: x));

}

/// La creación, paso a paso.
Future<void> _creacion() async {
  _casa.value = const Scaffold(backgroundColor: Colors.black);
  await _pausa(300);
  // Como en el juego: se llega desde el menú.
  _casa.value = const MainMenuScreen();
  await _pausa(1500);
  for (final x in const ['creación, la primera vez', 'creación']) {
    if (x == 'creación') await _alInicio();
    await _pausa(600);
    await _paso(x, () {
      _nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const CharacterCreationScreen()));
    });
  }
  await _desliza('creación');
  await _paso('creación: peleador', () async => _apunta('CREAR MI PELEADOR', await _pulsa(_porTexto('CREAR MI PELEADOR'))));
  await _desliza('creación: peleador');
  for (int i = 0; i < 5; i++) {
    await _paso('creación: paso ${i + 2}', () async => _apunta('SIGUIENTE', await _pulsa(_porTexto('SIGUIENTE'))));
    if (i == 0) {
      _busca(_raizDelArbol, (e) {
        if (e.widget case EditableText(controller: final c)) c.text = 'Pedro Salinas';
        return e.widget is EditableText;
      });
      await _pausa(200);
    }
    await _desliza('creación: paso ${i + 2}');
  }
  await _paso('creación · volver', _alInicio);

}

/// El centro de prepelea, el de desarrollo y el de tu gimnasio.
Future<void> _centros() async {
  final h = _conContrato(await _partida('campeon'));
  final rival = h.getLeagueRanking(h.currentLeague!).firstWhere((f) => f.rank > 2 && !identical(f, h.currentFighter));
  h.scheduledFight = ScheduledFight(rival, h.week, h.month + 1, h.year, 90000);
  _casa.value = HomeScreen(key: ValueKey('h$_calentando'), manager: h);
  await _pausa(2500);
  for (final (tab, clave, paginas) in const [
    (0, 'detallesDelCamp', ['prepelea_rival', 'prepelea_preparacion', 'prepelea_noche']),
    (1, 'entradaDesarrollo', ['desarrollo_atributos', 'desarrollo_evolucion', 'desarrollo_potencial']),
    (2, 'tuAcademia', ['tuGimnasio_gente', 'tuGimnasio_local', 'tuGimnasio_tecnicos']),
  ]) {
    Tutorial.instancia.pestanaPedida.value = tab;
    await _pausa(500);
    await _paso(clave, () async => _apunta(clave, await _pulsa(_porClave(Key(clave)))));
    for (final p in paginas) {
      await _paso('  $p', () => _toca(Key(p)));
      await _desliza('  $p');
    }
    await _paso('$clave · volver', _alInicio);
  }
}

void _apunta(String que, bool bien) {
  if (!bien && !_calentando) _out.writeln('  NO ENCUENTRO $que');
}

/// Cada página de cada oficio.
Future<void> _negocios() async {
  for (final cual in const ['promotor', 'agente']) {
    final m = await _partida(cual);
    await _paso('$cual: abrir', () => _casa.value = DespuesScreen(key: ValueKey('n$cual$_calentando'), manager: m), espera: 1200);
    List<Key> claves(String de) {
      final r = <Key>[];
      _busca(_raizDelArbol, (e) {
        if (e.widget.key case final ValueKey<String> k when k.value.startsWith(de)) r.add(k);
        return false;
      });
      return r;
    }

    for (final p in claves('pagina-')) {
      await _paso('$cual $p', () => _toca(p), espera: 500);
      await _desliza('$cual $p');
      for (final s in claves('sub-').skip(1)) {
        await _paso('$cual   $s', () => _toca(s), espera: 500);
        await _desliza('$cual   $s');
      }
    }
    for (int i = 0; i < 4; i++) {
      await _paso('$cual pasar el mes', () async {
        final b = _porTexto('PASAR EL MES') ?? _porTexto('Pasar el mes');
        _apunta('pasar el mes', await _pulsa(b));
      }, espera: 1200);
      m.pendingEvent = null;
      m.historias.abiertas.clear();
      await _alInicio();
    }
  }
}

/// Del pesaje al resultado, como la juega cualquiera.
Future<void> _noche() async {
  final m = _conContrato(await _partida('campeon'));
  final yo = m.currentFighter;
  final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank > 2 && !identical(f, yo));
  m
    ..injuredWeeks = 0
    ..scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 90000);
  yo
    ..masaMagraKg = limiteKg(yo.weightClass) * 0.93
    ..techoMagraKg = limiteKg(yo.weightClass)
    ..currentWeightKg = limiteKg(yo.weightClass) * 1.01;
  _casa.value = HomeScreen(key: ValueKey('p$_calentando'), manager: m);
  await _pausa(2500);
  Future<void> pulsa(String t, {int espera = 900}) => _paso('noche: $t', () async => _apunta(t, await _pulsa(_porTexto(t))), espera: espera);
  await pulsa('IR AL PESAJE');
  await pulsa('SUBIR A LA BÁSCULA', espera: 4000);
  if (_porTexto('PELEAR IGUALMENTE') != null) await pulsa('PELEAR IGUALMENTE');
  await pulsa('ENTENDIDO');
  await pulsa('A PELEAR!', espera: 2500);
  await pulsa('CAMPANA', espera: 2500);
  for (int i = 0; i < (_calentando ? 60 : 200) && _porTexto('VER EL RESULTADO') == null; i++) {
    final b = _porTexto('PEDIR QUE LO MIRE EL MÉDICO') ?? _porTexto('SIGUIENTE MINUTO');
    if (b == null) {
      // Un vídeo, el descanso o las frases saliendo: un segundo así.
      await _paso('noche: pasando', () {}, espera: 1000);
      continue;
    }
    await _paso('noche: minuto', () => _pulsa(b), espera: 1500);
  }
  await pulsa('VER EL RESULTADO', espera: 2500);
  await _desliza('noche: resultado');
  await _alInicio();
}

/// Lo de cada día, con décadas de historia a cuestas.
Future<void> _veterana() async {
  // «veterana» o «veterano» sueltos, solo esa.
  for (final cual in const ['veterana', 'veterano']) {
    if (_solo.split(',').contains(cual)) await _unaVeterana(cual);
  }
}

Future<void> _unaVeterana(String v) async {
  final m = await _partida(v);
  if (!_calentando) _out.writeln('  $v: ${m.year}, ${m.mundo.length} peleadores, ${m.archivo.hechos.length} hechos');
  final bool negocio = m.isRetired && !m.entrenando;
  await _paso('$v: abrir', () {
    _casa.value = negocio ? DespuesScreen(key: ValueKey('$v$_calentando'), manager: m) : HomeScreen(key: ValueKey('$v$_calentando'), manager: m);
  }, espera: 1500);
  await _alInicio();
  if (!negocio) await _pestanas(v);
  await _movil(v);
  await _suelta('$v historia', HistoriaDelMmaScreen(manager: m));
  await _suelta('$v vitrina', VitrinaScreen(manager: m));
}
