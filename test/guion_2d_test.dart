// Láminas de los movimientos en 2D: cada fila, un movimiento en doce momentos.
// Solo con LAMINAS=1 (.github/workflows/laminas.yml); sin él no hace nada.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/deportes_banco.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart' show Deporte;
import 'package:mma_manager/fight_engine.dart' show FightState;
import 'package:mma_manager/firma.dart' show ArmaDeFinal;
import 'package:mma_manager/recintos.dart';

final GlobalKey _marco = GlobalKey();
const int _momentos = 12;
const Size _cuadro = Size(330, 250);

typedef _Caso = ({String nombre, Deporte? deporte, FightState empieza, int arriba, List<Suceso> sucesos, int asalto});

_Caso _c(String nombre, List<(int, Accion)> que,
    {Deporte? d, FightState empieza = FightState.standing, FightState? acaba, int? variante, bool acierta = true, Zona zona = Zona.cabeza}) {
  int ms = 0;
  final List<Suceso> l = [];
  for (final (q, a) in que) {
    l.add(Suceso(ms, q, a, posicion: acaba ?? empieza, variante: variante, acierta: acierta, zona: zona));
    ms += a.ms + 40;
  }
  return (nombre: nombre, deporte: d, empieza: empieza, arriba: 0, sucesos: l, asalto: 1);
}

/// El deporte en cuyo relato sale el gesto, para pintar su ropa y su tapiz.
Deporte _deporteDe(Gesto g) {
  for (final (String t, String trozo, Gesto x) in kGestos) {
    if (x != g) continue;
    for (final MapEntry(key: clave, value: frases) in kBancoDeportes.entries) {
      final int raya = clave.indexOf('|');
      final String de = clave.substring(raya + 1);
      if (raya > 0 && (t.isEmpty || de == t || de == 'ver.$t') && frases.any((f) => f.contains(trozo))) {
        return Deporte.de(clave.substring(0, raya)) ?? Deporte.jiujitsu;
      }
    }
  }
  return Deporte.jiujitsu;
}

/// Un movimiento propio de una frase, desde donde empieza.
_Caso _g(Gesto g, Deporte d) {
  final FightState empieza = !g.enSuelo
      ? FightState.standing
      : g.accion == Accion.pase
          ? FightState.groundGuard
          : g.accion == Accion.raspado
              ? (g == Gesto.cambiaLaCadera || g == Gesto.saleBajoElBrazo ? FightState.groundBack : FightState.groundGuard)
              : g.en ?? (g.accion == Accion.separacion ? FightState.groundGuard : FightState.groundBack);
  final int arriba = g.desdeAbajo ? 1 : 0;
  final List<Suceso> l = [
    Suceso(0, 0, g.accion, zona: g.zona, posicion: g.en ?? (g.enSuelo ? FightState.groundGuard : FightState.standing), gesto: g),
    if (g.acaba) Suceso(g.ms + 40, 0, Accion.finDeLaPelea, gesto: g),
  ];
  return (nombre: g.name, deporte: d, empieza: empieza, arriba: arriba, sucesos: l, asalto: 1);
}

/// Cada manera de dar cada golpe de pie: se turnan, así que cada fila empieza
/// por una (`asalto` es por cuál).
final List<_Caso> _maneras = [
  for (final (String n, Accion a, int cuantas, Zona zona) in const [
    ('jab', Accion.jab, 6, Zona.cabeza),
    ('directo', Accion.directo, 7, Zona.cabeza),
    ('gancho', Accion.gancho, 7, Zona.cabeza),
    ('gancho cuerpo', Accion.gancho, 7, Zona.cuerpo),
    ('uppercut', Accion.uppercut, 5, Zona.cabeza),
    ('codo', Accion.codo, 5, Zona.cabeza),
    ('rodilla', Accion.rodilla, 5, Zona.cuerpo),
    ('patada baja', Accion.patadaBaja, 6, Zona.piernas),
    ('patada cuerpo', Accion.patadaCuerpo, 8, Zona.cuerpo),
    ('patada alta', Accion.patadaAlta, 8, Zona.cabeza),
  ])
    for (int i = 0; i < cuantas; i++)
      () {
        final _Caso c = _c('$n $i', [(0, a)], d: Deporte.muayThai, zona: zona);
        return (nombre: c.nombre, deporte: c.deporte, empieza: c.empieza, arriba: 0, sucesos: c.sucesos, asalto: i + 1);
      }(),
];

/// El final de una pelea tal como lo arma el guion, sin lo de antes.
_Caso _fin(String nombre, String metodo, {ArmaDeFinal? arma, FightState estado = FightState.standing}) {
  final List<Suceso> guion = guionDelMinuto(
          n: 1,
          antes: CuentasDePelea(minuto: 2, estado: estado),
          despues: CuentasDePelea(estado: estado, minuto: 3),
          fin: FinDeLaPelea2D.del(metodo, true, arma),
          semilla: 3)
      .sucesos;
  int ms = 0;
  final List<Suceso> l = [];
  for (final s in guion) {
    l.add(Suceso(ms, s.quien, s.accion,
        zona: s.zona, acierta: s.acierta, posicion: s.posicion, variante: s.variante, ritmo: s.ritmo));
    ms += s.dura + 80;
  }
  return (nombre: nombre, deporte: null, empieza: estado, arriba: 0, sucesos: l, asalto: 1);
}

final Map<String, List<_Caso>> _laminas = {
  'finales_1': [
    _fin('ko de pie', 'KO', arma: ArmaDeFinal.cruzado),
    _fin('ko patada', 'KO', arma: ArmaDeFinal.patadaAlta),
    _fin('ko en el suelo', 'KO', arma: ArmaDeFinal.gnp, estado: FightState.groundMount),
    _fin('tko de pie', 'TKO', arma: ArmaDeFinal.gancho),
    _fin('tko montada', 'TKO', arma: ArmaDeFinal.gnp, estado: FightState.groundMount),
    _fin('tko lateral', 'TKO', arma: ArmaDeFinal.codo, estado: FightState.groundSideControl),
    _fin('tko espalda', 'TKO', arma: ArmaDeFinal.gnp, estado: FightState.groundBack),
  ],
  'finales_2': [
    _fin('mataleon', 'SUB', arma: ArmaDeFinal.mataleon, estado: FightState.groundBack),
    _fin('triangulo', 'SUB', arma: ArmaDeFinal.triangulo, estado: FightState.groundGuard),
    _fin('armbar', 'SUB', arma: ArmaDeFinal.armbar, estado: FightState.groundSideControl),
    _fin('guillotina', 'SUB', arma: ArmaDeFinal.guillotina, estado: FightState.clinch),
    _fin('kimura', 'SUB', arma: ArmaDeFinal.kimura, estado: FightState.groundSideControl),
  ],
  'finales_3': [
    _fin('pierna', 'TKO (Lesión)'),
    _fin('corte', 'TKO (Cortes)'),
    _fin('toalla en el suelo', 'TKO (Toalla)', estado: FightState.groundMount),
    _fin('descalificado', 'DQ'),
  ],
  'levantadas': [
    _c('de guardia', [(0, Accion.levantarse)], empieza: FightState.groundGuard),
    _c('el de abajo', [(1, Accion.levantarse)], empieza: FightState.groundGuard),
    _c('de lateral', [(1, Accion.levantarse)], empieza: FightState.groundSideControl),
    _c('de montada', [(1, Accion.levantarse)], empieza: FightState.groundMount),
    _c('de la espalda', [(1, Accion.levantarse)], empieza: FightState.groundBack),
    _c('el arbitro', [(1, Accion.levantarse)], empieza: FightState.groundGuard, variante: 9),
    _c('caida', [(0, Accion.caida)]),
    _c('caida y encima', [(0, Accion.caida)], variante: 8, acaba: FightState.groundGuard),
    _c('caida otra', [(0, Accion.caida), (0, Accion.caida)]),
    _c('derribo y arriba', [(0, Accion.derribo), (1, Accion.levantarse)], acaba: FightState.groundGuard),
  ],
  for (int i = 0; i * 7 < _maneras.length; i++)
    'maneras_${(i + 1).toString().padLeft(2, '0')}': _maneras.sublist(i * 7, i * 7 + 7 > _maneras.length ? _maneras.length : i * 7 + 7),
  for (int i = 0; i * 7 < Gesto.values.length; i++)
    'gestos_${(i + 1).toString().padLeft(2, '0')}': [
      for (final g in Gesto.values.skip(i * 7).take(7)) _g(g, _deporteDe(g)),
    ],
  'derribos_1': [
    for (int v = 0; v <= 6; v++) _c('derribo $v', [(0, Accion.derribo)], variante: v, acaba: FightState.groundGuard),
  ],
  'derribos_2': [
    for (final v in [7, 8, 10, 11, 12, 13]) _c('derribo $v', [(0, Accion.derribo)], d: Deporte.judo, variante: v, acaba: FightState.groundSideControl),
    _c('al suelo', [(0, Accion.alSuelo)], acaba: FightState.groundGuard),
  ],
  'parados_y_suelo': [
    for (int k = 0; k < 1; k++) _c('derribo parado x3', [(0, Accion.derriboParado), (0, Accion.derriboParado), (0, Accion.derriboParado)]),
    _c('pase', [(0, Accion.pase)], empieza: FightState.groundGuard, acaba: FightState.groundSideControl),
    _c('pase a montada', [(0, Accion.pase)], empieza: FightState.groundSideControl, acaba: FightState.groundMount),
    _c('raspado', [(1, Accion.raspado)], empieza: FightState.groundGuard),
    _c('inversion', [(1, Accion.raspado)], empieza: FightState.groundBack, variante: 1, acaba: FightState.groundBack),
    _c('escapada', [(1, Accion.raspado)], empieza: FightState.groundBack, variante: 2),
    _c('tiron a guardia', [(1, Accion.raspado)], d: Deporte.jiujitsu, variante: 3),
    _c('levantarse x2', [(0, Accion.levantarse), (0, Accion.alSuelo), (0, Accion.levantarse)], empieza: FightState.groundGuard),
  ],
  'golpes_en_el_suelo': [
    for (final (n, p) in [
      ('guardia', FightState.groundGuard),
      ('lateral', FightState.groundSideControl),
      ('montada', FightState.groundMount),
      ('espalda', FightState.groundBack),
    ]) ...[
      _c('$n arriba', [(0, Accion.golpeEnElSuelo), (0, Accion.golpeEnElSuelo), (0, Accion.golpeEnElSuelo)], empieza: p),
      _c('$n abajo', [(1, Accion.golpeEnElSuelo), (0, Accion.golpeEnElSuelo)], empieza: p),
    ],
  ],
  'llaves': [
    for (final v in [0, 1, 2, 3, 4, 6, 7, 9])
      _c('llave $v', [(0, Accion.intentoDeSumision)], empieza: FightState.groundGuard, variante: v),
  ],
  'limpios': [
    for (final (n, a) in [
      ('jab', Accion.jab),
      ('directo', Accion.directo),
      ('gancho', Accion.gancho),
      ('uppercut', Accion.uppercut),
      ('codo', Accion.codo),
    ])
      _c(n, [(0, a)]),
    _c('gancho al cuerpo', [(0, Accion.gancho)], zona: Zona.cuerpo),
    _c('combinacion', [(0, Accion.jab), (0, Accion.directo), (0, Accion.gancho)]),
  ],
  'clinch': [
    _c('entrar', [(0, Accion.clinch)], acaba: FightState.clinch),
    _c('rodillas', [(0, Accion.rodilla), (0, Accion.rodilla)], empieza: FightState.clinch, zona: Zona.cuerpo),
    _c('dentro', [(1, Accion.uppercut), (0, Accion.codo), (1, Accion.rodilla)], empieza: FightState.clinch),
    _c('falla', [(0, Accion.gancho), (1, Accion.codo)], empieza: FightState.clinch, acierta: false),
    _c('salir', [(0, Accion.separacion)], empieza: FightState.clinch, acaba: FightState.standing),
  ],
  'defensa_del_derribo': [
    _c('abre las piernas', [(0, Accion.derriboParado)]),
    _c('rodilla', [(0, Accion.derriboParado)], variante: 1),
    _c('aguanta de pie', [(0, Accion.derriboParado), (0, Accion.derriboParado)]),
  ],
  'de_pie': [
    _c('jab directo gancho', [(0, Accion.jab), (0, Accion.directo), (0, Accion.gancho)]),
    _c('intercambio', [(0, Accion.jab), (1, Accion.directo), (0, Accion.gancho), (1, Accion.uppercut)]),
    _c('patadas', [(0, Accion.patadaBaja), (1, Accion.patadaCuerpo), (0, Accion.patadaAlta)], zona: Zona.cuerpo),
    _c('clinch y rodillas', [(0, Accion.clinch), (0, Accion.rodilla), (1, Accion.codo), (0, Accion.separacion)], acaba: FightState.clinch),
    _c('caida', [(0, Accion.caida)]),
  ],
};

Future<void> _fuente() async {
  final l = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync())));
  await l.load();
  final o = FontLoader('Oswald')
    ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Oswald-Bold.ttf').readAsBytesSync())));
  await o.load();
}

void main() {
  final bool hacer = Platform.environment['LAMINAS'] == '1';

  // Cada escenario entero, de pie y en el suelo (calle, pabellón, pista,
  // jaula de diez y gran gala), con la cámara como sale en la pelea.
  testWidgets('los escenarios', skip: !hacer, (tester) async {
    final String solo = Platform.environment['SOLO'] ?? '';
    if (solo.isNotEmpty && !solo.split(',').contains('recintos')) return;
    await tester.runAsync(_fuente);
    tester.view
      ..physicalSize = _cuadro * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final List<(String, Deporte?, Recinto)> sitios = [
      ('calle', null, Recinto.calle),
      ('afl', null, Recinto.de('AFL', 8, 'AFL')),
      ('media', null, Recinto.de('KSV', 68, 'KSV')),
      ('pfc', null, Recinto.de('PFC', 88, 'PFC')),
      ('ufa', null, Recinto.de('UFA', 100, 'UFA')),
      ('ring modesto', Deporte.boxeo, const Recinto(TipoDeArena.pabellon, 'GUANTES DE BARRIO')),
      ('ring grande', Deporte.boxeo, const Recinto(TipoDeArena.arena, 'MUNDIAL')),
      ('tapiz modesto', Deporte.judo, const Recinto(TipoDeArena.pabellon, 'NACIONAL')),
    ];
    final List<List<ui.Image>> filas = [];
    for (final (String nombre, Deporte? d, Recinto sitio) in sitios) {
      final List<ui.Image> fila = [];
      for (final (FightState postura, Accion que) in [
        (FightState.standing, Accion.jab),
        (FightState.groundGuard, Accion.golpeEnElSuelo),
      ]) {
        await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _marco,
            child: Combate2D(
              key: ValueKey('$nombre $postura'),
              deporte: d,
              recinto: sitio,
              tramo: Tramo(1, [Suceso(250, 0, que, posicion: postura)], posicion: postura),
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
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: nombre);
        await tester.runAsync(() async {
          final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          fila.add(await ro.toImage(pixelRatio: 2));
        });
      }
      filas.add(fila);
    }
    await tester.runAsync(() async {
      final double w = _cuadro.width * 2, h = _cuadro.height * 2;
      final ui.PictureRecorder rec = ui.PictureRecorder();
      final Canvas c = Canvas(rec);
      for (int f = 0; f < filas.length; f++) {
        // Dos escenarios por fila de la hoja.
        for (int i = 0; i < 2; i++) {
          final Offset o = Offset((f % 2) * 2 * w + i * w, (f ~/ 2) * h);
          c.drawImage(filas[f][i], o, Paint());
        }
        TextPainter(
          text: TextSpan(
              text: sitios[f].$1,
              style: const TextStyle(fontFamily: 'Roboto', fontSize: 26, color: Colors.white, backgroundColor: Colors.black)),
          textDirection: TextDirection.ltr,
        )
          ..layout()
          ..paint(c, Offset((f % 2) * 2 * w + 8, (f ~/ 2) * h + 8));
        c.drawRect(Rect.fromLTWH((f % 2) * 2 * w, (f ~/ 2) * h, 2 * w, h), Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4);
      }
      final ui.Image hoja = await rec.endRecording().toImage((4 * w).round(), ((filas.length + 1) ~/ 2 * h).round());
      final data = await hoja.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/laminas').createSync(recursive: true);
      File('build/laminas/recintos.png').writeAsBytesSync(data!.buffer.asUint8List());
      hoja.dispose();
      for (final fila in filas) {
        for (final im in fila) {
          im.dispose();
        }
      }
    });
  }, timeout: const Timeout(Duration(minutes: 10)));

  // El cronómetro: cuánto cuesta preparar un minuto entero y cada fotograma
  // (lo que tarda en la máquina de las pruebas; sirve para comparar antes y
  // después de tocar el dibujo).
  testWidgets('la fluidez', skip: !hacer, (tester) async {
    await tester.runAsync(_fuente);
    tester.view
      ..physicalSize = const Size(780, 720)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    const List<(int, Accion, FightState)> minuto = [
      (0, Accion.jab, FightState.standing),
      (0, Accion.directo, FightState.standing),
      (1, Accion.patadaBaja, FightState.standing),
      (0, Accion.gancho, FightState.standing),
      (1, Accion.patadaAlta, FightState.standing),
      (0, Accion.clinch, FightState.clinch),
      (0, Accion.rodilla, FightState.clinch),
      (1, Accion.separacion, FightState.clinch),
      (0, Accion.derribo, FightState.groundGuard),
      (0, Accion.golpeEnElSuelo, FightState.groundGuard),
      (0, Accion.pase, FightState.groundSideControl),
      (0, Accion.intentoDeSumision, FightState.groundSideControl),
      (1, Accion.levantarse, FightState.standing),
      (1, Accion.directo, FightState.standing),
      (0, Accion.uppercut, FightState.standing),
    ];
    int ms = 250;
    final List<Suceso> l = [];
    for (final (q, a, p) in minuto) {
      l.add(Suceso(ms, q, a, posicion: p));
      ms += a.ms + 160;
    }
    final Stopwatch reloj = Stopwatch();
    for (int vuelta = 1; vuelta <= 3; vuelta++) {
      reloj
        ..reset()
        ..start();
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: _marco,
          child: Combate2D(key: ValueKey('fluidez $vuelta'), deporte: null, tramo: Tramo(1, l), yo: 'Juan Prueba', rival: 'Otro Rival', alVer: (_) {},
              cansancio: const [0.3, 0.9], sangra: const [false, true]),
        ),
      ));
      final int preparar = reloj.elapsedMicroseconds;
      final List<int> dibujar = [], rasterizar = [];
      for (int i = 0; i * 17 < ms + 500; i++) {
        reloj
          ..reset()
          ..start();
        await tester.pump(const Duration(milliseconds: 17));
        dibujar.add(reloj.elapsedMicroseconds);
        if (i % 25 == 0 && i > 0) {
          await tester.runAsync(() async {
            final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            reloj
              ..reset()
              ..start();
            final ui.Image im = await ro.toImage(pixelRatio: 2);
            await im.toByteData();
            rasterizar.add(reloj.elapsedMicroseconds);
            im.dispose();
          });
        }
      }
      expect(tester.takeException(), isNull);
      String cifras(List<int> x) {
        final List<int> o = [...x]..sort();
        return 'mediana ${o[o.length ~/ 2] / 1000} ms, p95 ${o[o.length * 95 ~/ 100] / 1000} ms, peor ${o.last / 1000} ms';
      }

      final List<int> lentos = List.generate(dibujar.length, (i) => i)..sort((a, b) => dibujar[b].compareTo(dibujar[a]));
      // ignore: avoid_print
      print('FLUIDEZ vuelta $vuelta lentos (fotograma: ms): ${[for (final i in lentos.take(6)) '$i: ${dibujar[i] / 1000}'].join(', ')}');
      // ignore: avoid_print
      print('FLUIDEZ vuelta $vuelta: preparar ${preparar / 1000} ms; dibujar ${cifras(dibujar)}; rasterizar ${cifras(rasterizar)}');
    }
  }, timeout: const Timeout(Duration(minutes: 10)));

  // Cómo se le va notando: un minuto de castigo, visto de cerca al principio y
  // según va entrando.
  testWidgets('el castigo', skip: !hacer, (tester) async {
    await tester.runAsync(_fuente);
    tester.view
      ..physicalSize = _cuadro * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    int ms = 250;
    final List<Suceso> l = [];
    for (int i = 0; i < 26; i++) {
      final Accion a = const [Accion.jab, Accion.directo, Accion.gancho, Accion.patadaCuerpo, Accion.patadaBaja, Accion.uppercut][i % 6];
      l.add(Suceso(ms, 0, a, zona: i % 9 == 4 ? Zona.cuerpo : Zona.cabeza));
      ms += a.ms + 90;
    }
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(
        key: _marco,
        child: Combate2D(
            deporte: null, tramo: Tramo(1, l), yo: 'Juan Prueba', rival: 'Otro Rival', alVer: (_) {},
            cansancio: const [0.1, 1], sangra: const [false, true]),
      ),
    ));
    for (int i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump();
    }
    final List<ui.Image> fotos = [];
    int va = 0;
    // Dos tiras seguidas, cada 25 ms, por donde pasan un gancho y un directo.
    final List<ui.Image> tira = [];
    for (final int desde in [l[3].ms + 190, l[7].ms + 130]) {
      while (va < desde) {
        await tester.pump(const Duration(milliseconds: 25));
        va += 25;
      }
      for (int i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 25));
        va += 25;
        await tester.runAsync(() async {
          final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          tira.add(await ro.toImage(pixelRatio: 1));
        });
      }
    }
    await tester.runAsync(() async {
      final ui.PictureRecorder rec = ui.PictureRecorder();
      final Canvas c = Canvas(rec);
      for (int i = 0; i < tira.length; i++) {
        c.drawImage(tira[i], Offset((i % 4) * 330.0, (i ~/ 4) * 250.0), Paint());
      }
      final ui.Image hoja = await rec.endRecording().toImage(1320, 1000);
      final data = await hoja.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/laminas').createSync(recursive: true);
      File('build/laminas/estelas.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
    for (final int hasta in [500, ms ~/ 3, ms * 2 ~/ 3, ms - 250, ms + 700, ms + 1400]) {
      while (va < hasta) {
        await tester.pump(const Duration(milliseconds: 20));
        va += 20;
      }
      await tester.runAsync(() async {
        final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        fotos.add(await ro.toImage(pixelRatio: 2));
      });
    }
    expect(tester.takeException(), isNull);
    await tester.runAsync(() async {
      final ui.PictureRecorder rec = ui.PictureRecorder();
      final Canvas c = Canvas(rec);
      for (int i = 0; i < fotos.length; i++) {
        c.drawImage(fotos[i], Offset((i % 2) * 660.0, (i ~/ 2) * 500.0), Paint());
      }
      final ui.Image hoja = await rec.endRecording().toImage(1320, 1500);
      final data = await hoja.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/laminas').createSync(recursive: true);
      File('build/laminas/castigo.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });

  testWidgets('las láminas', skip: !hacer, (tester) async {
    await tester.runAsync(_fuente);
    tester.view
      ..physicalSize = _cuadro * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final String solo = Platform.environment['SOLO'] ?? '';
    for (final MapEntry(key: lamina, value: casos) in _laminas.entries) {
      if (solo.isNotEmpty && !solo.split(',').contains(lamina)) continue;
      final List<List<ui.Image>> filas = [];
      for (final caso in casos) {
        int total = 750;
        for (final s in caso.sucesos) {
          total = total > s.fin + 750 ? total : s.fin + 750;
        }
        final List<Suceso> l = [
          for (final s in caso.sucesos)
            Suceso(s.ms + 250, s.quien, s.accion,
                zona: s.zona, acierta: s.acierta, posicion: s.posicion, variante: s.variante, gesto: s.gesto),
        ];
        await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _marco,
            child: Combate2D(
              key: ValueKey('$lamina ${caso.nombre}'),
              deporte: caso.deporte,
              tramo: Tramo(1, l, posicion: caso.empieza, arriba: caso.arriba),
              empiezaPor: caso.asalto - 1,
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
        final List<ui.Image> fila = [];
        final int momentos = lamina.startsWith('finales') || lamina == 'levantadas' ? 24 : _momentos;
        for (int i = 0; i < momentos; i++) {
          await tester.pump(Duration(milliseconds: (total - 500) ~/ momentos));
          expect(tester.takeException(), isNull, reason: '${caso.nombre} $i');
          await tester.runAsync(() async {
            final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            fila.add(await ro.toImage(pixelRatio: 1));
          });
        }
        filas.add(fila);
      }
      await tester.runAsync(() async {
        final ui.PictureRecorder rec = ui.PictureRecorder();
        final Canvas c = Canvas(rec);
        // Recorte: la franja en la que se pelea.
        const Rect franja = Rect.fromLTWH(0, 0, 330, 250);
        for (int f = 0; f < filas.length; f++) {
          for (int i = 0; i < filas[f].length; i++) {
            c.drawImageRect(filas[f][i], franja, Rect.fromLTWH(i * 264.0, f * 200.0, 264, 200), Paint());
          }
          final TextPainter t = TextPainter(
            text: TextSpan(
                text: casos[f].nombre,
                style: const TextStyle(fontFamily: 'Roboto', fontSize: 15, color: Colors.white, backgroundColor: Colors.black)),
            textDirection: TextDirection.ltr,
          )..layout();
          t.paint(c, Offset(4, f * 200.0 + 3));
          c.drawRect(Rect.fromLTWH(0, f * 200.0 - 1, 264.0 * filas[f].length, 2), Paint()..color = Colors.white);
        }
        final ui.Image hoja = await rec.endRecording().toImage(264 * filas.first.length, 200 * filas.length);
        final data = await hoja.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/laminas').createSync(recursive: true);
        File('build/laminas/$lamina.png').writeAsBytesSync(data!.buffer.asUint8List());
        hoja.dispose();
        for (final fila in filas) {
          for (final im in fila) {
            im.dispose();
          }
        }
      });
    }
  }, timeout: const Timeout(Duration(minutes: 30)));
}
