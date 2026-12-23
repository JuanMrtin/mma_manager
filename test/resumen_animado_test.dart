// El resumen animado de la pelea (lib/widgets/resumen_animado.dart): se pinta a
// 360 dp sin desbordar, avanza solo y tocando, y con "reducir movimiento" no
// anima. Con CAPTURAS=1 deja PNG en build/capturas/resumen/ para mirarlos.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/firma.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

final bool _capturas = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();

const List<MomentoClave> _momentos = [
  MomentoClave(1, 'Asalto tuyo de principio a fin: 34 golpes limpios contra 12.', 1, tipo: TipoDeMomento.paliza),
  MomentoClave(2, 'Te derriba 3 veces.', -1, tipo: TipoDeMomento.derribos),
  MomentoClave(2, 'Te atrapa en una sumisión; sales como puedes.', -1, tipo: TipoDeMomento.sumision),
  MomentoClave(3, 'Tumbas a Pereira.', 1, tipo: TipoDeMomento.caida),
  MomentoClave(3, 'KO en el asalto 3.', 1, tipo: TipoDeMomento.ko),
];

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
}

Future<void> _foto(WidgetTester t, String nombre) async {
  if (!_capturas) return;
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas/resumen').createSync(recursive: true);
    File('build/capturas/resumen/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _montar(WidgetTester t,
    {bool sinAnimar = false, List<MomentoClave> momentos = _momentos, bool empate = false, ArmaDeFinal? arma, bool soloPunos = false}) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    builder: (c, hijo) => RepaintBoundary(
      key: _marco,
      child: MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: sinAnimar), child: hijo!),
    ),
    home: ResumenAnimado(
        momentos: momentos, yo: 'Maximiliano Fernández', rival: 'Alex Pereira', empate: empate, arma: arma, soloPunos: soloPunos),
  ));
}

void main() {
  test('en el boxeo, los vídeos solo tienen puños: ni patadas, ni rodillas, ni codos', () {
    for (final tipo in TipoDeMomento.values) {
      for (final arma in [null, ...ArmaDeFinal.values]) {
        final Set<String> partes = ResumenAnimado.partesQuePegan(tipo, arma: arma, soloPunos: true);
        expect(partes.difference({'manoD', 'manoT'}), isEmpty, reason: '${tipo.name} con ${arma?.name}: $partes');
      }
    }
    // En MMA sí: la paliza lleva su patada.
    expect(ResumenAnimado.partesQuePegan(TipoDeMomento.paliza), contains('pieT'));
  });

  setUpAll(() async {
    // Estas pruebas son del dibujo (2D); el 3D tiene las suyas en
    // peleas_3d_test.dart.
    AppPrefs.peleas3d = false;
    await _fuentes();
  });

  testWidgets('avanza solo momento a momento y se pinta sin desbordar', (t) async {
    await _montar(t);
    expect(find.text('Asalto tuyo de principio a fin: 34 golpes limpios contra 12.'), findsOneWidget);
    for (int i = 0; i < _momentos.length; i++) {
      final TipoDeMomento tipo = _momentos[i].tipo;
      final int ms = ResumenAnimado.duracionDe(tipo).inMilliseconds;
      final int fuerte = (ms * ResumenAnimado.instanteFuerte(tipo)).round();
      // Unos fotogramas antes del fuerte, para ver también el movimiento.
      await t.pump(Duration(milliseconds: (fuerte * 0.55).round()));
      await _foto(t, 'momento_${i + 1}_${tipo.name}_a');
      await t.pump(Duration(milliseconds: fuerte - (fuerte * 0.55).round()));
      await _foto(t, 'momento_${i + 1}_${tipo.name}_b');
      await t.pump(Duration(milliseconds: ms - fuerte + 20));
      expect(t.takeException(), isNull);
    }
    expect(t.takeException(), isNull);
    expect(find.text('KO en el asalto 3.'), findsOneWidget, reason: 'llega al final');
    expect(find.text('CERRAR'), findsOneWidget);
  });

  // En los deportes de ring, con su ring: ni jaula ni guantillas.
  testWidgets('en el ring: boxeo, muay thai y lethwei', (t) async {
    addTearDown(() => ResumenAnimado.lugar = LugarDelVideo.jaula);
    for (final (d, m, arma) in [
      (Deporte.boxeo, const MomentoClave(1, 'Caída', 1, tipo: TipoDeMomento.caida), null),
      (Deporte.boxeo, const MomentoClave(2, 'Intercambio', -1, tipo: TipoDeMomento.paliza), null),
      (Deporte.muayThai, const MomentoClave(3, 'KO', 1, tipo: TipoDeMomento.ko), ArmaDeFinal.patadaAlta),
      (Deporte.muayThai, const MomentoClave(2, 'Patadas', 1, tipo: TipoDeMomento.patadas), null),
      (Deporte.lethwei, const MomentoClave(3, 'KO', -1, tipo: TipoDeMomento.ko), ArmaDeFinal.codo),
      (Deporte.sinGuantes, const MomentoClave(1, 'KO', 1, tipo: TipoDeMomento.ko), ArmaDeFinal.higado),
    ]) {
      ResumenAnimado.lugar = LugarDelVideo.de(d);
      final bool punos = !disciplina(d).ring!.patadas;
      await _montar(t, momentos: [m], arma: arma, soloPunos: punos);
      final int ms = ResumenAnimado.duracionDe(m.tipo, arma: arma, soloPunos: punos).inMilliseconds;
      await t.pump(Duration(milliseconds: (ms * ResumenAnimado.instanteFuerte(m.tipo, arma: arma, soloPunos: punos)).round()));
      await _foto(t, 'ring_${d.name}_${m.tipo.name}');
      await t.pump(Duration(milliseconds: ms));
      expect(t.takeException(), isNull, reason: d.name);
      await t.pumpWidget(const SizedBox());
    }
  });

  // En un móvil que no llega a pintar el vídeo a 60, va a 30 fijos: un
  // fotograma cada dos refrescos, y en medio no se pide ninguno.
  testWidgets('a medio ritmo avanza igual y no pide fotogramas en medio', (t) async {
    ResumenAnimado.aMedioRitmo = true;
    addTearDown(() => ResumenAnimado.aMedioRitmo = false);
    await _montar(t);
    await t.pump();
    int pedidos = 0, refrescos = 0;
    for (int i = 0; i < _momentos.length; i++) {
      final int ms = ResumenAnimado.duracionDe(_momentos[i].tipo).inMilliseconds;
      for (int pasado = 0; pasado < ms + 120; pasado += 16) {
        await t.pump(const Duration(milliseconds: 16));
        refrescos++;
        if (t.binding.hasScheduledFrame) pedidos++;
      }
      expect(t.takeException(), isNull);
    }
    expect(find.text('KO en el asalto 3.'), findsOneWidget, reason: 'llega al final como a ritmo entero');
    expect(pedidos, lessThan(refrescos * 0.7), reason: 'no pide un fotograma en cada refresco');
  });

  testWidgets('tocando se pasa al siguiente; con reducir movimiento no anima', (t) async {
    await _montar(t, sinAnimar: true);
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
    await t.tap(find.byKey(const Key('resumenSiguiente')));
    await t.pump();
    expect(find.text('Te derriba 3 veces.'), findsOneWidget);
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('el final de cada tipo y la escena al revés cuando el momento es del rival', (t) async {
    for (final (String nombre, MomentoClave m, bool empate) in const [
      ('sumision_final', MomentoClave(2, 'Sumisión en el asalto 2.', 1, tipo: TipoDeMomento.sumisionFinal), false),
      ('decision_rival', MomentoClave(3, 'Decisión unánime (29-28, 29-28, 30-27).', -1, tipo: TipoDeMomento.decision), false),
      ('empate', MomentoClave(3, 'Empate mayoritario.', -1, tipo: TipoDeMomento.decision), true),
      ('caida_rival', MomentoClave(1, 'Te mandan a la lona.', -1, tipo: TipoDeMomento.caida), false),
      ('tko', MomentoClave(2, 'TKO por cortes en el asalto 2.', 1, tipo: TipoDeMomento.ko), false),
    ]) {
      await _montar(t, momentos: [m], empate: empate);
      final int ms = ResumenAnimado.duracionDe(m.tipo).inMilliseconds;
      await t.pump(Duration(milliseconds: (ms * ResumenAnimado.instanteFuerte(m.tipo)).round()));
      await _foto(t, 'final_$nombre');
      expect(t.takeException(), isNull);
      await t.pump(Duration(milliseconds: ms));
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('los momentos del directo: clinch, derribo defendido, patadas y reversión', (t) async {
    for (final TipoDeMomento tipo in [
      TipoDeMomento.clinch,
      TipoDeMomento.sprawl,
      TipoDeMomento.patadas,
      TipoDeMomento.reversion,
    ]) {
      for (final int tono in [1, -1]) {
        await _montar(t, momentos: [MomentoClave(2, 'Asalto 2.', tono, tipo: tipo)]);
        final int ms = ResumenAnimado.duracionDe(tipo).inMilliseconds;
        int ya = 0;
        for (final double f in [0.12, 0.30, 0.42, 0.55, 0.70, 0.95]) {
          final int hasta = (ms * f).round();
          await t.pump(Duration(milliseconds: hasta - ya));
          ya = hasta;
          if (tono > 0 || f == 0.55) await _foto(t, 'directo_${tipo.name}_${tono > 0 ? 'tuyo' : 'suyo'}_${(f * 100).round()}');
          expect(t.takeException(), isNull, reason: '${tipo.name} $f');
        }
        await t.pump(Duration(milliseconds: ms));
        await t.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('cada arma del final tiene su guion: las cinco llaves y los golpes', (t) async {
    for (final ArmaDeFinal arma in ArmaDeFinal.values) {
      final TipoDeMomento tipo = arma.esSumision ? TipoDeMomento.sumisionFinal : TipoDeMomento.ko;
      final MomentoClave m = MomentoClave(2, arma.esSumision ? 'Sumisión en el asalto 2.' : 'KO en el asalto 2.', 1, tipo: tipo);
      await _montar(t, momentos: [m], arma: arma);
      final int ms = ResumenAnimado.duracionDe(tipo, arma: arma).inMilliseconds;
      expect(ms, ResumenAnimado.duracionDe(tipo).inMilliseconds, reason: 'todas duran lo mismo que su tipo');
      final int fuerte = (ms * ResumenAnimado.instanteFuerte(tipo, arma: arma)).round();
      int ya = 0;
      for (final (String cuando, int hasta) in [
        ('a', (ms * 0.40).round()),
        ('b', (ms * 0.52).round()),
        ('c', fuerte),
        ('d', (ms * 0.92).round()),
      ]) {
        await t.pump(Duration(milliseconds: max(0, hasta - ya)));
        ya = max(ya, hasta);
        await _foto(t, 'arma_${arma.name}_$cuando');
        expect(t.takeException(), isNull, reason: arma.name);
      }
      await t.pump(Duration(milliseconds: ms));
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('los intentos de llave de en medio cambian de llave según el momento', (t) async {
    for (int asalto = 1; asalto <= 5; asalto++) {
      final MomentoClave m = MomentoClave(asalto, 'Buscas la sumisión y casi la tienes.', 1, tipo: TipoDeMomento.sumision);
      await _montar(t, momentos: [m]);
      final int ms = ResumenAnimado.duracionDe(m.tipo).inMilliseconds;
      await t.pump(Duration(milliseconds: (ms * 0.6).round()));
      await _foto(t, 'intento_$asalto');
      expect(t.takeException(), isNull);
      await t.pump(Duration(milliseconds: ms));
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('repetir vuelve al primer momento', (t) async {
    await _montar(t, sinAnimar: true);
    await t.tap(find.byKey(const Key('resumenSiguiente')));
    await t.pump();
    expect(find.text('Te derriba 3 veces.'), findsOneWidget);
    await t.tap(find.byKey(const Key('resumenRepetir')));
    await t.pump();
    expect(find.text('Asalto tuyo de principio a fin: 34 golpes limpios contra 12.'), findsOneWidget);
  });

  test('el tipo del final sale de cómo acabó', () {
    expect(tipoDelFinal('KO en el asalto 2'), TipoDeMomento.ko);
    expect(tipoDelFinal('TKO por cortes en el asalto 3'), TipoDeMomento.ko);
    expect(tipoDelFinal('Sumisión en el asalto 1'), TipoDeMomento.sumisionFinal);
    expect(tipoDelFinal('Decisión unánime (29-28, 29-28, 30-27)'), TipoDeMomento.decision);
  });
}
