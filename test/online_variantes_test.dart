// Cada golpe, derribo y posición de la jaula online, dibujado. Comprueba que
// ninguno rompe el dibujo y, con CAPTURAS=1, guarda una imagen de cada uno.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/online/dibujo/escena.dart' show AsaltoEnJaula;
import 'package:mma_manager/online/guion_pelea.dart';
import 'package:mma_manager/online/pelea_online.dart';

final GlobalKey _marco = GlobalKey();

/// Una acción: nombre, qué, dónde, si entra, posición y en qué punto mirarla.
typedef _Caso = (String, Accion, Zona, bool, FightState, double);

const _de = FightState.standing, _cl = FightState.clinch;
const _gu = FightState.groundGuard, _la = FightState.groundSideControl;
const _mo = FightState.groundMount, _es = FightState.groundBack;

final List<_Caso> _golpes = [
  for (final (n, a, z, veces, p) in const [
    ('jab', Accion.jab, Zona.cabeza, 5, _de),
    ('directo', Accion.directo, Zona.cabeza, 6, _de),
    ('gancho', Accion.gancho, Zona.cabeza, 6, _de),
    ('upper', Accion.uppercut, Zona.cabeza, 4, _de),
    ('codo', Accion.codo, Zona.cabeza, 4, _cl),
    ('baja', Accion.patadaBaja, Zona.piernas, 5, _de),
    ('cuerpo', Accion.patadaCuerpo, Zona.cuerpo, 6, _de),
    ('alta', Accion.patadaAlta, Zona.cabeza, 6, _de),
    ('rodilla', Accion.rodilla, Zona.cabeza, 4, _de),
  ])
    for (int i = 0; i < veces; i++) ('${n}_$i', a, z, true, p, 0.55),
  for (int i = 0; i < 9; i++) ('fallo_$i', Accion.directo, Zona.cabeza, false, _de, 0.68),
];

final List<_Caso> _suelo = [
  // El clinch, para ver los brazos por detrás y la reja.
  for (int i = 0; i < 3; i++) ...[
    ('clinch_$i', Accion.clinch, Zona.cabeza, true, _cl, 0.99),
    ('clinch_${i}_rodilla', Accion.rodilla, Zona.cuerpo, true, _cl, 0.2),
    ('separa_$i', Accion.separacion, Zona.cabeza, true, _de, 0.99),
  ],
  for (int i = 0; i < 7; i++) ('derribo_$i', Accion.derribo, Zona.cabeza, true, _gu, 0.45),
  for (final (n, p) in const [('guardia', _gu), ('lateral', _la), ('montada', _mo), ('espalda', _es)])
    for (int i = 0; i < 3; i++) ...[
      ('${n}_${i}_pase', Accion.pase, Zona.cabeza, true, p, 0.99),
      ('${n}_${i}_golpe', Accion.golpeEnElSuelo, Zona.cabeza, true, p, 0.55),
      ('${n}_${i}_sale', Accion.pase, Zona.cabeza, true, p == _gu ? _la : _gu, 0.99),
    ],
  for (int i = 0; i < 6; i++) ('llave_$i', Accion.intentoDeSumision, Zona.cabeza, true, _mo, 0.45),
  for (int i = 0; i < 3; i++) ('parada_$i', Accion.derriboParado, Zona.cabeza, false, _de, 0.62),
  for (int i = 0; i < 3; i++) ('caida_$i', Accion.caida, Zona.cabeza, true, _de, 0.5),
];

void main() {
  for (final (grupo, lista) in [('golpes', _golpes), ('suelo', _suelo)]) {
    testWidgets('las variantes de la jaula: $grupo', (tester) async => _probar(tester, lista));
  }
}

Future<void> _probar(WidgetTester tester, List<_Caso> lista) async {
    tester.view
      ..physicalSize = const Size(720, 1480)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    // Una acción cada 1,6 s: (nombre, quién, acción, zona, entra, posición, en qué punto mirar).
    const de = FightState.standing, cl = FightState.clinch;
    const gu = FightState.groundGuard, la = FightState.groundSideControl;
    const mo = FightState.groundMount, es = FightState.groundBack;
    final List<Suceso> guion = [];
    final List<(String, int)> momentos = [('choque', 380)];
    int libre = 1000;
    for (int i = 0; i < lista.length; i++) {
      final (nombre, accion, zona, entra, pos, punto) = lista[i];
      final int ms = libre + 40;
      guion.add(Suceso(1, ms, 0, accion, zona: zona, acierta: entra, posicion: pos));
      momentos.add((nombre, ms + (accion.ms * punto).round()));
      libre = ms + accion.ms + 60;
    }
    momentos.sort((a, b) => a.$2.compareTo(b.$2));

    // Las barras salen de lo peleado: un minuto con todo lleno.
    const Barras llena = (cabeza: 1, cuerpo: 1, piernas: 1, aire: 1);
    const Fotograma minuto = (
      asalto: 1,
      minuto: 1,
      antes: [llena, llena],
      despues: [llena, llena],
      golpes: [0, 0],
      fallados: [0, 0],
      zonas: [[0, 0, 0], [0, 0, 0]],
      intentosDeDerribo: [0, 0],
      derribos: [0, 0],
      sumisiones: [0, 0],
      caidas: [0, 0],
      posicion: FightState.standing,
      mandaA: true,
    );

    await tester.pumpWidget(MaterialApp(
      home: RepaintBoundary(
        key: _marco,
        child: AsaltoEnJaula(
          resultado: ResultadoOnline([minuto], false, null, '', 1),
          guion: guion,
          asalto: 1,
          yo: 'Uno',
          rival: 'Otro',
          soyB: false,
          alAcabar: () {},
        ),
      ),
    ));
    for (int i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    // El reloj arranca en el primer fotograma que se le da.
    await tester.pump(const Duration(milliseconds: 1));
    int ahora = 0;
    final dynamic jaula = tester.state(find.byType(AsaltoEnJaula));
    for (final (nombre, ms) in momentos) {
      final int cuando = max(ahora, jaula.msDeVerdad(ms) as int);
      await tester.pump(Duration(milliseconds: cuando - ahora));
      ahora = cuando;
      expect(tester.takeException(), isNull, reason: nombre);
      if (Platform.environment['CAPTURAS'] != '1') continue;
      await tester.runAsync(() async {
        final RenderRepaintBoundary b = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final ui.Image img = await b.toImage();
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        Directory('test/online_capturas').createSync();
        File('test/online_capturas/v_$nombre.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
    await tester.pumpWidget(const SizedBox());
}
