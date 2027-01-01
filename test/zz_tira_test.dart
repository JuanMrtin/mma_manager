// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart' show Deporte;
import 'package:mma_manager/fight_engine.dart' show FightState;

final GlobalKey _marco = GlobalKey();
const Size _cuadro = Size(330, 250);
const int _momentos = 20;

typedef _Caso = ({String nombre, Deporte? deporte, FightState empieza, int arriba, List<Suceso> sucesos});

_Caso _c(String nombre, Deporte? d, FightState empieza, List<(int, Accion, Gesto?, int?)> que, {FightState? acaba, int arriba = 0}) {
  int ms = 250;
  final List<Suceso> l = [];
  for (int i = 0; i < que.length; i++) {
    final (q, a, g, v) = que[i];
    l.add(Suceso(ms, q, a, posicion: i == que.length - 1 ? (acaba ?? empieza) : empieza, gesto: g, variante: v));
    ms += (a == Accion.separacion ? 1800 : a.ms) + 160;
  }
  return (nombre: nombre, deporte: d, empieza: empieza, arriba: arriba, sucesos: l);
}

Future<void> _fuente() async {
  final l = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync())));
  await l.load();
}

void main() {
  testWidgets('diag: tiras', (tester) async {
    const Deporte g = Deporte.combateDeSuelo;
    const FightState guardia = FightState.groundGuard, lado = FightState.groundSideControl;
    const FightState monta = FightState.groundMount, espalda = FightState.groundBack;
    final List<_Caso> casos = [
      for (final (String n, FightState p) in [('guardia', guardia), ('lateral', lado), ('montada', monta), ('espalda', espalda)])
        _c('brega $n', null, p, [
          (0, Accion.separacion, null, null),
          (0, Accion.separacion, null, null),
          (0, Accion.separacion, null, null),
          (0, Accion.separacion, null, null),
          (0, Accion.separacion, null, null),
          (0, Accion.separacion, null, null),
        ]),
      _c('guardia a lateral', null, guardia, [(0, Accion.pase, null, null)], acaba: lado),
      _c('lateral a montada', null, lado, [(0, Accion.pase, null, null)], acaba: monta),
      _c('montada a espalda', null, monta, [(0, Accion.pase, null, null)], acaba: espalda),
      _c('espalda a guardia', null, espalda, [(0, Accion.pase, null, null)], acaba: guardia),
      _c('raspado', null, guardia, [(1, Accion.raspado, null, null)]),
      _c('levantarse', null, guardia, [(1, Accion.levantarse, null, null)], acaba: FightState.standing),
      _c('derribo y brega', null, FightState.standing, [
        (0, Accion.derribo, null, null),
        (0, Accion.separacion, null, null),
      ], acaba: guardia),
      _c('celebra en el suelo', null, monta, [(0, Accion.celebracion, null, null)]),
    ];
    await tester.runAsync(_fuente);
    tester.view
      ..physicalSize = _cuadro * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final List<List<ui.Image>> filas = [];
    final List<String> rotulos = [];
    for (final caso in casos) {
      int total = 750;
      for (final s in caso.sucesos) {
        total = total > s.fin + 750 ? total : s.fin + 750;
      }
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: _marco,
          child: Combate2D(
            key: ValueKey(caso.nombre),
            deporte: caso.deporte,
            tramo: Tramo(1, caso.sucesos, posicion: caso.empieza, arriba: caso.arriba),
            empiezaPor: 0,
            yo: 'Juan Prueba',
            rival: 'Otro Rival',
            alVer: (_) {},
          ),
        ),
      ));
      for (int i = 0; i < 4; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await tester.pump();
      }
      // Las bregas largas, en dos filas: se ven los cambios de postura.
      final int veces = caso.sucesos.length > 3 ? 2 : 1;
      final int paso = (total - 500) ~/ (_momentos * veces);
      for (int f = 0; f < veces; f++) {
        final List<ui.Image> fila = [];
        for (int i = 0; i < _momentos; i++) {
          await tester.pump(Duration(milliseconds: paso));
          await tester.runAsync(() async {
            final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            fila.add(await ro.toImage(pixelRatio: 1));
            if ((caso.nombre == 'guardia a lateral' && i == 14) || (caso.nombre == 'derribo y brega' && i == 6) || (caso.nombre == 'raspado' && i == 7)) {
              final ui.Image gr = await ro.toImage(pixelRatio: 5);
              final d = await gr.toByteData(format: ui.ImageByteFormat.png);
              Directory('build/capturas/tiras').createSync(recursive: true);
              File('build/capturas/tiras/grande_${caso.nombre.replaceAll(' ', '_')}.png').writeAsBytesSync(d!.buffer.asUint8List());
            }
          });
        }
        filas.add(fila);
        rotulos.add('${caso.nombre} $f paso $paso');
      }
    }
    await tester.runAsync(() async {
      const Rect franja = Rect.fromLTWH(0, 60, 330, 190);
      for (int hoja = 0; hoja * 5 < filas.length; hoja++) {
        final ui.PictureRecorder rec = ui.PictureRecorder();
        final Canvas c = Canvas(rec);
        final int n = (filas.length - hoja * 5).clamp(0, 5);
        for (int f = 0; f < n; f++) {
          for (int i = 0; i < _momentos; i++) {
            c.drawImageRect(filas[hoja * 5 + f][i], franja, Rect.fromLTWH((i % 10) * 220.0, f * 254.0 + (i ~/ 10) * 127.0, 220, 127), Paint());
          }
          final TextPainter t = TextPainter(
            text: TextSpan(text: rotulos[hoja * 5 + f], style: const TextStyle(fontFamily: 'Roboto', fontSize: 13, color: Colors.white, backgroundColor: Colors.black)),
            textDirection: TextDirection.ltr,
          )..layout();
          t.paint(c, Offset(2, f * 254.0 + 2));
          c.drawRect(Rect.fromLTWH(0, f * 254.0 - 2, 2200, 3), Paint()..color = Colors.white);
        }
        final ui.Image im = await rec.endRecording().toImage(2200, 254 * n);
        final data = await im.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/capturas/tiras').createSync(recursive: true);
        File('build/capturas/tiras/suelo$hoja.png').writeAsBytesSync(data!.buffer.asUint8List());
      }
    });
  }, timeout: const Timeout(Duration(minutes: 20)));
}
