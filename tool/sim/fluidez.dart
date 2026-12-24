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
// (o solo.txt en lo que se sirve, sin volver a compilar) mide solo eso.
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
    await _todo();
    _calentando = false;
    await _todo();
  } catch (e, s) {
    _out.writeln('FALLO $e\n$s');
  }
  escribe('$_out');
  cierra();
}

/// La primera vez que sale algo, Windows compila sus sombreadores (200-400 ms
/// que en un móvil no están): se da una vuelta antes, sin apuntar.
bool _calentando = true;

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
  return m;
}

String _ms(Duration d) => (d.inMicroseconds / 1000).toStringAsFixed(1);

/// Hace [que], espera y apunta lo que ha costado.
Future<void> _paso(String nombre, FutureOr<void> Function() que, {int espera = 700}) async {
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
  // Con «cortas», fotograma a fotograma: construir/pintar.
  if (_solo.contains('cortas')) _out.writeln('    ${[for (final x in l) '${x.buildDuration.inMilliseconds}/${x.rasterDuration.inMilliseconds}'].join(' ')}');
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
    await p.animateTo(hasta, duration: Duration(milliseconds: _calentando ? 300 : 900), curve: Curves.easeInOut);
    if (s!.mounted) await s!.position.animateTo(0, duration: Duration(milliseconds: _calentando ? 100 : 500), curve: Curves.easeInOut);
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
  if (_solo.contains('cortas')) await _cortas();
}

/// Unas pocas, para probar un cambio en un minuto.
Future<void> _cortas() async {
  final m = await _partida('campeon');
  _casa.value = HomeScreen(key: ValueKey('c$_calentando'), manager: m);
  await _pausa(3500);
  for (final int i in const [1, 2, 0]) {
    await _paso('pestaña $i', () => Tutorial.instancia.pestanaPedida.value = i);
  }
  await _movil('campeón', solo: const {'prensa', 'banco', 'tubo', 'vitrina'});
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
