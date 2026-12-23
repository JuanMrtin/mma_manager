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
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mma_manager/app_prefs.dart';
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
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _salida = String.fromEnvironment('SALIDA');
const String _raiz = String.fromEnvironment('RAIZ');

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
    await _todo();
    _calentando = false;
    await _todo();
  } catch (e, s) {
    _out.writeln('FALLO $e\n$s');
  }
  File(_salida).writeAsStringSync('$_out');
  exit(0);
}

/// La primera vez que sale algo, Windows compila sus sombreadores (200-400 ms
/// que en un móvil no están): se da una vuelta antes, sin apuntar.
bool _calentando = true;

Future<void> _pausa(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

Future<Manager> _partida(String cual) async {
  sembrarAzar(1);
  final guardado = jsonDecode(utf8.decode(gzip.decode(File('$_raiz/test/partidas/v8/$cual.json.gz').readAsBytesSync()))) as Map;
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(guardado.cast<String, Object>());
  return (await SaveGame.load())!
    ..pendingEvent = null
    ..carreraNueva = false;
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
  final sw = Stopwatch()..start();
  await que();
  final int sincrono = sw.elapsedMilliseconds;
  await _pausa(espera);
  final l = [..._t];
  if (l.isEmpty) {
    _out.writeln('${nombre.padRight(34)} sin fotogramas');
    return;
  }
  Duration peor(Duration Function(FrameTiming) f) => l.map(f).reduce((a, b) => a > b ? a : b);
  Duration p95(Duration Function(FrameTiming) f) => (l.map(f).toList()..sort())[l.length * 95 ~/ 100];
  _out.writeln('${nombre.padRight(34)} n ${'${l.length}'.padLeft(3)} | construir p95 ${_ms(p95((x) => x.buildDuration)).padLeft(5)} peor ${_ms(peor((x) => x.buildDuration)).padLeft(6)}'
      ' | pintar p95 ${_ms(p95((x) => x.rasterDuration)).padLeft(5)} peor ${_ms(peor((x) => x.rasterDuration)).padLeft(6)}${sincrono > 40 && espera == 700 ? ' | toque $sincrono' : ''}');
  File(_salida).writeAsStringSync('$_out');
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

Future<void> _movil(String de) async {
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

Future<void> _todo() async {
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
