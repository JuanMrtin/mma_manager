// Los luchadores en 3D (lib/widgets/resumen_3d.dart): que cada golpe llegue
// a la distancia medida y que la reacción vaya a la vez que el golpe, en todos
// los momentos que se ven en 3D. Con los datos de verdad
// (assets/sprites3d/coreografia.json, de tool/sprites3d/coreografia.py).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/firma.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

void main() {
  final File datos = File('assets/sprites3d/coreografia.json');
  setUpAll(() => Sprites3d.probarCon(datos.readAsStringSync()));

  const List<TipoDeMomento> enTresD = [
    TipoDeMomento.intercambio,
    TipoDeMomento.paliza,
    TipoDeMomento.patadas,
    TipoDeMomento.clinch,
    TipoDeMomento.caida,
    TipoDeMomento.ko,
    TipoDeMomento.decision,
    TipoDeMomento.derribos,
  ];

  for (final TipoDeMomento tipo in enTresD) {
    for (final ArmaDeFinal? arma in tipo == TipoDeMomento.ko ? [...ArmaDeFinal.values.where((a) => a != ArmaDeFinal.gnp && a != ArmaDeFinal.mataleon && a != ArmaDeFinal.triangulo && a != ArmaDeFinal.armbar && a != ArmaDeFinal.guillotina && a != ArmaDeFinal.kimura)] : [null]) {
      test('${tipo.name}${arma == null ? '' : ' con ${arma.name}'}: golpe y reacción a la vez y a su distancia', () {
        for (int asalto = 1; asalto <= 12; asalto++) {
          for (final int tono in [1, -1]) {
            final List<MomentoClave> ms = [MomentoClave(asalto, 'prueba', tono, tipo: tipo)];
            final List<Map<String, Object>>? golpes = Sprites3d.probar(ms, 0, arma: arma);
            expect(golpes, isNotNull, reason: '${tipo.name} debería verse en 3D');
            if (tipo != TipoDeMomento.derribos && tipo != TipoDeMomento.decision) {
              expect(golpes, isNotEmpty, reason: '${tipo.name} sin ningún golpe');
            }
            for (final g in golpes!) {
              final String quien = '${tipo.name} asalto $asalto: ${g['golpe']} → ${g['reaccion']} en ${g['t']}';
              expect(g['clipDelQuePega'], g['golpe'], reason: quien);
              expect(g['clipDelQueRecibe'], g['reaccion'], reason: quien);
              // El golpe en su fotograma y la reacción en el suyo (un fotograma de margen).
              expect((g['instanteDelGolpe']! as double) - (g['impactoDelClip']! as double), closeTo(0, 1 / 30),
                  reason: quien);
              expect((g['instanteDeLaReaccion']! as double) - (g['desde']! as double), closeTo(0, 1 / 30),
                  reason: quien);
              // A la distancia medida (un centímetro de margen) y uno frente al otro.
              expect((g['huecoDeVerdad']! as double) - (g['hueco']! as double), closeTo(0, 0.01), reason: quien);
              expect(g['mismoLado'], isTrue, reason: quien);
              // En una combinación, el que pega no se desliza más de un paso corto entre golpe y golpe.
              expect(g['paso']! as double, lessThanOrEqualTo(0.33), reason: '$quien: se desliza ${g['paso']} m');
              // Quien recibe no se le echa encima a quien pega (un KO no le atraviesa).
              expect(g['cerca']! as double, greaterThanOrEqualTo((g['minimo']! as double) - 1e-9),
                  reason: '$quien: llega a ${g['cerca']} m');
            }
          }
        }
      });
    }
  }

  test('lo del suelo que no acaba la pelea no tiene 3D (y en 3D no se enseña)', () {
    for (final TipoDeMomento tipo in [TipoDeMomento.sumision, TipoDeMomento.sprawl, TipoDeMomento.reversion]) {
      expect(Sprites3d.probar([MomentoClave(1, 'prueba', 1, tipo: tipo)], 0), isNull, reason: tipo.name);
    }
  });

  test('los finales en el suelo, en 3D: la palanca de brazo entera y los golpes abajo tras el derribo; las demás llaves, aún no', () {
    for (final int tono in [1, -1]) {
      expect(Sprites3d.probar([MomentoClave(2, 'prueba', tono, tipo: TipoDeMomento.sumisionFinal)], 0, arma: ArmaDeFinal.armbar),
          isNotNull, reason: 'palanca de brazo');
      expect(Sprites3d.probar([MomentoClave(2, 'prueba', tono, tipo: TipoDeMomento.ko)], 0, arma: ArmaDeFinal.gnp), isNotNull,
          reason: 'ground and pound');
      // Por ahora la única sumisión en 3D es la palanca: las demás se añadirán
      // más adelante y mientras tanto no se enseñan en vídeo.
      for (final ArmaDeFinal a in [ArmaDeFinal.mataleon, ArmaDeFinal.triangulo, ArmaDeFinal.kimura, ArmaDeFinal.guillotina]) {
        expect(Sprites3d.probar([MomentoClave(2, 'prueba', tono, tipo: TipoDeMomento.sumisionFinal)], 0, arma: a), isNull,
            reason: a.name);
      }
    }
  });

  test('el KO por patada baja acaba con una patada baja que tumba', () {
    for (int asalto = 1; asalto <= 12; asalto++) {
      for (final int tono in [1, -1]) {
        final List<Map<String, Object>> golpes =
            Sprites3d.probar([MomentoClave(asalto, 'k$asalto', tono, tipo: TipoDeMomento.ko)], 0, arma: ArmaDeFinal.patadaBaja)!;
        final Map<String, Object> ultimo = golpes.last;
        expect(ultimo['tipo'], 'patada_baja', reason: 'asalto $asalto: ${ultimo['golpe']}');
        expect(ultimo['reaccion'], 'Livershot Knockdown', reason: 'asalto $asalto');
      }
    }
  });

  test('cada golpe con su reacción: casi siempre la de ese tipo de golpe', () {
    int ideal = 0, total = 0;
    final Map<String, Set<String>> porTipo = {};
    for (final TipoDeMomento tipo in enTresD) {
      for (int asalto = 1; asalto <= 12; asalto++) {
        for (final g in Sprites3d.probar([MomentoClave(asalto, 'a$asalto', 1, tipo: tipo)], 0) ?? const <Map<String, Object>>[]) {
          const Set<String> defensas = {'Center Block', 'Center Block (1)', 'Left Block', 'Right Block', 'Dodging'};
          if (defensas.contains(g['reaccion'])) continue;
          total++;
          if (g['afin'] == 2) ideal++;
          (porTipo[g['tipo']! as String] ??= {}).add(g['reaccion']! as String);
        }
      }
    }
    // ignore: avoid_print
    print('reacción ideal en $ideal de $total golpes; por tipo: $porTipo');
    expect(ideal / total, greaterThanOrEqualTo(0.7));
  });

  test('hay variedad: muchos golpes y reacciones distintos', () {
    final Set<String> golpes = {}, reacciones = {};
    for (final TipoDeMomento tipo in enTresD) {
      for (int asalto = 1; asalto <= 5; asalto++) {
        for (final g in Sprites3d.probar([MomentoClave(asalto, 'v$asalto', 1, tipo: tipo)], 0) ?? const <Map<String, Object>>[]) {
          golpes.add(g['golpe']! as String);
          reacciones.add(g['reaccion']! as String);
        }
      }
    }
    // ignore: avoid_print
    const Set<String> defensas = {'Center Block', 'Center Block (1)', 'Left Block', 'Right Block', 'Dodging'};
    final Set<String> defendidas = reacciones.intersection(defensas);
    // ignore: avoid_print
    print('golpes distintos: ${golpes.length}, reacciones distintas: ${reacciones.length}, defensas: $defendidas');
    expect(golpes.length, greaterThanOrEqualTo(10));
    expect(reacciones.length, greaterThanOrEqualTo(8));
    // Si las defensas están en el atlas, alguna sale: no todo golpe entra.
    if (Sprites3d.hayClip('Center Block') || Sprites3d.hayClip('Dodging')) expect(defendidas, isNotEmpty);
  });
}
