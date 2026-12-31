// Solo para mirar: cada escena en seis momentos, en una tira.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/cinematicas.dart';
import 'package:mma_manager/disciplinas.dart' show Deporte;
import 'package:mma_manager/portadas.dart';
import 'package:mma_manager/widgets/cinematica_ui.dart';
import 'package:mma_manager/widgets/portada_ui.dart';

final GlobalKey _marco = GlobalKey();
const Size _cuadro = Size(390, 800);

void main() {
  const Map<TipoDeCine, double> dura = {
    TipoDeCine.salida: 4.8, TipoDeCine.campeon: 5.6, TipoDeCine.interino: 5.6, TipoDeCine.retenido: 4.6,
    TipoDeCine.oro: 5.0, TipoDeCine.debut: 4.4, TipoDeCine.fichaje: 4.4, TipoDeCine.retirada: 5.4,
    TipoDeCine.gimnasio: 4.6, TipoDeCine.boda: 4.6, TipoDeCine.hijo: 4.6, TipoDeCine.portada: 1.6,
  };
  const Map<TipoDeCine, double> nuevas = {
    TipoDeCine.salida: 6.8, TipoDeCine.campeon: 6.0, TipoDeCine.interino: 6.0, TipoDeCine.doble: 6.4,
    TipoDeCine.retenido: 4.8, TipoDeCine.oro: 5.4, TipoDeCine.debut: 4.4, TipoDeCine.fichaje: 4.4,
    TipoDeCine.retirada: 5.6, TipoDeCine.regreso: 5.2, TipoDeCine.gimnasio: 4.8, TipoDeCine.pupilo: 5.4,
    TipoDeCine.heredero: 5.0, TipoDeCine.rico: 5.0, TipoDeCine.boda: 4.6, TipoDeCine.hijo: 4.6, TipoDeCine.portada: 2.2,
    TipoDeCine.salon: 5.4,
  };
  final List<(String, Cine)> casos = [
    ('salida', const Cine(tipo: TipoDeCine.salida, nombre: 'Juan Prueba', apodo: 'El Toro', rival: 'Marco Ríos', apodoRival: 'La Pantera', recordRival: '18-3-0', detalle: 'UFA 312  ·  Pelea por el título, a 5 asaltos', record: '14-1-0', porTitulo: true)),
    ('campeon_boxeo', const Cine(tipo: TipoDeCine.campeon, nombre: 'Juan Prueba', detalle: 'Campeón del mundo', siglas: 'WBC', org: 'WBC', peso: 'Wélter', deporte: Deporte.boxeo)),
    ('oro_karate', const Cine(tipo: TipoDeCine.oro, nombre: 'Juan Prueba', detalle: 'Oro: Europeo de kárate', deporte: Deporte.karate)),
    ('salida_boxeo', const Cine(tipo: TipoDeCine.salida, nombre: 'Juan Prueba', rival: 'Marco Ríos', detalle: 'Noche de boxeo', deporte: Deporte.boxeo)),
    ('campeon', const Cine(tipo: TipoDeCine.campeon, nombre: 'Juan Prueba', detalle: 'Campeón de UFA', record: '15-1-0', org: 'UFA', siglas: 'UFA', peso: 'Ligero')),
    ('retenido', const Cine(tipo: TipoDeCine.retenido, nombre: 'Juan Prueba', detalle: 'Defiende el cinturón de UFA', org: 'UFA', siglas: 'UFA', peso: 'Ligero')),
    ('oro', const Cine(tipo: TipoDeCine.oro, nombre: 'Juan Prueba', detalle: 'Oro: Europeo de judo', deporte: Deporte.judo)),
    ('debut', const Cine(tipo: TipoDeCine.debut, nombre: 'Juan Prueba', detalle: 'Victoria contra Marco Ríos en la AFL.')),
    ('retirada', const Cine(tipo: TipoDeCine.retirada, nombre: 'Juan Prueba', detalle: 'A los 38 años, con 30-4-0.')),
    ('gimnasio', const Cine(tipo: TipoDeCine.gimnasio, nombre: 'Juan Prueba', detalle: 'Puño de Triana')),
    ('boda', const Cine(tipo: TipoDeCine.boda, nombre: 'Juan Prueba', detalle: 'Te casas con Lucía')),
    ('hijo', const Cine(tipo: TipoDeCine.hijo, nombre: 'Juan Prueba', detalle: 'Nace tu primer hijo')),
    ('portada', const Cine(tipo: TipoDeCine.portada, nombre: 'Juan Prueba', portada: Portada(nombre: 'Juan Prueba', titular: '¡CAMPEÓN!', detalle: 'Campeón de UFA', ano: 2031, mes: 4, org: 'UFA', siglas: 'UFA', peso: 'Ligero'))),
    ('doble', const Cine(tipo: TipoDeCine.doble, nombre: 'Juan Prueba', detalle: 'Campeón de UFA', record: '18-1-0', org: 'UFA', siglas: 'UFA', peso: 'Wélter', antes: Portada(nombre: 'Juan Prueba', titular: '¡CAMPEÓN!', detalle: 'Campeón de UFA', ano: 2030, mes: 1, org: 'UFA', siglas: 'UFA', peso: 'Ligero'))),
    ('pupilo', const Cine(tipo: TipoDeCine.pupilo, nombre: 'Iván Cruz', junto: 'Juan Prueba', detalle: 'Campeón de UFA', org: 'UFA', siglas: 'UFA', peso: 'Ligero')),
    ('heredero', const Cine(tipo: TipoDeCine.heredero, nombre: 'Hugo Prueba', junto: 'Juan Prueba', detalle: 'Debuta en AFL con 0-0.')),
    ('rico', const Cine(tipo: TipoDeCine.rico, nombre: 'Juan Prueba')),
    ('regreso', const Cine(tipo: TipoDeCine.regreso, nombre: 'Juan Prueba', detalle: 'UFA')),
    ('salon', const Cine(tipo: TipoDeCine.salon, nombre: 'Juan Prueba', detalle: 'Salón de la Fama: Boxeo', deporte: Deporte.boxeo)),
  ];

  testWidgets('las escenas', (tester) async {
    await tester.runAsync(() async {
      for (final (String f, String a) in const [('Roboto', 'assets/fonts/Roboto-Bold.ttf'), ('Oswald', 'assets/fonts/Oswald-Bold.ttf')]) {
        final l = FontLoader(f)..addFont(Future.value(ByteData.sublistView(File(a).readAsBytesSync())));
        await l.load();
      }
    });
    tester.view
      ..physicalSize = _cuadro * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    for (final (String nombre, Cine c) in casos) {
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: RepaintBoundary(
            key: _marco,
            child: c.portada != null ? PortadaScreen(c.portada!, key: ValueKey(nombre)) : CinematicaScreen(c, key: ValueKey(nombre))),
      ));
      for (int i = 0; i < 40; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 16));
      final double d = c.tipo == TipoDeCine.salida && c.rival.isEmpty ? 4.8 : nuevas[c.tipo]!;
      final List<ui.Image> fila = [];
      final List<double> momentos = [0.1, 0.25, 0.38, 0.52, 0.72, 0.97];
      final Directory dir = Directory('build/video/$nombre')..createSync(recursive: true);
      final int cuadros = ((c.tipo == TipoDeCine.salida ? (c.rival.isEmpty ? 4.8 : d) : d + 1.2) * 30).floor() - 1;
      int m = 0;
      for (int f = 0; f < cuadros; f++) {
        await tester.pump(const Duration(microseconds: 33333));
        expect(tester.takeException(), isNull, reason: '$nombre $f');
        await tester.runAsync(() async {
          final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final ui.Image im = await ro.toImage(pixelRatio: 1.4);
          final data = await im.toByteData(format: ui.ImageByteFormat.png);
          File('${dir.path}/${f.toString().padLeft(5, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
          if (m < momentos.length && f / 30 >= d * momentos[m]) {
            fila.add(await ro.toImage(pixelRatio: 1));
            m++;
          }
          im.dispose();
        });
      }
      await tester.runAsync(() async {
        final double w = _cuadro.width, h = _cuadro.height;
        final ui.PictureRecorder rec = ui.PictureRecorder();
        final Canvas cv = Canvas(rec);
        for (int i = 0; i < fila.length; i++) {
          cv.drawImage(fila[i], Offset((i % 3) * (w + 6), (i ~/ 3) * (h + 6)), Paint());
        }
        final ui.Image hoja = await rec.endRecording().toImage((3 * w + 12).round(), (2 * h + 6).round());
        final data = await hoja.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/cine').createSync(recursive: true);
        File('build/cine/$nombre.png').writeAsBytesSync(data!.buffer.asUint8List());
        hoja.dispose();
        for (final im in fila) {
          im.dispose();
        }
      });
    }
  }, timeout: const Timeout(Duration(minutes: 30)));
}
